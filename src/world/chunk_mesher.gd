class_name ChunkMesher
extends RefCounted
## Builds the mesh arrays of one chunk (pure). Only faces next to air, plus floors under walls.
## Chunk-local coordinates: the MeshInstance3D sits at chunk * CHUNK.

const SURFACE_OPAQUE: int = 0
const SURFACE_EMISSIVE: int = 1

## Per face: normal, and the two in-plane axes (u x v = normal). Order: +X -X +Y -Y +Z -Z.
const NORMALS: Array[Vector3i] = [
	Vector3i(1, 0, 0),
	Vector3i(-1, 0, 0),
	Vector3i(0, 1, 0),
	Vector3i(0, -1, 0),
	Vector3i(0, 0, 1),
	Vector3i(0, 0, -1),
]
const AXES_U: Array[Vector3i] = [
	Vector3i(0, 1, 0),
	Vector3i(0, 0, 1),
	Vector3i(0, 0, 1),
	Vector3i(1, 0, 0),
	Vector3i(1, 0, 0),
	Vector3i(0, 1, 0),
]
const AXES_V: Array[Vector3i] = [
	Vector3i(0, 0, 1),
	Vector3i(0, 1, 0),
	Vector3i(1, 0, 0),
	Vector3i(0, 0, 1),
	Vector3i(0, 1, 0),
	Vector3i(1, 0, 0),
]
const FACE_TOP: int = 2
const FACE_BOTTOM: int = 3
## Corner order (fu, fv): 0=(0,0) 1=(1,0) 2=(1,1) 3=(0,1).
const CORNER_U: Array[int] = [0, 1, 1, 0]
const CORNER_V: Array[int] = [0, 0, 1, 1]

const START_FACES: int = 256
const _PAD: int = 1

## Lookup tables per (face, corner), built once. Index = face * 4 + corner.
static var _corner_pos: PackedVector3Array = PackedVector3Array()
static var _corner_uv: PackedVector2Array = PackedVector2Array()
static var _side_a: PackedInt32Array = PackedInt32Array()  ## padded-index delta
static var _side_b: PackedInt32Array = PackedInt32Array()
static var _diagonal: PackedInt32Array = PackedInt32Array()
static var _front: PackedInt32Array = PackedInt32Array()  ## per face
static var _ao_colors: PackedColorArray = PackedColorArray()
static var _normal_vectors: PackedVector3Array = PackedVector3Array()
static var _tile_top: PackedInt32Array = PackedInt32Array()  ## per block id
static var _tile_side: PackedInt32Array = PackedInt32Array()
static var _tile_bottom: PackedInt32Array = PackedInt32Array()
static var _emissive_ids: PackedByteArray = PackedByteArray()


## Returns [opaque_arrays, emissive_arrays]. Each is a mesh-arrays Array
## (Mesh.ARRAY_*), or empty when that surface has no faces.
static func build(grid: VoxelGrid, chunk: Vector3i) -> Array[Array]:
	prepare()
	var span: int = Cfg.World.CHUNK + 2 * _PAD
	var padded: PackedByteArray = _padded_blocks(grid, chunk)
	# A row can only have visible faces if it or one of the 4 rows around it has air.
	# `find` runs natively, so buried terrain is skipped without a GDScript loop.
	var plane: int = span * span
	var air_rows: PackedByteArray = PackedByteArray()
	air_rows.resize(plane)
	for py: int in span:
		for pz: int in span:
			var start: int = py * plane + pz * span
			var first_air: int = padded.find(0, start)
			air_rows[py * span + pz] = 1 if (first_air != -1 and first_air < start + span) else 0
	var result: Array[Array] = []
	result.append(_mesh_pass(padded, air_rows, false))
	# Most chunks have no block that glows: skip the second walk over them.
	var glows: bool = _has_emissive(grid.get_chunk_data(chunk))
	result.append(_mesh_pass(padded, air_rows, true) if glows else [])
	return result


## True if any block of the chunk is emissive. `find` runs natively.
static func _has_emissive(data: PackedByteArray) -> bool:
	for id: int in _emissive_ids.size():
		if _emissive_ids[id] == 1 and data.find(id) != -1:
			return true
	return false


