extends CharacterBody2D
class_name ShadowKnightPlayer

signal health_changed(value: int)
signal died
signal relic_collected(total: int)

const SPEED := 300.0
const JUMP_VELOCITY := -590.0
const DASH_SPEED := 820.0
const GRAVITY := 1550.0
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

func _ready() -> void:
	collision_layer = 2
	collision_mask = 1
	floor_snap_length = 8.0

func _physics_process(delta: float) -> void:
	invulnerable = maxf(0.0, invulnerable - delta)
	dash_cooldown = maxf(0.0, dash_cooldown - delta)
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	attack_time = maxf(0.0, attack_time - delta)
	dash_time = maxf(0.0, dash_time - delta)
	var direction := Input.get_axis("move_left", "move_right")
	if direction != 0.0:
		facing = signi(direction)
	if Input.is_action_just_pressed("jump"):
		if is_on_floor():
			velocity.y = JUMP_VELOCITY
			air_jump_used = false
		elif double_jump_unlocked and not air_jump_used:
			velocity.y = JUMP_VELOCITY * 0.88
			air_jump_used = true
	if Input.is_action_just_pressed("dash") and dash_unlocked and dash_cooldown <= 0.0:
		dash_time = 0.16
		dash_cooldown = 0.85
		invulnerable = maxf(invulnerable, 0.2)
		velocity = Vector2(facing * DASH_SPEED, 0)
	if Input.is_action_just_pressed("attack") and attack_cooldown <= 0.0:
		attack_time = 0.22
		attack_cooldown = 0.38
	if dash_time > 0.0:
		velocity.x = facing * DASH_SPEED
	else:
		velocity.x = move_toward(velocity.x, direction * SPEED, SPEED * 9.0 * delta)
		velocity.y += GRAVITY * delta
	move_and_slide()
	if is_on_floor():
		air_jump_used = false
	if global_position.y > 1100.0:
		take_damage(health)

func take_damage(amount: int = 1) -> void:
	if invulnerable > 0.0:
		return
	health = maxi(0, health - amount)
	invulnerable = 1.0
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
	var blink := invulnerable > 0.0 and int(Time.get_ticks_msec() / 75) % 2 == 0
	if blink:
		return
	# Original stylised knight silhouette, drawn procedurally.
	draw_colored_polygon(PackedVector2Array([Vector2(-19,-8),Vector2(-24,22),Vector2(-12,17),Vector2(0,29),Vector2(13,17),Vector2(24,24),Vector2(18,-12)]), Color("#101c30"))
	draw_colored_polygon(PackedVector2Array([Vector2(-14,-23),Vector2(-27,-48),Vector2(-9,-39),Vector2(0,-51),Vector2(10,-39),Vector2(27,-49),Vector2(15,-20),Vector2(0,-14)]), Color("#e2f3ee"))
	draw_circle(Vector2(5,-29), 3.2, Color("#9effed"))
	draw_circle(Vector2(12,-29), 2.2, Color("#9effed"))
	draw_line(Vector2(-12,20), Vector2(-16,31), Color("#080f1a"), 7)
	draw_line(Vector2(11,20), Vector2(15,31), Color("#080f1a"), 7)
	if can_attack():
		draw_arc(Vector2(facing * 23,-7), 53, -1.0, 0.85, 28, Color("#dffff9"), 5.0)
