extends Area3D

var speed = 15
var lifetime = 1
var damage

func _physics_process(delta):

	# move bullet
	position -= transform.basis.z * speed * delta

	# countdown timer
	lifetime -= delta

	# delete bullet
	if lifetime <= 0:
		queue_free()
		
		# This function must be connected to the Area3D's body_entered signal
func _on_body_entered(body):

	if body.is_in_group("enemy"):

		if body.has_method("take_damage"):
			body.take_damage(damage)
			

	queue_free()
