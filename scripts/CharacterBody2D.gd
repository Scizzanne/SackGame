extends CharacterBody2D

# constants
const SPEED : float = 300.0
const FALL_GRAVITY_MULTIPLIER : float = 2.5
const SLIDE_SPEED : float = 900.0
const SLIDE_DURATION : float = 0.2  # seconds

# instance fields
@export var gravity : float = ProjectSettings.get_setting("physics/2d/default_gravity") # 1000.0
@export var JUMP_VELOCITY : float = -550.0
var input : Vector2 = Vector2.ZERO # to detect player input
var playback : AnimationNodeStateMachinePlayback # to handle animations

# slide state
var is_sliding : bool = false
var slide_timer : float = 0.0
var slide_direction : int = 0  # -1 for left, +1 for right

func _physics_process(delta):
	# handle sliding if active
	if is_sliding:
		slide_timer -= delta
		velocity.x = slide_direction * SLIDE_SPEED
		# keep player "grounded-like" during slide
		if not is_on_floor():
			is_sliding = false
		if slide_timer <= 0:
			is_sliding = false
		move_and_slide()
		return

	# Add the gravity
	if not is_on_floor():
		var current_gravity : float = gravity
		if velocity.y > 0: # if falling
			current_gravity *= FALL_GRAVITY_MULTIPLIER
		velocity.y += current_gravity * delta

	# Handle jump
	if Input.is_action_just_pressed("jump") and is_on_floor():
		# Check for slide input: down + direction
		if Input.is_action_pressed("down"):
			var dir = Input.get_axis("left", "right")
			if dir != 0:
				start_slide(dir)
				move_and_slide()
				return
		# Otherwise, normal jump
		velocity.y = JUMP_VELOCITY
	if Input.is_action_just_released("jump") and velocity.y < 0:
		velocity.y *= 0.25 # reduce upward velocity for shorter jump

	# Get the input direction and handle the movement/deceleration
	var direction = Input.get_axis("left", "right")
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	move_and_slide()

func start_slide(dir: float) -> void:
	is_sliding = true
	slide_timer = SLIDE_DURATION
	slide_direction = sign(dir)
	velocity.y = 0  # ensure flat slide
