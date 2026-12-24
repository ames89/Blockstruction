extends GutTest

const ARENA: PackedScene = preload("res://tests/scenes/arena.tscn")

var _saved_nosave: String = ""
var _saved_enemy: String = ""


func before_each() -> void:
	_saved_nosave = Debug.get_arg("nosave")
	_saved_enemy = Debug.get_arg("enemy")
	Debug.set_arg("nosave")
	Debug.set_arg("enemy", "none")
	Game.reset()
	HitStop.reset()
	InputRouter.override(Types.InputState.new())


func after_each() -> void:
	InputRouter.clear_override()
	HitStop.reset()
	Game.reset()
	Debug.set_arg("nosave", _saved_nosave)
	Debug.set_arg("enemy", _saved_enemy)


func _arena() -> Node3D:
	var arena: Node3D = ARENA.instantiate() as Node3D
	add_child_autofree(arena)
	await wait_physics_frames(5)
	return arena


func _soldier(arena: Node3D, kind: String = "soldier") -> SoldierEnemy:
	var made: Variant = arena.call("spawn", kind, Vector2(24.5, 32.5))
	var soldier: SoldierEnemy = made
	return soldier


func _limbs(arena: Node3D) -> Array[Node]:
	return arena.get_children().filter(func(node: Node) -> bool: return node is SeveredLimb)


## Where the sphere is when it rolls next to the soldier, or jumps in front of it.
func _beside(soldier: SoldierEnemy, up: float) -> Vector3:
	var feet: float = soldier.global_position.y - soldier.half_height()
	var front: Vector3 = soldier.global_position - soldier.global_basis.z * 1.5
	return Vector3(front.x, feet + up, front.z)


func test_the_staff_cuts_legs_from_the_floor() -> void:
	var arena: Node3D = await _arena()
	var soldier: SoldierEnemy = _soldier(arena)
	var floor_at: Vector3 = _beside(soldier, Cfg.Player.RADIUS)
	assert_true(soldier.take_hit(1, "staff", floor_at))
	assert_eq(soldier.body.legs(), 1)
	assert_eq(_limbs(arena).size(), 1)
	soldier.take_hit(1, "staff", floor_at)
	assert_eq(soldier.body.legs(), 0)
	assert_eq(soldier.brain.limb_scale, Cfg.Enemies.SOLDIER_CRAWL_SCALE)
	assert_eq(soldier.hp, 1, "limbs do not change its health")
	await wait_until(func() -> bool: return Engine.time_scale > 0.0, 2.0)
	await wait_seconds(0.5)
	assert_almost_eq(soldier._parts.root.position.y, -0.5, Cfg.Enemies.LIMP_HEIGHT + 0.01)
	await wait_until(func() -> bool: return _limbs(arena).is_empty(), 6.0)
	assert_eq(_limbs(arena).size(), 0, "the limbs clean up after themselves")


func test_the_staff_cuts_the_weapon_arm_from_the_air() -> void:
	var arena: Node3D = await _arena()
	var soldier: SoldierEnemy = _soldier(arena, "soldier_elite")
	var air: Vector3 = _beside(soldier, 1.8) + soldier.global_basis.x * 0.3
	soldier.take_hit(1, "staff", air)
	assert_false(soldier.body.has(SoldierBody.Part.WEAPON_ARM))
	assert_false(soldier._parts.limbs[SoldierBody.Part.WEAPON_ARM].visible)
	assert_eq(soldier._damage(), Cfg.Enemies.SOLDIER_UNARMED_DAMAGE)


func test_a_dash_does_not_cut() -> void:
	var arena: Node3D = await _arena()
	var soldier: SoldierEnemy = _soldier(arena)
	soldier.take_hit(1, "dash", _beside(soldier, Cfg.Player.RADIUS))
	assert_eq(soldier.body.legs(), 2)
	assert_eq(_limbs(arena).size(), 0)


func test_a_respawn_gives_the_limbs_back() -> void:
	var arena: Node3D = await _arena()
	var soldier: SoldierEnemy = _soldier(arena)
	soldier.take_hit(2, "sword", _beside(soldier, Cfg.Player.RADIUS))
	assert_eq(soldier.body.legs(), 0, "one limb for each point of damage")
	soldier.reset_to_spawn()
	assert_eq(soldier.body.legs(), 2)
	assert_eq(soldier.brain.limb_scale, 1.0)
	for limb: Node3D in soldier._parts.limbs.values():
		assert_true(limb.visible)


func test_the_other_enemies_lose_limbs_and_get_them_back() -> void:
	var arena: Node3D = await _arena()
	for kind: String in ["thief", "turret", "bird", "hopper"]:
		var made: Variant = arena.call("spawn", kind, Vector2(24.5, 32.5))
		var enemy: LimbedEnemy = made
		enemy.set_physics_process(false)
		if enemy.brain is ThiefBrain:
			enemy.brain.state = ThiefBrain.State.CHASE  # buried it cannot be hit
		var before: int = _limbs(arena).size()
		assert_true(enemy.take_hit(1, "staff", enemy.global_position + Vector3(1, 0, 1)), kind)
		assert_eq(_limbs(arena).size(), before + 1, kind)
		assert_lt(enemy.brain.limb_scale, 1.0, kind)
		var hidden: Callable = func(limb: Node3D) -> bool: return not limb.visible
		assert_eq(enemy._parts.limbs.values().filter(hidden).size(), 1, kind)
		enemy.reset_to_spawn()
		assert_eq(enemy.brain.limb_scale, 1.0, kind)
		assert_eq(enemy._parts.limbs.values().filter(hidden).size(), 0, kind)


