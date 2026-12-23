class_name Hurtbox
extends Area2D
## Receives damage. Sits on no layer and scans for the opposing side's Hitbox.

@export var health_component: HealthComponent

## While true, hits pass through without being used up.
var is_invulnerable: bool = false


# Checked every step, not on entry, so standing inside a hazard still hurts
# once invulnerability ends.
func _physics_process(_delta: float) -> void:
	if not monitoring:
		return
	for area: Area2D in get_overlapping_areas():
		if is_invulnerable or health_component.current <= 0:
			return
		var hitbox: Hitbox = area as Hitbox
		if hitbox == null or hitbox.is_spent:
			continue
		hitbox.register_hit()
		health_component.take_damage(hitbox.damage)
