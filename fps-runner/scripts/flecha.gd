extends Area3D

@export var velocidade: float = 18.0
@export var tempo_vida: float = 4.0

func _ready() -> void:
	body_entered.connect(_ao_bater_em_corpo)
	get_tree().create_timer(tempo_vida).timeout.connect(queue_free)

func _physics_process(delta: float) -> void:
	position -= transform.basis.z * velocidade * delta

func _ao_bater_em_corpo(body: Node3D) -> void:
	if body.is_in_group("inimigos"):
		return

	if body.is_in_group("jogador"):
		if body.has_method("morrer"):
			body.morrer()
		elif body.has_method("receber_dano"):
			body.receber_dano(1)

	queue_free()
