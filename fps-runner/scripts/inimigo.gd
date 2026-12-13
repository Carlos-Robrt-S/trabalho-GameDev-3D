extends CharacterBody3D


enum Estado { 
	PARADO, 
	PERSEGUINDO, 
	ATIRANDO 
	}
var estado_atual: Estado = Estado.PARADO

@export var velocidade: float = 3.5
@export var distancia_deteccao: float = 20.0
@export var distancia_ataque: float = 10.0
@export var cena_projetil: PackedScene 
@export var atraso_disparo: float = 0.25
@export var quebra_inimigo: PackedScene
@export var quantidade_pedacos: int = 15

@onready var nav_agent: NavigationAgent3D = $NavigationAgent3D
@onready var anim_player: AnimationPlayer = $AnimationPlayer
@onready var ponto_disparo: Marker3D = $pontoDisparo
@onready var timer_tiro: Timer = $timerTiro

var jogador: Node3D = null
var gravidade: float = ProjectSettings.get_setting("physics/3d/default_gravity")

func _ready() -> void:
	# conecta o sinal de timeout do timer de tiro
	timer_tiro.timeout.connect(_ao_timer_tiro_timeout)
	
	# procura o jogador na cena
	jogador = get_tree().get_first_node_in_group("Jogador")
	tocar_animacao("Rig_Medium_General/Idle_A")

func _physics_process(delta: float) -> void:
	# p aplica gravidade (funciona automaticamente em câmera lenta com Engine.time_scale)
	if not is_on_floor():
		velocity.y -= gravidade * delta

	# se ainda não achou o jogador -> tenta dnv
	if not is_instance_valid(jogador):
		jogador = get_tree().get_first_node_in_group("Jogador")
		move_and_slide()
		return

	var distancia := global_position.distance_to(jogador.global_position)

	# 1 -> transições da máquina de estados
	if distancia > distancia_deteccao:
		mudar_estado(Estado.PARADO)
	elif distancia > distancia_ataque:
		mudar_estado(Estado.PERSEGUINDO)
	else:
		mudar_estado(Estado.ATIRANDO)

	# 2 -> execução do estado_atual
	match estado_atual:
		Estado.PARADO:
			velocity.x = 0.0
			velocity.z = 0.0

		Estado.PERSEGUINDO:
			nav_agent.target_position = jogador.global_position
			var proximo_ponto := nav_agent.get_next_path_position()
			var direcao := (proximo_ponto - global_position)
			direcao.y = 0.0
			direcao = direcao.normalized()

			velocity.x = direcao.x * velocidade
			velocity.z = direcao.z * velocidade

			# vira o inimigo suavemente na direção que está andando
			if direcao.length() > 0.01:
				olhar_para(global_position + direcao)

		Estado.ATIRANDO:
			velocity.x = 0.0
			velocity.z = 0.0
			# p deixar o inimigo smp virado para o jogador enquanto mira/atira
			olhar_para(jogador.global_position)

	move_and_slide()

func mudar_estado(novo_estado: Estado) -> void:
	if estado_atual == novo_estado:
		return
	
	estado_atual = novo_estado
	
	match estado_atual:
		Estado.PARADO:
			timer_tiro.stop()
			tocar_animacao("Rig_Medium_General/Idle_A")
		
		Estado.PERSEGUINDO:
			timer_tiro.stop()
			tocar_animacao("Rig_Medium_MovementBasic/Walking_A") # Ou Running_B
		
		Estado.ATIRANDO:
			if timer_tiro.is_stopped():
				timer_tiro.start()
				_ao_timer_tiro_timeout()

func olhar_para(alvo: Vector3) -> void:
	var alvo_plano := Vector3(alvo.x, global_position.y, alvo.z)
	if global_position.distance_to(alvo_plano) > 0.01:
		look_at(alvo_plano, Vector3.UP)


func _ao_timer_tiro_timeout() -> void:
	if estado_atual != Estado.ATIRANDO or not is_instance_valid(jogador):
		return
	
	anim_player.stop() # garante que a animação de tiro reinicie em todo disparo
	anim_player.play("Rig_Medium_CombatRanged/Ranged_1H_Shoot", 0.1)
	await get_tree().create_timer(atraso_disparo, false).timeout
	
	if estado_atual == Estado.ATIRANDO and is_instance_valid(self) and is_instance_valid(jogador):
		disparar_projetil()

func disparar_projetil() -> void:
	if cena_projetil == null:
		print("Inimigo atirou! (Falta a no Inspetor)")
		return

	var projetil = cena_projetil.instantiate()
	get_tree().current_scene.add_child(projetil)
	projetil.global_position = ponto_disparo.global_position

	# mira no peito do jogador (global_position + 1.0 no Y)
	var alvo_peito := jogador.global_position + Vector3(0, 1.0, 0)
	projetil.look_at(alvo_peito, Vector3.UP)

func tocar_animacao(nome: String) -> void:
	if anim_player.has_animation(nome) and anim_player.current_animation != nome:
		anim_player.play(nome, 0.2) # 0.2s de transição suave entre animações


# função p chamar quando acertar o inimigo
func morrer() -> void:
	if quebra_inimigo != null:
		for i in range(quantidade_pedacos):
			var pedaco: RigidBody3D = quebra_inimigo.instantiate()
			get_tree().current_scene.add_child(pedaco)
			
			# espalha os pedaços ao longo da altura do corpo do esqueleto (dos pés à cabeça)
			var offset := Vector3(
				randf_range(-0.35, 0.35),
				randf_range(0.2, 1.7),
				randf_range(-0.35, 0.35)
			)
			pedaco.global_position = global_position + offset
			
			# impulso aleatório para fora e para cima para estilhaçar
			var impulso := Vector3(
				randf_range(-4.5, 4.5),
				randf_range(2.5, 6.5),
				randf_range(-4.5, 4.5)
			)
			pedaco.apply_central_impulse(impulso)
			pedaco.angular_velocity = Vector3(
				randf_range(-10.0, 10.0),
				randf_range(-10.0, 10.0),
				randf_range(-10.0, 10.0)
			)

	queue_free()
