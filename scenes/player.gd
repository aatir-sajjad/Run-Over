extends CharacterBody2D


const SPEED = 200.0
const JUMP_VELOCITY = -300.0
var direction = 0.0
var is_attacking = false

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
	var flip: bool = direction < 0.0
	var anim := "idle"
	if not is_on_floor():
		anim = "jump"
	elif direction != 0.0:
		anim = "walk"

	for sprite in [$Body, $sword, $shield]:
		if direction != 0.0:
			sprite.flip_h = flip
		if sprite is AnimatedSprite2D:
			if sprite == $sword and Input.is_action_pressed("attack"):
				sprite.play("attack")
			elif sprite == $shield and Input.is_action_pressed("shield"):
				sprite.play("shield")
			else:
				sprite.play(anim)
