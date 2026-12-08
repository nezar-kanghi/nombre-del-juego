extends Area2D

@export var light_amount := 20.0

@onready var light: PointLight2D = $Light

func _ready() -> void:
	body_entered.connect(_on_body_entered)

	var p = get_tree().get_first_node_in_group("player")
	if p != null:
		light.texture = p.get_node("Light").texture
		light.texture_scale = 0.5

	var t := create_tween().set_loops()
	t.tween_property($Sprite2D, "position:y", -4.0, 0.8)
	t.tween_property($Sprite2D, "position:y", 4.0, 0.8)

func _on_body_entered(body: Node) -> void:
	if body.has_method("add_brightness"):
		body.add_brightness(light_amount)
		queue_free()
