extends MotorTest

const DIST_TOLERANCE: float = 0.08


## Held jump from a tower, second jump at the top, then a straight glide. Returns the
## distance covered with the wings open before they close or touch the ground (y = 0).
func _glide_distance_from_tower(tower: float, generic: int) -> float:
	motor.set_glider_unlocked(true)
	motor.set_glider_inventory(generic)
	input.move = Vector2.RIGHT
	_stand()
	position = Vector3(0.0, tower, 0.0)
	_press_jump(true)
	_step()
	_leave_floor()
	while motor.velocity.y > 0.0:
		_step()
	_press_jump()
	_step()
	assert_eq(motor.state, PlayerMotor.State.GLIDE)
	var from: float = position.x
	for _i: int in 600:
		_step()
		if motor.state != PlayerMotor.State.GLIDE or position.y <= 0.0:
			break
	return position.x - from


func test_glide_distances_from_six_meters() -> void:
	var expected: Dictionary[int, float] = {8: 19.0, 20: 31.0, 40: 52.0}
	for generic: int in expected:
		before_each()
		var distance: float = _glide_distance_from_tower(6.0, generic)
		var wanted: float = expected[generic]
		assert_almost_eq(distance, wanted, wanted * DIST_TOLERANCE, "%d generic" % generic)


func test_crystal_doubles_duration_effectively() -> void:
	var glider: PlayerGlider = PlayerGlider.new()
	assert_true(glider.start(10, 5))
	assert_eq(glider.effective_voxels, 20)
	assert_almost_eq(glider.duration, 3.0, 0.001)


func test_brisa_increases_max_duration() -> void:
	var glider: PlayerGlider = PlayerGlider.new()
	assert_true(glider.start(60, 0, 10))
	assert_almost_eq(glider.duration, Cfg.Glider.DURATION_MAX_BRISA, 0.001)


func test_front_wall_ends_glide() -> void:
	_open_glider(20, 0, 0, Vector2.RIGHT)
	assert_eq(motor.state, PlayerMotor.State.GLIDE)
	contacts.wall_normal = Vector3.LEFT
	var result: PlayerMotor.Result = _step()
	assert_eq(motor.state, PlayerMotor.State.AIR)
	assert_eq(result.glide_ended_reason, "wall")


func test_side_wall_enters_wall_slide_and_allows_wall_jump() -> void:
	_open_glider(20, 0, 0, Vector2.RIGHT)
	assert_eq(motor.state, PlayerMotor.State.GLIDE)
	contacts.wall_normal = Vector3.BACK
	var result: PlayerMotor.Result = _step()
	assert_eq(motor.state, PlayerMotor.State.WALL_SLIDE)
	assert_eq(result.glide_ended_reason, "wall_side")
	_press_jump(true)
	var jump_result: PlayerMotor.Result = _step()
	assert_has(jump_result.events, PlayerMotor.Event.WALL_JUMPED)


func _climb_in_updraft(generic: int) -> float:
	before_each()
	_open_glider(generic)
	motor.enter_updraft()
	var time_before: float = motor.glider.time_left
	var from: float = position.y
	_run(1.0)
	assert_eq(motor.state, PlayerMotor.State.GLIDE)
	assert_almost_eq(motor.glider.time_left, time_before, 0.001, "timer is paused")
	return position.y - from


func test_updraft_lifts_large_more_than_small_and_pauses_timer() -> void:
	var small: float = _climb_in_updraft(10)
	var large: float = _climb_in_updraft(25)
	assert_gt(small, 0.0)
	assert_gt(large, small)


func test_sphere_falls_slower_in_updraft() -> void:
	motor.enter_updraft()
	_run(0.5)
	var gravity: float = Cfg.Player.GRAVITY * Cfg.Updraft.SPHERE_GRAVITY_SCALE
	_assert_near(-motor.velocity.y, gravity * 0.5)


func test_reset_inside_an_updraft_keeps_it() -> void:
	motor.enter_updraft()
	motor.reset()
	assert_true(motor.is_in_updraft())


