class_name ObstacleBase
extends Node2D
## Shared base for every enemy, obstacle, and hazard.
## Subclasses override _behave() to move and attack.

signal defeated

const DESPAWN_X: float = -260.0
const DESPAWN_Y: float = 520.0
const ATTACK_RANGE_X: float = 620.0
## Enemies cannot be hurt until they are visibly on screen.
const VULNERABLE_X: float = 610.0
const STUN_SECONDS: float = 0.35
const KNOCKBACK_SPEED: float = 40.0
const DEFEAT_VELOCITY: Vector2 = Vector2(110.0, -190.0)
const DEFEAT_FALL: float = 520.0

## False for hazards that shrug off horn bolts (e.g. the spiky drone).
@export var is_destructible: bool = true
@export var walk_speed: float = 58.0

var is_defeated: bool = false

var _stun_left: float = 0.0
var _fall_velocity: Vector2 = DEFEAT_VELOCITY

@onready var _sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var _health: HealthComponent = $HealthComponent
@onready var _hitbox: Hitbox = $Hitbox
@onready var _hurtbox: Hurtbox = $Hurtbox


func _ready() -> void:
	_hurtbox.monitoring = is_destructible
	_health.health_changed.connect(_on_health_changed)
	_health.died.connect(_on_died)


func _physics_process(delta: float) -> void:
	_hurtbox.is_invulnerable = position.x > VULNERABLE_X
	if is_defeated:
		_fall_velocity.y += DEFEAT_FALL * delta
		position += _fall_velocity * delta
	elif _stun_left > 0.0:
		_stun_left -= delta
		position.x += KNOCKBACK_SPEED * delta
	else:
		_behave(delta)
	if position.x < DESPAWN_X or position.y > DESPAWN_Y:
		queue_free()


## Override to add movement and attacks. Not called while stunned or defeated.
func _behave(delta: float) -> void:
	_advance(delta)


func _advance(delta: float) -> void:
	position.x -= walk_speed * delta


func _is_in_attack_range() -> bool:
	return position.x > 0.0 and position.x < ATTACK_RANGE_X


func _play(animation: StringName) -> void:
	if _sprite.sprite_frames.has_animation(animation) and _sprite.animation != animation:
		_sprite.play(animation)


## Adds a shot or effect to the world, next to this enemy.
func _spawn(scene: PackedScene, offset: Vector2) -> Node2D:
	var node: Node2D = scene.instantiate() as Node2D
	node.position = position + offset
	get_parent().add_child.call_deferred(node)
	return node


## Override to cancel an attack that a hit interrupts.
func _on_interrupted() -> void:
	pass


func _on_health_changed(_current: int) -> void:
	_stun_left = STUN_SECONDS
	_on_interrupted()
	_play(&"hit")


func _on_died() -> void:
	is_defeated = true
	_hitbox.set_deferred(&"monitorable", false)
	_hurtbox.set_deferred(&"monitoring", false)
	defeated.emit()
