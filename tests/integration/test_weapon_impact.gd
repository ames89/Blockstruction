extends GutTest

const ARENA: PackedScene = preload("res://tests/scenes/arena.tscn")

var input: Types.InputState
var _saved_nosave: String = ""
var _saved_enemy: String = ""


func before_each() -> void:
	_saved_nosave = Debug.get_arg("nosave")
	_saved_enemy = Debug.get_arg("enemy")
	Debug.set_arg("nosave")
	Debug.set_arg("enemy", "none")
	Game.reset()
	HitStop.reset()
	input = Types.InputState.new()
	InputRouter.override(input)


func after_each() -> void:
	InputRouter.clear_override()
	HitStop.reset()
	Game.reset()
	Debug.set_arg("nosave", _saved_nosave)
	Debug.set_arg("enemy", _saved_enemy)


func _armed_arena() -> Node3D:
	var arena: Node3D = ARENA.instantiate() as Node3D
	add_child_autofree(arena)
	assert_true((arena.get_node("Player") as PlayerBody).arm_staff())
	await wait_physics_frames(30)
	return arena


## A still soldier in front of the player, inside the swing.
func _soldier_ahead(arena: Node3D) -> EnemyBase:
	var made: Variant = arena.call("spawn", "soldier", Vector2(24.5, 32.5))
	var soldier: EnemyBase = made
	soldier.set_physics_process(false)
	var player: PlayerBody = arena.get_node("Player") as PlayerBody
	var forward: Vector3 = -arena.get_viewport().get_camera_3d().global_basis.z
	soldier.global_position = (
		player.global_position + Vector3(forward.x, 0.0, forward.z).normalized() * 1.5
	)
	return soldier


func _bursts(arena: Node3D) -> int:
	return arena.get_children().filter(func(node: Node) -> bool: return node is WeaponBurst).size()


func test_a_staff_hit_freezes_the_game_and_throws_sparks() -> void:
	var arena: Node3D = await _armed_arena()
	var soldier: EnemyBase = _soldier_ahead(arena)
	watch_signals(EventBus)
	input.attack_pressed = true
	await wait_until(func() -> bool: return soldier.hp < Cfg.Enemies.SOLDIER_HP, 2.0)
	assert_eq(Engine.time_scale, 0.0, "frozen")
	assert_eq(HitStop._seconds, Cfg.Attack.WEAPON_HITSTOP, "the weapon freeze, not the short one")
	assert_eq(_bursts(arena), 1)
	assert_signal_emit_count(EventBus, "weapon_hit", 1)
	await wait_until(func() -> bool: return Engine.time_scale > 0.0, 2.0)
	assert_eq(Engine.time_scale, 1.0, "time comes back by itself")
	await wait_until(func() -> bool: return _bursts(arena) == 0, 2.0)
	assert_eq(_bursts(arena), 0, "the sparks clean up after themselves")


func test_a_kill_freezes_longer() -> void:
	var arena: Node3D = await _armed_arena()
	var soldier: EnemyBase = _soldier_ahead(arena)
	soldier.hp = 1
	watch_signals(EventBus)
	input.attack_pressed = true
	await wait_for_signal(EventBus.weapon_hit, 2.0)
	assert_eq(HitStop._seconds, Cfg.Attack.FINISHER_HITSTOP)
	assert_signal_emit_count(EventBus, "enemy_died", 1)


func test_swinging_at_the_air_does_nothing() -> void:
	var arena: Node3D = await _armed_arena()
	watch_signals(EventBus)
	input.attack_pressed = true
	await wait_physics_frames(5)
	assert_signal_emitted(EventBus, "swung")
	assert_signal_not_emitted(EventBus, "weapon_hit")
	assert_eq(Engine.time_scale, 1.0)
	assert_eq(_bursts(arena), 0)


func test_only_a_longer_freeze_replaces_the_active_one() -> void:
	HitStop.trigger(get_tree(), 0.05)
	HitStop.trigger(get_tree(), 0.2)
	HitStop.trigger(get_tree(), 0.05)
	assert_eq(HitStop._seconds, 0.2)
	# In real time: the waits of GUT stop with the game.
	await get_tree().create_timer(0.1, true, false, true).timeout
	assert_eq(Engine.time_scale, 0.0, "the short one does not end the long one")
	await wait_until(func() -> bool: return Engine.time_scale > 0.0, 2.0)
	assert_eq(Engine.time_scale, 1.0)


func test_the_freeze_shows_the_staff_on_the_target() -> void:
	var arena: Node3D = await _armed_arena()
	var soldier: EnemyBase = _soldier_ahead(arena)
	var player: PlayerBody = arena.get_node("Player") as PlayerBody
	var staff: Node3D = player.find_child("StaffCubes", true, false) as Node3D
	soldier.hp = 99
	for swing: int in 3:
		input.attack_pressed = true
		await wait_until(func() -> bool: return Engine.time_scale == 0.0, 2.0)
		var points: Vector3 = staff.global_basis.x
		var to_enemy: Vector3 = soldier.global_position - player.global_position
		var apart: float = Vector2(points.x, points.z).angle_to(Vector2(to_enemy.x, to_enemy.z))
		# One step of the swing may pass before the freeze.
		assert_lt(absf(apart), Cfg.Staff.ARC / (Cfg.Staff.ACTIVE_TIME * 60.0) + 0.05)
		assert_eq(is_zero_approx(points.y), swing == 0, "only the first swing is flat")
		await wait_until(func() -> bool: return player.staff.cooldown <= 0.0, 2.0)


func test_the_worm_and_the_hopper_spark_where_they_are_hit() -> void:
	for kind: String in ["worm", "hopper"]:
		var arena: Node3D = await _armed_arena()
		var player: PlayerBody = arena.get_node("Player") as PlayerBody
		var made: Variant = arena.call("spawn", kind, Vector2(24.5, 39.0))
		var foe: EnemyBase = made
		foe.set_physics_process(false)
		var hp: int = foe.hp
		var spot: Vector3 = foe.contact_point(player.global_position)
		watch_signals(EventBus)
		input.attack_pressed = true
		await wait_for_signal(EventBus.weapon_hit, 2.0)
		assert_lt(foe.hp, hp, kind)
		assert_eq(HitStop._seconds, Cfg.Attack.WEAPON_HITSTOP, kind)
		var at: Vector3 = get_signal_parameters(EventBus, "weapon_hit")[0]
		assert_almost_eq(at.distance_to(spot), Cfg.HitBurst.SURFACE_OFFSET, 0.1, kind)
		await wait_until(func() -> bool: return Engine.time_scale > 0.0, 2.0)
		arena.free()
