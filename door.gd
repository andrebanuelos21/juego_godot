extends StaticBody3D

@export var open_distance = 2.0
@export var open_speed = 3.0

var player = null
var is_opening = false
var is_open = false
var start_position

func _ready():
	player = get_parent().get_node("Player")
	start_position = global_position

func _process(delta):
	if player == null:
		return

	var distance = player.global_position.distance_to(global_position)

	if distance < 2.0 and not is_open:
		if Input.is_action_just_pressed("ui_accept"):
			if player.has_key:
				is_opening = true
				print("Abriendo puerta")
			else:
				print("Necesitas una llave")

	if is_opening:
		var target = start_position + Vector3(open_distance, 0, 0)
		global_position = global_position.lerp(target, delta * open_speed)

		if global_position.distance_to(target) < 0.05:
			is_opening = false
			is_open = true
			$CollisionShape3D.disabled = true
