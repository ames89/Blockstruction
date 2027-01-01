extends GutTest
## General rules G1 to G5 of docs/plan/capitulo-1/05-correcciones-mapa.md. They
## catch elements of the map that overlap, trap the player or can be skipped.

const MIN_GROUND: int = 12  ## bottom of the practice crater

var grid: VoxelGrid
var entities: Array[Dictionary] = []
var west: WalkMap  ## Z0 to Z2


func before_all() -> void:
	grid = BuildCap1.load_baked()
	entities = Cap1Entities.from_grid(grid)
	west = WalkMap.new(grid, Vector2i(1, 1), Vector2i(BuildCap1.Z2_LAST_X, Cfg.World.SIZE_Z - 2))


func _boxes(kind: String) -> Array[AABB]:
	var boxes: Array[AABB] = []
	for entity: Dictionary in entities:
		if entity["kind"] == kind:
			var box: AABB = entity["box"]
			boxes.append(box)
	return boxes


func test_g1_every_column_has_ground_or_kills() -> void:
	var kills: Array[AABB] = _boxes("kill_volume")
	var bad: Array[Vector2i] = []
	for z: int in range(1, Cfg.World.SIZE_Z - 1):
		for x: int in range(1, Cfg.World.SIZE_X - 1):
			var ground: int = grid.ground_at(x, z)
			var at: Vector3 = Vector3(x + 0.5, ground + 0.5, z + 0.5)
			var kill: bool = kills.any(func(box: AABB) -> bool: return box.has_point(at))
			if ground < MIN_GROUND and not kill:
				bad.append(Vector2i(x, z))
	assert_eq(bad.size(), 0, str(bad.slice(0, 5)))


func test_g2_nothing_is_built_on_the_forest_paths() -> void:
	var camp: Rect2i = Rect2i(83, 31, 10, 10)  # the path ends at the door of Puesto 7
	var bad: Array[Vector2i] = []
	for z: int in range(1, Cfg.World.SIZE_Z - 1):
		for x: int in range(BuildCap1.Z1_FIRST_X, BuildCap1.Z1_LAST_X + 1):
			var at: Vector2 = Vector2(x + 0.5, z + 0.5)
			var on_path: bool = BuildCap1._forest_path_distance(at) <= BuildCap1.PATH_HALF_WIDTH
			if on_path and grid.ground_at(x, z) != 20 and not camp.has_point(Vector2i(x, z)):
				bad.append(Vector2i(x, z))
	assert_eq(bad.size(), 0, str(bad.slice(0, 5)))


func _assert_all_lead_to(goal: Vector3i, x0: int, x1: int) -> void:
	var good: Dictionary[Vector3i, bool] = west.leading_to(goal)
	var bad: Array[Vector3i] = []
	for cell: Vector3i in west.cells():
		if cell.x >= x0 and cell.x <= x1 and not good.has(cell) and not _in_cave(cell):
			bad.append(cell)
	assert_eq(bad.size(), 0, "no way out: %s" % [bad.slice(0, 8)])


## Closed caves have their own test. The room of the barrier opens to the forest.
func _in_cave(cell: Vector3i) -> bool:
	var below_fragile: bool = false
	for y: int in range(cell.y, 30):
		var over: Vector3i = Vector3i(cell.x, y, cell.z)
		below_fragile = below_fragile or grid.get_block(over) == Types.BlockId.FRAGILE
	var c1: Rect2i = Rect2i(BuildCap1.C1_HOLE, Vector2i(4, 4)).grow(1)
	var c4: Rect2i = Rect2i(BuildCap1.C4_HOLE, Vector2i(4, 4)).grow(1)
	var column: Vector2i = Vector2i(cell.x, cell.z)
	var hidden: bool = (
		(c1.has_point(column) and cell.y < 13)
		or (c4.has_point(column) and cell.y < 20)
		or (Rect2i(127, 103, 6, 5).has_point(column) and cell.y < 24)
	)
	return below_fragile or hidden or _in_sealed_tower(cell)


## Under the floor of a tower there is a closed room that nobody can enter.
func _in_sealed_tower(cell: Vector3i) -> bool:
	for tower: Vector3i in BuildCap1.RUIN_TOWERS:
		var at: Vector2i = Vector2i(tower.x, tower.y)
		var closed: bool = at == BuildCap1.TALL_TOWER or BuildCap1.FLOORED_TOWERS.has(at)
		var room: Rect2i = Rect2i(at + Vector2i.ONE, Vector2i(3, 3))
		if closed and room.has_point(Vector2i(cell.x, cell.z)) and cell.y == 20:
			return true
	return false


func test_g3_nobody_gets_trapped_in_the_crater() -> void:
	_assert_all_lead_to(Vector3i(28, 13, 66), 1, 57)


func test_g3_nobody_gets_trapped_in_the_forest() -> void:
	_assert_all_lead_to(Vector3i(138, 20, 64), BuildCap1.Z1_FIRST_X, BuildCap1.Z1_LAST_X)


func test_g3_nobody_gets_trapped_in_the_ruins() -> void:
	_assert_all_lead_to(Vector3i(198, 20, 64), BuildCap1.Z2_FIRST_X, BuildCap1.Z2_LAST_X)


