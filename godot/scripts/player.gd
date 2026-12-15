extends CharacterBody2D
class_name ShadowKnightPlayer

signal health_changed(value: int)
signal died
signal relic_collected(total: int)

const SPEED := 310.0
const GROUND_ACCEL := 2200.0
const AIR_ACCEL := 1250.0
const JUMP_VELOCITY := -610.0
const DASH_SPEED := 900.0
const GRAVITY := 1650.0
const COYOTE_TIME := 0.11
const JUMP_BUFFER := 0.13

var health := 5
var facing := 1
var relics := 0
var dash_unlocked := false
var double_jump_unlocked := false
var air_jump_used := false
var dash_time := 0.0
var dash_cooldown := 0.0
var attack_cooldown := 0.0
var invulnerable := 0.0
var attack_time := 0.0
var coyote_timer := 0.0
var jump_buffer_timer := 0.0
var attack_combo := 0
var attack_serial := 0
var animation_clock := 0.0
var was_on_floor := false

func _ready() -> void:
	collision_layer = 2
	collision_mask = 1
	floor_snap_length = 8.0
	was_on_floor = is_on_floor()

func _physics_process(delta: float) -> void:
	animation_clock += delta
	invulnerable = maxf(0.0, invulnerable - delta)
	dash_cooldown = maxf(0.0, dash_cooldown - delta)
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	attack_time = maxf(0.0, attack_time - delta)
	dash_time = maxf(0.0, dash_time - delta)
	coyote_timer = COYOTE_TIME if is_on_floor() else maxf(0.0, coyote_timer - delta)
	jump_buffer_timer = maxf(0.0, jump_buffer_timer - delta)

	var input_axis := Input.get_axis("move_left", "move_right")
	if input_axis != 0.0:
		facing = 1 if input_axis > 0.0 else -1

	if Input.is_action_just_pressed("jump"):
		jump_buffer_timer = JUMP_BUFFER

	if jump_buffer_timer > 0.0 and dash_time <= 0.0:
		if coyote_timer > 0.0:
			velocity.y = JUMP_VELOCITY
			coyote_timer = 0.0
			jump_buffer_timer = 0.0
			air_jump_used = false
		elif double_jump_unlocked and not air_jump_used:
			velocity.y = JUMP_VELOCITY * 0.9
			air_jump_used = true
			jump_buffer_timer = 0.0

	if Input.is_action_just_pressed("dash") and dash_unlocked and dash_cooldown <= 0.0:
		dash_time = 0.19
		dash_cooldown = 0.78
		invulnerable = maxf(invulnerable, 0.24)
		velocity = Vector2(facing * DASH_SPEED, 0.0)

	if Input.is_action_just_pressed("attack") and attack_cooldown <= 0.0:
		attack_combo = (attack_combo % 3) + 1 if attack_cooldown > 0.0 else (attack_combo % 3) + 1
		attack_serial += 1
		attack_time = 0.2
		attack_cooldown = 0.31
		velocity.x *= 0.72

	if dash_time > 0.0:
		velocity.x = facing * DASH_SPEED
		velocity.y = 0.0
	else:
		var acceleration := GROUND_ACCEL if is_on_floor() else AIR_ACCEL
		velocity.x = move_toward(velocity.x, input_axis * SPEED, acceleration * delta)
		if not is_on_floor():
			velocity.y += GRAVITY * delta
		if Input.is_action_just_released("jump") and velocity.y < -170.0:
			velocity.y *= 0.52

	move_and_slide()
	if is_on_floor():
		air_jump_used = false
	if global_position.y > 1100.0:
		take_damage(health)
	queue_redraw()

func take_damage(amount: int = 1) -> void:
	if invulnerable > 0.0 or health <= 0:
		return
	health = maxi(0, health - amount)
	invulnerable = 1.05
	velocity = Vector2(-facing * 250.0, -270.0)
	health_changed.emit(health)
	if health == 0:
		died.emit()

func collect_relic() -> void:
	relics += 1
	if relics >= 2:
		dash_unlocked = true
	if relics >= 4:
		double_jump_unlocked = true
	relic_collected.emit(relics)

func can_attack() -> bool:
	return attack_time > 0.0

