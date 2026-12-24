extends GutTest
## The rules, the trail and the brain of the worm.

const DT: float = 1.0 / 60.0

var brain: WormBrain
var sense: EnemyBrain.Sense


func before_each() -> void:
	brain = WormBrain.new()
	sense = EnemyBrain.Sense.new()
	sense.target_pos = Vector3(0, 0, -100.0)


func _run(seconds: float) -> void:
	for _i: int in ceili(seconds / DT):
		brain.step(DT, sense)


func _split(length: int, broken: Array[int]) -> Array[Vector2i]:
	return WormRules.split(length, broken)


func test_breaking_the_middle_leaves_two_worms() -> void:
	assert_eq(_split(8, [3]), [Vector2i(0, 3), Vector2i(4, 4)] as Array[Vector2i])


func test_breaking_an_end_leaves_one_shorter_worm() -> void:
	assert_eq(_split(8, [0]), [Vector2i(1, 7)] as Array[Vector2i])
	assert_eq(_split(8, [7]), [Vector2i(0, 7)] as Array[Vector2i])


func test_a_piece_of_one_voxel_does_not_live() -> void:
	assert_eq(_split(8, [1]), [Vector2i(2, 6)] as Array[Vector2i])
	assert_eq(_split(3, [1]), [] as Array[Vector2i])


func test_a_worm_of_two_dies_with_any_voxel() -> void:
	assert_eq(_split(2, [0]), [] as Array[Vector2i])
	assert_eq(_split(2, [1]), [] as Array[Vector2i])


func test_two_broken_voxels_leave_up_to_three_worms() -> void:
	assert_eq(
		_split(8, [2, 5]), [Vector2i(0, 2), Vector2i(3, 2), Vector2i(6, 2)] as Array[Vector2i]
	)


func test_the_closest_voxels_break() -> void:
	var voxels: PackedVector3Array = [Vector3.ZERO, Vector3(1, 0, 0), Vector3(2, 0, 0)]
	assert_eq(WormRules.nearest(voxels, Vector3(1.8, 0, 0), 2), [2, 1] as Array[int])


func test_small_worms_are_faster_and_hurt_less() -> void:
	assert_eq(WormRules.damage(8), 3)
	assert_eq(WormRules.damage(4), 2)
	assert_eq(WormRules.damage(2), 1)
	assert_almost_eq(WormRules.speed(8), Cfg.Enemies.WORM_SPEED, 0.001)
	assert_almost_eq(WormRules.speed(2), Cfg.Enemies.WORM_SMALL_SPEED, 0.001)


func test_the_body_follows_the_path_of_the_head() -> void:
	var trail: WormTrail = WormTrail.straight(Vector3.ZERO, Vector3.BACK, 4)
	for i: int in 40:
		trail.advance(Vector3((i + 1) * 0.05, 0, 0), 4)
	var placed: PackedVector3Array = trail.place(4)
	# The head went 2 m to the side: the 3 voxels behind it are already on that line.
	for i: int in 4:
		assert_almost_eq(
			placed[i], Vector3(2.0 - i * Cfg.Enemies.WORM_SPACING, 0, 0), Vector3.ONE * 0.05
		)


func test_a_cut_piece_stays_where_it_was() -> void:
	var trail: WormTrail = WormTrail.straight(Vector3.ZERO, Vector3.BACK, 8)
	for i: int in 30:
		trail.advance(Vector3((i + 1) * 0.05, 0, 0), 8)
	var whole: PackedVector3Array = trail.place(8)
	var piece: PackedVector3Array = trail.from_voxel(3).place(5)
	for i: int in 5:
		assert_almost_eq(piece[i], whole[i + 3], Vector3.ONE * 0.05)


func test_warns_before_it_lunges_and_then_rests() -> void:
	sense.target_pos = Vector3(0, 0, -3.0)
	_run(0.05)
	assert_eq(brain.state, WormBrain.State.REAR)
	assert_true(brain.telegraph)
	assert_false(brain.hurting)
	_run(Cfg.Enemies.WORM_REAR_TIME + 0.05)
	assert_eq(brain.state, WormBrain.State.LUNGE)
	assert_true(brain.hurting)
	brain.on_hit_target()
	brain.step(DT, sense)
	assert_false(brain.hurting, "each lunge hurts once")
	_run(Cfg.Enemies.WORM_LUNGE_TIME)
	assert_eq(brain.state, WormBrain.State.REST)


func test_crawls_near_home_and_loses_the_trail() -> void:
	_run(0.1)
	assert_eq(brain.state, WormBrain.State.CRAWL)
	assert_gt(brain.wish.length(), 0.0)
	brain.alert(Vector3(9, 0, 0))
	assert_eq(brain.state, WormBrain.State.CHASE)
	_run(Cfg.Enemies.WORM_LOSE_SIGHT_TIME + 0.1)
	assert_eq(brain.state, WormBrain.State.CRAWL)
