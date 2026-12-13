extends Node3D

@export var musica: AudioStream   # arraste a música da fase aqui no Inspetor

@onready var saida: Area3D = $Saida
@onready var porta: AnimatableBody3D = $Saida/Porta
@onready var som_porta: AudioStreamPlayer3D = $Saida/SomPorta


func _ready() -> void:
	saida.monitoring = false
	saida.body_entered.connect(_on_saida_body_entered)
	Jogo.fase_concluida.connect(_abrir_saida)
	_ligar_jogador()
	var inimigos := _buscar_inimigos()
	for inimigo in inimigos:
		# quando o esqueleto some da cena (morreu), avisa o Jogo
		inimigo.tree_exiting.connect(_ao_inimigo_sair)
	Jogo.preparar_fase(inimigos.size())
	if musica:
		Musica.tocar(musica)


# Lista os esqueletos da fase. No inimigo.tscn tanto a raiz quanto o modelo
# (Skeleton_Rogue) estão no grupo "Inimigos", então só conta quem tem morrer().
func _buscar_inimigos() -> Array[Node]:
	var lista: Array[Node] = []
	for grupo in ["Inimigos", "inimigos"]:
		for no in get_tree().get_nodes_in_group(grupo):
			if no.has_method("morrer") and not lista.has(no):
				lista.append(no)
	return lista


func _ao_inimigo_sair() -> void:
	# Na troca de cena todos os nós saem da árvore; isso não é morte
	if Jogo.trocando_cena:
		return
	Jogo.inimigo_abatido()


# O jogador do Carlos tem o próprio sinal "jogador_abatido";
# ligamos ele ao Jogo para a tela de morte aparecer.
func _ligar_jogador() -> void:
	var jogador := get_tree().get_first_node_in_group("Jogador")
	if jogador and jogador.has_signal("jogador_abatido"):
		jogador.jogador_abatido.connect(Jogo.jogador_abatido)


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
