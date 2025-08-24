# This is the player node script
extends CharacterBody2D

# constants
const SPEED : float = 250.0
const JUMP_VELOCITY : float = -400.0

# instance fields
var gravity : float = ProjectSettings.get_setting("physics/2d/default_gravity") # 1000.0
var input : Vector2 # to detect player input
var playback : AnimationNodeStateMachinePlayback # to handle animations

# handles movement
func _physics_process(delta):
	# Add the gravity.
	if not is_on_floor():
		velocity.y += gravity * delta

	# Handle jump.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction = Input.get_axis("left", "right")
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	move_and_slide()
