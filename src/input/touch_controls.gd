class_name TouchControls
extends CanvasLayer
## Floating stick, camera drag and action buttons. Only on touch screens, or
## with --touch. Buttons press InputMap actions; texts come from the T03 task.

const GROUP: StringName = &"touch_controls"
const BUTTON_ACTIONS: Array[StringName] = [
	&"jump", &"dash", &"attack", &"pound", &"interact", &"map", &"wheel", &"pause"
]

var _pad: Control
var _buttons: Dictionary[StringName, TouchButton] = {}
var _fingers: Dictionary[int, StringName] = {}  ## finger -> pressed action
var _stick_finger: int = -1
var _stick_center: Vector2 = Vector2.ZERO
var _look_finger: int = -1
var _look_position: Vector2 = Vector2.ZERO  ## last place of the camera finger
var _wheel_origin: Vector2 = Vector2.ZERO
var _scale: float = 1.0  ## canvas units per Cfg.Touch unit
var _usable: bool = false


class TouchButton:
	extends Control
	var text: String = ""
	var font_size: int = 14
	var pressed: bool = false:
		set(value):
			pressed = value
			queue_redraw()

	func _draw() -> void:
		var alpha: float = Cfg.Touch.PRESSED_ALPHA if pressed else Cfg.Touch.IDLE_ALPHA
		var center: Vector2 = size * 0.5
		draw_circle(center, size.x * 0.5, Color(0.0, 0.0, 0.0, alpha))
		draw_arc(center, size.x * 0.5, 0.0, TAU, 48, Color(1.0, 1.0, 1.0, alpha), 2.0, true)
		var font: Font = get_theme_default_font()
		var width: float = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
		var baseline: Vector2 = center + Vector2(-width * 0.5, font_size * 0.35)
		draw_string(font, baseline, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)

	func contains(point: Vector2) -> bool:
		return point.distance_to(position + size * 0.5) <= size.x * 0.5


class Stick:
	extends Control
	var radius: float = 0.0
	var knob_radius: float = 0.0
	var knob: Vector2 = Vector2.ZERO

	func _draw() -> void:
		var color: Color = Color(1.0, 1.0, 1.0, Cfg.Touch.IDLE_ALPHA)
		draw_arc(Vector2.ZERO, radius, 0.0, TAU, 48, color, 2.0, true)
		draw_circle(knob, knob_radius, color)


var _stick: Stick


static func wanted() -> bool:
	return DisplayServer.is_touchscreen_available() or Debug.has_arg("touch")


func _ready() -> void:
	if not wanted():
		queue_free()
		return
	InputRouter.touch_active = true
	add_to_group(GROUP)
	_pad = Control.new()
	_stick = Stick.new()
	_pad.name = "Pad"
	_pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pad.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_pad)
	_stick.name = "Stick"
	_stick.visible = false
	_pad.add_child(_stick)
	_add_button(&"jump", "SALTO")
	_add_button(&"dash", "DASH")
	_add_button(&"attack", "GOLPE")
	_add_button(&"pound", "ABAJO")
	_add_button(&"interact", "USAR")
	_add_button(&"map", "MAPA")
	_add_button(&"wheel", "FORMA")
	_add_button(&"pause", "II")
	get_viewport().size_changed.connect(_layout)
	_layout()


func _exit_tree() -> void:
	if _buttons.is_empty():
		return
	_release_all()
	InputRouter.touch_active = false


func _notification(what: int) -> void:
	if _buttons.is_empty():
		return
	match what:
		NOTIFICATION_APPLICATION_FOCUS_OUT:
			_release_all()
		NOTIFICATION_PAUSED:
			# Paused nodes get no input: a finger lifted now would stay pressed.
			_release_all()
			_pad.visible = false
		NOTIFICATION_UNPAUSED:
			_pad.visible = true


func _physics_process(_delta: float) -> void:
	if _buttons.is_empty():
		return
	var player: PlayerBody = get_tree().get_first_node_in_group(PlayerBody.GROUP) as PlayerBody
	var airborne: bool = player != null and player.motor.state != PlayerMotor.State.GROUND
	_show_button(&"pound", airborne)
	_show_button(&"interact", _usable)


func _input(event: InputEvent) -> void:
	var touch: InputEventScreenTouch = event as InputEventScreenTouch
	if touch != null:
		if touch.pressed:
			_finger_down(touch.index, touch.position)
		else:
			_finger_up(touch.index)
		return
	var drag: InputEventScreenDrag = event as InputEventScreenDrag
	if drag != null:
		_finger_move(drag.index, drag.position)


## Shows USAR while something usable is near.
func set_usable(usable: bool) -> void:
	_usable = usable


func button(action: StringName) -> Control:
	return _buttons.get(action)


func _add_button(action: StringName, text: String) -> void:
	var node: TouchButton = TouchButton.new()
	node.name = String(action).capitalize()
	node.text = text
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pad.add_child(node)
	_buttons[action] = node


func _show_button(action: StringName, shown: bool) -> void:
	var node: TouchButton = _buttons[action]
	if node.visible == shown:
		return
	node.visible = shown
	if shown:
		return
	for finger: int in _fingers.keys():
		if _fingers[finger] == action:
			_finger_up(finger)


