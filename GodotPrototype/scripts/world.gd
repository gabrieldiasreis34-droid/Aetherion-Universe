extends Node3D

@onready var player: CharacterBody3D = $Player
var hunger := 100.0
var thirst := 100.0
var collected := 0
var hunger_bar: ProgressBar
var thirst_bar: ProgressBar
var resource_label: Label
var message_label: Label
var message_time := 0.0
var terrain_noise := FastNoiseLite.new()

func _ready() -> void:
    _build_planet()
    _build_hud()
    _show_message("SETOR INICIAL // Explore e colete cristais")

func _process(delta: float) -> void:
    hunger = maxf(0.0, hunger - delta * 0.12)
    thirst = maxf(0.0, thirst - delta * 0.2)
    hunger_bar.value = hunger
    thirst_bar.value = thirst
    resource_label.text = "CRISTAIS: %d" % collected
    if message_time > 0.0:
        message_time -= delta
        if message_time <= 0.0:
            message_label.text = "E / INTERAGIR: coletar recurso próximo"

func _build_planet() -> void:
    var rng := RandomNumberGenerator.new()
    rng.seed = 481516
    terrain_noise.seed = 24680
    terrain_noise.frequency = 0.018
    terrain_noise.fractal_octaves = 4
    _create_terrain()
    var rock_mat := _material(Color(0.20, 0.25, 0.29), 0.95)
    var flora_mat := _material(Color(0.18, 0.48, 0.32), 0.8)
    var glow_mat := _material(Color(0.08, 0.85, 1.0), 0.3, Color(0.02, 0.55, 0.9))
    var trunk_mat := _material(Color(0.25, 0.18, 0.14), 0.95)
    for i in range(42):
        var x := rng.randf_range(-65.0, 65.0)
        var z := rng.randf_range(-65.0, 65.0)
        if Vector2(x, z).length() < 8.0:
            continue
        var rock := MeshInstance3D.new()
        var rock_mesh := SphereMesh.new()
        rock_mesh.radius = rng.randf_range(0.65, 1.7)
        rock_mesh.radial_segments = 7
        rock_mesh.rings = 5
        rock_mesh.height = rock_mesh.radius * 1.5
        rock_mesh.material = rock_mat
        rock.mesh = rock_mesh
        rock.position = Vector3(x, rock_mesh.radius * 0.55, z)
        rock.scale = Vector3(rng.randf_range(0.8, 1.8), rng.randf_range(0.6, 1.2), rng.randf_range(0.8, 1.5))
        add_child(rock)
    for i in range(34):
        var x := rng.randf_range(-58.0, 58.0)
        var z := rng.randf_range(-58.0, 58.0)
        if Vector2(x, z).length() < 7.0:
            continue
        var plant := Node3D.new()
        plant.position = Vector3(x, 0.0, z)
        add_child(plant)
        var stem := MeshInstance3D.new()
        var stem_mesh := CylinderMesh.new()
        stem_mesh.top_radius = 0.08
        stem_mesh.bottom_radius = 0.22
        stem_mesh.height = rng.randf_range(1.2, 2.8)
        stem_mesh.material = trunk_mat
        stem.mesh = stem_mesh
        stem.position.y = stem_mesh.height * 0.5
        plant.add_child(stem)
        var crown := MeshInstance3D.new()
        var crown_mesh := SphereMesh.new()
        crown_mesh.radial_segments = 8
        crown_mesh.rings = 5
        crown_mesh.radius = rng.randf_range(0.55, 1.0)
        crown_mesh.height = crown_mesh.radius * 1.6
        crown_mesh.material = flora_mat
        crown.mesh = crown_mesh
        crown.position.y = stem_mesh.height
        crown.scale = Vector3(0.8, 1.2, 0.8)
        plant.add_child(crown)
    for i in range(12):
        var angle := TAU * float(i) / 12.0
        var pos := Vector3(cos(angle) * rng.randf_range(12.0, 38.0), 0.0, sin(angle) * rng.randf_range(12.0, 38.0))
        _create_crystal(pos, glow_mat)
    _create_outpost()
    _create_creature(Vector3(9, 0, -13), flora_mat, glow_mat)

