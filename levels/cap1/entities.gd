class_name Cap1Entities
extends RefCounted
## Every entity of chapter 1 as data (pure). Positions come from 03-mapa.md.
##
## Kinds and fields:
## - spawn: pos
## - checkpoint: id, pos, min_voxels, area (AABB; empty = usual radius)
## - voxel: id, pos, voxel (generic, crystal)
## - enemy: id, type (soldier, thief, turret, bird, hopper, worm), elite, pos,
##   patrol ([a, b] or empty), group, dormant, drops
## - updraft: id, base, radius, height, requires_flag
## - terminal, beacon, brisa, overlook, chapa: id, pos
## - trigger: id, event, box (AABB) or center + r
## - radio: id, line, pos (the icon), event (only shows when the story says it)
## - kill_volume: box
## - barrier: id, box (invisible wall)
## - boss_arena: center, radius
##
## Heights: `pos` of an enemy, checkpoint, terminal, beacon and overlook is the
## ground under it (birds: their anchor). Voxels, chapas, Brisa and the spawn give
## their center. `base` of an updraft is the floor of the column.
##
## A dormant enemy wakes when EventBus.story says the name in `group`.

const HANGAR_CEILING: int = 28  ## where to look for the ground from, indoors
const C1_CEILING: int = 11
const C4_CEILING: int = 18
const TRENCH_CEILING: int = 19
const SMALL_RADIUS: float = 2.5
## Wider than the turn of the large glider, so that one can circle up in it.
const GLIDE_RADIUS: float = 4.0
const LAST_INNER_Z: int = Cfg.World.SIZE_Z - 2  ## inside the south wall
const PATH_VOXEL_SIDE: float = 1.0  ## own: keeps the voxels off the wall of Puesto 7

var _grid: VoxelGrid
var _list: Array[Dictionary] = []
var _voxel_count: Dictionary[String, int] = {}


## Entities over the baked level. Heights never depend on blocks broken in play.
static func all() -> Array[Dictionary]:
	return from_grid(BuildCap1.load_baked())


static func from_grid(grid: VoxelGrid) -> Array[Dictionary]:
	var maker: Cap1Entities = Cap1Entities.new()
	maker._grid = grid
	maker._add_z0()
	maker._add_z1()
	maker._add_z1_enemies()
	maker._add_z2()
	maker._add_z2_enemies()
	maker._add_z3()
	maker._add_south()
	maker._add_radio()
	return maker._list


func _add_z0() -> void:
	_list.append({"kind": "spawn", "pos": Vector3(28.0, 13.5, 64.0)})
	_checkpoint("CP0", Vector3(28, 13, 66), 0)
	# The line shows the way and the jump over the wall at x = 33.
	var line: Dictionary[float, float] = {
		29.5: 13.5,
		30.5: 13.5,
		31.5: 13.5,
		32.5: 14.5,
		33.5: 15.5,
		34.5: 14.5,
		35.5: 13.5,
		36.5: 13.5,
		37.5: 13.5,
		38.5: 13.5
	}
	for x: float in line:
		_voxel("z0", Vector3(x, line[x], 64.0))
	for at: Vector3i in BuildCap1.FALLEN_SPHERES:
		_voxel("z0", Vector3(at.x + 2.0, 13.5, at.z))
	_voxel("z0", Vector3(28.0, 13.5, 60.0))
	for z: int in [60, 62, 66, 68]:
		_voxel("z0", Vector3(33.5, 15.5, z))
	for x: int in range(51, 56):
		_voxel("z0", Vector3(x, 14.5, 64.0))
	_chapa("C1", Vector3(22.5, 9.5, 67.5))
	_secret_voxels("c1", Rect2i(18, 66, 6, 6), C1_CEILING, Vector2i(22, 67), 10)

	_trigger_box("hint:H02", Vector3i(29, 13, 56), Vector3i(34, 18, 72))
	_trigger_box("hint:H03", Vector3i(46, 14, 1), Vector3i(57, 25, LAST_INNER_Z))
	_trigger_box("hint:H04", Vector3i(59, 20, 72), Vector3i(61, 29, 77))
	_trigger_box("hint:H05", Vector3i(58, 30, 1), Vector3i(66, 63, LAST_INNER_Z))


