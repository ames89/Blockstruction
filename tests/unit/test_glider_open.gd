extends MotorTest
## When the double jump opens the wings, and when it must not.


func test_locked_glider_does_not_open() -> void:
	motor.set_glider_unlocked(false)
	motor.set_glider_inventory(20)
	_leave_floor()
	_press_jump()
	_step()
	assert_eq(motor.state, PlayerMotor.State.AIR)


func test_too_few_voxels_do_not_open() -> void:
	_open_glider(Cfg.Glider.MIN_VOXELS - 1)
	assert_eq(motor.state, PlayerMotor.State.AIR)


func test_air_dash_does_not_open() -> void:
	_unlock()
	_leave_floor()
	input.dash_pressed = true
	_run(Cfg.Player.DASH_TIME + 0.05)
	assert_eq(motor.state, PlayerMotor.State.AIR)
	assert_does_not_have(events, PlayerMotor.Event.GLIDE_STARTED)


func test_jump_pressed_during_a_dash_opens_after_it() -> void:
	_unlock()
	_leave_floor()
	input.dash_pressed = true
	_run(Cfg.Player.DASH_TIME - 0.05)
	_press_jump()
	_run(0.1)
	assert_eq(motor.state, PlayerMotor.State.GLIDE)


func test_opens_once_until_the_floor() -> void:
	_open_glider(20)
	_press_jump()
	_step()
	_run(0.2)
	_open_glider(20)
	assert_eq(motor.state, PlayerMotor.State.AIR, "no second glide in the same jump")
	_run(0.2)
	_stand()
	_open_glider(20)
	assert_eq(motor.state, PlayerMotor.State.AIR, "coyote jump goes first")
	_open_glider(20)
	assert_eq(motor.state, PlayerMotor.State.GLIDE)


func test_early_jump_near_the_floor_is_buffered() -> void:
	_unlock()
	_leave_floor()
	_run(0.3)
	contacts.floor_soon = true
	_press_jump()
	_step()
	assert_eq(motor.state, PlayerMotor.State.AIR)
	contacts.on_floor = true
	var result: PlayerMotor.Result = _step()
	assert_has(result.events, PlayerMotor.Event.JUMPED)


func test_wall_jump_goes_before_the_wings() -> void:
	_unlock()
	_leave_floor()
	contacts.wall_normal = Vector3.LEFT
	_press_jump()
	var result: PlayerMotor.Result = _step()
	assert_has(result.events, PlayerMotor.Event.WALL_JUMPED)
	assert_ne(motor.state, PlayerMotor.State.GLIDE)


func test_size_is_fixed_when_the_wings_open() -> void:
	_open_glider(25)
	motor.set_glider_inventory(8)
	_step()
	assert_eq(motor.glider.wing_scale, Cfg.Glider.LARGE_WING_SCALE)
