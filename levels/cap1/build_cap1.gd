class_name BuildCap1
extends RefCounted
## Builds the block grid of chapter 1 (pure). Every number comes from
## docs/plan/capitulo-1/03-mapa.md; the ones marked "own" fill a gap there.
## tools/bake_cap1.gd runs it and saves levels/cap1/cap1.voxels.

const VOXELS_PATH: String = "res://levels/cap1/cap1.voxels"

const AIR: int = Types.BlockId.AIR
const GRASS: int = Types.BlockId.GRASS
const DIRT: int = Types.BlockId.DIRT
const STONE: int = Types.BlockId.STONE
const WOOD: int = Types.BlockId.WOOD
const LEAVES: int = Types.BlockId.LEAVES
const CRYSTAL: int = Types.BlockId.CRYSTAL
const RUIN: int = Types.BlockId.RUIN_METAL
const BASALT: int = Types.BlockId.BASALT
const FRAGILE: int = Types.BlockId.FRAGILE
const VENT: int = Types.BlockId.VENT
const GRID_CUBE: int = Types.BlockId.GRID_CUBE
const SAND: int = Types.BlockId.SAND

const LAST_X: int = Cfg.World.SIZE_X - 1
const LAST_Z: int = Cfg.World.SIZE_Z - 1
const GROUND: int = 20  ## flat ground height of Z0 to Z2
const BORDER_TOP: int = 40
const BASALT_TOP: int = 1
const DIRT_DEPTH: int = 4  ## the dirt starts at h - DIRT_DEPTH

# Z0
const Z0_LAST_X: int = 66  ## the terrain goes on under the barrier
const CRATER_CENTER: Vector2 = Vector2(28.0, 64.0)
const CRATER_FLOOR: int = 13
const CRATER_R_IN: float = 12.0
const CRATER_R_OUT: float = 22.0
const FALLEN_SPHERES: Array[Vector3i] = [
	Vector3i(22, 13, 58),
	Vector3i(34, 13, 60),
	Vector3i(25, 13, 71),
	Vector3i(33, 13, 69),
	Vector3i(30, 13, 55),
]
const SMALL_SPHERE_R: float = 1.5  ## fallen spheres and crystal veins

# Z1
const Z1_FIRST_X: int = 67
const Z1_LAST_X: int = 139
const NOISE_CELL: float = 12.0
const FOREST_AMPLITUDE: float = 2.0
## Own: the hills fade to flat ground over this distance to paths and buildings.
const FLAT_BLEND: float = 3.0
const PATH_HALF_WIDTH: float = 3.0
const PATH_MAIN: Array[Vector2] = [
	Vector2(67, 64),
	Vector2(86, 64),
	Vector2(88, 40),
	Vector2(108, 44),
	Vector2(103, 50),  # these two go around the beacon tower
	Vector2(103, 58),
	Vector2(116, 64),
]
const PATH_NORTH: Array[Vector2] = [
	Vector2(116, 64), Vector2(122, 92), Vector2(136, 72), Vector2(138, 64)
]
const PATH_SOUTH: Array[Vector2] = [
	Vector2(116, 64),
	Vector2(124, 52),
	Vector2(130, 36),
	Vector2(136, 56),
	Vector2(138, 64),
	Vector2(140, 64),
]
## Own: footprints kept flat at GROUND, with some margin.
const FOREST_FLATS: Array[Rect2i] = [
	Rect2i(81, 29, 14, 14),  # Puesto 7
	Rect2i(106, 48, 11, 9),  # beacon tower
	Rect2i(99, 33, 6, 6),  # T1 pillar
	Rect2i(111, 71, 6, 6),  # T2 pillar
	Rect2i(74, 93, 11, 6),  # twin trunks
	Rect2i(119, 99, 20, 13),  # C2 hill
]
const TREE_COUNT: int = 70
const TREE_MIN_DISTANCE: float = 5.0
const TREE_CLEARANCE: float = 3.0
const TREE_TRUNK_MIN: int = 4
const TREE_TRUNK_MAX: int = 7
const TREE_GRID_CHANCE: float = 0.15
const PLACE_TRIES: int = 20000  ## own: limit of random attempts
## Own: enemies and their patrols, from (x, y) to (z, w). No trees there.
const CLEAR_SEGMENTS: Array[Vector4] = [
	Vector4(96, 44, 104, 44),
	Vector4(106, 58, 106, 70),
	Vector4(98, 80, 98, 80),
	Vector4(110, 98, 110, 98),
	Vector4(124, 34, 124, 34),
	Vector4(118, 96, 126, 88),
	Vector4(119, 92, 123, 90),
	Vector4(120, 86, 120, 86),
]
const PATCH_COUNT: int = 6
const PATCH_R_MIN: float = 3.0
const PATCH_R_MAX: float = 5.0
const FOREST_VEINS: Array[Vector2i] = [Vector2i(100, 26), Vector2i(112, 100), Vector2i(126, 30)]
const VEIN_CLEARANCE: int = 3  ## own: free blocks around a vein, for its voxels
const CLEARING_CENTER: Vector2 = Vector2(96.0, 100.0)
const CLEARING_R: float = 7.0

