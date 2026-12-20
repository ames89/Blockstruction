class_name SaveData
extends RefCounted
## Serializable snapshot of a run (pure).

const VERSION: int = 1

var version: int = VERSION
var checkpoint: String = ""
var bag: Dictionary = {"generic": 0, "crystal": 0, "brisa": 0, "relic": 0}
var flags: Dictionary = {}
var collected_pickups: Array[String] = []
var dead_enemies: Array[String] = []
var changed_blocks: Array = []  ## each item: [x, y, z, id]
var revealed_cells: Array = []
var huella: int = 0
var time: float = 0.0


func to_dict() -> Dictionary:
	return {
		"version": version,
		"checkpoint": checkpoint,
		"bag": bag.duplicate(true),
		"flags": flags.duplicate(true),
		"collected_pickups": collected_pickups.duplicate(),
		"dead_enemies": dead_enemies.duplicate(),
		"changed_blocks": changed_blocks.duplicate(true),
		"revealed_cells": revealed_cells.duplicate(true),
		"huella": huella,
		"time": time,
	}


## Returns null when the version does not match.
static func from_dict(data: Dictionary) -> SaveData:
	var raw_version: Variant = data.get("version", -1)
	if _read_int(raw_version, -1) != VERSION:
		return null
	var save: SaveData = SaveData.new()
	save.version = VERSION
	save.checkpoint = str(data.get("checkpoint", ""))
	var raw_bag: Variant = data.get("bag", {})
	if raw_bag is Dictionary:
		var bag_dict: Dictionary = raw_bag
		save.bag = bag_dict.duplicate(true)
	var raw_flags: Variant = data.get("flags", {})
	if raw_flags is Dictionary:
		var flags_dict: Dictionary = raw_flags
		save.flags = flags_dict.duplicate(true)
	var raw_pickups: Variant = data.get("collected_pickups", [])
	if raw_pickups is Array:
		var pickups_arr: Array = raw_pickups
		for item: Variant in pickups_arr:
			save.collected_pickups.append(str(item))
	var raw_enemies: Variant = data.get("dead_enemies", [])
	if raw_enemies is Array:
		var enemies_arr: Array = raw_enemies
		for item: Variant in enemies_arr:
			save.dead_enemies.append(str(item))
	var raw_blocks: Variant = data.get("changed_blocks", [])
	if raw_blocks is Array:
		var blocks_arr: Array = raw_blocks
		save.changed_blocks = _read_int_rows(blocks_arr)
	var raw_cells: Variant = data.get("revealed_cells", [])
	if raw_cells is Array:
		var cells_arr: Array = raw_cells
		save.revealed_cells = _read_int_rows(cells_arr)
	save.huella = _read_int(data.get("huella", 0), 0)
	save.time = _read_float(data.get("time", 0.0), 0.0)
	return save


## JSON turns every number into a float; blocks and cells are rows of ints.
static func _read_int_rows(rows: Array) -> Array:
	var result: Array = []
	for row: Variant in rows:
		if not (row is Array):
			continue
		var values: Array = row
		var ints: Array = []
		for value: Variant in values:
			ints.append(_read_int(value, 0))
		result.append(ints)
	return result


static func _read_int(value: Variant, fallback: int) -> int:
	if value is int:
		var iv: int = value
		return iv
	if value is float:
		var fv: float = value
		return int(fv)
	return fallback


static func _read_float(value: Variant, fallback: float) -> float:
	if value is float:
		var fv: float = value
		return fv
	if value is int:
		var iv: int = value
		return float(iv)
	return fallback
