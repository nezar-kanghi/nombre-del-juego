extends Area2D

@export var speed := 500.0
var direction := Vector2.RIGHT

func _ready() -> void:
	rotation = direction.angle()
	$AnimatedSprite2D.play()
	body_entered.connect(_on_body_entered)
	await get_tree().create_timer(2.0).timeout
	queue_free()

func _physics_process(delta: float) -> void:
	position += direction * speed * delta

func _on_body_entered(body: Node) -> void:
	if body.has_method("take_damage"):
		body.take_damage(1)
		queue_free()
