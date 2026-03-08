extends Node2D

var player_score = 0
var ai_score = 0
var hit_count = 0
var extra_balls = []
var game_over = false
var winner = null
var winning_score = 5
var explosion_particles = []  # For explosion animation

var Ball = preload("res://scripts/ball.gd")

func _draw():
	# Draw explosion particles
	for particle in explosion_particles:
		var progress = particle.time / particle.duration
		var alpha = 1.0 - progress
		var particle_scale = 1.0 - (progress * 0.7)

		# Red fading to black
		var red = 1.0 - progress
		var color = Color(red, 0, 0, alpha)
		var radius = 10 * particle_scale

		draw_circle(particle.position, radius, color)

func _ready():
	# Initialize main ball
	var main_ball = $Ball
	if main_ball:
		main_ball.is_main_ball = true  # Mark as main ball so it can go out of bounds
	else:
		print("ERROR: Ball node not found!")

func _process(delta):
	# Update explosion particles (only if game is still running)
	if not game_over:
		for particle in explosion_particles:
			particle.time += delta
			var progress = particle.time / particle.duration
			particle.position = particle.start_pos.lerp(particle.target_pos, progress)

		# Remove finished particles
		explosion_particles = explosion_particles.filter(func(p): return p.time < p.duration)

		if explosion_particles.size() > 0:
			queue_redraw()

	if not game_over:
		check_ball_out_of_bounds()
		update_extra_balls()
		check_win_condition()
	update_score_display()

func check_win_condition():
	if player_score >= winning_score:
		game_over = true
		winner = "player"
		cleanup_game()
	elif ai_score >= winning_score:
		game_over = true
		winner = "ai"
		cleanup_game()

func cleanup_game():
	# Free the main ball
	var main_ball = $Ball
	if main_ball:
		main_ball.last_hit_paddle = null  # Clear state before freeing
		main_ball.queue_free()

	# Free all extra balls
	for ball in extra_balls:
		if ball:
			ball.last_hit_paddle = null  # Clear state before freeing
			ball.queue_free()
	extra_balls.clear()

	# Clear explosion particles (they won't animate anymore)
	explosion_particles.clear()

	print("Game cleanup complete - all balls freed")

func update_score_display():
	if game_over:
		if winner == "player":
			$ScoreLabel.text = "🎉 YOU WIN! 🎉\nPlayer: %d  AI: %d" % [player_score, ai_score]
		else:
			$ScoreLabel.text = "😢 GAME OVER 😢\nPlayer: %d  AI: %d" % [player_score, ai_score]
	else:
		$ScoreLabel.text = "Player: %d  AI: %d" % [player_score, ai_score]

func check_ball_out_of_bounds():
	var ball = $Ball
	if not ball:
		print("ERROR: Ball node is null in check_ball_out_of_bounds")
		return

	if ball.position.x < 0:
		ai_score += 1
		ball.reset_position()
		hit_count = 0
	elif ball.position.x > get_viewport().get_visible_rect().size.x:
		player_score += 1
		ball.reset_position()
		hit_count = 0

	# Check extra balls
	for i in range(extra_balls.size() - 1, -1, -1):
		var extra_ball = extra_balls[i]
		# TNT balls don't go out of bounds - they stay in game
		if extra_ball.is_tnt:
			continue

		if extra_ball.position.x < 0:
			ai_score += 1
			extra_ball.last_hit_paddle = null  # Clear state before freeing
			extra_ball.queue_free()
			extra_balls.remove_at(i)
		elif extra_ball.position.x > get_viewport().get_visible_rect().size.x:
			player_score += 1
			extra_ball.last_hit_paddle = null  # Clear state before freeing
			extra_ball.queue_free()
			extra_balls.remove_at(i)

func update_extra_balls():
	# Update collision for extra balls
	var main_ball = $Ball
	if not main_ball:
		print("ERROR: Main ball is null in update_extra_balls")
		return

	for i in range(extra_balls.size() - 1, -1, -1):
		if i >= extra_balls.size():
			continue
		var extra_ball = extra_balls[i]

		# Check collision with main ball
		if extra_ball and main_ball:
			var distance = extra_ball.position.distance_to(main_ball.position)
			if distance < 10:  # Balls collide when distance < 10
				if extra_ball.is_tnt and not extra_ball.is_exploding:
					extra_ball.explode()
				if main_ball.is_tnt and not main_ball.is_exploding:
					main_ball.explode()

		# Check ball-to-ball collisions (TNT explosions)
		for j in range(extra_balls.size()):
			if i != j and j < extra_balls.size():
				var other_ball = extra_balls[j]
				if other_ball and extra_ball:
					var distance_to_other = extra_ball.position.distance_to(other_ball.position)
					if distance_to_other < 10:  # Balls collide when distance < 10
						if extra_ball.is_tnt and not extra_ball.is_exploding:
							extra_ball.explode()
						if other_ball.is_tnt and not other_ball.is_exploding:
							other_ball.explode()

		# TNT balls don't collide with paddles - only with other balls
		if not extra_ball.is_tnt:
			var player_paddle = get_player_paddle()
			var ai_paddle = get_ai_paddle()
			var ball_rect = Rect2(extra_ball.position - Vector2(5, 5), Vector2(10, 10))

			# Check player paddle collision
			var paddle_rect = player_paddle.get_rect()
			if paddle_rect.intersects(ball_rect):
				# Only bounce if last hit was from AI (or null on first hit)
				if extra_ball.last_hit_paddle != "player":
					extra_ball.bounce(paddle_rect, "player")
					extra_ball.position.x = player_paddle.position.x + 10
					register_hit()

			# Check AI paddle collision
			paddle_rect = ai_paddle.get_rect()
			if paddle_rect.intersects(ball_rect):
				# Only bounce if last hit was from player (or null on first hit)
				if extra_ball.last_hit_paddle != "ai":
					extra_ball.bounce(paddle_rect, "ai")
					extra_ball.position.x = ai_paddle.position.x - 10
					register_hit()