## Mesh arrays of a cube centred on the origin, each face with the whole 0..1 UV.
static func crack_cube_arrays(size: float) -> Array:
	var positions: PackedVector3Array = PackedVector3Array()
	var normals: PackedVector3Array = PackedVector3Array()
	var uvs: PackedVector2Array = PackedVector2Array()
	var indices: PackedInt32Array = PackedInt32Array()
	for face: int in 6:
		var first: int = positions.size()
		var normal: Vector3 = Vector3(NORMALS[face])
		for corner: int in 4:
			var u: float = float(CORNER_U[corner])
			var v: float = float(CORNER_V[corner])
			var across: Vector3 = Vector3(AXES_U[face]) * (u - 0.5)
			var up: Vector3 = Vector3(AXES_V[face]) * (v - 0.5)
			positions.append((normal * 0.5 + across + up) * size)
			normals.append(normal)
			uvs.append(Vector2(u, v))
		# Clockwise seen from outside, which is Godot's front face.
		for offset: int in [0, 2, 1, 0, 3, 2]:
			indices.append(first + offset)
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = positions
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = indices
	return arrays


## One surface of the chunk: the blocks whose emissive flag equals `emissive`.
## Everything is inlined with local arrays because this is the hot loop.
static func _mesh_pass(padded: PackedByteArray, air_rows: PackedByteArray, emissive: bool) -> Array:
	var size: int = Cfg.World.CHUNK
	var span: int = size + 2 * _PAD
	var plane: int = span * span
	var corner_pos: PackedVector3Array = _corner_pos
	var corner_uv: PackedVector2Array = _corner_uv
	var side_a: PackedInt32Array = _side_a
	var side_b: PackedInt32Array = _side_b
	var diagonal: PackedInt32Array = _diagonal
	var front: PackedInt32Array = _front
	var ao_colors: PackedColorArray = _ao_colors
	var normal_vectors: PackedVector3Array = _normal_vectors
	var tile_top: PackedInt32Array = _tile_top
	var tile_side: PackedInt32Array = _tile_side
	var tile_bottom: PackedInt32Array = _tile_bottom
	var emissive_ids: PackedByteArray = _emissive_ids
	var want: int = 1 if emissive else 0
	var positions: PackedVector3Array = PackedVector3Array()
	var normals: PackedVector3Array = PackedVector3Array()
	var uvs: PackedVector2Array = PackedVector2Array()
	var colors: PackedColorArray = PackedColorArray()
	var indices: PackedInt32Array = PackedInt32Array()
	var capacity: int = 0
	var faces: int = 0
	var atlas_columns: float = float(Cfg.Atlas.COLUMNS)
	var atlas_rows: float = float(Cfg.Atlas.ROWS)
	for y: int in size:
		for z: int in size:
			var air_at: int = (y + _PAD) * span + z + _PAD
			if (
				(
					air_rows[air_at]
					+ air_rows[air_at - 1]
					+ air_rows[air_at + 1]
					+ air_rows[air_at - span]
					+ air_rows[air_at + span]
					+ air_rows[air_at + span - 1]
					+ air_rows[air_at + span + 1]
				)
				== 0
			):
				continue
			var base: int = (y + _PAD) * plane + (z + _PAD) * span + _PAD
			for x: int in size:
				var index: int = base + x
				var id: int = padded[index]
				if id == Types.BlockId.AIR or emissive_ids[id] != want:
					continue
				if (
					padded[index + 1] != 0
					and padded[index - 1] != 0
					and padded[index + plane] != 0
					and padded[index - plane] != 0
					and padded[index + span] != 0
					and padded[index - span] != 0
					and not _is_wall_base(padded, index, plane, span)
				):
					continue
				var local: Vector3 = Vector3(x, y, z)
				for face: int in 6:
					if (
						padded[index + front[face]] != 0
						and not (face == FACE_TOP and _is_wall_base(padded, index, plane, span))
					):
						continue
					if faces == capacity:
						capacity = maxi(START_FACES, capacity * 2)
						positions.resize(capacity * 4)
						normals.resize(capacity * 4)
						uvs.resize(capacity * 4)
						colors.resize(capacity * 4)
						indices.resize(capacity * 6)
					var tile: int = tile_side[id]
					if face == FACE_TOP:
						tile = tile_top[id]
					elif face == FACE_BOTTOM:
						tile = tile_bottom[id]
					var tile_origin: Vector2 = Vector2(
						float(tile % Cfg.Atlas.COLUMNS) / atlas_columns,
						float(tile / Cfg.Atlas.COLUMNS) / atlas_rows
					)
					var normal: Vector3 = normal_vectors[face]
					var vertex: int = faces * 4
					var level_0: int = 0
					var level_1: int = 0
					var level_2: int = 0
					var level_3: int = 0
					var at: int = face * 4
					for corner: int in 4:
						var near_a: int = 1 if padded[index + side_a[at]] != 0 else 0
						var near_b: int = 1 if padded[index + side_b[at]] != 0 else 0
						var level: int = 3
						if near_a == 0 or near_b == 0:
							level = (
								near_a + near_b + (1 if padded[index + diagonal[at]] != 0 else 0)
							)
						if corner == 0:
							level_0 = level
						elif corner == 1:
							level_1 = level
						elif corner == 2:
							level_2 = level
						else:
							level_3 = level
						positions[vertex] = local + corner_pos[at]
						normals[vertex] = normal
						colors[vertex] = ao_colors[level]
						uvs[vertex] = tile_origin + corner_uv[at]
						vertex += 1
						at += 1
					var first: int = faces * 4
					var slot: int = faces * 6
					if level_0 + level_2 > level_1 + level_3:
						indices[slot] = first + 1
						indices[slot + 1] = first
						indices[slot + 2] = first + 3
						indices[slot + 3] = first + 1
						indices[slot + 4] = first + 3
						indices[slot + 5] = first + 2
					else:
						indices[slot] = first
						indices[slot + 1] = first + 2
						indices[slot + 2] = first + 1
						indices[slot + 3] = first
						indices[slot + 4] = first + 3
						indices[slot + 5] = first + 2
					faces += 1
	if faces == 0:
		return []
	positions.resize(faces * 4)
	normals.resize(faces * 4)
	uvs.resize(faces * 4)
	colors.resize(faces * 4)
	indices.resize(faces * 6)
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = positions
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_INDEX] = indices
	return arrays


