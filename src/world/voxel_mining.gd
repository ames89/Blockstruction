class_name VoxelMining
extends RefCounted
## Pure mining rules: pound footprint and seeded block drops.


static func pound_layer(center: Vector3i) -> Array[Vector3i]:
	var cells: Array[Vector3i] = []
	for x_offset: int in range(-1, 2):
		for z_offset: int in range(-1, 2):
			cells.append(center + Vector3i(x_offset, 0, z_offset))
	return cells


static func drop_count(block: int, rng: Rng) -> int:
	if block < 0 or block >= Cfg.Blocks.COUNT:
		return 0
	var minimum: int = Cfg.Blocks.DROP_MIN[block]
	var maximum: int = Cfg.Blocks.DROP_MAX[block]
	if minimum <= 0 or maximum < minimum:
		return 0
	return rng.range_int(minimum, maximum)
