extends Node3D

@onready var player: CharacterBody3D = $Player
var hunger := 100.0
var thirst := 100.0
var health := 100.0
var collected := 0
var inventory := {"crystal": 0, "fruit": 0, "water": 0}
var hunger_bar: ProgressBar
var thirst_bar: ProgressBar
var health_bar: ProgressBar
var stamina_bar: ProgressBar
var resource_label: Label
var message_label: Label
var message_time := 0.0
var terrain_noise := FastNoiseLite.new()
var creature: Node3D
var creature_phase := 0.0
var creature_base_y := 0.0
var inventory_label: Label
var inventory_details: Label
var structures_label: Label
var inventory_open := false
var built_structures := 0
var save_elapsed := 0.0
var day_cycle_time := 0.0
var day_cycle_duration := 240.0
var creature_target := Vector3.ZERO
var creature_ai_timer := 0.0
var random_ai := RandomNumberGenerator.new()
var beacon_positions: Array[Vector3] = []
var sun_light: DirectionalLight3D
const SAVE_PATH := "user://aetherion_save.json"

func _ready() -> void:
    random_ai.randomize()
    sun_light = get_node_or_null("Sun") as DirectionalLight3D
    var multitouch_buttons := preload("res://scripts/multitouch_buttons.gd").new()
    multitouch_buttons.name = "MultitouchButtonManager"
    add_child(multitouch_buttons)
    _build_planet()
    _build_hud()
    _load_game()
    _show_message("SETOR INICIAL // Progresso salvo automaticamente")

func _process(delta: float) -> void:
    hunger = maxf(0.0, hunger - delta * 0.12)
    thirst = maxf(0.0, thirst - delta * 0.2)
    if hunger <= 0.0 or thirst <= 0.0:
        health = maxf(0.0, health - delta * (0.8 if hunger <= 0.0 and thirst <= 0.0 else 0.4))
    elif hunger > 65.0 and thirst > 65.0:
        health = minf(100.0, health + delta * 0.15)
    hunger_bar.value = hunger
    thirst_bar.value = thirst
    health_bar.value = health
    stamina_bar.value = float(player.get("stamina"))
    resource_label.text = "CRISTAIS: %d" % collected
    inventory_label.text = "ENERGIA: %d cristais" % collected
    structures_label.text = "ESTRUTURAS: %d" % built_structures
    _animate_creature(delta)
    _update_day_night(delta)
    save_elapsed += delta
    if save_elapsed >= 15.0:
        save_elapsed = 0.0
        _save_game()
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
        rock.position = Vector3(x, _height_at(x, z) + rock_mesh.radius * 0.48, z)
        rock.scale = Vector3(rng.randf_range(0.8, 1.8), rng.randf_range(0.6, 1.2), rng.randf_range(0.8, 1.5))
        add_child(rock)
    for i in range(30):
        var x := rng.randf_range(-58.0, 58.0)
        var z := rng.randf_range(-58.0, 58.0)
        if Vector2(x, z).length() < 9.0:
            continue
        var variant := i % 3
        _create_alien_plant(Vector3(x, _height_at(x, z), z), variant, rng, flora_mat, trunk_mat, glow_mat)
    for i in range(12):
        var angle := TAU * float(i) / 12.0
        var px := cos(angle) * rng.randf_range(12.0, 38.0)
        var pz := sin(angle) * rng.randf_range(12.0, 38.0)
        var pos := Vector3(px, _height_at(px, pz), pz)
        _create_crystal(pos, glow_mat)
    for i in range(6):
        var fruit_x := rng.randf_range(-42.0, 42.0)
        var fruit_z := rng.randf_range(-42.0, 42.0)
        _create_consumable(Vector3(fruit_x, _height_at(fruit_x, fruit_z), fruit_z), "fruit")
    for i in range(5):
        var water_x := rng.randf_range(-48.0, 48.0)
        var water_z := rng.randf_range(-48.0, 48.0)
        _create_consumable(Vector3(water_x, _height_at(water_x, water_z), water_z), "water")
    _create_outpost()
    _create_creature(Vector3(9, _height_at(9, -13), -13), flora_mat, glow_mat)

