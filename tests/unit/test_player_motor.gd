extends MotorTest


func test_rolls_up_to_full_speed() -> void:
	contacts.on_floor = true
	input.move = Vector2(0.0, -1.0)
	_run(2.0)
	_assert_near(-motor.velocity.z, 8.5)
	assert_eq(motor.state, PlayerMotor.State.GROUND)


func test_jump_released_on_first_step() -> void:
	_assert_near(_jump_height(false), 1.4)


func test_jump_held() -> void:
	_assert_near(_jump_height(true), 1.85)


func test_coyote_jump_shortly_after_the_edge() -> void:
	_stand()
	_leave_floor()
	_run(0.09 - DT)
	_press_jump()
	_step()
	assert_has(events, PlayerMotor.Event.JUMPED)


func test_no_coyote_jump_after_the_window() -> void:
	_stand()
	_leave_floor()
	_run(0.12)
	_press_jump()
	_step()
	assert_does_not_have(events, PlayerMotor.Event.JUMPED)


func test_buffered_jump_fires_on_landing() -> void:
	_run(0.3)  # falling
	_press_jump()
	_run(0.13)
	assert_does_not_have(events, PlayerMotor.Event.JUMPED)
	contacts.on_floor = true
	_step()
	assert_has(events, PlayerMotor.Event.LANDED)
	assert_has(events, PlayerMotor.Event.JUMPED)


func test_dash_is_flat_and_covers_the_distance() -> void:
	_run(0.2)  # falling
	position = Vector3.ZERO
	input.move = Vector2(1.0, 0.0)
	input.dash_pressed = true
	var result: PlayerMotor.Result = _step()
	while motor.state == PlayerMotor.State.DASH:
		assert_eq(result.velocity.y, 0.0)
		result = _step()
	assert_eq(result.velocity.y, 0.0)
	_assert_near(position.x, 3.4)
	_assert_near(motor.velocity.x, 21.0 * 0.55)


func test_dash_direction_prefers_input_then_movement_then_camera() -> void:
	_stand()
	input.dash_pressed = true
	motor.step(input, DT, contacts, PI * 0.5)
	assert_almost_eq(motor.velocity.normalized(), Vector3.LEFT, Vector3.ONE * 0.001)

	motor.reset()
	input = Types.InputState.new()
	motor.velocity = Vector3(3.0, 0.0, 0.0)
	input.dash_pressed = true
	_step()
	assert_almost_eq(motor.velocity.normalized(), Vector3.RIGHT, Vector3.ONE * 0.001)

	motor.reset()
	motor.velocity = Vector3(3.0, 0.0, 0.0)
	input.move = Vector2(0.0, 1.0)
	input.dash_pressed = true
	_step()
	assert_almost_eq(motor.velocity.normalized(), Vector3.BACK, Vector3.ONE * 0.001)


func _dash() -> bool:
	events = []
	input.dash_pressed = true
	_step()
	var dashed: bool = events.has(PlayerMotor.Event.DASHED)
	_run(0.5)  # past the dash and its cooldown
	return dashed


func test_one_air_dash_recharged_by_the_floor() -> void:
	assert_true(_dash())
	assert_false(_dash())
	_stand()
	_leave_floor()
	assert_true(_dash())


func test_one_air_dash_recharged_by_a_wall_jump() -> void:
	assert_true(_dash())
	contacts.wall_normal = Vector3.RIGHT
	_step()
	contacts.wall_normal = Vector3.ZERO
	_press_jump()
	_step()
	assert_has(events, PlayerMotor.Event.WALL_JUMPED)
	_run(0.5)
	assert_true(_dash())


func test_ground_dashes_do_not_use_the_air_dash() -> void:
	_stand()
	assert_true(_dash())
	assert_true(_dash())
	assert_eq(motor.air_dashes, Cfg.Player.AIR_DASHES)


func test_dash_buffered_during_cooldown() -> void:
	_stand()
	input.dash_pressed = true
	_step()
	_run(0.3)
	events = []
	input.dash_pressed = true
	_run(0.12)
	assert_has(events, PlayerMotor.Event.DASHED)