func test_a_turret_without_its_tip_shoots_slower() -> void:
	var arena: Node3D = await _arena()
	var made: Variant = arena.call("spawn", "turret", Vector2(24.5, 32.5))
	var turret: LimbedEnemy = made
	turret.take_hit(1, "staff", turret.global_position + Vector3.BACK)
	turret._fire(arena.get_node("Player") as PlayerBody)
	var bullets: Array[Node] = arena.get_children().filter(
		func(node: Node) -> bool: return node is TurretBullet
	)
	var speed: float = (bullets[0] as TurretBullet).velocity.length()
	assert_almost_eq(speed, Cfg.Enemies.TURRET_BULLET_SPEED * 0.8, 0.01)


func test_a_torso_falls_on_its_face_and_gets_up() -> void:
	var arena: Node3D = await _arena()
	var soldier: SoldierEnemy = _soldier(arena, "soldier_elite")
	soldier.set_physics_process(false)
	soldier.take_hit(4, "sword", _beside(soldier, Cfg.Player.RADIUS))
	await wait_until(func() -> bool: return Engine.time_scale > 0.0, 2.0)
	var brain: SoldierBrain = soldier.brain as SoldierBrain
	brain.stun_left = 0.0
	var root: Node3D = soldier._parts.root
	for _i: int in 60:
		soldier._update_visuals(1.0 / 60.0)
	brain.striking = true
	for _i: int in 10:  # SOLDIER_ATTACK_TIME
		soldier._update_visuals(1.0 / 60.0)
	assert_almost_eq(soldier._pitch, Cfg.Enemies.BUTT_FALL_ANGLE, 0.01)
	var feet: float = soldier.global_position.y - soldier.half_height()
	var chest: Vector3 = root.to_global(Vector3(0.0, 0.0, -0.25))
	assert_almost_eq(chest.y, feet, 0.02, "the front lies on the floor")
	var head: Vector3 = root.to_global(Vector3(0.0, 1.0, 0.0)) - soldier.global_position
	assert_gt(head.dot(-soldier.global_basis.z), 1.0, "it fell forward")
	brain.striking = false
	for _i: int in 60:
		soldier._update_visuals(1.0 / 60.0)
	assert_eq(soldier._pitch, 0.0)
	assert_almost_eq(root.position.z, 0.0, 0.001)


## Lets its brain attack a still target in front, without moving, until the strike
## ends.
func _attack_until_it_lands(soldier: SoldierEnemy) -> void:
	var brain: SoldierBrain = soldier.brain as SoldierBrain
	brain.stun_left = 0.0
	brain.state = SoldierBrain.State.CHASE
	var sense: EnemyBrain.Sense = EnemyBrain.Sense.new()
	sense.self_pos = soldier.global_position
	sense.facing = -soldier.global_basis.z
	sense.target_pos = sense.self_pos + sense.facing * 1.5
	var struck: bool = false
	for _i: int in 90:
		brain.step(1.0 / 60.0, sense)
		soldier._update_visuals(1.0 / 60.0)
		if struck and not brain.striking:
			return
		struck = brain.striking
	fail_test("it never attacked")


## The end of the staff away from the hand, seen from the soldier.
func _staff_tip(soldier: SoldierEnemy) -> Vector3:
	var arm: Node3D = soldier._parts.limbs[SoldierBody.Part.WEAPON_ARM]
	var tip: Vector3 = (arm.get_node("Staff") as Node3D).to_global(Vector3(0.0, 0.5, 0.0))
	return soldier.to_local(tip)


func test_a_normal_soldier_swings_the_staff_at_the_target() -> void:
	var arena: Node3D = await _arena()
	var soldier: SoldierEnemy = _soldier(arena)
	soldier.set_physics_process(false)
	var rest: Vector3 = _staff_tip(soldier)
	_attack_until_it_lands(soldier)
	var tip: Vector3 = _staff_tip(soldier)
	assert_lt(tip.z, -1.0, "reaches ahead")
	assert_lt(tip.y, 0.0, "and down, where the sphere is")
	assert_gt(tip.y, -soldier.half_height(), "above the floor")
	for _i: int in 90:
		(soldier.brain as SoldierBrain).state = SoldierBrain.State.CHASE
		soldier._update_visuals(1.0 / 60.0)
	assert_almost_eq(_staff_tip(soldier), rest, Vector3.ONE * 0.01, "back to rest")


func test_a_normal_soldier_without_legs_falls_on_you() -> void:
	var arena: Node3D = await _arena()
	var soldier: SoldierEnemy = _soldier(arena)
	soldier.set_physics_process(false)
	soldier.take_hit(2, "staff", _beside(soldier, Cfg.Player.RADIUS))
	assert_false(soldier.dead)
	for _i: int in 30:
		soldier._update_visuals(1.0 / 60.0)
	_attack_until_it_lands(soldier)
	assert_almost_eq(soldier._pitch, Cfg.Enemies.BUTT_FALL_ANGLE, 0.01)
	var tip: Vector3 = _staff_tip(soldier)
	assert_lt(tip.z, -1.5, "the staff ahead of the head")
	assert_gt(tip.y, -soldier.half_height(), "above the floor")
