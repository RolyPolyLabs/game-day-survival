extends CharacterBody2D

const SPEED = 50.0

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D


func _ready() -> void:
	# Top-down movement: no floor or gravity.
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	# Slide along the rim instead of stopping (the default is 15 degrees).
	wall_min_slide_angle = deg_to_rad(3.0)


func _physics_process(_delta: float) -> void:
	var direction := Input.get_vector("Move_Left", "Move_Right", "Move_Up", "Move_Down")
	velocity = direction * SPEED
	update_animation(direction)
	move_and_slide()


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


# Called by the hand once the player is off the screen: start over.
func taken_away() -> void:
	get_tree().reload_current_scene()