func _add_z1() -> void:
	_checkpoint("CP1", Vector3(86, 20, 38), 10)
	_checkpoint("CP2", Vector3(138, 20, 64), 15)
	_list.append({"kind": "terminal", "id": "TERMINAL", "pos": Vector3(87.5, 20.0, 35.5)})
	_list.append({"kind": "beacon", "id": "B1", "pos": Vector3(113, 34, 52)})
	_voxels_on_path("z1", BuildCap1.PATH_MAIN, Vector3(3.0, 15.0, 5.0), 3)
	for z: int in range(32, 36):
		for x: int in [89, 90]:
			_voxel("z1", Vector3(x + 0.5, 20.5, z + 0.5))
	for vein: Vector2i in BuildCap1.FOREST_VEINS:
		_voxel_ring("z1", Vector2(vein), 3.0, 6)
	for x: float in [112.5, 114.5]:
		for z: float in [50.5, 54.5]:
			_voxel("z1", Vector3(x, 34.5, z))
	_chapa("C2", Vector3(130.5, 20.5, 105.5))
	_secret_voxels("c2", Rect2i(128, 103, 4, 5), 23, Vector2i(130, 105), 10)
	_chapa("C3", Vector3(79, 35.5, 97))
	for x: int in [75, 76, 82, 83]:
		for z: int in [94, 97]:
			_voxel("c3", Vector3(x + 0.5, 35.5, z + 0.5))

	_trigger_ball("hint:H06", Vector3(87.5, 20.5, 35.5), 4.0)
	_trigger_ball("hint:H13", Vector3(113, 34.5, 52), 4.0)
	_trigger_ball("hint:H13", Vector3(107, 20.5, 52.5), 3.0, "door")
	_trigger_box("story:ambush", Vector3i(118, 18, 84), Vector3i(126, 32, 92))


func _add_z1_enemies() -> void:
	_enemy("S1", "soldier", Vector2(96, 44), {"to": Vector2(104, 44)})
	_enemy("S2", "soldier", Vector2(106, 58), {"to": Vector2(106, 70)})
	_enemy("S3", "soldier", Vector2(98, 80))
	_enemy("T1", "turret", Vector2(102, 36))
	_enemy("T2", "turret", Vector2(114, 74))
	_enemy("L1", "thief", Vector2(110, 98))
	_enemy("L2", "thief", Vector2(124, 34))
	_enemy("SE1", "soldier", BuildCap1.CLEARING_CENTER, {"drops": "F1"})
	_enemy("L3", "thief", Vector2(120, 86), {"group": "ambush"})
	_enemy("L4", "thief", Vector2(123, 90), {"group": "ambush"})
	_enemy("L5", "thief", Vector2(119, 92), {"group": "ambush"})
	_enemy("J1", "hopper", Vector2(120, 55))
	_enemy("J2", "hopper", Vector2(132, 42))
	_enemy("S4", "soldier", Vector2(126, 88), {"group": "ambush"})
	_enemy("S5", "soldier", Vector2(118, 96), {"group": "ambush"})


func _add_z2() -> void:
	_checkpoint("CP3", Vector3(182, 20, 92), 12)
	_checkpoint("CP4", Vector3(198, 20, 64), 25)
	_list.append({"kind": "brisa", "id": "BRISA", "pos": Vector3(174, 20.5, 92)})
	_voxels_on_path("z2", BuildCap1.PATH_RUINS, Vector3(8.0, 12.0, 4.0), 4)
	for x: int in [167, 169]:
		for z: int in [88, 90, 93, 95]:
			_voxel("z2", Vector3(x + 0.5, 20.5, z + 0.5))
	_voxel_ring("z2", Vector2(197.5, 92.5), 4.0, 6)
	for i: int in 5:
		_voxel_on_ground("z2", Vector2(146.5 + 5.0 * i, 48.5), TRENCH_CEILING)
		_voxel_on_ground("z2", Vector2(154.5 + 7.0 * i, 80.5), TRENCH_CEILING)
	_chapa("C4", Vector3(178.5, 15.5, 95.5))
	_secret_voxels("c4", Rect2i(174, 94, 6, 6), C4_CEILING, Vector2i(178, 95), 10)
	for x: float in [199.5, 200.5, 201.5]:  # top floor of the tower that U3 reaches
		for z: float in [31.5, 33.5]:
			_voxel("u3", Vector3(x, _ground(Vector2(x, z)) + 0.5, z), "crystal")
	_updraft("U1", Vector3(197.5, 12, 92.5), 30)
	_updraft("U2", Vector3(163.5, 20, 28.5), 42)
	_updraft("U3", Vector3(196.5, 20, 40.5), 36)


