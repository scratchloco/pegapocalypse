class_name LoosePiece
extends Sprite2D
## A sprite that drifts or falls, then removes itself. Used for sparks and debris.

@export var velocity: Vector2 = Vector2.ZERO
@export var fall_acceleration: float = 0.0
@export var lifetime: float = 1.0


func _physics_process(delta: float) -> void:
	velocity.y += fall_acceleration * delta
	position += velocity * delta
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()
