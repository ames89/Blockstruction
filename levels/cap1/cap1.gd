class_name Cap1Level
extends Node3D
## Chapter 1: loads the run and the baked terrain, places the entities and applies
## the death and ambush rules, and tells the story. Collectibles and boss come later.

const AMBUSH_GROUP: String = "ambush"
const AMBUSH_DONE: String = "ambush_done"
const RADIO_PENDING: String = "radio_pending"  ## event lines not read yet
const ENEMY_SCENES: Dictionary[String, PackedScene] = {
	"soldier": preload("res://src/enemies/soldier.tscn"),
	"thief": preload("res://src/enemies/thief.tscn"),
	"turret": preload("res://src/enemies/turret.tscn"),
	"bird": preload("res://src/enemies/bird.tscn"),
	"hopper": preload("res://src/enemies/hopper.tscn"),
	"worm": preload("res://src/enemies/worm.tscn"),
}

var _spawn: Vector3 = Vector3.ZERO
var _dormant: Array[Dictionary] = []  ## enemies that have not woken up
var _ambush_ids: Array[String] = []
var _radio_places: Dictionary[String, Vector3] = {}  ## line -> ground under the icon
var _radio_spots: Dictionary[String, RadioSpot] = {}

@onready var _world_environment: WorldEnvironment = $WorldEnvironment
@onready var _sun: DirectionalLight3D = $Sun
@onready var _world: VoxelWorld = $VoxelWorld
@onready var _player: PlayerBody = $Player
@onready var _camera: OrbitCamera = $OrbitCamera
@onready var _pickups: PickupSystem = $PickupSystem
@onready var _story: Cap1Story = $Story
@onready var _radio: RadioPanel = $Radio
@onready var _hints: HintPanel = $Hints
@onready var _terminal: TerminalScreen = $Terminal


func _ready() -> void:
	if Debug.is_redirecting():
		set_physics_process(false)
		return
	var low: bool = Debug.get_arg("quality", Platform.default_quality()) == "low"
	Graphics.apply(_world_environment.environment, _sun, get_viewport(), low)
	(_camera.get_node("Camera3D") as Camera3D).far = Cfg.Aguja.CAMERA_FAR

	var saved: SaveData = SaveSystem.load_game()
	if saved != null:
		Game.apply_save_data(saved)
	else:
		Game.reset()
	_load_terrain()
	_pickups.grid = _world.grid
	_pickups.target = _player
	_radio.lines = Cap1Texts.RADIO
	_hints.lines_pc = Cap1Texts.HINTS_PC
	_hints.lines_touch = Cap1Texts.HINTS_TOUCH
	_story.player = _player
	_terminal.text = Cap1Texts.TERMINAL
	_terminal.close_text = Cap1Texts.CLOSE
	_terminal.closed.connect(_on_terminal_closed)

	EventBus.story.connect(_on_story)
	EventBus.radio.connect(_on_radio)
	EventBus.died.connect(_on_died)
	EventBus.enemy_died.connect(_on_enemy_died)
	# From the baked level, not from the grid with the blocks broken in play.
	var entities: Array[Dictionary] = Cap1Entities.all()
	_start_from_argument(entities)
	for entity: Dictionary in entities:
		_add_entity(entity)
	for line: Variant in Game.flags.get(RADIO_PENDING, []):
		_on_radio(str(line))

	CheckpointNode.respawn_player(_player, _spawn)
	_camera.snap()
	_check_ambush.call_deferred()


func _physics_process(_delta: float) -> void:
	if _player.last_input.respawn_pressed:
		_respawn("")


## The living enemy with that id, or null.
func find_enemy(id: String) -> EnemyBase:
	for child: Node in get_children():
		var enemy: EnemyBase = child as EnemyBase
		if enemy != null and enemy.id == id and not enemy.dead:
			return enemy
	return null


func _load_terrain() -> void:
	_world.grid.load_from(BuildCap1.VOXELS_PATH)
	for row: Variant in Game.changed_blocks:
		if row is Array:
			var values: Array = row
			var x: int = values[0]
			var y: int = values[1]
			var z: int = values[2]
			var id: int = values[3]
			_world.grid.set_block(Vector3i(x, y, z), id)
	_world.build_all()


