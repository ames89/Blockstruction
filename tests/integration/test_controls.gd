extends GutTest

const MOVEMENT: PackedScene = preload("res://tests/scenes/movement.tscn")
const MOVEMENT_SCRIPT: GDScript = preload("res://tests/scenes/movement.gd")

var level: Node3D
var player: PlayerBody
var camera: OrbitCamera
var _window_size: Vector2i
var _saved_nosave: String = ""


## The headless window is tiny; touch layouts need a real screen size.
func before_all() -> void:
	_window_size = get_tree().root.size
	get_tree().root.size = Vector2i(1280, 720)


func after_all() -> void:
	get_tree().root.size = _window_size


func before_each() -> void:
	_saved_nosave = Debug.get_arg("nosave")
	Debug.set_arg("nosave")
	Game.reset()


func after_each() -> void:
	Debug.set_arg("nosave", _saved_nosave)
	Game.reset()
	InputRouter.clear_override()
	Debug.set_arg("touch", "")


func _load_level() -> void:
	level = MOVEMENT.instantiate()
	add_child_autofree(level)
	player = level.get_node("Player")
	camera = level.get_node("OrbitCamera")
	await wait_physics_frames(20)


func test_rolls_relative_to_the_camera() -> void:
	var input: Types.InputState = Types.InputState.new()
	InputRouter.override(input)
	await _load_level()
	input.cam_delta = Vector2(PI * 0.5, 0.0)
	await wait_physics_frames(1)
	input.cam_delta = Vector2.ZERO
	await wait_physics_frames(2)
	var view: Camera3D = camera.get_node("Camera3D")
	var right: Vector3 = view.global_basis.x
	var start: Vector3 = player.position
	input.move = Vector2(1.0, 0.0)
	await wait_physics_frames(60)
	assert_gt((player.position - start).dot(right), 6.0)


func test_one_jump_press_jumps() -> void:
	var input: Types.InputState = Types.InputState.new()
	InputRouter.override(input)
	await _load_level()
	watch_signals(EventBus)
	input.jump_pressed = true
	await wait_physics_frames(10)
	assert_signal_emit_count(EventBus, "jumped", 1)


func test_the_jump_action_jumps_once() -> void:
	await _load_level()
	watch_signals(EventBus)
	Input.action_press(&"jump")
	await wait_physics_frames(90)
	Input.action_release(&"jump")
	assert_signal_emit_count(EventBus, "jumped", 1)


func _press_f1() -> void:
	for pressed: bool in [true, false]:
		var event: InputEventKey = InputEventKey.new()
		event.keycode = KEY_F1
		event.pressed = pressed
		Input.parse_input_event(event)
	await wait_physics_frames(2)


func test_the_open_console_keeps_the_keys_from_the_game() -> void:
	await _load_level()
	watch_signals(EventBus)
	await _press_f1()
	assert_true(Debug.is_console_open())
	for action: StringName in [&"jump", &"respawn", &"move_right"]:
		Input.action_press(action)
	for _i: int in 5:
		await wait_physics_frames(1)
		assert_false(player.last_input.respawn_pressed)
		assert_eq(player.last_input.move, Vector2.ZERO)
	for action: StringName in [&"jump", &"respawn", &"move_right"]:
		Input.action_release(action)
	assert_signal_not_emitted(EventBus, "jumped")
	await _press_f1()
	assert_false(Debug.is_console_open())
	Input.action_press(&"jump")
	await wait_physics_frames(5)
	Input.action_release(&"jump")
	assert_signal_emit_count(EventBus, "jumped", 1)


