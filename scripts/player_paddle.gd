extends Area2D

@export var speed = 400

func _ready():
	position.y = get_viewport().get_visible_rect().size.y / 2

func _physics_process(delta):
	var game = get_parent()
	if game and game.game_over:
		return  # Stop processing when game is over

	if Input.is_action_pressed("ui_up"):
		move_up()
	if Input.is_action_pressed("ui_down"):
		move_down()

	check_collision()

func move_up():
	position.y = max(position.y - speed * get_physics_process_delta_time(), 50)

func move_down():
	var viewport_height = get_viewport().get_visible_rect().size.y
	position.y = min(position.y + speed * get_physics_process_delta_time(), viewport_height - 50)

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
		# Only bounce if last hit was from AI (or null on first hit)
		if main_ball.last_hit_paddle != "player":
			main_ball.bounce(paddle_rect, "player")
			main_ball.position.x = position.x + 10
			game.register_hit()

	# Check collision with extra balls (non-TNT only)
	var extra_balls = game.extra_balls
	for i in range(extra_balls.size() - 1, -1, -1):
		if i >= extra_balls.size():
			continue
		var ball = extra_balls[i]

		if ball and not ball.is_tnt:
			if paddle_rect.intersects(Rect2(ball.position - Vector2(5, 5), Vector2(10, 10))):
				# Only bounce if last hit was from AI (or null on first hit)
				if ball.last_hit_paddle != "player":
					ball.bounce(paddle_rect, "player")
					ball.position.x = position.x + 10
					game.register_hit()
