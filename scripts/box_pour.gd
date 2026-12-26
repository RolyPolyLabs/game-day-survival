extends Node2D

# A hand shakes everyone out of the box during the countdown.
# Keep the whole thing under 3 seconds so it's done by "GO!".
const ENTER_TIME = 0.4   # seconds for the box to come in (and to leave)
const SHAKES = 5         # how many shakes
const SHAKE_DOWN = 0.1   # seconds for each downward shake
const SHAKE_UP = 0.25    # seconds to pull back up
const FLY_TIME = 0.5     # seconds each cracker is in the air

const BOX_POSITION = Vector2(850, 125)
const BOX_ANGLE = -145.0  # tipped over so the top points into the bowl
const BOX_SIZE = 0.46
const OFF_SCREEN = Vector2(400, -450)  # where the box comes from
const GRIP = Vector2(115, 25)          # where the fist holds the box: its right edge

var crackers: Array[Node2D] = []
var landing_spots := {}
# The direction the top of the box is pointing.
var pour_direction := Vector2.UP.rotated(deg_to_rad(BOX_ANGLE))


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS  # keep moving while the game is paused
	z_index = 35
	add_box_and_hand()

	# Everyone lands wherever they were placed in the main scene.
	for node in get_parent().get_children():
		if node.has_method("get_grabbed"):
			crackers.append(node)
			landing_spots[node] = node.global_position
			node.hide()
	crackers.shuffle()

	pour()


func add_box_and_hand() -> void:
	var box := Sprite2D.new()
	box.texture = preload("res://Art/cheez_box.png")
	box.scale = Vector2.ONE * BOX_SIZE
	box.rotation_degrees = BOX_ANGLE
	add_child(box)

	# A closed hand in a random skin tone, from the same sheet as the others.
	var closed_hand := AtlasTexture.new()
	closed_hand.atlas = preload("res://Art/Hands.png")
	closed_hand.region = Rect2(2048, 896 * randi_range(0, 5), 2048, 896)
	var hand := Sprite2D.new()
	hand.texture = closed_hand
	hand.scale = Vector2(0.5, 0.5)
	hand.position = GRIP + Vector2(427, -100.5)
	add_child(hand)


func pour() -> void:
	position = BOX_POSITION + OFF_SCREEN
	await move_to(BOX_POSITION, ENTER_TIME)

	for i in SHAKES:
		await move_to(BOX_POSITION + pour_direction * 45, SHAKE_DOWN)
		# Split whoever is left evenly between the shakes that are left.
		var amount := ceili(float(crackers.size()) / (SHAKES - i))
		for n in amount:
			toss(crackers.pop_back())
		await move_to(BOX_POSITION, SHAKE_UP)

	await move_to(BOX_POSITION + OFF_SCREEN, ENTER_TIME)
	hide()


func move_to(spot: Vector2, time: float) -> void:
	var tween := create_tween()
	tween.tween_property(self, "position", spot, time).set_trans(Tween.TRANS_SINE)
	await tween.finished


func toss(cracker: Node2D) -> void:
	# Start hidden behind the top of the box, with a little randomness.
	var start := global_position + pour_direction * 105
	start += pour_direction.orthogonal() * randf_range(-35, 35)
	var spin := TAU if randf() < 0.5 else -TAU

	cracker.z_index = 25  # over the bowl, under the box and the numbers
	fly(0.0, cracker, start, spin)
	cracker.show()

	var sprite: AnimatedSprite2D = cracker.get_node("AnimatedSprite2D")
	sprite.process_mode = Node.PROCESS_MODE_ALWAYS
	sprite.play("picked_up" if sprite.sprite_frames.has_animation("picked_up") else "walk_down")

	var tween := create_tween()
	tween.tween_method(fly.bind(cracker, start, spin), 0.0, 1.0, FLY_TIME)
	tween.tween_callback(land.bind(cracker))


func fly(progress: float, cracker: Node2D, start: Vector2, spin: float) -> void:
	# Move in an arc from the box to the landing spot, spinning once.
	var spot := start.lerp(landing_spots[cracker], progress)
	spot.y -= sin(progress * PI) * 50.0
	cracker.global_position = spot
	cracker.rotation = spin * (1.0 - progress)


func land(cracker: Node2D) -> void:
	cracker.global_position = landing_spots[cracker]
	cracker.rotation = 0.0
	cracker.z_index = 0

	var sprite: AnimatedSprite2D = cracker.get_node("AnimatedSprite2D")
	sprite.process_mode = Node.PROCESS_MODE_INHERIT
	sprite.animation = "walk_down"
	sprite.stop()
