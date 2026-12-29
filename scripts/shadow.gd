extends Area2D

@export var player: CharacterBody2D
@export var mind_icon: TextureRect
@export var follow_speed := 150.0    # when you move away
@export var approach_speed := 80.0   # when you walk back towards it
@export var lit_boost := 1.4         # faster while you're lit
@export var max_gap := 300.0
@export var head_start := 1.0

var ahead: Array[Vector2] = []    # route from the shadow to you
var behind: Array[Vector2] = []   # route the shadow has already covered
var lit := false
var caught := false

func _ready():
	ahead.append(player.global_position)
	global_position = player.global_position + Vector2(-140, 0)
	hide()
	play_sound($Heartbeat, "heartbeat_slow")

func _physics_process(delta):
	if caught:
		return

	var now_lit: bool = get_tree().get_nodes_in_group("lamp").any(
		func(beam): return beam.overlaps_body(player))
	if now_lit != lit:
		set_lit(now_lit)

	record_route()

	if head_start > 0:
		head_start -= delta
		return
	show()

	var speed := follow_speed
	if player.velocity.x * (player.global_position.x - global_position.x) < 0:
		speed = approach_speed
	elif route_length() > max_gap:
		speed = 300.0
	if lit:
		speed *= lit_boost

	var before := global_position
	var step: float = speed * delta
	while step > 0 and not ahead.is_empty():
		var distance := global_position.distance_to(ahead[0])
		if distance <= step:
			global_position = ahead.pop_front()
			behind.append(global_position)
			step -= distance
		else:
			global_position = global_position.move_toward(ahead[0], step)
			step = 0
	if behind.size() > 600:
		behind.pop_front()
	animate(global_position - before)

	if overlaps_body(player):
		catch_player()

func record_route():
	var p := player.global_position

	# You came back to a spot on the route: cut off the detour.
	var length := 0.0
	var cut := -1
	for i in range(ahead.size() - 1, -1, -1):
		if i < ahead.size() - 1:
			length += ahead[i].distance_to(ahead[i + 1])
		if length > 80 and ahead[i].distance_to(p) < 24:
			cut = i

	if cut >= 0:
		ahead.resize(cut + 1)
	elif route_length() > 80:
		# You got past the shadow: it turns back.
		for i in behind.size():
			if behind[i].distance_to(p) < 24:
				ahead = behind.slice(i)
				ahead.reverse()
				behind.resize(i)
				break

	if ahead.is_empty() or ahead.back().distance_to(p) > 8:
		ahead.append(p)

func route_length() -> float:
	var total := 0.0
	var from := global_position
	for point in ahead:
		total += from.distance_to(point)
		from = point
	return total

func animate(movement: Vector2):
	var anim := "idle"
	if abs(movement.y) > 0.5:
		anim = "jump"
	elif abs(movement.x) > 0.1:
		anim = "run"
	if abs(movement.x) > 0.1:
		$AnimatedSprite2D.flip_h = movement.x < 0
	$AnimatedSprite2D.play(anim + ("_enraged" if lit else ""))

func set_lit(value: bool):
	lit = value
	mind_icon.texture = load("res://ui/mind_panic.png" if lit else "res://ui/mind_calm.png")
	play_sound($Heartbeat, "heartbeat_fast" if lit else "heartbeat_slow")
	play_sound($Sfx, "enter_light" if lit else "leave_light")

func play_sound(node: AudioStreamPlayer, sound: String):
	node.stream = load("res://sounds/%s.wav" % sound)
	node.play()

func catch_player():
	caught = true
	$Heartbeat.stop()
	play_sound($Sfx, "caught")
	player.set_physics_process(false)
	await get_tree().create_timer(1.5).timeout
	get_tree().reload_current_scene()
