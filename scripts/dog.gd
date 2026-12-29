extends Area2D

@export var speed := 90.0
@export var patrol_distance := 200.0
@export var charge_speed := 260.0
@export var warning_time := 0.5
@export var charge_time := 0.8

var start_x := 0.0
var direction := 1.0
var time := 0.0
var state := "walk"
var timer := 0.0

func _ready():
	start_x = position.x
	body_entered.connect(_on_body_entered)
	timer = randf_range(1.5, 3.5)

func _physics_process(delta):
	timer -= delta
	if timer <= 0:
		if state == "walk":
			state = "warn"
			timer = warning_time
		elif state == "warn":
			state = "charge"
			timer = charge_time
		else:
			state = "walk"
			timer = randf_range(1.5, 3.5)

	var current := speed
	if state == "warn":
		current = 0.0
	elif state == "charge":
		current = charge_speed

	position.x += direction * current * delta
	if position.x >= start_x + patrol_distance:
		direction = -1.0
	elif position.x <= start_x:
		direction = 1.0

	time += delta
	$AnimatedSprite2D.flip_h = direction < 0
	$AnimatedSprite2D.frame = 0 if state == "warn" else int(time * current / 11.0) % 4
	$AnimatedSprite2D.modulate = Color(1.6, 0.6, 0.6) if state == "warn" else Color.WHITE

func _on_body_entered(body):
	if body.name != "Player":
		return
	body.set_physics_process(false)
	await get_tree().create_timer(1.0).timeout
	get_tree().reload_current_scene()
