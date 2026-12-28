extends Control

const FADE_TIME := 0.5  # seconds to fade in or out

@export_file("*.tscn") var next_scene := "res://scenes/main_menu.tscn"

@onready var panes: Array[TextureRect] = [$"Pane 1", $"Pane 2", $"Pane 3", $"Pane 4"]

var current := 0
var fading := true  # ignore clicks while fading


func _ready() -> void:
	$SkipButton.pressed.connect(skip)
	for pane in panes:
		pane.hide()
	show_pane()


func _input(event: InputEvent) -> void:
	if fading:
		return
	var clicked: bool = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	if clicked or event.is_action_pressed("ui_accept"):
		next_pane()


func show_pane() -> void:
	panes[current].modulate.a = 0.0
	panes[current].show()
	await fade_to(1.0)
	fading = false


func next_pane() -> void:
	fading = true
	await fade_to(0.0)
	panes[current].hide()
	current += 1
	if current < panes.size():
		show_pane()
	else:
		get_tree().change_scene_to_file(next_scene)


# Fades the current pane. 1 is fully visible, 0 is invisible.
func fade_to(amount: float) -> void:
	var tween := create_tween()
	tween.tween_property(panes[current], "modulate:a", amount, FADE_TIME)
	await tween.finished


# Goes straight to the menu.
func skip() -> void:
	get_tree().change_scene_to_file(next_scene)
