extends CanvasLayer


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS  # so the buttons work while paused
	hide()
	$Box/AgainButton.pressed.connect(play_again)
	$Box/MenuButton.pressed.connect(go_to_menu)


# Called by the player's taken_away().
func lose() -> void:
	# Your place is how many bots are still walking around, plus you.
	var place := 1
	for bot in get_tree().get_nodes_in_group("bots"):
		# Bots stop processing when a hand grabs them, so those don't count.
		if bot.is_physics_processing():
			place += 1
	place = max(place, 2)  # only the winner gets 1st

	var ending := "th"
	if place == 2:
		ending = "nd"
	elif place == 3:
		ending = "rd"
	$Box/PlaceLabel.text = "You came in " + str(place) + ending
	$"../Crunch".play()
	get_tree().paused = true
	show()
	Streak.reset()


func play_again() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()


func go_to_menu() -> void:
	get_tree().paused = false
	AutoloadMusic.auto_music = true
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
