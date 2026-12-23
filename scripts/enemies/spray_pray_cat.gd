class_name SprayPrayCat
extends ObstacleBase
## "Spray & Pray" Alley Cat: trench-coated stray with a runoff jug.
## Walks, stops as a warning, then sprays gas that briefly slows Mack.

const WALK_SECONDS: float = 1.6
const WARNING_SECONDS: float = 0.4
const SPRAY_SECONDS: float = 1.1

@export var gas_scene: PackedScene

var _time: float = 0.0
var _gas: GasCloud = null

@onready var _muzzle: Marker2D = $Muzzle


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
	elif _time < WALK_SECONDS + WARNING_SECONDS + SPRAY_SECONDS:
		if _gas == null:
			_gas = gas_scene.instantiate() as GasCloud
			_gas.position = _muzzle.position
			add_child(_gas)
	else:
		_stop_spraying()


func _on_interrupted() -> void:
	_stop_spraying()


func _stop_spraying() -> void:
	_time = 0.0
	if _gas != null:
		_gas.queue_free()
		_gas = null
