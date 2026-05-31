extends CharacterBody3D

var speed = 4.5
var health = 40

var stun_timer = 0.0
var knockback = Vector3.ZERO

var player

func _ready():
	player = get_tree().get_first_node_in_group("player")

func _physics_process(delta):

	if stun_timer > 0:
		stun_timer -= delta
		velocity = knockback
	else:
		if player:
			var direction = (player.global_position - global_position).normalized()

			# 👉 make enemy face player (Y axis only)
			var look_pos = player.global_position
			look_pos.y = global_position.y
			look_at(look_pos, Vector3.UP)

			velocity = direction * speed + knockback

	knockback = knockback.move_toward(Vector3.ZERO, 50 * delta)

	move_and_slide()

func take_damage(amount):
	health -= amount
	if health <= 0:
		queue_free()

func stun(time):
	stun_timer = time

func apply_knockback(force):
	knockback = force
