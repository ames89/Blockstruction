class_name ChunkCollider
extends RefCounted
## Greedy merge of solid blocks into boxes, per chunk (pure).
## Boxes grow along X first, then Z, then Y. Chunk-local coordinates.
## The loops are written out by hand: this runs for every rebuilt chunk.


static func build(grid: VoxelGrid, chunk: Vector3i) -> Array[AABB]:
	var boxes: Array[AABB] = []
	var work: PackedByteArray = grid.get_chunk_data(chunk).duplicate()
	if work.is_empty():
		return boxes
	var size: int = Cfg.World.CHUNK
	var layer: int = size * size
	for y: int in size:
		for z: int in size:
			var row: int = y * layer + z * size
			var x: int = 0
			while x < size:
				var start: int = row + x
				if work[start] == Types.BlockId.AIR:
					x += 1
					continue
				var length_x: int = 1
				while x + length_x < size and work[start + length_x] != Types.BlockId.AIR:
					length_x += 1
				var length_z: int = 1
				while z + length_z < size and _run_free(work, start + length_z * size, length_x):
					length_z += 1
				var length_y: int = 1
				while (
					y + length_y < size
					and _slab_free(work, start + length_y * layer, length_x, length_z, size)
				):
					length_y += 1
				for dy: int in length_y:
					for dz: int in length_z:
						var cell: int = start + dy * layer + dz * size
						for dx: int in length_x:
							work[cell + dx] = Types.BlockId.AIR
				boxes.append(AABB(Vector3(x, y, z), Vector3(length_x, length_y, length_z)))
				x += length_x
	return boxes


static func _run_free(work: PackedByteArray, start: int, length: int) -> bool:
	for i: int in length:
		if work[start + i] == Types.BlockId.AIR:
			return false
	return true


static func _slab_free(
	work: PackedByteArray, start: int, length_x: int, length_z: int, size: int
) -> bool:
	for dz: int in length_z:
		if not _run_free(work, start + dz * size, length_x):
			return false
	return true
