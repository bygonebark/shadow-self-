extends Node2D
# Searchlight. Put this node at the pivot, 260 px above the ground.
# Children in this order: Mount, Beam (Area2D, group "lamp") > Light, Head,
# CollisionPolygon2D; then Pool.

@export var sweep_angle := 45.0      # degrees each side of straight down
@export var period := 6.0            # seconds for a full left-right-left sweep
@export var phase := 0.0             # 0 to 1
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