func _create_alien_plant(pos: Vector3, variant: int, rng: RandomNumberGenerator, flora_mat: StandardMaterial3D, trunk_mat: StandardMaterial3D, glow_mat: StandardMaterial3D) -> void:
    var plant := Node3D.new()
    plant.name = "FloraNexus01"
    plant.position = pos
    plant.rotation.y = rng.randf_range(0.0, TAU)
    add_child(plant)

    var stem := MeshInstance3D.new()
    var stem_mesh := CylinderMesh.new()
    stem_mesh.top_radius = 0.045 if variant == 1 else 0.09
    stem_mesh.bottom_radius = 0.18 if variant != 1 else 0.11
    stem_mesh.height = rng.randf_range(1.5, 2.8) if variant != 2 else 1.15
    stem_mesh.radial_segments = 7
    stem_mesh.material = trunk_mat
    stem.mesh = stem_mesh
    stem.position.y = stem_mesh.height * 0.5
    plant.add_child(stem)

    var leaf_count := 5 if variant == 0 else (7 if variant == 1 else 4)
    for leaf_index in range(leaf_count):
        var angle := TAU * float(leaf_index) / float(leaf_count)
        var leaf := MeshInstance3D.new()
        var leaf_mesh := SphereMesh.new()
        leaf_mesh.radial_segments = 8
        leaf_mesh.rings = 5
        leaf_mesh.radius = 0.55 if variant == 0 else 0.38
        leaf_mesh.height = leaf_mesh.radius * 1.5
        leaf_mesh.material = flora_mat
        leaf.mesh = leaf_mesh
        var spread := 0.55 if variant != 2 else 0.35
        leaf.position = Vector3(cos(angle) * spread, stem_mesh.height * (0.58 + 0.12 * sin(angle * 2.0)), sin(angle) * spread)
        leaf.scale = Vector3(0.55, 0.95, 0.34) if variant == 1 else Vector3(0.8, 0.62, 0.48)
        leaf.rotation.z = -cos(angle) * 0.42
        leaf.rotation.x = sin(angle) * 0.42
        plant.add_child(leaf)

    var pod_count := 2 if variant == 2 else 3
    for pod_index in range(pod_count):
        var pod := MeshInstance3D.new()
        var pod_mesh := SphereMesh.new()
        pod_mesh.radius = 0.16 if variant == 2 else 0.12
        pod_mesh.height = pod_mesh.radius * 1.8
        pod_mesh.material = glow_mat
        pod.mesh = pod_mesh
        var angle := TAU * float(pod_index) / float(pod_count) + 0.4
        pod.position = Vector3(cos(angle) * 0.28, stem_mesh.height * 0.78, sin(angle) * 0.28)
        plant.add_child(pod)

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

func _create_consumable(pos: Vector3, kind: String) -> void:
    var pickup := Area3D.new()
    pickup.name = "Recurso_" + kind
    pickup.add_to_group("pickup")
    pickup.set_meta("resource_type", kind)
    pickup.position = pos
    var visual := MeshInstance3D.new()
    if kind == "fruit":
        var fruit_mesh := SphereMesh.new()
        fruit_mesh.radius = 0.38
        fruit_mesh.height = 0.62
        fruit_mesh.material = _material(Color(0.95, 0.34, 0.12), 0.3, Color(0.25, 0.04, 0.01))
        visual.mesh = fruit_mesh
        visual.position.y = 0.45
    else:
        var water_mesh := CapsuleMesh.new()
        water_mesh.radius = 0.24
        water_mesh.height = 0.85
        water_mesh.material = _material(Color(0.08, 0.62, 0.95), 0.2, Color(0.02, 0.24, 0.65))
        visual.mesh = water_mesh
        visual.position.y = 0.48
    pickup.add_child(visual)
    var collision := CollisionShape3D.new()
    var shape := SphereShape3D.new()
    shape.radius = 1.5
    collision.shape = shape
    pickup.add_child(collision)
    add_child(pickup)

