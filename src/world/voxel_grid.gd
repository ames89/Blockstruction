class_name VoxelGrid
extends RefCounted
## Block grid stored in 16³ chunks (pure). Outside the world counts as solid.
## Only chunks with at least one block exist.

const FILE_MAGIC: int = 0x42534B56  ## "VKSB"
const FILE_VERSION: int = 1

var _chunks: Dictionary[Vector3i, PackedByteArray] = {}
var _counts: Dictionary[Vector3i, int] = {}
var _dirty: Dictionary[Vector3i, bool] = {}


static func chunk_of(p: Vector3i) -> Vector3i:
	return Vector3i(
		floori(float(p.x) / Cfg.World.CHUNK),
		floori(float(p.y) / Cfg.World.CHUNK),
		floori(float(p.z) / Cfg.World.CHUNK)
	)


## Index of a world position inside its chunk array.
static func local_index(p: Vector3i) -> int:
	var c: int = Cfg.World.CHUNK
	return ((posmod(p.y, c) * c) + posmod(p.z, c)) * c + posmod(p.x, c)


static func in_bounds(p: Vector3i) -> bool:
	return (
		p.x >= 0
		and p.y >= 0
		and p.z >= 0
		and p.x < Cfg.World.SIZE_X
		and p.y < Cfg.World.SIZE_Y
		and p.z < Cfg.World.SIZE_Z
	)


## Block id at `p`. Air outside the world (use is_solid for collisions).
func get_block(p: Vector3i) -> int:
	if not in_bounds(p):
		return Types.BlockId.AIR
	var data: PackedByteArray = _chunks.get(chunk_of(p), PackedByteArray())
	if data.is_empty():
		return Types.BlockId.AIR
	return data[local_index(p)]


## Places block `id` at `p`. Marks the chunk, and neighbors if `p` is on an edge.
func set_block(p: Vector3i, id: int) -> void:
	if not in_bounds(p):
		return
	var chunk: Vector3i = chunk_of(p)
	var data: PackedByteArray = _chunks.get(chunk, PackedByteArray())
	if data.is_empty():
		if id == Types.BlockId.AIR:
			return
		data.resize(Cfg.World.CHUNK * Cfg.World.CHUNK * Cfg.World.CHUNK)
		_chunks[chunk] = data
		_counts[chunk] = 0
	var index: int = local_index(p)
	var old: int = data[index]
	if old == id:
		return
	data[index] = id
	_chunks[chunk] = data
	_counts[chunk] += (1 if id != Types.BlockId.AIR else 0) - (1 if old != Types.BlockId.AIR else 0)
	if _counts[chunk] == 0:
		_chunks.erase(chunk)
		_counts.erase(chunk)
	_mark_dirty(p, chunk)


func is_solid(p: Vector3i) -> bool:
	if not in_bounds(p):
		return true
	return get_block(p) != Types.BlockId.AIR


## Fills the box [from, to] (both ends included) with block `id`.
func fill_box(from: Vector3i, to: Vector3i, id: int) -> void:
	for y: int in range(from.y, to.y + 1):
		for z: int in range(from.z, to.z + 1):
			for x: int in range(from.x, to.x + 1):
				set_block(Vector3i(x, y, z), id)


## Raw bytes of a chunk (index = local_index). Empty if the chunk has no blocks.
func get_chunk_data(chunk: Vector3i) -> PackedByteArray:
	return _chunks.get(chunk, PackedByteArray())


func has_chunk(chunk: Vector3i) -> bool:
	return _chunks.has(chunk)


## Coordinates of every chunk that has blocks.
func chunk_coords() -> Array[Vector3i]:
	var result: Array[Vector3i] = []
	result.assign(_chunks.keys())
	return result


func dirty_chunks() -> Array[Vector3i]:
	var result: Array[Vector3i] = []
	result.assign(_dirty.keys())
	return result


func clear_dirty() -> void:
	_dirty.clear()


func clear_dirty_chunk(chunk: Vector3i) -> void:
	_dirty.erase(chunk)


func mark_all_dirty() -> void:
	for chunk: Vector3i in _chunks:
		_dirty[chunk] = true


func equals(other: VoxelGrid) -> bool:
	if _chunks.size() != other._chunks.size():
		return false
	for chunk: Vector3i in _chunks:
		if _chunks[chunk] != other.get_chunk_data(chunk):
			return false
	return true


func save_to(path: String) -> Error:
	var file: FileAccess = FileAccess.open_compressed(
		path, FileAccess.WRITE, FileAccess.COMPRESSION_ZSTD
	)
	if file == null:
		return FileAccess.get_open_error()
	file.store_32(FILE_MAGIC)
	file.store_32(FILE_VERSION)
	file.store_32(_chunks.size())
	for chunk: Vector3i in _chunks:
		file.store_32(chunk.x)
		file.store_32(chunk.y)
		file.store_32(chunk.z)
		file.store_buffer(_chunks[chunk])
	file.close()
	return OK


## Replaces the contents with the file at `path`. Marks every chunk dirty.
func load_from(path: String) -> Error:
	var file: FileAccess = FileAccess.open_compressed(
		path, FileAccess.READ, FileAccess.COMPRESSION_ZSTD
	)
	if file == null:
		return FileAccess.get_open_error()
	if file.get_32() != FILE_MAGIC or file.get_32() != FILE_VERSION:
		return ERR_FILE_UNRECOGNIZED
	_chunks.clear()
	_counts.clear()
	_dirty.clear()
	var chunk_bytes: int = Cfg.World.CHUNK * Cfg.World.CHUNK * Cfg.World.CHUNK
	var amount: int = file.get_32()
	for _i: int in amount:
		var chunk: Vector3i = Vector3i(_signed_32(file), _signed_32(file), _signed_32(file))
		var data: PackedByteArray = file.get_buffer(chunk_bytes)
		var count: int = 0
		for value: int in data:
			if value != Types.BlockId.AIR:
				count += 1
		_chunks[chunk] = data
		_counts[chunk] = count
		_dirty[chunk] = true
	return OK


func _signed_32(file: FileAccess) -> int:
	var value: int = file.get_32()
	return value - (1 << 32) if value >= (1 << 31) else value


func _mark_dirty(p: Vector3i, chunk: Vector3i) -> void:
	var c: int = Cfg.World.CHUNK
	var local: Vector3i = Vector3i(posmod(p.x, c), posmod(p.y, c), posmod(p.z, c))
	var steps_x: Array[int] = _edge_steps(local.x)
	var steps_y: Array[int] = _edge_steps(local.y)
	var steps_z: Array[int] = _edge_steps(local.z)
	for dx: int in steps_x:
		for dy: int in steps_y:
			for dz: int in steps_z:
				var neighbor: Vector3i = chunk + Vector3i(dx, dy, dz)
				if chunk_in_world(neighbor):
					_dirty[neighbor] = true


## Chunk offsets that a block at `local` can affect along one axis.
func _edge_steps(local: int) -> Array[int]:
	var steps: Array[int] = [0]
	if local == 0:
		steps.append(-1)
	elif local == Cfg.World.CHUNK - 1:
		steps.append(1)
	return steps


static func chunk_in_world(chunk: Vector3i) -> bool:
	var c: int = Cfg.World.CHUNK
	return (
		chunk.x >= 0
		and chunk.y >= 0
		and chunk.z >= 0
		and chunk.x < Cfg.World.SIZE_X / c
		and chunk.y < Cfg.World.SIZE_Y / c
		and chunk.z < Cfg.World.SIZE_Z / c
	)