## `--cp=CPn` starts at that checkpoint; SaveSystem is off while it is set.
func _start_from_argument(entities: Array[Dictionary]) -> void:
	var wanted: String = Debug.get_arg("cp")
	if wanted.is_empty():
		return
	for entity: Dictionary in entities:
		if entity["kind"] == "checkpoint" and entity["id"] == wanted:
			var min_voxels: int = entity["min_voxels"]
			Game.start_at_checkpoint(wanted, min_voxels)
			return
	push_warning("No existe el punto de control %s" % wanted)


## Beacon, chapas, overlook and boss arena are for later tasks.
func _add_entity(entity: Dictionary) -> void:
	match entity["kind"]:
		"spawn":
			_spawn = entity["pos"]
		"voxel":
			_add_voxel(entity)
		"enemy":
			_add_or_hold_enemy(entity)
		"updraft":
			_add_updraft(entity)
		"checkpoint":
			_add_checkpoint(entity)
		"barrier":
			var barrier: BarrierBody = BarrierBody.new()
			barrier.box = entity["box"]
			add_child(barrier)
		"radio":
			_add_radio(entity)
		"trigger":
			_add_trigger(entity)
		"terminal":
			_add_terminal(entity)
		"brisa":
			_add_brisa(entity)
		"kill_volume":
			var volume: KillVolume = KillVolume.new()
			volume.box = entity["box"]
			add_child(volume)


func _add_voxel(entity: Dictionary) -> void:
	var kind: int = (
		Types.VoxelKind.CRYSTAL if entity["voxel"] == "crystal" else Types.VoxelKind.GENERIC
	)
	var at: Vector3 = entity["pos"]
	var id: String = entity["id"]
	_pickups.spawn(kind, at, Vector3.ZERO, -1.0, id)


func _add_or_hold_enemy(entity: Dictionary) -> void:
	var group: String = entity["group"]
	if group == AMBUSH_GROUP:
		var id: String = entity["id"]
		_ambush_ids.append(id)
	var asleep: bool = entity["dormant"]
	if asleep and not Game.has_flag(group):
		_dormant.append(entity)
	else:
		_add_enemy(entity)


## Everything is set before add_child: the enemy takes its start from there.
func _add_enemy(entity: Dictionary) -> void:
	var type: String = entity["type"]
	var enemy: EnemyBase = ENEMY_SCENES[type].instantiate() as EnemyBase
	enemy.elite = entity["elite"]
	enemy.id = entity["id"]
	var drops: String = entity["drops"]
	if not drops.is_empty():
		enemy.fragment_id = drops
	var patrol: Array[Vector3] = entity["patrol"]
	if patrol.size() == 2:
		enemy.patrol_offset = patrol[1] - patrol[0]
	var at: Vector3 = entity["pos"]
	if enemy.type != EnemyBase.Kind.BIRD:
		at += Vector3.UP * enemy.half_height()
	enemy.position = at
	add_child(enemy)


func _add_updraft(entity: Dictionary) -> void:
	var updraft: UpdraftArea = UpdraftArea.new()
	var height: float = entity["height"]
	var base: Vector3 = entity["base"]
	updraft.radius = entity["radius"]
	updraft.height = height
	updraft.position = base + Vector3.UP * height * 0.5
	add_child(updraft)


func _add_checkpoint(entity: Dictionary) -> void:
	var checkpoint: CheckpointNode = CheckpointNode.new()
	checkpoint.id = entity["id"]
	checkpoint.min_voxels = entity["min_voxels"]
	checkpoint.area = entity["area"]
	checkpoint.position = entity["pos"]
	add_child(checkpoint)


## The icon of that line, or null.
func radio_spot(line: String) -> RadioSpot:
	return _radio_spots.get(line)


func _add_radio(entity: Dictionary) -> void:
	var line: String = entity["line"]
	var ground: Vector3 = entity["pos"]
	_radio_places[line] = ground
	var waits: bool = entity["event"]
	if not waits:
		_add_radio_spot(line, ground)


