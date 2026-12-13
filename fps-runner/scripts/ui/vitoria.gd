extends Control

@onready var mortes_label: Label = $Painel/Mortes


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	mortes_label.text = "Mortes: %d" % Jogo.mortes


func _on_jogar_de_novo_pressed() -> void:
	Jogo.iniciar_jogo()


func _on_creditos_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/telas/creditos.tscn")


func _on_menu_pressed() -> void:
	Jogo.voltar_menu()
