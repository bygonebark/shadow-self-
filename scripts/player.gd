extends CharacterBody2D

@export var speed := 220.0
@export var jump_force := 500.0

func _physics_process(delta):
	velocity += get_gravity() * delta
	var direction := Input.get_axis("ui_left", "ui_right")
	velocity.x = direction * speed
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = -jump_force
	move_and_slide()
	

	if direction != 0:
		$AnimatedSprite2D.flip_h = direction < 0
	if not is_on_floor():
		$AnimatedSprite2D.play("jump")
	elif direction != 0:
		$AnimatedSprite2D.play("run")
	else:
		$AnimatedSprite2D.play("idle")
