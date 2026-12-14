extends CharacterBody2D

signal attacked

@export var move_speed: float = 300.0
@export var jump_velocity: float = -520.0
@export var gravity: float = 1250.0

var facing: int = 1
var attack_timer: float = 0.0
var invulnerability_timer: float = 0.0
var health: int = 5

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta

	var direction := Input.get_axis("ui_left", "ui_right")
	if Input.is_key_pressed(KEY_A):
		direction -= 1.0
	if Input.is_key_pressed(KEY_D):
		direction += 1.0
	direction = clampf(direction, -1.0, 1.0)

	if direction != 0.0:
		facing = 1 if direction > 0.0 else -1
	velocity.x = direction * move_speed

	if (Input.is_key_just_pressed(KEY_SPACE) or Input.is_action_just_pressed("ui_accept")) and is_on_floor():
		velocity.y = jump_velocity

	if Input.is_key_just_pressed(KEY_J) and attack_timer <= 0.0:
		attack_timer = 0.24
		attacked.emit()

	attack_timer = maxf(attack_timer - delta, 0.0)
	invulnerability_timer = maxf(invulnerability_timer - delta, 0.0)
	move_and_slide()
	queue_redraw()

func take_damage(amount: int = 1) -> void:
	if invulnerability_timer > 0.0:
		return
	health = maxi(health - amount, 0)
	invulnerability_timer = 0.8
	velocity.x = -facing * 190.0
	velocity.y = -180.0
	queue_redraw()

func _draw() -> void:
	var body_color := Color(0.78, 0.83, 0.91)
	if invulnerability_timer > 0.0 and int(Time.get_ticks_msec() / 90) % 2 == 0:
		body_color = Color(1.0, 0.45, 0.42)
	draw_circle(Vector2(0, -10), 17.0, body_color)
	draw_circle(Vector2(0, -31), 12.0, Color(0.12, 0.16, 0.25))
	draw_circle(Vector2(5, -33), 2.2, Color(0.35, 0.95, 0.92))
	draw_line(Vector2(0, 3), Vector2(-8, 20), Color(0.12, 0.16, 0.25), 6.0)
	draw_line(Vector2(0, 3), Vector2(9, 20), Color(0.12, 0.16, 0.25), 6.0)
	if attack_timer > 0.0:
		var start := Vector2(18.0 * facing, -12.0)
		var finish := Vector2(55.0 * facing, -34.0)
		draw_line(start, finish, Color(0.72, 0.96, 1.0), 5.0)
		draw_arc(Vector2(25.0 * facing, -10.0), 34.0, -1.0 if facing > 0 else 2.1, 1.0 if facing > 0 else 4.1, 18, Color(0.38, 0.91, 0.95, 0.8), 3.0)
