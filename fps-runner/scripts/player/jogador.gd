extends CharacterBody3D

signal jogador_abatido

@export var speed: float = 8.0
@export var jump_velocity: float = 6
@export var sensiblidade_mouse: float = 0.003
@export var velocidade_camera_livre: float = 8.0

@onready var camera: Camera3D = $Camera3D
@onready var hitbox_espada: Area3D = $Camera3D/sword_1handed2/hitbox_espada

var cooldown_ataque: Timer

var layer_projetil_inimigo: int = 5

var pitch: float = 0
var mouse_x: float = 0
var mouse_y: float = 0

var idle: bool = true
var armado: bool = false
var em_cooldown: bool = false
var morto: bool = false

var arma_equipada: Arma = null
enum tipo_arma {ARCO = 0, CAJADO = 1, ESPADA = 2, NULL = -1}
var tipo_arma_equipada: tipo_arma


func _init() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	cooldown_ataque = Timer.new()
	add_child(cooldown_ataque)
	cooldown_ataque.wait_time = 0.5
	cooldown_ataque.timeout.connect(reseta_cooldown)

func _physics_process(delta: float) -> void:
	if not morto:
		MecanicaSlowTime.set_jogador_parado(idle)
		
		# Add the gravity.
		if not is_on_floor():
			velocity += get_gravity() * delta
			
		# Handle jump.
		if Input.is_action_just_pressed("pular") and is_on_floor():
			velocity.y = jump_velocity

		rotate_y(-mouse_x * sensiblidade_mouse)
		pitch -= mouse_y * sensiblidade_mouse
		pitch = clampf(pitch, deg_to_rad(-45), deg_to_rad(45))
		camera.rotation.x = pitch
		
		mouse_x = 0
		mouse_y = 0
		
		# Get the input direction and handle the movement/deceleration.
		# As good practice, you should replace UI actions with custom gameplay actions.
		var input_dir := Input.get_vector("mover_direita", "mover_esquerda", "mover_tras", "mover_frente")
		var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
		if direction:
			velocity.x = direction.x * speed
			velocity.z = direction.z * speed 
		else:
			velocity.x = move_toward(velocity.x, 0, speed)
			velocity.z = move_toward(velocity.z, 0, speed)
			
		if velocity == Vector3.ZERO:
			idle = true
		else:
			idle = false
			
		if Input.is_action_just_pressed("atacar") and not em_cooldown:
			ataque()

		if Input.is_action_just_pressed("dropar"):
			dropar_arma()
			
		move_and_slide()
		
				

	else:
		camera.set_cull_mask_value(2, true)
		for child in camera.get_children():
			child.visible = false
		camera_livre(delta)
	

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		mouse_x += event.relative.x
		mouse_y += event.relative.y
		
func equipar_arma(arma: Arma) -> void:
	arma_equipada = arma
	for child in camera.get_children():
		child.visible = false
		
	tipo_arma_equipada = arma.get_code() as tipo_arma
	
	if tipo_arma_equipada == tipo_arma.NULL:
		armado = false
		return
	
	camera.get_child(tipo_arma_equipada).visible = true
	armado = true
	
func ataque() -> void:
	print ("ATAQUE!")
	if arma_equipada == null:
		return
	
	var frente := -camera.global_transform.basis.z.normalized()
	match tipo_arma_equipada:
		tipo_arma.ARCO:
			var flecha := load("res://scenes/armas/flecha.tscn")
			var inst_flecha = flecha.instantiate()
			get_tree().current_scene.add_child(inst_flecha)
			
			inst_flecha.global_position = camera.global_position + frente * 1.1 
			inst_flecha.look_at(inst_flecha.global_position + frente, Vector3.UP)
			inst_flecha.linear_velocity = frente * 30
			
			if arma_equipada.diminui_durabilidade():
				desequipa_arma()
			
			else:
				cooldown_ataque.start()
				em_cooldown = true
			
		tipo_arma.CAJADO:
			var fireball := load("res://scenes/armas/fireball.tscn")
			var inst_fireball = fireball.instantiate()
			get_tree().current_scene.add_child(inst_fireball)
			
			inst_fireball.global_position = camera.global_position + frente * 1.1
			
			inst_fireball.look_at(inst_fireball.global_position + frente, Vector3.UP)
			inst_fireball.linear_velocity = frente * 5
			
			if arma_equipada.diminui_durabilidade():
				desequipa_arma()
			
			else:
				cooldown_ataque.start()
				em_cooldown = true
		
		tipo_arma.ESPADA:
			hitbox_espada.monitoring = true
			$Camera3D/sword_1handed2/AnimationPlayer.play("ataque")
			cooldown_ataque.start()
			em_cooldown = true
			
		_:
			return
	
	
func dropar_arma() -> void:
	if arma_equipada == null:
		return
	
	var arma := arma_equipada
	arma_equipada = null
	
	get_tree().current_scene.add_child(arma)
	
	arma.global_position = camera.global_position + (global_transform.basis.z.normalized()) * 1.5
	
	arma.linear_velocity = velocity + (global_transform.basis.z.normalized()) * 5
	
	armado = false
	camera.get_child(tipo_arma_equipada).visible = false
	tipo_arma_equipada = tipo_arma.NULL
	
func desequipa_arma() -> void:
	arma_equipada = null
	armado = false
	camera.get_child(tipo_arma_equipada).visible = false
	tipo_arma_equipada = tipo_arma.NULL

func reseta_cooldown() -> void:
	if hitbox_espada.monitoring:
		hitbox_espada.monitoring = false
	em_cooldown = false


func _on_hitbox_espada_body_entered(body: Node3D) -> void:
	if body.is_in_group("Inimigos") and body.has_method("morrer"):
		print ("Acertou")
		body.morrer()

		

func morrer():
	MecanicaSlowTime.set_jogador_parado(false)
	morto = true
	jogador_abatido.emit()
	
func camera_livre(delta: float) -> void:
	var input_dir := Input.get_vector("mover_esquerda", "mover_direita", "mover_frente", "mover_tras")
	var input_height := Input.get_axis("abaixar", "pular")
	var direction := (camera.global_transform.basis * Vector3(input_dir.x, input_height, input_dir.y)).normalized()
	
	camera.rotate_y(-mouse_x * sensiblidade_mouse)
	pitch -= mouse_y * sensiblidade_mouse
	camera.rotation.x = pitch
	
	mouse_x = 0
	mouse_y = 0
	
	if direction: 
		camera.global_position += direction * velocidade_camera_livre * delta
	
