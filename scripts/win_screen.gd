extends CanvasLayer

const BOTS_LEFT_TO_WIN = 0

var won := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS  # so the buttons work while paused
	hide()
	$Box/AgainButton.pressed.connect(play_again)
	$Box/MenuButton.pressed.connect(go_to_menu)


func _process(_delta: float) -> void:
	if won:
		return

	var bots_left := get_tree().get_nodes_in_group("bots").size()
	var player := get_tree().get_first_node_in_group("player")

	# The player stops processing when a hand grabs them, so that doesn't count.
	if bots_left <= BOTS_LEFT_TO_WIN and player and player.is_physics_processing():
		win()


func win() -> void:
	won = true
	Streak.add_win()
	$Box/StreakLabel.text = "Win streak: " + str(Streak.current) + "   Best: " + str(Streak.best)
	if Hats.unlock_next():
		$Box/Label.text = "You Survived!\nNew Hat!"
	get_tree().paused = true

	# Hide the text and buttons until the bowl animation is done.
	$Box/Label.hide()
	$Box/StreakLabel.hide()
	$Box/AgainButton.hide()
	$Box/MenuButton.hide()
	show()

	$Box/BowlAnimation.play("win")
	await $Box/BowlAnimation.animation_finished

	$Box/Label.show()
	$Box/StreakLabel.show()
	$Box/AgainButton.show()
	$Box/MenuButton.show()


func play_again() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()


func go_to_menu() -> void:
	get_tree().paused = false
	AutoloadMusic.auto_music = true
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
