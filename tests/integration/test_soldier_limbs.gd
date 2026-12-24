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
	assert_eq((soldier.brain as SoldierBrain).speed_scale, Cfg.Enemies.SOLDIER_CRAWL_SCALE)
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
	assert_eq((soldier.brain as SoldierBrain).speed_scale, 1.0)
	for limb: Node3D in soldier._parts.limbs.values():
		assert_true(limb.visible)