func test_camera_keeps_its_distance_and_only_comes_closer_in_small_rooms() -> void:
	var input: Types.InputState = Types.InputState.new()
	InputRouter.override(input)
	await _load_level()
	var shaft: Vector3 = MOVEMENT_SCRIPT.SHAFT
	player.respawn_at(shaft)
	camera.snap()
	await wait_physics_frames(30)
	# The shaft is open to the south: walls around must not pull the camera in.
	for quarter: int in 4:
		input.cam_delta = Vector2(PI * 0.5, 0.0)
		await wait_physics_frames(1)
		input.cam_delta = Vector2.ZERO
		await wait_physics_frames(30)
		assert_almost_eq(camera.distance(), Cfg.Camera.DISTANCE, 0.01, "side %d" % quarter)
	# Closed on all sides it is a small room.
	var world: VoxelWorld = level.get_node("VoxelWorld")
	var at: Vector3i = Vector3i(shaft.floor())
	world.grid.fill_box(at + Vector3i(-1, 0, 2), at + Vector3i(1, 4, 2), Types.BlockId.STONE)
	await wait_physics_frames(90)
	assert_almost_eq(camera.distance(), Cfg.Camera.ROOM_DISTANCE, 0.1)


func test_the_hole_opens_only_when_a_block_covers_the_player() -> void:
	InputRouter.override(Types.InputState.new())
	await _load_level()
	var world: VoxelWorld = level.get_node("VoxelWorld")
	var at: Vector3i = Vector3i(player.global_position.floor())
	await wait_physics_frames(30)
	assert_eq(camera.cutaway_radius(), 0.0, "open ground")
	# The camera looks north (-Z): a wall along the view, touching the player.
	var side: int = at.x + 1
	world.grid.fill_box(
		Vector3i(side, at.y, at.z - 8), Vector3i(side, at.y + 4, at.z + 12), Types.BlockId.STONE
	)
	await wait_physics_frames(30)
	assert_eq(camera.cutaway_radius(), 0.0, "wall beside")
	world.grid.fill_box(
		Vector3i(at.x - 3, at.y, at.z + 2), Vector3i(at.x, at.y + 6, at.z + 2), Types.BlockId.STONE
	)
	await wait_physics_frames(30)
	assert_eq(camera.cutaway_radius(), Cfg.Camera.CUTAWAY_RADIUS, "wall in front")


func test_no_touch_controls_without_a_touch_screen() -> void:
	await _load_level()
	assert_null(level.get_node_or_null("TouchControls"))


func test_wheel_slows_time_and_restores_it_on_release() -> void:
	var input: Types.InputState = Types.InputState.new()
	input.wheel_held = true
	input.wheel_aim = Vector2.RIGHT
	InputRouter.override(input)
	await _load_level()
	await wait_process_frames(2)
	assert_eq(Engine.time_scale, Cfg.Wheel.TIME_SCALE)
	input.wheel_held = false
	await wait_physics_frames(1)
	await wait_process_frames(2)
	assert_eq(Engine.time_scale, 1.0)


func test_touch_wheel_aims_by_dragging_from_forma() -> void:
	Debug.set_arg("touch")
	await _load_level()
	var touch: TouchControls = level.get_node("TouchControls") as TouchControls
	var forma: Control = touch.button(&"wheel")
	var press: InputEventScreenTouch = InputEventScreenTouch.new()
	press.position = forma.position + forma.size * 0.5
	press.pressed = true
	Input.parse_input_event(press)
	await wait_physics_frames(2)
	assert_eq(InputRouter.touch_wheel_aim, Vector2.ZERO, "pressing alone aims nowhere")
	var drag: InputEventScreenDrag = InputEventScreenDrag.new()
	drag.position = press.position + Vector2(200.0, 0.0)
	Input.parse_input_event(drag)
	await wait_physics_frames(2)
	assert_eq(InputRouter.touch_wheel_aim, Vector2.RIGHT)
	press.pressed = false
	Input.parse_input_event(press)
	await wait_physics_frames(2)


func test_touching_salto_jumps() -> void:
	Debug.set_arg("touch")
	await _load_level()
	var controls: TouchControls = level.get_node("TouchControls")
	for action: StringName in TouchControls.BUTTON_ACTIONS:
		assert_not_null(controls.button(action), String(action))
	watch_signals(EventBus)
	var salto: Control = controls.button(&"jump")
	_touch(salto.position + salto.size * 0.5, true)
	await wait_physics_frames(5)
	_touch(salto.position + salto.size * 0.5, false)
	await wait_physics_frames(5)
	assert_signal_emit_count(EventBus, "jumped", 1)
	assert_false(Input.is_action_pressed(&"jump"))


