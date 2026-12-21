extends CharacterBody2D


var speed := 100
var target: Player = null
var ranged_area: bool = false
var melee_area: bool = false
var seen: bool = false
var direction: float = 0.0
var skeleton_anim := ""
@onready var detection_area := $DetectionArea/CollisionShape2D
var health := 200

func _ready() -> void:
	pass



func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
		
	if target != null:
		direction = signf(target.global_position.x - global_position.x)
		if ranged_area or melee_area:
			velocity.x = 0.0
		else:
			velocity.x = direction * speed
	else:
		direction = 0.0
		velocity.x = 0.0
	
	move_and_slide()
	got_seen()
	animate()


func _on_area_2d_body_entered(body: Node2D) -> void:
	if body is Player:
		seen = true
		target = body
		

func got_seen() -> void:
	if target != null and seen:
		detection_area.scale = Vector2(2.0, 2.0)
	else:
		detection_area.scale = Vector2.ONE 
		

func _on_area_2d_body_exited(body: Node2D) -> void:
	if body == target:
		target = null

func get_state() -> String:
	if skeleton_anim != "":
		return skeleton_anim
	if melee_area:
		return "attack1"
	if ranged_area:
		return "attack"
	if target != null:
		return "walk"
	return "idle"

func animate() -> void:
	var state := get_state()
	var skeleton_anim := "walk" i state == "chase" else ("idle" if state in ["idle", "melee", "ranged"] else state)
	
	
	if direction != 0.0:
		for s in [$skeleton_body, $skeleton_legs, $skeleton_arms]:
			s.flip_h = direction > 0.0
	
	$skeleton_legs.play(skeleton_anim)
	$skeleton_body.play(skeleton_anim)
	$skeleton_arms.play(skeleton_anim)
	
	

	

func _on_ranged_area_body_entered(body: Node2D) -> void:
	if body is Player:
		ranged_area = true


func _on_ranged_area_body_exited(body: Node2D) -> void:
	if body is Player:
		ranged_area = false


func _on_melee_area_body_entered(body: Node2D) -> void:
	if body is Player:
		melee_area = true



func _on_melee_area_body_exited(body: Node2D) -> void:
	if body is Player:
		melee_area = false

func take_damage(amount: int):
	health -= amount
	$AnimationPlayer.play("hurt")
	if health <= 0:
		die()
func die():
	queue_free()
