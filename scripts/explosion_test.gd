extends Node2D

var particles = []

var frame_count = 0

func _ready():
	print("\n✓ EXPLOSION TEST SCENE READY")
	print("Triggering explosion in 2 seconds...\n")

	# Trigger explosion automatically
	await get_tree().create_timer(2.0).timeout
	trigger_explosion(Vector2(400, 300))

	# Keep triggering every 3 seconds
	while true:
		await get_tree().create_timer(3.0).timeout
		trigger_explosion(Vector2(400, 300))

func _process(delta):
	frame_count += 1
	if frame_count == 1:
		print("✓ _process() is being called")

	# Update particles
	for particle in particles:
		particle.time += delta
		var progress = particle.time / particle.duration
		particle.position = particle.start_pos.lerp(particle.target_pos, progress)

	# Remove finished particles
	particles = particles.filter(func(p): return p.time < p.duration)

	if particles.size() > 0:
		queue_redraw()

func _draw():
	# Draw all particles
	for particle in particles:
		var progress = particle.time / particle.duration
		var alpha = 1.0 - progress
		var particle_scale = 1.0 - (progress * 0.7)

		# Red fading to black
		var red = 1.0 - progress  # Starts at 1.0 (red), goes to 0.0 (black)
		var color = Color(red, 0, 0, alpha)  # Red to black
		var radius = 10 * particle_scale

		draw_circle(particle.position, radius, color)

func trigger_explosion(explosion_pos: Vector2):
	print("\n💥 EXPLOSION at %s" % explosion_pos)

	# Create 16 particles radiating outward
	for i in range(16):
		var angle = (TAU / 16) * i
		var target_x = cos(angle) * 80  # Travel 80 pixels
		var target_y = sin(angle) * 80

		var particle = {
			"start_pos": explosion_pos,
			"target_pos": explosion_pos + Vector2(target_x, target_y),
			"position": explosion_pos,
			"time": 0.0,
			"duration": 1.0
		}
		particles.append(particle)
		print("  Created particle %d" % (i + 1))

	print("Total particles: %d" % particles.size())
