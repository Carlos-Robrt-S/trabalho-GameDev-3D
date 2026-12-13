extends CanvasLayer

@onready var contador: Label = $Contador
@onready var nome_sala: Label = $NomeSala
@onready var barra_tempo: ProgressBar = $BarraTempo


func _ready() -> void:
	Jogo.inimigos_alterados.connect(_atualizar_contador)
	nome_sala.text = "Sala %d de %d" % [Jogo.fase_atual + 1, Jogo.FASES.size()]
	_atualizar_contador(Jogo.inimigos_restantes)


func _process(_delta: float) -> void:
	barra_tempo.value = Engine.time_scale * 100.0


func _atualizar_contador(restantes: int) -> void:
	contador.text = "Esqueletos: %d" % restantes
