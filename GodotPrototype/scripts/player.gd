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
var jump_buffer_timer := 0.0
var coyote_timer := 0.0
var jump_buffer_duration := 0.22
var coyote_duration := 0.14
var joystick_base: Panel
var joystick_knob: Panel
var joystick_center := Vector2.ZERO
var stamina := 100.0
var sprint_enabled := false
var sprinting := false

func _ready() -> void:
    if OS.has_feature("pc"):
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    _update_camera()
    _build_scout_model()
    _build_touch_joystick()

func _input(event: InputEvent) -> void:
    var screen_size := get_viewport().get_visible_rect().size

    if event is InputEventScreenTouch:
        if event.pressed:
            # Zona de toque ampliada para telas Android.
            if move_touch_index == -1 and event.position.x < screen_size.x * 0.28 and event.position.y > screen_size.y * 0.55:
                move_touch_index = event.index
                move_touch_origin = event.position
                touch_move = Vector2.ZERO
                if is_instance_valid(joystick_base):
                    joystick_base.set_anchors_preset(Control.PRESET_TOP_LEFT)
                    joystick_base.position = event.position - Vector2(52.0, 52.0)
                _update_joystick_visual()
        else:
            if event.index == move_touch_index:
                move_touch_index = -1
                touch_move = Vector2.ZERO
                if is_instance_valid(joystick_base):
                    joystick_base.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
                    joystick_base.position = Vector2(16.0, -120.0)
                _update_joystick_visual()
            if event.index == jump_touch_index:
                jump_touch_index = -1

    elif event is InputEventScreenDrag:
        if event.index == move_touch_index:
            var offset: Vector2 = event.position - move_touch_origin
            touch_move = (offset / 52.0).limit_length(1.0)
            _update_joystick_visual()
        elif event.index != jump_touch_index and event.position.x >= screen_size.x * 0.45 and not (event.position.y > screen_size.y * 0.55 and event.position.x > screen_size.x * 0.55):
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
    if is_on_floor():
        coyote_timer = coyote_duration
    else:
        coyote_timer = maxf(0.0, coyote_timer - delta)
        velocity.y -= gravity * delta

    if jump_requested:
        jump_buffer_timer = jump_buffer_duration
        jump_requested = false
    else:
        jump_buffer_timer = maxf(0.0, jump_buffer_timer - delta)

    if jump_buffer_timer > 0.0 and coyote_timer > 0.0:
        velocity.y = jump_velocity
        jump_buffer_timer = 0.0
        coyote_timer = 0.0

    var keyboard_dir := Vector2.ZERO
    keyboard_dir.x = float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_A))
    keyboard_dir.y = float(Input.is_key_pressed(KEY_S)) - float(Input.is_key_pressed(KEY_W))
    var input_dir := (keyboard_dir + touch_move).limit_length(1.0)

    var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
    sprinting = (sprint_enabled or Input.is_key_pressed(KEY_SHIFT)) and stamina > 0.0 and input_dir.length_squared() > 0.01
    if sprinting:
        stamina = maxf(0.0, stamina - delta * 24.0)
    else:
        stamina = minf(100.0, stamina + delta * 16.0)
    var current_speed := walk_speed * (1.65 if sprinting else 1.0)
    if direction.length_squared() > 0.0001:
        velocity.x = direction.x * current_speed
        velocity.z = direction.z * current_speed
    else:
        velocity.x = move_toward(velocity.x, 0.0, current_speed * delta)
        velocity.z = move_toward(velocity.z, 0.0, current_speed * delta)

    move_and_slide()

func toggle_sprint() -> void:
    sprint_enabled = not sprint_enabled

func _build_touch_joystick() -> void:
    var layer := CanvasLayer.new()
    layer.name = "TouchControls"
    layer.layer = 10
    add_child(layer)
    var root := Control.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    root.mouse_filter = Control.MOUSE_FILTER_IGNORE
    layer.add_child(root)

    joystick_base = Panel.new()
    joystick_base.name = "TouchJoystickBase"
    joystick_base.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
    joystick_base.position = Vector2(16, -120)
    joystick_base.size = Vector2(104, 104)
    joystick_base.mouse_filter = Control.MOUSE_FILTER_IGNORE
    var base_style := StyleBoxFlat.new()
    base_style.bg_color = Color(0.04, 0.12, 0.19, 0.48)
    base_style.border_color = Color(0.25, 0.75, 0.95, 0.85)
    base_style.set_border_width_all(2)
    base_style.set_corner_radius_all(66)
    joystick_base.add_theme_stylebox_override("panel", base_style)
    root.add_child(joystick_base)

    joystick_knob = Panel.new()
    joystick_knob.name = "TouchJoystickKnob"
    joystick_knob.position = Vector2(29, 29)
    joystick_knob.size = Vector2(46, 46)
    joystick_knob.mouse_filter = Control.MOUSE_FILTER_IGNORE
    var knob_style := StyleBoxFlat.new()
    knob_style.bg_color = Color(0.12, 0.62, 0.82, 0.82)
    knob_style.border_color = Color(0.65, 0.92, 1.0, 0.95)
    knob_style.set_border_width_all(2)
    knob_style.set_corner_radius_all(23)
    joystick_knob.add_theme_stylebox_override("panel", knob_style)
    joystick_base.add_child(joystick_knob)
    joystick_center = Vector2(68.0, get_viewport().get_visible_rect().size.y - 68.0)

