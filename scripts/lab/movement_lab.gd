extends Node
## Test scene for tuning Mack's movement. Uses the real main scene, never a copy.

const START_POSITION: Vector2 = Vector2(160.0, 308.0)
const SPAWN_X: float = 720.0
const GROUND_ENEMY_Y: float = 304.0
const AIR_ENEMY_Y: Vector2 = Vector2(90.0, 200.0)
const GATE_SECONDS: float = 3.2
const ENEMY_SECONDS: float = 3.0
const GATE_GAP_Y: Vector2 = Vector2(100.0, 273.0)
const SCROLL_SPEED: float = 40.0
const LEVEL_LENGTH: float = 1520.0
const EDGE_MARGIN: float = 8.0
const MENU_ACTION: StringName = &"lab_menu"

@export var gate_scene: PackedScene
@export var ground_enemies: Array[PackedScene] = []
@export var air_enemies: Array[PackedScene] = []

var _gate_left: float = 1.5
var _enemy_left: float = 1.0
var _next_enemy: int = 0
var _defeated_count: int = 0
var _knockout_count: int = 0

@onready var _world: Node2D = $World
@onready var _player: Player = $World/Player
@onready var _backdrop: LevelBackdrop = $World/Backdrop
@onready var _panel: TuningPanel = %TuningPanel
@onready var _state_label: Label = %StateLabel
@onready var _score_label: Label = %ScoreLabel
@onready var _energy_bar: ProgressBar = %EnergyBar
@onready var _gates_toggle: CheckButton = %GatesToggle
@onready var _enemies_toggle: CheckButton = %EnemiesToggle
@onready var _tune_button: Button = %TuneButton
@onready var _reset_button: Button = %ResetButton
@onready var _touch: Node2D = %Touch
@onready var _left: TouchActionButton = %Left
@onready var _right: TouchActionButton = %Right
@onready var _fly: TouchActionButton = %Fly
@onready var _fire: TouchActionButton = %Fire


func _enter_tree() -> void:
	# Lab-only shortcut, so it is not part of the project's input map.
	if InputMap.has_action(MENU_ACTION):
		return
	InputMap.add_action(MENU_ACTION)
	var key: InputEventKey = InputEventKey.new()
	key.physical_keycode = KEY_TAB
	InputMap.action_add_event(MENU_ACTION, key)
	var button: InputEventJoypadButton = InputEventJoypadButton.new()
	button.button_index = JOY_BUTTON_START
	InputMap.action_add_event(MENU_ACTION, button)


func _ready() -> void:
	_player.defeated.connect(_on_player_defeated)
	_panel.closed.connect(_close_panel)
	_tune_button.pressed.connect(_open_panel)
	_reset_button.pressed.connect(_reset)
	get_viewport().size_changed.connect(_place_touch_buttons)
	_place_touch_buttons()


func _input(event: InputEvent) -> void:
	if event.is_action_pressed(MENU_ACTION):
		get_viewport().set_input_as_handled()
		if _panel.visible:
			_close_panel()
		else:
			_open_panel()


func _physics_process(delta: float) -> void:
	if get_tree().paused:
		return
	_backdrop.progress = fposmod(_backdrop.progress + SCROLL_SPEED * delta / LEVEL_LENGTH, 1.0)
	if _gates_toggle.button_pressed:
		_gate_left -= delta
		if _gate_left <= 0.0:
			_gate_left = GATE_SECONDS
			_spawn_gate()
	if _enemies_toggle.button_pressed:
		_enemy_left -= delta
		if _enemy_left <= 0.0:
			_enemy_left = ENEMY_SECONDS
			_spawn_next_enemy()
	_update_readout()


func _spawn_gate() -> void:
	var gate: LabGate = gate_scene.instantiate() as LabGate
	gate.position = Vector2(SPAWN_X, 0.0)
	gate.gap_center = randf_range(GATE_GAP_Y.x, GATE_GAP_Y.y)
	_world.add_child(gate)


## Cycles through every enemy, so each one gets tested.
func _spawn_next_enemy() -> void:
	var enemy: ObstacleBase
	if _next_enemy < ground_enemies.size():
		enemy = ground_enemies[_next_enemy].instantiate() as ObstacleBase
		enemy.position = Vector2(SPAWN_X, GROUND_ENEMY_Y)
	else:
		enemy = air_enemies[_next_enemy - ground_enemies.size()].instantiate() as ObstacleBase
		enemy.position = Vector2(SPAWN_X, randf_range(AIR_ENEMY_Y.x, AIR_ENEMY_Y.y))
	_next_enemy = (_next_enemy + 1) % (ground_enemies.size() + air_enemies.size())
	enemy.defeated.connect(func() -> void: _defeated_count += 1)
	_world.add_child(enemy)


func _update_readout() -> void:
	var state_text: String = "RUNNING" if _player.state == Player.MovementState.GROUND_RUN else "FLYING"
	if _player.is_slowed():
		state_text += ", SLOWED"
	_state_label.text = "%s  height %d" % [state_text, maxi(roundi(START_POSITION.y - _player.position.y), 0)]
	_score_label.text = "Health %d/%d  Defeated %d  Knockouts %d" % [_player.health.current, _player.health.max_health, _defeated_count, _knockout_count]
	_energy_bar.value = _player.energy


func _open_panel() -> void:
	get_tree().paused = true
	_touch.hide()
	_panel.open(_player.tuning)


func _close_panel() -> void:
	_panel.hide()
	_touch.show()
	get_tree().paused = false


func _reset() -> void:
	for child: Node in _world.get_children():
		if child is ObstacleBase or child is LabGate or child is EnemyProjectile or child is Projectile:
			child.queue_free()
	_player.reset_to(START_POSITION)
	_gate_left = 1.5
	_enemy_left = 1.0
	_defeated_count = 0
	_knockout_count = 0


func _on_player_defeated() -> void:
	_knockout_count += 1
	_player.reset_to.call_deferred(START_POSITION)


func _place_touch_buttons() -> void:
	var view: Vector2 = get_viewport().get_visible_rect().size
	var y: float = view.y - EDGE_MARGIN - _left.button_size.y / 2.0
	_left.position = Vector2(EDGE_MARGIN + _left.button_size.x / 2.0, y)
	_right.position = _left.position + Vector2(_left.button_size.x + EDGE_MARGIN, 0.0)
	_fly.position = Vector2(view.x - EDGE_MARGIN - _fly.button_size.x / 2.0, y)
	_fire.position = _fly.position - Vector2(_fly.button_size.x + EDGE_MARGIN, 0.0)