func _create_crystal(pos: Vector3, mat: StandardMaterial3D) -> void:
    var pickup := Area3D.new()
    pickup.name = "CristalEnergia"
    pickup.add_to_group("pickup")
    pickup.set_meta("resource_name", "Cristal de energia")
    pickup.position = pos
    var mesh_instance := MeshInstance3D.new()
    var mesh := PrismMesh.new()
    mesh.size = Vector3(0.7, 1.7, 0.7)
    mesh.material = mat
    mesh_instance.mesh = mesh
    mesh_instance.position.y = 0.9
    pickup.add_child(mesh_instance)
    var collision := CollisionShape3D.new()
    var shape := SphereShape3D.new()
    shape.radius = 1.6
    collision.shape = shape
    pickup.add_child(collision)
    add_child(pickup)

func _create_outpost() -> void:
    var base := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = Vector3(7, 2.8, 5)
    box.material = _material(Color(0.19, 0.27, 0.34), 0.55)
    base.mesh = box
    base.position = Vector3(-13, 1.4, -15)
    add_child(base)
    var roof := MeshInstance3D.new()
    var roof_mesh := BoxMesh.new()
    roof_mesh.size = Vector3(7.5, 0.35, 5.5)
    roof_mesh.material = _material(Color(0.08, 0.55, 0.72), 0.35, Color(0.02, 0.25, 0.4))
    roof.mesh = roof_mesh
    roof.position = Vector3(-13, 2.95, -15)
    add_child(roof)
    for x in [-15.0, -11.0]:
        var window := MeshInstance3D.new()
        var window_mesh := BoxMesh.new()
        window_mesh.size = Vector3(0.9, 0.8, 0.12)
        window_mesh.material = _material(Color(0.05, 0.75, 0.95), 0.2, Color(0.02, 0.5, 0.8))
        window.mesh = window_mesh
        window.position = Vector3(x, 1.7, -12.43)
        add_child(window)

func _create_creature(pos: Vector3, body_mat: StandardMaterial3D, eye_mat: StandardMaterial3D) -> void:
    var creature := Node3D.new()
    creature.name = "FaunaAlienigena"
    creature.position = pos
    add_child(creature)
    var body := MeshInstance3D.new()
    var body_mesh := SphereMesh.new()
    body_mesh.radial_segments = 10
    body_mesh.rings = 7
    body_mesh.radius = 0.85
    body_mesh.height = 1.4
    body_mesh.material = body_mat
    body.mesh = body_mesh
    body.position.y = 0.85
    body.scale = Vector3(1.25, 0.8, 1.0)
    creature.add_child(body)
    for side in [-1.0, 1.0]:
        var eye := MeshInstance3D.new()
        var eye_mesh := SphereMesh.new()
        eye_mesh.radius = 0.13
        eye_mesh.height = 0.13
        eye_mesh.material = eye_mat
        eye.mesh = eye_mesh
        eye.position = Vector3(side * 0.32, 1.0, -0.72)
        creature.add_child(eye)

func _material(color: Color, roughness: float, emission: Color = Color.BLACK) -> StandardMaterial3D:
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.roughness = roughness
    if emission != Color.BLACK:
        mat.emission_enabled = true
        mat.emission = emission
    return mat

func _build_hud() -> void:
    var layer := CanvasLayer.new()
    layer.name = "GameHUD"
    add_child(layer)
    var root := Control.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    root.mouse_filter = Control.MOUSE_FILTER_IGNORE
    layer.add_child(root)
    var panel := PanelContainer.new()
    panel.position = Vector2(18, 18)
    panel.custom_minimum_size = Vector2(310, 150)
    root.add_child(panel)
    var column := VBoxContainer.new()
    panel.add_child(column)
    var title := Label.new()
    title.text = "AETHERION // EXPLORAÇÃO"
    title.add_theme_font_size_override("font_size", 19)
    column.add_child(title)
    var info := Label.new()
    info.text = "PLANETA: NEXUS-01  |  SETOR: 04"
    column.add_child(info)
    hunger_bar = _add_bar(column, "FOME")
    thirst_bar = _add_bar(column, "SEDE")
    resource_label = Label.new()
    resource_label.text = "CRISTAIS: 0"
    column.add_child(resource_label)
    message_label = Label.new()
    message_label.text = "E / INTERAGIR: coletar recurso próximo"
    message_label.position = Vector2(18, 178)
    message_label.add_theme_font_size_override("font_size", 16)
    root.add_child(message_label)
    var controls := HBoxContainer.new()
    controls.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
    controls.position = Vector2(-300, -100)
    controls.size = Vector2(282, 76)
    controls.add_theme_constant_override("separation", 10)
    root.add_child(controls)
    _add_button(controls, "PULAR", _on_jump)
    _add_button(controls, "USAR", _on_interact)
    _add_button(controls, "CÂMERA", _on_camera)
    var joystick_hint := Label.new()
    joystick_hint.text = "◉  JOYSTICK"
    joystick_hint.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
    joystick_hint.position = Vector2(24, -88)
    joystick_hint.add_theme_font_size_override("font_size", 17)
    root.add_child(joystick_hint)

