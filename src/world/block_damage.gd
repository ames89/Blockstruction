class_name BlockDamage
extends RefCounted
## Accumulated damage per block (pure). Damage resets after
## Cfg.Blocks.BLOCK_DAMAGE_RESET seconds without hits.

enum Tool { STAFF, POUND }
enum Result { NOTHING = 0, DAMAGED = 1, BROKEN = 2 }

var _grid: VoxelGrid
## Position -> {hits: int, last: float}
var _entries: Dictionary[Vector3i, Dictionary] = {}


func _init(grid: VoxelGrid) -> void:
	_grid = grid


## Registers one hit at time `now` (seconds). Does not touch the grid: when the
## result is BROKEN the caller removes the block.
func hit(p: Vector3i, tool: Tool, now: float) -> int:
	var def: BlockDefs.Def = BlockDefs.get_def(_grid.get_block(p))
	var needed: int = def.staff_hits if tool == Tool.STAFF else def.pound_hits
	if not def.solid or needed == Cfg.Blocks.UNBREAKABLE:
		return Result.NOTHING
	var hits: int = _current_hits(p, now) + 1
	if hits >= needed:
		_entries.erase(p)
		return Result.BROKEN
	_entries[p] = {"hits": hits, "last": now}
	return Result.DAMAGED


## Crack level to draw: 0 (none) to Cfg.Atlas.CRACK_LEVELS.
func crack_level(p: Vector3i, now: float) -> int:
	var hits: int = _current_hits(p, now)
	if hits == 0:
		return 0
	var def: BlockDefs.Def = BlockDefs.get_def(_grid.get_block(p))
	var needed: int = maxi(def.staff_hits, def.pound_hits)
	return clampi(
		ceili(float(hits * Cfg.Atlas.CRACK_LEVELS) / float(needed)), 1, Cfg.Atlas.CRACK_LEVELS
	)


func damaged_count(now: float) -> int:
	var count: int = 0
	for p: Vector3i in _entries:
		if _current_hits(p, now) > 0:
			count += 1
	return count


func _current_hits(p: Vector3i, now: float) -> int:
	if not _entries.has(p):
		return 0
	var entry: Dictionary = _entries[p]
	var last: float = entry["last"]
	if now - last >= Cfg.Blocks.BLOCK_DAMAGE_RESET:
		_entries.erase(p)
		return 0
	var hits: int = entry["hits"]
	return hits