func test_g3_caves_open_with_any_pound_near_the_middle() -> void:
	var caves: Dictionary[Vector2i, Vector2i] = {
		BuildCap1.C1_HOLE: Vector2i(9, 13), BuildCap1.C4_HOLE: Vector2i(15, 20)  # hole: floor and ground
	}
	for hole: Vector2i in caves:
		for center: Vector2i in [Vector2i(1, 1), Vector2i(2, 1), Vector2i(1, 2), Vector2i(2, 2)]:
			var heights: Vector2i = caves[hole]
			var open: VoxelGrid = BuildCap1.load_baked()
			var hit: Vector3i = Vector3i(hole.x + center.x, heights.y - 1, hole.y + center.y)
			for cell: Vector3i in VoxelMining.pound_layer(hit):
				open.set_block(cell, Types.BlockId.AIR)
			var map: WalkMap = WalkMap.new(open, hole - Vector2i.ONE * 3, hole + Vector2i.ONE * 6)
			var good: Dictionary[Vector3i, bool] = map.leading_to(
				Vector3i(hole.x - 2, heights.y, hole.y - 2)
			)
			var start: Vector3i = Vector3i(hole.x, heights.x, hole.y - 1)
			assert_true(good.has(start), "hole %s, pound at %s" % [hole, center])


func test_g4_checkpoints_are_flat_and_away_from_the_fight() -> void:
	for entity: Dictionary in entities:
		if entity["kind"] != "checkpoint":
			continue
		var pos: Vector3 = entity["pos"]
		var cell: Vector3i = Vector3i(pos.floor())
		for z: int in range(-1, 2):
			for x: int in range(-1, 2):
				var at: Vector3i = cell + Vector3i(x, 0, z)
				assert_true(grid.is_solid(at + Vector3i.DOWN), str(entity))
				assert_false(grid.is_solid(at), str(entity))
				assert_false(grid.is_solid(at + Vector3i.UP), str(entity))
		assert_gt(
			pos.distance_to(BuildCap1.ARENA_CENTER), BuildCap1.ARENA_WALL_R + 5.0, str(entity)
		)


func test_g5_the_ditch_cannot_be_walked_around() -> void:
	for cell: Vector3i in west.reachable_from(Vector3i(28, 13, 64)):
		if cell.x >= 58:
			fail_test("walked to %s" % cell)
			return
	pass_test("the ditch splits the zone")


func test_g5_the_barrier_cannot_be_walked_around() -> void:
	for cell: Vector3i in west.reachable_from(Vector3i(60, 20, 64)):
		if cell.x >= BuildCap1.Z1_FIRST_X:
			fail_test("walked to %s" % cell)
			return
	pass_test("the barrier splits the zone")


func test_g5_the_lookout_is_behind_the_arena() -> void:
	var start: Vector3i = Vector3i(250, 26, 64)
	var lookout: Vector3i = Vector3i(298, 26, 64)
	var low: Vector2i = Vector2i(BuildCap1.MESA_FIRST_X, 1)
	var high: Vector2i = Vector2i(BuildCap1.MESA_LAST_X, Cfg.World.SIZE_Z - 2)
	var open: VoxelGrid = BuildCap1.load_baked()
	assert_false(WalkMap.new(open, low, high).reachable_from(start).has(lookout), "door closed")
	for cell: Vector3i in BuildCap1.arena_door(true):
		open.set_block(cell, Types.BlockId.AIR)
	assert_true(WalkMap.new(open, low, high).reachable_from(start).has(lookout), "door open")


func test_the_gate_is_higher_than_any_glide() -> void:
	var highest: float = 0.0
	for entity: Dictionary in entities:
		if entity["kind"] == "updraft":
			var base: Vector3 = entity["base"]
			var height: float = entity["height"]
			highest = maxf(highest, base.y + height)
	assert_gt(float(BuildCap1.GATE_TOP), highest + 3.0)
	for z: int in range(1, Cfg.World.SIZE_Z - 1):
		var blocked: bool = false
		for x: int in range(BuildCap1.GATE_X, 294):
			blocked = blocked or grid.is_solid(Vector3i(x, BuildCap1.GATE_TOP, z))
		assert_true(blocked, "gap at z = %d" % z)


func test_the_aguja_is_visible_from_the_lookout() -> void:
	var eye: Vector3 = Vector3(294.5, 29.0, 64.0)
	for height: float in [0.5, 0.99]:
		var target: Vector3 = Cfg.Aguja.POSITION + Vector3.UP * Cfg.Aguja.HEIGHT * height
		assert_eq(VoxelRaycast.cast(grid, eye, target - eye, 40.0).size(), 0, str(height))


func test_turrets_on_towers_see_the_path() -> void:
	var targets: Dictionary[String, Vector3] = {
		"T3": Vector3(154.5, 20.5, 69.0), "T4": Vector3(188.5, 20.5, 62.0)
	}
	for entity: Dictionary in entities:
		var id: String = entity.get("id", "")
		if not targets.has(id):
			continue
		var pos: Vector3 = entity["pos"]
		var eye: Vector3 = (
			pos + Vector3.UP * (Cfg.Enemies.TURRET_HEIGHT * 0.5 + Cfg.Enemies.LOS_EYE_HEIGHT)
		)
		var ray: Vector3 = targets[id] - eye
		assert_eq(VoxelRaycast.cast(grid, eye, ray, ray.length()).size(), 0, id)


func test_the_bridge_is_broken() -> void:
	for x: int in range(BuildCap1.BRIDGE_X.x, BuildCap1.BRIDGE_X.y + 1):
		for z: int in range(4, 8):
			assert_eq(grid.ground_at(x, z) <= 4, true, "gap at %d, %d" % [x, z])
		for z: int in range(11, 16):
			assert_false(grid.is_solid(Vector3i(x, 24, z)), "air under the bridge")


func test_checkpoint_area() -> void:
	var node: CheckpointNode = CheckpointNode.new()
	add_child_autofree(node)
	for entity: Dictionary in entities:
		if entity.get("id", "") == "CP5":
			node.area = entity["area"]
	assert_true(node.is_in_range(Vector3(246, 26.5, 30)))
	assert_false(node.is_in_range(Vector3(262, 26.5, 64)))
