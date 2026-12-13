extends Node3D

@export var velocidade: float = 0.15   # radianos por segundo

func _process(delta: float) -> void:
	rotate_y(velocidade * delta)