# Z2
const Z2_FIRST_X: int = 140
const Z2_LAST_X: int = 208
const DIRT_SHARE: float = 0.6
const PATH_RUINS: Array[Vector2] = [
	Vector2(138, 64), Vector2(160, 64), Vector2(160, 92), Vector2(172, 92)
]
const CRATER_COUNT: int = 12
const CRATER_MIN: float = 3.0
const CRATER_MAX: float = 6.0
const CRATER_Y: float = 21.0
const TOWER_SIZE: int = 5
const TOWER_BROKEN_LAYERS: int = 3
const TOWER_BREAK_CHANCE: float = 0.5
## x0, z0, height. Own heights in 8..18, so that U3 and U2 rise above theirs.
const RUIN_TOWERS: Array[Vector3i] = [
	Vector3i(146, 26, 10),
	Vector3i(152, 58, 9),
	Vector3i(170, 44, 12),
	Vector3i(186, 68, 11),
	Vector3i(198, 30, 13),
	Vector3i(156, 26, 18),
]
## Towers with a roof: something stands on top of them.
const ROOFED_TOWERS: Array[Vector2i] = [
	Vector2i(152, 58), Vector2i(186, 68), Vector2i(198, 30), Vector2i(156, 26)
]
const TALL_TOWER: Vector2i = Vector2i(156, 26)
const RUIN_VEINS: Array[Vector2i] = [
	Vector2i(146, 20),
	Vector2i(176, 40),
	Vector2i(190, 110),
	Vector2i(204, 90),
	Vector2i(204, 58),
]
## Own: x0, z0 of the 5x1x3 slabs. One end is buried and the other sticks out.
const FALLEN_GLIDERS: Array[Vector2i] = [
	Vector2i(142, 69), Vector2i(165, 69), Vector2i(150, 86), Vector2i(166, 75)
]
## Own: what the random craters must not touch.
const RUINS_KEEP: Array[Rect2i] = [
	Rect2i(138, 60, 5, 9),  # CP2 side
	Rect2i(143, 46, 35, 5),  # north trench
	Rect2i(149, 78, 43, 5),  # south trench
	Rect2i(163, 83, 38, 19),  # hangar, launch stairs and practice crater
	Rect2i(156, 92, 9, 9),  # S7
	Rect2i(160, 24, 7, 9),  # U2
	Rect2i(192, 36, 9, 9),  # U3
	Rect2i(200, 56, 9, 19),  # CP4 and jump stairs
]

# Z3
const ABYSS_FIRST_X: int = 209
const ABYSS_LAST_X: int = 243
const ABYSS_FLOOR: int = 2
const MESA_FIRST_X: int = 244
const MESA_LAST_X: int = 286
const MESA_HEIGHT: int = 26
const MESA_FIRST_Z: int = 21  ## north of this the ground is gone, under the bridge
## Block at the center of each 3x3 wind pillar; y is its vent.
const WIND_PILLARS: Array[Vector3i] = [
	Vector3i(214, 18, 64), Vector3i(224, 22, 56), Vector3i(234, 20, 70)
]
const ARENA_CENTER: Vector3 = Vector3(265.0, 26.0, 64.0)
const ARENA_DISC_R: float = 8.0
const ARENA_RING_R: float = 15.0
const ARENA_WALL_R: float = 17.0
const ARENA_WALL_TOP: int = 29
const ARENA_PILLAR_R: float = 11.0
const ARENA_PILLAR_TOP: int = 32
const ARENA_UPDRAFT_R: float = 13.0

var _grid: VoxelGrid
var _rng: Rng