func _add_z2_enemies() -> void:
	_enemy("S6", "soldier", Vector2(148, 64), {"to": Vector2(160, 64)})
	_enemy("S7", "soldier", Vector2(160, 96))
	_enemy("T3", "turret", Vector2(154.5, 62.5))
	_enemy("T4", "turret", Vector2(188.5, 68.5))
	_enemy("TE1", "turret", Vector2(158, 28), {"drops": "F2"})
	_enemy("J3", "hopper", Vector2(168, 36))
	_enemy("W1", "worm", Vector2(166, 62))
	_enemy("W2", "worm", Vector2(188, 36))
	_bird("A1", Vector3(197, 28, 92), "glider_unlocked")
	_bird("A2", Vector3(170, 30, 50))
	_bird("A3", Vector3(196, 30, 60))


func _add_z3() -> void:
	# CP5 counts anywhere on the west side of the mesa, wherever the glide ends.
	var landing: AABB = _box(Vector3i(244, 26, 1), Vector3i(256, 63, LAST_INNER_Z))
	_checkpoint("CP5", Vector3(250, 26, 64), 25, landing)
	_bird("A4", Vector3(228, 40, 64), "bird_a4")
	var tops: Array[int] = [36, 40, 40]
	for i: int in BuildCap1.WIND_PILLARS.size():
		var vent: Vector3i = BuildCap1.WIND_PILLARS[i]
		_updraft("U%d" % (4 + i), Vector3(vent.x + 0.5, vent.y + 1, vent.z + 0.5), tops[i])
	for i: int in 4:
		var corner: Vector2i = BuildCap1.arena_column(BuildCap1.ARENA_UPDRAFT_R, 90.0 * i)
		_updraft("U%d" % (7 + i), Vector3(corner.x + 1, 26, corner.y + 1), 42, 2.0)
	(
		_list
		. append(
			{
				"kind": "boss_arena",
				"center": BuildCap1.ARENA_CENTER,
				"radius": BuildCap1.ARENA_RING_R,
			}
		)
	)
	_list.append({"kind": "overlook", "id": "OVERLOOK", "pos": Vector3(298, 26, 64)})
	_trigger_zone("story:bird_a4", 216, BuildCap1.ABYSS_LAST_X)
	_kill_volume(Vector3i(209, 0, 1), Vector3i(243, 6, LAST_INNER_Z))
	_kill_volume(Vector3i(244, 0, 1), Vector3i(275, 6, 22))  # under the broken bridge
	_kill_volume(Vector3i(261, 0, 49), Vector3i(290, 19, 78))  # under the arena ring
	# Invisible wall over the railing of the lookout
	var edge: AABB = _box(Vector3i(303, 27, 1), Vector3i(303, 63, LAST_INNER_Z))
	_list.append({"kind": "barrier", "id": "EAST_EDGE", "box": edge})


## The two optional detours of the south strip.
func _add_south() -> void:
	var pit: Vector2 = BuildCap1.PIT_CENTER
	_enemy("S8", "soldier", pit + Vector2(-5, 0))
	_enemy("S9", "soldier", pit + Vector2(5, 0))
	_enemy("J4", "hopper", pit + Vector2(0, 5))
	_voxel_ring("pit", pit, 7.0, 8)
	for i: int in 6:
		_voxel("pit", Vector3(99.5 + i, 20.5, 162.5), "crystal")

	var goal: Vector3i = BuildCap1.GLIDE_GOAL
	for x: int in [-2, 0, 2]:
		for z: int in [-2, 2]:
			_voxel("goal", Vector3(goal) + Vector3(x + 0.5, 1.5, z + 0.5), "crystal")
	var tops: Array[int] = [36, 40, 43]
	for i: int in BuildCap1.GLIDE_VENTS.size():
		var vent: Vector3i = BuildCap1.GLIDE_VENTS[i]
		_updraft(
			"U%d" % (11 + i), Vector3(vent.x + 0.5, vent.y + 1, vent.z + 0.5), tops[i], GLIDE_RADIUS
		)