func _layout() -> void:
	_scale = Platform.unit_scale(get_viewport())
	var size: Vector2 = get_viewport().get_visible_rect().size
	var margin: float = Cfg.Touch.MARGIN * _scale
	var gap: float = Cfg.Touch.GAP * _scale
	var jump: Vector2 = _resize(&"jump", Cfg.Touch.JUMP_SIZE)
	var dash: Vector2 = _resize(&"dash", Cfg.Touch.DASH_SIZE)
	var attack: Vector2 = _resize(&"attack", Cfg.Touch.ATTACK_SIZE)
	var pound: Vector2 = _resize(&"pound", Cfg.Touch.POUND_SIZE)
	var interact: Vector2 = _resize(&"interact", Cfg.Touch.INTERACT_SIZE)

	var jump_center: Vector2 = size - Vector2.ONE * (margin + jump.x * 0.5)
	var dash_center: Vector2 = jump_center + Vector2(-(jump.x + dash.x) * 0.5 - gap, 0.0)
	var attack_center: Vector2 = jump_center + Vector2(0.0, -(jump.y + attack.y) * 0.5 - gap)
	var pound_center: Vector2 = dash_center + Vector2(0.0, -(dash.y + pound.y) * 0.5 - gap)
	var interact_center: Vector2 = pound_center + Vector2(-(pound.x + interact.x) * 0.5 - gap, 0.0)
	_center(&"jump", jump_center)
	_center(&"dash", dash_center)
	_center(&"attack", attack_center)
	_center(&"pound", pound_center)
	_center(&"interact", interact_center)

	# Top right, left of the FPS label row.
	var x: float = size.x - margin
	for action: StringName in [&"pause", &"wheel", &"map"]:
		var menu: Vector2 = _resize(action, Cfg.Touch.MENU_SIZE)
		_center(action, Vector2(x - menu.x * 0.5, margin + menu.y * 0.5))
		x -= menu.x + gap

	_stick.radius = Cfg.Touch.STICK_RADIUS * _scale
	_stick.knob_radius = Cfg.Touch.STICK_KNOB_RADIUS * _scale


func _resize(action: StringName, diameter: float) -> Vector2:
	var node: TouchButton = _buttons[action]
	node.size = Vector2.ONE * diameter * _scale
	node.font_size = roundi(Cfg.Touch.FONT_SIZE * _scale)
	node.queue_redraw()
	return node.size


func _center(action: StringName, at: Vector2) -> void:
	var node: TouchButton = _buttons[action]
	node.position = at - node.size * 0.5


func _finger_down(finger: int, at: Vector2) -> void:
	for action: StringName in BUTTON_ACTIONS:
		var node: TouchButton = _buttons[action]
		if node.visible and node.contains(at):
			_fingers[finger] = action
			node.pressed = true
			if action == &"wheel":
				_wheel_origin = at
				InputRouter.touch_wheel_aim = Vector2.ZERO
			Input.action_press(action)
			if action == InputRouter.ATTACK:
				InputRouter.queue_attack()
			return
	var width: float = get_viewport().get_visible_rect().size.x
	if _stick_finger < 0 and at.x < width * Cfg.Touch.STICK_ZONE:
		_stick_finger = finger
		_stick_center = at
		_stick.position = at
		_stick.knob = Vector2.ZERO
		_stick.visible = true
		_stick.queue_redraw()
	elif _look_finger < 0 and at.x >= width * Cfg.Touch.LOOK_ZONE:
		_look_finger = finger
		_look_position = at


func _finger_move(finger: int, at: Vector2) -> void:
	if _fingers.get(finger, &"") == &"wheel":
		var reach: float = Cfg.Touch.STICK_RADIUS * _scale
		InputRouter.touch_wheel_aim = ((at - _wheel_origin) / reach).limit_length(1.0)
	if finger == _stick_finger:
		var offset: Vector2 = (at - _stick_center).limit_length(_stick.radius)
		InputRouter.touch_move = offset / _stick.radius
		_stick.knob = offset
		_stick.queue_redraw()
	elif finger == _look_finger:
		# Not drag.relative: on web it is measured from another finger when two are
		# down, and the camera jumps.
		# Sensitivity is per Cfg.Touch unit, so it feels the same on any density.
		InputRouter.add_look((at - _look_position) / _scale, Cfg.Camera.TOUCH_SENS)
		_look_position = at


func _finger_up(finger: int) -> void:
	if _fingers.has(finger):
		var action: StringName = _fingers[finger]
		_fingers.erase(finger)
		if not _fingers.values().has(action):
			_buttons[action].pressed = false
			Input.action_release(action)
	if finger == _stick_finger:
		_stick_finger = -1
		_stick.visible = false
		InputRouter.touch_move = Vector2.ZERO
	if finger == _look_finger:
		_look_finger = -1


func _release_all() -> void:
	for finger: int in _fingers.keys():
		_finger_up(finger)
	_finger_up(_stick_finger)
	_finger_up(_look_finger)
