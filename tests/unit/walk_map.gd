class_name WalkMap
extends RefCounted
## Where the sphere can go on foot over a grid, without jumping: up one block with
## two blocks of air above it, or down any height. Cells are the block of air
## right over the ground.

const SIDES: Array[Vector2i] = [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP]

var _grid: VoxelGrid
var _low: Vector2i
var _high: Vector2i
## Per column: heights to stand on, from low to high.
var _levels: Dictionary[Vector2i, PackedInt32Array] = {}


## Columns from `low` to `high` (x, z), both included.
func _init(grid: VoxelGrid, low: Vector2i, high: Vector2i) -> void:
	_grid = grid
	_low = low
	_high = high
	for z: int in range(low.y, high.y + 1):
		for x: int in range(low.x, high.x + 1):
			_levels[Vector2i(x, z)] = _column_levels(x, z)


func cells() -> Array[Vector3i]:
	var all: Array[Vector3i] = []
	for column: Vector2i in _levels:
		for y: int in _levels[column]:
			all.append(Vector3i(column.x, y, column.y))
	return all


## Everything reachable from `start`.
func reachable_from(start: Vector3i) -> Dictionary[Vector3i, bool]:
	var seen: Dictionary[Vector3i, bool] = {start: true}
	var queue: Array[Vector3i] = [start]
	while not queue.is_empty():
		var cell: Vector3i = queue.pop_back()
		for next: Vector3i in _next(cell):
			if not seen.has(next):
				seen[next] = true
				queue.append(next)
	return seen


## Every cell that has a way to `goal`.
func leading_to(goal: Vector3i) -> Dictionary[Vector3i, bool]:
	var sources: Dictionary[Vector3i, Array] = {}
	for cell: Vector3i in cells():
		for next: Vector3i in _next(cell):
			if not sources.has(next):
				sources[next] = []
			sources[next].append(cell)
	var seen: Dictionary[Vector3i, bool] = {goal: true}
	var queue: Array[Vector3i] = [goal]
	while not queue.is_empty():
		var after: Vector3i = queue.pop_back()
		var before: Array = sources.get(after, [])
		for cell: Vector3i in before:
			if not seen.has(cell):
				seen[cell] = true
				queue.append(cell)
	return seen


func _next(cell: Vector3i) -> Array[Vector3i]:
	var result: Array[Vector3i] = []
	for side: Vector2i in SIDES:
		var column: Vector2i = Vector2i(cell.x, cell.z) + side
		if not _levels.has(column):
			continue
		var ahead: Vector3i = Vector3i(column.x, cell.y, column.y)
		if _grid.is_solid(ahead):
			var up: Vector3i = ahead + Vector3i.UP
			if _levels[column].has(up.y) and not _grid.is_solid(cell + Vector3i.UP * 2):
				result.append(up)
		elif not _grid.is_solid(ahead + Vector3i.UP):
			var landing: int = -1
			for y: int in _levels[column]:
				if y <= cell.y:
					landing = y
			if landing >= 0:
				result.append(Vector3i(column.x, landing, column.y))
	return result


func _column_levels(x: int, z: int) -> PackedInt32Array:
	var levels: PackedInt32Array = PackedInt32Array()
	var below: bool = true
	for y: int in range(1, 50):
		var solid: bool = _grid.get_block(Vector3i(x, y, z)) != Types.BlockId.AIR
		if not solid and below and _grid.get_block(Vector3i(x, y + 1, z)) == Types.BlockId.AIR:
			levels.append(y)
		below = solid
	return levels
