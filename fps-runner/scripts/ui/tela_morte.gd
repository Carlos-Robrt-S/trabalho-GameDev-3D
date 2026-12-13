extends CanvasLayer

@onready var som: AudioStreamPlayer = $SomMorte


func _ready() -> void:
	hide()
	Jogo.jogador_morreu.connect(_mostrar)


func _mostrar() -> void:
	show()
	# O jogo não pausa mais: depois de morrer a câmera fica livre (Carlos).
	# Com o mouse preso na câmera não dá para clicar, então ficam só os atalhos.
	$Caixa/Tentar.hide()
	$Caixa/Menu.hide()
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
