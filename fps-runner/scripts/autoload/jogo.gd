extends Node

const FASES: Array[String] = [
	"res://scenes/fases/fase_1.tscn",
	"res://scenes/fases/fase_2.tscn",
	"res://scenes/fases/fase_3.tscn",
]
const CENA_MENU := "res://scenes/telas/menu.tscn"
const CENA_VITORIA := "res://scenes/telas/vitoria.tscn"

signal jogador_morreu
signal inimigos_alterados(restantes: int)
signal fase_concluida

var fase_atual: int = 0
var inimigos_restantes: int = 0
var mortes: int = 0
var jogador_vivo: bool = true
var trocando_cena: bool = false   # true enquanto a cena atual está sendo descarregada

func _trocar_cena(caminho: String) -> void:
	trocando_cena = true
	Engine.time_scale = 1.0       #o tempo volta ao normal fora das fases
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().change_scene_to_file.call_deferred(caminho)

func iniciar_jogo() -> void:
	fase_atual = 0
	mortes = 0
	_trocar_cena(FASES[fase_atual])

func proxima_fase() -> void:
	fase_atual += 1
	if fase_atual >= FASES.size():
		_trocar_cena(CENA_VITORIA)
	else:
		_trocar_cena(FASES[fase_atual])

func reiniciar_fase() -> void:
	_trocar_cena(FASES[fase_atual])

func voltar_menu() -> void:
	_trocar_cena(CENA_MENU)
	
#a fase chama no _ready, depois de contar os esqueletos do grupo "inimigos"
func preparar_fase(qtd_inimigos: int) -> void:
	trocando_cena = false
	inimigos_restantes = qtd_inimigos
	jogador_vivo = true
	inimigos_alterados.emit(inimigos_restantes)
	if inimigos_restantes == 0:
		fase_concluida.emit.call_deferred()

func inimigo_abatido() -> void:
	if inimigos_restantes <= 0:
		return
	inimigos_restantes -= 1
	inimigos_alterados.emit(inimigos_restantes)
	if inimigos_restantes == 0:
		fase_concluida.emit()

func jogador_abatido() -> void:
	if not jogador_vivo:
		return
	jogador_vivo = false
	mortes += 1
	jogador_morreu.emit()