func _create_outpost() -> void:
    var outpost := Node3D.new()
    outpost.name = "PostoAvancadoNexus"
    var ground_y := _height_at(-13.0, -15.0)
    outpost.position = Vector3(-13.0, ground_y, -15.0)
    add_child(outpost)

    var hull_mat := _material(Color(0.105, 0.17, 0.23), 0.62)
    var armor_mat := _material(Color(0.24, 0.34, 0.40), 0.48)
    var trim_mat := _material(Color(0.06, 0.56, 0.72), 0.32, Color(0.015, 0.22, 0.34))
    var glass_mat := _material(Color(0.025, 0.30, 0.42), 0.18, Color(0.01, 0.12, 0.2))

    var foundation := MeshInstance3D.new()
    foundation.name = "Fundacao"
    var foundation_mesh := BoxMesh.new()
    foundation_mesh.size = Vector3(8.2, 0.32, 6.2)
    foundation_mesh.material = armor_mat
    foundation.mesh = foundation_mesh
    foundation.position = Vector3(0.0, 0.16, 0.0)
    outpost.add_child(foundation)

    var habitat := MeshInstance3D.new()
    habitat.name = "ModuloHabitavel"
    var habitat_mesh := BoxMesh.new()
    habitat_mesh.size = Vector3(6.8, 2.7, 4.8)
    habitat_mesh.material = hull_mat
    habitat.mesh = habitat_mesh
    habitat.position = Vector3(0.0, 1.65, 0.0)
    outpost.add_child(habitat)

    var roof := MeshInstance3D.new()
    roof.name = "CoberturaBlindada"
    var roof_mesh := BoxMesh.new()
    roof_mesh.size = Vector3(7.25, 0.28, 5.25)
    roof_mesh.material = armor_mat
    roof.mesh = roof_mesh
    roof.position = Vector3(0.0, 3.08, 0.0)
    outpost.add_child(roof)

    var entrance := MeshInstance3D.new()
    entrance.name = "Porta"
    var entrance_mesh := BoxMesh.new()
    entrance_mesh.size = Vector3(1.15, 2.0, 0.16)
    entrance_mesh.material = trim_mat
    entrance.mesh = entrance_mesh
    entrance.position = Vector3(0.0, 1.25, -2.49)
    outpost.add_child(entrance)

    for side in [-1.0, 1.0]:
        var window := MeshInstance3D.new()
        window.name = "Janela"
        var window_mesh := BoxMesh.new()
        window_mesh.size = Vector3(1.25, 0.82, 0.10)
        window_mesh.material = glass_mat
        window.mesh = window_mesh
        window.position = Vector3(side * 2.05, 1.9, -2.47)
        outpost.add_child(window)

        var corner_light := MeshInstance3D.new()
        corner_light.name = "LuzEstrutural"
        var light_mesh := BoxMesh.new()
        light_mesh.size = Vector3(0.12, 1.55, 0.12)
        light_mesh.material = trim_mat
        corner_light.mesh = light_mesh
        corner_light.position = Vector3(side * 3.18, 1.85, -2.48)
        outpost.add_child(corner_light)

    var landing_pad := MeshInstance3D.new()
    landing_pad.name = "PlataformaDePouso"
    var pad_mesh := CylinderMesh.new()
    pad_mesh.top_radius = 3.6
    pad_mesh.bottom_radius = 3.9
    pad_mesh.height = 0.22
    pad_mesh.radial_segments = 32
    pad_mesh.material = armor_mat
    landing_pad.mesh = pad_mesh
    landing_pad.position = Vector3(0.0, 0.13, -7.2)
    outpost.add_child(landing_pad)

    for i in range(4):
        var pad_marker := MeshInstance3D.new()
        pad_marker.name = "MarcadorDePouso"
        var marker_mesh := BoxMesh.new()
        marker_mesh.size = Vector3(0.16, 0.035, 1.0)
        marker_mesh.material = trim_mat
        pad_marker.mesh = marker_mesh
        var angle := TAU * float(i) / 4.0
        pad_marker.position = Vector3(cos(angle) * 2.45, 0.255, -7.2 + sin(angle) * 2.45)
        pad_marker.rotation.y = -angle
        outpost.add_child(pad_marker)

    var antenna := MeshInstance3D.new()
    antenna.name = "AntenaDeComunicacao"
    var antenna_mesh := CylinderMesh.new()
    antenna_mesh.top_radius = 0.035
    antenna_mesh.bottom_radius = 0.07
    antenna_mesh.height = 2.5
    antenna_mesh.material = armor_mat
    antenna.mesh = antenna_mesh
    antenna.position = Vector3(2.65, 4.45, 1.65)
    outpost.add_child(antenna)

    var antenna_light := MeshInstance3D.new()
    antenna_light.name = "Sinalizador"
    var signal_mesh := SphereMesh.new()
    signal_mesh.radius = 0.16
    signal_mesh.height = 0.24
    signal_mesh.material = trim_mat
    antenna_light.mesh = signal_mesh
    antenna_light.position = Vector3(2.65, 5.72, 1.65)
    outpost.add_child(antenna_light)

    var sign := MeshInstance3D.new()
    sign.name = "IdentificacaoNexus"
    var sign_mesh := BoxMesh.new()
    sign_mesh.size = Vector3(2.1, 0.32, 0.08)
    sign_mesh.material = trim_mat
    sign.mesh = sign_mesh
    sign.position = Vector3(0.0, 2.82, -2.53)
    outpost.add_child(sign)

