extends Area2D

var message := "You made it home.\n\nThe shadow stops at the doorstep, waiting.\nYou hold the door open.\n\nIt was never chasing you.\nIt only wanted to come back."

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	if body.name != "Player" or get_tree().paused:
		return
	get_tree().paused = true

	var screen := CanvasLayer.new()
	screen.layer = 10
	screen.process_mode = Node.PROCESS_MODE_ALWAYS   # keeps working while paused
	add_child(screen)

	var shade := ColorRect.new()
	shade.color = Color(0.04, 0.02, 0.1, 0.0)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	screen.add_child(shade)

	var label := Label.new()
	label.text = message + "\n\nTHE END"
	label.set_anchors_preset(Control.PRESET_FULL_RECT)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_override("font", load("res://PixelOperator8.ttf"))
	label.add_theme_font_size_override("font_size", 34)
	label.modulate.a = 0.0
	screen.add_child(label)

	var sound := AudioStreamPlayer.new()
	sound.stream = load("res://sounds/level_complete.wav")
	screen.add_child(sound)
	sound.play()

	var fade := screen.create_tween()
	fade.tween_property(shade, "color:a", 0.92, 1.5)
	fade.tween_property(label, "modulate:a", 1.0, 1.5)
