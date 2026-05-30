extends CharacterBody3D

enum CharacterType {
	FREDDY,
	BONNIE,
	CHICA,
	FOXY
}

var current_character = CharacterType.FREDDY

var speed = 5




@onready var mesh = $MeshInstance3D
@export var bullet_scene : PackedScene
@export var lob_bullet_scene : PackedScene
@onready var hook_mesh = $HookVisualizer/MeshInstance3D
@onready var claw_mesh = $ClawVisualizer/MeshInstance3D
@onready var camera = $"../Camera3D"

func _ready():
	hook_mesh.visible = false
	claw_mesh.visible = false
	set_character(CharacterType.FREDDY)


var attack_cooldown = 0.15
var shoot_timer = 0.0

var use_hook = true


func _physics_process(delta):

	# Squash effect
	if scale.y >= 1:
		scale.y -= delta * 10


	# Character switching
	if Input.is_key_pressed(KEY_1):
		set_character(CharacterType.FREDDY)

	if Input.is_key_pressed(KEY_2):
		set_character(CharacterType.BONNIE)

	if Input.is_key_pressed(KEY_3):
		set_character(CharacterType.CHICA)

	if Input.is_key_pressed(KEY_4):
		set_character(CharacterType.FOXY)


	# Movement
	var direction = Vector3.ZERO

	if Input.is_action_pressed("ui_right"):
		direction.x += 1

	if Input.is_action_pressed("ui_left"):
		direction.x -= 1

	if Input.is_action_pressed("ui_up"):
		direction.z -= 1

	if Input.is_action_pressed("ui_down"):
		direction.z += 1

	direction = direction.normalized()

	velocity.x = direction.x * speed
	velocity.z = direction.z * speed

	move_and_slide()


	# Mouse aiming
	rotate_to_mouse()


	# Attack timer
	shoot_timer -= delta

	if Input.is_action_pressed("shoot") and shoot_timer <= 0:

		attack()

		shoot_timer = attack_cooldown


	# Camera follow
	camera.global_position.x = global_position.x
	camera.global_position.z = global_position.z + 7


func attack():

	match current_character:

		CharacterType.FREDDY:
			shoot()

		CharacterType.BONNIE:
			shoot_spread()

		CharacterType.CHICA:
			shoot_lob()

		CharacterType.FOXY:
			foxy_attack()


func set_character(character):

	current_character = character

	var material = StandardMaterial3D.new()

	match character:

		CharacterType.FREDDY:
			attack_cooldown = 0.15
			speed = 5.0
			material.albedo_color = Color.BROWN

		CharacterType.BONNIE:
			attack_cooldown = 0.5
			speed = 5.5
			material.albedo_color = Color.PURPLE

		CharacterType.CHICA:
			attack_cooldown = 1.15
			speed = 4.5
			material.albedo_color = Color.YELLOW

		CharacterType.FOXY:
			attack_cooldown = 0.10
			speed = 6.0
			material.albedo_color = Color.RED

	mesh.material_override = material


func rotate_to_mouse():

	var mouse_pos = get_viewport().get_mouse_position()

	var ray_origin = camera.project_ray_origin(mouse_pos)
	var ray_direction = camera.project_ray_normal(mouse_pos)

	var plane = Plane(Vector3.UP, global_position.y)

	var mouse_position = plane.intersects_ray(ray_origin, ray_direction)

	if mouse_position:
		look_at(mouse_position, Vector3.UP)


func shoot():

	var bullet = bullet_scene.instantiate()

	get_parent().add_child(bullet)

	bullet.global_position = global_position
	bullet.rotation = rotation

	bullet.damage = 10


func shoot_spread():

	var angles = [-20, -10, 0, 10, 20]

	for angle in angles:

		var bullet = bullet_scene.instantiate()

		get_parent().add_child(bullet)

		bullet.global_position = global_position
		bullet.rotation = rotation

		bullet.rotate_y(deg_to_rad(angle))

		bullet.damage = 7


func shoot_lob():

	var bullet = lob_bullet_scene.instantiate()

	get_parent().add_child(bullet)

	bullet.global_position = global_position

	bullet.velocity = -transform.basis.z * 5

	bullet.velocity.y = 10

	scale.y = 3


func foxy_attack():

	print("FOXY ATTACK")

	if use_hook:
		hook_attack()
	else:
		claw_attack()

	use_hook = !use_hook
	
func hook_attack():

	print("HOOK")

	hook_mesh.visible = true

	await get_tree().create_timer(0.1).timeout

	hook_mesh.visible = false


func claw_attack():

	print("CLAW")

	claw_mesh.visible = true

	await get_tree().create_timer(0.1).timeout

	claw_mesh.visible = false
