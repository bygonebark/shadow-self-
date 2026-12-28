extends Node2D

@export var sweep_angle := 45.0
@export var period := 6.0
@export var phase := 0.0
@export var ground_distance := 260.0

var time := 0.0

func _ready():
	$Beam/CollisionPolygon2D.polygon = PackedVector2Array([
		Vector2(30, -16), Vector2(670, -129), Vector2(670, 129), Vector2(30, 16)])
	$Beam/Light.centered = false
	$Beam/Light.position = Vector2(30, -130)

func _physics_process(delta):
	time += delta
	var angle := deg_to_rad(90.0 + sin((time / period + phase) * TAU) * sweep_angle)
	$Beam.rotation = angle
	$Pool.position = Vector2(ground_distance / tan(angle), ground_distance)
	$Pool.scale.x = 1.0 / sin(angle)
