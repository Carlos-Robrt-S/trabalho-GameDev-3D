@abstract
class_name Arma
extends RigidBody3D

var code: int = -1
var durabilidade = INT8_MAX

func _ready() -> void:
	contact_monitor = true
	max_contacts_reported = 100
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)

@abstract func atacar() -> bool

func get_code() -> int:
	return code

func equipar() -> void:
	call_deferred("aplica_equipar")
	
	
func aplica_equipar() -> void:
	var pai := get_parent()
	if pai:
		pai.remove_child(self)

func diminui_durabilidade() -> bool:
	durabilidade -= 1
	if durabilidade == 0:
		queue_free()
		return true
		
	return false

func _on_body_entered(body: Node):
	if body.is_in_group("Jogador") and body.has_method("equipar_arma") and not body.armado:
		print ("Equipou")
		body.equipar_arma(self)
		self.equipar()
