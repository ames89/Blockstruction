extends GutTest
## Pause menu and help screen, opened and closed with real touches and keys.

const MOVEMENT: PackedScene = preload("res://tests/scenes/movement.tscn")
const PLAYABLE: Array[String] = [
	"res://levels/cap1/cap1.tscn",
	"res://tests/scenes/arena.tscn",
	"res://tests/scenes/movement.tscn",
	"res://tests/scenes/glide.tscn",
	"res://tests/scenes/cap1_view.tscn",
]

var level: Node3D
var touch: TouchControls
var pause: PauseMenu
var help: HelpScreen
var _window_size: Vector2i
var _saved_nosave: String = ""


func before_all() -> void:
	_window_size = get_tree().root.size
	get_tree().root.size = Vector2i(1280, 720)


func after_all() -> void:
	get_tree().root.size = _window_size


func before_each() -> void:
	_saved_nosave = Debug.get_arg("nosave")
	Debug.set_arg("nosave")
	Debug.set_arg("touch")
	Game.reset()
	level = MOVEMENT.instantiate()
	add_child_autofree(level)
	touch = level.get_node("TouchControls")
	pause = level.get_node("PauseMenu")
	help = pause.get_node("HelpScreen")
	await wait_physics_frames(2)


func after_each() -> void:
	get_tree().paused = false
	get_tree().root.size = Vector2i(1280, 720)
	Debug.set_arg("nosave", _saved_nosave)
	Debug.set_arg("touch", "")
	Game.reset()


func _touch(at: Vector2, pressed: bool, finger: int = 0) -> void:
	var event: InputEventScreenTouch = InputEventScreenTouch.new()
	event.index = finger
	event.position = at
	event.pressed = pressed
	Input.parse_input_event(event)
	await wait_physics_frames(3)


func _tap(control: Control) -> void:
	await wait_process_frames(2)  # a screen that just opened needs its layout
	var at: Vector2 = control.get_global_rect().get_center()
	await _touch(at, true)
	await _touch(at, false)


func _press_key(code: Key) -> void:
	for down: bool in [true, false]:
		var event: InputEventKey = InputEventKey.new()
		event.physical_keycode = code
		event.keycode = code
		event.pressed = down
		Input.parse_input_event(event)
		await wait_physics_frames(3)


func _button(screen: ModalScreen, button_name: String) -> Button:
	return screen.find_child(button_name, true, false) as Button


func _help_text() -> String:
	var texts: PackedStringArray = PackedStringArray()
	for label: Node in help.find_children("*", "Label", true, false):
		texts.append((label as Label).text)
	return "\n".join(texts)


func test_touching_the_pause_button_stops_the_game_and_seguir_resumes() -> void:
	await _tap(touch.button(&"pause"))
	assert_true(get_tree().paused)
	assert_true(pause.visible)
	var time: float = Game.time
	await wait_physics_frames(10)
	assert_eq(Game.time, time, "the run clock stops")
	await _tap(_button(pause, "Resume"))
	assert_false(get_tree().paused)
	assert_false(pause.visible)
	await wait_physics_frames(3)
	assert_gt(Game.time, time)


func test_pausing_releases_every_finger() -> void:
	await _touch(Vector2(200.0, 500.0), true, 0)
	var drag: InputEventScreenDrag = InputEventScreenDrag.new()
	drag.index = 0
	drag.position = Vector2(300.0, 500.0)
	drag.relative = Vector2(100.0, 0.0)
	Input.parse_input_event(drag)
	await wait_physics_frames(2)
	assert_gt(InputRouter.touch_move.x, 0.5)
	var at: Vector2 = touch.button(&"pause").get_global_rect().get_center()
	await _touch(at, true, 1)
	assert_true(pause.visible)
	assert_eq(InputRouter.touch_move, Vector2.ZERO)
	assert_false(Input.is_action_pressed(&"pause"))
	await _touch(at, false, 1)
	await _touch(Vector2(300.0, 500.0), false, 0)
	await _tap(_button(pause, "Resume"))
	assert_eq(InputRouter.touch_move, Vector2.ZERO)
	assert_true(touch.button(&"pause").is_visible_in_tree())
	await _tap(touch.button(&"pause"))
	assert_true(pause.visible, "it can be paused again")


