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


func test_dash_ditch_has_a_way_back() -> void:
	var top: float = await _travel(Vector3(56.5, 14, 57), [Vector2(48, 57)])
	assert_almost_eq(top, 20.0, 0.1)


func test_launch_stairs_reach_the_top() -> void:
	var top: float = await _travel(Vector3(185.5, 20, 99.5), [Vector2(185.5, 91.5)])
	assert_almost_eq(top, 26.0, 0.1)


func test_practice_crater_has_a_way_back() -> void:
	var top: float = await _travel(Vector3(196.5, 12, 85), [Vector2(185.5, 85)])
	assert_almost_eq(top, 20.0, 0.1)


func test_canyon_stairs_reach_the_top() -> void:
	var top: float = await _travel(Vector3(206, 20, 74.5), [Vector2(206, 67)])
	assert_almost_eq(top, 26.0, 0.1)


func test_jump_wall_can_be_climbed() -> void:
	var top: float = await _travel(Vector3(31.0, 13, 64), [Vector2(33.5, 64)], true)
	assert_almost_eq(top, 15.0, 0.1)


func test_c1_cave_has_a_way_out() -> void:
	_open(Vector3i(22, 12, 74), Vector3i(24, 12, 76))
	var route: Array[Vector2] = [Vector2(23.5, 76.5), Vector2(24.5, 76.5), Vector2(24.5, 72.5)]
	var top: float = await _travel(Vector3(22.5, 9, 75.5), route)
	assert_almost_eq(top, 13.0, 0.1)


func test_c4_cave_has_a_way_out() -> void:
	_open(Vector3i(176, 19, 96), Vector3i(178, 19, 98))
	var route: Array[Vector2] = [
		Vector2(177.5, 98.5),
		Vector2(178.5, 98.5),
		Vector2(178.5, 96.5),
		Vector2(177.4, 96.5),
		Vector2(177.4, 94.0)
	]
	var top: float = await _travel(Vector3(176.5, 15, 97.5), route, true)
	assert_almost_eq(top, 20.0, 0.1)


func test_arena_pillar_can_be_climbed() -> void:
	var at: Vector2i = BuildCap1.arena_column(BuildCap1.ARENA_PILLAR_R, 45.0)
	var route: Array[Vector2] = [
		Vector2(at.x - 0.5, at.y + 1.5),
		Vector2(at.x - 0.5, at.y + 0.5),
		Vector2(at.x - 0.5, at.y - 0.5),
		Vector2(at.x + 1.0, at.y + 1.0),
	]
	var top: float = await _travel(Vector3(at.x - 0.5, 26, at.y + 3.5), route, true)
	assert_almost_eq(top, 33.0, 0.1)


## Breaks the fragile floor over a cave, as a ground pound does.
func _open(from: Vector3i, to: Vector3i) -> void:
	world.grid.fill_box(from, to, Types.BlockId.AIR)
	for chunk: Vector3i in world.grid.dirty_chunks():
		world.rebuild_chunk(chunk)
	world.grid.clear_dirty()
