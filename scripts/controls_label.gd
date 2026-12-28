extends Label

# Shows a player's controls, using whatever keys are really set.
@export var controls := "1P"
@export var player_name := "Player 1"
@export var show_shove := true  # off in vs, since there is no shoving


func _ready() -> void:
	if DisplayServer.is_touchscreen_available():
		hide()
	var up := key_name(controls + "Move_Up")
	var left := key_name(controls + "Move_Left")
	var down := key_name(controls + "Move_Down")
	var right := key_name(controls + "Move_Right")

	var move_keys := up + " " + left + " " + down + " " + right
	if move_keys == "Up Left Down Right":
		move_keys = "Arrow Keys"

	text = player_name
	text += "\nMove: " + move_keys
	if show_shove:
		text += "\nShove: " + key_name(controls + "Shove")


# The name of the first key (or gamepad button) set for an action.
func key_name(action: String) -> String:
	var events := InputMap.action_get_events(action)
	if events.is_empty():
		return "not set"

	var event := events[0]
	if event is InputEventKey:
		var key: int = event.keycode
		if key == 0:
			# "Physical" keys go by their spot on the keyboard, so look up the letter.
			key = DisplayServer.keyboard_get_keycode_from_physical(event.physical_keycode)
		return OS.get_keycode_string(key)
	return event.as_text()
