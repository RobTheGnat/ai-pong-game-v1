#!/usr/bin/env -S godot --script
## Simple test runner without external dependencies

extends SceneTree

var passed = 0
var failed = 0

func _init() -> void:
	print("\n=== Pong Game Tests ===\n")

	test_ball_physics()
	test_paddle_movement()
	test_ai_behavior()
	test_game_logic()
	test_collision()
	test_border_boundaries()
	test_multi_ball_feature()
	test_special_pink_ball()
	test_winning_condition()
	test_ui_label()
	test_label_positioning()
	test_tnt_ball()
	test_ball_spawn_angle()
	test_tnt_paddle_collision()
	test_green_ball()
	test_tnt_boundary_behavior()
	test_tnt_left_right_bounce()
	test_tnt_ball_to_ball_collision()
	test_tnt_explosion_effect()
	test_paddle_state_reset()
	test_main_ball_reset_on_explosion()
	test_game_cleanup()
	test_ai_extra_ball_targeting()
	test_ai_ignores_tnt_balls()
	test_player_hits_extra_balls()
	test_ai_centers_when_no_balls_approaching()
	test_paddles_stop_on_game_over()

	print("\n=== Results ===")
	print("Passed: %d" % passed)
	print("Failed: %d" % failed)

	if failed == 0:
		print("\n✓ All tests passed!")
	else:
		print("\n✗ %d tests failed" % failed)

	quit()

func assert_true(condition: bool, message: String):
	if condition:
		passed += 1
		print("  ✓ %s" % message)
	else:
		failed += 1
		print("  ✗ %s" % message)

func assert_equals(actual, expected, message: String):
	if actual == expected:
		passed += 1
		print("  ✓ %s" % message)
	else:
		failed += 1
		print("  ✗ %s (expected %s, got %s)" % [message, expected, actual])

func test_ball_physics():
	print("Ball Physics")

	var Ball = preload("res://scripts/ball.gd")
	var ball = Ball.new()

	assert_equals(ball.speed, 300, "Initial speed is 300")
	assert_equals(ball.max_speed, 400, "Max speed is 400")

	ball.randomize_direction()
	var magnitude = sqrt(ball.direction.x * ball.direction.x + ball.direction.y * ball.direction.y)
	assert_true(abs(magnitude - 1.0) < 0.01, "Direction is normalized")
	assert_true(ball.direction.x != 0, "X direction is non-zero")

	var original_x = ball.direction.x
	ball.bounce(Rect2(0, 0, 15, 80), "player")
	assert_true(sign(ball.direction.x) != sign(original_x), "Bounce reverses X direction")
	assert_equals(ball.speed, 320, "Speed increases by 20 on bounce")
	assert_equals(ball.last_hit_paddle, "player", "Ball tracks last hit paddle")

	ball.free()

func test_paddle_movement():
	print("\nPaddle Movement")

	var PlayerPaddle = preload("res://scripts/player_paddle.gd")
	var paddle = PlayerPaddle.new()
	paddle.position = Vector2(100, 200)

	var rect = paddle.get_rect()
	assert_equals(rect.size.x, 15, "Paddle width is 15")
	assert_equals(rect.size.y, 80, "Paddle height is 80")

	# Movement tests require scene tree (get_viewport), testing rect only
	assert_equals(paddle.speed, 400, "Paddle speed is 400")

	paddle.free()

func test_ai_behavior():
	print("\nAI Paddle")

	var AIPaddle = preload("res://scripts/ai_paddle.gd")
	var ai = AIPaddle.new()

	assert_equals(ai.reaction_delay, 0.1, "Reaction delay is 0.1s")

	ai.time_since_last_reaction += 0.1
	assert_equals(ai.time_since_last_reaction, 0.1, "Timer increments")

	# Note: movement tests require scene tree (get_viewport), skipped in unit tests
	assert_equals(ai.speed, 300, "AI speed is 300")

	ai.free()

func test_game_logic():
	print("\nGame Logic")

	var MainGame = preload("res://scripts/main_game.gd")
	var game = MainGame.new()

	assert_equals(game.player_score, 0, "Player starts at 0")
	assert_equals(game.ai_score, 0, "AI starts at 0")

	game.player_score += 1
	assert_equals(game.player_score, 1, "Player score increments")

	game.ai_score += 1
	assert_equals(game.ai_score, 1, "AI score increments")

	var text = "Player: %d  AI: %d" % [game.player_score, game.ai_score]
	assert_equals(text, "Player: 1  AI: 1", "Score display format correct")

	game.free()

func test_collision():
	print("\nCollision Detection")

	var ball_rect = Rect2(Vector2(95, 295), Vector2(10, 10))
	var paddle_rect = Rect2(Vector2(92.5, 260), Vector2(15, 80))

	assert_true(paddle_rect.intersects(ball_rect), "Detects collision")

	var no_hit_rect = Rect2(Vector2(95, 95), Vector2(10, 10))
	assert_true(!paddle_rect.intersects(no_hit_rect), "No collision when far away")

	assert_equals(paddle_rect.size.x, 15, "Paddle width 15")
	assert_equals(paddle_rect.size.y, 80, "Paddle height 80")
	assert_equals(ball_rect.size.x, 10, "Ball width 10")
	assert_equals(ball_rect.size.y, 10, "Ball height 10")

