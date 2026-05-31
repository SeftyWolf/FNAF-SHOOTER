extends CharacterBody3D

var player
var target_position : Vector3

var travel_time := 0.65
var timer := 0.0

var hit_radius := 0.75
var damage := 25
var explosion_radius := 3.0
var arc_height := 3.0

func _ready():
	if player == null:
		push_error("Bomb has no player reference!")
		return

	global_position = player.global_position

func _physics_process(delta):

	if player == null:
		return

	for enemy in get_tree().get_nodes_in_group("enemy"):

		if !is_instance_valid(enemy):
			continue

		if global_position.distance_to(enemy.global_position) <= hit_radius:
			explode()
			return

	timer += delta

	var t = timer / travel_time

	if t >= 1.0:

		global_position = target_position

		explode()

		return

	global_position = player.global_position.lerp(
		target_position,
		t
	)

	global_position.y += sin(t * PI) * arc_height

func explode():

	for enemy in get_tree().get_nodes_in_group("enemy"):

		if !is_instance_valid(enemy):
			continue

		var distance = global_position.distance_to(
			enemy.global_position
		)

		if distance <= explosion_radius:

			enemy.take_damage(damage)

	queue_free()
