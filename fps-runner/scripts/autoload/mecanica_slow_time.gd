extends Node

var duracao_tween: float = 0.09
var escala_slow: float = 0.1
var escala_padrao: float = 1.0
var escala_atual: float = 1.0
var jogador_idle: bool = false
var tween: Tween


func set_jogador_parado(idle: bool) -> void:
	if jogador_idle == idle:
		return
	jogador_idle = idle
	
	var escala = escala_slow if jogador_idle else escala_padrao
	
	if tween and tween.is_valid():
		tween.kill()
		
	tween = create_tween()
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_OUT if jogador_idle else Tween.EASE_IN)
	tween.tween_method(modificar_escala_engine, escala_atual, escala, duracao_tween)
	
	
func modificar_escala_engine(escala: float) -> void:
	escala_atual = escala
	Engine.time_scale = escala_atual

func get_escala_atual() -> float:
	return escala_atual