## Smooth random values in [-1, 1] over a lattice.
class ValueNoise:
	var _values: PackedFloat32Array = PackedFloat32Array()
	var _columns: int

	func _init(rng: Rng, columns: int, rows: int) -> void:
		_columns = columns
		for _i: int in columns * rows:
			_values.append(rng.range_float(-1.0, 1.0))

	func at(x: float, z: float) -> float:
		var cx: int = floori(x)
		var cz: int = floori(z)
		var tx: float = smoothstep(0.0, 1.0, x - cx)
		var tz: float = smoothstep(0.0, 1.0, z - cz)
		var i: int = cz * _columns + cx
		var near: float = lerpf(_values[i], _values[i + 1], tx)
		var far: float = lerpf(_values[i + _columns], _values[i + _columns + 1], tx)
		return lerpf(near, far, tz)


## Fills `grid` with the whole chapter. Same seed, same blocks.
func build(grid: VoxelGrid, rng: Rng) -> void:
	_grid = grid
	_rng = rng
	_build_z0()
	_build_z1()
	_build_z2()
	_build_z3()
	_build_arena()
	_build_borders()


## The grid saved by tools/bake_cap1.gd.
static func load_baked() -> VoxelGrid:
	var grid: VoxelGrid = VoxelGrid.new()
	var error: Error = grid.load_from(VOXELS_PATH)
	if error != OK:
		push_error("Could not load %s (%s)" % [VOXELS_PATH, error_string(error)])
	return grid


## North-west block of the 2x2 column nearest to a point of the arena.
static func arena_column(radius: float, degrees: float) -> Vector2i:
	var direction: Vector2 = Vector2.from_angle(deg_to_rad(degrees))
	var corner: Vector2 = Vector2(ARENA_CENTER.x, ARENA_CENTER.z) + direction * radius
	return Vector2i(corner.round()) - Vector2i.ONE


# --- Constructor functions (names from 03-mapa.md) ---


func fill(a: Vector3i, b: Vector3i, block: int) -> void:
	_grid.fill_box(a, b, block)


func carve(a: Vector3i, b: Vector3i) -> void:
	_grid.fill_box(a, b, AIR)


func sphere(c: Vector3, r: float, block: int) -> void:
	var low: Vector3i = Vector3i((c - Vector3.ONE * r).floor())
	var high: Vector3i = Vector3i((c + Vector3.ONE * r).ceil())
	for y: int in range(low.y, high.y):
		for z: int in range(low.z, high.z):
			for x: int in range(low.x, high.x):
				if (Vector3(x, y, z) + Vector3.ONE * 0.5).distance_to(c) <= r:
					_grid.set_block(Vector3i(x, y, z), block)


## Ground columns. `h` takes (x, z) and returns the height. Neighbors of the same
## height along x are filled together, which is much faster than one by one.
func heightmap(x0: int, z0: int, x1: int, z1: int, h: Callable, surface: int) -> void:
	fill(Vector3i(x0, 0, z0), Vector3i(x1, BASALT_TOP, z1), BASALT)
	for z: int in range(z0, z1 + 1):
		var from: int = x0
		var height: int = h.call(x0, z)
		for x: int in range(x0 + 1, x1 + 2):
			var next: int = h.call(x, z) if x <= x1 else -1
			if next == height:
				continue
			_ground_run(from, x - 1, z, height, surface)
			from = x
			height = next


func _ground_run(x0: int, x1: int, z: int, height: int, surface: int) -> void:
	fill(Vector3i(x0, BASALT_TOP + 1, z), Vector3i(x1, height - DIRT_DEPTH - 1, z), STONE)
	fill(Vector3i(x0, height - DIRT_DEPTH, z), Vector3i(x1, height - 2, z), DIRT)
	fill(Vector3i(x0, height - 1, z), Vector3i(x1, height - 1, z), surface)


## Only walls, without roof or floor.
func hollow_box(a: Vector3i, b: Vector3i, block: int) -> void:
	fill(a, Vector3i(b.x, b.y, a.z), block)
	fill(Vector3i(a.x, a.y, b.z), b, block)
	fill(a, Vector3i(a.x, b.y, b.z), block)
	fill(Vector3i(b.x, a.y, a.z), b, block)


## `canopy` is the width of the leaves: 3 or 5.
func tree(x: int, z: int, trunk_h: int, canopy: int, leaves: int) -> void:
	var y: int = _grid.ground_at(x, z)
	var top: int = y + trunk_h
	var reach: int = canopy / 2
	fill(Vector3i(x - reach, top - 2, z - reach), Vector3i(x + reach, top - 1, z + reach), leaves)
	fill(Vector3i(x - 1, top, z - 1), Vector3i(x + 1, top, z + 1), leaves)
	fill(Vector3i(x, y, z), Vector3i(x, top - 1, z), WOOD)


