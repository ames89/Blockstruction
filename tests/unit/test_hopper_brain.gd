extends GutTest

const DT: float = 1.0 / 60.0

var brain: HopperBrain
var sense: EnemyBrain.Sense


func before_each() -> void:
	brain = HopperBrain.new()
	sense = EnemyBrain.Sense.new()
	sense.target_pos = Vector3(0, 0, -100.0)


func _run(seconds: float) -> void:
	for _i: int in ceili(seconds / DT):
		brain.step(DT, sense)


## Steps until it leaps, up to 3 s. Returns whether it did.
func _until_leap() -> bool:
	for _i: int in 180:
		brain.step(DT, sense)
		if brain.jump > 0.0:
			return true
	return false


func test_never_moves_on_the_floor() -> void:
	sense.target_pos = Vector3(0, 0, -10.0)
	for _i: int in 180:
		brain.step(DT, sense)
		if brain.state != HopperBrain.State.AIR:
			assert_eq(brain.wish, Vector3.ZERO)


func test_glows_while_it_crouches_at_the_player() -> void:
	sense.target_pos = Vector3(0, 0, -10.0)
	_run(Cfg.Enemies.HOPPER_REST + 0.1)
	assert_eq(brain.state, HopperBrain.State.CROUCH)
	assert_true(brain.telegraph)


func test_a_leap_lands_on_the_player_or_as_far_as_it_reaches() -> void:
	for distance: float in [3.0, 12.0]:
		before_each()
		sense.target_pos = Vector3(0, 0, -distance)
		assert_true(_until_leap())
		var reached: float = -brain.wish.z * HopperBrain.flight_time()
		assert_almost_eq(reached, minf(distance, Cfg.Enemies.HOPPER_LEAP_RANGE), 0.01)


func test_hurts_only_in_the_air_and_once_per_leap() -> void:
	sense.target_pos = Vector3(0, 0, -3.0)
	assert_true(_until_leap())
	assert_false(brain.hurting)
	sense.on_floor = false
	brain.step(DT, sense)
	assert_true(brain.hurting)
	brain.on_hit_target()
	brain.step(DT, sense)
	assert_false(brain.hurting)
	_run(0.5)
	sense.on_floor = true
	brain.step(DT, sense)
	assert_eq(brain.state, HopperBrain.State.REST)


func test_a_hit_cancels_the_leap() -> void:
	sense.target_pos = Vector3(0, 0, -3.0)
	_run(Cfg.Enemies.HOPPER_REST + 0.1)
	brain.stun(Cfg.Enemies.SOLDIER_STUN)
	brain.step(DT, sense)
	assert_eq(brain.jump, 0.0)
	assert_eq(brain.state, HopperBrain.State.REST)


func test_hops_near_home_while_alone() -> void:
	assert_true(_until_leap())
	assert_false(brain.telegraph)
	var reached: float = brain.wish.length() * HopperBrain.flight_time()
	assert_almost_eq(reached, Cfg.Enemies.HOPPER_IDLE_RADIUS, 0.01)


func test_noise_wakes_it_and_it_forgets_later() -> void:
	brain.alert(Vector3(5, 0, 0))
	assert_false(brain.is_idle())
	_run(Cfg.Enemies.HOPPER_LOSE_SIGHT_TIME + 0.1)
	assert_true(brain.is_idle())
