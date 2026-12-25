extends SceneTree

func _initialize() -> void:
    call_deferred("_run_smoke_test")

func _run_smoke_test() -> void:
    var packed := load("res://scenes/main.tscn") as PackedScene
    assert(packed != null, "A cena principal precisa carregar")
    var scene := packed.instantiate()
    root.add_child(scene)
    await process_frame

    var player := scene.get_node_or_null("Player")
    assert(player != null, "Personagem ausente")
    assert(scene.get_node_or_null("Ground") != null, "Terreno ausente")
    assert(scene.get_node_or_null("GameHUD") != null, "HUD ausente")
    assert(scene.get_node_or_null("FaunaAlienigena") != null, "Criatura alienígena ausente")
    var outpost := scene.get_node_or_null("PostoAvancadoNexus")
    assert(outpost != null, "Posto avançado de Nexus-01 ausente")
    assert(outpost.get_node_or_null("ModuloHabitavel") != null, "Módulo habitável ausente")
    assert(outpost.get_node_or_null("PlataformaDePouso") != null, "Plataforma de pouso ausente")
    assert(outpost.get_node_or_null("AntenaDeComunicacao") != null, "Antena do posto ausente")
    assert(outpost.get_node_or_null("Porta") != null, "Entrada do posto ausente")
    assert(get_nodes_in_group("pickup").size() == 23, "Quantidade inicial de recursos inesperada")

    assert(player.has_method("request_jump"), "Comando de pulo ausente")
    scene.call("_on_jump")
    assert(player.get("jump_requested") == true, "Botão de pulo não acionou o personagem")
    assert(float(player.get("jump_buffer_timer")) > 0.0, "Pulo não foi armazenado")
    assert(player.get_node_or_null("TouchControls/TouchJoystickBase") != null, "Base visual do joystick ausente")
    assert(player.get_node_or_null("TouchControls/TouchJoystickBase/TouchJoystickKnob") != null, "Alavanca visual do joystick ausente")

    # Simula a sequência real de toque e arrasto recebida no Android.
    var touch_down := InputEventScreenTouch.new()
    touch_down.index = 3
    touch_down.position = Vector2(60.0, get_root().get_visible_rect().size.y - 70.0)
    touch_down.pressed = true
    player.call("_input", touch_down)
    var touch_drag := InputEventScreenDrag.new()
    touch_drag.index = 3
    touch_drag.position = touch_down.position + Vector2(42.0, 0.0)
    touch_drag.relative = Vector2(42.0, 0.0)
    player.call("_input", touch_drag)
    assert(player.get("move_touch_index") == 3, "Toque inicial do joystick não foi reconhecido")
    assert(Vector2(player.get("touch_move")).x > 0.5, "Arrasto do joystick não gerou movimento")
    var touch_up := InputEventScreenTouch.new()
    touch_up.index = 3
    touch_up.position = touch_drag.position
    touch_up.pressed = false
    player.call("_input", touch_up)
    assert(player.get("move_touch_index") == -1, "Soltar o joystick não encerrou o toque")
    assert(Vector2(player.get("touch_move")).length() == 0.0, "Joystick não voltou ao repouso")

    assert(player.has_method("toggle_camera"), "Alternância de câmera ausente")
    var initial_camera_mode: bool = player.get("first_person")
    player.call("toggle_camera")
    assert(player.get("first_person") != initial_camera_mode, "Alternância de câmera não funcionou")

    assert(player.has_method("interact"), "Comando de interação ausente")
    assert(player.has_method("toggle_sprint"), "Corrida não foi implementada")
    scene.call("_on_sprint")
    assert(player.get("sprint_enabled") == true, "Botão de corrida não acionou o personagem")
    player.set("touch_move", Vector2(1, 0))
    player.call("_physics_process", 0.1)
    assert(player.get("sprinting") == true, "Corrida não ativou durante o movimento")
    assert(float(player.get("stamina")) < 100.0, "Corrida não consumiu fôlego")
    player.set("touch_move", Vector2.ZERO)
    player.call("toggle_sprint")
    var first_pickup := get_nodes_in_group("pickup")[0] as Node3D
    player.global_position = first_pickup.global_position + Vector3(0, 0, 1)
    player.call("interact")
    await process_frame
    assert(get_nodes_in_group("pickup").size() == 22, "Interação não coletou o cristal próximo")
    assert(scene.get("collected") == 1, "Contador de recursos não foi atualizado")
    var inventory: Dictionary = scene.get("inventory")
    assert(inventory["crystal"] == 1, "Inventário não registrou o cristal")
    assert(inventory.has("fruit") and inventory.has("water"), "Categorias de consumíveis ausentes")
    assert(scene.has_method("_consume_fruit") and scene.has_method("_consume_water"), "Consumo de itens ausente")
    inventory["fruit"] = 1
    scene.set("hunger", 40.0)
    scene.call("_consume_fruit")
    assert(scene.get("hunger") > 40.0, "Consumir fruta não recuperou a fome")
    inventory["water"] = 1
    scene.set("thirst", 30.0)
    scene.call("_consume_water")
    assert(scene.get("thirst") > 30.0, "Consumir água não recuperou a sede")

    assert(scene.has_method("_toggle_inventory"), "Inventário ausente")
    scene.call("_toggle_inventory")
    assert(scene.get("inventory_open") == true, "Inventário não abriu")
    scene.set("collected", 3)
    scene.call("_build_beacon_near_player")
    await process_frame
    assert(scene.get("collected") == 0, "Construção não consumiu os cristais")
    assert(scene.get("built_structures") == 1, "Contador de construções não atualizou")
    assert(scene.get_node_or_null("BalizaConstruida") != null, "Baliza construída não foi criada")
    assert(scene.get("creature") != null, "Referência da criatura animada ausente")
    assert(scene.has_method("_save_game") and scene.has_method("_load_game"), "Sistema de salvamento ausente")
    scene.call("_save_game")
    inventory["crystal"] = 99
    scene.call("_load_game")
    assert(scene.get("inventory")["crystal"] == 0, "Inventário não foi restaurado do salvamento")
    assert(scene.get("built_structures") == 1, "Estruturas não foram restauradas")
    assert(scene.get_node_or_null("BalizaConstruida") != null, "Baliza sumiu após carregar")
    assert(get_nodes_in_group("pickup").size() == 22, "Recursos restantes não foram restaurados")
    assert(scene.has_method("_update_day_night"), "Ciclo dia-noite ausente")

    print("SMOKE TEST OK: controles, HUD, coleta, inventário, construção, salvamento, fauna e ciclo dia-noite.")
    quit()
