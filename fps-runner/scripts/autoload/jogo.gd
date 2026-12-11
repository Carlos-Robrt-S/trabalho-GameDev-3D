const FASES: Array[String] = [
	"res://cenas/fases/fase_1.tscn",
	"res://cenas/fases/fase_2.tscn",
	"res://cenas/fases/fase_3.tscn",
]
const CENA_MENU := "res://cenas/telas/menu.tscn"
const CENA_VITORIA := "res://cenas/telas/vitoria.tscn"

signal jogador_morreu
signal inimigos_alterados(restantes: int)
signal fase_concluida

var fase_atual: int = 0
var inimigos_restantes: int = 0
var mortes: int = 0
var jogador_vivo: bool = true

func _trocar_cena(caminho: String) -> void:
	Engine.time_scale = 1.0       # o tempo volta ao normal fora das fases
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().change_scene_to_file.call_deferred(caminho)
