extends RigidBody3D

func _ready() -> void:
	# apaga o pedaço do chão depois de 4s
	get_tree().create_timer(4.0, false).timeout.connect(queue_free)