func _create_creature(pos: Vector3, body_mat: StandardMaterial3D, eye_mat: StandardMaterial3D) -> void:
    var creature := Node3D.new()
    creature.name = "FaunaAlienigena"
    creature.position = pos
    creature_base_y = pos.y
    creature_target = pos
    self.creature = creature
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
        var leg := MeshInstance3D.new()
        var leg_mesh := CapsuleMesh.new()
        leg_mesh.radius = 0.13
        leg_mesh.height = 0.65
        leg_mesh.material = body_mat
        leg.mesh = leg_mesh
        leg.position = Vector3(side * 0.38, 0.28, 0.12)
        creature.add_child(leg)
    var tail := MeshInstance3D.new()
    var tail_mesh := CapsuleMesh.new()
    tail_mesh.radius = 0.12
    tail_mesh.height = 1.0
    tail_mesh.material = body_mat
    tail.mesh = tail_mesh
    tail.name = "Tail"
    tail.position = Vector3(0, 0.55, 0.78)
    tail.rotation.x = deg_to_rad(65)
    creature.add_child(tail)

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
    health_bar = _add_bar(column, "VIDA")
    hunger_bar = _add_bar(column, "FOME")
    thirst_bar = _add_bar(column, "SEDE")
    stamina_bar = _add_bar(column, "FÔLEGO")
    resource_label = Label.new()
    resource_label.text = "CRISTAIS: 0"
    column.add_child(resource_label)
    inventory_label = Label.new()
    inventory_label.text = "ENERGIA: 0 cristais"
    column.add_child(inventory_label)
    structures_label = Label.new()
    structures_label.text = "ESTRUTURAS: 0"
    column.add_child(structures_label)
    var inventory_button := Button.new()
    inventory_button.text = "MOCHILA / INVENTÁRIO"
    inventory_button.custom_minimum_size = Vector2(260, 34)
    inventory_button.pressed.connect(_toggle_inventory)
    column.add_child(inventory_button)
    inventory_details = Label.new()
    inventory_details.text = "Inventário vazio. Colete cristais para construir."
    inventory_details.visible = false
    inventory_details.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    column.add_child(inventory_details)
    var eat_button := Button.new()
    eat_button.text = "COMER FRUTA"
    eat_button.custom_minimum_size = Vector2(260, 34)
    eat_button.pressed.connect(_consume_fruit)
    column.add_child(eat_button)
    var drink_button := Button.new()
    drink_button.text = "BEBER ÁGUA"
    drink_button.custom_minimum_size = Vector2(260, 34)
    drink_button.pressed.connect(_consume_water)
    column.add_child(drink_button)
    var build_button := Button.new()
    build_button.text = "CONSTRUIR BALIZA (3 CRISTAIS)"
    build_button.custom_minimum_size = Vector2(260, 38)
    build_button.pressed.connect(_build_beacon_near_player)
    column.add_child(build_button)
    message_label = Label.new()
    message_label.text = "E / INTERAGIR: coletar recurso próximo"
    message_label.position = Vector2(18, 178)
    message_label.add_theme_font_size_override("font_size", 16)
    root.add_child(message_label)
    var controls := HBoxContainer.new()
    controls.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
    # Mantém os quatro botões na metade direita, sem interceptar a zona do joystick.
    controls.position = Vector2(-284, -100)
    controls.size = Vector2(274, 76)
    controls.add_theme_constant_override("separation", 6)
    root.add_child(controls)
    _add_button(controls, "PULAR", _on_jump)
    _add_button(controls, "USAR", _on_interact)
    _add_button(controls, "CÂMERA", _on_camera)
    _add_button(controls, "CORRER", _on_sprint)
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
    button.custom_minimum_size = Vector2(64, 64)
    button.add_theme_font_size_override("font_size", 15)
    button.pressed.connect(callback)
    parent.add_child(button)

