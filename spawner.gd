extends Node3D

@export var enemy_scene: PackedScene
@export var spawn_radius: float = 25.0
@export var spawn_count: int = 5
@export var ground_y: float = 0.0

func _input(event):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
			spawn_group()

func spawn_group():
	for i in spawn_count:
		spawn_enemy()

func spawn_enemy():
	var angle = randf() * TAU

	# 🔥 FIX: ALWAYS on edge
	var dist = spawn_radius

	var offset = Vector3(
		cos(angle) * dist,
		0,
		sin(angle) * dist
	)

	var cam = get_viewport().get_camera_3d()
	if cam == null:
		return

	var spawn_pos = cam.global_position + offset
	spawn_pos.y = ground_y

	var enemy = enemy_scene.instantiate()
	get_tree().current_scene.add_child(enemy)
	enemy.global_position = spawn_pos
