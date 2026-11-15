extends Node2D

@export var enemy_scene: PackedScene
@export var next_scene := "res://scene/levels/nivel_1.tscn"
@export var enemies_needed := 3
@export var spot_energy := 0.5
@export var spot_scale := 1.0

@onready var player = $Player
@onready var label: Label = $UI/Label
@onready var spawn: Marker2D = $SpawnPoint
@onready var darkness: CanvasModulate = $CanvasModulate

var killed := 0

func _ready() -> void:
	player.player_died.connect(_on_player_died)

	label.text = "Muévete con W, A, S, D"
	await player.moved
	await get_tree().create_timer(1.5).timeout

	label.text = "Clic izquierdo (M1) para disparar un misil hacia el ratón"
	await player.shot
	await get_tree().create_timer(1.5).timeout

	label.text = "Esta barra es tu 'vida' o luz, si un enemigo te toca, baja y si llega a 0 mueres."
	await get_tree().create_timer(3.5).timeout

	label.text = "La sala está a oscuras. Cada enemigo que derrotes la iluminará y aumentará tu brillo"
	await get_tree().create_timer(3.5).timeout

	# Enemigo 1: solo perseguir
	label.text = "¡Un enemigo se acerca! Derrótalo con tus misiles (aguanta 5)"
	var enemy1 = spawn_enemy(false)
	await enemy1.died
	await get_tree().create_timer(1.5).timeout

	# Enemigo 2: embiste, hay que usar el dash
	label.text = "Los enemigos se paran y se ponen ROJOS antes de embestir. ¡Pulsa ESPACIO para esquivar con el dash!"
	var enemy2 = spawn_enemy(true)
	await player.dashed
	await get_tree().create_timer(1.5).timeout
	if is_instance_valid(enemy2):
		label.text = "¡Bien! Con el dash no recibes daño. Ahora derrótalo"
		await enemy2.died
	await get_tree().create_timer(1.5).timeout

	# Enemigo 3: la ulti
	label.text = "Pulsa X para usar la ULTI (no podrás moverte mientras dura)"
	var enemy3 = spawn_enemy(false)
	await player.ulti_used
	await get_tree().create_timer(2.0).timeout
	if is_instance_valid(enemy3):
		label.text = "¡Último! Derrótalo para iluminar toda la sala"
		await enemy3.died
	await get_tree().create_timer(1.5).timeout

	label.text = "¡Sala iluminada! Entrando al bosque..."
	var t := create_tween().set_parallel(true)
	t.tween_property(darkness, "color", Color.WHITE, 1.5)
	t.tween_property(player.get_node("Light"), "energy", 0.0, 1.5)
	for l in get_tree().get_nodes_in_group("spots"):
		t.tween_property(l, "energy", 0.0, 1.5)
	await t.finished
	await get_tree().create_timer(1.5).timeout
	get_tree().change_scene_to_file(next_scene)

func spawn_enemy(lunges: bool):
	var enemy = enemy_scene.instantiate()
	if lunges:
		enemy.lunge_interval = 2.5
	else:
		enemy.lunge_interval = 999.0
	add_child(enemy)
	enemy.global_position = spawn.global_position
	enemy.target = player
	enemy.died.connect(_on_enemy_died)
	return enemy

func _on_enemy_died(pos: Vector2) -> void:
	killed += 1
	label.text = "¡Luz! Sala iluminada %d/%d" % [killed, enemies_needed]
	player.add_brightness(20.0)
	light_up(pos)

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