func _add_bar(parent: VBoxContainer, caption: String) -> ProgressBar:
    var row := HBoxContainer.new()
    parent.add_child(row)
    var label := Label.new()
    label.text = caption
    label.custom_minimum_size.x = 58
    row.add_child(label)
    var bar := ProgressBar.new()
    bar.custom_minimum_size = Vector2(210, 16)
    bar.max_value = 100
    bar.value = 100
    bar.show_percentage = false
    row.add_child(bar)
    return bar

func _add_button(parent: HBoxContainer, caption: String, callback: Callable) -> void:
    var button := Button.new()
    button.text = caption
    button.custom_minimum_size = Vector2(86, 64)
    button.add_theme_font_size_override("font_size", 15)
    button.pressed.connect(callback)
    parent.add_child(button)

func _on_jump() -> void:
    player.call("request_jump")

func _on_interact() -> void:
    player.call("interact")

func _on_camera() -> void:
    player.call("toggle_camera")

func _show_message(value: String) -> void:
    message_label.text = value
    message_time = 4.0

func notify_player(value: String) -> void:
    _show_message(value)

func collect_resource(node: Node) -> void:
    collected += 1
    node.queue_free()
    _show_message("Cristal coletado! +1 energia")


func _height_at(x: float, z: float) -> float:
    return terrain_noise.get_noise_2d(x, z) * 3.0

func _create_terrain() -> void:
    var vertices := PackedVector3Array()
    var indices := PackedInt32Array()
    var colors := PackedColorArray()
    var resolution := 64
    var extent := 90.0
    for z in range(resolution + 1):
        for x in range(resolution + 1):
            var px := (float(x) / resolution - 0.5) * extent * 2.0
            var pz := (float(z) / resolution - 0.5) * extent * 2.0
            var h := _height_at(px, pz)
            vertices.append(Vector3(px, h, pz))
            var shade := clampf(0.42 + h * 0.035, 0.25, 0.62)
            colors.append(Color(0.10 + shade * 0.20, 0.18 + shade * 0.35, 0.16 + shade * 0.16))
    for z in range(resolution):
        for x in range(resolution):
            var a := z * (resolution + 1) + x
            var b := a + 1
            var c := a + resolution + 1
            var d := c + 1
            indices.append_array(PackedInt32Array([a, c, b, b, c, d]))
    var arrays := []
    arrays.resize(Mesh.ARRAY_MAX)
    arrays[Mesh.ARRAY_VERTEX] = vertices
    arrays[Mesh.ARRAY_INDEX] = indices
    arrays[Mesh.ARRAY_COLOR] = colors
    var terrain_mesh := ArrayMesh.new()
    terrain_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
    var surface_mat := _material(Color.WHITE, 1.0)
    surface_mat.vertex_color_use_as_albedo = true
    terrain_mesh.surface_set_material(0, surface_mat)
    var terrain := MeshInstance3D.new()
    terrain.name = "TerrenoComRelevo"
    terrain.mesh = terrain_mesh
    add_child(terrain)
    var body := StaticBody3D.new()
    var collision := CollisionShape3D.new()
    collision.shape = terrain_mesh.create_trimesh_shape()
    body.add_child(collision)
    add_child(body)
    var old_ground := get_node_or_null("Ground")
    if old_ground:
        old_ground.visible = false
        var old_collision := old_ground.get_node_or_null("Collision")
        if old_collision:
            old_collision.set_deferred("disabled", true)
