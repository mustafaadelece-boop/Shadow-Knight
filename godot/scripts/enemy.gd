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

func _ready() -> void:
	health = max_health
	origin_x = global_position.x
	collision_layer = 4
	collision_mask = 1

func _physics_process(delta: float) -> void:
	hit_cooldown = maxf(0.0, hit_cooldown - delta)
	velocity.x = direction * move_speed
	velocity.y += gravity * delta
	if absf(global_position.x - origin_x) > patrol_distance:
		direction *= -1
	move_and_slide()

func receive_hit(damage: int = 1) -> void:
	if hit_cooldown > 0.0:
		return
	hit_cooldown = 0.25
	health -= damage
	if health <= 0:
		defeated.emit()
		queue_free()
	else:
		direction *= -1

func _draw() -> void:
	draw_colored_polygon(PackedVector2Array([Vector2(-25,12),Vector2(-30,-13),Vector2(-16,-8),Vector2(-11,-32),Vector2(0,-18),Vector2(15,-33),Vector2(20,-8),Vector2(30,-15),Vector2(23,13)]), Color("#443047"))
	draw_circle(Vector2(-9,-5), 4, Color("#ffe2a3"))
	draw_circle(Vector2(10,-5), 4, Color("#ffe2a3"))
