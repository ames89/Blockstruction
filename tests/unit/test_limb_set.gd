extends GutTest


func test_it_cuts_the_closest_side() -> void:
	var wings: LimbSet = LimbSet.new(LimbSet.WINGS)
	assert_eq(wings.cut(Vector3(1, -1, 0), 1), [1])
	assert_eq(wings.lean(), 1.0, "leans to the side it lost")
	assert_eq(wings.cut(Vector3(1, -1, 0), 5), [0], "only what is left")
	assert_eq(wings.lean(), 0.0)


func test_the_barrel_goes_from_the_tip_to_the_base() -> void:
	var barrel: LimbSet = LimbSet.new(LimbSet.BARREL, true)
	assert_eq(barrel.cut(Vector3(0, 0, 5), 2), [0, 1])
	assert_true(barrel.has(2))


func test_the_scale_falls_with_each_limb() -> void:
	var hands: LimbSet = LimbSet.new(LimbSet.HANDS)
	assert_eq(hands.scale(0.2), 1.0)
	hands.cut(Vector3.LEFT, 1)
	assert_almost_eq(hands.scale(0.2), 0.6, 0.001)
	hands.cut(Vector3.LEFT, 1)
	assert_almost_eq(hands.scale(0.2), 0.2, 0.001)


func test_a_thief_with_one_hand_steals_less() -> void:
	var thief: ThiefBrain = ThiefBrain.new()
	assert_eq(thief.steal_amount(), Cfg.Enemies.THIEF_STEAL)
	thief.limb_scale = 0.6
	assert_eq(thief.steal_amount(), 3)


func test_a_bird_with_one_wing_flies_slower() -> void:
	var bird: BirdBrain = BirdBrain.new()
	bird.limb_scale = 0.65
	var sense: EnemyBrain.Sense = EnemyBrain.Sense.new()
	sense.target_alive = false
	sense.self_pos = Vector3(Cfg.Enemies.BIRD_CIRCLE_RADIUS, Cfg.Enemies.BIRD_CIRCLE_HEIGHT, 0)
	bird.step(0.016, sense)
	assert_almost_eq(bird.wish.length(), Cfg.Enemies.BIRD_PATROL_SPEED * 0.65, 0.01)


func test_a_hopper_with_one_leg_leaps_shorter_and_lower() -> void:
	var hopper: HopperBrain = HopperBrain.new()
	hopper.limb_scale = 0.6
	var sense: EnemyBrain.Sense = EnemyBrain.Sense.new()
	sense.target_pos = Vector3(10, 0, 0)
	for _i: int in 300:
		hopper.step(0.016, sense)
		if hopper.jump > 0.0:
			break
	assert_almost_eq(hopper.jump, HopperBrain.jump_speed(0.6), 0.001)
	var reached: float = hopper.wish.length() * HopperBrain.flight_time(0.6)
	assert_almost_eq(reached, Cfg.Enemies.HOPPER_LEAP_RANGE * 0.6, 0.01)
