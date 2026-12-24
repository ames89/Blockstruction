extends Node
## Run state (GameState): bag, flags, huella, time, current checkpoint and snapshot.

var bag: VoxelBag = VoxelBag.new()
## Voxels held by the armed staff. They are still the player's when saving.
var staff_bag: VoxelBag = VoxelBag.new()
var noise: GameNoise = GameNoise.new()
var bag_snapshot: Dictionary = {}
## Map pickups already taken when the bag snapshot was made.
var pickups_snapshot: Array[String] = []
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
		noise.step(delta)


func reset() -> void:
	bag.reset()
	staff_bag.reset()
	noise.value = 0.0
	noise.last_position = Vector3.ZERO
	flags.clear()
	huella = 0
	time = 0.0
	current_cp = ""
	collected_pickups.clear()
	take_bag_snapshot()
	dead_enemies.clear()
	changed_blocks.clear()
	revealed_cells.clear()


func take_bag_snapshot() -> void:
	bag_snapshot = carried_snapshot()
	pickups_snapshot = collected_pickups.duplicate()


## The bag plus what the staff holds, as a bag snapshot.
func carried_snapshot() -> Dictionary:
	var carried: VoxelBag = VoxelBag.new()
	carried.restore(bag.snapshot())
	for kind: Types.VoxelKind in Cfg.Bag.LOSE_ORDER:
		carried.add(kind, staff_bag.get_count(kind))
	return carried.snapshot()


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


## What a death does to the bag: a fall costs FALL_PENALTY, a hit goes back to
## the snapshot, and so do the map pickups taken since then. Any other reason
## (manual respawn) leaves it alone.
func apply_death(reason: String, min_voxels: int) -> void:
	match reason:
		"fall":
			bag.remove(Cfg.Player.FALL_PENALTY)
		"hit":
			restore_bag_for_respawn(min_voxels)
			collected_pickups = pickups_snapshot.duplicate()


## Jumps the run to a checkpoint (`--cp` and the console): what would be unlocked
## by then, and at least its minimum of voxels.
func start_at_checkpoint(id: String, min_voxels: int) -> void:
	var number: int = id.trim_prefix("CP").to_int()
	current_cp = id
	if number >= Cfg.Checkpoint.STAFF_FROM:
		set_flag("staff_unlocked")
	if number >= Cfg.Checkpoint.MAP_FROM:
		set_flag("map_unlocked")
	if number >= Cfg.Checkpoint.GLIDER_FROM:
		set_flag("glider_unlocked")
	if bag.total() < min_voxels:
		bag.add(Types.VoxelKind.GENERIC, min_voxels - bag.total())
	take_bag_snapshot()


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


## `live_bag` saves the bag as it is now instead of the checkpoint snapshot, so it
## matches the pickups collected since then.
func to_save_data(live_bag: bool = false) -> SaveData:
	var data: SaveData = SaveData.new()
	data.checkpoint = current_cp
	data.bag = carried_snapshot() if live_bag else bag_snapshot.duplicate(true)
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
	pickups_snapshot = collected_pickups.duplicate()
	dead_enemies = data.dead_enemies.duplicate()
	changed_blocks = data.changed_blocks.duplicate(true)
	revealed_cells = data.revealed_cells.duplicate(true)
	huella = data.huella
	time = data.time
