class_name LevelBackdrop
extends Node2D
## Scrolls a level's parallax layers. The level sets progress.
## The midground sets the level's length. Other layers move relative to it.

const PLAY_AREA_CENTER_X: float = 320.0

## 0 shows the start of the level, 1 shows the end.
@export_range(0.0, 1.0, 0.001) var progress: float = 0.0:
	set(value):
		progress = clampf(value, 0.0, 1.0)
		_update_layers()

@export_group("Speed relative to midground")
@export var background_speed: float = 0.6
@export var overhead_speed: float = 1.3
@export var foreground_speed: float = 1.6

@onready var _background: Sprite2D = $Background
@onready var _midground: Sprite2D = $Midground
@onready var _overhead: Sprite2D = $Overhead
@onready var _foreground: Sprite2D = $Foreground


func _ready() -> void:
	get_viewport().size_changed.connect(_update_layers)
	_update_layers()


func _update_layers() -> void:
	if not is_node_ready():
		return
	var view_width: float = get_viewport_rect().size.x
	var travel: float = maxf(_midground.texture.get_width() - view_width, 0.0)
	var distance: float = progress * travel
	_scroll_layer(_background, distance * background_speed, view_width)
	_scroll_layer(_midground, distance, view_width)
	_scroll_layer(_overhead, distance * overhead_speed, view_width)
	_scroll_layer(_foreground, distance * foreground_speed, view_width)


func _scroll_layer(layer: Sprite2D, offset: float, view_width: float) -> void:
	layer.position.x = floorf(PLAY_AREA_CENTER_X - view_width / 2.0)
	layer.region_rect.position.x = roundf(offset)
	layer.region_rect.size.x = ceilf(view_width) + 1.0