func test_overlapping_updrafts_stay_active() -> void:
	motor.enter_updraft()
	motor.enter_updraft()
	motor.exit_updraft()
	assert_true(motor.is_in_updraft())
	motor.exit_updraft()
	assert_false(motor.is_in_updraft())


func test_turn_180_degrees_rotates_glider() -> void:
	_open_glider(20, 0, 0, Vector2.RIGHT)
	input.move = Vector2.LEFT
	_run(0.5)
	assert_lt(motor.velocity.x, Cfg.Glider.SPEED * 0.9)
	assert_true(absf(motor.velocity.z) > 0.1)


func test_jump_cancels_glide_without_phantom_wall_jump() -> void:
	_open_glider(20, 0, 0, Vector2.RIGHT)
	contacts.wall_normal = Vector3.ZERO
	_press_jump(true)
	var result: PlayerMotor.Result = _step()
	assert_eq(motor.state, PlayerMotor.State.AIR)
	assert_eq(result.glide_ended_reason, "jump")
	assert_does_not_have(result.events, PlayerMotor.Event.WALL_JUMPED)


func test_dash_while_gliding_closes_the_wings_and_dashes() -> void:
	_open_glider(20)
	_run(0.3)
	input.dash_pressed = true
	var result: PlayerMotor.Result = _step()
	assert_eq(motor.state, PlayerMotor.State.DASH)
	assert_eq(result.glide_ended_reason, "dash")
	_assert_near(result.velocity.x, Cfg.Player.DASH_SPEED)


func test_dash_without_charge_keeps_gliding() -> void:
	_unlock()
	_leave_floor()
	input.dash_pressed = true
	_run(Cfg.Player.DASH_COOLDOWN + 0.05)
	_open_glider(20)
	input.dash_pressed = true
	_step()
	assert_eq(motor.state, PlayerMotor.State.GLIDE)


func test_floor_ends_glide_and_lands() -> void:
	_open_glider(20)
	_run(0.5)
	contacts.on_floor = true
	var result: PlayerMotor.Result = _step()
	assert_eq(motor.state, PlayerMotor.State.GROUND)
	assert_eq(result.glide_ended_reason, "floor")
	assert_has(result.events, PlayerMotor.Event.LANDED)


func test_time_ends_glide() -> void:
	_open_glider(8)
	_run(Cfg.Glider.DURATION_BASE + Cfg.Glider.DURATION_PER_VOXEL * 8.0 + 2.0 * DT)
	assert_eq(motor.state, PlayerMotor.State.AIR)
	assert_has(events, PlayerMotor.Event.GLIDE_ENDED)


func test_pound_ends_glide() -> void:
	_open_glider(20)
	input.pound_pressed = true
	var result: PlayerMotor.Result = _step()
	assert_eq(motor.state, PlayerMotor.State.POUND)
	assert_eq(result.glide_ended_reason, "pound")


func test_pound_on_cooldown_keeps_gliding() -> void:
	input.pound_pressed = true
	_step()
	_run(0.3)
	contacts.on_floor = true
	_step()
	_open_glider(20)
	assert_eq(motor.state, PlayerMotor.State.GLIDE)
	input.pound_pressed = true
	var result: PlayerMotor.Result = _step()
	assert_eq(motor.state, PlayerMotor.State.GLIDE)
	assert_gt(result.velocity.length(), 0.0)


func test_kill_ends_glide() -> void:
	_open_glider(20)
	motor.kill()
	assert_false(motor.glider.active)


func test_used_fraction_fills_up_and_pauses_in_an_updraft() -> void:
	var glider: PlayerGlider = PlayerGlider.new()
	assert_eq(glider.used_fraction(), 0.0)
	glider.start(20)
	assert_eq(glider.used_fraction(), 0.0)
	glider.step(1.5, false)
	assert_almost_eq(glider.used_fraction(), 0.5, 0.001)
	glider.step(1.0, true)
	assert_almost_eq(glider.used_fraction(), 0.5, 0.001)
	glider.step(1.5, false)
	assert_eq(glider.used_fraction(), 1.0)