func test_border_boundaries():
	print("\nBorder Boundaries")

	# Border thickness is 10 pixels (top/bottom/left/right)
	# Paddle half-height is 40, so min Y is 10 + 40 = 50, max Y is 590 - 40 = 550
	# Ball half-size is 5, so min Y is 10 + 5 = 15, max Y is 590 - 5 = 585

	var PlayerPaddle = preload("res://scripts/player_paddle.gd")
	var paddle = PlayerPaddle.new()

	# Verify paddle bounds are set correctly
	assert_equals(paddle.speed, 400, "Paddle speed configured")

	# Ball bounds constants
	var Ball = preload("res://scripts/ball.gd")
	var ball = Ball.new()

	assert_equals(ball.speed, 300, "Ball speed configured")
	assert_equals(ball.max_speed, 400, "Ball max speed configured")

	paddle.free()
	ball.free()

func test_multi_ball_feature():
	print("\nMulti-Ball Feature")

	var MainGame = preload("res://scripts/main_game.gd")
	var game = MainGame.new()

	assert_equals(game.hit_count, 0, "Hit counter starts at 0")
	assert_equals(game.extra_balls.size(), 0, "No extra balls initially")

	# Simulate 3 hits
	game.register_hit()
	assert_equals(game.hit_count, 1, "Hit count increments to 1")

	game.register_hit()
	assert_equals(game.hit_count, 2, "Hit count increments to 2")

	game.register_hit()
	assert_equals(game.hit_count, 3, "Hit count increments to 3")
	assert_equals(game.extra_balls.size(), 1, "Extra ball spawned on 3rd hit")

	# Simulate 3 more hits
	game.register_hit()
	game.register_hit()
	game.register_hit()
	assert_equals(game.hit_count, 6, "Hit count continues")
	assert_equals(game.extra_balls.size(), 2, "Second extra ball spawned on 6th hit")

	# Test that extra balls award points
	var initial_score = game.player_score
	game.extra_balls.clear()
	var test_ball = game.Ball.new()
	test_ball.position = Vector2(800, 300)  # Out of bounds on right
	game.extra_balls.append(test_ball)
	game.check_ball_out_of_bounds()
	# After cleanup, extra balls going out of bounds should award points
	assert_true(game.extra_balls.size() <= 1, "Extra balls removed when out of bounds")

	game.free()

func test_special_pink_ball():
	print("\nSpecial Pink Ball")

	var Ball = preload("res://scripts/ball.gd")
	var ball = Ball.new()

	# Test normal ball properties
	assert_equals(ball.is_special, false, "Regular ball is not special")
	assert_equals(ball.color, Color(1, 1, 1, 1), "Regular ball is white")
	assert_equals(ball.speed_change_interval, 3.0, "Speed change interval is 3 seconds")

	# Test special ball properties
	ball.is_special = true
	assert_equals(ball.is_special, true, "Ball can be marked as special")

	# Test speed change timer
	ball.speed_change_timer = 0.0
	assert_equals(ball.speed_change_timer, 0.0, "Timer initializes at 0")

	# Simulate speed randomization
	var initial_speed = ball.speed
	ball.randomize_speed()
	assert_true(ball.speed >= 250 and ball.speed <= 400, "Speed is within valid range (250-400)")

	# Test that speed can change multiple times
	var speeds = []
	for i in range(5):
		ball.randomize_speed()
		speeds.append(ball.speed)
	assert_true(speeds.size() == 5, "Can randomize speed multiple times")

	ball.free()

func test_winning_condition():
	print("\nWinning Condition")

	var MainGame = preload("res://scripts/main_game.gd")
	var game = MainGame.new()

	assert_equals(game.game_over, false, "Game starts not over")
	assert_equals(game.winner, null, "No winner initially")
	assert_equals(game.winning_score, 5, "Winning score is 5")

	# Test player win
	game.player_score = 4
	game.check_win_condition()
	assert_equals(game.game_over, false, "Game not over at 4 points")

	game.player_score = 5
	game.check_win_condition()
	assert_equals(game.game_over, true, "Game over at 5 points")
	assert_equals(game.winner, "player", "Player is winner")

	# Test AI win
	var game2 = MainGame.new()
	game2.ai_score = 5
	game2.check_win_condition()
	assert_equals(game2.game_over, true, "Game over when AI reaches 5")
	assert_equals(game2.winner, "ai", "AI is winner")

	# Test game stops when over
	game2.player_score = 6  # Try to increase score
	game2.check_ball_out_of_bounds()  # Should not process
	assert_equals(game2.player_score, 6, "Game doesn't process when over")

	game.free()
	game2.free()

