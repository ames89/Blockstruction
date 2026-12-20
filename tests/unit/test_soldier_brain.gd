extends GutTest

const DT: float = 1.0 / 60.0

var brain: SoldierBrain
var sense: EnemyBrain.Sense


func before_each() -> void:
	brain = SoldierBrain.new()
	sense = EnemyBrain.Sense.new()
	sense.facing = Vector3.FORWARD
	sense.self_pos = Vector3.ZERO
	sense.target_pos = Vector3(0, 0, -100.0)


func _run(seconds: float) -> void:
	for _i: int in ceili(seconds / DT):
		brain.step(DT, sense)


func test_sees_inside_range_and_cone() -> void:
	sense.target_pos = Vector3(0, 0, -13.0)
	brain.step(DT, sense)
	assert_eq(brain.state, SoldierBrain.State.CHASE)


func test_does_not_see_beyond_range() -> void:
	sense.target_pos = Vector3(0, 0, -14.5)
	_run(0.5)
	assert_eq(brain.state, SoldierBrain.State.PATROL)


func test_does_not_see_outside_the_cone() -> void:
	sense.target_pos = Vector3(0, 0, 10.0)  # behind
	_run(0.5)
	assert_eq(brain.state, SoldierBrain.State.PATROL)
	sense.target_pos = Vector3(sin(deg_to_rad(70.0)), 0, -cos(deg_to_rad(70.0))) * 8.0
	_run(0.5)
	assert_eq(brain.state, SoldierBrain.State.PATROL, "70° is outside a 120° cone")
	sense.target_pos = Vector3(sin(deg_to_rad(50.0)), 0, -cos(deg_to_rad(50.0))) * 8.0
	brain.step(DT, sense)
	assert_eq(brain.state, SoldierBrain.State.CHASE)


func test_does_not_see_through_a_wall() -> void:
	sense.target_pos = Vector3(0, 0, -5.0)
	sense.can_see = false
	_run(0.5)
	assert_eq(brain.state, SoldierBrain.State.PATROL)


## Sees the target and starts the charge.
func _charge() -> void:
	sense.target_pos = Vector3(0, 0, -1.7)
	brain.step(DT, sense)  # PATROL -> CHASE
	brain.step(DT, sense)  # CHASE -> TELEGRAPH


func test_charges_at_attack_range_not_before() -> void:
	sense.target_pos = Vector3(0, 0, -2.5)
	brain.step(DT, sense)
	assert_eq(brain.state, SoldierBrain.State.CHASE)
	sense.target_pos = Vector3(0, 0, -1.7)
	brain.step(DT, sense)
	assert_eq(brain.state, SoldierBrain.State.TELEGRAPH)
	assert_true(brain.telegraph)


func test_warning_strike_and_rest_times() -> void:
	_charge()
	_run(Cfg.Enemies.SOLDIER_TELEGRAPH - 0.05)
	assert_eq(brain.state, SoldierBrain.State.TELEGRAPH)
	_run(0.1)
	assert_eq(brain.state, SoldierBrain.State.STRIKE)
	assert_true(brain.striking)
	_run(Cfg.Enemies.SOLDIER_ATTACK_TIME + 0.03)
	assert_eq(brain.state, SoldierBrain.State.RECOVER)
	_run(Cfg.Enemies.SOLDIER_ATTACK_COOLDOWN - 0.1)
	assert_eq(brain.state, SoldierBrain.State.RECOVER)
	_run(0.2)
	assert_ne(brain.state, SoldierBrain.State.RECOVER)


func test_elite_warns_twenty_percent_faster() -> void:
	brain.elite = true
	_charge()
	_run(Cfg.Enemies.SOLDIER_TELEGRAPH * 0.8 + 0.05)
	assert_eq(brain.state, SoldierBrain.State.STRIKE)


func test_strike_reach_and_arc() -> void:
	_charge()
	_run(Cfg.Enemies.SOLDIER_TELEGRAPH + 0.05)
	assert_true(brain.strike_hits(Vector3.ZERO, Vector3(0, 0, -2.0)))
	assert_false(brain.strike_hits(Vector3.ZERO, Vector3(0, 0, -2.5)), "too far")
	assert_false(brain.strike_hits(Vector3.ZERO, Vector3(0, 0, 1.5)), "behind")
	assert_false(brain.strike_hits(Vector3.ZERO, Vector3(1.8, 0, -0.2)), "outside 90°")


func test_stun_cancels_the_attack() -> void:
	_charge()
	assert_eq(brain.state, SoldierBrain.State.TELEGRAPH)
	brain.stun(Cfg.Enemies.SOLDIER_STUN)
	assert_eq(brain.state, SoldierBrain.State.CHASE)
	brain.step(DT, sense)
	assert_true(brain.is_stunned())
	assert_eq(brain.wish, Vector3.ZERO)
	_run(Cfg.Enemies.SOLDIER_STUN + 0.05)
	assert_false(brain.is_stunned())


func test_loses_the_trail_after_four_seconds() -> void:
	sense.target_pos = Vector3(0, 0, -10.0)
	brain.step(DT, sense)
	assert_eq(brain.state, SoldierBrain.State.CHASE)
	sense.can_see = false
	_run(Cfg.Enemies.SOLDIER_LOSE_SIGHT_TIME - 0.2)
	assert_eq(brain.state, SoldierBrain.State.CHASE)
	_run(0.4)
	assert_eq(brain.state, SoldierBrain.State.PATROL)


func test_patrols_between_two_points() -> void:
	brain.set_patrol(Vector3.ZERO, Vector3(6, 0, 0))
	brain.step(DT, sense)
	assert_almost_eq(brain.wish.x, Cfg.Enemies.SOLDIER_PATROL_SPEED, 0.01)
	sense.self_pos = Vector3(5.8, 0, 0)
	brain.step(DT, sense)  # arrives, turns around
	brain.step(DT, sense)
	assert_lt(brain.wish.x, 0.0)


func test_noise_alerts_only_a_resting_soldier() -> void:
	brain.alert(Vector3(5, 0, 5))
	assert_eq(brain.state, SoldierBrain.State.ALERT)
	brain.step(DT, sense)
	assert_gt(brain.wish.length(), Cfg.Enemies.SOLDIER_PATROL_SPEED, "runs, not strolls")
	brain.state = SoldierBrain.State.CHASE
	brain.alert(Vector3(9, 0, 9))
	assert_eq(brain.state, SoldierBrain.State.CHASE)
