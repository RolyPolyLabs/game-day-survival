extends CanvasLayer

@onready var label: Label = $Box/Label


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS  # so the buttons work while paused
	hide()
	$Box/AgainButton.pressed.connect(play_again)
	$Box/MenuButton.pressed.connect(go_to_menu)


func _process(_delta: float) -> void:
	if visible:
		return  # somebody already won

	# How many of each player are left: 1 = still in, 0 = taken away.
	var player1_left := get_tree().get_nodes_in_group("player1").size()
	var player2_left := get_tree().get_nodes_in_group("player2").size()

	if player1_left == 0 and player2_left == 0:
		win("Tie!")
	elif player1_left == 0:
		win("P2 Wins!")
	elif player2_left == 0:
		win("P1 Wins!")


func win(message: String) -> void:
	label.text = message
	get_tree().paused = true
	show()


func play_again() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()


func go_to_menu() -> void:
	get_tree().paused = false
	AutoloadMusic.auto_music = true
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
