class_name LabGate
extends Node2D
## A moving wall with a gap to run or fly through. Test obstacle for movement_lab only.

const TOP_Y: float = 32.0
const FLOOR_Y: float = 328.0
const WIDTH: float = 26.0
const DESPAWN_X: float = -260.0
const FILL: Color = Color(0.17, 0.13, 0.2)
const EDGE: Color = Color(1.0, 0.72, 0.25)

@export var speed: float = 110.0

var gap_center: float = 270.0
var gap_height: float = 110.0

@onready var _hitbox: Hitbox = $Hitbox


func _ready() -> void:
	for block: Rect2 in _get_blocks():
		var rectangle: RectangleShape2D = RectangleShape2D.new()
		rectangle.size = block.size
		var collider: CollisionShape2D = CollisionShape2D.new()
		collider.shape = rectangle
		collider.position = block.get_center()
		_hitbox.add_child(collider)


func _physics_process(delta: float) -> void:
	position.x -= speed * delta
	if position.x < DESPAWN_X:
		queue_free()


func _draw() -> void:
	for block: Rect2 in _get_blocks():
		draw_rect(block, FILL)
		draw_rect(block, EDGE, false, 2.0)


func _get_blocks() -> Array[Rect2]:
	var blocks: Array[Rect2] = []
	var gap_top: float = gap_center - gap_height / 2.0
	var gap_bottom: float = gap_center + gap_height / 2.0
	if gap_top > TOP_Y:
		blocks.append(Rect2(-WIDTH / 2.0, TOP_Y, WIDTH, gap_top - TOP_Y))
	if gap_bottom < FLOOR_Y:
		blocks.append(Rect2(-WIDTH / 2.0, gap_bottom, WIDTH, FLOOR_Y - gap_bottom))
	return blocks
