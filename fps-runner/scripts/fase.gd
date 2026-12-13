extends Node3D

@onready var saida: Area3D = $Saida
@onready var porta: AnimatableBody3D = $Saida/Porta
@onready var som_porta: AudioStreamPlayer3D = $Saida/SomPorta

func _ready() -> void:
	
	saida.monitoring = false
	saida.body_entered.connect(_on_saida_body_entered)
	Jogo.fase_concluida.connect(_abrir_saida)
	Jogo.preparar_fase(get_tree().get_nodes_in_group("inimigos").size())
	
# Último esqueleto morreu: a porta desce e a saída passa a funcionar
func _abrir_saida() -> void:
	saida.set_deferred("monitoring", true)
	som_porta.play()
	var t := create_tween()
	t.tween_property(porta, "position:y", porta.position.y - 4.0, 1.2)


func _on_saida_body_entered(body: Node3D) -> void:
	if body.is_in_group("jogador"):
		Jogo.proxima_fase()
