extends GutTest

const GLIDE_SCENE: PackedScene = preload("res://tests/scenes/glide.tscn")
const TOWER_TOP: float = 6.0
const GAP: float = 14.0
const UPDRAFT_X: float = 32.0

var player: PlayerBody
var input: Types.InputState


func before_each() -> void:
	Game.reset()
	input = Types.InputState.new()
	InputRouter.override(input)
	add_child_autofree(GLIDE_SCENE.instantiate())
	player = get_tree().get_first_node_in_group(PlayerBody.GROUP) as PlayerBody
	watch_signals(EventBus)


func after_each() -> void:
	InputRouter.clear_override()
	Game.reset()


func _double_jump() -> void:
	input.move = Vector2.RIGHT
	input.jump_pressed = true
	input.jump_held = true
	await wait_physics_frames(20)
	input.jump_pressed = true
	await wait_physics_frames(3)
	assert_eq(player.motor.state, PlayerMotor.State.GLIDE)


func test_double_jump_crosses_14m_gap() -> void:
	await wait_physics_frames(10)
	await _double_jump()
	assert_signal_emit_count(EventBus, "glide_started", 1)
	for _i: int in 180:
		await wait_physics_frames(1)
		if player.global_position.x > GAP:
			break
	assert_gt(player.global_position.x, GAP)
	assert_gt(player.global_position.y, TOWER_TOP, "above the far platform")


func test_each_flight_uses_up_voxels_when_it_ends() -> void:
	await wait_physics_frames(10)
	var before: int = Game.bag.total()
	await _double_jump()
	assert_eq(Game.bag.total(), before, "nothing is spent while flying")
	input.jump_pressed = true
	await wait_physics_frames(3)
	assert_eq(Game.bag.total(), before - Cfg.Glider.FLIGHT_COST)


func test_respawn_mid_flight_costs_nothing() -> void:
	await wait_physics_frames(10)
	var before: int = Game.bag.total()
	await _double_jump()
	player.respawn_at(Vector3(-2.0, 6.5, 0.0))
	assert_eq(Game.bag.total(), before)


func test_updraft_lifts_the_glider_and_pauses_the_time() -> void:
	# Already in the air: one press opens the wings.
	player.respawn_at(Vector3(UPDRAFT_X - 12.0, 9.0, 0.0))
	input.move = Vector2.RIGHT
	input.jump_pressed = true
	await wait_physics_frames(3)
	assert_eq(player.motor.state, PlayerMotor.State.GLIDE)
	for _i: int in 120:
		await wait_physics_frames(1)
		if player.motor.is_in_updraft():
			break
	assert_true(player.motor.is_in_updraft())
	var height: float = player.global_position.y
	var time_left: float = player.motor.glider.time_left
	await wait_physics_frames(20)
	assert_true(player.motor.is_in_updraft())
	assert_gt(player.global_position.y, height)
	assert_almost_eq(player.motor.glider.time_left, time_left, 0.001)
	await wait_physics_frames(60)
	assert_false(player.motor.is_in_updraft())


func test_respawn_inside_the_same_updraft_stays_in_it() -> void:
	player.respawn_at(Vector3(UPDRAFT_X, 12.0, 0.0))
	await wait_physics_frames(5)
	assert_true(player.motor.is_in_updraft())
	player.respawn_at(Vector3(UPDRAFT_X, 11.0, 0.0))
	await wait_physics_frames(5)
	assert_true(player.motor.is_in_updraft())


func test_hurt_and_respawn_end_the_glide_once() -> void:
	await wait_physics_frames(10)
	await _double_jump()
	player.hurt(1, player.global_position + Vector3.RIGHT)
	assert_signal_emitted_with_parameters(EventBus, "glide_ended", ["hurt"])
	player.respawn_at(Vector3(-2.0, 6.5, 0.0))
	assert_signal_emit_count(EventBus, "glide_ended", 1)
	await wait_physics_frames(10)
	await _double_jump()
	player.respawn_at(Vector3(-2.0, 6.5, 0.0))
	assert_signal_emitted_with_parameters(EventBus, "glide_ended", ["respawn"])
	assert_signal_emit_count(EventBus, "glide_ended", 2)


func test_early_jump_before_landing_jumps_instead_of_gliding() -> void:
	player.respawn_at(Vector3(-4.0, 9.0, 0.0))
	for _i: int in 60:
		await wait_physics_frames(1)
		if player.global_position.y < TOWER_TOP + Cfg.Player.RADIUS + 0.6:
			break
	assert_false(player.is_on_floor())
	input.jump_pressed = true
	await wait_physics_frames(10)
	assert_signal_emit_count(EventBus, "jumped", 1)
	assert_signal_not_emitted(EventBus, "glide_started")


func test_timer_circle_shows_after_a_delay_and_only_while_gliding() -> void:
	var circle: GlideTimer = get_tree().root.find_child("GlideTimer", true, false) as GlideTimer
	await wait_physics_frames(10)
	assert_false(circle.visible)
	await _double_jump()
	await wait_process_frames(2)
	assert_false(circle.visible, "hidden at first")
	await wait_seconds(Cfg.Hud.PIE_DELAY + 0.1)
	assert_true(circle.visible)
	input.jump_pressed = true
	await wait_physics_frames(3)
	await wait_process_frames(2)
	assert_false(circle.visible)
