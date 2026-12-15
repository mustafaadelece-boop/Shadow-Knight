extends Node2D
const PlayerScript = preload("res://scripts/player.gd")
const EnemyScript = preload("res://scripts/enemy.gd")
const BossScript = preload("res://scripts/boss.gd")
var player: CharacterBody2D
var hud: Label
var message: Label
var relic_positions := [Vector2(420, 440), Vector2(850, 350), Vector2(1320, 430), Vector2(1840, 340), Vector2(2320, 420)]
var relics_taken: Array[bool] = []
var enemies: Array[CharacterBody2D] = []
var boss: CharacterBody2D
var boss_health_label: Label
var world_width := 2800.0
var camera: Camera2D
var checkpoint := Vector2(100, 560)
var victory := false

func _ready() -> void:
	_add_atmospheric_lighting()
	relics_taken.resize(relic_positions.size())
	relics_taken.fill(false)
	_build_level()
	_build_player()
	_build_hud()
	queue_redraw()

func _build_level() -> void:
	for item in [[Vector2(0,620),Vector2(620,100)],[Vector2(700,620),Vector2(480,100)],[Vector2(1260,620),Vector2(510,100)],[Vector2(1850,620),Vector2(430,100)],[Vector2(2350,620),Vector2(500,100)]]:
		_add_platform(item[0], item[1])
	for item in [[Vector2(230,510),Vector2(180,24)],[Vector2(530,440),Vector2(170,24)],[Vector2(850,500),Vector2(190,24)],[Vector2(1080,420),Vector2(160,24)],[Vector2(1430,500),Vector2(200,24)],[Vector2(1680,420),Vector2(180,24)],[Vector2(1990,500),Vector2(190,24)],[Vector2(2240,430),Vector2(180,24)]]:
		_add_platform(item[0], item[1])
	for x in [560.0, 1020.0, 1510.0, 2070.0]:
		var foe := CharacterBody2D.new()
		foe.set_script(EnemyScript)
		foe.position = Vector2(x, 570)
		foe.add_child(_collision(Vector2(0,-4), Vector2(22,30)))
		add_child(foe)
		enemies.append(foe)
	boss = CharacterBody2D.new()
	boss.set_script(BossScript)
	boss.position = Vector2(2580, 550)
	boss.add_child(_collision(Vector2(0,-10), Vector2(76,88)))
	var boss_glow := PointLight2D.new()
	boss_glow.texture = _make_glow_texture(Color(1.0, 0.22, 0.16, 0.68))
	boss_glow.texture_scale = 4.6
	boss_glow.energy = 1.0
	boss.add_child(boss_glow)
	boss.health_changed.connect(_on_boss_health)
	boss.defeated.connect(_on_boss_defeated)
	add_child(boss)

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

func _collision(pos: Vector2, size: Vector2) -> CollisionShape2D:
	var node := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = size
	node.position = pos
	node.shape = shape
	return node

func _build_player() -> void:
	player = CharacterBody2D.new()
	player.set_script(PlayerScript)
	player.position = checkpoint
	player.add_child(_collision(Vector2.ZERO, Vector2(28,48)))
	player.health_changed.connect(_on_health)
	player.died.connect(_on_player_died)
	player.relic_collected.connect(_on_relics)
	add_child(player)
	var player_glow := PointLight2D.new()
	player_glow.texture = _make_glow_texture(Color(0.36, 1.0, 0.88, 0.72))
	player_glow.texture_scale = 3.2
	player_glow.energy = 1.15
	player_glow.shadow_enabled = false
	player.add_child(player_glow)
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
	var touch_controls := CanvasLayer.new()
	touch_controls.set_script(preload("res://scripts/mobile_controls.gd"))
	add_child(touch_controls)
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
	boss_health_label = Label.new()
	boss_health_label.position = Vector2(24, 94)
	boss_health_label.add_theme_font_size_override("font_size", 17)
	boss_health_label.add_theme_color_override("font_color", Color("#ffb38f"))
	layer.add_child(boss_health_label)
	_update_hud()

func _update_hud() -> void:
	hud.text = "SHADOW KNIGHT     ♥ %d     RELICS %d/%d" % [player.health, player.relics, relic_positions.size()]
	message.text = "MOVE  •  JUMP  •  ATTACK  •  DASH (2 RELICS)  •  DOUBLE JUMP (4)"
	if is_instance_valid(boss):
		boss_health_label.text = "ASHEN WARDEN   " + "◆".repeat(boss.health) + "◇".repeat(boss.max_health - boss.health)
	else:
		boss_health_label.text = "THE WARDEN HAS FALLEN"

