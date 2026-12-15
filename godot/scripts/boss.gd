extends CharacterBody2D
class_name AshenWarden

signal health_changed(value: int)
signal defeated

@export var max_health := 12
var health := 12
var origin_x := 0.0
var direction := -1
var move_speed := 105.0
var attack_timer := 1.5
var windup := 0.0
var active_attack_time := 0.0
var attack_cooldown := 0.0
var hit_flash := 0.0
var hit_lock := 0.0
var gravity := 1550.0
var phase_two := false
var target_position := Vector2.ZERO
var attack_direction := -1
var defeated_state := false

func _ready() -> void:
	health = max_health
	origin_x = global_position.x
	collision_layer = 4
	collision_mask = 1

func set_target_position(value: Vector2) -> void:
	target_position = value

func _physics_process(delta: float) -> void:
	if defeated_state:
		return
	hit_flash = maxf(0.0, hit_flash - delta)
	hit_lock = maxf(0.0, hit_lock - delta)
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	active_attack_time = maxf(0.0, active_attack_time - delta)
	velocity.y += gravity * delta

	if windup > 0.0:
		windup = maxf(0.0, windup - delta)
		velocity.x = move_toward(velocity.x, 0.0, 1300.0 * delta)
		if windup == 0.0:
			active_attack_time = 0.24
			attack_cooldown = 0.95 if phase_two else 1.3
			velocity.x = attack_direction * (590.0 if phase_two else 470.0)
	elif active_attack_time > 0.0:
		velocity.x = move_toward(velocity.x, 0.0, 520.0 * delta)
	else:
		var dx := target_position.x - global_position.x
		if absf(dx) < 440.0:
			direction = 1 if dx > 0.0 else -1
		velocity.x = direction * move_speed
		if absf(global_position.x - origin_x) > 205.0:
			direction *= -1
		attack_timer -= delta
		if attack_timer <= 0.0 and absf(dx) < 390.0 and attack_cooldown <= 0.0:
			attack_direction = 1 if dx > 0.0 else -1
			windup = 0.62 if not phase_two else 0.43
			attack_timer = 2.35 if not phase_two else 1.65

	move_and_slide()
	queue_redraw()

func attack_hits_player(player_position: Vector2) -> bool:
	if active_attack_time <= 0.0:
		return false
	var delta := player_position - global_position
	return absf(delta.y) < 88.0 and delta.x * attack_direction > 0.0 and absf(delta.x) < 112.0

func begin_phase_two() -> void:
	if phase_two:
		return
	phase_two = true
	move_speed = 155.0
	attack_timer = 0.7

func receive_hit(damage: int = 1) -> void:
	if health <= 0 or hit_lock > 0.0:
		return
	hit_lock = 0.23
	health = maxi(0, health - damage)
	hit_flash = 0.18
	if health <= max_health / 2:
		begin_phase_two()
	health_changed.emit(health)
	if health == 0:
		defeated_state = true
		defeated.emit()
		queue_free()

func attack_is_live() -> bool:
	return active_attack_time > 0.0

func _draw() -> void:
	var body_color := Color("#fff0d8") if hit_flash > 0.0 else Color("#33243f")
	draw_colored_polygon(PackedVector2Array([
		Vector2(-34,18),Vector2(-42,-12),Vector2(-26,-35),Vector2(-13,-25),
		Vector2(0,-53),Vector2(14,-26),Vector2(30,-38),Vector2(43,-8),Vector2(34,20)
	]), body_color)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-28,-28),Vector2(-46,-57),Vector2(-16,-45),Vector2(0,-68),
		Vector2(18,-45),Vector2(48,-58),Vector2(30,-25)
	]), Color("#b45c72") if phase_two else Color("#78485f"))
	draw_circle(Vector2(-12,-12), 5.0, Color("#ffbd78"))
	draw_circle(Vector2(13,-12), 5.0, Color("#ffbd78"))
	if windup > 0.0:
		var pulse := 1.0 + 0.12 * sin(Time.get_ticks_msec() * 0.025)
		draw_arc(Vector2(attack_direction * 38.0, 0), 60.0 * pulse, -0.95, 0.95, 28, Color("#ff8c75"), 5.0)
		draw_line(Vector2.ZERO, Vector2(attack_direction * 78.0, 0), Color(1.0,0.35,0.25,0.55), 3.0)
	elif active_attack_time > 0.0:
		draw_arc(Vector2(attack_direction * 34.0, 0), 76.0, -1.1, 1.1, 28, Color("#ffb17c"), 7.0)
