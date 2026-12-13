extends CanvasLayer

@onready var preto: ColorRect = $Preto
@onready var nome_sala: Label = $NomeSala


# Começo da sala: tela preta com o nome, depois clareia
func _ready() -> void:
	nome_sala.text = "Sala %d" % (Jogo.fase_atual + 1)
	preto.modulate.a = 1.0
	nome_sala.modulate.a = 1.0
	var t := create_tween().set_ignore_time_scale(true)
	t.tween_interval(1.0)
	t.tween_property(nome_sala, "modulate:a", 0.0, 0.6)
	t.parallel().tween_property(preto, "modulate:a", 0.0, 0.8)


# Fim da sala: escurece e mostra o nome da próxima
func escurecer(proxima: String) -> void:
	nome_sala.text = proxima
	var t := create_tween().set_ignore_time_scale(true)
	t.tween_property(preto, "modulate:a", 1.0, 0.8)
	t.tween_property(nome_sala, "modulate:a", 1.0, 0.5)
	t.tween_interval(0.8)
	await t.finished
