extends ProgressBar

# Shows how long until this player can super shove again.
@export var player: CharacterBody2D


func _ready() -> void:
	hide()


func _process(_delta: float) -> void:
	# The player is gone, so the bar goes too.
	if not is_instance_valid(player):
		queue_free()
		return

	# Stay over the cracker's head.
	global_position = player.global_position + Vector2(-32, -65)
	# shove_wait counts down from 3 to 0, so this fills up from 0 to 3.
	value = 3.0 - player.shove_wait
	# Hide it when the shove is ready, or when a hand has grabbed the player.
	visible = player.shove_wait > 0 and player.is_physics_processing()
