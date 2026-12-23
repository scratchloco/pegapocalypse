class_name HairballTabby
extends ObstacleBase
## Hairball Mortar Tabby: colander-helmeted alley cat.
## Walks, stops as a warning, then lobs a sludge-ball in an arc.

const WALK_SECONDS: float = 1.3
const WARNING_SECONDS: float = 0.5
const THROW_SECONDS: float = 0.45

@export var sludge_ball_scene: PackedScene

var _time: float = 0.0
var _has_thrown: bool = false

@onready var _muzzle: Marker2D = $Muzzle


# TODO: dry-heave warning pose, and the sizzling puddle on landing.
func _behave(delta: float) -> void:
	if not _is_in_attack_range():
		_play(&"walk")
		_advance(delta)
		return
	_time += delta
	if _time < WALK_SECONDS:
		_play(&"walk")
		_advance(delta)
	elif _time < WALK_SECONDS + WARNING_SECONDS:
		_play(&"idle")
	elif _time < WALK_SECONDS + WARNING_SECONDS + THROW_SECONDS:
		_play(&"throw")
		if not _has_thrown:
			_has_thrown = true
			_spawn(sludge_ball_scene, _muzzle.position)
	else:
		_restart_cycle()


func _on_interrupted() -> void:
	_restart_cycle()


func _restart_cycle() -> void:
	_time = 0.0
	_has_thrown = false
