extends Label

const BEEP_VOLUME = -6.0  # in decibels: lower is quieter
const GO_PITCH = 1.5      # how much higher the "Go!" beep is

const PICTURE_SIZE = 0.5    # how big the cracker numbers are
const PICTURE_POSITION = Vector2(576, 288)  # the middle of the bowl
const DARKNESS = 0.6  # how dark the game gets: 0 is normal, 1 is black

@onready var timer: Timer = $"../Timer"

var beep := AudioStreamPlayer.new()
var picture := Sprite2D.new()
var dark := ColorRect.new()
var last_number := 0


func _ready() -> void:
	# Freeze the game until the countdown ends.
	get_tree().paused = true
	timer.timeout.connect(start_game)

	beep.stream = preload("res://Sounds And Music/Beep.mp3")
	beep.volume_db = BEEP_VOLUME
	add_child(beep)

	# The picture has four frames: 3, 2, 1 and GO!
	text = ""
	picture.texture = preload("res://Art/countdown_numbers.png")
	picture.hframes = 2
	picture.vframes = 2
	picture.scale = Vector2.ONE * PICTURE_SIZE
	add_child(picture)
	picture.global_position = PICTURE_POSITION

	# A dark sheet over the bowl and crackers, but under the numbers and the box.
	dark.color = Color(0, 0, 0, DARKNESS)
	dark.top_level = true
	dark.position = Vector2(-1000, -1000)
	dark.size = Vector2(4000, 4000)
	dark.z_as_relative = false
	dark.z_index = 28
	add_child(dark)


func _process(_delta: float) -> void:
	if not timer.is_stopped():
		var number := ceili(timer.time_left)
		# Beep once each time the number changes.
		if number != last_number and number >= 1:
			last_number = number
			picture.frame = clampi(3 - number, 0, 2)
			beep.play()


func start_game() -> void:
	get_tree().paused = false
	picture.frame = 3
	create_tween().tween_property(dark, "color:a", 0.0, 0.3)  # lights back on
	beep.pitch_scale = GO_PITCH
	beep.play()
	await get_tree().create_timer(0.7, false).timeout
	hide()