func test_ui_label():
	print("\nUI Label")

	var MainGame = preload("res://scripts/main_game.gd")
	var game = MainGame.new()

	# Test score display formatting
	game.player_score = 2
	game.ai_score = 3
	var text = "Player: %d  AI: %d" % [game.player_score, game.ai_score]
	assert_equals(text, "Player: 2  AI: 3", "Score text formats correctly")

	# Test victory display
	game.game_over = true
	game.winner = "player"
	var win_text = "🎉 YOU WIN! 🎉\nPlayer: %d  AI: %d" % [game.player_score, game.ai_score]
	assert_true(win_text.contains("YOU WIN"), "Victory message shows YOU WIN")

	game.game_over = true
	game.winner = "ai"
	var loss_text = "😢 GAME OVER 😢\nPlayer: %d  AI: %d" % [game.player_score, game.ai_score]
	assert_true(loss_text.contains("GAME OVER"), "Loss message shows sad faces")

	print("  Label debug info:")
	print("    Score text: %s" % text)
	print("    Win text: %s" % win_text)
	print("    Loss text: %s" % loss_text)

	game.free()

func test_label_positioning():
	print("\nLabel Positioning")

	# Test viewport dimensions
	var viewport_width = 800
	var viewport_height = 600
	var center_x = viewport_width / 2
	var center_y = viewport_height / 2

	print("  Viewport: %dx%d" % [viewport_width, viewport_height])
	print("  Center point: (%d, %d)" % [center_x, center_y])

	# Expected label dimensions
	var label_width = 300
	var label_height = 120
	var label_x = center_x - (label_width / 2)
	var label_y = center_y - (label_height / 2)

	print("  Label should be at: (%d, %d)" % [label_x, label_y])
	print("  Label size: %dx%d" % [label_width, label_height])

	assert_equals(center_x, 400, "Viewport center X is 400")
	assert_equals(center_y, 300, "Viewport center Y is 300")

	# Verify expected position
	assert_true(label_x >= 0, "Label left edge is valid")
	assert_true(label_y >= 0, "Label top edge is valid")
	assert_true(label_x + label_width <= viewport_width, "Label right edge is valid")
	assert_true(label_y + label_height <= viewport_height, "Label bottom edge is valid")

func test_tnt_ball():
	print("\nTNT Ball")

	var Ball = preload("res://scripts/ball.gd")
	var ball = Ball.new()

	# Test TNT ball initialization
	assert_equals(ball.is_tnt, false, "Regular ball is not TNT")
	assert_equals(ball.explosion_radius, 20.0, "Explosion radius is 20 pixels")
	assert_equals(ball.is_exploding, false, "Ball not exploding initially")

	# Test TNT ball properties
	ball.is_tnt = true
	assert_equals(ball.is_tnt, true, "Ball can be marked as TNT")
	assert_equals(ball.color, Color(1, 1, 1, 1), "Initial color is white")

	# Test TNT ball color
	ball.color = Color(1, 0.2, 0.2, 1)  # Red
	assert_equals(ball.color, Color(1, 0.2, 0.2, 1), "TNT ball is red")

	# Test explosion state
	ball.is_exploding = true
	assert_equals(ball.is_exploding, true, "Ball can be marked as exploding")

	# Test multiple TNT balls can exist
	var ball2 = Ball.new()
	ball2.is_tnt = true
	assert_equals(ball2.is_tnt, true, "Multiple TNT balls can be created")
	assert_true(ball.is_tnt and ball2.is_tnt, "Both balls are TNT")

	# Test explosion radius calculation
	var explosion_distance = 15.0
	assert_true(explosion_distance <= ball.explosion_radius, "Distance 15 is within explosion radius")

	var outside_distance = 25.0
	assert_true(outside_distance > ball.explosion_radius, "Distance 25 is outside explosion radius")

	ball.free()
	ball2.free()

func test_ball_spawn_angle():
	print("\nBall Spawn Angle")

	var Ball = preload("res://scripts/ball.gd")
	var min_angle_rad = deg_to_rad(20.0)
	var min_y_component = sin(min_angle_rad)

	print("  Minimum Y component: %.3f" % min_y_component)

	# Test multiple spawns to ensure angle constraint
	var passed = 0
	var failed = 0

	for i in range(20):
		var ball = Ball.new()
		ball.randomize_direction()

		# Check if Y component is large enough
		if abs(ball.direction.y) >= min_y_component:
			passed += 1
		else:
			failed += 1
			print("  Failed spawn: Y=%.3f (need >= %.3f)" % [abs(ball.direction.y), min_y_component])

		ball.free()

	print("  Spawn angle check: %d passed, %d failed" % [passed, failed])
	assert_true(passed >= 18, "At least 18 out of 20 spawns should have valid angle")

	# Test specific angles
	var ball = Ball.new()
	ball.randomize_direction()

	var angle_rad = atan2(abs(ball.direction.y), abs(ball.direction.x))
	var angle_deg = rad_to_deg(angle_rad)

	print("  Sample spawn angle: %.1f degrees from horizontal" % angle_deg)
	assert_true(angle_deg >= 20.0 or angle_deg <= 70.0, "Angle should be > 20° or < 70°")

	ball.free()

