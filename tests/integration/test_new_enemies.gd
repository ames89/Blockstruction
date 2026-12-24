extends GutTest
## Hopper and worm in the arena.

const ARENA: PackedScene = preload("res://tests/scenes/arena.tscn")
const AT: Vector2 = Vector2(24.5, 20.5)
const FLOOR: float = 6.0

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


func _arena() -> Node3D:
	var arena: Node3D = ARENA.instantiate() as Node3D
	add_child_autofree(arena)
	return arena


func _spawn(arena: Node3D, kind: String) -> EnemyBase:
	var made: Variant = arena.call("spawn", kind, AT)
	assert_true(made is EnemyBase)
	var enemy: EnemyBase = made
	return enemy


## A worm that does not think, so its voxels stay in line toward +Z or -Z.
func _still_worm(arena: Node3D) -> WormEnemy:
	var worm: WormEnemy = _spawn(arena, "worm") as WormEnemy
	worm.id = "W_TEST"
	worm.set_physics_process(false)
	return worm


func _worms() -> Array[WormEnemy]:
	var alive: Array[WormEnemy] = []
	for node: Node in get_tree().get_nodes_in_group(EnemyBase.GROUP):
		if node is WormEnemy and not (node as WormEnemy).dead:
			alive.append(node as WormEnemy)
	return alive


func _lengths() -> Array[int]:
	var lengths: Array[int] = []
	for worm: WormEnemy in _worms():
		lengths.append(worm.hp)
	lengths.sort()
	return lengths


func test_hopper_leaps_at_the_player_and_hurts() -> void:
	var arena: Node3D = _arena()
	var player: PlayerBody = arena.get_node("Player") as PlayerBody
	var hopper: EnemyBase = _spawn(arena, "hopper")
	player.respawn_at(Vector3(AT.x, FLOOR + 0.6, AT.y + 8.0))
	watch_signals(EventBus)
	var highest: float = 0.0
	for _i: int in 90:  # the first leap
		await wait_physics_frames(1)
		highest = maxf(highest, hopper.global_position.y - hopper.half_height() - FLOOR)
	assert_almost_eq(highest, Cfg.Enemies.HOPPER_LEAP_HEIGHT, 0.3)
	await wait_until(func() -> bool: return player.is_hurt_invulnerable(), 6.0)
	assert_signal_emitted(EventBus, "hurt")


func test_hopper_climbs_a_ledge_of_two_blocks() -> void:
	var arena: Node3D = _arena()
	var player: PlayerBody = arena.get_node("Player") as PlayerBody
	var world: VoxelWorld = arena.get_node("VoxelWorld") as VoxelWorld
	world.grid.fill_box(Vector3i(14, 6, 24), Vector3i(34, 7, 36), Types.BlockId.STONE)
	world.build_all()
	var hopper: EnemyBase = _spawn(arena, "hopper")
	player.set_physics_process(false)
	player.global_position = Vector3(AT.x, FLOOR + 2.6, AT.y + 9.0)
	await wait_until(
		func() -> bool: return hopper.is_on_floor() and hopper.global_position.y > FLOOR + 2.0, 6.0
	)
	assert_gt(hopper.global_position.y, FLOOR + 2.0)


func test_worm_splits_where_it_is_hit() -> void:
	var arena: Node3D = _arena()
	var worm: WormEnemy = _still_worm(arena)
	assert_eq(worm.voxels.size(), Cfg.Enemies.WORM_LENGTH)
	var tail: Vector3 = worm.voxels[7]
	assert_true(worm.take_hit(1, "staff", worm.voxels[3] + Vector3.UP))
	assert_eq(_lengths(), [3, 4] as Array[int])
	assert_almost_eq(_worms()[1].voxels[3], tail, Vector3.ONE * 0.05, "the rear stays in place")


func test_the_voxels_are_drawn_where_they_can_be_hit() -> void:
	var arena: Node3D = _arena()
	var worm: WormEnemy = _still_worm(arena)
	worm.take_hit(1, "dash", worm.voxels[3])
	for piece: WormEnemy in _worms():
		var drawn: Array[Node] = piece.get_node("Model").get_children().filter(
			func(node: Node) -> bool: return not node.is_queued_for_deletion()
		)
		assert_eq(drawn.size(), piece.hp)
		for index: int in piece.hp:
			var offset: Vector3 = (drawn[index] as Node3D).global_position - piece.voxels[index]
			assert_lt(offset.length(), Cfg.Enemies.WORM_SEGMENT)


