extends CharacterBody2D

@onready var staff_hitbox := $staff_hitbox
@onready var staff_shape := $staff_hitbox/CollisionShape2D
@onready var detection_area := $DetectionArea/CollisionShape2D
@onready var staff_projectile : Area2D = $"../staff_projectile"

var speed := 100
var target: Player = null
var ranged_area: bool = false
var melee_area: bool = false
var seen: bool = false
var direction: float = 0.0
var skeleton_anim := ""
var health := 100
var is_dead := false
var staff_damage := 20
var can_attack := true

func _ready() -> void:
	staff_shape.set_deferred("disabled", true)
	staff_hitbox.monitoring = false

func _physics_process(delta: float) -> void:
	if is_dead:
		return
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
	if (ranged_area or melee_area) and can_attack:
		attack_with_staff()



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
	var anim_name := "walk" if state == "chase" else ("idle" if state in ["idle", "melee", "ranged"] else state)
	
	
	if direction != 0.0:
		for s in [$skeleton_body, $skeleton_legs, $skeleton_arms]:
			s.flip_h = direction > 0.0
		staff_hitbox.scale.x = 1.0 if direction < 0.0 else -1.0
	
	$skeleton_legs.play(anim_name)
	$skeleton_body.play(anim_name)
	$skeleton_arms.play(anim_name)
	
	

	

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

func attack_with_staff():
	can_attack = false
	staff_hitbox.monitoring = true
	staff_shape.set_deferred("disabled", false)
	$skeleton_arms.play("attack1" if melee_area else "attack")
	await get_tree().create_timer(0.25).timeout
	if is_dead:
		return
	for body in staff_hitbox.get_overlapping_bodies():
		if body is Player:
			body.player_take_damage(staff_damage)
			break
	staff_shape.set_deferred("disabled", true)
	staff_hitbox.monitoring = false
	await get_tree().create_timer(0.75).timeout
	if is_dead:
		return
	can_attack = true


func take_damage(amount: int):
	if is_dead:
		return
	health -= amount
	$AnimationPlayer.play("hurt")
	if health <= 0:
		die()
func die():
	if is_dead:
		return
	
	is_dead = true
	velocity = Vector2.ZERO
	velocity.y = 0.0
	$CollisionShape2D.set_deferred("disabled", true)
	staff_shape.set_deferred("disabled", true)
	staff_hitbox.set_deferred("monitoring", false)
	
	$skeleton_legs.play("die")
	$skeleton_body.play("die")
	$skeleton_arms.play("die")
	await $skeleton_body.animation_finished
	queue_free()