func ruin_tower(x0: int, z0: int, size: int, y0: int, height: int, broken_top: bool) -> void:
	var a: Vector3i = Vector3i(x0, y0, z0)
	var b: Vector3i = Vector3i(x0 + size - 1, y0 + height - 1, z0 + size - 1)
	hollow_box(a, b, RUIN)
	if not broken_top:
		return
	for y: int in range(b.y - TOWER_BROKEN_LAYERS + 1, b.y + 1):
		for z: int in range(a.z, b.z + 1):
			for x: int in range(a.x, b.x + 1):
				if _rng.next_float() < TOWER_BREAK_CHANCE:
					_grid.set_block(Vector3i(x, y, z), AIR)


func disc(cx: float, cz: float, y: int, r: float, block: int) -> void:
	for cell: Vector2i in _cells_in_ring(Vector2(cx, cz), 0.0, r):
		_grid.set_block(Vector3i(cell.x, y, cell.y), block)


# --- Zones ---


func _build_z0() -> void:
	heightmap(1, 1, Z0_LAST_X, LAST_Z - 1, _crater_height, GRASS)
	for cell: Vector2i in _cells_in_ring(CRATER_CENTER, 0.0, CRATER_R_OUT):
		var inner: bool = _cell_distance(cell, CRATER_CENTER) < CRATER_R_IN
		_paint(cell, SAND if inner else DIRT)
	for at: Vector3i in FALLEN_SPHERES:
		sphere(Vector3(at) + Vector3.DOWN * 0.5, SMALL_SPHERE_R, RUIN)
	fill(Vector3i(33, 13, 58), Vector3i(33, 14, 70), RUIN)  # jump wall
	_build_dash_ditch()
	_build_barrier()
	# Secret C1. The fragile floor sits one block under the crater slope around it.
	carve(Vector3i(21, 9, 73), Vector3i(25, 11, 77))
	fill(Vector3i(22, 12, 74), Vector3i(24, 12, 76), FRAGILE)
	carve(Vector3i(22, 13, 74), Vector3i(24, 14, 76))
	for i: int in 3:  # way out, under the hole
		fill(Vector3i(24, 9, 76 - i), Vector3i(24, 9 + i, 76 - i), STONE)


func _build_dash_ditch() -> void:
	carve(Vector3i(50, 14, 56), Vector3i(57, 19, 72))
	for i: int in 5:  # back up to the west
		fill(Vector3i(50 + i, 14, 56), Vector3i(50 + i, 18 - i, 57), DIRT)


func _build_barrier() -> void:
	fill(Vector3i(62, 20, 1), Vector3i(66, 29, 126), RUIN)
	fill(Vector3i(58, 20, 61), Vector3i(58, 29, 67), RUIN)
	fill(Vector3i(58, 20, 61), Vector3i(61, 29, 61), RUIN)
	carve(Vector3i(63, 20, 62), Vector3i(65, 28, 66))
	fill(Vector3i(63, 29, 63), Vector3i(65, 29, 65), FRAGILE)
	carve(Vector3i(66, 20, 63), Vector3i(66, 22, 65))


func _build_z1() -> void:
	var cells: int = ceili(Cfg.World.SIZE_X / NOISE_CELL) + 1
	var noise: ValueNoise = ValueNoise.new(_rng, cells, cells)
	var height: Callable = func(x: int, z: int) -> int: return _forest_height(noise, x, z)
	heightmap(Z1_FIRST_X, 1, Z1_LAST_X, LAST_Z - 1, height, GRASS)
	_paint_grid_patches()
	for z: int in range(1, LAST_Z):
		for x: int in range(Z1_FIRST_X, Z1_LAST_X + 1):
			if _forest_path_distance(Vector2(x + 0.5, z + 0.5)) <= PATH_HALF_WIDTH:
				_paint(Vector2i(x, z), DIRT)
	for cell: Vector2i in _cells_in_ring(CLEARING_CENTER, CLEARING_R - 0.5, CLEARING_R + 0.5):
		_paint(cell, GRID_CUBE)
	_plant_trees()  # before the buildings, so ground_at only sees terrain
	_build_forest_buildings()
	_build_forest_secrets()


