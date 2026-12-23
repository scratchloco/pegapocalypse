class_name TouchActionButton
extends TouchScreenButton
## On-screen button that presses an input action. Supports several fingers at once.

const FILL: Color = Color(0.1, 0.08, 0.13, 0.6)
const FILL_PRESSED: Color = Color(0.36, 0.85, 0.78, 0.85)
const EDGE: Color = Color(1.0, 1.0, 1.0, 0.85)
const FONT_SIZE: int = 12

@export var label: String = ""
@export var button_size: Vector2 = Vector2(64.0, 52.0)


func _ready() -> void:
	var rectangle: RectangleShape2D = RectangleShape2D.new()
	rectangle.size = button_size
	shape = rectangle
	shape_visible = false
	pressed.connect(queue_redraw)
	released.connect(queue_redraw)


func _draw() -> void:
	var rect: Rect2 = Rect2(-button_size / 2.0, button_size)
	var is_down: bool = is_pressed()
	draw_rect(rect, FILL_PRESSED if is_down else FILL)
	draw_rect(rect, EDGE, false, 2.0)
	var font: Font = ThemeDB.fallback_font
	var text_color: Color = Color.BLACK if is_down else Color.WHITE
	draw_string(font, Vector2(rect.position.x, FONT_SIZE * 0.35), label, HORIZONTAL_ALIGNMENT_CENTER, button_size.x, FONT_SIZE, text_color)
