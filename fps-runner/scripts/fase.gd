extends Node3D

@export var musica: AudioStream   # arraste a música da fase aqui no Inspetor

@onready var saida: Area3D = $Saida
@onready var porta: AnimatableBody3D = $Saida/Porta
@onready var som_porta: AudioStreamPlayer3D = $Saida/SomPorta


func _ready() -> void:
	saida.monitoring = false
	saida.body_entered.connect(_on_saida_body_entered)
	Jogo.fase_concluida.connect(_abrir_saida)
	Jogo.preparar_fase(_contar_inimigos())
	if musica:
		Musica.tocar(musica)


# Conta os esqueletos pelo grupo (aceita "inimigos" ou "Inimigos")
func _contar_inimigos() -> int:
	var tree := get_tree()
	return maxi(tree.get_nodes_in_group("inimigos").size(), tree.get_nodes_in_group("Inimigos").size())


# Último esqueleto morreu: a porta desce e a saída passa a funcionar
func _abrir_saida() -> void:
	saida.set_deferred("monitoring", true)
	if som_porta.stream:
		som_porta.play()
	var t := create_tween()
	t.tween_property(porta, "position:y", porta.position.y - 4.0, 1.2)


func _on_saida_body_entered(body: Node3D) -> void:
	if body.is_in_group("jogador") or body.is_in_group("Jogador"):
		Jogo.proxima_fase()
