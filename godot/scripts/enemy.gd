extends CharacterBody2D
class_name HollowStalker

signal defeated
@export var patrol_distance := 180.0
@export var move_speed := 85.0
@export var max_health := 3
var health := 3
var origin_x := 0.0
var direction := -1
var hit_cooldown := 0.0
var gravity := 1550.0
var target_position := Vector2.ZERO
var aggro_range := 290.0
var windup := 0.0
var attack_active := 0.0
var attack_cooldown := 0.0
var attack_direction := -1
var flash := 0.0
var time_alive := 0.0

func _ready() -> void:
	health = max_health
	origin_x = global_position.x
	collision_layer = 4
	collision_mask = 1

func set_target_position(value: Vector2) -> void:
	target_position = value

func _physics_process(delta: float) -> void:
	time_alive += delta
	hit_cooldown = maxf(0.0, hit_cooldown - delta)
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	attack_active = maxf(0.0, attack_active - delta)
	flash = maxf(0.0, flash - delta)
	velocity.y += gravity * delta
	var dx := target_position.x - global_position.x
	var distance := absf(dx)
	if windup > 0.0:
		windup = maxf(0.0, windup - delta)
		velocity.x = move_toward(velocity.x, 0.0, 1500.0 * delta)
		if windup <= 0.0:
			attack_active = 0.2
			attack_cooldown = 1.15
			velocity.x = attack_direction * 230.0
	elif attack_active > 0.0:
		velocity.x = move_toward(velocity.x, 0.0, 900.0 * delta)
	elif distance < aggro_range:
		direction = 1 if dx > 0.0 else -1
		if distance > 62.0:
			velocity.x = move_toward(velocity.x, direction * move_speed * 1.45, 850.0 * delta)
		else:
			velocity.x = move_toward(velocity.x, 0.0, 1100.0 * delta)
			if attack_cooldown <= 0.0:
				attack_direction = direction
				windup = 0.48
	else:
		velocity.x = direction * move_speed
		if absf(global_position.x - origin_x) > patrol_distance:
			direction *= -1
	move_and_slide()
	queue_redraw()

func attack_hits_player(player_position: Vector2) -> bool:
	if attack_active <= 0.0:
		return false
	var delta := player_position - global_position
	return absf(delta.y) < 65.0 and delta.x * attack_direction > 0.0 and absf(delta.x) < 78.0

func receive_hit(damage: int = 1) -> void:
	if hit_cooldown > 0.0:
		return
	hit_cooldown = 0.3
	health -= damage
	flash = 0.16
	velocity.x = -direction * 175.0
	if health <= 0:
		defeated.emit()
		queue_free()

func _draw() -> void:
	var body_color := Color("#fff0dc") if flash > 0.0 else Color("#493047")
	var bob := sin(time_alive * 8.0) * 2.0
	draw_colored_polygon(PackedVector2Array([
		Vector2(-25, 12 + bob), Vector2(-30, -13 + bob), Vector2(-16, -8 + bob),
		Vector2(-11, -32 + bob), Vector2(0, -18 + bob), Vector2(15, -33 + bob),
		Vector2(20, -8 + bob), Vector2(30, -15 + bob), Vector2(23, 13 + bob)
	]), body_color)
	draw_circle(Vector2(-9, -5 + bob), 4.0, Color("#ffe2a3"))
	draw_circle(Vector2(10, -5 + bob), 4.0, Color("#ffe2a3"))
	if windup > 0.0:
		var pulse := 1.0 + 0.15 * sin(time_alive * 28.0)
		draw_arc(Vector2(attack_direction * 20.0, -3.0), 42.0 * pulse, -0.9, 0.9, 18, Color("#ff916f"), 4.0)
	elif attack_active > 0.0:
		draw_line(Vector2.ZERO, Vector2(attack_direction * 68.0, -5.0), Color("#ffb17c"), 7.0)
