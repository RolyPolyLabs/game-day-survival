extends Control

# Shorter names for the three columns of keys.
const COLUMN_NAMES: Array[String] = ["Keyboard", "Gamepad", "Extra"]

@onready var controls: Control = $Controls


func _ready() -> void:
	var table := controls.get_node("VBoxContainer/InputMappingContainer/InputActionsDeviceTable")
	table.action_group_names = COLUMN_NAMES.duplicate()

	# The addon's popups move to their own layer when they open,
	# so each one needs to be given the cracker look directly.
	for child in controls.get_children():
		if child is PanelContainer:
			child.theme = theme
