extends RigidBody3D

func _ready() -> void:
	contact_monitor = true
	max_contacts_reported = 50

func _on_body_entered(body: Node) -> void:
	$AnimationPlayer.play("explosao")
	$Timer.start()
	linear_velocity = Vector3.ZERO


func _on_timer_timeout() -> void:
	queue_free()