func _build_forest_buildings() -> void:
	# Puesto 7
	hollow_box(Vector3i(83, 20, 31), Vector3i(92, 22, 40), RUIN)
	carve(Vector3i(86, 20, 40), Vector3i(88, 22, 40))
	carve(Vector3i(92, 20, 34), Vector3i(92, 22, 36))
	for vein: Vector2i in FOREST_VEINS:
		_crystal_vein(vein)
	fill(Vector3i(101, 20, 35), Vector3i(102, 23, 36), RUIN)  # T1
	fill(Vector3i(113, 20, 73), Vector3i(114, 24, 74), RUIN)  # T2
	# Beacon tower
	ruin_tower(108, 50, TOWER_SIZE, 20, 14, false)
	carve(Vector3i(108, 20, 52), Vector3i(108, 21, 52))
	fill(Vector3i(112, 33, 50), Vector3i(114, 33, 54), RUIN)


func _build_forest_secrets() -> void:
	# C3: twin trunks
	fill(Vector3i(76, 20, 95), Vector3i(77, 31, 96), WOOD)
	fill(Vector3i(81, 20, 95), Vector3i(82, 31, 96), WOOD)
	fill(Vector3i(74, 32, 93), Vector3i(84, 34, 98), LEAVES)
	carve(Vector3i(78, 32, 95), Vector3i(80, 34, 96))
	# C2: hill with a cave. The box closes the corners that the sphere leaves open.
	sphere(Vector3(131.0, 20.0, 105.0), 6.0, STONE)
	fill(Vector3i(126, 20, 102), Vector3i(133, 24, 108), STONE)
	carve(Vector3i(127, 20, 103), Vector3i(132, 23, 107))
	fill(Vector3i(126, 20, 104), Vector3i(126, 22, 106), FRAGILE)
	carve(Vector3i(125, 20, 104), Vector3i(125, 22, 106))
	for z: int in [103, 107]:
		_grid.set_block(Vector3i(132, 20, z), CRYSTAL)


func _build_z2() -> void:
	var flat: Callable = func(_x: int, _z: int) -> int: return GROUND
	heightmap(Z2_FIRST_X, 1, Z2_LAST_X, LAST_Z - 1, flat, DIRT)
	_mix_ruins_surface()
	_dig_craters()
	carve(Vector3i(144, 17, 47), Vector3i(176, 19, 49))
	carve(Vector3i(150, 17, 79), Vector3i(190, 19, 81))
	for tower: Vector3i in RUIN_TOWERS:
		var at: Vector2i = Vector2i(tower.x, tower.y)
		ruin_tower(at.x, at.y, TOWER_SIZE, GROUND, tower.z, at != TALL_TOWER)
		if ROOFED_TOWERS.has(at):
			var roof: int = GROUND + tower.z - 1
			var last: Vector2i = at + Vector2i.ONE * (TOWER_SIZE - 1)
			fill(Vector3i(at.x, roof, at.y), Vector3i(last.x, roof, last.y), RUIN)
	for at: Vector2i in FALLEN_GLIDERS:
		fill(Vector3i(at.x, 19, at.y), Vector3i(at.x + 1, 19, at.y + 2), RUIN)
		fill(Vector3i(at.x + 2, 20, at.y), Vector3i(at.x + 4, 20, at.y + 2), RUIN)
	for vein: Vector2i in RUIN_VEINS:
		_crystal_vein(vein)
	_build_hangar()
	_build_practice_crater()
	# Jump stairs at the edge of the canyon, south of CP4
	fill(Vector3i(204, 20, 66), Vector3i(207, 25, 67), RUIN)
	for i: int in 5:
		fill(Vector3i(204, 20, 68 + i), Vector3i(207, 24 - i, 68 + i), RUIN)


func _build_hangar() -> void:
	hollow_box(Vector3i(164, 20, 84), Vector3i(180, 29, 100), RUIN)
	fill(Vector3i(164, 30, 84), Vector3i(180, 30, 100), RUIN)
	carve(Vector3i(164, 20, 86), Vector3i(164, 27, 98))
	carve(Vector3i(180, 20, 88), Vector3i(180, 26, 96))
	# Secret C4
	carve(Vector3i(175, 15, 95), Vector3i(179, 18, 99))
	fill(Vector3i(176, 19, 96), Vector3i(178, 19, 98), FRAGILE)
	for x: int in [175, 179]:
		for z: int in [95, 99]:
			_grid.set_block(Vector3i(x, 15, z), CRYSTAL)
	for i: int in 3:  # way out, under the hole
		fill(Vector3i(178, 15, 98 - i), Vector3i(178, 15 + i, 98 - i), STONE)
	fill(Vector3i(177, 15, 96), Vector3i(177, 18, 96), STONE)


