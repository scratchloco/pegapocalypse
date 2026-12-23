class_name Player
extends CharacterBody2D
## Mack, the Pegacorn.

signal defeated

enum MovementState {
	GROUND_RUN, ## Running along the ground.
	FLYING, ## In the air.
}

const MIN_X: float = 50.0
const MAX_X: float = 590.0
const HURT_SECONDS: float = 1.0
const FLASH_SECONDS: float = 0.1
const SLOW_FACTOR: float = 0.45
const HURT_TINT: Color = Color(1.0, 0.6, 0.6, 0.6)
const SLOW_TINT: Color = Color(0.8, 1.0, 0.45)

@export var tuning: PlayerTuning
@export var projectile_scene: PackedScene

var state: MovementState = MovementState.GROUND_RUN
## Flight energy, from 0 (empty) to 1 (full).
var energy: float = 1.0

var _is_exhausted: bool = false
var _fire_cooldown: float = 0.0
var _hurt_left: float = 0.0
var _slow_left: float = 0.0

@onready var health: HealthComponent = $HealthComponent
@onready var _sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var _hurtbox: Hurtbox = $Hurtbox
@onready var _muzzle: Marker2D = $HornMuzzle
@onready var _muzzle_flash: Sprite2D = $HornMuzzle/MuzzleFlash


func _ready() -> void:
	health.health_changed.connect(_on_health_changed)
	health.died.connect(defeated.emit)


func _physics_process(delta: float) -> void:
	_hurt_left = maxf(_hurt_left - delta, 0.0)
	_slow_left = maxf(_slow_left - delta, 0.0)
	_hurtbox.is_invulnerable = _hurt_left > 0.0
	_move(delta)
	_update_energy(delta)
	_update_fire(delta)
	_update_visuals()


## Slows Mack for a moment. Used by gas.
func apply_slow(seconds: float) -> void:
	_slow_left = maxf(_slow_left, seconds)


func is_slowed() -> bool:
	return _slow_left > 0.0


## Puts Mack back to a fresh start at the given position.
func reset_to(start: Vector2) -> void:
	position = start
	velocity = Vector2.ZERO
	energy = 1.0
	_is_exhausted = false
	_slow_left = 0.0
	_hurt_left = 0.0
	health.restore()


func _move(delta: float) -> void:
	var speed_factor: float = SLOW_FACTOR if is_slowed() else 1.0
	velocity.x = Input.get_axis(&"move_left", &"move_right") * tuning.throttle_speed * speed_factor
	var target: float = tuning.sink_speed
	if _wants_to_climb():
		target = -tuning.climb_speed * speed_factor
	velocity.y = move_toward(velocity.y, target, tuning.vertical_response * delta)
	move_and_slide()
	position.x = clampf(position.x, MIN_X, MAX_X)
	state = MovementState.GROUND_RUN if is_on_floor() else MovementState.FLYING


func _wants_to_climb() -> bool:
	return Input.is_action_pressed(&"fly") and not _is_exhausted


func _update_energy(delta: float) -> void:
	if tuning.unlimited_flight:
		energy = 1.0
		_is_exhausted = false
		return
	if state == MovementState.GROUND_RUN:
		energy = minf(energy + delta / tuning.refill_seconds, 1.0)
		# Let go of the button and touch down before taking off again.
		if _is_exhausted and not Input.is_action_pressed(&"fly"):
			_is_exhausted = false
	elif _wants_to_climb():
		energy = maxf(energy - delta / tuning.flight_seconds, 0.0)
		if energy == 0.0:
			_is_exhausted = true


func _update_fire(delta: float) -> void:
	_fire_cooldown = maxf(_fire_cooldown - delta, 0.0)
	if Input.is_action_pressed(&"fire") and _fire_cooldown == 0.0:
		_fire_cooldown = tuning.fire_interval
		var bolt: Projectile = projectile_scene.instantiate() as Projectile
		bolt.position = get_parent().to_local(_muzzle.global_position)
		get_parent().add_child(bolt)
	_muzzle_flash.visible = _fire_cooldown > tuning.fire_interval - FLASH_SECONDS


func _update_visuals() -> void:
	var animation: String = "run" if state == MovementState.GROUND_RUN else "fly"
	if Input.is_action_pressed(&"fire"):
		animation += "_fire"
	if _sprite.animation != animation:
		var frame: int = _sprite.frame
		var frame_progress: float = _sprite.frame_progress
		_sprite.play(animation)
		_sprite.set_frame_and_progress(frame, frame_progress)
	# Steady tints, not blinking, so nothing flashes.
	_sprite.speed_scale = 0.5 if is_slowed() else 1.0
	if _hurt_left > 0.0:
		_sprite.modulate = HURT_TINT
	elif is_slowed():
		_sprite.modulate = SLOW_TINT
	else:
		_sprite.modulate = Color.WHITE


func _on_health_changed(current: int) -> void:
	if current < health.max_health:
		_hurt_left = HURT_SECONDS
