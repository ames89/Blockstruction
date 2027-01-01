extends GutTest
## The entity list of chapter 1 over the baked grid.

var grid: VoxelGrid
var entities: Array[Dictionary] = []


func before_all() -> void:
	grid = BuildCap1.load_baked()
	entities = Cap1Entities.from_grid(grid)


func _of_kind(kind: String) -> Array[Dictionary]:
	return entities.filter(func(e: Dictionary) -> bool: return e["kind"] == kind)


func _ids() -> Array[String]:
	var ids: Array[String] = []
	for entity: Dictionary in entities:
		if entity.has("id"):
			var id: String = entity["id"]
			ids.append(id)
	return ids


func _points(entity: Dictionary) -> Array[Vector3]:
	var points: Array[Vector3] = []
	for field: String in ["pos", "base", "center"]:
		if entity.has(field):
			var point: Vector3 = entity[field]
			points.append(point)
	var patrol: Array[Vector3] = entity.get("patrol", points.slice(0, 0))
	points.append_array(patrol)
	return points


func test_all_uses_the_baked_file() -> void:
	assert_eq(Cap1Entities.all().size(), entities.size())


func test_ids_are_unique() -> void:
	var seen: Dictionary[String, bool] = {}
	for id: String in _ids():
		assert_false(seen.has(id), id)
		seen[id] = true


func test_every_planned_id_exists() -> void:
	var ids: Array[String] = _ids()
	var planned: Array[String] = ["TE1", "SE1", "B1"]
	var series: Dictionary[String, Vector2i] = {
		"CP": Vector2i(0, 5),
		"S": Vector2i(1, 7),
		"T": Vector2i(1, 4),
		"L": Vector2i(1, 5),
		"A": Vector2i(1, 4),
		"J": Vector2i(1, 3),
		"W": Vector2i(1, 2),
		"U": Vector2i(1, 10),
		"C": Vector2i(1, 4),
	}
	for prefix: String in series:
		for n: int in range(series[prefix].x, series[prefix].y + 1):
			planned.append("%s%d" % [prefix, n])
	for id: String in planned:
		assert_true(ids.has(id), id)


func test_points_are_inside_the_world_and_free() -> void:
	for entity: Dictionary in entities:
		for point: Vector3 in _points(entity):
			var cell: Vector3i = Vector3i(point.floor())
			assert_true(VoxelGrid.in_bounds(cell), str(entity))
			assert_false(grid.is_solid(cell), str(entity))


func test_boxes_are_inside_the_world() -> void:
	var world: AABB = AABB(
		Vector3.ZERO, Vector3(Cfg.World.SIZE_X, Cfg.World.SIZE_Y, Cfg.World.SIZE_Z)
	)
	for entity: Dictionary in entities:
		if entity.has("box"):
			var box: AABB = entity["box"]
			assert_true(world.encloses(box), str(entity))


func test_ground_enemies_fit_and_stand_on_something() -> void:
	for enemy: Dictionary in _of_kind("enemy"):
		if enemy["type"] == "bird":
			continue
		var pos: Vector3 = enemy["pos"]
		var supported: bool = false
		for dx: float in [-0.4, 0.4]:
			for dz: float in [-0.4, 0.4]:
				var cell: Vector3i = Vector3i((pos + Vector3(dx, 0.0, dz)).floor())
				supported = supported or grid.is_solid(cell + Vector3i.DOWN)
				for up: int in 2:
					assert_false(grid.is_solid(cell + Vector3i.UP * up), str(enemy))
		assert_true(supported, str(enemy))


## The body of a worm starts in line behind the head, toward +Z.
func test_worms_have_room_for_the_whole_body() -> void:
	for enemy: Dictionary in _of_kind("enemy"):
		if enemy["type"] != "worm":
			continue
		var pos: Vector3 = enemy["pos"]
		for index: int in Cfg.Enemies.WORM_LENGTH:
			var cell: Vector3i = Vector3i(
				(pos + Vector3.BACK * index * Cfg.Enemies.WORM_SPACING).floor()
			)
			assert_true(grid.is_solid(cell + Vector3i.DOWN), str(enemy))
			assert_false(grid.is_solid(cell), str(enemy))


func test_checkpoints_have_ground_and_room_to_respawn() -> void:
	for checkpoint: Dictionary in _of_kind("checkpoint"):
		var pos: Vector3 = checkpoint["pos"]
		for dx: float in [-0.5, 0.0, 0.4]:
			for dz: float in [-0.5, 0.0, 0.4]:
				var cell: Vector3i = Vector3i((pos + Vector3(dx, 0.0, dz)).floor())
				assert_true(grid.is_solid(cell + Vector3i.DOWN), str(checkpoint))
				assert_false(grid.is_solid(cell), str(checkpoint))
				assert_false(grid.is_solid(cell + Vector3i.UP), str(checkpoint))


func test_boss_checkpoint_is_outside_the_arena() -> void:
	var arena: Vector3 = _of_kind("boss_arena")[0]["center"]
	for checkpoint: Dictionary in _of_kind("checkpoint"):
		var pos: Vector3 = checkpoint["pos"]
		assert_gt(pos.distance_to(arena), BuildCap1.ARENA_WALL_R + 0.5, str(checkpoint))


func test_loose_voxel_counts() -> void:
	var counts: Dictionary[String, int] = {}
	for voxel: Dictionary in _of_kind("voxel"):
		var id: String = voxel["id"]
		var zone: String = id.get_slice("_", 1)
		counts[zone] = counts.get(zone, 0) + 1
	var expected: Dictionary[String, int] = {
		"z0": 25,
		"z1": 45,
		"z2": 40,
		"c1": 10,
		"c2": 10,
		"c3": 8,
		"c4": 10,
		"u3": 6,
		"pit": 14,
		"goal": 6
	}
	assert_eq_deep(counts, expected)


func test_dormant_enemies_have_a_group_to_wake_them() -> void:
	for enemy: Dictionary in _of_kind("enemy"):
		var dormant: bool = enemy["dormant"]
		var group: String = enemy["group"]
		assert_eq(dormant, not group.is_empty(), str(enemy))
