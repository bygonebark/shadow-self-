extends Area2D
# Attach to the Shadow (Area2D). Place it where the player starts.
# Put every lamp's Area2D in the group "lamp".

@export var player: CharacterBody2D
@export var slow_speed := 90.0
@export var head_start := 2.0

var path: Array[Vector2] = []
var lit := false

func _physics_process(delta):
	if path.is_empty() or path[-1].distance_to(player.global_position) > 4.0:
		path.append(player.global_position)
	lit = get_tree().get_nodes_in_group("lamp").any(
		func(lamp): return lamp.overlaps_body(player))
	if head_start > 0:
		head_start -= delta
		return
	var step: float = slow_speed * (2.0 if lit else 1.0) * delta
	while step > 0 and not path.is_empty():
		var distance := global_position.distance_to(path[0])
		if distance <= step:
			global_position = path.pop_front()
			step -= distance
		else:
			global_position = global_position.move_toward(path[0], step)
			step = 0
	if overlaps_body(player):
		get_tree().reload_current_scene()