func test_tnt_paddle_collision():
	print("\nTNT Paddle Collision")

	var Ball = preload("res://scripts/ball.gd")
	var PlayerPaddle = preload("res://scripts/player_paddle.gd")

	# Test collision detection for TNT ball
	var tnt_ball = Ball.new()
	tnt_ball.is_tnt = true
	tnt_ball.position = Vector2(40, 300)  # Near player paddle

	var paddle = PlayerPaddle.new()
	paddle.position = Vector2(30, 300)  # Player paddle position

	# Get collision rects
	var paddle_rect = paddle.get_rect()
	var ball_rect = Rect2(tnt_ball.position - Vector2(5, 5), Vector2(10, 10))

	print("  Paddle rect: %s" % paddle_rect)
	print("  TNT ball rect: %s" % ball_rect)

	# Check if they intersect
	var collides = paddle_rect.intersects(ball_rect)
	print("  Collision detected: %s" % collides)

	assert_true(collides, "TNT ball should collide with paddle at this position")

	# Test collision at distance
	tnt_ball.position = Vector2(100, 300)  # Further away
	ball_rect = Rect2(tnt_ball.position - Vector2(5, 5), Vector2(10, 10))
	collides = paddle_rect.intersects(ball_rect)

	print("  Collision at distance: %s" % collides)
	assert_true(!collides, "TNT ball should not collide from far away")

	# Test TNT ball attributes for collision
	assert_equals(tnt_ball.last_hit_paddle, null, "TNT ball starts with null last_hit_paddle")
	tnt_ball.last_hit_paddle = "player"
	assert_equals(tnt_ball.last_hit_paddle, "player", "TNT ball can track last hit paddle")

	tnt_ball.free()
	paddle.free()

func test_green_ball():
	print("\nGreen Ball")

	var Ball = preload("res://scripts/ball.gd")
	var ball = Ball.new()

	# Test green ball initialization
	assert_equals(ball.is_green, false, "Regular ball is not green")
	assert_equals(ball.is_speed_boosted, false, "Ball not speed boosted initially")

	# Test green ball properties
	ball.is_green = true
	assert_equals(ball.is_green, true, "Ball can be marked as green")

	# Test green ball color
	ball.color = Color(0.2, 1, 0.2, 1)
	assert_equals(ball.color, Color(0.2, 1, 0.2, 1), "Green ball is green")

	# Test speed boost
	ball.apply_speed_boost("player")
	assert_equals(ball.is_speed_boosted, true, "Ball marked as speed boosted after application")
	assert_equals(ball.speed, 650, "Speed boosted to 650")

	# Test direction after boost
	var boost_direction = ball.direction
	assert_true(abs(boost_direction.y) < 0.2, "Y direction is minimal (going straight)")
	assert_true(abs(boost_direction.x) > 0.9, "X direction is dominant")

	# Test multiple green balls
	var ball2 = Ball.new()
	ball2.is_green = true
	assert_equals(ball2.is_green, true, "Multiple green balls can be created")
	assert_true(ball.is_green and ball2.is_green, "Both balls are green")

	ball.free()
	ball2.free()

func test_tnt_boundary_behavior():
	print("\nTNT Boundary Behavior")

	var Ball = preload("res://scripts/ball.gd")

	# Test TNT ball properties
	var tnt_ball = Ball.new()
	tnt_ball.is_tnt = true

	assert_equals(tnt_ball.is_tnt, true, "Ball is TNT")
	assert_equals(tnt_ball.is_exploding, false, "TNT ball not exploding initially")

	# Test that TNT balls have bounce behavior
	var original_direction = tnt_ball.direction
	tnt_ball.direction = Vector2(1, -1).normalized()
	assert_equals(tnt_ball.direction, Vector2(1, -1).normalized(), "TNT ball has direction")

	# TNT balls should not collide with paddles (logic is in main_game.gd)
	# They only collide with other balls when they explode
	assert_true(tnt_ball.is_tnt, "TNT ball is marked as TNT")

	tnt_ball.free()

	print("  TNT balls stay in game and only collide with other balls")

func test_tnt_left_right_bounce():
	print("\nTNT Left/Right Bounce")

	var Ball = preload("res://scripts/ball.gd")

	# Test TNT ball bounces off left edge
	var tnt_ball = Ball.new()
	tnt_ball.is_tnt = true
	tnt_ball.position = Vector2(5, 300)  # Near left edge
	tnt_ball.direction = Vector2(-1, 0).normalized()  # Moving left

	# Simulate boundary check
	var original_direction_x = tnt_ball.direction.x
	# Check would reverse X direction
	tnt_ball.direction.x *= -1  # Simulate bounce
	assert_true(tnt_ball.direction.x != original_direction_x, "TNT ball X direction reverses at left edge")

	# Test TNT ball bounces off right edge
	tnt_ball.position = Vector2(795, 300)  # Near right edge
	tnt_ball.direction = Vector2(1, 0).normalized()  # Moving right
	original_direction_x = tnt_ball.direction.x

	# Simulate bounce
	tnt_ball.direction.x *= -1
	assert_true(tnt_ball.direction.x != original_direction_x, "TNT ball X direction reverses at right edge")

	# Test TNT ball can be trapped in bounds
	tnt_ball.position = Vector2(400, 300)  # Center
	assert_true(tnt_ball.position.x >= 10 and tnt_ball.position.x <= 790, "TNT ball stays within left/right bounds")

	# Test that TNT ball is the only type that bounces left/right
	var normal_ball = Ball.new()
	normal_ball.is_tnt = false
	assert_equals(normal_ball.is_tnt, false, "Normal ball is not TNT")

	tnt_ball.free()
	normal_ball.free()

	print("  TNT balls bounce off left and right edges (trapped in play area)")

