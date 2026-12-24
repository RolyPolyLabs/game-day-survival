extends Label

@onready var timer: Timer = $"../Timer"


func _ready() -> void:
	# Freeze the game until the countdown ends.
	get_tree().paused = true
	timer.timeout.connect(start_game)


func _process(_delta: float) -> void:
	if not timer.is_stopped():
		text = str(ceili(timer.time_left))


func start_game() -> void:
	get_tree().paused = false
	text = "Go!"
	await get_tree().create_timer(0.7, false).timeout
	hide()
