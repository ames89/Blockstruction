extends GutTest

const STEP: float = 1.0 / 60.0


func _wait(rules: ParryRules, seconds: float) -> void:
	for _i: int in roundi(seconds / STEP):
		rules.step(STEP)


func test_a_hit_inside_the_window_is_parried_and_late_ones_are_not() -> void:
	var rules: ParryRules = ParryRules.new()
	rules.press(true)
	_wait(rules, 0.1)
	assert_true(rules.try_parry())
	assert_false(rules.try_parry(), "one press, one parry")
	rules.press(true)
	_wait(rules, 0.3)
	assert_false(rules.try_parry())


func test_mashing_during_a_warning_gives_no_parry_while_locked() -> void:
	var rules: ParryRules = ParryRules.new()
	rules.press(true)
	_wait(rules, 0.25)
	for _i: int in 5:
		rules.press(true)
		assert_false(rules.try_parry())
		_wait(rules, 0.1)
	_wait(rules, Cfg.Parry.PARRY_WHIFF_LOCK)
	rules.press(true)
	assert_true(rules.try_parry())


func test_plain_swings_lock_nothing() -> void:
	var rules: ParryRules = ParryRules.new()
	rules.press(false)
	_wait(rules, 0.25)
	rules.press(false)
	assert_true(rules.try_parry())


func test_dash_parries_only_at_the_start() -> void:
	assert_true(ParryRules.dash_parries(0.05))
	assert_false(ParryRules.dash_parries(0.1))


func test_staff_parries_stagger_a_common_in_two_and_an_elite_in_three() -> void:
	for maximum: float in [Cfg.Parry.STAGGER_MAX, Cfg.Parry.STAGGER_MAX_ELITE]:
		var meter: StaggerMeter = StaggerMeter.new(maximum)
		var parries: int = 0
		while not meter.is_staggered():
			meter.add(ParryRules.stagger_of("staff"))
			parries += 1
		assert_eq(parries, 2 if maximum == Cfg.Parry.STAGGER_MAX else 3)


func test_staggered_takes_double_and_the_bar_drains_after_a_wait() -> void:
	var meter: StaggerMeter = StaggerMeter.new()
	meter.add(50.0)
	meter.step(Cfg.Parry.STAGGER_DECAY_DELAY)
	assert_eq(meter.value, 50.0)
	meter.step(1.0)
	assert_eq(meter.value, 35.0)
	assert_eq(meter.damage(1), 1)
	meter.add(100.0)
	assert_eq(meter.damage(1), 2)
	meter.step(Cfg.Parry.STAGGER_TIME)
	assert_eq(meter.value, 0.0)


func test_stagger_loot_does_not_stack_with_the_finisher() -> void:
	assert_eq(CombatRules.loot_count(10, 0, "dash", true), 15)
	assert_eq(
		CombatRules.loot_count(10, 0, "staff", true),
		ceili(10 * maxf(Cfg.Staff.FINISHER_LOOT_MULT, Cfg.Parry.STAGGER_LOOT_MULT))
	)


func test_a_glowing_thief_warns_but_takes_no_armor() -> void:
	var brain: ThiefBrain = ThiefBrain.new()
	brain.telegraph = true
	assert_true(brain.is_warning())
	assert_false(brain.is_attacking())
