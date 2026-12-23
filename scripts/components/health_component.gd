class_name HealthComponent
extends Node
## Tracks hit points for whatever scene it is added to.

signal health_changed(current: int)
signal died

@export var max_health: int = 1

var current: int = 0


func _ready() -> void:
	current = max_health


func take_damage(amount: int) -> void:
	if current <= 0 or amount <= 0:
		return
	current = maxi(current - amount, 0)
	health_changed.emit(current)
	if current == 0:
		died.emit()


func restore() -> void:
	current = max_health
	health_changed.emit(current)
