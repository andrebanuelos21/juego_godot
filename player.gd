extends CharacterBody3D
var tiene_llave = false
var health_bar
var health = 100
var has_key = false
var attacking = false

const SPEED = 5.0
const JUMP_VELOCITY = 4.5
var gravity = ProjectSettings.get_setting("physics/3d/default_gravity")

func _ready():
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	health_bar = get_parent().get_node("UI/HealthBar")
	health_bar.value = health

func take_damage(amount):
	health -= amount
	print("Vida del jugador:", health)

	if health_bar:
		health_bar.value = health

	if health <= 0:
		print("El jugador murió")

func _unhandled_input(event):
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			attack()

	if event is InputEventMouseMotion:
		rotate_y(-event.relative.x * 0.003)
		$Camera3D.rotate_x(-event.relative.y * 0.003)
		$Camera3D.rotation.x = clamp($Camera3D.rotation.x, deg_to_rad(-80), deg_to_rad(80))

	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _physics_process(delta):
	if not is_on_floor():
		velocity.y -= gravity * delta

	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	var input_dir = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var direction = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()

	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)

	move_and_slide()

func attack():
	if attacking:
		return

	attacking = true

	var sword = $Sword
	sword.position.z -= 0.3

	var space_state = get_world_3d().direct_space_state
	var origin = $Camera3D.global_transform.origin
	var direction = -$Camera3D.global_transform.basis.z

	var query = PhysicsRayQueryParameters3D.create(origin, origin + direction * 2)
	var result = space_state.intersect_ray(query)

	if result:
		if result.collider.has_method("take_damage"):
			result.collider.take_damage(10)

	await get_tree().create_timer(0.1).timeout

	sword.position.z += 0.3
	attacking = false
