class_name Hitbox
extends Area2D
## Deals damage. Sits on its owner's collision layer and scans nothing (mask 0).

## Emitted when a Hurtbox takes this hit.
signal landed

@export var damage: int = 1
## True for shots, which are used up by the first thing they hit.
@export var single_use: bool = false

var is_spent: bool = false


func register_hit() -> void:
	if single_use:
		is_spent = true
	landed.emit()
