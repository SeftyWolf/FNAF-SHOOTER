extends Area3D

var speed = 15
var lifetime = 1
var damage = 10

var pierces = 0

func _physics_process(delta):

	position -= transform.basis.z * speed * delta

	lifetime -= delta

	if lifetime <= 0:
		queue_free()

func _on_body_entered(body):

	if body.is_in_group("enemy"):

		if body.has_method("take_damage"):
			body.take_damage(damage)

		if pierces > 0:
			pierces -= 1
		else:
			queue_free()
