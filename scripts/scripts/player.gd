extends CharacterBody3D

const SPEED := 8.0
const JUMP_VELOCITY := 6.0
const MOUSE_SENS := 0.003

var gravity := 12.0
var is_local := false

@onready var pivot: Node3D = $CameraPivot
@onready var spring: SpringArm3D = $CameraPivot/SpringArm3D
@onready var cam: Camera3D = $CameraPivot/SpringArm3D/Camera3D

func _ready() -> void:
	is_local = is_multiplayer_authority()
	if is_local:
		cam.make_current()
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	else:
		cam.current = false

func _input(event: InputEvent) -> void:
	if not is_local:
		return
	if event is InputEventMouseMotion and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		pivot.rotation.y -= event.relative.x * MOUSE_SENS
		pivot.rotation.x = clamp(pivot.rotation.x - event.relative.y * MOUSE_SENS, -1.2, 1.2)
		rotation.y = pivot.rotation.y
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		shoot.rpc()

func _physics_process(delta: float) -> void:
	if not is_local:
		return
	if not is_on_floor():
		velocity.y -= gravity * delta
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY
	var input_dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction != Vector3.ZERO:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)
	move_and_slide()

@rpc("any_peer", "call_local")
func shoot() -> void:
	pass