## True if the block above is a wall: solid, with air beside it. The top face
## under it is kept, or the camera cutaway would look into a hole in the floor.
static func _is_wall_base(padded: PackedByteArray, index: int, plane: int, span: int) -> bool:
	var above: int = index + plane
	return (
		padded[above] != 0
		and (
			padded[above + 1] == 0
			or padded[above - 1] == 0
			or padded[above + span] == 0
			or padded[above - span] == 0
		)
	)


## Number of quads in a mesh-arrays Array made by build().
static func face_count(arrays: Array) -> int:
	if arrays.is_empty():
		return 0
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	return indices.size() / 6


## Padded copy of the chunk: size+2 on each axis. The border holds 1 where the
## neighbor block is solid (or outside the world) and 0 where it is air.
static func _padded_blocks(grid: VoxelGrid, chunk: Vector3i) -> PackedByteArray:
	var size: int = Cfg.World.CHUNK
	# The 3x3x3 chunks around this one, read once. Missing chunks are empty arrays.
	var around: Array[PackedByteArray] = []
	var outside: Array[bool] = []
	for dx: int in range(-1, 2):
		for dy: int in range(-1, 2):
			for dz: int in range(-1, 2):
				var neighbor: Vector3i = chunk + Vector3i(dx, dy, dz)
				outside.append(not VoxelGrid.chunk_in_world(neighbor))
				around.append(grid.get_chunk_data(neighbor))
	var solid_row: PackedByteArray = PackedByteArray()
	solid_row.resize(size)
	solid_row.fill(1)
	var air_row: PackedByteArray = PackedByteArray()
	air_row.resize(size)
	var out: PackedByteArray = PackedByteArray()
	for y: int in range(-_PAD, size + _PAD):
		var cy: int = _chunk_step(y, size)
		var ly: int = posmod(y, size)
		for z: int in range(-_PAD, size + _PAD):
			var cz: int = _chunk_step(z, size)
			var lz: int = posmod(z, size)
			var row_start: int = (ly * size + lz) * size
			out.append(_border_cell(around, outside, -1, cy, cz, row_start + size - 1))
			var middle: int = _neighbor_index(0, cy, cz)
			if outside[middle]:
				out.append_array(solid_row)
			elif around[middle].is_empty():
				out.append_array(air_row)
			else:
				out.append_array(around[middle].slice(row_start, row_start + size))
			out.append(_border_cell(around, outside, 1, cy, cz, row_start))
	return out


