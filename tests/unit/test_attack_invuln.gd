extends "res://tests/unit/motor_test.gd"


func test_dash_invulnerability_window() -> void:
	_stand()
	input.dash_pressed = true
	_step()
	assert_eq(motor.state, PlayerMotor.State.DASH)
	assert_true(motor.is_attack_invulnerable())

	# Step until dash finishes.
	while motor.state == PlayerMotor.State.DASH:
		assert_true(motor.is_attack_invulnerable())
		_step()

	# Still invulnerable during DASH_INVULN_EXTRA (0.05 s = 3 steps).
	assert_true(motor.is_attack_invulnerable())
	for _i: int in 4:
		_step()
	# Vulnerable well before the next dash cooldown finishes (0.4 s total).
	assert_false(motor.is_attack_invulnerable())


func test_pound_hang_vulnerable_fall_and_land_invulnerable() -> void:
	_stand()
	_press_jump(true)
	_step()
	_leave_floor()
	_step()

	input.pound_pressed = true
	_step()
	assert_eq(motor.state, PlayerMotor.State.POUND)
	assert_false(motor.is_attack_invulnerable())

	# Finish hanging and enter falling phase.
	var steps_safety: int = 0
	while not motor.is_attack_invulnerable() and steps_safety < 20:
		assert_eq(motor.state, PlayerMotor.State.POUND)
		_step()
		steps_safety += 1
	assert_true(motor.is_attack_invulnerable())
	assert_eq(motor.state, PlayerMotor.State.POUND)

	# Land and check POUND_INVULN_EXTRA (0.1 s = 6 steps).
	contacts.on_floor = true
	_step()
	assert_ne(motor.state, PlayerMotor.State.POUND)
	assert_true(motor.is_attack_invulnerable())
	_leave_floor()
	for _i: int in 7:
		_step()
	assert_false(motor.is_attack_invulnerable())


func test_normal_fall_at_max_speed_not_invulnerable() -> void:
	_leave_floor()
	for _i: int in 90:
		_step()
	assert_almost_eq(motor.velocity.y, -Cfg.Player.MAX_FALL_SPEED, 0.01)
	assert_false(motor.is_attack_invulnerable())


func test_hurt_lock_ignores_input_during_knockback() -> void:
	_stand()
	motor.apply_hurt(Vector3(-Cfg.Player.HURT_KNOCKBACK_H, Cfg.Player.HURT_KNOCKBACK_V, 0.0))
	assert_eq(motor.state, PlayerMotor.State.HURT)
	input.move = Vector2.RIGHT
	input.jump_pressed = true
	_leave_floor()
	_step()
	assert_eq(motor.state, PlayerMotor.State.HURT)
	assert_almost_eq(motor.velocity.x, -Cfg.Player.HURT_KNOCKBACK_H, 0.01)
	_run(Cfg.Player.HURT_LOCK_TIME)
	assert_ne(motor.state, PlayerMotor.State.HURT)


func test_hit_during_pound_hang_knocks_back() -> void:
	_leave_floor()
	_step()
	input.pound_pressed = true
	_step()
	assert_eq(motor.state, PlayerMotor.State.POUND)
	motor.knock_back(Vector3(-Cfg.Player.HURT_KNOCKBACK_H, Cfg.Player.HURT_KNOCKBACK_V, 0.0))
	var result: PlayerMotor.Result = _step()
	assert_eq(motor.state, PlayerMotor.State.AIR)
	assert_lt(result.velocity.x, 0.0)
	assert_gt(result.velocity.y, 0.0)
	assert_false(motor.is_attack_invulnerable())
