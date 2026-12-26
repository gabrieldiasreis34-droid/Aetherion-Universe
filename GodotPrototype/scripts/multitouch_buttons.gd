extends Node
## Captura toques adicionais do Android e encaminha-os aos Buttons do HUD.
## O joystick continua sendo controlado por player.gd; este nó trata apenas o HUD.

var _active_touches: Dictionary = {}

func _input(event: InputEvent) -> void:
    if not event is InputEventScreenTouch:
        return

    var touch := event as InputEventScreenTouch
    if touch.pressed:
        # A mesma zona reservada ao joystick em player.gd.
        if _is_joystick_zone(touch.position):
            return

        var target := _find_button_at(get_tree().root, touch.position)
        if target != null:
            _active_touches[touch.index] = target
            get_viewport().set_input_as_handled()
        return

    if not _active_touches.has(touch.index):
        return

    var target: Button = _active_touches[touch.index]
    _active_touches.erase(touch.index)

    # Emite somente no toque de soltura, como um Button normal.
    if is_instance_valid(target) and target.is_visible_in_tree() and not target.disabled:
        if target.get_global_rect().has_point(touch.position):
            target.emit_signal("pressed")

    get_viewport().set_input_as_handled()


func _is_joystick_zone(position: Vector2) -> bool:
    var screen_size := get_viewport().get_visible_rect().size
    return position.x < screen_size.x * 0.28 and position.y > screen_size.y * 0.55


func _find_button_at(node: Node, position: Vector2) -> Button:
    # Procura de cima para baixo na ordem visual (últimos filhos primeiro).
    for child_index in range(node.get_child_count() - 1, -1, -1):
        var child := node.get_child(child_index)
        var nested_button := _find_button_at(child, position)
        if nested_button != null:
            return nested_button

    if node is Button:
        var button := node as Button
        if button.is_visible_in_tree() and not button.disabled:
            if button.get_global_rect().has_point(position):
                return button

    return null


func _notification(what: int) -> void:
    if what == NOTIFICATION_PREDELETE:
        _active_touches.clear()
