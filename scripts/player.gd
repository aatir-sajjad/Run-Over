extends CharacterBody2D
class_name Player

@onready var sword_hitbox := $swordhitbox
@onready var sword_shape := $swordhitbox/CollisionShape2D


const speed := 200.0
const shield_speed := 100.0
const JUMP_VELOCITY := -300.0
var direction := 0.0
var is_attacking := false
var swinging := false
var shield := false
const SwordDamage := 25
var facing_left := false
var player_health := 200
var player_is_dead := false

func _ready() -> void:
	sword_shape.disabled = true
	$sword.animation_finished.connect(func(): 
		swinging = false
		sword_shape.set_deferred("disabled", true)
		)
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN

func _physics_process(delta: float) -> void:

	if player_is_dead:
		return
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_pressed("jump"):
		$jump_buffer.start()
		if !$jump_buffer.is_stopped() and is_on_floor():
			velocity.y = JUMP_VELOCITY
		
	shield = Input.is_action_pressed("shield")
	var current_speed := shield_speed if shield else speed
	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	direction = Input.get_axis("left", "right")
	if direction:
		velocity.x = direction * current_speed
	else:
		velocity.x = move_toward(velocity.x, 0, current_speed)

	move_and_slide()
	animate()
	
	
func animate() -> void:
	var move := "jump" if not is_on_floor() else ("walk" if direction != 0.0 else "idle")
	var shielding := Input.is_action_pressed("shield")
	if Input.is_action_just_released("attack") and not shielding and not swinging:
		swinging = true
		sword_shape.set_deferred("disabled", false)
		$sword.play("attack")
	if direction != 0.0:
		for s in [$Body, $sword, $shield]:
			s.flip_h = direction < 0.0
		facing_left = direction < 0.0
		$swordhitbox.scale.x = -1.0 if facing_left else 1.0
	$Body.play(move)
	if not swinging:
		$sword.play(move)
	if shielding:
		if $shield.animation != "shield":
			$shield.play("shield")
			if $shield.frame == 1 and $shield.is_playing():
				shield = true
				$shield.pause()
	elif Input.is_action_just_released("shield"):
		shield = false
		$shield.play(move)
	else:
		$shield.play(move)

func _on_swordhitbox_body_entered(body: Node2D) -> void:
	if body.has_method("take_damage"):
		body.take_damage(SwordDamage)

func player_take_damage(damage):
	if player_is_dead:
		return
	player_health -= damage
	$AnimationPlayer.play("hurt")
	if player_health <= 0:
		player_die()

func player_die():
	if player_is_dead:
		return
	
	player_is_dead = true
	velocity = Vector2.ZERO
	$CollisionShape2D.set_deferred("disabled", true)
	sword_shape.set_deferred("disabled", true)
	
	var dead_cam = Camera2D.new()
	get_parent().add_child(dead_cam)
	if has_node("Camera2D"):
		dead_cam.global_position = $Camera2D.global_position
		dead_cam.zoom = $Camera2D.zoom
	else:
		dead_cam.global_position = global_position
	dead_cam.make_current()
	
	$Body.play("die")
	$sword.play("die")
	$shield.play("die")
	await $Body.animation_finished
	queue_free()
