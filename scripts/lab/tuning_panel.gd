class_name TuningPanel
extends PanelContainer
## Sliders for PlayerTuning. movement_lab pauses the game while this is open.

signal closed

const TUNING_PATH: String = "res://scenes/player/player_tuning.tres"
const ROW_HEIGHT: float = 24.0
const LABEL_WIDTH: float = 150.0
const VALUE_WIDTH: float = 60.0
## Property, label, minimum, maximum, step, unit.
const SLIDERS: Array[Array] = [
	["climb_speed", "Climb speed", 60.0, 360.0, 10.0, ""],
	["sink_speed", "Sink speed", 40.0, 360.0, 10.0, ""],
	["vertical_response", "Up/down snappiness", 100.0, 2000.0, 50.0, ""],
	["throttle_speed", "Left/right speed", 60.0, 360.0, 10.0, ""],
	["flight_seconds", "Flight time", 0.5, 8.0, 0.1, "s"],
	["refill_seconds", "Refill time", 0.2, 4.0, 0.1, "s"],
	["fire_interval", "Time between bolts", 0.34, 1.0, 0.02, "s"],
]

var _tuning: PlayerTuning
var _sliders: Dictionary[String, HSlider] = {}
var _values: Dictionary[String, Label] = {}

@onready var _rows: VBoxContainer = %Sliders
@onready var _unlimited: CheckButton = %Unlimited
@onready var _status: Label = %Status
@onready var _save: Button = %Save
@onready var _copy: Button = %Copy
@onready var _defaults: Button = %Defaults
@onready var _close: Button = %Close


func _ready() -> void:
	for config: Array in SLIDERS:
		_add_row(config)
	_unlimited.toggled.connect(func(is_on: bool) -> void: _tuning.unlimited_flight = is_on)
	_save.pressed.connect(_on_save_pressed)
	_copy.pressed.connect(_on_copy_pressed)
	_defaults.pressed.connect(_on_defaults_pressed)
	_close.pressed.connect(closed.emit)


func open(tuning: PlayerTuning) -> void:
	_tuning = tuning
	_status.text = "Changes apply when you close this."
	_refresh()
	show()
	_sliders[SLIDERS[0][0]].grab_focus()


func _add_row(config: Array) -> void:
	var property: String = config[0]
	var row: HBoxContainer = HBoxContainer.new()
	var title: Label = Label.new()
	title.text = config[1]
	title.custom_minimum_size.x = LABEL_WIDTH
	var slider: HSlider = HSlider.new()
	slider.min_value = config[2]
	slider.max_value = config[3]
	slider.step = config[4]
	slider.accessibility_name = config[1]
	slider.custom_minimum_size.y = ROW_HEIGHT
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var value: Label = Label.new()
	value.custom_minimum_size.x = VALUE_WIDTH
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	# Arrow marks the focused row, so focus does not rely on color.
	slider.focus_entered.connect(func() -> void: title.text = "> " + String(config[1]))
	slider.focus_exited.connect(func() -> void: title.text = config[1])
	slider.value_changed.connect(_on_slider_changed.bind(property, config[5]))
	row.add_child(title)
	row.add_child(slider)
	row.add_child(value)
	_rows.add_child(row)
	_sliders[property] = slider
	_values[property] = value


func _refresh() -> void:
	for config: Array in SLIDERS:
		var property: String = config[0]
		var current: float = _tuning.get(property)
		_sliders[property].set_value_no_signal(current)
		_show_value(property, current, config[5])
	_unlimited.set_pressed_no_signal(_tuning.unlimited_flight)


func _show_value(property: String, value: float, unit: String) -> void:
	_values[property].text = "%s%s" % [String.num(value, 2), unit]


func _on_slider_changed(value: float, property: String, unit: String) -> void:
	_tuning.set(property, value)
	_show_value(property, value, unit)


func _on_save_pressed() -> void:
	# Exported builds cannot write to the project, so only report success from the editor.
	if not OS.has_feature("editor"):
		_status.text = "Can't save from here. Use Copy values instead."
		return
	var error: Error = ResourceSaver.save(_tuning, TUNING_PATH)
	if error == OK:
		_status.text = "Saved to the project. Commit it to keep it."
	else:
		_status.text = "Save failed (%s). Use Copy values." % error_string(error)


func _on_copy_pressed() -> void:
	var lines: PackedStringArray = ["Mack tuning"]
	for config: Array in SLIDERS:
		lines.append("%s = %s" % [config[0], String.num(_tuning.get(config[0]), 2)])
	lines.append("unlimited_flight = %s" % _tuning.unlimited_flight)
	DisplayServer.clipboard_set("\n".join(lines))
	_status.text = "Copied. Paste it into the chat."


func _on_defaults_pressed() -> void:
	_tuning.copy_from(PlayerTuning.new())
	_refresh()
	_status.text = "Back to the starting values. Not saved yet."
