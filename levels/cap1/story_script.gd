class_name Cap1Story
extends Node
## Which event says what in chapter 1, and the decision about Brisa's parts.

const NEW_RUN_CHECKPOINTS: Array[String] = ["", "CP0"]
const USE: String = "use"
const KEEP: String = "keep"

var player: PlayerBody = null

var _time: float = 0.0
var _started: bool = false


func _ready() -> void:
	EventBus.story.connect(_on_story)
	EventBus.checkpoint_reached.connect(_on_checkpoint)


func _physics_process(delta: float) -> void:
	_time += delta
	if not _started:
		_started = true
		if NEW_RUN_CHECKPOINTS.has(Game.current_cp):
			EventBus.hint.emit("H01")
	if _time >= Cfg.Story.INTRO_DELAY and NEW_RUN_CHECKPOINTS.has(Game.current_cp):
		EventBus.radio.emit("E01")
	if Game.noise.value > Cfg.NoiseLevel.BAR_3:
		EventBus.radio.emit("E06")
	if player != null and player.motor.state == PlayerMotor.State.GLIDE:
		if player.motor.is_in_updraft():
			EventBus.hint.emit("H11")


## Brisa's parts go in the bag ("use") or in the Relicario ("keep"). It is saved
## at once, so dying does not take them back.
func decide(choice: String) -> void:
	var parts: int = Cfg.Story.BRISA_PARTS
	player.disarm_staff()
	var over: int = mini(maxi(0, parts - Game.bag.room(Types.VoxelKind.BRISA)), Game.bag.generic)
	if over > 0:
		Game.bag.spend(over, Types.VoxelKind.GENERIC)
		var pickups: Node = get_tree().get_first_node_in_group(PickupSystem.GROUP)
		if pickups is PickupSystem:
			(pickups as PickupSystem).scatter(
				player.global_position, {Types.VoxelKind.GENERIC: over}
			)
	if choice == USE:
		Game.bag.add(Types.VoxelKind.BRISA, parts)
		Game.huella += parts
	else:
		Game.bag.add(Types.VoxelKind.RELIC, parts)
	Game.set_flag("brisa_choice", choice)
	Game.take_bag_snapshot()
	# Before saving: the unread radio icon is saved too.
	EventBus.radio.emit("E12a" if choice == USE else "E12b")
	SaveSystem.save_game()


func _on_story(flag: String) -> void:
	match flag:
		"terminal_closed":
			Game.set_flag("map_unlocked")
			Game.set_flag("staff_unlocked")
			EventBus.radio.emit("E05")
			for id: String in ["H08", "H07", "H09"]:
				EventBus.hint.emit(id)
		"ambush_done":
			EventBus.radio.emit("E08")
		"glider_unlocked":
			EventBus.hint.emit("H10")


func _on_checkpoint(cp: String) -> void:
	if cp != "CP4":
		return
	var carried: VoxelBag = VoxelBag.new()
	carried.restore(Game.carried_snapshot())
	if carried.total() < Cfg.Glider.LARGE_MIN_VOXELS:
		EventBus.hint.emit("H12")
