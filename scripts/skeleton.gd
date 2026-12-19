extends CharacterBody2D


var speed := 100
var target: Player = null
var direction

func _ready() -> void:
	pass



func _process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
		
	if target != null:
		direction = signf(target.global_position.x - global_position.x)
		velocity.x = direction * speed
	else:
		direction = 0.0
		velocity.x = 0.0
	
	move_and_slide()
	animate()


func _on_area_2d_body_entered(body: Node2D) -> void:
	if body is Player:
		target = body
		


func _on_area_2d_body_exited(body: Node2D) -> void:
	if body == target:
		target = null

func animate() -> void:
	var move := "walk" if direction != 0.0 else "idle"
	
	if direction != 0.0:
		for s in [$skeleton_body, $skeleton_legs, $skeleton_arms]:
			s.flip_h = direction > 0.0
	
	$skeleton_legs.play(move)
	$skeleton_body.play(move)
	$skeleton_arms.play(move)
	
	