func register_hit():
	hit_count += 1
	if hit_count % 3 == 0:
		spawn_extra_ball()

func handle_ball_explosion(tnt_ball):
	# Handle TNT ball explosion
	print("💥 EXPLOSION at position: %s" % tnt_ball.position)

	# Create explosion animation at TNT ball position
	create_explosion_animation(tnt_ball.position, tnt_ball.explosion_radius)

	# Check if main ball is in explosion radius
	var main_ball = $Ball
	var distance_to_main = tnt_ball.position.distance_to(main_ball.position)
	if distance_to_main <= tnt_ball.explosion_radius and main_ball != tnt_ball:
		print("  Main ball destroyed by explosion")
		main_ball.reset_position()

	# Remove all extra balls within explosion radius
	for i in range(extra_balls.size() - 1, -1, -1):
		if i < extra_balls.size():
			var ball = extra_balls[i]
			if ball and tnt_ball:
				var distance = tnt_ball.position.distance_to(ball.position)
				if distance <= tnt_ball.explosion_radius and ball != tnt_ball:
					print("  Ball destroyed by explosion")
					ball.last_hit_paddle = null  # Clear state before freeing
					ball.queue_free()
					extra_balls.remove_at(i)

	# Remove the TNT ball itself (but don't free the main ball - reset it instead)
	if tnt_ball == main_ball:
		# Main ball should never be freed, just reset
		print("  Main ball reset after explosion")
		tnt_ball.reset_position()
	else:
		# Extra balls are freed
		tnt_ball.last_hit_paddle = null  # Clear state before freeing
		tnt_ball.queue_free()
		if tnt_ball in extra_balls:
			extra_balls.erase(tnt_ball)

func create_explosion_animation(explosion_pos: Vector2, radius: float):
	# Create explosion particles for drawing-based animation (red fading to black)
	print("🎆 Creating explosion animation at %s with radius %f" % [explosion_pos, radius])

	# Create 16 particles radiating outward
	for i in range(16):
		var angle = (TAU / 16) * i
		var target_x = cos(angle) * radius * 4
		var target_y = sin(angle) * radius * 4

		var particle = {
			"start_pos": explosion_pos,
			"target_pos": explosion_pos + Vector2(target_x, target_y),
			"position": explosion_pos,
			"time": 0.0,
			"duration": 1.2
		}
		explosion_particles.append(particle)

	print("  Created 16 particles")
	print("  Explosion animation setup complete")

func spawn_extra_ball():
	# Create a CharacterBody2D node with Ball script
	var new_ball = CharacterBody2D.new()
	new_ball.set_script(Ball)
	new_ball.position = Vector2(400, 300)

	# Determine ball type: 40% pink, 25% TNT, 5% green, 30% normal
	var roll = randf()
	var is_special = false
	var is_tnt = false
	var is_green = false
	var ball_color = Color(1, 1, 1, 1)
	var label_text = ""

	if roll < 0.4:
		is_special = true
		ball_color = Color(1, 0.4, 0.7, 1)  # Pink
		print("✨ Special pink ball spawned!")
	elif roll < 0.65:
		is_tnt = true
		ball_color = Color(1, 0.2, 0.2, 1)  # Red
		label_text = "TNT"
		print("💣 TNT ball spawned!")
	elif roll < 0.7:
		is_green = true
		ball_color = Color(0.2, 1, 0.2, 1)  # Green
		print("⚡ Green speed ball spawned!")
	else:
		ball_color = Color(1, 1, 1, 1)  # White

	new_ball.is_special = is_special
	new_ball.is_tnt = is_tnt
	new_ball.is_green = is_green
	new_ball.color = ball_color

	# Add collision shape
	var collision = CollisionShape2D.new()
	var circle = CircleShape2D.new()
	circle.radius = 5.0
	collision.shape = circle
	new_ball.add_child(collision)

	# Add visual representation with color
	var visual = ColorRect.new()
	visual.size = Vector2(10, 10)
	visual.position = Vector2(-5, -5)
	visual.color = ball_color
	new_ball.add_child(visual)

	# Add TNT label if TNT ball
	if is_tnt:
		var label = Label.new()
		label.text = "T"
		label.position = Vector2(-3, -5)
		label.add_theme_font_size_override("font_size", 6)
		label.add_theme_color_override("font_color", Color(1, 1, 1, 1))
		new_ball.add_child(label)

	# Add to scene
	add_child(new_ball)
	new_ball.randomize_direction()
	extra_balls.append(new_ball)

	print("Extra ball spawned! Total balls: %d" % extra_balls.size())

func get_ball():
	return $Ball

func get_player_paddle():
	return $PlayerPaddle

func get_ai_paddle():
	return $AIPaddle