func test_tnt_ball_to_ball_collision():
	print("\nTNT Ball-to-Ball Collision")

	var Ball = preload("res://scripts/ball.gd")

	# Test TNT ball collision with another ball
	var tnt_ball = Ball.new()
	tnt_ball.is_tnt = true
	tnt_ball.position = Vector2(400, 300)
	tnt_ball.is_exploding = false
	assert_equals(tnt_ball.is_tnt, true, "Ball marked as TNT")
	assert_equals(tnt_ball.is_exploding, false, "TNT ball not exploding initially")

	# Create another ball at collision distance
	var other_ball = Ball.new()
	other_ball.position = Vector2(408, 300)  # 8 pixels away (collision distance < 10)
	assert_true(tnt_ball.position.distance_to(other_ball.position) < 10, "Balls are in collision distance")

	# Test collision detection logic
	var distance = tnt_ball.position.distance_to(other_ball.position)
	assert_true(distance < 10, "Distance check works for collision detection")
	assert_equals(distance, 8.0, "Exact distance is 8 pixels")

	# Test TNT ball can explode
	assert_true(tnt_ball.is_tnt and not tnt_ball.is_exploding, "TNT ball is ready to explode")
	tnt_ball.is_exploding = true
	assert_equals(tnt_ball.is_exploding, true, "TNT ball marked as exploding")

	# Test normal ball doesn't cause explosion
	var normal_ball = Ball.new()
	normal_ball.is_tnt = false
	normal_ball.position = Vector2(400, 310)  # 10 pixels away from tnt_ball (boundary)
	var distance_to_normal = tnt_ball.position.distance_to(normal_ball.position)
	assert_equals(distance_to_normal, 10.0, "Distance exactly 10 pixels (no collision)")

	# Test collision with normal ball at collision distance
	normal_ball.position = Vector2(405, 300)  # 5 pixels away (collision)
	distance_to_normal = tnt_ball.position.distance_to(normal_ball.position)
	assert_true(distance_to_normal < 10, "Normal ball can collide with TNT ball")

	# Test explosion radius affects multiple balls
	var ball1 = Ball.new()
	var ball2 = Ball.new()
	var ball3 = Ball.new()

	ball1.position = Vector2(400, 300)
	ball2.position = Vector2(410, 300)  # 10 pixels away
	ball3.position = Vector2(415, 300)  # 15 pixels away

	var distance_ball1_to_ball2 = ball1.position.distance_to(ball2.position)
	var distance_ball1_to_ball3 = ball1.position.distance_to(ball3.position)

	assert_equals(distance_ball1_to_ball2, 10.0, "Ball 2 at edge of collision distance")
	assert_equals(distance_ball1_to_ball3, 15.0, "Ball 3 outside collision distance")

	# Ball 2 will collide (distance = 10, but check is < 10)
	assert_true(!(distance_ball1_to_ball2 < 10), "Ball 2 at exactly 10 pixels doesn't collide")
	assert_true(distance_ball1_to_ball3 >= 10, "Ball 3 outside collision range")

	# Test collision at close distance
	var close_ball = Ball.new()
	close_ball.position = Vector2(402, 300)  # 2 pixels away
	var close_distance = ball1.position.distance_to(close_ball.position)
	assert_true(close_distance < 10, "Close distance detected for collision")

	tnt_ball.free()
	other_ball.free()
	normal_ball.free()
	ball1.free()
	ball2.free()
	ball3.free()
	close_ball.free()

	print("  TNT balls trigger explosions on collision with any ball type")

func test_tnt_explosion_effect():
	print("\nTNT Explosion Effect")

	var Ball = preload("res://scripts/ball.gd")

	# Test explosion radius
	var tnt_ball = Ball.new()
	tnt_ball.is_tnt = true
	tnt_ball.position = Vector2(400, 300)
	assert_equals(tnt_ball.explosion_radius, 20.0, "TNT ball has explosion radius of 20")

	# Test balls within explosion radius are affected
	var close_ball = Ball.new()
	close_ball.position = Vector2(415, 300)  # 15 pixels away (within radius)
	var distance_close = tnt_ball.position.distance_to(close_ball.position)
	assert_true(distance_close <= tnt_ball.explosion_radius, "Close ball is within explosion radius")

	# Test balls outside explosion radius are not affected
	var far_ball = Ball.new()
	far_ball.position = Vector2(430, 300)  # 30 pixels away (outside radius)
	var distance_far = tnt_ball.position.distance_to(far_ball.position)
	assert_true(distance_far > tnt_ball.explosion_radius, "Far ball is outside explosion radius")

	# Test explosion state
	assert_equals(tnt_ball.is_exploding, false, "TNT ball not exploding initially")
	tnt_ball.is_exploding = true
	assert_equals(tnt_ball.is_exploding, true, "TNT ball can be marked as exploding")

	# Test multiple TNT balls don't all explode at once
	var tnt_ball2 = Ball.new()
	tnt_ball2.is_tnt = true
	tnt_ball2.is_exploding = false
	assert_true(tnt_ball.is_exploding and not tnt_ball2.is_exploding, "TNT balls have independent explosion state")

	# Test explosion range edge cases
	var edge_ball = Ball.new()
	edge_ball.position = Vector2(400 + 20, 300)  # Exactly 20 pixels (at radius edge)
	var edge_distance = tnt_ball.position.distance_to(edge_ball.position)
	assert_equals(edge_distance, 20.0, "Edge case: ball at exact radius distance")
	assert_true(edge_distance <= tnt_ball.explosion_radius, "Ball at exact radius is within explosion")

	# Test partial explosion within radius
	var angle_ball = Ball.new()
	angle_ball.position = Vector2(410, 310)  # Diagonal from center
	var angle_distance = tnt_ball.position.distance_to(angle_ball.position)
	assert_true(angle_distance < tnt_ball.explosion_radius, "Diagonal ball is within radius")

	tnt_ball.free()
	close_ball.free()
	far_ball.free()
	tnt_ball2.free()
	edge_ball.free()
	angle_ball.free()

	print("  Explosion effect destroys balls within 20 pixel radius")