## Radio icons. The ones of a place are there from the start; the ones with
## `event` appear when EventBus.radio says their line.
func _add_radio() -> void:
	_radio("E02", Vector2(62.5, 74.5))
	_radio("E03", Vector2(70.5, 64.5))
	_radio("E04", Vector2(86.5, 55.5))
	_radio("E07", Vector2(116.5, 64.5))
	_radio("E10", Vector2(142.5, 64.5))
	_radio("E11", Vector2(160.5, 92.5))
	_radio("E14", Vector2(201.5, 64.5))
	_radio("E15", Vector2(260.5, 64.5))
	_radio("E01", Vector2(26.5, 64.5), true)
	_radio("E05", Vector2(87.5, 39.5), true)
	_radio("E08", Vector2(121.5, 88.5), true)
	_radio("E12a", Vector2(170.5, 92.5), true, HANGAR_CEILING)
	_radio("E12b", Vector2(170.5, 92.5), true, HANGAR_CEILING)


# --- One entity ---


func _radio(
	line: String, at: Vector2, event: bool = false, from_y: int = Cfg.World.SIZE_Y - 1
) -> void:
	var pos: Vector3 = Vector3(at.x, _ground(at, from_y), at.y)
	_list.append(
		{"kind": "radio", "id": "radio_%s" % line, "line": line, "pos": pos, "event": event}
	)


## `area` is where it activates; empty means the usual radius around it.
func _checkpoint(id: String, pos: Vector3, min_voxels: int, area: AABB = AABB()) -> void:
	_list.append(
		{"kind": "checkpoint", "id": id, "pos": pos, "min_voxels": min_voxels, "area": area}
	)


func _chapa(id: String, pos: Vector3) -> void:
	_list.append({"kind": "chapa", "id": id, "pos": pos})


## Ids are v_<zone>_<n>; the zone of the hidden ones is their secret (c1..c4, u3).
func _voxel(zone: String, pos: Vector3, voxel: String = "generic") -> void:
	var number: int = _voxel_count.get(zone, 0) + 1
	_voxel_count[zone] = number
	_list.append({"kind": "voxel", "id": "v_%s_%d" % [zone, number], "pos": pos, "voxel": voxel})


## Options: `to` (second patrol point), `drops` (fragment id; makes it elite) and
## `group` (makes it dormant).
func _enemy(id: String, type: String, at: Vector2, options: Dictionary = {}) -> void:
	var drops: String = options.get("drops", "")
	var group: String = options.get("group", "")
	var elite: bool = not drops.is_empty()
	var radius: float = Cfg.Enemies.BODY_RADIUS * (Cfg.Enemies.ELITE_SIZE_SCALE if elite else 1.0)
	var pos: Vector3 = _stand(at, radius)
	var patrol: Array[Vector3] = []
	if options.has("to"):
		var to: Vector2 = options["to"]
		patrol = [pos, _stand(to, radius)]
	_append_enemy(id, type, pos, {"patrol": patrol, "drops": drops, "group": group})


func _bird(id: String, anchor: Vector3, group: String = "") -> void:
	var patrol: Array[Vector3] = []
	_append_enemy(id, "bird", anchor, {"patrol": patrol, "drops": "", "group": group})


func _append_enemy(id: String, type: String, pos: Vector3, extra: Dictionary) -> void:
	var drops: String = extra["drops"]
	var group: String = extra["group"]
	var entity: Dictionary = {
		"kind": "enemy",
		"id": id,
		"type": type,
		"elite": not drops.is_empty(),
		"pos": pos,
		"dormant": not group.is_empty(),
	}
	entity.merge(extra)
	_list.append(entity)


