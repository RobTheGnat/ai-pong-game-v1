extends Area2D

@export var speed = 300
@export var reaction_delay = 0.1

var time_since_last_reaction = 0.0
var target_y = 300

func _ready():
	position.y = get_viewport().get_visible_rect().size.y / 2

func _physics_process(delta):
	var game = get_parent()
	if game and game.game_over:
		return  # Stop processing when game is over

	time_since_last_reaction += delta

	if time_since_last_reaction >= reaction_delay:
		update_target()
		time_since_last_reaction = 0.0

	move_towards_target(delta)
	check_collision()

func update_target():
	var game = get_parent()
	if not game:
		return

	var main_ball = game.get_ball()
	if not main_ball:
		return

	# Collect all eligible balls (skip TNT balls, only consider balls moving toward AI)
	var eligible_balls = []

	# Add main ball if it's moving toward AI (positive x direction)
	if main_ball.direction.x > 0:
		eligible_balls.append(main_ball)

	# Add extra balls (except TNT) that are moving toward AI
	var extra_balls = game.extra_balls
	for ball in extra_balls:
		if ball and not ball.is_tnt and ball.direction.x > 0:
			eligible_balls.append(ball)

	# Find the ball closest to AI paddle (will reach fastest)
	if eligible_balls.size() > 0:
		var closest_ball = eligible_balls[0]
		var closest_distance = closest_ball.position.x

		for ball in eligible_balls:
			if ball.position.x > closest_distance:
				closest_distance = ball.position.x
				closest_ball = ball

		target_y = closest_ball.position.y
	else:
		# No balls coming toward AI, move to center and wait
		var viewport_height = get_viewport().get_visible_rect().size.y
		target_y = viewport_height / 2

func move_towards_target(delta):
	var distance = target_y - position.y
	var viewport_height = get_viewport().get_visible_rect().size.y

	if abs(distance) > 5:
		if distance > 0:
			position.y = min(position.y + speed * delta, viewport_height - 50)
		else:
			position.y = max(position.y - speed * delta, 50)

func get_rect():
	return Rect2(position - Vector2(7.5, 40), Vector2(15, 80))

func check_collision():
	var game = get_parent()
	if not game:
		return

	var main_ball = game.get_ball()
	if not main_ball:
		return

	var paddle_rect = get_rect()

	# Check collision with main ball
	if paddle_rect.intersects(Rect2(main_ball.position - Vector2(5, 5), Vector2(10, 10))):
		# Only bounce if last hit was from player (or null on first hit)
		if main_ball.last_hit_paddle != "ai":
			main_ball.bounce(paddle_rect, "ai")
			main_ball.position.x = position.x - 10
			game.register_hit()

	# Check collision with extra balls (non-TNT only)
	var extra_balls = game.extra_balls
	for i in range(extra_balls.size() - 1, -1, -1):
		if i >= extra_balls.size():
			continue
		var ball = extra_balls[i]

		if ball and not ball.is_tnt:
			if paddle_rect.intersects(Rect2(ball.position - Vector2(5, 5), Vector2(10, 10))):
				# Only bounce if last hit was from player (or null on first hit)
				if ball.last_hit_paddle != "ai":
					ball.bounce(paddle_rect, "ai")
					ball.position.x = position.x - 10
					game.register_hit()
