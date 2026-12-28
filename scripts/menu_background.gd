extends TextureRect

const MOVE_AMOUNT = 15.0  # how far it can move, in pixels
const SMOOTHNESS = 4.0    # lower is lazier, higher is snappier

var middle := Vector2.ZERO


func _ready() -> void:
	# Zoom in a little so the edges never show when it moves.
	var old_size := size * scale
	scale *= 1.0 + MOVE_AMOUNT * 2.0 / old_size.y
	middle = position - (size * scale - old_size) / 2.0
	position = middle
	AutoloadMusic.auto_music = true


func _process(delta: float) -> void:
	# Where the mouse is: -1 is left/top, 0 is the center, 1 is right/bottom.
	var screen := get_viewport_rect().size
	var mouse := get_viewport().get_mouse_position() / screen * 2.0 - Vector2.ONE
	mouse = mouse.clamp(-Vector2.ONE, Vector2.ONE)

	# Glide toward the mouse.
	var target := middle + mouse * MOVE_AMOUNT
	position = position.lerp(target, 1.0 - exp(-SMOOTHNESS * delta))
