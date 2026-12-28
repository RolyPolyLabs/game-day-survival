extends Node2D

# Set these on each hand in the Inspector.
@export var from_left := false
@export var start_delay := 0.0  # seconds to wait before its first attack

# Change these to make the hand easier or harder to dodge.
const PAUSE_TIME = .4       # seconds between attacks
const WARNING_TIME = 3.0     # seconds the red circle shows before the swing
const SWING_TIME = 0.2       # seconds the arm takes to swing down
const TARGET_SIZE = Vector2(200, 90) # how big the target, red cover and grab area are
const RED_COLOR = Color(1, 0, 0, 0.4) # the last number is how see-through the red is
const WOBBLE_TIME = 0.2      # seconds each target drawing shows

# Where the circle can appear, so it always stays inside the bowl.
const BOWL_CENTER = Vector2(574.5, 288)
const SPOT_RANGE = Vector2(230, 134)

const RIGHT_ARM = Vector2(940, -225)       # from the palm to the far end of the arm
const RIGHT_RAISED_ANGLE = 70.0            # degrees the arm is lifted, above the screen
const RIGHT_HOLD_OFFSET = Vector2(-30, 80) # where a grabbed cracker hangs from the fist

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var circle := Node2D.new()        # holds the two parts below
var target_art := Sprite2D.new()
var red_cover := Sprite2D.new()
var arm := RIGHT_ARM
var raised_angle := RIGHT_RAISED_ANGLE
var hold_offset := RIGHT_HOLD_OFFSET
var shoulder := Vector2.ZERO
var held: Array[Node2D] = []


func _ready() -> void:
	z_index = 10
	sprite.hide()

	# The left hand is a mirror image of the right one.
	if from_left:
		sprite.flip_h = true
		sprite.position.x *= -1
		arm.x *= -1
		hold_offset.x *= -1
		raised_angle *= -1

	circle.top_level = true
	circle.hide()
	add_child(circle)

	# The target drawing sits on the bowl, under the crackers.
	target_art.texture = preload("res://Art/target.png")
	target_art.hframes = 2
	target_art.scale = TARGET_SIZE / target_art.get_rect().size
	target_art.z_as_relative = false
	target_art.z_index = -1
	circle.add_child(target_art)

	# The red cover has the same shape as the target, but goes over everything.
	red_cover.texture = preload("res://Art/target_fill.png")
	red_cover.hframes = 2
	red_cover.scale = target_art.scale
	red_cover.modulate = RED_COLOR
	red_cover.z_as_relative = false
	red_cover.z_index = 20
	circle.add_child(red_cover)

	if start_delay > 0.0:
		await get_tree().create_timer(start_delay, false).timeout

	while is_inside_tree():
		await get_tree().create_timer(PAUSE_TIME, false).timeout
		await attack(random_spot())


func _process(_delta: float) -> void:
	# Flip between the two target drawings.
	target_art.frame = int(Time.get_ticks_msec() / (WOBBLE_TIME * 1000.0)) % 2
	red_cover.frame = target_art.frame


func attack(target: Vector2) -> void:
	# 1. Warn: the circle gets stronger as time runs out.
	circle.global_position = target
	circle.modulate.a = 0.4
	circle.show()
	var warning := create_tween()
	warning.tween_property(circle, "modulate:a", 1.0, WARNING_TIME)
	await warning.finished

	# 2. Swing down from the top with an open hand.
	sprite.animation = "Hand_%d" % randi_range(1, 6)
	sprite.frame = 0
	shoulder = target + arm
	set_arm_angle(raised_angle)
	sprite.show()
	await swing(raised_angle, 0.0, SWING_TIME)

	# 3. Close the hand on everyone touching the circle.
	sprite.frame = 1
	grab_everyone(target)
	circle.hide()
	$"../Grab".play()
	await get_tree().create_timer(0.2, false).timeout

	# 4. Swing back up and carry them away.
	await swing(0.0, raised_angle, 0.5)
	sprite.hide()
	var taken := held.duplicate()
	held.clear()
	for body in taken:
		body.taken_away()


func swing(from: float, to: float, time: float) -> void:
	var tween := create_tween()
	tween.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.tween_method(set_arm_angle, from, to, time).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await tween.finished


func set_arm_angle(degrees: float) -> void:
	# Turn the arm around its far end, like a shoulder.
	rotation_degrees = degrees
	global_position = shoulder - arm.rotated(rotation)
	move_held()


func move_held() -> void:
	for i in held.size():
		var spacing := Vector2(45 if from_left else -45, -15)
		var spot := hold_offset + spacing * i
		held[i].global_position = global_position + spot.rotated(rotation)
		held[i].rotation = rotation


func grab_everyone(target: Vector2) -> void:
	# An oval the same size as the target.
	var points := PackedVector2Array()
	for i in 24:
		points.append(Vector2.from_angle(TAU * i / 24) * TARGET_SIZE / 2.0)
	var shape := ConvexPolygonShape2D.new()
	shape.points = points
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = shape
	query.transform = Transform2D(0.0, target)

	for hit in get_world_2d().direct_space_state.intersect_shape(query):
		var body: Node2D = hit.collider
		# Only the player and bots have get_grabbed(), so the bowl is skipped.
		# Anyone the other hand already caught has stopped moving, so skip them too.
		if body.has_method("get_grabbed") and body.is_physics_processing():
			body.get_grabbed()
			held.append(body)
	move_held()


func random_spot() -> Vector2:
	var spot := Vector2.from_angle(randf() * TAU) * sqrt(randf())
	return BOWL_CENTER + spot * SPOT_RANGE
