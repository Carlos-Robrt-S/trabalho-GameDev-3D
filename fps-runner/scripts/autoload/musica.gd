extends Node

# Toca a música de fundo e os sons dos botões.
# Os botões são ligados sozinhos: todo Button que entra na árvore
# ganha som de clique e de passar o mouse.

const CAMINHO_CLIQUE := "res://assets/audio/ui_clique.ogg"
const CAMINHO_HOVER := "res://assets/audio/ui_hover.ogg"

var som_clique: AudioStream = null
var som_hover: AudioStream = null

const SOM_FLECHA := "res://assets/audio/arco_disparo.ogg"
const SOM_FIREBALL := "res://assets/audio/bola_fogo.ogg"

var player := AudioStreamPlayer.new()
var player_ui := AudioStreamPlayer.new()
var player_armas := AudioStreamPlayer.new()   # som de disparo, não some quando o projétil some

# Todos os sons de efeito da cena, para acompanhar a câmera lenta
var sons_efeito: Array[Node] = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS   # continua tocando com o jogo pausado
	player.bus = "Musica"
	player.volume_db = -8.0
	add_child(player)
	player_ui.bus = "Efeitos"
	player_ui.volume_db = -6.0
	add_child(player_ui)
	player_armas.bus = "Efeitos"
	player_armas.max_polyphony = 4
	add_child(player_armas)
	# Só carrega se o arquivo existir, para não dar erro antes dos sons entrarem
	if ResourceLoader.exists(CAMINHO_CLIQUE):
		som_clique = load(CAMINHO_CLIQUE)
	if ResourceLoader.exists(CAMINHO_HOVER):
		som_hover = load(CAMINHO_HOVER)
	get_tree().node_added.connect(_ao_adicionar_no)


func tocar(stream: AudioStream) -> void:
	if player.stream == stream and player.playing:
		return
	player.stream = stream
	player.play()


func parar() -> void:
	player.stop()


# A música fica mais grave e lenta quando o tempo desacelera
func _process(_delta: float) -> void:
	player.pitch_scale = clampf(Engine.time_scale, 0.6, 1.0)
	# Efeitos (espada, disparos, porta, tochas) também desaceleram com o tempo
	var pitch_efeito := clampf(Engine.time_scale, 0.3, 1.0)
	player_armas.pitch_scale = pitch_efeito
	for som in sons_efeito:
		som.pitch_scale = pitch_efeito


func _ao_adicionar_no(no: Node) -> void:
	# Disparos: toca pelo autoload, assim o som não corta se o projétil bater e sumir
	if no.scene_file_path.ends_with("armas/flecha.tscn"):
		_som_arma(SOM_FLECHA)
	elif no.scene_file_path.ends_with("armas/fireball.tscn"):
		_som_arma(SOM_FIREBALL)
	# Guarda os sons de efeito da fase para ajustar o pitch
	if (no is AudioStreamPlayer3D or no is AudioStreamPlayer) and no != player and no != player_ui and no != player_armas:
		sons_efeito.append(no)
		no.tree_exiting.connect(func(): sons_efeito.erase(no))
	if no is BaseButton:
		no.pressed.connect(_som_ui.bind(som_clique))
		no.mouse_entered.connect(_som_ui.bind(som_hover))


func _som_arma(caminho: String) -> void:
	if not ResourceLoader.exists(caminho):
		return
	player_armas.stream = load(caminho)
	player_armas.play()


func _som_ui(som: AudioStream) -> void:
	if som == null:
		return
	player_ui.stream = som
	player_ui.play()
