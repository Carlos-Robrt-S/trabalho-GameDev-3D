extends CharacterBody3D

const VELOCIDADE := 5.0
const SENSIBILIDADE := 0.003

@onready var camera: Camera3D = $Camera3D


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		rotate_y(-event.relative.x * SENSIBILIDADE)
		camera.rotate_x(-event.relative.y * SENSIBILIDADE)
		camera.rotation.x = clampf(camera.rotation.x, -1.4, 1.4)


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
	var entrada := Input.get_vector("mover_esquerda", "mover_direita", "mover_frente", "mover_tras")
	var direcao := (transform.basis * Vector3(entrada.x, 0, entrada.y)).normalized()
	velocity.x = direcao.x * VELOCIDADE
	velocity.z = direcao.z * VELOCIDADE
	move_and_slide()
