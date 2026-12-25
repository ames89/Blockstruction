extends Node
## Builds one InputState per physics step from keyboard, mouse, gamepad and touch.
## Touch buttons press the same InputMap actions, so they need no extra path here.

enum Device { UNKNOWN, KEYBOARD, GAMEPAD, TOUCH }

const ATTACK: StringName = &"attack"
const PAUSE: StringName = &"pause"

## Set by TouchControls while they are on screen. The mouse is never captured then.
var touch_active: bool = false
var touch_move: Vector2 = Vector2.ZERO
var touch_wheel_aim: Vector2 = Vector2.ZERO  ## drag from where FORMA was pressed

var _override: Types.InputState = null
var _look: Vector2 = Vector2.ZERO  ## radians piled up from mouse and touch
var _attack_queued: bool = false
var _last_device: Device = Device.UNKNOWN


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _input(event: InputEvent) -> void:
	_note_device(event)
	var captured: bool = Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
	var motion: InputEventMouseMotion = event as InputEventMouseMotion
	if motion != null:
		if captured:
			add_look(motion.screen_relative, Cfg.Camera.MOUSE_SENS)
		return
	if event.is_action_pressed(PAUSE) and captured:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	# A click only attacks once the mouse is captured: the first click captures,
	# and clicks emulated from touches must not attack.
	if event.is_action_pressed(ATTACK) and (captured or not event is InputEventMouseButton):
		_attack_queued = true


func _unhandled_input(event: InputEvent) -> void:
	var button: InputEventMouseButton = event as InputEventMouseButton
	if (
		button != null
		and button.pressed
		and not touch_active
		and not Input.is_action_pressed(&"wheel")
	):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


## What the player used last, to show its controls. Before any input, a touch screen
## counts as touch.
func current_device() -> Device:
	if _last_device != Device.UNKNOWN:
		return _last_device
	return Device.TOUCH if TouchControls.wanted() else Device.KEYBOARD


## Mouse events emulated from touches do not count.
func _note_device(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		_last_device = Device.TOUCH
	elif event is InputEventJoypadButton:
		_last_device = Device.GAMEPAD
	elif event is InputEventJoypadMotion:
		if absf((event as InputEventJoypadMotion).axis_value) > Cfg.Gamepad.STICK_DEADZONE:
			_last_device = Device.GAMEPAD
	elif event is InputEventKey:
		_last_device = Device.KEYBOARD
	elif event is InputEventMouseButton and event.device != InputEvent.DEVICE_ID_EMULATION:
		_last_device = Device.KEYBOARD


## An attack for the next read(). For touch: Input.action_press() sends no event,
## so _input() never sees it.
func queue_attack() -> void:
	_attack_queued = true


## Turns the camera by a drag in pixels.
func add_look(pixels: Vector2, sensitivity: float) -> void:
	_look += Vector2(-pixels.x, pixels.y) * sensitivity


## Makes read() return this state until clear_override(). Used by tests.
## The "pressed" fields are delivered only once.
func override(state: Types.InputState) -> void:
	_override = state


func clear_override() -> void:
	_override = null


## The input of this physics step. Call once per step.
func read() -> Types.InputState:
	var state: Types.InputState = _read_devices()
	if Debug.is_console_open():
		return Types.InputState.new()
	if _override == null:
		return state
	return _consume_override()


func _read_devices() -> Types.InputState:
	var state: Types.InputState = Types.InputState.new()
	var keys: Vector2 = Input.get_vector(&"move_left", &"move_right", &"move_forward", &"move_back")
	state.move = (keys + touch_move).limit_length(1.0)
	state.cam_delta = _look + _rotation_from_axes() / Engine.physics_ticks_per_second
	state.jump_held = Input.is_action_pressed(&"jump")
	state.jump_pressed = Input.is_action_just_pressed(&"jump")
	state.dash_held = Input.is_action_pressed(&"dash")
	state.dash_pressed = Input.is_action_just_pressed(&"dash")
	state.attack_pressed = _attack_queued
	state.pound_pressed = Input.is_action_just_pressed(&"pound")
	state.interact_pressed = Input.is_action_just_pressed(&"interact")
	state.wheel_held = Input.is_action_pressed(&"wheel")
	state.wheel_aim = _wheel_aim()
	if Input.is_action_just_pressed(&"form_1"):
		state.quick_form = 1
	elif Input.is_action_just_pressed(&"form_2"):
		state.quick_form = 2
	state.map_pressed = Input.is_action_just_pressed(&"map")
	state.pause_pressed = Input.is_action_just_pressed(PAUSE)
	state.respawn_pressed = Input.is_action_just_pressed(&"respawn")
	_look = Vector2.ZERO
	_attack_queued = false
	return state


## Q/E and the right stick, in radians per second.
func _rotation_from_axes() -> Vector2:
	var turn: float = 0.0
	var tilt: float = 0.0
	for device: int in Input.get_connected_joypads():
		var y: float = Input.get_joy_axis(device, JOY_AXIS_RIGHT_Y)
		if absf(y) > Cfg.Gamepad.STICK_DEADZONE:
			tilt = y * Cfg.Camera.GAMEPAD_ROTATE_SPEED
		var x: float = Input.get_joy_axis(device, JOY_AXIS_RIGHT_X)
		if absf(x) > Cfg.Gamepad.STICK_DEADZONE:
			turn = -x * Cfg.Camera.GAMEPAD_ROTATE_SPEED
	if Input.is_physical_key_pressed(KEY_Q):
		turn = Cfg.Camera.KEY_ROTATE_SPEED
	elif Input.is_physical_key_pressed(KEY_E):
		turn = -Cfg.Camera.KEY_ROTATE_SPEED
	return Vector2(turn, tilt)


func _wheel_aim() -> Vector2:
	if touch_active:
		return touch_wheel_aim
	var aim: Vector2 = Vector2.ZERO
	for device: int in Input.get_connected_joypads():
		var stick: Vector2 = Vector2(
			Input.get_joy_axis(device, JOY_AXIS_RIGHT_X),
			Input.get_joy_axis(device, JOY_AXIS_RIGHT_Y)
		)
		if stick.length() > Cfg.Wheel.DEADZONE:
			aim = stick
	if aim == Vector2.ZERO:
		var screen: Vector2 = get_viewport().get_visible_rect().size
		if screen.x > 0.0 and screen.y > 0.0:
			var mouse: Vector2 = get_viewport().get_mouse_position() - screen * 0.5
			aim = mouse / minf(screen.x, screen.y) * 2.0
	return aim.limit_length(1.0)


func _consume_override() -> Types.InputState:
	var state: Types.InputState = Types.InputState.new()
	state.move = _override.move
	state.cam_delta = _override.cam_delta
	state.jump_held = _override.jump_held
	state.jump_pressed = _override.jump_pressed
	state.dash_held = _override.dash_held
	state.dash_pressed = _override.dash_pressed
	state.attack_pressed = _override.attack_pressed
	state.pound_pressed = _override.pound_pressed
	state.interact_pressed = _override.interact_pressed
	state.wheel_held = _override.wheel_held
	state.wheel_aim = _override.wheel_aim
	state.quick_form = _override.quick_form
	state.map_pressed = _override.map_pressed
	state.pause_pressed = _override.pause_pressed
	state.respawn_pressed = _override.respawn_pressed

	_override.jump_pressed = false
	_override.dash_pressed = false
	_override.attack_pressed = false
	_override.pound_pressed = false
	_override.interact_pressed = false
	_override.map_pressed = false
	_override.pause_pressed = false
	_override.respawn_pressed = false
	_override.quick_form = 0
	return state