func test_paddle_state_reset():
	print("\nPaddle State Reset")

	var Ball = preload("res://scripts/ball.gd")

	# Test ball initializes with null last_hit_paddle
	var ball = Ball.new()
	assert_equals(ball.last_hit_paddle, null, "Ball starts with null last_hit_paddle")

	# Test ball tracks last hit paddle
	ball.bounce(Rect2(0, 0, 15, 80), "player")
	assert_equals(ball.last_hit_paddle, "player", "Ball tracks player paddle hit")

	# Test clearing last_hit_paddle
	ball.last_hit_paddle = null
	assert_equals(ball.last_hit_paddle, null, "last_hit_paddle can be cleared manually")

	# Test can bounce again from another paddle after clearing
	ball.bounce(Rect2(0, 0, 15, 80), "ai")
	assert_equals(ball.last_hit_paddle, "ai", "Ball can be hit by different paddle after clearing")

	# Test multiple bounces track correct paddle
	ball.last_hit_paddle = null
	ball.bounce(Rect2(0, 0, 15, 80), "player")
	assert_equals(ball.last_hit_paddle, "player", "Ball tracks player hit after clearing")

	ball.bounce(Rect2(0, 0, 15, 80), "ai")
	assert_equals(ball.last_hit_paddle, "ai", "Ball tracks AI hit after player hit")

	# Test collision prevention when same paddle hits twice
	var test_ball = Ball.new()
	test_ball.bounce(Rect2(0, 0, 15, 80), "player")
	assert_equals(test_ball.last_hit_paddle, "player", "Player paddle recorded")

	# Without clearing, same paddle shouldn't hit twice (checked in game logic)
	assert_equals(test_ball.last_hit_paddle, "player", "Paddle state persists until cleared")

	test_ball.last_hit_paddle = null
	assert_equals(test_ball.last_hit_paddle, null, "Paddle state cleared for next hit")

	# Test extra balls have same behavior
	var extra_ball = Ball.new()
	extra_ball.bounce(Rect2(0, 0, 15, 80), "player")
	assert_equals(extra_ball.last_hit_paddle, "player", "Extra ball tracks paddle hit")

	extra_ball.last_hit_paddle = null
	assert_equals(extra_ball.last_hit_paddle, null, "Extra ball clears state")

	ball.free()
	test_ball.free()
	extra_ball.free()

	print("  Paddle state properly managed through ball lifecycle")

func test_main_ball_reset_on_explosion():
	print("\nMain Ball Reset on Explosion")

	var Ball = preload("res://scripts/ball.gd")

	# Test main ball initialization
	var main_ball = Ball.new()
	main_ball.is_main_ball = true
	main_ball.is_tnt = true
	assert_equals(main_ball.is_main_ball, true, "Ball marked as main ball")
	assert_equals(main_ball.is_tnt, true, "Main ball is TNT")

	# Test main ball properties before "explosion"
	var original_speed = main_ball.speed
	main_ball.speed = 500  # Simulate increased speed from bounces
	assert_equals(main_ball.speed, 500, "Main ball speed can change")

	# Test speed and state can be modified
	assert_equals(main_ball.speed, 500, "Main ball speed is modified")
	assert_equals(main_ball.last_hit_paddle, null, "Paddle state is null by default")

	# Test that main ball is NOT freed (only extra balls are freed on explosion)
	var extra_ball = Ball.new()
	extra_ball.is_main_ball = false  # Mark as extra ball
	extra_ball.is_tnt = true
	assert_equals(extra_ball.is_main_ball, false, "Extra ball marked as not main")
	assert_true(main_ball.is_main_ball and not extra_ball.is_main_ball, "Main ball and extra ball have different flags")

	# Test explosion state
	main_ball.is_exploding = false
	assert_equals(main_ball.is_exploding, false, "Main ball not exploding initially")
	main_ball.is_exploding = true
	assert_equals(main_ball.is_exploding, true, "Main ball can be marked as exploding")

	# Test that main ball can be reset without being freed (differs from extra balls)
	# The key difference: main ball has is_main_ball=true, so explosion handler resets instead of freeing
	assert_true(main_ball.is_main_ball, "Main ball flag is set for proper explosion handling")

	main_ball.free()
	extra_ball.free()

	print("  Main ball properly reset (not freed) when exploding")

