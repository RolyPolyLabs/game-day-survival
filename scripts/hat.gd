extends Sprite2D


func _process(_delta: float) -> void:
	texture = Hats.list[Hats.current]
