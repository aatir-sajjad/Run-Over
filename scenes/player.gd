extends CharacterBody2D
class_name Player

var SPEED = 200.0
const JUMP_VELOCITY = -300.0
var direction = 0.0
var is_attacking = false

var swinging := false

func _ready() -> void:
	$sword.animation_finished.connect(func(): swinging = false)
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	direction = Input.get_axis("left", "right")
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	move_and_slide()
	animate()
	
	
func animate() -> void:
	var move := "jump" if not is_on_floor() else ("walk" if direction != 0.0 else "idle")
	var shielding := Input.is_action_pressed("shield")

	if Input.is_action_just_released("attack") and not shielding and not swinging:
		swinging = true
		$sword.play("attack")
	if direction != 0.0:
		for s in [$Body, $sword, $shield]:
			s.flip_h = direction < 0.0
	$Body.play(move)
	if not swinging:
		$sword.play(move)
	if shielding:
		if $shield.animation != "shield":
			$shield.play("shield")
			if $shield.frame == 1 and $shield.is_playing():
				SPEED = 100
				$shield.pause()
	elif Input.is_action_just_released("shield"):
		$shield.play(move)
	else:
		$shield.play(move)
