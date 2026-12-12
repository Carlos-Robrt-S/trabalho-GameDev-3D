extends CharacterBody3D


@export var speed: float = 8.0
@export var jump_velocity: float = 6
@export var sensiblidade_mouse: float = 0.003

@onready var camera: Camera3D = $Camera3D
@onready var base_camera_quaternion: Quaternion = camera.quaternion
@onready var base_quaternion: Quaternion = quaternion
@onready var an_tree: AnimationTree = $Rogue_Hooded/AnimationTree

var pitch: float = 0
var mouse_x: float = 0
var mouse_y: float = 0

var idle: bool = true
var armado: bool = false

var arma_equipada: Arma = null
enum tipo_arma {ARCO = 0, CAJADO = 1, ESPADA = 2, NULL = -1}
var tipo_arma_equipada: tipo_arma


func _init() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _physics_process(delta: float) -> void:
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
	
	$Camera3D/RayCast3D.position = Vector3.ZERO
	$Camera3D/RayCast3D.target_position = Vector3.FORWARD*10
	
	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var input_dir := Input.get_vector("mover_direita", "mover_esquerda", "mover_tras", "mover_frente")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
		idle = false
	else:
		velocity.x = move_toward(velocity.x, 0, speed)
		velocity.z = move_toward(velocity.z, 0, speed)
		idle = true
		
	if Input.is_action_just_pressed("atacar"):
		ataque()

	if Input.is_action_just_pressed("dropar"):
		dropar_arma()
		
	move_and_slide()


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		mouse_x += event.relative.x
		mouse_y += event.relative.y
		
func equipar_arma(arma: Arma):
	arma_equipada = arma
	for child in camera.get_children():
		child.visible = false
		
	tipo_arma_equipada = arma.get_code() as tipo_arma
	
	if tipo_arma_equipada == tipo_arma.NULL:
		armado = false
		return
	
	camera.get_child(tipo_arma_equipada).visible = true
	armado = true
	
func ataque():
	if arma_equipada == null:
		return
		
	match tipo_arma_equipada:
		tipo_arma.ARCO:
			pass
			
		tipo_arma.CAJADO:
			pass
		
		tipo_arma.ESPADA:
			pass
			
		_:
			return
	
	
func dropar_arma():
	if arma_equipada == null:
		return
	
	var arma := arma_equipada
	arma_equipada = null
	
	get_tree().current_scene.add_child(arma)
	
	arma.global_position = global_position + (global_transform.basis.z.normalized()) * 2 + Vector3.UP * 2
	
	arma.linear_velocity = velocity + (global_transform.basis.z.normalized()) * 5
	
	armado = false
	camera.get_child(tipo_arma_equipada).visible = false
	tipo_arma_equipada = tipo_arma.NULL
	
	
