extends CharacterBody2D

const SPEED = 80.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var direction := Vector2.ZERO
var time_left := 0.0


func _ready() -> void:
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING


func _physics_process(delta: float) -> void:
	# Pick a new random direction every few seconds.
	time_left -= delta
	if time_left <= 0:
		direction = Vector2.from_angle(randf() * TAU)
		time_left = randf_range(1.0, 3.0)

	velocity = direction * SPEED
	move_and_slide()

	# Hit something? Turn away from it.
	if is_on_wall():
		direction = get_wall_normal().rotated(randf_range(-1.0, 1.0))

	if abs(direction.x) >= abs(direction.y):
		sprite.flip_h = direction.x < 0
		sprite.play("walk_side")
	else:
		sprite.flip_h = false
		sprite.play("walk_down" if direction.y > 0 else "walk_up")


# Called by the hand when it closes on him.
func get_grabbed() -> void:
	set_physics_process(false)
	$CollisionShape2D.set_deferred("disabled", true)
	z_index = 9
	sprite.flip_h = false
	sprite.play("picked_up")
	var Scream = randi_range(1,2)
	if Scream == 1:
		$"../Scream1".pitch_scale = randf_range(0.8, 1.3)
		$"../Scream1".play()
	else:
		$"../Scream2".play()

# Called by the hand once he's off the screen.
func taken_away() -> void:
	queue_free()
