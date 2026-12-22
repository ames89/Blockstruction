extends GutTest

const DT: float = 1.0 / 60.0

var brain: BirdBrain
var sense: EnemyBrain.Sense


func before_each() -> void:
	brain = BirdBrain.new()
	sense = EnemyBrain.Sense.new()
	sense.self_pos = Vector3(8, 8, 0)
	sense.target_pos = Vector3(8, 0, 10)


func _run(seconds: float) -> void:
	for _i: int in ceili(seconds / DT):
		brain.step(DT, sense)
		sense.self_pos += brain.wish * DT


func test_ignores_a_player_on_the_ground() -> void:
	sense.target_air_time = 0.0
	_run(1.0)
	assert_eq(brain.state, BirdBrain.State.PATROL)


func test_needs_more_than_point_six_seconds_in_the_air() -> void:
	sense.target_air_time = 0.5
	_run(0.3)
	assert_eq(brain.state, BirdBrain.State.PATROL)
	sense.target_air_time = 0.7
	brain.step(DT, sense)
	assert_eq(brain.state, BirdBrain.State.TELEGRAPH)


func test_notices_a_glider_at_any_air_time() -> void:
	sense.target_gliding = true
	brain.step(DT, sense)
	assert_eq(brain.state, BirdBrain.State.TELEGRAPH)


func test_does_not_notice_beyond_eighteen_meters() -> void:
	sense.target_gliding = true
	sense.target_pos = Vector3(8, 0, 40)
	brain.step(DT, sense)
	assert_eq(brain.state, BirdBrain.State.PATROL)


func test_screeches_half_a_second_then_dives_at_the_predicted_spot() -> void:
	sense.target_gliding = true
	sense.target_vel = Vector3(10, 0, 0)
	brain.step(DT, sense)
	assert_true(brain.telegraph or brain.state == BirdBrain.State.TELEGRAPH)
	for _i: int in ceili(Cfg.Enemies.BIRD_TELEGRAPH / DT) + 1:
		brain.step(DT, sense)
	assert_eq(brain.state, BirdBrain.State.DIVE)
	assert_eq(brain.dive_target, sense.target_pos + Vector3(3, 0, 0), "0.3 s ahead")
	brain.step(DT, sense)
	assert_almost_eq(brain.wish.length(), Cfg.Enemies.BIRD_DIVE_SPEED, 0.01)
	assert_true(brain.diving)


func test_climbs_then_waits_two_and_a_half_seconds() -> void:
	brain.state = BirdBrain.State.RISE
	sense.self_pos = Vector3(8, 0.5, 0)
	var guard: int = 0
	while brain.state == BirdBrain.State.RISE and guard < 600:
		_run(DT)
		guard += 1
	assert_eq(brain.state, BirdBrain.State.WAIT)
	_run(Cfg.Enemies.BIRD_COOLDOWN - 0.2)
	assert_eq(brain.state, BirdBrain.State.WAIT)
	_run(0.4)
	assert_eq(brain.state, BirdBrain.State.PATROL)


func test_patrol_keeps_to_the_circle() -> void:
	_run(10.0)
	var around: Vector3 = Vector3(sense.self_pos.x, 0.0, sense.self_pos.z)
	assert_almost_eq(around.length(), Cfg.Enemies.BIRD_CIRCLE_RADIUS, 1.0)
	assert_almost_eq(sense.self_pos.y, Cfg.Enemies.BIRD_CIRCLE_HEIGHT, 0.5)


func test_hangs_where_it_attacked_before_climbing() -> void:
	brain.state = BirdBrain.State.DIVE
	sense.self_pos = Vector3(8, 0.5, 0)
	brain.on_hit_target()
	var at: Vector3 = sense.self_pos
	_run(Cfg.Enemies.BIRD_HOVER_TIME - 0.05)
	assert_eq(brain.state, BirdBrain.State.HOVER)
	assert_eq(sense.self_pos, at)
	assert_false(brain.diving)
	_run(0.1)
	assert_eq(brain.state, BirdBrain.State.RISE)


func test_a_missed_dive_also_hangs() -> void:
	brain.state = BirdBrain.State.DIVE
	brain.dive_target = sense.self_pos
	brain.step(DT, sense)
	assert_eq(brain.state, BirdBrain.State.HOVER)
