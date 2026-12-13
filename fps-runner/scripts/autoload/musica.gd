extends Node

var player := AudioStreamPlayer.new()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS   # continua tocando com o jogo pausado
	player.bus = "Musica"
	player.volume_db = -8.0
	add_child(player)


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
