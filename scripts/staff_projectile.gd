extends Area2D

var projectile_speed := 200
var projectile_damage := 20
var projectile_direction : Vector2 = Vector2.RIGHT

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	position += projectile_direction * projectile_speed * delta



func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		if body.has_method("player_take_damage"):
			body.player_take_damage(projectile_damage)
		queue_free()
	elif body is TileMapLayer:
		queue_free()


func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	queue_free()
