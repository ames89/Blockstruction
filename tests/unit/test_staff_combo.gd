extends GutTest


## Direction across the swing, perpendicular to the aim, seen from the camera.
func _slope(swing: StaffCombo.Swing) -> Vector3:
	return swing.plane(0.0) * Vector3.RIGHT


func test_flat_then_tilted_then_across_and_over_again() -> void:
	var combo: StaffCombo = StaffCombo.new()
	combo.advance()
	assert_eq(combo.swing.tilt, 0.0)
	combo.advance()
	var second: Vector3 = _slope(combo.swing)
	assert_almost_eq(absf(combo.swing.tilt), PI * 0.25, 0.001)
	combo.advance()
	assert_almost_eq(second.dot(_slope(combo.swing)), 0.0, 0.001, "perpendicular")
	combo.advance()
	assert_eq(combo.swing.tilt, 0.0)


func test_a_pause_starts_over() -> void:
	var combo: StaffCombo = StaffCombo.new()
	combo.advance()
	combo.step(Cfg.Staff.COOLDOWN)
	combo.advance()
	assert_ne(combo.swing.tilt, 0.0, "the cooldown does not cut the chain")
	combo.step(Cfg.Staff.COMBO_RESET)
	combo.advance()
	assert_eq(combo.swing.tilt, 0.0)


func test_the_side_of_the_second_swing_varies() -> void:
	var combo: StaffCombo = StaffCombo.new()
	var sides: Dictionary = {}
	for _i: int in 20:
		combo.advance()
		combo.advance()
		sides[signf(combo.swing.tilt)] = true
		combo.advance()
	assert_eq(sides.size(), 2)


func test_tilted_swings_come_down_and_stay_over_the_floor() -> void:
	var combo: StaffCombo = StaffCombo.new()
	combo.advance()
	for _i: int in 2:
		combo.advance()
		var ends: Array[float] = []
		for progress: float in [0.0, 1.0]:
			var tip: Vector3 = Vector3.FORWARD.rotated(Vector3.UP, combo.swing.angle(progress))
			tip = combo.swing.plane(0.0) * tip * Cfg.Staff.REACH
			ends.append(tip.y + combo.swing.lift())
		assert_gt(ends[0], 1.5, "starts high")
		assert_between(ends[1], -0.75, 0.0, "ends low, about at the floor")


func test_every_swing_crosses_the_aim_and_knows_when() -> void:
	var combo: StaffCombo = StaffCombo.new()
	for _i: int in 3:
		combo.advance()
		var ahead: float = combo.swing.progress_at(Vector3(0, 0.3, -1))
		assert_almost_eq(combo.swing.angle(ahead), 0.0, 0.001)
	combo.advance()
	assert_almost_eq(combo.swing.progress_at(Vector3(-1, 0, 0)), 0.0, 0.001, "left")
	assert_eq(combo.swing.progress_at(Vector3(1, 0, 0)), Cfg.Staff.SWING_HOLD_MAX, "right")
