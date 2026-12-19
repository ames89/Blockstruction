class_name VoxelRaycast
extends RefCounted
## Amanatides-Woo grid traversal (pure).


## First solid block along the ray, or {} if none within `max_dist`.
## Result: {hit: true, block: int, pos: Vector3i, normal: Vector3i, dist: float}.
## `normal` is the face that was entered (zero if the ray starts inside a block).
## `dir` need not be normalized; `dist` is in meters.
static func cast(grid: VoxelGrid, origin: Vector3, dir: Vector3, max_dist: float) -> Dictionary:
	if dir.is_zero_approx():
		return {}
	var d: Vector3 = dir.normalized()
	var cell: Vector3i = Vector3i(floori(origin.x), floori(origin.y), floori(origin.z))
	var step: Vector3i = Vector3i(int(signf(d.x)), int(signf(d.y)), int(signf(d.z)))
	var t_max: Vector3 = Vector3(
		_first_t(origin.x, d.x, cell.x),
		_first_t(origin.y, d.y, cell.y),
		_first_t(origin.z, d.z, cell.z)
	)
	var t_delta: Vector3 = Vector3(_delta_t(d.x), _delta_t(d.y), _delta_t(d.z))
	var normal: Vector3i = Vector3i.ZERO
	var t: float = 0.0
	while t <= max_dist:
		if VoxelGrid.in_bounds(cell):
			var block: int = grid.get_block(cell)
			if block != Types.BlockId.AIR:
				return {"hit": true, "block": block, "pos": cell, "normal": normal, "dist": t}
		if t_max.x <= t_max.y and t_max.x <= t_max.z:
			t = t_max.x
			t_max.x += t_delta.x
			cell.x += step.x
			normal = Vector3i(-step.x, 0, 0)
		elif t_max.y <= t_max.z:
			t = t_max.y
			t_max.y += t_delta.y
			cell.y += step.y
			normal = Vector3i(0, -step.y, 0)
		else:
			t = t_max.z
			t_max.z += t_delta.z
			cell.z += step.z
			normal = Vector3i(0, 0, -step.z)
	return {}


static func _first_t(origin: float, dir: float, cell: int) -> float:
	if is_zero_approx(dir):
		return INF
	var boundary: float = float(cell + 1) if dir > 0.0 else float(cell)
	return (boundary - origin) / dir


static func _delta_t(dir: float) -> float:
	if is_zero_approx(dir):
		return INF
	return absf(1.0 / dir)