func _build_practice_crater() -> void:
	# Launch stairs: they climb to the north and end facing U1.
	fill(Vector3i(184, 20, 90), Vector3i(186, 25, 92), RUIN)
	for i: int in 5:
		fill(Vector3i(184, 20, 93 + i), Vector3i(186, 24 - i, 93 + i), RUIN)
	carve(Vector3i(187, 12, 84), Vector3i(200, 19, 100))
	for i: int in 7:  # back up to the west
		fill(Vector3i(187 + i, 12, 84), Vector3i(187 + i, 18 - i, 85), STONE)
	fill(Vector3i(193, 11, 91), Vector3i(195, 11, 93), VENT)


func _build_z3() -> void:
	fill(Vector3i(ABYSS_FIRST_X, 0, 1), Vector3i(MESA_LAST_X, BASALT_TOP, LAST_Z - 1), BASALT)
	fill(
		Vector3i(ABYSS_FIRST_X, ABYSS_FLOOR, 1),
		Vector3i(MESA_LAST_X, ABYSS_FLOOR, LAST_Z - 1),
		SAND
	)
	for vent: Vector3i in WIND_PILLARS:
		fill(
			Vector3i(vent.x - 1, 3, vent.z - 1), Vector3i(vent.x + 1, vent.y - 1, vent.z + 1), STONE
		)
		fill(vent - Vector3i(1, 0, 1), vent + Vector3i(1, 0, 1), VENT)
	var mesa: Callable = func(_x: int, _z: int) -> int: return MESA_HEIGHT
	heightmap(MESA_FIRST_X, MESA_FIRST_Z, MESA_LAST_X, LAST_Z - 1, mesa, GRASS)
	# Cliffs
	fill(Vector3i(MESA_FIRST_X, 3, MESA_FIRST_Z), Vector3i(MESA_FIRST_X, 25, LAST_Z - 1), STONE)
	fill(Vector3i(MESA_FIRST_X, 3, MESA_FIRST_Z), Vector3i(MESA_LAST_X, 25, MESA_FIRST_Z), STONE)
	fill(Vector3i(260, 25, 8), Vector3i(264, 25, 32), RUIN)  # broken bridge


func _build_arena() -> void:
	var center: Vector2 = Vector2(ARENA_CENTER.x, ARENA_CENTER.z)
	for cell: Vector2i in _cells_in_ring(center, 0.0, ARENA_RING_R):
		if _cell_distance(cell, center) <= ARENA_DISC_R:
			fill(Vector3i(cell.x, 3, cell.y), Vector3i(cell.x, 25, cell.y), STONE)
		else:
			carve(Vector3i(cell.x, 3, cell.y), Vector3i(cell.x, 24, cell.y))
			_grid.set_block(Vector3i(cell.x, 25, cell.y), SAND)
	for cell: Vector2i in _cells_in_ring(center, ARENA_WALL_R - 0.5, ARENA_WALL_R + 0.5):
		if cell.x < center.x and cell.y >= 61 and cell.y <= 67:
			continue  # entrance
		fill(
			Vector3i(cell.x, MESA_HEIGHT, cell.y), Vector3i(cell.x, ARENA_WALL_TOP, cell.y), BASALT
		)
	for i: int in 4:
		var pillar: Vector2i = arena_column(ARENA_PILLAR_R, 45.0 + 90.0 * i)
		fill(
			Vector3i(pillar.x, 3, pillar.y),
			Vector3i(pillar.x + 1, ARENA_PILLAR_TOP, pillar.y + 1),
			STONE
		)
		# Steps in a row on the west side. Two blocks tall each, so that the jump to
		# the next one is against a wall, like the jump wall of Z0.
		for step: int in 3:
			var foot: Vector3i = Vector3i(pillar.x - 1, 26 + 2 * step, pillar.y + 1 - step)
			fill(foot, foot + Vector3i.UP, STONE)
		var vent: Vector2i = arena_column(ARENA_UPDRAFT_R, 90.0 * i)
		fill(Vector3i(vent.x, 3, vent.y), Vector3i(vent.x + 1, 24, vent.y + 1), STONE)
		fill(Vector3i(vent.x, 25, vent.y), Vector3i(vent.x + 1, 25, vent.y + 1), VENT)


