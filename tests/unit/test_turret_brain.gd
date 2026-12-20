extends GutTest

const DT: float = 1.0 / 60.0

var brain: TurretBrain
var sense: EnemyBrain.Sense


func before_each() -> void:
	brain = TurretBrain.new()
	sense = EnemyBrain.Sense.new()


## Runs and returns the times (s) at which it fired.
func _run(seconds: float) -> Array[float]:
	var shots: Array[float] = []
	var elapsed: float = 0.0
	for _i: int in ceili(seconds / DT):
		brain.step(DT, sense)
		elapsed += DT
		if brain.fire:
			shots.append(elapsed)
	return shots


func test_detects_inside_twenty_meters_only() -> void:
	sense.target_pos = Vector3(0, 0, -19.0)
	brain.step(DT, sense)
	assert_eq(brain.state, TurretBrain.State.AIM)
	sense.target_pos = Vector3(0, 0, -21.0)
	brain.step(DT, sense)
	assert_eq(brain.state, TurretBrain.State.IDLE)


func test_does_not_see_through_a_wall() -> void:
	sense.target_pos = Vector3(0, 0, -5.0)
	sense.can_see = false
	var shots: Array[float] = _run(4.0)
	assert_eq(shots.size(), 0)
	assert_eq(brain.state, TurretBrain.State.IDLE)


func test_fires_every_one_point_eight_seconds() -> void:
	sense.target_pos = Vector3(0, 0, -10.0)
	var shots: Array[float] = _run(5.6)
	assert_eq(shots.size(), 3)
	assert_almost_eq(shots[0], 1.8, 0.05)
	assert_almost_eq(shots[1] - shots[0], 1.8, 0.05)


func test_glows_the_last_point_four_seconds() -> void:
	sense.target_pos = Vector3(0, 0, -10.0)
	var glow_start: float = -1.0
	var elapsed: float = 0.0
	for _i: int in ceili(1.8 / DT):
		brain.step(DT, sense)
		elapsed += DT
		if brain.telegraph and glow_start < 0.0:
			glow_start = elapsed
	assert_almost_eq(glow_start, 1.8 - Cfg.Enemies.TURRET_TELEGRAPH, 0.05)


func test_elite_glows_twenty_percent_less() -> void:
	brain.elite = true
	sense.target_pos = Vector3(0, 0, -10.0)
	var glow_start: float = -1.0
	var elapsed: float = 0.0
	for _i: int in ceili(1.8 / DT):
		brain.step(DT, sense)
		elapsed += DT
		if brain.telegraph and glow_start < 0.0:
			glow_start = elapsed
	assert_almost_eq(glow_start, 1.8 - Cfg.Enemies.TURRET_TELEGRAPH * 0.8, 0.05)


func test_turns_at_three_radians_per_second() -> void:
	sense.target_pos = Vector3(-10.0, 0, 0)  # 90° to the left of -Z
	for _i: int in 30:
		brain.step(DT, sense)
	assert_almost_eq(brain.yaw, Cfg.Enemies.TURRET_TURN_SPEED * 0.5, 0.05)
	assert_almost_eq(brain.yaw, 1.5, 0.05)


func test_does_not_fire_before_it_is_aimed() -> void:
	sense.target_pos = Vector3(10.0, 0, 0)  # 90° away: needs ~0.5 s to aim
	var shots: Array[float] = _run(2.0)
	assert_eq(shots.size(), 1)
	assert_gte(absf(TurretBrain.yaw_to(Vector3.RIGHT) - brain.yaw), 0.0)