func _on_jump() -> void:
    player.call("request_jump")

func _on_interact() -> void:
    player.call("interact")

func _on_camera() -> void:
    player.call("toggle_camera")

func _on_sprint() -> void:
    player.call("toggle_sprint")

func _toggle_inventory() -> void:
    inventory_open = not inventory_open
    inventory_details.visible = inventory_open
    if inventory_open:
        inventory_details.text = "CRISTAIS: %d\\nFRUTAS: %d\\nÁGUA: %d\\nEstruturas: %d\\nReceita: 3 cristais = 1 baliza." % [inventory["crystal"], inventory["fruit"], inventory["water"], built_structures]

func _build_beacon_near_player() -> void:
    if collected < 3:
        _show_message("Faltam %d cristais para construir." % (3 - collected))
        return
    collected -= 3
    inventory["crystal"] = collected
    var forward := -player.global_transform.basis.z
    var location := player.global_position + forward * 3.0
    location.y = _height_at(location.x, location.z)
    _create_beacon(location)
    beacon_positions.append(location)
    built_structures += 1
    _show_message("Baliza construída! -3 cristais.")
    if inventory_open:
        inventory_details.text = "CRISTAIS: %d\\nFRUTAS: %d\\nÁGUA: %d\\nEstruturas: %d\\nReceita: 3 cristais = 1 baliza." % [inventory["crystal"], inventory["fruit"], inventory["water"], built_structures]

