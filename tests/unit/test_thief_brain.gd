extends GutTest

const DT: float = 1.0 / 60.0

var brain: ThiefBrain
var sense: EnemyBrain.Sense


func before_each() -> void:
	brain = ThiefBrain.new()
	sense = EnemyBrain.Sense.new()
	sense.target_voxels = 20


func _run(seconds: float) -> void:
	for _i: int in ceili(seconds / DT):
		brain.step(DT, sense)


func test_stays_buried_until_ten_meters() -> void:
	sense.target_pos = Vector3(0, 0, 10.5)
	_run(0.5)
	assert_eq(brain.state, ThiefBrain.State.BURIED)
	assert_false(brain.can_be_hit(), "a buried thief cannot be hit")
	sense.target_pos = Vector3(0, 0, 9.5)
	brain.step(DT, sense)
	assert_eq(brain.state, ThiefBrain.State.CHASE)
	assert_true(brain.can_be_hit())


func test_sees_without_a_cone() -> void:
	sense.facing = Vector3.FORWARD
	sense.target_pos = Vector3(0, 0, 8.0)  # behind it
	brain.step(DT, sense)
	assert_eq(brain.state, ThiefBrain.State.CHASE)


func test_steals_five_flees_and_buries_itself_with_the_loot() -> void:
	sense.target_pos = Vector3(0, 0, 5.0)
	brain.step(DT, sense)
	assert_eq(brain.state, ThiefBrain.State.CHASE)
	sense.target_pos = Vector3(0, 0, 0.8)
	brain.step(DT, sense)
	assert_eq(brain.steal_request, 5)
	brain.on_stolen(5)
	assert_eq(brain.state, ThiefBrain.State.FLEE)
	assert_eq(brain.stolen, 5)
	brain.step(DT, sense)
	assert_gt(brain.wish.length(), Cfg.Enemies.THIEF_CHASE_SPEED, "flees at 9 m/s")
	sense.target_pos = Vector3(0, 0, 30.0)  # the player is left behind
	_run(Cfg.Enemies.THIEF_ESCAPE_TIME - 0.2)
	assert_eq(brain.state, ThiefBrain.State.FLEE)
	_run(0.4)
	assert_eq(brain.state, ThiefBrain.State.BURIED)
	assert_eq(brain.stolen, 5, "it keeps what it stole")


func test_steals_only_what_the_player_has() -> void:
	sense.target_voxels = 3
	sense.target_pos = Vector3(0, 0, 0.8)
	brain.state = ThiefBrain.State.CHASE
	brain.step(DT, sense)
	assert_eq(brain.steal_request, 3)


func test_does_not_steal_from_an_invulnerable_player() -> void:
	sense.target_pos = Vector3(0, 0, 0.8)
	sense.target_vulnerable = false
	brain.state = ThiefBrain.State.CHASE
	brain.step(DT, sense)
	assert_eq(brain.steal_request, 0)
