extends Control

# Painel de configurações. É o mesmo no menu e na pausa:
# quem usa só precisa mostrar (abrir) e ouvir o sinal "fechado".

signal fechado

@onready var geral: HSlider = $Caixa/Itens/Geral/Slider
@onready var musica: HSlider = $Caixa/Itens/Musica/Slider
@onready var efeitos: HSlider = $Caixa/Itens/Efeitos/Slider
@onready var sensibilidade: HSlider = $Caixa/Itens/Sensibilidade/Slider
@onready var valor_sens: Label = $Caixa/Itens/Sensibilidade/Valor
@onready var tela_cheia: CheckButton = $Caixa/Itens/TelaCheia


func _ready() -> void:
	hide()
	# Preenche com o que está salvo ANTES de conectar os sinais,
	# senão o próprio preenchimento dispara as funções.
	geral.value = Config.volume_geral
	musica.value = Config.volume_musica
	efeitos.value = Config.volume_efeitos
	sensibilidade.value = Config.sensibilidade
	tela_cheia.button_pressed = Config.tela_cheia
	_mostrar_sens(Config.sensibilidade)

	geral.value_changed.connect(_ao_mudar_geral)
	musica.value_changed.connect(_ao_mudar_musica)
	efeitos.value_changed.connect(_ao_mudar_efeitos)
	sensibilidade.value_changed.connect(_ao_mudar_sens)
	tela_cheia.toggled.connect(_ao_mudar_tela_cheia)


func abrir() -> void:
	show()
	geral.grab_focus()


func fechar() -> void:
	Config.salvar()
	hide()
	fechado.emit()


func _unhandled_input(event: InputEvent) -> void:
	# Esc dentro das configurações só fecha o painel
	if visible and event.is_action_pressed("pausar"):
		fechar()
		get_viewport().set_input_as_handled()


func _ao_mudar_geral(v: float) -> void:
	Config.volume_geral = v
	Config.aplicar_volumes()


func _ao_mudar_musica(v: float) -> void:
	Config.volume_musica = v
	Config.aplicar_volumes()


func _ao_mudar_efeitos(v: float) -> void:
	Config.volume_efeitos = v
	Config.aplicar_volumes()


func _ao_mudar_sens(v: float) -> void:
	Config.sensibilidade = v
	Config.aplicar_sensibilidade()
	_mostrar_sens(v)


func _mostrar_sens(v: float) -> void:
	valor_sens.text = "%.1fx" % v


func _ao_mudar_tela_cheia(ligado: bool) -> void:
	Config.tela_cheia = ligado
	Config.aplicar_tela_cheia()


func _on_voltar_pressed() -> void:
	fechar()
