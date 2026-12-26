extends Node

# Change these to make the game ramp up faster or slower.
const NEW_HAND_TIME = 10.0  # seconds before each new hand joins in
const MAX_HANDS = 12         # most hands at once, counting the first two

const HAND = preload("res://scenes/Hand.tscn")

var hand_count := 2  # the two already in the scene
var next_from_left := false


func _ready() -> void:
	while hand_count < MAX_HANDS:
		await get_tree().create_timer(NEW_HAND_TIME, false).timeout
		add_hand()


func add_hand() -> void:
	var hand := HAND.instantiate()
	hand.from_left = next_from_left
	hand.start_delay = randf_range(0.0, 2.0)  # so they don't all strike together
	get_parent().add_child(hand)

	next_from_left = not next_from_left  # take turns between sides
	hand_count += 1