func _create_beacon(pos: Vector3) -> void:
    var beacon := Node3D.new()
    beacon.name = "BalizaConstruida"
    beacon.position = pos
    add_child(beacon)
    var base := MeshInstance3D.new()
    var base_mesh := CylinderMesh.new()
    base_mesh.top_radius = 0.75
    base_mesh.bottom_radius = 0.9
    base_mesh.height = 0.28
    base_mesh.material = _material(Color(0.12, 0.20, 0.27), 0.45)
    base.mesh = base_mesh
    base.position.y = 0.14
    beacon.add_child(base)
    var mast := MeshInstance3D.new()
    var mast_mesh := CylinderMesh.new()
    mast_mesh.top_radius = 0.12
    mast_mesh.bottom_radius = 0.2
    mast_mesh.height = 2.4
    mast_mesh.material = _material(Color(0.22, 0.55, 0.68), 0.35, Color(0.02, 0.2, 0.3))
    mast.mesh = mast_mesh
    mast.position.y = 1.45
    beacon.add_child(mast)
    var lamp := MeshInstance3D.new()
    var lamp_mesh := SphereMesh.new()
    lamp_mesh.radius = 0.32
    lamp_mesh.height = 0.5
    lamp_mesh.material = _material(Color(0.15, 0.9, 1.0), 0.2, Color(0.05, 0.8, 1.0))
    lamp.mesh = lamp_mesh
    lamp.position.y = 2.8
    beacon.add_child(lamp)
    var light := OmniLight3D.new()
    light.position.y = 2.8
    light.light_color = Color(0.08, 0.7, 1.0)
    light.light_energy = 1.4
    light.omni_range = 7.0
    beacon.add_child(light)

func _animate_creature(delta: float) -> void:
    if not is_instance_valid(creature):
        return
    creature_phase += delta
    creature_ai_timer -= delta
    var to_player: Vector3 = player.global_position - creature.global_position
    var flat_to_player := Vector3(to_player.x, 0.0, to_player.z)
    if flat_to_player.length() < 7.0:
        creature_target = creature.global_position - flat_to_player.normalized() * 8.0
        creature_ai_timer = 0.6
    elif creature_ai_timer <= 0.0 or Vector2(creature_target.x - creature.position.x, creature_target.z - creature.position.z).length() < 1.2:
        creature_target = creature.position + Vector3(random_ai.randf_range(-7.0, 7.0), 0.0, random_ai.randf_range(-7.0, 7.0))
        creature_target.x = clampf(creature_target.x, -75.0, 75.0)
        creature_target.z = clampf(creature_target.z, -75.0, 75.0)
        creature_ai_timer = random_ai.randf_range(2.0, 4.5)
    var travel := Vector3(creature_target.x - creature.position.x, 0.0, creature_target.z - creature.position.z)
    if travel.length() > 0.15:
        creature.position.x += travel.normalized().x * delta * 1.15
        creature.position.z += travel.normalized().z * delta * 1.15
        creature.rotation.y = atan2(-travel.x, -travel.z)
    creature.position.y = _height_at(creature.position.x, creature.position.z) + sin(creature_phase * 2.0) * 0.06
    for child in creature.get_children():
        if child is MeshInstance3D and child.name == "Tail":
            child.rotation.z = sin(creature_phase * 2.5) * 0.18

func _update_day_night(delta: float) -> void:
    day_cycle_time = fposmod(day_cycle_time + delta, day_cycle_duration)
    var phase := day_cycle_time / day_cycle_duration * TAU
    var daylight := clampf(0.18 + 0.82 * maxf(0.0, sin(phase - PI * 0.5)), 0.12, 1.0)
    if is_instance_valid(sun_light):
        sun_light.rotation_degrees.x = -15.0 - sin(phase) * 55.0
        sun_light.rotation_degrees.y = -28.0 + cos(phase) * 20.0
        sun_light.light_energy = 0.12 + daylight * 1.35

func _show_message(value: String) -> void:
    message_label.text = value
    message_time = 4.0

func notify_player(value: String) -> void:
    _show_message(value)

func collect_resource(node: Node) -> void:
    var kind := str(node.get_meta("resource_type", "crystal"))
    if not inventory.has(kind):
        return
    inventory[kind] += 1
    if kind == "crystal":
        collected = inventory["crystal"]
        _show_message("Cristal coletado! +1 energia")
    elif kind == "fruit":
        _show_message("Fruta alienígena coletada! Use COMER FRUTA.")
    elif kind == "water":
        _show_message("Água coletada! Use BEBER ÁGUA.")
    node.queue_free()