func _on_health(_value: int) -> void:
	_update_hud()

func _on_relics(_value: int) -> void:
	_update_hud()

func _on_boss_health(_value: int) -> void:
	_update_hud()

func _on_boss_defeated() -> void:
	victory = true
	message.text = "VICTORY — THE FORGOTTEN HOLLOW IS FREE. PRESS R TO PLAY AGAIN."

func _on_player_died() -> void:
	message.text = "THE LIGHT FADES — PRESS R TO RESPAWN AT THE LAST SHRINE"
	set_physics_process(false)

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_R:
		if player.health <= 0:
			player.health = 5
			player.global_position = checkpoint
			player.velocity = Vector2.ZERO
			player.invulnerable = 1.5
			player.health_changed.emit(player.health)
			set_physics_process(true)
		else:
			get_tree().reload_current_scene()

func _physics_process(_delta: float) -> void:
	if Input.is_action_just_pressed("ui_cancel"):
		get_tree().paused = not get_tree().paused
	if victory:
		return
	for i in relic_positions.size():
		if relics_taken[i]:
			continue
		if player.global_position.distance_to(relic_positions[i]) < 48.0:
			relics_taken[i] = true
			player.collect_relic()
			_update_hud()
	if player.global_position.x > 1740.0 and checkpoint.x < 1800.0:
		checkpoint = Vector2(1880, 560)
		message.text = "SHRINE LIT — YOUR NEXT RETURN IS HERE"
	for foe in enemies:
		if not is_instance_valid(foe):
			continue
		foe.set_target_position(player.global_position)
		var foe_dx := foe.global_position.x - player.global_position.x
		var player_faces_foe := foe_dx * player.facing > 0.0
		if player.can_attack() and player_faces_foe and absf(foe_dx) < 96.0 and absf(player.global_position.y - foe.global_position.y) < 78.0:
			foe.receive_hit()
		if foe.attack_hits_player(player.global_position):
			player.take_damage()
	if is_instance_valid(boss):
		boss.set_target_position(player.global_position)
		var dx := boss.global_position.x - player.global_position.x
		var dy := absf(boss.global_position.y - player.global_position.y)
		var player_is_in_front := dx * player.facing > 0.0
		if player.can_attack() and player_is_in_front and absf(dx) < 112.0 and dy < 105.0:
			boss.receive_hit()
		if boss.attack_hits_player(player.global_position):
			player.take_damage()


func _add_atmospheric_lighting() -> void:
	var ambient := CanvasModulate.new()
	ambient.color = Color(0.52, 0.62, 0.82, 1.0)
	add_child(ambient)

func _make_glow_texture(glow_color: Color) -> Texture2D:
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 0.42, 1.0])
	gradient.colors = PackedColorArray([
		glow_color,
		Color(glow_color.r, glow_color.g, glow_color.b, glow_color.a * 0.28),
		Color(glow_color.r, glow_color.g, glow_color.b, 0.0)
	])
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.width = 128
	texture.height = 128
	texture.fill = GradientTexture2D.FILL_RADIAL
	return texture

func _draw() -> void:
	# Distant layered silhouettes give the long corridor a sense of scale.
	draw_circle(Vector2(2460, 150), 58, Color(0.55, 0.78, 0.82, 0.10))
	for layer_index in range(3):
		var base_y := 470.0 + layer_index * 48.0
		var ridge := PackedVector2Array()
		ridge.append(Vector2(0, 720))
		for point_index in range(15):
			var px := float(point_index) * world_width / 14.0
			var py := base_y - float((point_index * (layer_index + 3) * 37) % 155)
			ridge.append(Vector2(px, py))
		ridge.append(Vector2(world_width, 720))
		draw_colored_polygon(ridge, [Color("#0b1729"), Color("#101e32"), Color("#14263a")][layer_index])
	for i in range(70):
		var x := float((i * 197) % int(world_width))
		var y := float(30 + (i * 113) % 540)
		draw_circle(Vector2(x,y), 1.5, Color(0.45,0.85,0.82,0.22))
	for i in relic_positions.size():
		if i < relics_taken.size() and not relics_taken[i]:
			var p: Vector2 = relic_positions[i]
			draw_circle(p, 22.0, Color(1.0, 0.78, 0.36, 0.10))
			draw_colored_polygon(PackedVector2Array([p+Vector2(0,-15),p+Vector2(10,0),p+Vector2(0,15),p+Vector2(-10,0)]), Color("#ffe6a4"))
