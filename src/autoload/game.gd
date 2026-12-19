extends Node
## Run state (GameState): bag, flags, huella, time, current checkpoint and snapshot.

var bag: VoxelBag = VoxelBag.new()
var bag_snapshot: Dictionary = {}
var flags: Dictionary = {}
var huella: int = 0
var time: float = 0.0
var current_cp: String = ""
var collected_pickups: Array[String] = []
var dead_enemies: Array[String] = []
var changed_blocks: Array = []
var revealed_cells: Array = []


func _ready() -> void:
	take_bag_snapshot()


func _physics_process(delta: float) -> void:
	if not get_tree().paused:
		time += delta


func reset() -> void:
	bag.reset()
	take_bag_snapshot()
	flags.clear()
	huella = 0
	time = 0.0
	current_cp = ""
	collected_pickups.clear()
	dead_enemies.clear()
	changed_blocks.clear()
	revealed_cells.clear()


func take_bag_snapshot() -> void:
	bag_snapshot = bag.snapshot()


## Pure respawn rule: max(snapshot, min_voxels).
static func compute_respawn_bag(snapshot: Dictionary, min_voxels: int) -> VoxelBag:
	var restored: VoxelBag = VoxelBag.new()
	restored.restore(snapshot)
	if restored.total() < min_voxels:
		restored.add(Types.VoxelKind.GENERIC, min_voxels - restored.total())
	return restored


func restore_bag_for_respawn(min_voxels: int) -> void:
	var restored: VoxelBag = compute_respawn_bag(bag_snapshot, min_voxels)
	bag.restore(restored.snapshot())


func set_flag(flag_name: String, value: Variant = true) -> void:
	flags[flag_name] = value


func has_flag(flag_name: String) -> bool:
	var val: Variant = flags.get(flag_name, false)
	return val is bool and val


func mark_pickup_collected(id: String) -> void:
	if not id.is_empty() and not collected_pickups.has(id):
		collected_pickups.append(id)


func is_pickup_collected(id: String) -> bool:
	return not id.is_empty() and collected_pickups.has(id)


func to_save_data() -> SaveData:
	var data: SaveData = SaveData.new()
	data.checkpoint = current_cp
	data.bag = bag_snapshot.duplicate(true)
	data.flags = flags.duplicate(true)
	data.collected_pickups = collected_pickups.duplicate()
	data.dead_enemies = dead_enemies.duplicate()
	data.changed_blocks = changed_blocks.duplicate(true)
	data.revealed_cells = revealed_cells.duplicate(true)
	data.huella = huella
	data.time = time
	return data


func apply_save_data(data: SaveData) -> void:
	current_cp = data.checkpoint
	bag_snapshot = data.bag.duplicate(true)
	bag.restore(bag_snapshot)
	flags = data.flags.duplicate(true)
	collected_pickups = data.collected_pickups.duplicate()
	dead_enemies = data.dead_enemies.duplicate()
	changed_blocks = data.changed_blocks.duplicate(true)
	revealed_cells = data.revealed_cells.duplicate(true)
	huella = data.huella
	time = data.time