func _build_borders() -> void:
	fill(Vector3i(0, 0, 0), Vector3i(0, BORDER_TOP, LAST_Z), BASALT)
	fill(Vector3i(LAST_X, 0, 0), Vector3i(LAST_X, BORDER_TOP, LAST_Z), BASALT)
	fill(Vector3i(0, 0, 0), Vector3i(LAST_X, BORDER_TOP, 0), BASALT)
	fill(Vector3i(0, 0, LAST_Z), Vector3i(LAST_X, BORDER_TOP, LAST_Z), BASALT)
	# The lookout sees the Aguja over a low parapet.
	carve(Vector3i(LAST_X, 28, 57), Vector3i(LAST_X, BORDER_TOP, 71))


# --- Terrain helpers ---


func _crater_height(x: int, z: int) -> int:
	var d: float = _cell_distance(Vector2i(x, z), CRATER_CENTER)
	return roundi(
		remap(clampf(d, CRATER_R_IN, CRATER_R_OUT), CRATER_R_IN, CRATER_R_OUT, 13.0, 20.0)
	)


func _forest_height(noise: ValueNoise, x: int, z: int) -> int:
	var at: Vector2 = Vector2(x + 0.5, z + 0.5)
	var free: float = _forest_path_distance(at) - PATH_HALF_WIDTH
	for flat: Rect2i in FOREST_FLATS:
		free = minf(free, _rect_distance(flat, at))
	var hills: float = clampf(free / FLAT_BLEND, 0.0, 1.0)
	return GROUND + roundi(FOREST_AMPLITUDE * hills * noise.at(x / NOISE_CELL, z / NOISE_CELL))


## Sand on the highest noise values, so that dirt covers exactly DIRT_SHARE.
func _mix_ruins_surface() -> void:
	var cells: int = ceili(Cfg.World.SIZE_X / NOISE_CELL) + 1
	var noise: ValueNoise = ValueNoise.new(_rng, cells, cells)
	var values: PackedFloat32Array = PackedFloat32Array()
	for z: int in range(1, LAST_Z):
		for x: int in range(Z2_FIRST_X, Z2_LAST_X + 1):
			values.append(noise.at(x / NOISE_CELL, z / NOISE_CELL))
	var sorted: PackedFloat32Array = values.duplicate()
	sorted.sort()
	var limit: float = sorted[int(sorted.size() * DIRT_SHARE)]
	var i: int = 0
	for z: int in range(1, LAST_Z):
		for x: int in range(Z2_FIRST_X, Z2_LAST_X + 1):
			if values[i] >= limit:
				_grid.set_block(Vector3i(x, GROUND - 1, z), SAND)
			i += 1


func _paint_grid_patches() -> void:
	var placed: int = 0
	for _try: int in PLACE_TRIES:
		if placed == PATCH_COUNT:
			return
		var r: float = _rng.range_float(PATCH_R_MIN, PATCH_R_MAX)
		var at: Vector2 = Vector2(
			_rng.range_float(Z1_FIRST_X + r, Z1_LAST_X - r), _rng.range_float(1.0 + r, LAST_Z - r)
		)
		if _forest_path_distance(at) <= PATH_HALF_WIDTH + r or _hits_forest_building(at, r):
			continue
		for cell: Vector2i in _cells_in_ring(at, 0.0, r):
			_paint(cell, GRID_CUBE)
		placed += 1
	push_error("Only %d grid patches fit" % placed)


func _plant_trees() -> void:
	var trees: Array[Vector2i] = []
	for _try: int in PLACE_TRIES:
		if trees.size() == TREE_COUNT:
			break
		var cell: Vector2i = Vector2i(
			_rng.range_int(Z1_FIRST_X + 2, Z1_LAST_X - 2), _rng.range_int(3, LAST_Z - 3)
		)
		if _can_plant(cell, trees):
			trees.append(cell)
	var grounds: Array[int] = []
	for cell: Vector2i in trees:
		grounds.append(_grid.ground_at(cell.x, cell.y))
	for i: int in trees.size():
		var trunk: int = _rng.range_int(TREE_TRUNK_MIN, TREE_TRUNK_MAX)
		var canopy: int = 3 if _rng.next_float() < 0.5 else 5
		var leaves: int = GRID_CUBE if _rng.next_float() < TREE_GRID_CHANCE else LEAVES
		tree(trees[i].x, trees[i].y, trunk, canopy, leaves)


func _can_plant(cell: Vector2i, trees: Array[Vector2i]) -> bool:
	var at: Vector2 = Vector2(cell) + Vector2.ONE * 0.5
	if _forest_path_distance(at) <= PATH_HALF_WIDTH + TREE_CLEARANCE:
		return false
	if _hits_forest_building(at, TREE_CLEARANCE):
		return false
	for segment: Vector4 in CLEAR_SEGMENTS:
		var a: Vector2 = Vector2(segment.x, segment.y)
		var b: Vector2 = Vector2(segment.z, segment.w)
		if Geometry2D.get_closest_point_to_segment(at, a, b).distance_to(at) <= TREE_CLEARANCE:
			return false
	for other: Vector2i in trees:
		if cell.distance_to(other) < TREE_MIN_DISTANCE:
			return false
	return true


