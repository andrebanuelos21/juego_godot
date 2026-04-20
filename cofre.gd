extends Node3D

var jugador_cerca = false
var abierto = false
var jugador = null

func _ready():
	$Area3D.body_entered.connect(_on_body_entered)
	$Area3D.body_exited.connect(_on_body_exited)

func _process(delta):
	if jugador_cerca and not abierto and Input.is_action_just_pressed("interactuar"):
		abrir_cofre()

func abrir_cofre():
	abierto = true
	$AnimationPlayer.play("abrir")

	if jugador != null:
		jugador.tiene_llave = true
		print("Obtuviste una llave")

func _on_body_entered(body):
	if body.is_in_group("jugador"):
		jugador_cerca = true
		jugador = body

func _on_body_exited(body):
	if body.is_in_group("jugador"):
		jugador_cerca = false
		jugador = null
