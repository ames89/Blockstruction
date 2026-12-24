extends GutTest

const LOW_FRONT: Vector3 = Vector3(0.1, -0.55, -1.5)
const HIGH_FRONT: Vector3 = Vector3(0.1, 0.5, -1.5)

var body: SoldierBody


func before_each() -> void:
	body = SoldierBody.new()


func test_from_the_floor_it_cuts_the_closest_leg_and_from_the_air_an_arm() -> void:
	assert_eq(body.cut(LOW_FRONT, 1), [SoldierBody.Part.RIGHT_LEG])
	assert_eq(body.cut(HIGH_FRONT, 1), [SoldierBody.Part.WEAPON_ARM])
	assert_true(body.has(SoldierBody.Part.LEFT_LEG))
	assert_true(body.has(SoldierBody.Part.FREE_ARM))


func test_each_lost_leg_slows_it_more() -> void:
	assert_eq(body.speed_scale(), 1.0)
	body.cut(LOW_FRONT, 1)
	assert_eq(body.speed_scale(), Cfg.Enemies.SOLDIER_LIMP_SCALE)
	assert_eq(body.lean(), 1.0, "leans to the leg it lost")
	assert_eq(body.drop(), 0.0)
	body.cut(LOW_FRONT, 1)
	assert_eq(body.speed_scale(), Cfg.Enemies.SOLDIER_CRAWL_SCALE)
	assert_eq(body.lean(), 0.0)
	assert_eq(body.drop(), 0.5, "lies on the floor")


func test_each_lost_arm_weakens_its_strike() -> void:
	assert_eq(body.damage(3), 3)
	body.cut(HIGH_FRONT * Vector3(-1, 1, 1), 1)
	assert_eq(body.damage(3), 2, "the free arm helps")
	body.cut(HIGH_FRONT, 1)
	assert_eq(body.damage(3), Cfg.Enemies.SOLDIER_UNARMED_DAMAGE)


func test_it_never_cuts_more_than_it_has() -> void:
	assert_eq(body.cut(LOW_FRONT, 9).size(), 4)
	assert_eq(body.cut(LOW_FRONT, 1).size(), 0)


func test_only_hand_weapons_cut() -> void:
	for source: String in ["staff", "sword"]:
		assert_true(CombatRules.cuts(source), source)
	for source: String in ["dash", "stomp", "pound", "pistol"]:
		assert_false(CombatRules.cuts(source), source)


func test_the_brain_walks_at_the_scaled_speed() -> void:
	var brain: SoldierBrain = SoldierBrain.new()
	brain.set_patrol(Vector3.ZERO, Vector3(6, 0, 0))
	brain.limb_scale = 0.5
	var sense: EnemyBrain.Sense = EnemyBrain.Sense.new()
	sense.target_alive = false
	brain.step(0.016, sense)
	assert_almost_eq(brain.wish.length(), Cfg.Enemies.SOLDIER_PATROL_SPEED * 0.5, 0.01)


func test_without_the_weapon_arm_it_attacks_by_falling() -> void:
	var brain: SoldierBrain = SoldierBrain.new()
	brain.striking = true
	assert_eq(body.attack_pitch(brain), 0.0, "with the staff it stays up")
	body.cut(HIGH_FRONT, 1)
	assert_eq(body.attack_pitch(brain), Cfg.Enemies.BUTT_ANGLE)
	var legless: SoldierBody = SoldierBody.new()
	legless.cut(LOW_FRONT, 2)
	assert_eq(legless.attack_pitch(brain), Cfg.Enemies.BUTT_FALL_ANGLE, "also with the staff")
	body.cut(LOW_FRONT, 2)
	assert_eq(body.attack_pitch(brain), Cfg.Enemies.BUTT_FALL_ANGLE, "flat without legs")
	brain.striking = false
	brain.telegraph = true
	assert_eq(body.attack_pitch(brain), -Cfg.Enemies.BUTT_WINDUP, "warns leaning back")
	brain.telegraph = false
	assert_eq(body.attack_pitch(brain), 0.0, "gets up")


func test_the_arms_rise_as_a_warning_and_come_down_to_hit() -> void:
	var brain: SoldierBrain = SoldierBrain.new()
	assert_eq(body.attack_pose(brain), Vector2.ZERO)
	brain.telegraph = true
	assert_eq(body.attack_pose(brain), Cfg.Enemies.SWING_WINDUP)
	brain.telegraph = false
	brain.striking = true
	assert_eq(body.attack_pose(brain), Cfg.Enemies.SWING_HIT)
	body.cut(LOW_FRONT, 2)
	assert_eq(body.attack_pose(brain), Cfg.Enemies.SWING_FALL)
