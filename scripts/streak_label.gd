extends Label
@onready var streak_label: Label = $"."


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	streak_label.text = "You lost your streak of "+str(Streak.current)+". Best:"+str(Streak.best)





# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
