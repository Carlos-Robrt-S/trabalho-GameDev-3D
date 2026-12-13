extends RigidBody3D

func _ready() -> void:
	contact_monitor = true
	max_contacts_reported = 50

func _on_body_entered(body: Node) -> void:
	if body.is_in_group("Inimigos"):
		print ("Acertou")
		body.morrer()
	
	queue_free()
