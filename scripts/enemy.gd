extends CharacterBody2D

@export var move_speed: float = 105.0
@export var gravity: float = 1250.0

var target: Node2D
var health: int = 3
var hit_flash: float = 0.0

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta

	if is_instance_valid(target):
		var dx := target.global_position.x - global_position.x
		if absf(dx) > 28.0:
			velocity.x = signf(dx) * move_speed
		else:
			velocity.x = move_toward(velocity.x, 0.0, move_speed * delta * 5.0)
	else:
		velocity.x = move_toward(velocity.x, 0.0, move_speed * delta)

	hit_flash = maxf(hit_flash - delta, 0.0)
	move_and_slide()
	queue_redraw()

func take_hit(amount: int = 1) -> void:
	health = maxi(health - amount, 0)
	hit_flash = 0.18
	if is_instance_valid(target):
		velocity.x = signf(global_position.x - target.global_position.x) * 240.0
	velocity.y = -150.0

func _draw() -> void:
	var c := Color(0.45, 0.25, 0.52) if hit_flash <= 0.0 else Color(1.0, 0.55, 0.45)
	draw_circle(Vector2(0, -8), 19.0, c)
	draw_colored_polygon(PackedVector2Array([Vector2(-18, -17), Vector2(-22, -34), Vector2(-7, -23), Vector2(5, -23), Vector2(22, -34), Vector2(17, -14)]), c)
	draw_circle(Vector2(-7, -11), 3.0, Color(1.0, 0.82, 0.45))
	draw_circle(Vector2(7, -11), 3.0, Color(1.0, 0.82, 0.45))
	draw_line(Vector2(-8, 8), Vector2(-12, 20), Color(0.18, 0.12, 0.24), 6.0)
	draw_line(Vector2(8, 8), Vector2(12, 20), Color(0.18, 0.12, 0.24), 6.0)
