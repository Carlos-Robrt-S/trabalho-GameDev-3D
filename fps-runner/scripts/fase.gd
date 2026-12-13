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


var saindo: bool = false


func _on_saida_body_entered(body: Node3D) -> void:
	if saindo:
		return
	if body.is_in_group("jogador") or body.is_in_group("Jogador"):
		saindo = true
		_cena_da_porta(body)

# Estilo Resident Evil: trava o controle, anda pra frente, escurece, troca
func _cena_da_porta(jogador: Node3D) -> void:
	jogador.set_physics_process(false)        # o jogador para de ler o teclado
	Engine.time_scale = 1.0                   # sem câmera lenta na cena

	# Direção: do jogador até o centro da saída, sem subir nem descer
	var alvo: Vector3 = (saida.get_node("CollisionShape3D") as Node3D).global_position
	var direcao: Vector3 = alvo - jogador.global_position
	direcao.y = 0
	direcao = direcao.normalized()
	var destino: Vector3 = alvo + direcao * 2.0

	var t := create_tween().set_ignore_time_scale(true)
	t.tween_property(jogador, "global_position:x", destino.x, 1.6)
	t.parallel().tween_property(jogador, "global_position:z", destino.z, 1.6)

	var proxima := Jogo.fase_atual + 2
	var texto := "Sala %d" % proxima
	if proxima > Jogo.FASES.size():
		texto = "A cripta está livre"
	await get_tree().create_timer(0.6, true, false, true).timeout
	await $Transicao.escurecer(texto)
	Jogo.proxima_fase()
