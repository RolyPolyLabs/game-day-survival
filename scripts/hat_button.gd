extends TextureButton

const HOVER_GROW = 1.1  # how much bigger it gets under the mouse

@export var direction := 1  # 1 is the next hat, -1 is the one before

@onready var normal_scale := scale


func _ready() -> void:
	pressed.connect(change_hat)


func _process(_delta: float) -> void:
	scale = normal_scale * HOVER_GROW if is_hovered() else normal_scale


func change_hat() -> void:
	# posmod() wraps around, so going past the end starts over.
	Hats.current = posmod(Hats.current + direction, Hats.list.size())