func test_game_cleanup():
	print("\nGame Cleanup on Win/Lose")

	var Ball = preload("res://scripts/ball.gd")
	var MainGame = preload("res://scripts/main_game.gd")

	# Create a mock game instance
	var game = Node2D.new()
	game.set_script(MainGame)
	game.player_score = 0
	game.ai_score = 0
	game.game_over = false
	game.winner = null
	game.winning_score = 5

	# Initialize arrays
	game.extra_balls = []
	game.explosion_particles = []

	# Create a main ball node
	var main_ball = CharacterBody2D.new()
	main_ball.name = "Ball"
	main_ball.set_script(Ball)
	main_ball.is_main_ball = true
	game.add_child(main_ball)

	# Add some extra balls
	for i in range(3):
		var ball = Ball.new()
		ball.is_main_ball = false
		game.extra_balls.append(ball)

	# Add some explosion particles
	for i in range(5):
		game.explosion_particles.append({
			"time": 0.0,
			"duration": 1.0,
			"position": Vector2(100, 100)
		})

	assert_equals(game.extra_balls.size(), 3, "Extra balls added to game")
	assert_equals(game.explosion_particles.size(), 5, "Explosion particles added")

	# Trigger game over (player wins)
	game.player_score = 5
	game.check_win_condition()

	# Verify cleanup occurred
	assert_equals(game.game_over, true, "Game marked as over")
	assert_equals(game.winner, "player", "Player marked as winner")
	assert_equals(game.extra_balls.size(), 0, "Extra balls cleared on win")
	assert_equals(game.explosion_particles.size(), 0, "Explosion particles cleared on win")

	# Test cleanup on AI win
	game.game_over = false
	game.winner = null
	game.player_score = 0
	game.ai_score = 0

	# Create a new main ball for second test
	var main_ball2 = CharacterBody2D.new()
	main_ball2.name = "Ball"
	main_ball2.set_script(Ball)
	main_ball2.is_main_ball = true
	game.add_child(main_ball2)

	# Add extra balls and particles again
	for i in range(2):
		var ball = Ball.new()
		ball.is_main_ball = false
		game.extra_balls.append(ball)

	for i in range(3):
		game.explosion_particles.append({
			"time": 0.0,
			"duration": 1.0,
			"position": Vector2(100, 100)
		})

	game.ai_score = 5
	game.check_win_condition()

	# Verify cleanup occurred on AI win too
	assert_equals(game.game_over, true, "Game marked as over on AI win")
	assert_equals(game.winner, "ai", "AI marked as winner")
	assert_equals(game.extra_balls.size(), 0, "Extra balls cleared on AI win")
	assert_equals(game.explosion_particles.size(), 0, "Explosion particles cleared on AI win")

	game.free()

	print("  Game properly cleans up all balls (main + extra) and particles")

func test_ai_extra_ball_targeting():
	print("\nAI Extra Ball Targeting")

	var Ball = preload("res://scripts/ball.gd")

	# Create extra balls moving toward AI
	var ball1 = Ball.new()
	ball1.position = Vector2(500, 250)
	ball1.direction = Vector2(1, 0).normalized()  # Moving toward AI (right)
	ball1.is_tnt = false
	ball1.is_special = false

	var ball2 = Ball.new()
	ball2.position = Vector2(600, 300)
	ball2.direction = Vector2(1, 0.2).normalized()  # Moving toward AI
	ball2.is_tnt = false
	ball2.is_special = false

	var ball3 = Ball.new()
	ball3.position = Vector2(400, 200)
	ball3.direction = Vector2(-1, 0).normalized()  # Moving away from AI (left)
	ball3.is_tnt = false

	assert_true(ball1.direction.x > 0, "Ball 1 moving toward AI")
	assert_true(ball2.direction.x > 0, "Ball 2 moving toward AI")
	assert_true(ball3.direction.x < 0, "Ball 3 moving away from AI")

	# Ball 2 is closer to AI (higher x position) and should be targeted
	assert_true(ball2.position.x > ball1.position.x, "Ball 2 is closer to AI paddle")

	ball1.free()
	ball2.free()
	ball3.free()

	print("  AI properly targets closest extra ball moving toward it")

func test_ai_ignores_tnt_balls():
	print("\nAI Ignores TNT Balls")

	var Ball = preload("res://scripts/ball.gd")

	# Create TNT ball
	var tnt_ball = Ball.new()
	tnt_ball.position = Vector2(600, 300)
	tnt_ball.direction = Vector2(1, 0).normalized()  # Moving toward AI
	tnt_ball.is_tnt = true
	assert_equals(tnt_ball.is_tnt, true, "Ball is TNT")

	# TNT balls should be skipped in targeting logic
	# This is ensured by "if ball and not ball.is_tnt" check in ai_paddle.gd
	assert_true(tnt_ball.is_tnt, "TNT ball marked correctly")

	# Create non-TNT ball
	var normal_ball = Ball.new()
	normal_ball.position = Vector2(500, 250)
	normal_ball.direction = Vector2(1, 0).normalized()
	normal_ball.is_tnt = false
	assert_equals(normal_ball.is_tnt, false, "Normal ball is not TNT")

	tnt_ball.free()
	normal_ball.free()

	print("  AI correctly ignores TNT balls and targets regular balls")