## The scene has loose voxels near the start, so they are removed first.
func _load_touch_level_with(voxels: int) -> void:
	Debug.set_arg("touch")
	await _load_level()
	var pickups: PickupSystem = level.get_node("PickupSystem") as PickupSystem
	pickups.clear()
	pickups.set_physics_process(false)
	Game.bag.reset()
	Game.bag.add(Types.VoxelKind.GENERIC, voxels)


func _tap_golpe() -> void:
	var golpe: Control = (level.get_node("TouchControls") as TouchControls).button(&"attack")
	var at: Vector2 = golpe.position + golpe.size * 0.5
	_touch(at, true)
	await wait_physics_frames(3)
	_touch(at, false)
	await wait_physics_frames(3)


func test_touching_golpe_draws_the_staff_and_then_swings() -> void:
	await _load_touch_level_with(10)
	Game.set_flag("staff_unlocked")
	watch_signals(EventBus)
	await _tap_golpe()
	assert_true(player.staff.armed)
	assert_eq(Game.bag.total(), 10 - Cfg.Staff.ARM_COST)
	assert_signal_not_emitted(EventBus, "swung")
	await _tap_golpe()
	assert_signal_emit_count(EventBus, "swung", 1)


func test_touching_golpe_without_voxels_says_how_many_are_missing() -> void:
	await _load_touch_level_with(1)
	Game.set_flag("staff_unlocked")
	await _tap_golpe()
	await wait_process_frames(2)
	assert_false(player.staff.armed)
	var label: Label = level.get_node("Hud/Container/StaffMessage") as Label
	assert_true(label.visible)
	assert_eq(label.text, "Faltan 3")


func test_touching_golpe_does_nothing_while_the_staff_is_locked() -> void:
	await _load_touch_level_with(10)
	await _tap_golpe()
	assert_false(player.staff.armed)
	assert_eq(player.staff_locked_time(), 0.0)
	assert_eq(Game.bag.total(), 10)


func test_touch_stick_moves() -> void:
	Debug.set_arg("touch")
	await _load_level()
	var start: Vector3 = player.position
	_touch(Vector2(200.0, 500.0), true)
	var drag: InputEventScreenDrag = InputEventScreenDrag.new()
	drag.position = Vector2(300.0, 500.0)
	drag.relative = Vector2(100.0, 0.0)
	get_viewport().push_input(drag, true)
	await wait_physics_frames(30)
	_touch(Vector2(300.0, 500.0), false)
	assert_gt(player.position.x - start.x, 2.0)
	assert_eq(InputRouter.touch_move, Vector2.ZERO)


## On web, relative can be measured from the other finger: only positions count.
func test_the_camera_ignores_the_relative_of_a_drag() -> void:
	Debug.set_arg("touch")
	await _load_level()
	_touch(Vector2(200.0, 500.0), true)
	var press: InputEventScreenTouch = InputEventScreenTouch.new()
	press.index = 1
	press.position = Vector2(900.0, 300.0)
	press.pressed = true
	get_viewport().push_input(press, true)
	var yaw: float = camera.yaw
	var drag: InputEventScreenDrag = InputEventScreenDrag.new()
	drag.index = 1
	drag.position = press.position + Vector2(10.0, 0.0)
	drag.relative = Vector2(700.0, -200.0)
	get_viewport().push_input(drag, true)
	await wait_physics_frames(2)
	var unit: float = Platform.unit_scale(get_viewport())
	var turned: float = angle_difference(yaw, camera.yaw)
	assert_almost_eq(turned, -10.0 / unit * Cfg.Camera.TOUCH_SENS, 0.001)
	press.pressed = false
	get_viewport().push_input(press, true)
	_touch(Vector2(200.0, 500.0), false)


func _touch(at: Vector2, pressed: bool) -> void:
	var event: InputEventScreenTouch = InputEventScreenTouch.new()
	event.position = at
	event.pressed = pressed
	get_viewport().push_input(event, true)
