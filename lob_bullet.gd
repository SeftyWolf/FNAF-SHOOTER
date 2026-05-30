extends CharacterBody3D

var gravity = 20.0

var damage = 35
var explosion_radius = 3.0

func _physics_process(delta):

	velocity.y -= gravity * delta

	move_and_slide()

	if get_slide_collision_count() > 0:
		explode()
		queue_free()

func explode():

	for enemy in get_tree().get_nodes_in_group("enemy"):

		var distance = global_position.distance_to(enemy.global_position)

		if distance <= explosion_radius:

			enemy.take_damage(damage)
			queue_free()
