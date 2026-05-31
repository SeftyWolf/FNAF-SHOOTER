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

@onready var stamina_bar = $"../CanvasLayer/staminabar"

@onready var hook_mesh = $HookVisualizer/MeshInstance3D
@onready var claw_mesh = $ClawVisualizer/MeshInstance3D
@onready var hook_area = $HookVisualizer/Area3D
@onready var claw_area = $ClawVisualizer/Area3D

@onready var hook_visualizer = $HookVisualizer
@onready var claw_visualizer = $ClawVisualizer

var hook_original_transform: Transform3D
var claw_original_transform: Transform3D

@onready var camera = $"../Camera3D"

@export var arena_center = Vector3.ZERO
@export var arena_radius = 45
@export var camera_height = 12.0
@export var camera_smooth = 8.0
@export var camera_offset = Vector2(0, 7)

var attack_cooldown = 0.15
var shoot_timer = 0.0

var use_hook = true
var attacking = false

var base_speed = 5.0
var sprint_bonus = 3

var stamina = 100.0
var can_sprint = true

var ultimate_active = false
var ultimate_time = 0.0
var ultimate_duration = 7.0


func _ready():
	hook_visualizer.visible = false
	claw_visualizer.visible = false

	hook_original_transform = hook_visualizer.transform
	claw_original_transform = claw_visualizer.transform

	set_character(CharacterType.FREDDY)

	var bomb = lob_bullet_scene.instantiate()
	add_child(bomb)
	await get_tree().create_timer(0.1).timeout
	bomb.queue_free()


func _physics_process(delta):

# Convert stamina (0 to 100) into a percentage (0.0 to 1.0)
	var stamina_pct = stamina / 100.0
	
	# Set the scale directly
	stamina_bar.scale.x = stamina_pct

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

	direction = direction.normalized()

	var current_speed = base_speed

	var foxy_is_basic_attacking = (current_character == CharacterType.FOXY and Input.is_action_pressed("shoot") and not ultimate_active)

	var sprinting = Input.is_action_pressed("stamina_run") and can_sprint and direction.length() > 0 and not foxy_is_basic_attacking

	if sprinting:
		stamina -= 45 * delta
		current_speed = base_speed + sprint_bonus
		if stamina <= 0:
			stamina = 0
			can_sprint = false
	else:
		stamina += 20 * delta
		if stamina >= 100:
			stamina = 100
			can_sprint = true

	if foxy_is_basic_attacking:
		current_speed *= 0.5

	velocity.x = direction.x * current_speed
	velocity.z = direction.z * current_speed

	move_and_slide()

	rotate_to_mouse()

	shoot_timer -= delta

	if Input.is_action_pressed("shoot") and shoot_timer <= 0:
		attack()
		shoot_timer = attack_cooldown

	if Input.is_action_just_pressed("ultimate") and !ultimate_active:
		start_ultimate()

	if ultimate_active:
		ultimate_time -= delta
		if ultimate_time <= 0:
			end_ultimate()

	if ultimate_active and current_character == CharacterType.FOXY:

		var time = Time.get_ticks_msec() / 1000.0
		var radius = 1
		var speed = 16

		var angle = time * speed

		# same direction spin
		var hook_offset = Vector3(
			cos(angle) * radius,
			0,
			sin(angle) * radius
		)

		var claw_offset = Vector3(
			cos(angle + PI) * radius,
			0,
			sin(angle + PI) * radius
		)

		hook_visualizer.global_position = global_position + hook_offset
		claw_visualizer.global_position = global_position + claw_offset

		# optional: face outward
		hook_visualizer.look_at(global_position, Vector3.UP)
		claw_visualizer.look_at(global_position, Vector3.UP)

		hook_visualizer.scale = Vector3(1, 1, 1)
		claw_visualizer.scale = Vector3(1, 1, 1)

	update_camera(delta)

func rotate_to_mouse():

	var mouse_pos = get_viewport().get_mouse_position()

	var ray_origin = camera.project_ray_origin(mouse_pos)
	var ray_direction = camera.project_ray_normal(mouse_pos)

	var plane = Plane(Vector3.UP, global_position.y)

	var mouse_position = plane.intersects_ray(ray_origin, ray_direction)

	if mouse_position:
		look_at(mouse_position, Vector3.UP)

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

	if current_character == CharacterType.FOXY:
		hook_visualizer.visible = true
		claw_visualizer.visible = true


func end_ultimate():
	ultimate_active = false
	hook_visualizer.visible = false
	claw_visualizer.visible = false
	hook_visualizer.transform = hook_original_transform
	claw_visualizer.transform = claw_original_transform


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
			attack_cooldown = 0.05
			base_speed = 6.0
			material.albedo_color = Color.RED

	mesh.material_override = material


func shoot():

	var bullet = bullet_scene.instantiate()
	get_parent().add_child(bullet)
	bullet.global_position = global_position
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
		bullet.global_position = global_position
		bullet.rotation = rotation
		bullet.rotate_y(deg_to_rad(angle))
		bullet.damage = 7
		
		if ultimate_active:
			attack_cooldown = 0.25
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

	if ultimate_active:
		bomb.damage = 35
		bomb.explosion_radius = 9.0
		bomb.scale = bomb.scale * 1.5
	else:
		bomb.damage = 25
		bomb.explosion_radius = 3.0
		bomb.scale = bomb.scale * 1.0

	get_parent().add_child(bomb)

func get_mouse_world_position():

	var mouse_pos = get_viewport().get_mouse_position()

	var ray_origin = camera.project_ray_origin(mouse_pos)
	var ray_direction = camera.project_ray_normal(mouse_pos)

	var plane = Plane(Vector3.UP, global_position.y)

	return plane.intersects_ray(ray_origin, ray_direction)

func foxy_attack():

	if attacking:
		return

	attacking = true

	if ultimate_active:
		await parallel_foxy_attack()
	else:
		if use_hook:
			await hook_attack()
		else:
			await claw_attack()

		use_hook = !use_hook

	attacking = false


func parallel_foxy_attack():

	hook_visualizer.visible = true
	claw_visualizer.visible = true

	damage_area(hook_area, 10, true)
	damage_area(claw_area, 5, false)

	await get_tree().create_timer(0.1).timeout

	hook_visualizer.visible = false
	claw_visualizer.visible = false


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

	hook_visualizer.visible = true
	damage_area(hook_area, 10, true)

	await get_tree().create_timer(0.1).timeout
	hook_visualizer.visible = false


func claw_attack():

	claw_visualizer.visible = true
	damage_area(claw_area, 5, false)

	await get_tree().create_timer(0.1).timeout
	claw_visualizer.visible = false