func test_all_the_pieces_must_die() -> void:
	var arena: Node3D = _arena()
	var pickups: PickupSystem = arena.get_node("PickupSystem") as PickupSystem
	pickups.clear()
	pickups.set_physics_process(false)
	var worm: WormEnemy = _still_worm(arena)
	worm.take_hit(1, "dash", worm.voxels[2])  # 2 and 5
	assert_eq(_lengths(), [2, 5] as Array[int])
	worm.take_hit(1, "dash", worm.voxels[0])  # the one of 2 dies whole
	assert_eq(_lengths(), [5] as Array[int])
	assert_false(Game.dead_enemies.has("W_TEST"), "a piece is still alive")
	for _i: int in 4:
		var left: WormEnemy = _worms()[0]
		left.take_hit(1, "dash", left.voxels[0])
	assert_eq(_lengths(), [] as Array[int])
	assert_true(Game.dead_enemies.has("W_TEST"))
	assert_eq(pickups.count(), Cfg.Enemies.WORM_LENGTH, "one voxel of loot for each of its own")


func test_a_respawn_makes_the_worm_whole_again() -> void:
	var arena: Node3D = _arena()
	var worm: WormEnemy = _still_worm(arena)
	var start: Vector3 = worm.spawn_pos
	worm.take_hit(1, "dash", worm.voxels[2])
	worm.take_hit(1, "dash", worm.voxels[0])  # the original node is gone
	for node: Node in get_tree().get_nodes_in_group(EnemyBase.GROUP):
		(node as EnemyBase).reset_to_spawn()
	assert_eq(_lengths(), [Cfg.Enemies.WORM_LENGTH] as Array[int])
	assert_almost_eq(_worms()[0].global_position, start, Vector3.ONE * 0.05)


func test_the_player_can_dash_into_the_tail() -> void:
	var arena: Node3D = _arena()
	var player: PlayerBody = arena.get_node("Player") as PlayerBody
	var worm: WormEnemy = _still_worm(arena)
	var tail: Vector3 = worm.voxels[7]
	player.respawn_at(tail + Vector3(3.0, 0.4, 0.0))
	await wait_physics_frames(3)
	input.move = Vector2(-1, 0)
	input.dash_pressed = true
	await wait_physics_frames(20)
	assert_false(_lengths().has(Cfg.Enemies.WORM_LENGTH), "it lost a voxel")
	assert_gt(player.global_position.distance_to(worm.global_position), Cfg.Attack.CONTACT_REACH)


func test_worm_chases_and_bites() -> void:
	var arena: Node3D = _arena()
	var player: PlayerBody = arena.get_node("Player") as PlayerBody
	var worm: WormEnemy = _spawn(arena, "worm") as WormEnemy
	player.respawn_at(Vector3(AT.x, FLOOR + 0.6, AT.y + 8.0))
	watch_signals(EventBus)
	await wait_until(func() -> bool: return player.is_hurt_invulnerable(), 8.0)
	assert_signal_emitted_with_parameters(EventBus, "hurt", [3])
	assert_eq(worm.voxels.size(), Cfg.Enemies.WORM_LENGTH)


func test_worm_climbs_a_wall_of_two_blocks() -> void:
	var arena: Node3D = _arena()
	var player: PlayerBody = arena.get_node("Player") as PlayerBody
	var world: VoxelWorld = arena.get_node("VoxelWorld") as VoxelWorld
	world.grid.fill_box(Vector3i(4, 6, 24), Vector3i(44, 7, 36), Types.BlockId.STONE)
	world.build_all()
	var worm: WormEnemy = _spawn(arena, "worm") as WormEnemy
	player.set_physics_process(false)
	player.global_position = Vector3(AT.x, FLOOR + 2.6, AT.y + 10.0)
	worm.brain.alert(player.global_position)  # the wall hides the player
	await wait_until(
		func() -> bool: return worm.is_on_floor() and worm.global_position.y > FLOOR + 2.0, 8.0
	)
	assert_gt(worm.global_position.y, FLOOR + 2.0)
