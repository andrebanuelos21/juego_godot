extends CharacterBody3D

@export var speed = 3.0
@export var attack_range = 1.5
@export var attack_damage = 15
@export var attack_cooldown = 1.0
@export var max_health = 30

var player = null
var health = 50
var can_attack = true
var health_fill = null
var health_pivot = null

func _ready():
	player = get_tree().get_first_node_in_group("player")
	health = max_health

	health_fill = $HealthBarPivot/HealthBarFill
	health_pivot = $HealthBarPivot

	update_health_bar()

func _physics_process(_delta):
	if player == null:
		return

	var direction = player.global_position - global_position
	direction.y = 0
	var distance = direction.length()

	if distance > attack_range:
		direction = direction.normalized()
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		velocity.x = 0
		velocity.z = 0
		attack()

	move_and_slide()

func _process(_delta):
	if player != null and health_pivot != null:
		health_pivot.look_at(player.global_position, Vector3.UP)

func attack():
	if not can_attack:
		return

	can_attack = false

	if player != null:
		player.take_damage(attack_damage)

	await get_tree().create_timer(attack_cooldown).timeout
	can_attack = true

func take_damage(amount):
	health -= amount
	health = clamp(health, 0, max_health)

	print("Vida enemigo:", health)
	update_health_bar()

	if health <= 0:
		queue_free()

func update_health_bar():
	if health_fill == null:
		return

	var ratio = float(health) / float(max_health)
	health_fill.scale.x = ratio
	health_fill.position.x = -(1.2 * (1.0 - ratio)) / 2.0
