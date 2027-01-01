extends MotorTest


func _wall_jump(normal: Vector3) -> void:
	contacts.wall_normal = normal
	_step()
	contacts.wall_normal = Vector3.ZERO
	position = Vector3.ZERO
	_press_jump()
	_step()


func test_wall_jump_height_and_distance() -> void:
	_run(0.2)
	_wall_jump(Vector3.RIGHT)
	var top: float = position.y
	var away: float = position.x
	while motor.velocity.y > 0.0:
		_step()
		top = maxf(top, position.y)
		away = position.x
	_assert_near(top, 2.2, "height")
	_assert_near(away, 4.0, "distance")


func test_cannot_grab_the_same_wall_right_away() -> void:
	_run(0.2)
	_wall_jump(Vector3.RIGHT)
	events = []
	_wall_jump(Vector3.RIGHT)
	assert_does_not_have(events, PlayerMotor.Event.WALL_JUMPED)
	_wall_jump(Vector3.LEFT)
	assert_has(events, PlayerMotor.Event.WALL_JUMPED)


func test_wall_slide_limits_the_fall() -> void:
	contacts.wall_normal = Vector3.RIGHT
	input.move = Vector2(-1.0, 0.0)
	_run(1.0)
	assert_eq(motor.state, PlayerMotor.State.WALL_SLIDE)
	assert_almost_eq(motor.velocity.y, -Cfg.Player.WALL_SLIDE_MAX_FALL, 0.001)


func test_fall_speed_is_capped() -> void:
	_run(3.0)
	assert_eq(motor.velocity.y, -Cfg.Player.MAX_FALL_SPEED)


func test_pound_hangs_falls_and_bounces() -> void:
	_run(0.3)
	input.move = Vector2(1.0, 0.0)
	input.pound_pressed = true
	var hang_steps: int = 0
	var result: PlayerMotor.Result = _step()
	while result.velocity == Vector3.ZERO and hang_steps < 60:
		hang_steps += 1
		result = _step()
	_assert_near(hang_steps * DT, 0.12, "hang")
	assert_eq(result.velocity, Vector3(0.0, -30.0, 0.0))
	contacts.on_floor = true
	result = _step()
	assert_has(events, PlayerMotor.Event.POUNDED)
	assert_does_not_have(events, PlayerMotor.Event.LANDED)
	assert_eq(result.velocity, Vector3(0.0, 4.0, 0.0))


func test_no_pound_on_the_floor() -> void:
	_stand()
	input.pound_pressed = true
	_step()
	assert_eq(motor.state, PlayerMotor.State.GROUND)


func test_ceiling_stops_the_rise() -> void:
	_stand()
	_press_jump()
	_step()
	_leave_floor()
	contacts.on_ceiling = true
	_step()
	assert_lte(motor.velocity.y, 0.0)


func test_dead_does_not_move() -> void:
	motor.kill()
	input.move = Vector2(1.0, 0.0)
	_run(0.5)
	assert_eq(position, Vector3.ZERO)


func test_slick_wall_gives_no_wall_jump_or_slide() -> void:
	_run(0.2)
	contacts.wall_slick = true
	_wall_jump(Vector3.RIGHT)
	assert_does_not_have(events, PlayerMotor.Event.WALL_JUMPED)
	contacts.wall_normal = Vector3.RIGHT
	_run(1.0)
	assert_eq(motor.state, PlayerMotor.State.AIR)
