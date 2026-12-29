extends CanvasLayer

@export var shadow: Area2D
@export var intro_time := 15.0   # headstart on the first run
@export var retry_time := 3.0    # headstart after being caught

var story := [
	"Tonight, the town is too quiet.",
	"Something slipped out of you when the lights came on.",
	"It is your shadow, made of everything you never faced.",
	"Reach the house before it reaches you.",
]
var controls := "LEFT / RIGHT  Move        SPACE  Jump        Stay out of the searchlights. Watch for stray dogs."

var total := 0.0
var retry := false
var story_label: Label
var count_label: Label

func _ready():
	retry = Engine.has_meta("intro_seen")
	total = retry_time if retry else intro_time
	shadow.head_start = total

	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_TOP_WIDE)
	box.offset_top = 140
	box.add_theme_constant_override("separation", 16)
	add_child(box)
	story_label = make_label(box, 32, Color.WHITE)
	count_label = make_label(box, 48, Color(1.0, 0.45, 0.45))
	var help := make_label(box, 22, Color(1.0, 0.86, 0.55))
	help.text = controls

	start_music()
	if not retry:
		make_sound("intro_sting", 0.0).play()

# The music lives outside the level, so restarting the level doesn't restart it.
func start_music():
	if get_tree().root.has_node("Music"):
		return
	var music := AudioStreamPlayer.new()
	music.name = "Music"
	music.stream = load("res://sounds/music_loop.wav")
	music.volume_db = -10.0
	music.autoplay = true
	music.finished.connect(music.play)   # loops the track
	get_tree().root.add_child.call_deferred(music)

func make_sound(sound: String, volume: float) -> AudioStreamPlayer:
	var node := AudioStreamPlayer.new()
	node.stream = load("res://sounds/%s.wav" % sound)
	node.volume_db = volume
	add_child(node)
	return node

func make_label(parent: Node, size: int, color: Color) -> Label:
	var label := Label.new()
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 8)
	label.add_theme_font_override("font", load("res://PixelOperator8.ttf"))
	parent.add_child(label)
	return label

func _process(_delta):
	var left: float = shadow.head_start
	if left > 0:
		count_label.text = "Your shadow wakes in %d" % ceili(left)
		if not retry:
			var index := int((total - left) / total * story.size())
			story_label.text = story[clampi(index, 0, story.size() - 1)]
	else:
		Engine.set_meta("intro_seen", true)
		count_label.text = "RUN!"
		story_label.text = ""
		set_process(false)
		await get_tree().create_timer(1.5).timeout
		hide()   # not freed, so the music keeps playing