static func _chunk_step(coord: int, size: int) -> int:
	if coord < 0:
		return -1
	return 1 if coord >= size else 0


static func _neighbor_index(dx: int, dy: int, dz: int) -> int:
	return (dx + 1) * 9 + (dy + 1) * 3 + (dz + 1)


static func _border_cell(
	around: Array[PackedByteArray], outside: Array[bool], dx: int, dy: int, dz: int, index: int
) -> int:
	var which: int = _neighbor_index(dx, dy, dz)
	if outside[which]:
		return 1
	var data: PackedByteArray = around[which]
	if data.is_empty():
		return 0
	return 1 if data[index] != 0 else 0


## Builds the lookup tables. Call once before using build() from several threads.
static func prepare() -> void:
	if not _corner_pos.is_empty():
		return
	var span: int = Cfg.World.CHUNK + 2 * _PAD
	var step: Array[int] = [1, span * span, span]  ## padded-index step along x, y, z
	for id: int in Cfg.Blocks.COUNT:
		var def: BlockDefs.Def = BlockDefs.get_def(id)
		_tile_top.append(def.tile_top)
		_tile_side.append(def.tile_side)
		_tile_bottom.append(def.tile_bottom)
		_emissive_ids.append(1 if def.emissive else 0)
	for level: float in Cfg.Mesher.AO_LEVELS:
		_ao_colors.append(Color(level, level, level, 1.0))
	for face: int in 6:
		var normal: Vector3i = NORMALS[face]
		var axis_u: Vector3i = AXES_U[face]
		var axis_v: Vector3i = AXES_V[face]
		var offset_u: int = axis_u.x * step[0] + axis_u.y * step[1] + axis_u.z * step[2]
		var offset_v: int = axis_v.x * step[0] + axis_v.y * step[1] + axis_v.z * step[2]
		var offset_n: int = normal.x * step[0] + normal.y * step[1] + normal.z * step[2]
		_front.append(offset_n)
		_normal_vectors.append(Vector3(normal))
		var plane_origin: Vector3 = Vector3.ZERO
		if normal.x + normal.y + normal.z > 0:
			plane_origin = Vector3(normal)
		for corner: int in 4:
			var su: int = 1 if CORNER_U[corner] == 1 else -1
			var sv: int = 1 if CORNER_V[corner] == 1 else -1
			_side_a.append(offset_n + su * offset_u)
			_side_b.append(offset_n + sv * offset_v)
			_diagonal.append(offset_n + su * offset_u + sv * offset_v)
			var position: Vector3 = (
				plane_origin
				+ Vector3(axis_u) * float(CORNER_U[corner])
				+ Vector3(axis_v) * float(CORNER_V[corner])
			)
			_corner_pos.append(position)
			_corner_uv.append(_uv_in_tile(face, position))


## Corner uv inside a tile (as a fraction of the whole atlas). `frac` is the
## corner inside its block (0 or 1 per axis). Side faces keep world "up" as
## texture up.
static func _uv_in_tile(face: int, frac: Vector3) -> Vector2:
	var fx: float
	var fy: float
	match face:
		0:
			fx = 1.0 - frac.z
			fy = 1.0 - frac.y
		1:
			fx = frac.z
			fy = 1.0 - frac.y
		4:
			fx = frac.x
			fy = 1.0 - frac.y
		5:
			fx = 1.0 - frac.x
			fy = 1.0 - frac.y
		_:
			fx = frac.x
			fy = frac.z
	var inset: float = Cfg.Atlas.UV_INSET
	return Vector2(
		(inset + fx * (1.0 - 2.0 * inset)) / float(Cfg.Atlas.COLUMNS),
		(inset + fy * (1.0 - 2.0 * inset)) / float(Cfg.Atlas.ROWS)
	)