func _consume_fruit() -> void:
    if inventory["fruit"] <= 0:
        _show_message("Você não tem frutas no inventário.")
        return
    inventory["fruit"] -= 1
    hunger = minf(100.0, hunger + 38.0)
    _show_message("Fruta consumida. Fome recuperada.")

func _consume_water() -> void:
    if inventory["water"] <= 0:
        _show_message("Você não tem água no inventário.")
        return
    inventory["water"] -= 1
    thirst = minf(100.0, thirst + 45.0)
    _show_message("Água consumida. Sede recuperada.")


func _save_game() -> void:
    var available_pickups: Array = []
    for item in get_tree().get_nodes_in_group("pickup"):
        if item is Node3D and is_instance_valid(item):
            var kind := str(item.get_meta("resource_type", "crystal"))
            var pos: Vector3 = item.position
            available_pickups.append([kind, pos.x, pos.y, pos.z])
    var structures: Array = []
    for pos in beacon_positions:
        structures.append([pos.x, pos.y, pos.z])
    var data := {
        "version": 1,
        "player_position": [player.global_position.x, player.global_position.y, player.global_position.z],
        "inventory": inventory,
        "health": health,
        "hunger": hunger,
        "thirst": thirst,
        "stamina": float(player.get("stamina")),
        "built_structures": built_structures,
        "beacons": structures,
        "pickups": available_pickups,
        "day_cycle_time": day_cycle_time
    }
    var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
    if file:
        file.store_string(JSON.stringify(data))
        file.close()

func _load_game() -> void:
    if not FileAccess.file_exists(SAVE_PATH):
        return
    var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
    if file == null:
        return
    var parsed: Variant = JSON.parse_string(file.get_as_text())
    file.close()
    if not parsed is Dictionary or int(parsed.get("version", 0)) != 1:
        return
    var data: Dictionary = parsed
    var saved_inventory: Variant = data.get("inventory", {})
    if saved_inventory is Dictionary:
        for key in ["crystal", "fruit", "water"]:
            inventory[key] = maxi(0, int(saved_inventory.get(key, 0)))
    collected = int(inventory["crystal"])
    health = clampf(float(data.get("health", 100.0)), 0.0, 100.0)
    hunger = clampf(float(data.get("hunger", 100.0)), 0.0, 100.0)
    thirst = clampf(float(data.get("thirst", 100.0)), 0.0, 100.0)
    player.set("stamina", clampf(float(data.get("stamina", 100.0)), 0.0, 100.0))
    day_cycle_time = float(data.get("day_cycle_time", 0.0))
    var player_pos: Array = data.get("player_position", [0.0, 1.0, 0.0])
    if player_pos.size() == 3:
        player.global_position = Vector3(float(player_pos[0]), float(player_pos[1]), float(player_pos[2]))
    for item in get_tree().get_nodes_in_group("pickup"):
        item.free()
    var saved_pickups: Array = data.get("pickups", [])
    for item in saved_pickups:
        if item is Array and item.size() == 4:
            var pos := Vector3(float(item[1]), float(item[2]), float(item[3]))
            if str(item[0]) == "crystal":
                _create_crystal(pos, _material(Color(0.08, 0.85, 1.0), 0.3, Color(0.02, 0.55, 0.9)))
            else:
                _create_consumable(pos, str(item[0]))
    for child in get_children():
        if child.name == "BalizaConstruida":
            child.free()
    beacon_positions.clear()
    var saved_beacons: Array = data.get("beacons", [])
    for item in saved_beacons:
        if item is Array and item.size() == 3:
            var pos := Vector3(float(item[0]), float(item[1]), float(item[2]))
            beacon_positions.append(pos)
            _create_beacon(pos)
    built_structures = maxi(int(data.get("built_structures", beacon_positions.size())), beacon_positions.size())

func _notification(what: int) -> void:
    if what == NOTIFICATION_WM_CLOSE_REQUEST:
        _save_game()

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
