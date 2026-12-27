extends CanvasLayer

# The winning cutscene: SLAM, the bowl goes flying, it smashes on the
# kitchen floor, and the winner climbs out and walks away.
# Click, or press Enter, Space or Escape, to skip it.

signal finished

# Drop sounds in here from the Inspector if you have some.
@export var slam_sound: AudioStream
@export var crash_sound: AudioStream

const FIST_SPOT = Vector2(925, 300)    # where the fist hits the bowl
const ARM = Vector2(940, -225)         # from the palm to the far end of the arm
const RAISED_ANGLE = 70.0

const CRASH_X = 400.0
const FLOOR_Y = 560.0                  # where the winner's feet go
const WINNER_SIZE = 0.4
const WALK_SPEED = 144.0

const PIECE_SIZE = 0.6
const COVER_PIECE = 4                  # the piece the winner is hiding behind
# For each piece: where it is in bowl_pieces.png, and its spot in the whole bowl.
const PIECES = [
	[Rect2(0, 0, 349, 301), Vector2(-198, -150)],
	[Rect2(353, 0, 300, 305), Vector2(56, -152)],
	[Rect2(657, 0, 429, 318), Vector2(189, -108)],
	[Rect2(0, 322, 417, 272), Vector2(184, 130)],
	[Rect2(421, 322, 387, 304), Vector2(41, 152)],
	[Rect2(0, 630, 362, 298), Vector2(-204, 148)],
	[Rect2(366, 630, 380, 234), Vector2(-214, -22)],
]
# Where each piece ends up on the floor, and how far it's turned (in degrees).
const LANDINGS = [
	[Vector2(170, 555), -35.0],
	[Vector2(285, 592), 160.0],
	[Vector2(590, 592), 25.0],
	[Vector2(690, 535), -160.0],
	[Vector2(400, 515), 0.0],
	[Vector2(265, 495), 12.0],
	[Vector2(545, 490), 200.0],
]

var table := Node2D.new()
var kitchen := Node2D.new()
var bowl: Sprite2D
var falling_bowl: Sprite2D
var hand: Sprite2D
var winner := AnimatedSprite2D.new()
var pieces: Array[Sprite2D] = []
var sound := AudioStreamPlayer.new()
var is_done := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS  # the game is paused behind us
	add_child(table)
	add_child(kitchen)
	add_child(sound)
	build_table()
	build_kitchen()
	kitchen.hide()

	await slam()
	await crash()
	await climb_out()
	await walk_away()


func _input(event: InputEvent) -> void:
	# Movement keys don't skip, because the player is probably still holding one.
	var clicked := event is InputEventMouseButton and event.is_pressed()
	if clicked or event.is_action_pressed("ui_accept") or event.is_action_pressed("ui_cancel"):
		done()


func done() -> void:
	if not is_done:
		is_done = true
		finished.emit()


# ---------- Setting up ----------

func build_table() -> void:
	# Slightly too big, so the edges don't show when the screen shakes.
	add_picture(table, preload("res://Art/table_top.png"), Vector2(576, 324), 0.53)
	bowl = add_picture(table, preload("res://Art/bowl_loose.png"), Vector2(576, 320.5), 0.5)

	# Copy the real player, so he looks the same and starts in the same spot.
	var player := get_tree().get_first_node_in_group("player")
	var player_sprite: AnimatedSprite2D = player.get_node("AnimatedSprite2D")
	winner.sprite_frames = player_sprite.sprite_frames
	winner.modulate = player_sprite.modulate
	winner.scale = player_sprite.global_scale.abs()
	winner.position = player.global_position
	winner.animation = "walk_down"
	table.add_child(winner)

	var fist := AtlasTexture.new()
	fist.atlas = preload("res://Art/Hands.png")
	fist.region = Rect2(2048, 896 * randi_range(0, 5), 2048, 896)
	hand = add_picture(table, fist, Vector2.ZERO, 0.5)
	hand.offset = Vector2(854, -201)  # puts the fist at the hand's position
	set_arm_angle(RAISED_ANGLE)


func build_kitchen() -> void:
	add_picture(kitchen, preload("res://Art/kitchen_floor.png"), Vector2(576, 324), 0.53)
	for info in PIECES:
		var texture := AtlasTexture.new()
		texture.atlas = preload("res://Art/bowl_pieces.png")
		texture.region = info[0]
		var piece := add_picture(kitchen, texture, Vector2.ZERO, PIECE_SIZE)
		piece.hide()
		pieces.append(piece)
	falling_bowl = add_picture(kitchen, preload("res://Art/bowl_loose.png"), Vector2(CRASH_X, -300), PIECE_SIZE / 2.0)


func add_picture(parent: Node, texture: Texture2D, spot: Vector2, size: float) -> Sprite2D:
	var picture := Sprite2D.new()
	picture.texture = texture
	picture.position = spot
	picture.scale = Vector2.ONE * size
	parent.add_child(picture)
	return picture


# ---------- The scenes ----------

