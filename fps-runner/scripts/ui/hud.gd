extends CanvasLayer

@onready var contador: Label = $Contador
@onready var nome_sala: Label = $NomeSala
@onready var barra_tempo: ProgressBar = $BarraTempo
@onready var quadro_arma: Panel = $QuadroArma
@onready var cooldown: ColorRect = $QuadroArma/Cooldown
@onready var nome_arma: Label = $QuadroArma/NomeArma
@onready var municao: Label = $QuadroArma/Municao

const NOMES := ["Arco", "Cajado", "Espada"]

var jogador: Node = null
var arma_atual: Node = null
var municao_maxima: int = 0


func _ready() -> void:
	Jogo.inimigos_alterados.connect(_atualizar_contador)
	nome_sala.text = "Sala %d de %d" % [Jogo.fase_atual + 1, Jogo.FASES.size()]
	_atualizar_contador(Jogo.inimigos_restantes)
	jogador = get_tree().get_first_node_in_group("Jogador")


func _process(_delta: float) -> void:
	barra_tempo.value = Engine.time_scale * 100.0
	_atualizar_arma()


func _atualizar_contador(restantes: int) -> void:
	contador.text = "Esqueletos: %d" % restantes


# Lê a arma do jogador a cada quadro (só lê, não mexe no código do Carlos)
func _atualizar_arma() -> void:
	if jogador == null or not is_instance_valid(jogador):
		return

	var arma: Node = jogador.arma_equipada
	if arma == null or not is_instance_valid(arma):
		arma_atual = null
		nome_arma.text = "Sem arma"
		municao.text = "-"
		cooldown.visible = false
		return

	# Pegou uma arma nova: guarda a munição cheia dela
	if arma != arma_atual:
		arma_atual = arma
		municao_maxima = arma.durabilidade

	var codigo: int = arma.get_code()
	nome_arma.text = NOMES[codigo]
	if codigo == 2:
		municao.text = "∞"               # espada não gasta
	else:
		municao.text = "%d/%d" % [arma.durabilidade, municao_maxima]

	# Barra de cooldown: começa embaixo depois do ataque e sobe até encher
	cooldown.visible = true
	var timer: Timer = jogador.cooldown_ataque
	var progresso := 1.0
	if jogador.em_cooldown and timer.wait_time > 0.0:
		progresso = 1.0 - timer.time_left / timer.wait_time
	var altura := quadro_arma.size.y
	cooldown.position.y = altura * (1.0 - progresso)
	cooldown.size.y = altura * progresso
