extends Label


func _ready() -> void:
	if Streak.current > 0:
		text = "You lost your streak of " + str(Streak.current) + "! Best: " + str(Streak.best)
	else:
		text = "Best streak: " + str(Streak.best)