func test_help_opens_from_the_pause_and_goes_back_to_it() -> void:
	await _tap(touch.button(&"pause"))
	await _tap(_button(pause, "Help"))
	assert_true(help.visible)
	assert_string_contains(_help_text(), "SALTO")
	# Not a touch: here the output panel of GUT covers this button.
	_button(help, "Close").pressed.emit()
	assert_false(help.visible)
	assert_true(pause.visible)
	assert_true(get_tree().paused, "closing the help keeps the pause")


func test_the_help_only_explains_unlocked_skills() -> void:
	help.open()
	var locked: String = _help_text()
	help.close()
	for hidden: String in ["GOLPE", "SALTO 2 veces", "FORMA"]:
		assert_false(locked.contains(hidden), hidden)
	Game.set_flag("staff_unlocked")
	help.open()
	assert_string_contains(_help_text(), "GOLPE")
	assert_string_contains(_help_text(), "FORMA")
	assert_false(_help_text().contains("SALTO 2 veces"))
	help.close()
	Game.set_flag("glider_unlocked")
	help.open()
	assert_string_contains(_help_text(), "SALTO 2 veces")
	assert_string_contains(_help_text(), "GOLPE")
	help.close()
	Game.flags.erase("staff_unlocked")
	help.open()
	assert_string_contains(_help_text(), "SALTO 2 veces")
	assert_string_contains(_help_text(), "FORMA")
	assert_false(_help_text().contains("GOLPE"))
	help.close()


func test_the_pause_key_goes_back_one_screen_at_a_time() -> void:
	await _press_key(KEY_P)
	assert_true(pause.visible)
	_button(pause, "Help").pressed.emit()
	assert_string_contains(_help_text(), "WASD")
	await _press_key(KEY_ESCAPE)
	assert_false(help.visible)
	assert_true(pause.visible)
	await _press_key(KEY_ESCAPE)
	assert_false(pause.visible)
	assert_false(get_tree().paused)


func test_the_help_fits_the_screen() -> void:
	for size: Vector2i in [Vector2i(1280, 720), Vector2i(412, 800), Vector2i(800, 300)]:
		get_tree().root.size = size
		help.open()
		await wait_process_frames(4)
		var screen: Rect2 = help.get_viewport().get_visible_rect()
		var close: Rect2 = _button(help, "Close").get_global_rect()
		assert_true(screen.encloses(close), "close button at %s" % size)
		var panel: Control = _button(help, "Close").get_parent().get_parent().get_parent()
		assert_true(screen.encloses(panel.get_global_rect()), "panel at %s" % size)
		help.close()


func test_every_scene_with_touch_controls_can_pause() -> void:
	for path: String in PLAYABLE:
		var state: SceneState = (load(path) as PackedScene).get_state()
		var names: Array[StringName] = []
		for i: int in state.get_node_count():
			names.append(state.get_node_name(i))
		assert_has(names, &"PauseMenu", path)


func test_moving_a_stick_shows_the_gamepad_controls() -> void:
	var event: InputEventJoypadMotion = InputEventJoypadMotion.new()
	event.axis = JOY_AXIS_RIGHT_X
	await _press_key(KEY_Z)
	event.axis_value = Cfg.Gamepad.STICK_DEADZONE * 0.5
	Input.parse_input_event(event)
	await wait_physics_frames(2)
	assert_eq(InputRouter.current_device(), InputRouter.Device.KEYBOARD, "drift is ignored")
	event = event.duplicate() as InputEventJoypadMotion
	event.axis_value = 1.0
	Input.parse_input_event(event)
	await wait_physics_frames(2)
	help.open()
	assert_string_contains(_help_text(), "Stick izquierdo")
	help.close()
	event = event.duplicate() as InputEventJoypadMotion
	event.axis_value = 0.0
	Input.parse_input_event(event)


func test_the_pause_does_not_open_over_another_screen() -> void:
	get_tree().paused = true
	await _press_key(KEY_P)
	assert_false(pause.visible)


func test_the_pause_hides_full_screen_outside_a_browser() -> void:
	await _tap(touch.button(&"pause"))
	var button: Button = _button(pause, "Fullscreen")
	assert_not_null(button)
	assert_false(button.visible)
