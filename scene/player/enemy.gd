extends CharacterBody2D

signal died(pos: Vector2)

enum State { CHASE, WINDUP, LUNGE }

@export var speed := 60.0
@export var health := 5
@export var damage := 15.0
@export var lunge_damage := 25.0
@export var lunge_interval := 3.0
@export var windup_time := 0.6
@export var lunge_speed := 500.0
@export var lunge_duration := 0.4

var target: Node2D
var state := State.CHASE
var state_timer := 0.0
var lunge_dir := Vector2.ZERO

@onready var sprite: Sprite2D = $Sprite2D

func _ready() -> void:
	# Cada enemigo empieza con un retraso distinto, para que no embistan todos a la vez.
	state_timer = randf_range(lunge_interval * 0.5, lunge_interval)

func _physics_process(delta: float) -> void:
	if target == null:
		return
	state_timer -= delta

	match state:
		State.CHASE:
			velocity = (target.global_position - global_position).normalized() * speed
			if state_timer <= 0.0:
				set_state(State.WINDUP)
		State.WINDUP:
			velocity = Vector2.ZERO
			if state_timer <= 0.0:
				lunge_dir = (target.global_position - global_position).normalized()
				set_state(State.LUNGE)
		State.LUNGE:
			velocity = lunge_dir * lunge_speed
			if state_timer <= 0.0:
				set_state(State.CHASE)

	move_and_slide()

	var dmg := lunge_damage if state == State.LUNGE else damage
	for i in get_slide_collision_count():
		var other = get_slide_collision(i).get_collider()
		if other != null and other.has_method("hurt"):
			other.hurt(dmg)

func set_state(new_state: State) -> void:
	state = new_state
	match state:
		State.CHASE:
			state_timer = lunge_interval
			sprite.modulate = Color.WHITE
		State.WINDUP:
			state_timer = windup_time
			create_tween().tween_property(sprite, "modulate", Color(1.0, 0.3, 0.3), windup_time)
		State.LUNGE:
			state_timer = lunge_duration

func take_damage(amount: int) -> void:
	if health <= 0:
		return
	health -= amount
	if health <= 0:
		died.emit(global_position)
		queue_free()
