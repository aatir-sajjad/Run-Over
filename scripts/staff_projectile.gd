extends Area2D

var projectile_speed := 200.0
var projectile_damage := 20
var projectile_direction := Vector2.RIGHT

var _has_hit := false

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

func _ready() -> void:
	if anim != null and anim.sprite_frames != null and anim.sprite_frames.has_animation("projectile"):
		anim.play("projectile")
	get_tree().create_timer(4.0).timeout.connect(_on_timeout)

func _physics_process(delta: float) -> void:
	if _has_hit:
		return
	global_position += projectile_direction * projectile_speed * delta

func _on_body_entered(body: Node2D) -> void:
	if _has_hit:
		return
	if body is Player:
		_has_hit = true
		if body.shield:
			print("blocked")
		elif body.has_method("player_take_damage"):
			body.player_take_damage(projectile_damage)
		_hit()
	elif body is TileMapLayer or body is StaticBody2D:
		_has_hit = true
		_hit()

func _hit() -> void:
	if collision_shape != null:
		collision_shape.set_deferred("disabled", true)
	if anim.sprite_frames.has_animation("hit"):
		anim.play("hit")
		await anim.animation_finished
	queue_free()

func _on_timeout() -> void:
	if not _has_hit:
		queue_free()

func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	if not _has_hit:
		queue_free()
