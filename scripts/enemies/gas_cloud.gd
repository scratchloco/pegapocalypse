class_name GasCloud
extends Area2D
## Slows Mack while he is inside it. Does no damage, and bolts pass through.

const SLOW_SECONDS: float = 1.0
const PUFF_SECONDS: float = 0.2

@onready var _small: Sprite2D = $Small
@onready var _large: Sprite2D = $Large

var _age: float = 0.0


func _physics_process(delta: float) -> void:
	_age += delta
	_small.visible = _age < PUFF_SECONDS
	_large.visible = not _small.visible
	for body: Node2D in get_overlapping_bodies():
		var player: Player = body as Player
		if player != null:
			player.apply_slow(SLOW_SECONDS)
