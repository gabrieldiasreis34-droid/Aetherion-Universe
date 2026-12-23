extends CharacterBody3D

@export var walk_speed: float = 6.0
@export var jump_velocity: float = 4.5
@export var mouse_sensitivity: float = 0.003
@export var third_person_distance: float = 4.5
@export var first_person_height: float = 1.55

@onready var camera_pivot: Node3D = $CameraPivot
@onready var camera: Camera3D = $CameraPivot/Camera3D

var first_person := false
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

func _ready() -> void:
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    _update_camera()

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        rotate_y(-event.relative.x * mouse_sensitivity)
        camera_pivot.rotate_x(-event.relative.y * mouse_sensitivity)
        camera_pivot.rotation.x = clamp(camera_pivot.rotation.x, deg_to_rad(-80), deg_to_rad(80))
    elif event is InputEventKey and event.pressed and not event.echo:
        if event.keycode == KEY_V:
            first_person = not first_person
            _update_camera()
        elif event.keycode == KEY_ESCAPE:
            Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    elif event is InputEventScreenDrag:
        rotate_y(-event.relative.x * mouse_sensitivity * 2.0)
        camera_pivot.rotate_x(-event.relative.y * mouse_sensitivity * 2.0)
        camera_pivot.rotation.x = clamp(camera_pivot.rotation.x, deg_to_rad(-80), deg_to_rad(80))

func _physics_process(delta: float) -> void:
    if not is_on_floor():
        velocity.y -= gravity * delta

    if Input.is_key_pressed(KEY_SPACE) and is_on_floor():
        velocity.y = jump_velocity

    var input_dir := Vector2.ZERO
    input_dir.x = float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_A))
    input_dir.y = float(Input.is_key_pressed(KEY_S)) - float(Input.is_key_pressed(KEY_W))
    input_dir = input_dir.normalized()

    var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
    if direction:
        velocity.x = direction.x * walk_speed
        velocity.z = direction.z * walk_speed
    else:
        velocity.x = move_toward(velocity.x, 0.0, walk_speed)
        velocity.z = move_toward(velocity.z, 0.0, walk_speed)

    move_and_slide()

func _update_camera() -> void:
    if first_person:
        camera.position = Vector3(0, first_person_height - camera_pivot.position.y, 0)
    else:
        camera.position = Vector3(0, 0, third_person_distance)
    camera.look_at_from_position(camera.position, Vector3.ZERO, Vector3.UP)