func _update_joystick_visual() -> void:
    if not is_instance_valid(joystick_knob):
        return
    joystick_knob.position = Vector2(29, 29) + touch_move * 28.0

func request_jump() -> void:
    jump_requested = true
    jump_buffer_timer = jump_buffer_duration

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


func _build_scout_model() -> void:
    var old_body := get_node_or_null("VisibleBody")
    if old_body:
        old_body.visible = false
    var suit := StandardMaterial3D.new()
    suit.albedo_color = Color(0.075, 0.20, 0.30)
    suit.metallic = 0.48
    suit.roughness = 0.38
    var armor := StandardMaterial3D.new()
    armor.albedo_color = Color(0.12, 0.62, 0.82)
    armor.metallic = 0.55
    armor.roughness = 0.3
    var visor := StandardMaterial3D.new()
    visor.albedo_color = Color(0.015, 0.12, 0.20)
    visor.metallic = 0.7
    visor.emission_enabled = true
    visor.emission = Color(0.02, 0.28, 0.42)
    _add_suit_piece("Torso", CapsuleMesh.new(), Vector3(0, 0.02, 0), Vector3(0.78, 0.82, 0.52), suit)
    _add_suit_piece("ChestArmor", BoxMesh.new(), Vector3(0, 0.12, -0.25), Vector3(0.64, 0.48, 0.12), armor)
    _add_suit_piece("Helmet", SphereMesh.new(), Vector3(0, 0.72, 0), Vector3(0.56, 0.58, 0.56), armor)
    _add_suit_piece("Visor", SphereMesh.new(), Vector3(0, 0.76, -0.22), Vector3(0.39, 0.28, 0.18), visor)
    _add_suit_piece("Backpack", BoxMesh.new(), Vector3(0, 0.05, 0.30), Vector3(0.48, 0.62, 0.28), suit)
    _add_suit_piece("ChestControl", BoxMesh.new(), Vector3(0, -0.03, -0.325), Vector3(0.27, 0.20, 0.045), visor)
    _add_suit_piece("WaistBelt", BoxMesh.new(), Vector3(0, -0.38, 0), Vector3(0.62, 0.13, 0.48), armor)
    _add_suit_piece("LifeSupport", CylinderMesh.new(), Vector3(0, 0.10, 0.48), Vector3(0.18, 0.68, 0.18), armor)
    var status_light := StandardMaterial3D.new()
    status_light.albedo_color = Color(0.12, 0.92, 1.0)
    status_light.emission_enabled = true
    status_light.emission = Color(0.04, 0.65, 0.95)
    _add_suit_piece("ChestStatusLight", SphereMesh.new(), Vector3(0.19, 0.12, -0.36), Vector3(0.075, 0.075, 0.035), status_light)
    for side in [-1.0, 1.0]:
        _add_suit_piece("Shoulder", SphereMesh.new(), Vector3(side * 0.48, 0.22, 0), Vector3(0.32, 0.32, 0.32), armor)
        _add_suit_piece("Arm", CapsuleMesh.new(), Vector3(side * 0.52, -0.22, -0.02), Vector3(0.22, 0.58, 0.22), suit)
        _add_suit_piece("Leg", CapsuleMesh.new(), Vector3(side * 0.20, -0.65, 0), Vector3(0.25, 0.60, 0.28), suit)
        _add_suit_piece("Boot", BoxMesh.new(), Vector3(side * 0.20, -0.91, -0.08), Vector3(0.30, 0.16, 0.42), armor)

func _add_suit_piece(label: String, mesh: Mesh, pos: Vector3, piece_scale: Vector3, mat: Material) -> void:
    var part := MeshInstance3D.new()
    part.name = label
    part.mesh = mesh
    part.position = pos
    part.scale = piece_scale
    part.material_override = mat
    add_child(part)