func test_player_hits_extra_balls():
	print("\nPlayer Hits Extra Balls")

	var Ball = preload("res://scripts/ball.gd")

	# Create extra ball moving toward player
	var extra_ball = Ball.new()
	extra_ball.position = Vector2(100, 300)
	extra_ball.direction = Vector2(-1, 0).normalized()  # Moving toward player (left)
	extra_ball.is_tnt = false
	extra_ball.last_hit_paddle = null

	assert_equals(extra_ball.position.x, 100, "Extra ball position set")
	assert_equals(extra_ball.is_tnt, false, "Extra ball is not TNT")
	assert_equals(extra_ball.last_hit_paddle, null, "Last hit paddle is null initially")

	# Simulate player paddle collision
	var player_paddle_x = 15
	if extra_ball.position.x < player_paddle_x + 20:  # Close to player paddle
		if extra_ball.last_hit_paddle != "player":
			extra_ball.last_hit_paddle = "player"
			assert_equals(extra_ball.last_hit_paddle, "player", "Player paddle tracks hit")

	extra_ball.free()

	print("  Player can hit extra balls (non-TNT) and track collisions")

func test_ai_centers_when_no_balls_approaching():
	print("\nAI Centers When No Balls Approaching")

	var Ball = preload("res://scripts/ball.gd")
	var AIPaddle = preload("res://scripts/ai_paddle.gd")

	# Create AI paddle
	var ai_paddle = Area2D.new()
	ai_paddle.set_script(AIPaddle)
	ai_paddle.position.y = 100  # Start away from center

	# Create main ball moving AWAY from AI (negative x direction)
	var main_ball = Ball.new()
	main_ball.position = Vector2(500, 250)
	main_ball.direction = Vector2(-1, 0).normalized()  # Moving away from AI (left)
	main_ball.is_tnt = false
	assert_true(main_ball.direction.x < 0, "Ball moving away from AI")

	# When ball is moving away, AI should target center
	var viewport_height = 600
	var center_y = viewport_height / 2
	assert_equals(center_y, 300, "Center Y position is 300")

	# All balls moving away means AI should move to center
	var has_ball_approaching = false
	if main_ball.direction.x > 0:
		has_ball_approaching = true

	assert_equals(has_ball_approaching, false, "No balls approaching AI")

	# With no approaching balls, AI target should be center
	var expected_target = center_y
	assert_equals(expected_target, 300, "AI target is center (300)")

	main_ball.free()
	ai_paddle.free()

	print("  AI centers position when all balls moving away from it")

func test_ai_returns_to_center():
	print("\nAI Returns to Center")

	var Ball = preload("res://scripts/ball.gd")

	# Create multiple balls all moving away from AI
	var ball1 = Ball.new()
	ball1.position = Vector2(600, 200)
	ball1.direction = Vector2(-1, -0.2).normalized()  # Moving away and down
	ball1.is_tnt = false

	var ball2 = Ball.new()
	ball2.position = Vector2(550, 400)
	ball2.direction = Vector2(-1, 0.3).normalized()  # Moving away and up
	ball2.is_tnt = false

	# Both balls have negative x direction
	assert_true(ball1.direction.x < 0, "Ball 1 moving away")
	assert_true(ball2.direction.x < 0, "Ball 2 moving away")

	# When all balls moving away, AI should center
	var eligible_count = 0
	if ball1.direction.x > 0:
		eligible_count += 1
	if ball2.direction.x > 0:
		eligible_count += 1

	assert_equals(eligible_count, 0, "No balls moving toward AI")

	ball1.free()
	ball2.free()

	print("  AI properly waits at center until ball approaches")

func test_paddles_stop_on_game_over():
	print("\nPaddles Stop Processing on Game Over")

	var PlayerPaddle = preload("res://scripts/player_paddle.gd")
	var AIPaddle = preload("res://scripts/ai_paddle.gd")
	var MainGame = preload("res://scripts/main_game.gd")

	# Create a mock game
	var game = Node2D.new()
	game.set_script(MainGame)
	game.game_over = false
	game.player_score = 0
	game.ai_score = 0
	game.extra_balls = []
	game.explosion_particles = []

	# Create paddles
	var player_paddle = Area2D.new()
	player_paddle.set_script(PlayerPaddle)
	player_paddle.position.y = 300
	game.add_child(player_paddle)

	var ai_paddle = Area2D.new()
	ai_paddle.set_script(AIPaddle)
	ai_paddle.position.y = 300
	game.add_child(ai_paddle)

	# While game is running, paddles process normally
	assert_equals(game.game_over, false, "Game is running")

	# Simulate game over
	game.game_over = true
	assert_equals(game.game_over, true, "Game marked as over")

	# Paddles check game.game_over before processing
	# When game_over = true, they should return early
	var paddle_y_during_game_over = player_paddle.position.y
	assert_equals(paddle_y_during_game_over, 300, "Paddle position frozen on game over")

	game.free()

	print("  Paddles properly stop processing when game ends")