func _hits_forest_building(at: Vector2, margin: float) -> bool:
	for flat: Rect2i in FOREST_FLATS:
		if _rect_distance(flat, at) <= margin:
			return true
	for vein: Vector2i in FOREST_VEINS:
		if at.distance_to(vein) <= margin + VEIN_CLEARANCE:
			return true
	return at.distance_to(CLEARING_CENTER) <= margin + CLEARING_R


func _dig_craters() -> void:
	var dug: Array[Vector3] = []  # x, z, radius
	for _try: int in PLACE_TRIES:
		if dug.size() == CRATER_COUNT:
			return
		var r: float = _rng.range_float(CRATER_MIN, CRATER_MAX)
		var at: Vector2 = Vector2(
			_rng.range_float(Z2_FIRST_X + r, Z2_LAST_X - r - 1.0),
			_rng.range_float(2.0 + r, LAST_Z - r - 1.0)
		)
		if _can_dig(at, r, dug):
			dug.append(Vector3(at.x, at.y, r))
			sphere(Vector3(at.x, CRATER_Y, at.y), r, AIR)
	push_error("Only %d craters fit" % dug.size())


func _can_dig(at: Vector2, r: float, dug: Array[Vector3]) -> bool:
	if _path_distance(at, PATH_RUINS) <= PATH_HALF_WIDTH + r:
		return false
	var keep: Array[Rect2i] = RUINS_KEEP.duplicate()
	for tower: Vector3i in RUIN_TOWERS:
		keep.append(Rect2i(tower.x, tower.y, TOWER_SIZE, TOWER_SIZE).grow(1))
	for slab: Vector2i in FALLEN_GLIDERS:
		keep.append(Rect2i(slab, Vector2i(5, 3)))
	for vein: Vector2i in RUIN_VEINS:
		keep.append(Rect2i(vein, Vector2i.ZERO).grow(VEIN_CLEARANCE))
	for rect: Rect2i in keep:
		if _rect_distance(rect, at) <= r:
			return false
	for other: Vector3 in dug:
		if at.distance_to(Vector2(other.x, other.y)) <= r + other.z:
			return false
	return true


func _crystal_vein(at: Vector2i) -> void:
	sphere(Vector3(at.x, _grid.ground_at(at.x, at.y), at.y), SMALL_SPHERE_R, CRYSTAL)


## Changes the surface block, following the terrain.
func _paint(cell: Vector2i, block: int) -> void:
	_grid.set_block(Vector3i(cell.x, _grid.ground_at(cell.x, cell.y) - 1, cell.y), block)


# --- Geometry helpers ---


static func _cell_distance(cell: Vector2i, center: Vector2) -> float:
	return (Vector2(cell) + Vector2.ONE * 0.5).distance_to(center)


## Columns whose center is at a distance in [r_min, r_max] from `center`.
static func _cells_in_ring(center: Vector2, r_min: float, r_max: float) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	var low: Vector2i = Vector2i((center - Vector2.ONE * r_max).floor())
	var high: Vector2i = Vector2i((center + Vector2.ONE * r_max).ceil())
	for z: int in range(low.y, high.y):
		for x: int in range(low.x, high.x):
			var d: float = _cell_distance(Vector2i(x, z), center)
			if d >= r_min and d <= r_max:
				cells.append(Vector2i(x, z))
	return cells


static func _path_distance(at: Vector2, path: Array[Vector2]) -> float:
	var best: float = INF
	for i: int in path.size() - 1:
		var closest: Vector2 = Geometry2D.get_closest_point_to_segment(at, path[i], path[i + 1])
		best = minf(best, closest.distance_to(at))
	return best


static func _forest_path_distance(at: Vector2) -> float:
	return minf(
		_path_distance(at, PATH_MAIN),
		minf(_path_distance(at, PATH_NORTH), _path_distance(at, PATH_SOUTH))
	)


## Distance from a point to a rectangle of blocks. 0 inside.
static func _rect_distance(rect: Rect2i, at: Vector2) -> float:
	var closest: Vector2 = at.clamp(Vector2(rect.position), Vector2(rect.end))
	return closest.distance_to(at)
