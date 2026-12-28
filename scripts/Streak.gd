extends Node

const SAVE_PATH := "user://streak.cfg"

var current := 0
var best := 0


func _ready() -> void:
	var file := ConfigFile.new()
	if file.load(SAVE_PATH) == OK:
		best = file.get_value("streak", "best", 0)


func add_win() -> void:
	current += 1
	if current > best:
		best = current
		var file := ConfigFile.new()
		file.set_value("streak", "best", best)
		file.save(SAVE_PATH)


func reset() -> void:
	current = 0
