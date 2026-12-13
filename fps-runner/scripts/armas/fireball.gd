extends RigidBody3D

func _ready() -> void:
	contact_monitor = true
	max_contacts_reported = 50

func _on_body_entered(body: Node3D) -> void:
	$AnimationPlayer.play("explosao")
	$Timer.start()
	linear_velocity = Vector3.ZERO
	
	if body.is_in_group("Inimigos") and body.has_method("morrer"):
		body.morrer()

func _on_timer_timeout() -> void:
	queue_free()
