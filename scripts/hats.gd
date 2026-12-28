extends Node

var list: Array[Texture2D] = [
	null,  # no hat
	preload("res://Art/hat_1.png"),
	preload("res://Art/hat_2.png"),
	preload("res://Art/hat_3.png"),
	preload("res://Art/hat_4.png"),
	preload("res://Art/hat_5.png"),
	preload("res://Art/hat_6.png"),
]
var current := 0


func next() -> void:
	current = (current + 1) % list.size()