func _updraft(id: String, base: Vector3, top: float, radius: float = SMALL_RADIUS) -> void:
	(
		_list
		. append(
			{
				"kind": "updraft",
				"id": id,
				"base": base,
				"radius": radius,
				"height": top - base.y,
				"requires_flag": "",
			}
		)
	)


## `suffix` tells apart two triggers of the same event.
func _trigger_ball(event: String, center: Vector3, r: float, suffix: String = "") -> void:
	(
		_list
		. append(
			{
				"kind": "trigger",
				"id": (_trigger_id(event) + "_" + suffix).trim_suffix("_"),
				"center": center,
				"r": r,
				"event": event,
			}
		)
	)


func _trigger_box(event: String, a: Vector3i, b: Vector3i) -> void:
	_list.append({"kind": "trigger", "id": _trigger_id(event), "box": _box(a, b), "event": event})


## A slice of the whole world between two x.
func _trigger_zone(event: String, x0: int, x1: int) -> void:
	_trigger_box(
		event, Vector3i(x0, 0, 0), Vector3i(x1, Cfg.World.SIZE_Y - 1, Cfg.World.SIZE_Z - 1)
	)


func _kill_volume(a: Vector3i, b: Vector3i) -> void:
	_list.append({"kind": "kill_volume", "box": _box(a, b)})


static func _trigger_id(event: String) -> String:
	return "trigger_%s" % event.get_slice(":", 1)


## Box of blocks, both ends included.
static func _box(a: Vector3i, b: Vector3i) -> AABB:
	return AABB(Vector3(a), Vector3(b - a + Vector3i.ONE))


# --- Groups of voxels ---


func _voxel_on_ground(zone: String, at: Vector2, from_y: int = Cfg.World.SIZE_Y - 1) -> void:
	_voxel(zone, Vector3(at.x, _ground(at, from_y) + 0.5, at.y))


func _voxel_ring(zone: String, center: Vector2, radius: float, amount: int) -> void:
	for i: int in amount:
		var at: Vector2 = center + Vector2.from_angle(TAU * i / amount) * radius
		_voxel_on_ground(zone, at.floor() + Vector2.ONE * 0.5)


## Rows of `per_group` voxels, 1 m apart, beside a path. `groups` is the distance
## to the first row, the distance between rows and how many there are.
func _voxels_on_path(zone: String, path: Array[Vector2], groups: Vector3, per_group: int) -> void:
	for group: int in int(groups.z):
		for i: int in per_group:
			var walked: float = groups.x + groups.y * group + i
			_voxel_on_ground(zone, _point_on_path(path, walked), HANGAR_CEILING)


static func _point_on_path(path: Array[Vector2], walked: float) -> Vector2:
	var left: float = walked
	for i: int in path.size() - 1:
		var step: Vector2 = path[i + 1] - path[i]
		if left <= step.length():
			var forward: Vector2 = step.normalized()
			return path[i] + forward * left + forward.orthogonal() * -PATH_VOXEL_SIDE
		left -= step.length()
	return path[-1]


## Voxels on the free cells of a cave floor, except the one of the chapa.
func _secret_voxels(
	zone: String, floor_cells: Rect2i, from_y: int, chapa: Vector2i, amount: int
) -> void:
	var low: int = _grid.ground_at(chapa.x, chapa.y, from_y)
	var placed: int = 0
	for z: int in range(floor_cells.position.y, floor_cells.end.y):
		for x: int in range(floor_cells.position.x, floor_cells.end.x):
			var free: bool = _grid.ground_at(x, z, from_y) == low and Vector2i(x, z) != chapa
			if free and placed < amount:
				_voxel_on_ground(zone, Vector2(x + 0.5, z + 0.5), from_y)
				placed += 1


# --- Heights ---


func _ground(at: Vector2, from_y: int = Cfg.World.SIZE_Y - 1) -> int:
	return _grid.ground_at(floori(at.x), floori(at.y), from_y)


## Ground for a body of that radius: the highest column it touches.
func _stand(at: Vector2, radius: float) -> Vector3:
	var highest: int = 0
	for dx: float in [-radius, radius]:
		for dz: float in [-radius, radius]:
			highest = maxi(highest, _ground(at + Vector2(dx, dz)))
	return Vector3(at.x, highest, at.y)
