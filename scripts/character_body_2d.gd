extends CharacterBody2D

const SPEED = 50.0
const TWO_PLAYER_SPEED = 150.0
var push := Vector2.ZERO
var shove_wait := 0.0

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@export var controls := ""
@export var can_shove := false  # on in ShoveVS, off everywhere else

var speed := SPEED


func _ready() -> void:
	# Top-down movement: no floor or gravity.
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	# Slide along the rim instead of stopping (the default is 15 degrees).
	wall_min_slide_angle = deg_to_rad(3.0)
	# Only the normal game's player is in the "player" group.
	if not is_in_group("player"):
		speed = TWO_PLAYER_SPEED


func _physics_process(delta: float) -> void:
	var direction := Input.get_vector(controls + "Move_Left", controls + "Move_Right", controls + "Move_Up", controls + "Move_Down")
	velocity = direction * speed + push
	push = push.move_toward(Vector2.ZERO, 600 * delta)
	update_animation(direction)
	move_and_slide()
	shove_wait -= delta
	if can_shove and shove_wait <= 0 and Input.is_action_just_pressed(controls + "Shove"):
		super_shove()
	# Shove anyone you walk into.
	if can_shove and direction != Vector2.ZERO:
		for i in get_slide_collision_count():
			var other := get_slide_collision(i).get_collider()
			if other.has_method("get_pushed"):
				other.get_pushed(global_position.direction_to(other.global_position))

func update_animation(direction: Vector2) -> void:
	if direction == Vector2.ZERO:
		# Stops on the first frame of the last direction walked.
		animated_sprite_2d.stop()
	elif abs(direction.x) >= abs(direction.y):
		# Sideways, and also used for diagonals.
		animated_sprite_2d.flip_h = direction.x < 0
		animated_sprite_2d.play("default")
	else:
		animated_sprite_2d.flip_h = false
		animated_sprite_2d.play("walk_down" if direction.y > 0 else "walk_up")


# Called by the hand when it closes on the player.
func get_grabbed() -> void:
	set_physics_process(false)
	$CollisionShape2D.set_deferred("disabled", true)
	z_index = 9
	animated_sprite_2d.flip_h = false
	animated_sprite_2d.play("walk_down", 2.0)  # legs kicking


# Called by the hand once the player is off the screen.
func taken_away() -> void:
	if is_in_group("player"):
		# Normal game: show the lose screen.
		get_tree().get_first_node_in_group("lose_screen").lose()
	else:
		# Two player: just remove this one. The win screen does the rest.
		queue_free()
func super_shove() -> void:
	shove_wait = 3.0
	var players := get_tree().get_nodes_in_group("player1") + get_tree().get_nodes_in_group("player2")
	for other in players:
		if other != self and global_position.distance_to(other.global_position) < 110:
			other.get_pushed(global_position.direction_to(other.global_position), 700.0)


func get_pushed(way: Vector2, power := 250.0) -> void:
	if power > push.length():
		push = way * power
