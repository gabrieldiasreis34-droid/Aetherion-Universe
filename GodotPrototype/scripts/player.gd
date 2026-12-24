extends CharacterBody3D

@export var walk_speed: float = 6.0
@export var jump_velocity: float = 4.5
@export var mouse_sensitivity: float = 0.003
@export var third_person_distance: float = 4.5
@export var first_person_height: float = 1.55
@export var touch_move_radius: float = 110.0
@export var interaction_distance: float = 3.0

@onready var camera_pivot: Node3D = $CameraPivot
@onready var camera: Camera3D = $CameraPivot/Camera3D

var first_person := false
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var touch_move := Vector2.ZERO
var move_touch_index := -1
var jump_touch_index := -1
var move_touch_origin := Vector2.ZERO
var jump_requested := false

func _ready() -> void:
    if OS.has_feature("pc"):
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    _update_camera()

func _input(event: InputEvent) -> void:
    var screen_size := get_viewport().get_visible_rect().size

    if event is InputEventScreenTouch:
        if event.pressed:
            if event.position.x < screen_size.x * 0.45 and move_touch_index == -1:
                move_touch_index = event.index
                move_touch_origin = event.position
                touch_move = Vector2.ZERO
            elif event.position.x > screen_size.x * 0.78 and event.position.y > screen_size.y * 0.72 and jump_touch_index == -1:
                jump_touch_index = event.index
                request_jump()
        else:
            if event.index == move_touch_index:
                move_touch_index = -1
                touch_move = Vector2.ZERO
            if event.index == jump_touch_index:
                jump_touch_index = -1

    elif event is InputEventScreenDrag:
        if event.index == move_touch_index:
            var offset: Vector2 = event.position - move_touch_origin
            touch_move = (offset / touch_move_radius).limit_length(1.0)
        elif event.index != jump_touch_index and event.position.x >= screen_size.x * 0.45:
            _rotate_camera(event.relative * 2.0)

    elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        _rotate_camera(event.relative)

    elif event is InputEventKey and event.pressed and not event.echo:
        if event.keycode == KEY_V:
            toggle_camera()
        elif event.keycode == KEY_E:
            interact()
        elif event.keycode == KEY_SPACE:
            request_jump()
        elif event.keycode == KEY_ESCAPE:
            Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _rotate_camera(motion: Vector2) -> void:
    rotate_y(-motion.x * mouse_sensitivity)
    camera_pivot.rotate_x(-motion.y * mouse_sensitivity)
    camera_pivot.rotation.x = clamp(camera_pivot.rotation.x, deg_to_rad(-80), deg_to_rad(80))

func _physics_process(delta: float) -> void:
    if not is_on_floor():
        velocity.y -= gravity * delta

    if jump_requested and is_on_floor():
        velocity.y = jump_velocity
        jump_requested = false

    var keyboard_dir := Vector2.ZERO
    keyboard_dir.x = float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_A))
    keyboard_dir.y = float(Input.is_key_pressed(KEY_S)) - float(Input.is_key_pressed(KEY_W))
    var input_dir := (keyboard_dir + touch_move).limit_length(1.0)

    var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
    if direction.length_squared() > 0.0001:
        velocity.x = direction.x * walk_speed
        velocity.z = direction.z * walk_speed
    else:
        velocity.x = move_toward(velocity.x, 0.0, walk_speed * delta)
        velocity.z = move_toward(velocity.z, 0.0, walk_speed * delta)

    move_and_slide()

func request_jump() -> void:
    jump_requested = true

func toggle_camera() -> void:
    first_person = not first_person
    _update_camera()

func interact() -> void:
    var nearest: Node3D = null
    var nearest_distance := interaction_distance
    for pickup in get_tree().get_nodes_in_group("pickup"):
        if not is_instance_valid(pickup) or not pickup is Node3D:
            continue
        var distance := global_position.distance_to(pickup.global_position)
        if distance <= nearest_distance:
            nearest = pickup
            nearest_distance = distance
    if nearest == null:
        if get_parent().has_method("notify_player"):
            get_parent().call("notify_player", "Nenhum recurso por perto.")
        return
    if get_parent().has_method("collect_resource"):
        get_parent().call("collect_resource", nearest)

func _update_camera() -> void:
    if first_person:
        camera.position = Vector3(0, first_person_height - camera_pivot.position.y, 0)
        camera.rotation = Vector3.ZERO
    else:
        camera.position = Vector3(0, 0, third_person_distance)
        camera.look_at(global_position + Vector3(0, 1.0, 0))
