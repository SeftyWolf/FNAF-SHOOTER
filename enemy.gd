extends CharacterBody3D

var speed = 4.0
var health = 67

var player

func _ready():
	player = get_tree().get_first_node_in_group("player")

func _physics_process(delta):

	if player:

		var direction = (player.global_position - global_position).normalized()

		velocity = direction * speed

		move_and_slide()


func take_damage(amount):

	health -= amount

	if health <= 0:
		queue_free()
