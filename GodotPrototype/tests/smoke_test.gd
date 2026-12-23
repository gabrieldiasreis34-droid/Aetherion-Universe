extends SceneTree

func _initialize() -> void:
    call_deferred("_run_smoke_test")

func _run_smoke_test() -> void:
    var packed := load("res://scenes/main.tscn") as PackedScene
    assert(packed != null, "A cena principal precisa carregar")
    var scene := packed.instantiate()
    root.add_child(scene)
    await process_frame
    assert(scene.get_node_or_null("Player") != null, "Personagem ausente")
    assert(scene.get_node_or_null("Ground") != null, "Terreno ausente")
    assert(scene.get_node_or_null("GameHUD") != null, "HUD ausente")
    assert(get_nodes_in_group("pickup").size() == 12, "Quantidade de cristais inesperada")
    assert(scene.get_node_or_null("FaunaAlienigena") == null, "Fauna deve estar dentro da cena procedural")
    print("SMOKE TEST OK: cena, jogador, terreno, HUD e 12 cristais carregados.")
    quit()
