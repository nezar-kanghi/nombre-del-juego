extends ProgressBar

func _ready() -> void:
	var player = get_tree().get_first_node_in_group("player")
	if player == null:
		return
	max_value = player.max_brightness
	value = player.brightness
	player.brightness_changed.connect(_on_brightness_changed)

func _on_brightness_changed(current: float, maximum: float) -> void:
	max_value = maximum
	create_tween().tween_property(self, "value", current, 0.25)