## A line of the story: its icon appears. Without a fixed place, where the player is.
func _on_radio(line: String) -> void:
	var feet: Vector3 = _player.global_position - Vector3.UP * Cfg.Player.RADIUS
	if _radio_places.has(line):
		var pending: Array = Game.flags.get(RADIO_PENDING, [])
		if not pending.has(line):
			Game.set_flag(RADIO_PENDING, pending + [line])
	var ground: Vector3 = _radio_places.get(line, feet)
	_add_radio_spot.call_deferred(line, ground)


func _add_radio_spot(line: String, ground: Vector3) -> void:
	if _radio.was_played(line) or _radio_spots.has(line):
		return
	var spot: RadioSpot = RadioSpot.new()
	spot.line_id = line
	spot.prompt = Cap1Texts.RADIO_PROMPTS
	spot.position = ground + Vector3.UP * Cfg.Story.RADIO_SPOT_HEIGHT
	spot.used.connect(_on_radio_used.bind(spot))
	_radio_spots[line] = spot
	add_child(spot)


func _on_radio_used(spot: RadioSpot) -> void:
	_radio.say(spot.line_id)
	_radio_spots.erase(spot.line_id)
	var pending: Array = Game.flags.get(RADIO_PENDING, [])
	if pending.has(spot.line_id):
		pending = pending.duplicate()
		pending.erase(spot.line_id)
		Game.set_flag(RADIO_PENDING, pending)
	spot.consume()


func _add_trigger(entity: Dictionary) -> void:
	var trigger: TriggerArea = TriggerArea.new()
	trigger.event = entity["event"]
	if entity.has("box"):
		trigger.box = entity["box"]
	else:
		trigger.center = entity["center"]
		trigger.radius = entity["r"]
	add_child(trigger)


func _add_terminal(entity: Dictionary) -> void:
	var usable: Usable = Usable.new()
	usable.name = "TerminalSpot"
	var at: Vector3 = entity["pos"]
	usable.position = at + Vector3.UP * Cfg.Player.RADIUS
	usable.used.connect(_terminal.open)
	add_child(usable)


## Only the first closing changes anything.
func _on_terminal_closed() -> void:
	if not Game.has_flag("map_unlocked"):
		EventBus.story.emit("terminal_closed")


func _add_brisa(entity: Dictionary) -> void:
	var choice: Variant = Game.flags.get("brisa_choice", "")
	if choice is String and choice != "":
		return
	var brisa: Brisa = preload("res://src/story/brisa.tscn").instantiate() as Brisa
	brisa.position = entity["pos"]
	brisa.intro = Cap1Texts.BRISA_INTRO
	brisa.farewell = Cap1Texts.BRISA_RETURN
	brisa.choice_title = Cap1Texts.CHOICE_TITLE
	brisa.choice_options = [Cap1Texts.CHOICE_USE, Cap1Texts.CHOICE_KEEP]
	brisa.setup(_player, _camera)
	brisa.decided.connect(_story.decide)
	add_child(brisa)


## Wakes the enemies waiting for that story event.
func _on_story(flag: String) -> void:
	for i: int in range(_dormant.size() - 1, -1, -1):
		if _dormant[i]["group"] == flag:
			# Deferred: the event may come from inside a physics callback.
			_add_enemy.call_deferred(_dormant[i])
			_dormant.remove_at(i)


func _on_enemy_died(_id: String, _at: Vector3) -> void:
	_check_ambush()


func _check_ambush() -> void:
	if Game.has_flag(AMBUSH_DONE) or _ambush_ids.is_empty():
		return
	for id: String in _ambush_ids:
		if not Game.dead_enemies.has(id):
			return
	Game.set_flag(AMBUSH_DONE)
	EventBus.story.emit(AMBUSH_DONE)


## Deferred: dying happens in the middle of a physics step.
func _on_died(reason: String) -> void:
	_respawn.call_deferred(reason)


func _respawn(reason: String) -> void:
	CheckpointNode.respawn_player(_player, _spawn, reason)
	_camera.snap()
	if reason != "hit" and reason != "fall":
		return
	for node: Node in get_tree().get_nodes_in_group(EnemyBase.GROUP):
		if node is EnemyBase:
			(node as EnemyBase).reset_to_spawn()
