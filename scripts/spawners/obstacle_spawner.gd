class_name ObstacleSpawner
extends Node2D
## Spawns enemies and obstacles just past the right edge of the screen.

@export var spawn_scenes: Array[PackedScene] = []

# TODO: spawn timing, lane selection, difficulty curve.
