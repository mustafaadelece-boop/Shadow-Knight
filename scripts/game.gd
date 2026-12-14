extends Node2D

const PlayerScript = preload("res://scripts/player.gd")
const EnemyScript = preload("res://scripts/enemy.gd")

var player: CharacterBody2D
var enemy: CharacterBody2D
var info_label: Label
var message_label: Label
var enemy_contact_cooldown: float = 0.0
var game_over: bool = false

func _ready() -> void:
	_build_background()
	_build_platform(Vector2(640, 660), Vector2(1280, 120))
	_build_platform(Vector2(330, 505), Vector2(250, 28))
	_build_platform(Vector2(790, 420), Vector2(270, 28))
	_build_platform(Vector2(1080, 535), Vector2(210, 28))
	_create_player()
	_create_enemy()
	_create_ui()

func _process(delta: float) -> void:
	if Input.is_key_just_pressed(KEY_R):
		get_tree().reload_current_scene()
		return
	if game_over:
		return

	enemy_contact_cooldown = maxf(enemy_contact_cooldown - delta, 0.0)
	if is_instance_valid(player) and is_instance_valid(enemy):
		if player.global_position.distance_to(enemy.global_position) < 43.0 and enemy_contact_cooldown <= 0.0:
			player.take_damage(1)
			enemy_contact_cooldown = 0.85

		info_label.text = "SHADOW KNIGHT     HP: %d     ENEMY: %d" % [player.health, enemy.health]
		if player.health <= 0:
			game_over = true
			message_label.text = "YOU FELL INTO THE DARK\nPress R to try again"
		elif enemy.health <= 0:
			enemy.queue_free()
			enemy = null
			game_over = true
			message_label.text = "VICTORY!\nPress R to play again"

func _build_background() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.035, 0.043, 0.075)
	bg.size = Vector2(1280, 720)
	bg.z_index = -20
	add_child(bg)

	var moon := Polygon2D.new()
	moon.color = Color(0.12, 0.18, 0.27, 0.65)
	moon.polygon = PackedVector2Array([Vector2(0, 0), Vector2(1280, 0), Vector2(1280, 430), Vector2(0, 520)])
	moon.z_index = -10
	add_child(moon)

	for i in range(12):
		var stalactite := Polygon2D.new()
		var x := float(i) * 118.0 + 20.0
		stalactite.color = Color(0.08, 0.11, 0.17)
		stalactite.polygon = PackedVector2Array([Vector2(x, 0), Vector2(x + 42, 0), Vector2(x + 21, 55 + float(i % 3) * 18)])
		stalactite.z_index = -5
		add_child(stalactite)

func _build_platform(pos: Vector2, dimensions: Vector2) -> void:
	var body := StaticBody2D.new()
	body.position = pos
	add_child(body)

	var shape_node := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = dimensions
	shape_node.shape = shape
	body.add_child(shape_node)

	var visual := Polygon2D.new()
	var half := dimensions * 0.5
	visual.polygon = PackedVector2Array([
		Vector2(-half.x, -half.y), Vector2(half.x, -half.y),
		Vector2(half.x, half.y), Vector2(-half.x, half.y)
	])
	visual.color = Color(0.12, 0.17, 0.24)
	body.add_child(visual)

func _create_player() -> void:
	player = CharacterBody2D.new()
	player.name = "Player"
	player.position = Vector2(180, 570)
	player.set_script(PlayerScript)
	add_child(player)
	_add_actor_collision(player, 14.0, 42.0)

	var camera := Camera2D.new()
	camera.position = Vector2(0, -80)
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 5.0
	player.add_child(camera)
	camera.make_current()
	player.attacked.connect(_on_player_attacked)

func _create_enemy() -> void:
	enemy = CharacterBody2D.new()
	enemy.name = "CaveStalker"
	enemy.position = Vector2(930, 570)
	enemy.set_script(EnemyScript)
	enemy.target = player
	add_child(enemy)
	_add_actor_collision(enemy, 15.0, 38.0)

func _add_actor_collision(actor: CharacterBody2D, radius: float, height: float) -> void:
	var collision := CollisionShape2D.new()
	var capsule := CapsuleShape2D.new()
	capsule.radius = radius
	capsule.height = height
	collision.shape = capsule
	actor.add_child(collision)

func _create_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)

	info_label = Label.new()
	info_label.position = Vector2(28, 22)
	info_label.add_theme_font_size_override("font_size", 22)
	info_label.add_theme_color_override("font_color", Color(0.78, 0.91, 0.96))
	layer.add_child(info_label)

	message_label = Label.new()
	message_label.position = Vector2(390, 250)
	message_label.size = Vector2(500, 150)
	message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	message_label.add_theme_font_size_override("font_size", 34)
	message_label.add_theme_color_override("font_color", Color(0.8, 0.95, 0.98))
	layer.add_child(message_label)

	var controls := Label.new()
	controls.text = "A/D or Arrows: Move     SPACE: Jump     J: Attack     R: Restart"
	controls.position = Vector2(28, 680)
	controls.add_theme_font_size_override("font_size", 16)
	controls.add_theme_color_override("font_color", Color(0.55, 0.68, 0.76))
	layer.add_child(controls)

func _on_player_attacked() -> void:
	if not is_instance_valid(enemy) or not is_instance_valid(player):
		return
	var dx := enemy.global_position.x - player.global_position.x
	var dy := absf(enemy.global_position.y - player.global_position.y)
	if absf(dx) < 78.0 and dy < 65.0 and signf(dx) == float(player.facing):
		enemy.take_hit(1)
