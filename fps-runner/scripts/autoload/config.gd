extends Node

# Guarda as configurações do jogador e aplica no jogo.
# Fica salvo em user://config.cfg, então vale entre uma partida e outra.

const ARQUIVO := "user://config.cfg"
const SENSIBILIDADE_BASE := 0.003   # o valor que o Carlos usa no jogador.gd

var volume_geral: float = 1.0
var volume_musica: float = 0.8
var volume_efeitos: float = 1.0
var sensibilidade: float = 1.0      # multiplicador: 0.2x até 3x
var tela_cheia: bool = false


func _ready() -> void:
	carregar()
	aplicar_volumes()
	aplicar_tela_cheia()
	# Todo nó que entra na árvore passa por aqui, assim não precisamos
	# mexer nas cenas do Carlos e da Manu.
	get_tree().node_added.connect(_ao_adicionar_no)


func _ao_adicionar_no(no: Node) -> void:
	# Sons que ficaram no Master vão para o barramento de efeitos
	if no is AudioStreamPlayer or no is AudioStreamPlayer2D or no is AudioStreamPlayer3D:
		if no.bus == &"Master":
			no.bus = &"Efeitos"
	# O jogador já nasce com a sensibilidade escolhida
	if no.is_in_group("Jogador") or no.is_in_group("jogador"):
		_aplicar_sensibilidade_em(no)


func aplicar_volumes() -> void:
	_volume_do_bus("Master", volume_geral)
	_volume_do_bus("Musica", volume_musica)
	_volume_do_bus("Efeitos", volume_efeitos)


func _volume_do_bus(nome: String, valor: float) -> void:
	var i := AudioServer.get_bus_index(nome)
	if i == -1:
		return
	AudioServer.set_bus_volume_db(i, linear_to_db(valor))
	AudioServer.set_bus_mute(i, valor <= 0.001)


func aplicar_sensibilidade() -> void:
	for no in get_tree().get_nodes_in_group("Jogador") + get_tree().get_nodes_in_group("jogador"):
		_aplicar_sensibilidade_em(no)


func _aplicar_sensibilidade_em(no: Node) -> void:
	if "sensiblidade_mouse" in no:
		no.sensiblidade_mouse = SENSIBILIDADE_BASE * sensibilidade


func aplicar_tela_cheia() -> void:
	if tela_cheia:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)


func salvar() -> void:
	var c := ConfigFile.new()
	c.set_value("audio", "geral", volume_geral)
	c.set_value("audio", "musica", volume_musica)
	c.set_value("audio", "efeitos", volume_efeitos)
	c.set_value("controle", "sensibilidade", sensibilidade)
	c.set_value("video", "tela_cheia", tela_cheia)
	c.save(ARQUIVO)


func carregar() -> void:
	var c := ConfigFile.new()
	if c.load(ARQUIVO) != OK:
		return
	volume_geral = c.get_value("audio", "geral", volume_geral)
	volume_musica = c.get_value("audio", "musica", volume_musica)
	volume_efeitos = c.get_value("audio", "efeitos", volume_efeitos)
	sensibilidade = c.get_value("controle", "sensibilidade", sensibilidade)
	tela_cheia = c.get_value("video", "tela_cheia", tela_cheia)
