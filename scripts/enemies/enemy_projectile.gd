class_name EnemyProjectile
extends Node2D
## A shot fired by an enemy. Mack's bolts can destroy it.

const FLOOR_Y: float = 322.0
const DESPAWN_X: float = -260.0

@export var velocity: Vector2 = Vector2.ZERO
@export var fall_acceleration: float = 0.0

@onready var _health: HealthComponent = $HealthComponent
@onready var _hitbox: Hitbox = $Hitbox


func _ready() -> void:
	_health.died.connect(queue_free)
	_hitbox.landed.connect(queue_free)


func _physics_process(delta: float) -> void:
	velocity.y += fall_acceleration * delta
	position += velocity * delta
	if position.y > FLOOR_Y or position.x < DESPAWN_X:
		queue_free()
