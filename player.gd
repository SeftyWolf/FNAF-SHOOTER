extends CharacterBody3D

enum CharacterType {
	FREDDY,
	BONNIE,
	CHICA,
	FOXY
}

var current_character = CharacterType.FREDDY
var camera_frozen = false

@onready var mesh = $MeshInstance3D
@export var bullet_scene : PackedScene
@export var lob_bullet_scene : PackedScene

@onready var stamina_label = $"../CanvasLayer/StaminaLabel"
@onready var hook_mesh = $HookVisualizer/MeshInstance3D
@onready var claw_mesh = $ClawVisualizer/MeshInstance3D
@onready var hook_area = $HookVisualizer/Area3D
@onready var claw_area = $ClawVisualizer/Area3D

@onready var camera = $"../Camera3D"

@export var arena_center = Vector3.ZERO
@export var arena_radius = 45
@export var camera_height = 12.0
@export var camera_smooth = 8.0
@export var camera_offset = Vector2(0, 7)

var attack_cooldown = 0.15
var shoot_timer = 0.0
var use_hook = true
var base_speed = 5.0
var speed = 5.0

var sprint_bonus = 3

var stamina = 100.0
var can_sprint = true

var ultimate_active = false
var ultimate_time = 0.0
var ultimate_duration = 7.0


func _ready():
	hook_mesh.visible = false
	claw_mesh.visible = false
	set_character(CharacterType.FREDDY)

	var bomb = lob_bullet_scene.instantiate()
	add_child(bomb)
	bomb.queue_free()
	

func _physics_process(delta):

	stamina_label.text = "Stamina: " + str(int(stamina))

	if scale.y >= 1:
		scale.y -= delta * 10

	if Input.is_key_pressed(KEY_1):
		set_character(CharacterType.FREDDY)

	if Input.is_key_pressed(KEY_2):
		set_character(CharacterType.BONNIE)

	if Input.is_key_pressed(KEY_3):
		set_character(CharacterType.CHICA)

	if Input.is_key_pressed(KEY_4):
		set_character(CharacterType.FOXY)

	var direction = Vector3.ZERO

	if Input.is_action_pressed("ui_right"):
		direction.x += 1
	if Input.is_action_pressed("ui_left"):
		direction.x -= 1
	if Input.is_action_pressed("ui_up"):
		direction.z -= 1
	if Input.is_action_pressed("ui_down"):
		direction.z += 1
		
	var target_speed = base_speed

	if Input.is_action_pressed("stamina_run") and can_sprint and direction.length() > 0:

		stamina -= 45 * delta

		speed = base_speed + sprint_bonus

		if stamina <= 0:
			stamina = 0
			can_sprint = false

	else:

		speed = base_speed
		stamina += 20 * delta

		if stamina >= 100:
			stamina = 100
			can_sprint = true
		
	if current_character == CharacterType.FOXY and Input.is_action_pressed("shoot"):
		speed *= 0.5
		
	direction = direction.normalized()

	velocity.x = direction.x * speed
	velocity.z = direction.z * speed

	move_and_slide()

	rotate_to_mouse()

	shoot_timer -= delta

	if Input.is_action_pressed("shoot") and shoot_timer <= 0:
		attack()
		shoot_timer = attack_cooldown
		
		if current_character == CharacterType.FOXY:
			can_sprint = !Input.is_action_pressed("shoot") and stamina > 0


	if Input.is_action_just_pressed("ultimate") and !ultimate_active:
		start_ultimate()
	
	if ultimate_active:

		ultimate_time -= delta

	if ultimate_time <= 0:
		end_ultimate()
	
	update_camera(delta)

func update_camera(delta):

	if camera_frozen:
		camera.look_at(global_position, Vector3.UP)
		return

	var target = global_position + Vector3(camera_offset.x, 0, camera_offset.y)

	var offset = Vector2(target.x - arena_center.x, target.z - arena_center.z)

	if offset.length() > arena_radius:
		offset = offset.normalized() * arena_radius

	var final_pos = Vector3(arena_center.x + offset.x, camera_height, arena_center.z + offset.y)

	camera.global_position = camera.global_position.lerp(final_pos, camera_smooth * delta)

func start_ultimate():

	ultimate_active = true
	ultimate_time = ultimate_duration

func end_ultimate():

	ultimate_active = false
	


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
			base_speed = 5.0
			material.albedo_color = Color.BROWN

		CharacterType.BONNIE:
			attack_cooldown = 0.5
			base_speed = 5.5
			material.albedo_color = Color.PURPLE

		CharacterType.CHICA:
			attack_cooldown = 1.15
			base_speed = 4.5
			material.albedo_color = Color.YELLOW

		CharacterType.FOXY:
			attack_cooldown = 0.10
			base_speed = 6.0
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

func get_mouse_world_position():

	var mouse_pos = get_viewport().get_mouse_position()

	var ray_origin = camera.project_ray_origin(mouse_pos)
	var ray_direction = camera.project_ray_normal(mouse_pos)

	var plane = Plane(Vector3.UP, global_position.y)

	return plane.intersects_ray(ray_origin, ray_direction)

func shoot():

	var bullet = bullet_scene.instantiate()
	get_parent().add_child(bullet)

	var spawn_offset = -global_transform.basis.z * 1

	bullet.global_position = global_position + spawn_offset
	bullet.rotation = rotation

	if ultimate_active:

		bullet.damage = 35
		bullet.speed = 3
		bullet.lifetime = 1.25
		bullet.pierces = 999
		bullet.scale *= 2.5

		attack_cooldown = 1

	else:

		bullet.damage = 10

		attack_cooldown = 0.15

func shoot_spread():
	var angles = [-20, -10, 0, 10, 20]

	for angle in angles:

		var bullet = bullet_scene.instantiate()
		get_parent().add_child(bullet)

		var spawn_offset = -global_transform.basis.z * 1

		bullet.global_position = global_position + spawn_offset
		bullet.rotation = rotation
		bullet.rotate_y(deg_to_rad(angle))
		bullet.damage = 7
		
		
		if ultimate_active:
			attack_cooldown = 0.15
			bullet.speed = 17
			bullet.lifetime = 1.25
		else:
			attack_cooldown = 0.5
		

func shoot_lob():
	

	var mouse_pos = get_mouse_world_position()

	if mouse_pos == null:
		return

	var direction = mouse_pos - global_position
	direction.y = 0

	var max_range = 10.0

	if direction.length() > max_range:
		direction = direction.normalized() * max_range

	var target_pos = global_position + direction

	var bomb = lob_bullet_scene.instantiate()

	bomb.player = self
	bomb.global_position = global_position
	bomb.target_position = target_pos

	get_parent().add_child(bomb)

	scale.y = 3

func foxy_attack():

	if use_hook:
		hook_attack()
	else:
		claw_attack()

	use_hook = !use_hook

func damage_area(area, damage, is_hook):

	for body in area.get_overlapping_bodies():

		if body.has_method("take_damage"):
			body.take_damage(damage)

			if is_hook and body.has_method("stun"):
				body.stun(0.05)

			elif not is_hook and body.has_method("apply_knockback"):

				var direction = (body.global_position - global_position).normalized()
				body.apply_knockback(direction * 2)

func hook_attack():

	hook_mesh.visible = true
	damage_area(hook_area, 10, true)

	await get_tree().create_timer(0.1).timeout
	hook_mesh.visible = false

func claw_attack():

	claw_mesh.visible = true
	damage_area(claw_area, 5, false)

	await get_tree().create_timer(0.1).timeout
	claw_mesh.visible = false
