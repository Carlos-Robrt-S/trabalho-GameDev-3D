extends CanvasLayer

# Pausa com Esc. Fica em toda fase (instanciada como a HUD).
# process_mode = Sempre, para continuar recebendo o Esc com o jogo pausado.

@onready var caixa: Control = $Caixa
@onready var config: Control = $PainelConfig


func _ready() -> void:
	hide()
	config.fechado.connect(_ao_fechar_config)


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("pausar"):
		return
	if visible:
		continuar()
	elif not get_tree().paused and Jogo.jogador_vivo:
		# Se o jogo já está pausado por outro motivo (tela de morte), não abre
		pausar()
	else:
		return
	get_viewport().set_input_as_handled()


func pausar() -> void:
	show()
	caixa.show()
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	$Caixa/Continuar.grab_focus()


func continuar() -> void:
	hide()
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _on_continuar_pressed() -> void:
	continuar()


func _on_reiniciar_pressed() -> void:
	Jogo.reiniciar_fase()      # o Jogo já despausa antes de trocar de cena


func _on_config_pressed() -> void:
	caixa.hide()
	config.abrir()


func _ao_fechar_config() -> void:
	caixa.show()
	$Caixa/Config.grab_focus()


func _on_menu_pressed() -> void:
	Jogo.voltar_menu()
