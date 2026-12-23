class_name ObstacleBase
extends Node2D
## Shared base for every enemy, obstacle, and hazard.

## False for hazards that shrug off horn bolts (e.g. the spiky drone).
@export var is_destructible: bool = true

# TODO: leftward scroll, off-screen despawn, death handling.
