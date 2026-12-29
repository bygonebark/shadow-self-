extends Area2D

@export var player: CharacterBody2D
@export var mind_icon: TextureRect
@export var follow_speed := 80.0    # when you move away
@export var approach_speed := 50.0   # when you walk back towards it
@export var lit_boost := 2         # faster while you're lit
@export var max_gap := 300.0
@export var head_start := 1.0
@export var start_distance := 140.0
var start := Vector2.ZERO
var ground_y := 0.0
var moving := false
var lit := false
var caught := false

func _ready():
	start = player.global_position
	ground_y = start.y
	global_position = Vector2(start.x - 140, start.y)
	hide()
	play_sound($Heartbeat, "heartbeat_slow")

func _physics_process(delta):
	if caught:
		return

	var now_lit: bool = get_tree().get_nodes_in_group("lamp").any(
		func(beam): return beam.overlaps_body(player))
	if now_lit != lit:
		set_lit(now_lit)

	if player.is_on_floor():
		ground_y = player.global_position.y
	global_position.y = ground_y

	if head_start > 0:
		head_start -= delta
		return
	show()

	var gap := player.global_position.x - global_position.x
	var speed := follow_speed
	if player.velocity.x * gap < 0:
		speed = approach_speed
	elif abs(gap) > max_gap:
		speed = 300.0
	if lit:
		speed *= lit_boost

	var before := global_position.x
	global_position.x = move_toward(before, player.global_position.x, speed * delta)
	animate(global_position.x - before)

	if overlaps_body(player):
		catch_player()

func animate(movement: float):
	var anim := "run" if abs(movement) > 0.1 else "idle"
	if abs(movement) > 0.1:
		$AnimatedSprite2D.flip_h = movement < 0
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
