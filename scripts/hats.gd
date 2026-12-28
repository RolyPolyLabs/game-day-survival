extends Node

var list: Array[Texture2D] = [
	null,  # no hat
	preload("res://Art/hat_1.png"),
	preload("res://Art/hat_2.png"),
	preload("res://Art/hat_3.png"),
	preload("res://Art/hat_4.png"),
	preload("res://Art/hat_5.png"),
	preload("res://Art/hat_6.png"),
	preload("res://Art/hat_7.png"),
	preload("res://Art/hat_8.png"),
	preload("res://Art/hat_9.png"),
	preload("res://Art/hat_10.png"),
	preload("res://Art/hat_11.png"),
]
const SAVE_PATH := "user://hats.cfg"

var current := 0
var unlocked := 0  # how many hats you've won


func _ready() -> void:
	var file := ConfigFile.new()
	if file.load(SAVE_PATH) == OK:
		unlocked = file.get_value("hats", "unlocked", 0)
		current = file.get_value("hats", "current", 0)


func save_hats() -> void:
	var file := ConfigFile.new()
	file.set_value("hats", "unlocked", unlocked)
	file.set_value("hats", "current", current)
	file.save(SAVE_PATH)


# Unlocks the next hat and puts it on. Returns false if you have them all.
func unlock_next() -> bool:
	if unlocked >= list.size() - 1:
		return false
	unlocked += 1
	current = unlocked
	save_hats()
	return true
