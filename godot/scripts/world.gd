extends Node2D
const PlayerScript = preload("res://scripts/player.gd")
const EnemyScript = preload("res://scripts/enemy.gd")
const TILE := 64
var player: CharacterBody2D
var hud: Label
var message: Label
var relic_positions := [Vector2(420, 440), Vector2(850, 350), Vector2(1320, 430), Vector2(1840, 340), Vector2(2320, 420)]
var relics_taken: Array[bool] = []
var enemies: Array[CharacterBody2D] = []
var world_width := 2800.0
var camera: Camera2D

func _ready() -> void:
	relics_taken.resize(relic_positions.size())
	relics_taken.fill(false)
	_build_level()
	_build_player()
	_build_hud()
	queue_redraw()

func _build_level() -> void:
	_add_platform(Vector2(0, 620), Vector2(620, 100))
	_add_platform(Vector2(700, 620), Vector2(480, 100))
	_add_platform(Vector2(1260, 620), Vector2(510, 100))
	_add_platform(Vector2(1850, 620), Vector2(430, 100))
	_add_platform(Vector2(2350, 620), Vector2(500, 100))
	for item in [[Vector2(230,510),Vector2(180,24)],[Vector2(530,440),Vector2(170,24)],[Vector2(850,500),Vector2(190,24)],[Vector2(1080,420),Vector2(160,24)],[Vector2(1430,500),Vector2(200,24)],[Vector2(1680,420),Vector2(180,24)],[Vector2(1990,500),Vector2(190,24)],[Vector2(2240,430),Vector2(180,24)]]:
		_add_platform(item[0], item[1])
	for x in [560.0, 1020.0, 1510.0, 2070.0]:
		var foe := CharacterBody2D.new()
		foe.set_script(EnemyScript)
		foe.position = Vector2(x, 570)
		foe.add_child(_capsule_collision(Vector2(0,-4), Vector2(22,30)))
		add_child(foe)
		enemies.append(foe)

func _add_platform(pos: Vector2, size: Vector2) -> void:
	var body := StaticBody2D.new()
	body.position = pos + size / 2.0
	body.collision_layer = 1
	body.collision_mask = 0
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size
	shape.shape = rect
	body.add_child(shape)
	var art := Polygon2D.new()
	art.polygon = PackedVector2Array([Vector2(-size.x/2,-size.y/2),Vector2(size.x/2,-size.y/2),Vector2(size.x/2,size.y/2),Vector2(-size.x/2,size.y/2)])
	art.color = Color("#142b40")
	body.add_child(art)
	var rim := Line2D.new()
	rim.points = PackedVector2Array([Vector2(-size.x/2,-size.y/2),Vector2(size.x/2,-size.y/2)])
	rim.width = 5
	rim.default_color = Color("#77c7bd")
	body.add_child(rim)
	add_child(body)

func _capsule_collision(pos: Vector2, size: Vector2) -> CollisionShape2D:
	var node := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = size
	node.position = pos
	node.shape = shape
	return node

func _build_player() -> void:
	player = CharacterBody2D.new()
	player.set_script(PlayerScript)
	player.position = Vector2(100, 560)
	player.add_child(_capsule_collision(Vector2(0,0), Vector2(28,48)))
	player.health_changed.connect(_on_health)
	player.died.connect(_on_player_died)
	player.relic_collected.connect(_on_relics)
	add_child(player)
	camera = Camera2D.new()
	camera.position = Vector2(0,-100)
	camera.limit_left = 0
	camera.limit_right = int(world_width)
	camera.limit_bottom = 720
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 5.0
	player.add_child(camera)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	hud = Label.new()
	hud.position = Vector2(24,20)
	hud.add_theme_font_size_override("font_size", 20)
	hud.add_theme_color_override("font_color", Color("#d8fff4"))
	layer.add_child(hud)
	message = Label.new()
	message.position = Vector2(24,64)
	message.add_theme_font_size_override("font_size", 15)
	message.add_theme_color_override("font_color", Color("#a4cbd1"))
	layer.add_child(message)
	_update_hud()

func _update_hud() -> void:
	hud.text = "SHADOW KNIGHT     ♥ %d     RELICS %d/%d" % [player.health, player.relics, relic_positions.size()]
	message.text = "A/D MOVE  •  SPACE JUMP  •  J ATTACK  •  K DASH (2 RELICS)  •  DOUBLE JUMP (4)"

func _on_health(_value: int) -> void:
	_update_hud()

func _on_relics(_value: int) -> void:
	_update_hud()

func _on_player_died() -> void:
	message.text = "THE LIGHT FADES — PRESS R TO RETURN"
	set_physics_process(false)

func _physics_process(_delta: float) -> void:
	if Input.is_action_just_pressed("ui_cancel"):
		get_tree().paused = not get_tree().paused
	if Input.is_key_pressed(KEY_R):
		get_tree().reload_current_scene()
	for i in relic_positions.size():
		if relics_taken[i]:
			continue
		if player.global_position.distance_to(relic_positions[i]) < 48.0:
			relics_taken[i] = true
			player.collect_relic()
			_update_hud()
	for foe in enemies:
		if not is_instance_valid(foe):
			continue
		if player.can_attack() and player.global_position.distance_to(foe.global_position) < 92.0:
			foe.receive_hit()
		elif player.global_position.distance_to(foe.global_position) < 42.0:
			player.take_damage()

func _draw() -> void:
	for i in range(70):
		var x := float((i * 197) % int(world_width))
		var y := float(30 + (i * 113) % 540)
		draw_circle(Vector2(x,y), 1.5, Color(0.45,0.85,0.82,0.22))
	for i in relic_positions.size():
		if i < relics_taken.size() and not relics_taken[i]:
			var p := relic_positions[i]
			draw_colored_polygon(PackedVector2Array([p+Vector2(0,-15),p+Vector2(10,0),p+Vector2(0,15),p+Vector2(-10,0)]), Color("#ffe6a4"))
