class_name Hurtbox
extends Area2D
## Receives damage. Sits on no layer and scans for the opposing side's Hitbox.

@export var health_component: HealthComponent

# TODO: on area_entered with a Hitbox, pass its damage to health_component.
