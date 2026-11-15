extends CharacterBody2D

signal moved
signal shot
signal ulti_used
signal dashed
signal brightness_changed(value: float, max_value: float)
signal player_died

@export var speed := 200.0
@export var missile_scene: PackedScene
@export var ulti_scene: PackedScene
@export var fire_cooldown := 0.3
@export var ulti_cooldown := 5.0
@export var dash_speed := 700.0
@export var dash_duration := 0.2
@export var dash_cooldown := 1.0
@export var max_brightness := 100.0
@export var start_brightness := 60.0
@export var invulnerable_time := 1.0

var shoot_timer := 0.0
var ulti_timer := 0.0
var dash_cd := 0.0
var dash_timer := 0.0
var dash_dir := Vector2.ZERO
var dashing := false
var casting := false
var brightness := 0.0
var invulnerable := false
var dead := false
var bounds := Rect2()
var normal_mask := 1

@onready var light: PointLight2D = $Light
@onready var sprite: Sprite2D = $Sprite2D

func _enter_tree() -> void:
	add_to_group("player")

func _ready() -> void:
	normal_mask = collision_mask
	var half := get_viewport_rect().size / 2.0
	bounds = Rect2(-half, half * 2.0)
	brightness = start_brightness
	update_light(false)
	brightness_changed.emit(brightness, max_brightness)

func set_bounds(r: Rect2) -> void:
	bounds = r

func _physics_process(delta: float) -> void:
	shoot_timer -= delta
	ulti_timer -= delta
	dash_cd -= delta

	if casting:
		velocity = Vector2.ZERO
		return

	if dashing:
		dash_timer -= delta
		velocity = dash_dir * dash_speed
		move_and_slide()
		position = position.clamp(bounds.position, bounds.end)
		if dash_timer <= 0.0:
			end_dash()
		return

	var dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = dir * speed
	move_and_slide()
	position = position.clamp(bounds.position, bounds.end)
	if dir != Vector2.ZERO:
		moved.emit()

func _unhandled_input(event: InputEvent) -> void:
	if casting or dashing:
		return
	if event.is_action_pressed("shoot") and shoot_timer <= 0.0:
		shoot()
	elif event.is_action_pressed("ulti") and ulti_timer <= 0.0:
		use_ulti()
	elif event.is_action_pressed("dash") and dash_cd <= 0.0:
		start_dash()

func start_dash() -> void:
	var dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if dir == Vector2.ZERO:
		dir = (get_global_mouse_position() - global_position).normalized()
	dash_dir = dir
	dashing = true
	dashed.emit()
	dash_timer = dash_duration
	dash_cd = dash_cooldown
	collision_mask = 0
	sprite.modulate.a = 0.5

func end_dash() -> void:
	dashing = false
	collision_mask = normal_mask
	sprite.modulate.a = 1.0

func shoot() -> void:
	shoot_timer = fire_cooldown
	var m := missile_scene.instantiate()
	m.global_position = $Muzzle.global_position
	m.direction = (get_global_mouse_position() - $Muzzle.global_position).normalized()
	get_parent().add_child(m)
	shot.emit()

func use_ulti() -> void:
	ulti_timer = ulti_cooldown
	casting = true
	var u := ulti_scene.instantiate()
	u.direction = (get_global_mouse_position() - global_position).normalized()
	u.finished.connect(_on_ulti_finished)
	u.position = $Muzzle.position
	add_child(u)
	ulti_used.emit()

func _on_ulti_finished() -> void:
	casting = false

func add_brightness(amount: float) -> void:
	if dead:
		return
	brightness = clampf(brightness + amount, 0.0, max_brightness)
	update_light()
	brightness_changed.emit(brightness, max_brightness)

func hurt(amount: float) -> void:
	if invulnerable or dead or dashing:
		return
	invulnerable = true
	brightness = clampf(brightness - amount, 0.0, max_brightness)
	update_light()
	brightness_changed.emit(brightness, max_brightness)
	if brightness <= 0.0:
		die()
		return
	var blink := create_tween().set_loops(5)
	blink.tween_property(sprite, "modulate:a", 0.3, 0.08)
	blink.tween_property(sprite, "modulate:a", 1.0, 0.08)
	await get_tree().create_timer(invulnerable_time).timeout
	invulnerable = false

func die() -> void:
	dead = true
	velocity = Vector2.ZERO
	set_physics_process(false)
	set_process_unhandled_input(false)
	create_tween().tween_property(light, "energy", 0.0, 1.0)
	player_died.emit()

func update_light(animated := true) -> void:
	var s := 0.4 + (brightness / max_brightness) * 1.4
	if animated:
		create_tween().tween_property(light, "texture_scale", s, 0.4)
	else:
		light.texture_scale = s