func slam() -> void:
	await wait(0.5)
	var swing := create_tween()
	swing.tween_method(set_arm_angle, RAISED_ANGLE, 0.0, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await swing.finished

	play_sound(slam_sound)
	burst(table, FIST_SPOT, 0.8)
	shake(table, 16.0)
	table.move_child(hand, -1)

	# The bowl flips up and away...
	var fly := create_tween().set_parallel()
	fly.tween_property(bowl, "position", Vector2(-500, -520), 0.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	fly.tween_property(bowl, "rotation", TAU * 1.1, 0.8)
	# ...and he goes with it, legs kicking.
	winner.play("walk_down", 2.5)
	fly.tween_property(winner, "position", Vector2(-300, -420), 0.75).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	fly.tween_property(winner, "rotation", -TAU * 2.0, 0.75)
	await fly.finished
	await wait(0.2)


func crash() -> void:
	table.hide()
	kitchen.show()
	await wait(0.25)

	falling_bowl.rotation = -2.8
	var fall := create_tween().set_parallel()
	fall.tween_property(falling_bowl, "position:y", FLOOR_Y - 130.0, 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	fall.tween_property(falling_bowl, "rotation", 0.0, 0.4)
	await fall.finished

	play_sound(crash_sound)
	falling_bowl.hide()
	shake(kitchen, 22.0)
	for i in pieces.size():
		var start: Vector2 = Vector2(CRASH_X, FLOOR_Y - 130.0) + PIECES[i][1] * PIECE_SIZE
		pieces[i].show()
		toss(pieces[i], start, LANDINGS[i][0], deg_to_rad(LANDINGS[i][1]), 90.0, 0.5)
	burst(kitchen, Vector2(CRASH_X, FLOOR_Y - 60.0), 1.0)
	# Dust clouds: how far left or right, how far up or down, and how big.
	for cloud in [[-230.0, -15.0, 0.55], [-105.0, 28.0, 0.75], [15.0, -25.0, 0.6], [125.0, 32.0, 0.8], [240.0, -5.0, 0.5]]:
		var spot := Vector2(CRASH_X + cloud[0] * 0.5, FLOOR_Y - 20.0 + cloud[1])
		puff(spot, Vector2(cloud[0] * 0.7, -50.0), cloud[2])
	await wait(1.3)


func climb_out() -> void:
	# The last piece wobbles...
	var cover := pieces[COVER_PIECE]
	var wobble := create_tween()
	for angle in [0.12, -0.12, 0.0]:
		wobble.tween_property(cover, "rotation", angle, 0.08)
	wobble.tween_interval(0.25)
	for angle in [0.18, -0.18, 0.18, 0.0]:
		wobble.tween_property(cover, "rotation", angle, 0.07)
	await wobble.finished

	# ...and gets knocked away as he pops up.
	var standing := Vector2(CRASH_X, FLOOR_Y - 222.0 * WINNER_SIZE)
	winner.reparent(kitchen, false)
	winner.scale = Vector2.ONE * WINNER_SIZE
	winner.rotation = 0.0
	winner.position = standing
	winner.stop()
	# Only the pieces closest to us stay in front of him.
	for piece in [pieces[1], pieces[2], cover]:
		kitchen.move_child(piece, -1)
	toss(cover, cover.position, Vector2(60, 600), -TAU * 0.6, 160.0, 0.5)

	var hop := create_tween()
	hop.tween_property(winner, "position:y", standing.y - 70.0, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	hop.tween_property(winner, "position:y", standing.y, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	hop.tween_interval(0.3)
	# Shake off the dust.
	for angle in [0.12, -0.12, 0.12, -0.12, 0.0]:
		hop.tween_property(winner, "rotation", angle, 0.06)
	hop.tween_interval(0.25)
	await hop.finished


func walk_away() -> void:
	# Speed the steps up to match how fast he moves, so his feet don't slide.
	var steps_per_second := WALK_SPEED / (10.0 * WINNER_SIZE)
	winner.flip_h = false
	winner.play("default", steps_per_second / winner.sprite_frames.get_animation_speed("default"))

	# The win screen comes up once he's past the buttons, and he keeps walking.
	await walk_to(780.0)
	done()
	await walk_to(1300.0)


# ---------- Helpers ----------

func wait(time: float) -> void:
	await get_tree().create_timer(time).timeout


func walk_to(x: float) -> void:
	var walk := create_tween()
	walk.tween_property(winner, "position:x", x, (x - winner.position.x) / WALK_SPEED)
	await walk.finished


func set_arm_angle(degrees: float) -> void:
	# Turn the arm around its far end, like a shoulder.
	hand.rotation_degrees = degrees
	hand.position = FIST_SPOT + ARM - ARM.rotated(hand.rotation)


func toss(piece: Node2D, from: Vector2, to: Vector2, turn: float, height: float, time: float) -> void:
	var arc := func(progress: float) -> void:
		piece.position = from.lerp(to, progress) + Vector2.UP * sin(progress * PI) * height
		piece.rotation = turn * progress
	arc.call(0.0)
	create_tween().tween_method(arc, 0.0, 1.0, time)


func shake(node: Node2D, strength: float) -> void:
	var tween := create_tween()
	for i in 8:
		var offset := Vector2.from_angle(randf() * TAU) * strength * (1.0 - i / 8.0)
		tween.tween_property(node, "position", offset, 0.04)
	tween.tween_property(node, "position", Vector2.ZERO, 0.04)


func burst(parent: Node, spot: Vector2, size: float) -> void:
	var star := add_picture(parent, preload("res://Art/impact_burst.png"), spot, size * 0.4)
	var tween := create_tween()
	tween.tween_property(star, "scale", Vector2.ONE * size, 0.08)
	tween.tween_interval(0.08)
	tween.tween_property(star, "modulate:a", 0.0, 0.12)
	tween.tween_callback(star.queue_free)


func puff(spot: Vector2, drift: Vector2, size: float) -> void:
	var cloud := add_picture(kitchen, preload("res://Art/dust_puff.png"), spot, 0.2)
	var tween := create_tween().set_parallel()
	tween.tween_property(cloud, "position", spot + drift, 0.9).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(cloud, "scale", Vector2.ONE * size, 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(cloud, "modulate:a", 0.0, 0.45).set_delay(0.45)
	tween.chain().tween_callback(cloud.queue_free)


func play_sound(stream: AudioStream) -> void:
	if stream:
		sound.stream = stream
		sound.play()
