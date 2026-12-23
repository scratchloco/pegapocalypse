class_name GlowDotMeerkat
extends ObstacleBase
## Glow-Dot Scavenger: gas-masked meerkat on a cracked drone.
## Hovers, holds still with a glowing gun as a warning, then fires a laser bolt.

const HOVER_SECONDS: float = 1.8
const WARNING_SECONDS: float = 0.6
const RECOVER_SECONDS: float = 0.3
const BOB_HEIGHT: float = 14.0
const BOB_SPEED: float = 2.2

@export var laser_scene: PackedScene
@export var mask_scene: PackedScene

var _time: float = 0.0
var _bob_time: float = 0.0
var _has_fired: bool = false
var _base_y: float = 0.0

@onready var _muzzle: Marker2D = $Muzzle


# TODO: call in the dive-bombing chrome kittens.
func _ready() -> void:
	super()
	_base_y = position.y


func _behave(delta: float) -> void:
	if _is_in_attack_range():
		_time += delta
	if _time < HOVER_SECONDS:
		_play(&"hover")
		_advance(delta)
		_bob_time += delta
		position.y = _base_y + sin(_bob_time * BOB_SPEED) * BOB_HEIGHT
	elif _time < HOVER_SECONDS + WARNING_SECONDS:
		_play(&"hover_fire")
	elif _time < HOVER_SECONDS + WARNING_SECONDS + RECOVER_SECONDS:
		if not _has_fired:
			_has_fired = true
			_spawn(laser_scene, _muzzle.position + Vector2(-10.0, 8.0))
	else:
		_time = 0.0
		_has_fired = false


func _on_died() -> void:
	super()
	_spawn(mask_scene, Vector2(-24.0, -2.0))
