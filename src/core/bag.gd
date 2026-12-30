class_name VoxelBag
extends RefCounted
## Player voxel inventory (pure). Generic and Brisa share one limit, which shrinks
## by one per Relicario held. Crystal has its own.

var generic: int = Cfg.Bag.START_GENERIC
var crystal: int = 0
var brisa: int = 0
var relic: int = 0


## Non-relic voxels currently carried.
func total() -> int:
	return generic + crystal + brisa


## Most voxels of `kind` the bag can hold now.
func capacity(kind: int) -> int:
	match kind:
		Types.VoxelKind.CRYSTAL:
			return Cfg.Bag.CRYSTAL_CAPACITY
		Types.VoxelKind.RELIC:
			return Cfg.Bag.CAPACITY
	return maxi(0, Cfg.Bag.CAPACITY - relic)


## How many more voxels of `kind` fit.
func room(kind: int) -> int:
	var used: int = get_count(kind)
	if kind == Types.VoxelKind.GENERIC or kind == Types.VoxelKind.BRISA:
		used = generic + brisa
	return maxi(0, capacity(kind) - used)


func get_count(kind: int) -> int:
	match kind:
		Types.VoxelKind.GENERIC:
			return generic
		Types.VoxelKind.CRYSTAL:
			return crystal
		Types.VoxelKind.BRISA:
			return brisa
		Types.VoxelKind.RELIC:
			return relic
	return 0


## Adds up to `n` voxels clamped to the room for `kind`; returns how many fit.
## Relicario voxels always get in: they push out generic, then Brisa, never crystal.
func add(kind: int, n: int) -> int:
	var added: int = clampi(n, 0, room(kind))
	_set_count(kind, get_count(kind) + added)
	if kind == Types.VoxelKind.RELIC:
		var over: int = maxi(0, generic + brisa - capacity(Types.VoxelKind.GENERIC))
		var from_generic: int = mini(over, generic)
		generic -= from_generic
		brisa -= over - from_generic
	return added


## Removes up to `n` voxels following Cfg.Bag.LOSE_ORDER. Never removes Relicario.
## Returns a Dictionary mapping VoxelKind -> count removed.
func remove(n: int) -> Dictionary:
	var removed: Dictionary = {}
	var remaining: int = maxi(0, n)
	for kind: Types.VoxelKind in Cfg.Bag.LOSE_ORDER:
		if remaining <= 0:
			break
		var have: int = get_count(kind)
		var take: int = mini(have, remaining)
		if take > 0:
			_set_count(kind, have - take)
			removed[kind] = take
			remaining -= take
	return removed


## Spends `n` voxels of a specific non-relic kind. Returns false if insufficient.
func spend(n: int, kind: int) -> bool:
	if n < 0 or kind == Types.VoxelKind.RELIC:
		return false
	var have: int = get_count(kind)
	if have < n:
		return false
	_set_count(kind, have - n)
	return true


func reset() -> void:
	generic = Cfg.Bag.START_GENERIC
	crystal = 0
	brisa = 0
	relic = 0


func snapshot() -> Dictionary:
	return {
		"generic": generic,
		"crystal": crystal,
		"brisa": brisa,
		"relic": relic,
	}


func restore(data: Dictionary) -> void:
	generic = _read_non_neg_int(data.get("generic", 0))
	crystal = _read_non_neg_int(data.get("crystal", 0))
	brisa = _read_non_neg_int(data.get("brisa", 0))
	relic = _read_non_neg_int(data.get("relic", 0))


func _read_non_neg_int(value: Variant) -> int:
	if value is int:
		var iv: int = value
		return maxi(0, iv)
	if value is float:
		var fv: float = value
		return maxi(0, int(fv))
	return 0


func _set_count(kind: int, value: int) -> void:
	match kind:
		Types.VoxelKind.GENERIC:
			generic = value
		Types.VoxelKind.CRYSTAL:
			crystal = value
		Types.VoxelKind.BRISA:
			brisa = value
		Types.VoxelKind.RELIC:
			relic = value
