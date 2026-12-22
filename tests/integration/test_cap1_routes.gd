extends GutTest
## The real player over the baked level: stairs, ways out and jumps of the map.

const MAX_FRAMES: int = 150  ## per point; a route that misses one stops there

var world: VoxelWorld
var player: PlayerBody
var input: Types.InputState


func before_all() -> void:
	world = VoxelWorld.new()
	world.grid.load_from(BuildCap1.VOXELS_PATH)
	add_child(world)
	world.build_all()


func after_all() -> void:
	world.free()


func before_each() -> void:
	player = (load("res://src/player/player.tscn") as PackedScene).instantiate()
	add_child_autofree(player)
	input = Types.InputState.new()
	InputRouter.override(input)


func after_each() -> void:
	InputRouter.clear_override()


## Rolls through `points` (x, z) in a straight line each. With `jumps` it holds
## jump whenever it is on the floor. Returns the highest ground stood on.
func _travel(from: Vector3, points: Array[Vector2], jumps: bool = false) -> float:
	player.respawn_at(from + Vector3.UP * 0.6)
	await wait_physics_frames(20)
	var highest: float = -INF
	for point: Vector2 in points:
		var arrived: bool = false
		for _frame: int in MAX_FRAMES:
			var here: Vector2 = Vector2(player.global_position.x, player.global_position.z)
			if here.distance_to(point) < 0.35 and player.is_on_floor():
				arrived = true
				break
			input.move = (point - here).limit_length(1.0)
			if jumps and player.is_on_floor():
				input.jump_pressed = true
			input.jump_held = jumps
			await wait_physics_frames(1)
			if player.is_on_floor():
				highest = maxf(highest, player.global_position.y - Cfg.Player.RADIUS)
		if not arrived:
			break
	return highest


func test_dash_ditch_has_ways_back() -> void:
	for z: int in BuildCap1.DITCH_STAIRS_Z:
		var top: float = await _travel(Vector3(56.5, 14, z + 1), [Vector2(48, z + 1)])
		assert_almost_eq(top, 20.0, 0.1)


## Runs east, jumps at the edge of the ditch and dashes in the air if asked.
func _cross_ditch(dash: bool) -> void:
	player.respawn_at(Vector3(44.0, 19.6, 64.0))
	input.move = Vector2.RIGHT
	input.jump_held = true
	var jumped: bool = false
	for frame: int in MAX_FRAMES:
		var x: float = player.global_position.x
		if not jumped and x > 49.4 and player.is_on_floor():
			input.jump_pressed = true
			jumped = true
		if dash and jumped and x > 53.0:
			input.dash_pressed = true
			dash = false
		await wait_physics_frames(1)
		if jumped and x > 51.0 and player.is_on_floor():
			return


func test_ditch_needs_the_dash() -> void:
	await _cross_ditch(false)
	assert_lt(player.global_position.y, 16.0, "without dash it falls in")
	await _cross_ditch(true)
	assert_gt(player.global_position.x, 58.0)
	assert_almost_eq(player.global_position.y, 20.5, 0.1)


func test_launch_ramp_goes_straight_from_cp3() -> void:
	var top: float = await _travel(Vector3(182, 20, 92), [Vector2(189.3, 92)])
	assert_almost_eq(top, 26.0, 0.1)


func test_practice_crater_has_a_way_back() -> void:
	var top: float = await _travel(Vector3(199.5, 12, 85), [Vector2(188.5, 85)])
	assert_almost_eq(top, 20.0, 0.1)


func test_canyon_ramp_goes_straight_from_cp4() -> void:
	var top: float = await _travel(Vector3(198, 20, 64), [Vector2(207.3, 64)])
	assert_almost_eq(top, 26.0, 0.1)


func test_trenches_have_a_way_out() -> void:
	assert_almost_eq(await _travel(Vector3(150, 17, 48.5), [Vector2(142.5, 48.5)]), 20.0, 0.1)
	assert_almost_eq(await _travel(Vector3(156, 17, 80.5), [Vector2(148.5, 80.5)]), 20.0, 0.1)


func test_jump_wall_can_be_climbed() -> void:
	var top: float = await _travel(Vector3(31.0, 13, 64), [Vector2(33.5, 64)], true)
	assert_almost_eq(top, 15.0, 0.1)


func test_c1_cave_has_a_way_out_rolling() -> void:
	_open(Vector3i(19, 12, 67), Vector3i(22, 12, 70))
	var route: Array[Vector2] = [
		Vector2(20.5, 68.5), Vector2(21.5, 68.5), Vector2(21.5, 69.5), Vector2(24.0, 69.5)
	]
	var top: float = await _travel(Vector3(18.6, 9, 68.5), route)
	assert_almost_eq(top, 13.0, 0.1)


func test_c4_cave_has_a_way_out_rolling() -> void:
	_open(Vector3i(175, 19, 95), Vector3i(178, 19, 98))
	var route: Array[Vector2] = [
		Vector2(176.5, 96.5),
		Vector2(177.5, 96.5),
		Vector2(177.5, 97.5),
		Vector2(176.5, 97.5),
		Vector2(172.5, 97.5),
	]
	var top: float = await _travel(Vector3(174.6, 15, 96.5), route)
	assert_almost_eq(top, 20.0, 0.1)


func _climb_pillars(when: String) -> void:
	for i: int in 4:
		var angle: float = 45.0 + 90.0 * i
		var route: Array[Vector2] = []
		for step: Vector3i in BuildCap1.arena_steps(angle):
			route.append(Vector2(step.x + 0.5, step.z + 0.5))
		var column: Vector2i = BuildCap1.arena_column(BuildCap1.ARENA_PILLAR_R, angle)
		route.append(Vector2(column + Vector2i.ONE))
		var center: Vector3 = BuildCap1.ARENA_CENTER
		var from: Vector3 = center.lerp(Vector3(route[0].x, center.y, route[0].y), 0.5)
		var top: float = await _travel(from, route)
		assert_almost_eq(top, 33.0, 0.1, "pillar %d %s" % [i + 1, when])


func test_arena_pillars_can_be_climbed_with_and_without_the_ring() -> void:
	await _climb_pillars("with the ring")
	var ring: Array[Vector2i] = BuildCap1._cells_in_ring(
		Vector2(BuildCap1.ARENA_CENTER.x, BuildCap1.ARENA_CENTER.z), 0.0, BuildCap1.ARENA_RING_R
	)
	for cell: Vector2i in ring:
		var at: Vector3i = Vector3i(cell.x, 25, cell.y)
		if world.grid.get_block(at) == Types.BlockId.SAND:
			world.grid.set_block(at, Types.BlockId.AIR)
	_rebuild_dirty()
	await _climb_pillars("without the ring")


func test_the_east_edge_stops_the_player() -> void:
	for entity: Dictionary in Cap1Entities.from_grid(world.grid):
		if entity["kind"] == "barrier":
			var barrier: BarrierBody = BarrierBody.new()
			barrier.box = entity["box"]
			add_child_autofree(barrier)
	await _travel(Vector3(298, 26, 64), [Vector2(306, 64)], true)
	assert_lt(player.global_position.x, 304.0)
	assert_gt(player.global_position.y, 26.0)


func _open(from: Vector3i, to: Vector3i) -> void:
	world.grid.fill_box(from, to, Types.BlockId.AIR)
	_rebuild_dirty()


func _rebuild_dirty() -> void:
	for chunk: Vector3i in world.grid.dirty_chunks():
		world.rebuild_chunk(chunk)
	world.grid.clear_dirty()