func _draw() -> void:
	if invulnerable > 0.0 and int(Time.get_ticks_msec() / 65) % 2 == 0:
		return
	var run_amount := clampf(absf(velocity.x) / SPEED, 0.0, 1.0)
	var bob := sin(animation_clock * (12.0 if run_amount > 0.2 else 3.0)) * 3.0 * run_amount
	var airborne := not is_on_floor()
	var body_y := -15.0 + bob
	var cloak_color := Color("#101a2d")
	var armor_color := Color("#d7e8e5")
	var accent := Color("#8ef7e2")
	# Trailing cloak with a small velocity-driven flutter.
	var cape_sway := clampf(-velocity.x * 0.025, -9.0, 9.0) + sin(animation_clock * 7.0) * 2.0
	draw_colored_polygon(PackedVector2Array([
		Vector2(-11, -34 + bob), Vector2(-25 + cape_sway, -17 + bob),
		Vector2(-22 + cape_sway * 1.5, 17 + bob), Vector2(-8, 10 + bob),
		Vector2(3, 24 + bob), Vector2(15, 8 + bob), Vector2(11, -31 + bob)
	]), cloak_color)
	# Legs animate independently while running.
	var leg_swing := sin(animation_clock * 13.0) * 8.0 * run_amount
	if airborne:
		leg_swing = -5.0
	draw_line(Vector2(-8, 5 + bob), Vector2(-10 + leg_swing, 25 + bob), Color("#17243a"), 8.0)
	draw_line(Vector2(8, 5 + bob), Vector2(10 - leg_swing, 25 + bob), Color("#17243a"), 8.0)
	draw_line(Vector2(-10 + leg_swing, 25 + bob), Vector2(-16 + leg_swing, 27 + bob), Color("#91aaa9"), 6.0)
	draw_line(Vector2(10 - leg_swing, 25 + bob), Vector2(16 - leg_swing, 27 + bob), Color("#91aaa9"), 6.0)
	# Chest armor and shoulder plates.
	draw_colored_polygon(PackedVector2Array([
		Vector2(-15, -31 + bob), Vector2(0, -37 + bob), Vector2(15, -31 + bob),
		Vector2(13, -8 + bob), Vector2(0, 1 + bob), Vector2(-13, -8 + bob)
	]), armor_color)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-16, -29 + bob), Vector2(-24, -22 + bob), Vector2(-15, -12 + bob),
		Vector2(-10, -22 + bob)
	]), Color("#78999c"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(16, -29 + bob), Vector2(24, -22 + bob), Vector2(15, -12 + bob),
		Vector2(10, -22 + bob)
	]), Color("#78999c"))
	# Horned helm.
	draw_colored_polygon(PackedVector2Array([
		Vector2(-13, -39 + bob), Vector2(-22, -55 + bob), Vector2(-8, -49 + bob),
		Vector2(0, -59 + bob), Vector2(8, -49 + bob), Vector2(22, -55 + bob),
		Vector2(13, -37 + bob), Vector2(0, -32 + bob)
	]), Color("#e6f2ed"))
	draw_rect(Rect2(Vector2(-8, -44 + bob), Vector2(19, 5)), Color("#15283a"))
	draw_circle(Vector2(4, -41 + bob), 2.8, accent)
	draw_circle(Vector2(10, -41 + bob), 2.0, accent)
	# Sword changes pose during the three-hit combo.
	var sword_origin := Vector2(facing * 12.0, -17.0 + bob)
	var swing := 0.0
	if can_attack():
		swing = [0.0, -0.75, 0.65, -0.2][attack_combo]
	else:
		swing = -0.48 if facing > 0 else 0.48
	var blade_dir := Vector2(cos(swing) * facing, sin(swing))
	var blade_end := sword_origin + blade_dir * (58.0 if can_attack() else 39.0)
	draw_line(sword_origin, blade_end, Color("#e8ffff"), 5.0)
	draw_line(sword_origin, sword_origin + Vector2(-blade_dir.y, blade_dir.x) * 8.0, Color("#c99b67"), 4.0)
	if can_attack():
		draw_arc(Vector2(facing * 17.0, -17.0 + bob), 58.0, -1.1, 1.1, 24, Color(0.55, 1.0, 0.91, 0.78), 4.0)
	if dash_time > 0.0:
		for trail in range(3):
			draw_line(Vector2(-facing * (18.0 + trail * 13.0), -12.0), Vector2(-facing * (42.0 + trail * 15.0), -12.0), Color(0.42, 1.0, 0.88, 0.38 - trail * 0.1), 7.0)
