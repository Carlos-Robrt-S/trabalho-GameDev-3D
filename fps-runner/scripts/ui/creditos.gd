extends Control


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _on_voltar_pressed() -> void:
	Jogo.voltar_menu()
