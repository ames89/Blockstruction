class_name BlockDefs
extends RefCounted
## The block table (pure). Values come from Cfg.Blocks; ids from Types.BlockId.


class Def:
	var id: int = 0
	var name: String = ""
	var solid: bool = false
	var staff_hits: int = -1  ## -1 = unbreakable
	var pound_hits: int = -1  ## -1 = unbreakable
	var drop_kind: Types.VoxelKind = Types.VoxelKind.GENERIC
	var drop_min: int = 0
	var drop_max: int = 0
	var tile_top: int = 0
	var tile_side: int = 0
	var tile_bottom: int = 0
	var emissive: bool = false


static var _table: Array[Def] = []


## The definition of block `id`. Out-of-range ids give Air.
static func get_def(id: int) -> Def:
	if _table.is_empty():
		_build()
	if id < 0 or id >= _table.size():
		return _table[Types.BlockId.AIR]
	return _table[id]


static func is_solid(id: int) -> bool:
	return get_def(id).solid


static func is_breakable(id: int) -> bool:
	return get_def(id).staff_hits != Cfg.Blocks.UNBREAKABLE


static func count() -> int:
	return Cfg.Blocks.COUNT


static func _build() -> void:
	for id: int in Cfg.Blocks.COUNT:
		var def: Def = Def.new()
		def.id = id
		def.name = Cfg.Blocks.NAMES[id]
		def.solid = Cfg.Blocks.SOLID[id]
		def.staff_hits = Cfg.Blocks.STAFF_HITS[id]
		def.pound_hits = Cfg.Blocks.POUND_HITS[id]
		def.drop_kind = Cfg.Blocks.DROP_KIND[id]
		def.drop_min = Cfg.Blocks.DROP_MIN[id]
		def.drop_max = Cfg.Blocks.DROP_MAX[id]
		def.tile_top = Cfg.Blocks.TILE_TOP[id]
		def.tile_side = Cfg.Blocks.TILE_SIDE[id]
		def.tile_bottom = Cfg.Blocks.TILE_BOTTOM[id]
		def.emissive = Cfg.Blocks.EMISSIVE[id]
		_table.append(def)
