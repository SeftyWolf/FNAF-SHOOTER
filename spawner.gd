extends Node3D

@export var enemy_scene: PackedScene
@export var spawn_radius: float = 70
@export var spawn_count: int = 5
@export var ground_y: float = 1

func _input(event):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
			spawn_group()

func spawn_group():
	for i in spawn_count:
		spawn_enemy()

func spawn_enemy():

	var angle = randf() * TAU

	var spawn_pos = Vector3(
		cos(angle) * spawn_radius,
		ground_y,
		sin(angle) * spawn_radius
	)

	var enemy = enemy_scene.instantiate()

	get_tree().current_scene.add_child(enemy)

	enemy.global_position = spawn_pos
