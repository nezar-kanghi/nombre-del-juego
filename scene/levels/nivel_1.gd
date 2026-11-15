extends Node2D

signal enemy_killed

@export var enemy_scene: PackedScene
@export var next_scene := "res://scene/levels/prueba.tscn"
@export var waves: Array[int] = [3, 4, 5]
@export var enemy_speed := 120.0
@export var map_screens := 3.0
@export var min_spawn_distance := 500.0
@export var brightness_per_kill := 10.0
@export var spot_energy := 0.5
@export var spot_scale := 1.5

# Puntos fijos de aparición. 1.0 es el borde del mapa, 0.0 el centro.
var spawn_fractions: Array[Vector2] = [
	Vector2(-0.85, -0.8), Vector2(0.0, -0.85), Vector2(0.85, -0.8),
	Vector2(-0.9, 0.0), Vector2(0.9, 0.0),
	Vector2(-0.85, 0.8), Vector2(0.0, 0.85), Vector2(0.85, 0.8),
]

@onready var player = $Player
@onready var camera: Camera2D = $Camera2D
@onready var label: Label = $UI/Label
@onready var darkness: CanvasModulate = $CanvasModulate

var map_size := Vector2.ZERO
var total_enemies := 0
var killed := 0
var alive := 0
var wave_number := 0

func _ready() -> void:
	map_size = get_viewport_rect().size * map_screens
	var half := map_size / 2.0
	camera.limit_left = int(-half.x)
	camera.limit_right = int(half.x)
	camera.limit_top = int(-half.y)
	camera.limit_bottom = int(half.y)
	player.set_bounds(Rect2(-half + Vector2(40, 40), map_size - Vector2(80, 80)))
	player.player_died.connect(_on_player_died)

	for w in waves:
		total_enemies += w

	label.text = "Zona 1: el bosque está a oscuras. Derrota a todos los enemigos para iluminarlo"
	await get_tree().create_timer(3.5).timeout

	for i in waves.size():
		wave_number = i + 1
		update_label()
		await run_wave(waves[i])

	label.text = "¡Zona iluminada! Avanzando..."
	var t := create_tween().set_parallel(true)
	t.tween_property(darkness, "color", Color.WHITE, 1.5)
	t.tween_property(player.get_node("Light"), "energy", 0.0, 1.5)
	for l in get_tree().get_nodes_in_group("spots"):
		t.tween_property(l, "energy", 0.0, 1.5)
	await t.finished
	await get_tree().create_timer(1.5).timeout
	get_tree().change_scene_to_file(next_scene)

func _process(_delta: float) -> void:
	if is_instance_valid(player):
		camera.global_position = player.global_position

func run_wave(count: int) -> void:
	alive = count
	for i in count:
		spawn_enemy()
		await get_tree().create_timer(0.4).timeout
	while alive > 0:
		await enemy_killed
	await get_tree().create_timer(1.5).timeout

func spawn_enemy() -> void:
	var half := map_size / 2.0
	var options: Array[Vector2] = []
	for f in spawn_fractions:
		var p := f * half
		if p.distance_to(player.global_position) >= min_spawn_distance:
			options.append(p)
	if options.is_empty():
		for f in spawn_fractions:
			options.append(f * half)

	var enemy = enemy_scene.instantiate()
	add_child(enemy)
	enemy.global_position = options.pick_random()
	enemy.target = player
	enemy.speed = enemy_speed
	enemy.died.connect(_on_enemy_died)

func _on_enemy_died(pos: Vector2) -> void:
	killed += 1
	alive -= 1
	player.add_brightness(brightness_per_kill)
	light_up(pos)
	update_label()
	enemy_killed.emit()

func update_label() -> void:
	label.text = "Oleada %d/%d  ·  Enemigos %d/%d" % [wave_number, waves.size(), killed, total_enemies]

func light_up(pos: Vector2) -> void:
	var l := PointLight2D.new()
	l.texture = player.get_node("Light").texture
	l.energy = spot_energy
	l.texture_scale = 0.0
	l.add_to_group("spots")
	add_child(l)
	l.global_position = pos
	create_tween().tween_property(l, "texture_scale", spot_scale, 0.8)

func _on_player_died() -> void:
	label.text = "Tu luz se ha apagado... Reiniciando"
	await get_tree().create_timer(2.5).timeout
	get_tree().reload_current_scene()
