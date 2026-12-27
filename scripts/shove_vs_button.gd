extends TextureButton

const WOBBLE_TIME = 0.25  # seconds each drawing shows
const HOVER_GROW = 1.1    # how much bigger it gets under the mouse

var drawings := [preload("res://Art/shove_vs_1.png"), preload("res://Art/shove_vs_2.png")]

@onready var normal_scale := scale  # whatever size you set in the Inspector


func _ready() -> void:
	pressed.connect(start_shove_vs)


func _process(_delta: float) -> void:
	# Flip between the two drawings.
	var frame := int(Time.get_ticks_msec() / (WOBBLE_TIME * 1000.0)) % 2
	texture_normal = drawings[frame]

	scale = normal_scale * HOVER_GROW if is_hovered() else normal_scale


func start_shove_vs() -> void:
	get_tree().change_scene_to_file("res://scenes/ShoveVS.tscn")
	AutoloadMusic.auto_music = false
