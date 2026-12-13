extends CanvasLayer

@onready var som: AudioStreamPlayer = $SomMorte


func _ready() -> void:
	hide()
	Jogo.jogador_morreu.connect(_mostrar)


func _mostrar() -> void:
	show()
	#Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	#get_tree().paused = true
	if som.stream:
		som.play()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("reiniciar"):
		Jogo.reiniciar_fase()
	elif event.is_action_pressed("pausar"):
		Jogo.voltar_menu()


func _on_tentar_pressed() -> void:
	Jogo.reiniciar_fase()


func _on_menu_pressed() -> void:
	Jogo.voltar_menu()
