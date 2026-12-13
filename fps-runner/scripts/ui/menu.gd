extends Control

@export var musica: AudioStream


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	$Botoes/Jogar.grab_focus()
	$PainelConfig.fechado.connect(_ao_fechar_config)
	if musica:
		Musica.tocar(musica)


func _on_jogar_pressed() -> void:
	Jogo.iniciar_jogo()


func _on_config_pressed() -> void:
	$Botoes.hide()
	$PainelConfig.abrir()


func _ao_fechar_config() -> void:
	$Botoes.show()
	$Botoes/Config.grab_focus()


func _on_creditos_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/telas/creditos.tscn")


func _on_sair_pressed() -> void:
	get_tree().quit()
