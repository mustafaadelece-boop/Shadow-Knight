extends CharacterBody2D
class_name AshenWarden

signal health_changed(value: int)
signal defeated

@export var max_health := 12
var health := 12
var origin_x := 0.0
var direction := -1
var move_speed := 105.0
var attack_timer := 1.8
var windup := 0.0
var attack_cooldown := 0.0
var hit_flash := 0.0
var gravity := 1550.0
var phase_two := false

func _ready() -> void:
	health = max_health
	origin_x = global_position.x
	collision_layer = 4
	collision_mask = 1

func _physics_process(delta: float) -> void:
	hit_flash = maxf(0.0, hit_flash - delta)
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	velocity.y += gravity * delta
	if windup > 0.0:
		windup -= delta
		velocity.x = move_toward(velocity.x, 0.0, 900.0 * delta)
		if windup <= 0.0:
			attack_cooldown = 0.65 if phase_two else 0.9
	else:
		velocity.x = direction * move_speed
		if absf(global_position.x - origin_x) > 190.0:
			direction *= -1
		attack_timer -= delta
		if attack_timer <= 0.0:
			windup = 0.58
			attack_timer = 2.0 if phase_two else 2.7
	move_and_slide()
	queue_redraw()

func begin_phase_two() -> void:
	if phase_two:
		return
	phase_two = true
	move_speed = 155.0
	attack_timer = 0.8

func receive_hit(damage: int = 1) -> void:
	if health <= 0:
		return
	health = maxi(0, health - damage)
	hit_flash = 0.16
	if health <= max_health / 2:
		begin_phase_two()
	health_changed.emit(health)
	if health == 0:
		defeated.emit()
		queue_free()

func is_attacking() -> bool:
	return windup > 0.0 or attack_cooldown > 0.0

func attack_is_live() -> bool:
	return windup <= 0.0 and attack_cooldown > 0.35

func _draw() -> void:
	var body_color := Color("#f4d7c0") if hit_flash > 0.0 else Color("#33243f")
	draw_colored_polygon(PackedVector2Array([Vector2(-34,18),Vector2(-42,-12),Vector2(-26,-35),Vector2(-13,-25),Vector2(0,-53),Vector2(14,-26),Vector2(30,-38),Vector2(43,-8),Vector2(34,20)]), body_color)
	draw_colored_polygon(PackedVector2Array([Vector2(-28,-28),Vector2(-46,-57),Vector2(-16,-45),Vector2(0,-68),Vector2(18,-45),Vector2(48,-58),Vector2(30,-25)]), Color("#9a5265"))
	draw_circle(Vector2(-12,-12), 5.0, Color("#ffbd78"))
	draw_circle(Vector2(13,-12), 5.0, Color("#ffbd78"))
	if windup > 0.0:
		draw_arc(Vector2.ZERO, 66.0, -0.8, 0.8, 24, Color("#ff9b75"), 5.0)
