extends CharacterBody2D

@export var speed = 300
@export var max_speed = 400

var direction = Vector2(1, 1).normalized()
var last_hit_paddle = null  # Prevent multiple hits by same paddle
var is_special = false  # Pink ball with speed changes
var is_tnt = false  # TNT ball that explodes
var is_green = false  # Green ball that speeds up
var color = Color(1, 1, 1, 1)  # White by default
var speed_change_timer = 0.0
var speed_change_interval = 3.0
var explosion_radius = 20.0
var is_exploding = false
var is_speed_boosted = false  # Green ball speed boost flag
var is_main_ball = false  # True if this is the main game ball (not an extra spawned ball)

func _ready():
	randomize_direction()

func _physics_process(delta):
	velocity = direction * speed
	position += velocity * delta
	check_bounds()

	# Special ball speed changes every 3 seconds
	if is_special:
		speed_change_timer += delta
		if speed_change_timer >= speed_change_interval:
			speed_change_timer = 0.0
			randomize_speed()

func randomize_direction():
	# Ensure angle is > 20 degrees from horizontal AND vertical
	# sin(20°) ≈ 0.342 - both X and Y must be >= this value
	var min_angle = sin(deg_to_rad(20.0))

	var valid_direction = false
	while not valid_direction:
		direction = Vector2(randf_range(-1, 1), randf_range(-1, 1)).normalized()

		# Check if BOTH X and Y components are large enough
		# This prevents going straight left/right/up/down
		if abs(direction.x) >= min_angle and abs(direction.y) >= min_angle:
			valid_direction = true

	# Randomize X direction
	if randf() > 0.5:
		direction.x = abs(direction.x)
	else:
		direction.x = -abs(direction.x)

func check_bounds():
	var viewport_size = get_viewport().get_visible_rect().size
	# Bounce off top/bottom borders (10 pixel thickness)
	if position.y < 10 or position.y > viewport_size.y - 10:
		direction.y *= -1
		position.y = clamp(position.y, 10, viewport_size.y - 10)

	# TNT balls also bounce off left/right borders (but main ball can go out of bounds)
	if is_tnt and not is_main_ball:
		if position.x < 10 or position.x > viewport_size.x - 10:
			direction.x *= -1
			position.x = clamp(position.x, 10, viewport_size.x - 10)

func reset_position():
	position = get_viewport().get_visible_rect().size / 2
	randomize_direction()
	speed = 300
	last_hit_paddle = null  # Clear paddle state on reset

func bounce(paddle_rect, paddle_id = null):
	direction.x *= -1
	speed = min(speed + 20, max_speed)
	last_hit_paddle = paddle_id

	# Green ball speed boost
	if is_green and not is_speed_boosted:
		apply_speed_boost(paddle_id)

func apply_speed_boost(paddle_id):
	# Green ball: boost speed and go straight across
	is_speed_boosted = true
	speed = 650  # Lightning fast
	# Minimize Y component to go mostly straight
	direction.y = 0.1 if randf() > 0.5 else -0.1
	direction = direction.normalized()
	print("⚡ Green ball boosted! Heading straight to opposite end!")

func randomize_speed():
	# Random speed change between 250 and 400
	speed = randi_range(250, 400)

func explode():
	# TNT ball explosion
	if is_tnt and not is_exploding:
		is_exploding = true
		# Notify parent to handle explosion
		var parent = get_parent()
		if parent and parent.has_method("handle_ball_explosion"):
			parent.handle_ball_explosion(self)
