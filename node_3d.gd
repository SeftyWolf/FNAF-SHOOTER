extends Node3D


func _process(delta):

	var camera = get_viewport().get_camera_3d()

	if camera:
		look_at(
			Vector3(
				camera.global_position.x,
				global_position.y,
				camera.global_position.z
			),
			Vector3.UP
		)
