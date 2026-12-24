extends GutTest
## The playable level (T09a): triggers, deaths, ambush, saving and frame cost.

const LEVEL: PackedScene = preload("res://levels/cap1/cap1.tscn")
const SAVE_PATH: String = "user://test_cap1_level.json"
const SETTLE: int = 4  ## physics frames for areas to notice a teleport
const TP_LIFT: float = 1.0
const CHECKPOINTS: Array[String] = ["CP0", "CP1", "CP2", "CP3", "CP4", "CP5"]

var _heard: Array[String] = []
var _saved_nosave: String = ""
var _saved_cp: String = ""
var _entities: Array[Dictionary] = []


func before_all() -> void:
	_entities = Cap1Entities.all()


func before_each() -> void:
	_saved_nosave = Debug.get_arg("nosave")
	_saved_cp = Debug.get_arg("cp")
	Debug.set_arg("nosave")
	Debug.set_arg("cp", "")
	SaveSystem.path = SAVE_PATH
	Game.reset()
	HitStop.reset()
	InputRouter.override(Types.InputState.new())
	_heard.clear()
	EventBus.hint.connect(_on_hint)
	EventBus.radio.connect(_on_radio)
	EventBus.story.connect(_on_story)


func after_each() -> void:
	EventBus.hint.disconnect(_on_hint)
	EventBus.radio.disconnect(_on_radio)
	EventBus.story.disconnect(_on_story)
	InputRouter.clear_override()
	HitStop.reset()
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
	SaveSystem.path = SaveSystem.SAVE_PATH
	Game.reset()
	Debug.set_arg("nosave", _saved_nosave)
	Debug.set_arg("cp", _saved_cp)


func _on_hint(value: String) -> void:
	_heard.append("hint:" + value)


func _on_radio(value: String) -> void:
	_heard.append("radio:" + value)


func _on_story(value: String) -> void:
	_heard.append("story:" + value)


func _level() -> Cap1Level:
	var level: Cap1Level = LEVEL.instantiate() as Cap1Level
	add_child_autofree(level)
	return level


func _player(level: Cap1Level) -> PlayerBody:
	return level.get_node("Player") as PlayerBody


## Keeps player and enemies where the test puts them.
func _freeze(level: Cap1Level) -> void:
	_player(level).set_physics_process(false)
	for node: Node in get_tree().get_nodes_in_group(EnemyBase.GROUP):
		node.set_physics_process(false)


func _tp(at: Vector3) -> void:
	Debug.run_command("tp %f %f %f" % [at.x, at.y, at.z])
	await wait_physics_frames(SETTLE)


func _of_kind(kind: String) -> Array[Dictionary]:
	return _entities.filter(func(e: Dictionary) -> bool: return e["kind"] == kind)


func _entity(id: String) -> Dictionary:
	for entity: Dictionary in _entities:
		if entity.get("id", "") == id:
			return entity
	return {}


func _center_of(entity: Dictionary) -> Vector3:
	if entity.has("box"):
		var box: AABB = entity["box"]
		return box.get_center()
	return entity["center"]


func _pos_of(id: String) -> Vector3:
	return _entity(id)["pos"]


func _ground_of(id: String) -> Vector3:
	return _pos_of(id) + Vector3.UP * TP_LIFT


func test_every_checkpoint_and_trigger_along_the_way() -> void:
	var level: Cap1Level = _level()
	_freeze(level)
	for id: String in CHECKPOINTS:
		await _tp(_ground_of(id))
		assert_eq(Game.current_cp, id)
	var expected: Dictionary[String, int] = {}
	for trigger: Dictionary in _of_kind("trigger"):
		var event: String = trigger["event"]
		expected[event] = expected.get(event, 0) + 1
		await _tp(_center_of(trigger))
	for event: String in expected:
		assert_eq(_heard.count(event), expected[event], event)


func test_each_kill_volume_kills_once_and_returns_to_the_checkpoint() -> void:
	var level: Cap1Level = _level()
	var player: PlayerBody = _player(level)
	await _tp(_ground_of("CP4"))
	var back: Vector3 = player.global_position
	for volume: Dictionary in _of_kind("kill_volume"):
		var deaths: Array[String] = []
		var count: Callable = func(reason: String) -> void: deaths.append(reason)
		EventBus.died.connect(count)
		var at: Vector3 = _center_of(volume)
		Debug.run_command("tp %f %f %f" % [at.x, at.y, at.z])
		await wait_physics_frames(10)
		EventBus.died.disconnect(count)
		assert_eq(deaths, ["fall"] as Array[String], str(at))
		assert_lt(player.global_position.distance_to(back), 2.0)
		assert_ne(player.motor.state, PlayerMotor.State.DEAD)


func test_dying_by_a_hit_resets_the_living_and_not_the_dead() -> void:
	var level: Cap1Level = _level()
	var player: PlayerBody = _player(level)
	await wait_physics_frames(SETTLE)
	var soldier: EnemyBase = level.find_enemy("S1")
	var start: Vector3 = soldier.spawn_pos
	level.find_enemy("S2").kill()
	soldier.take_hit(1, "dash")
	soldier.global_position += Vector3(3.0, 0.0, 3.0)
	Game.bag.reset()
	player.hurt(1, Vector3.ZERO)
	await wait_physics_frames(1)
	assert_eq(soldier.hp, Cfg.Enemies.SOLDIER_HP)
	assert_almost_eq(soldier.global_position.x, start.x, 0.2)
	assert_almost_eq(soldier.global_position.z, start.z, 0.2)
	assert_null(level.find_enemy("S2"))


func test_a_manual_respawn_does_not_heal_enemies() -> void:
	var level: Cap1Level = _level()
	await wait_physics_frames(SETTLE)
	var soldier: EnemyBase = level.find_enemy("S1")
	soldier.take_hit(1, "dash")
	var input: Types.InputState = Types.InputState.new()
	input.respawn_pressed = true
	InputRouter.override(input)
	await wait_physics_frames(SETTLE)
	assert_eq(soldier.hp, Cfg.Enemies.SOLDIER_HP - 1)


func test_dying_by_a_hit_returns_the_pickups_since_the_checkpoint() -> void:
	var level: Cap1Level = _level()
	var player: PlayerBody = _player(level)
	var pickups: PickupSystem = level.get_node("PickupSystem") as PickupSystem
	_freeze(level)
	await _tp(_pos_of("v_z0_1"))
	await _tp(_ground_of("CP1"))
	var kept: Array[String] = Game.collected_pickups.duplicate()
	var bag: int = Game.bag.total()
	var left: int = pickups.count()
	assert_gt(kept.size(), 0)
	for _round: int in 2:
		await _tp(_pos_of("v_c3_1"))
		assert_true(Game.is_pickup_collected("v_c3_1"))
		assert_lt(pickups.count(), left)
		Game.bag.reset()
		player.hurt(1, Vector3.ZERO)
		await wait_physics_frames(SETTLE)
		assert_eq(Game.collected_pickups, kept)
		assert_eq(pickups.count(), left)
		assert_eq(Game.bag.total(), maxi(bag, 10), "CP1 gives at least 10")


func test_falling_keeps_the_pickups_collected() -> void:
	var level: Cap1Level = _level()
	_freeze(level)
	await _tp(_ground_of("CP1"))
	await _tp(_pos_of("v_c3_1"))
	var taken: Array[String] = Game.collected_pickups.duplicate()
	assert_has(taken, "v_c3_1")
	_player(level).fall()
	await wait_physics_frames(SETTLE)
	assert_eq(Game.collected_pickups, taken)


func test_the_cp_command_goes_there() -> void:
	var level: Cap1Level = _level()
	await wait_physics_frames(SETTLE)
	assert_eq(Debug.run_command("cp CP3"), "En CP3")
	await wait_physics_frames(SETTLE)
	assert_eq(Game.current_cp, "CP3")
	assert_true(Game.has_flag("staff_unlocked"))
	assert_true(Game.has_flag("map_unlocked"))
	assert_true(Game.has_flag("glider_unlocked"))
	assert_gte(Game.bag.total(), 12)
	assert_lt(_player(level).global_position.distance_to(_pos_of("CP3")), 2.0)


func test_the_ambush_wakes_and_ends() -> void:
	var level: Cap1Level = _level()
	_freeze(level)
	var ids: Array[String] = ["L3", "L4", "L5", "S4", "S5"]
	for id: String in ids:
		assert_null(level.find_enemy(id), id)
	await _tp(_center_of(_entity("trigger_ambush")))
	for id: String in ids:
		assert_not_null(level.find_enemy(id), id)
	for id: String in ids:
		assert_eq(_heard.count("story:ambush_done"), 0)
		level.find_enemy(id).kill()
	assert_eq(_heard.count("story:ambush_done"), 1)
	assert_true(Game.has_flag("ambush_done"))


func test_the_bird_of_the_glider_waits_for_its_flag() -> void:
	assert_null(_level().find_enemy("A1"))


func test_the_bird_of_the_glider_is_there_when_loading_with_the_flag() -> void:
	Debug.set_arg("nosave", "")
	Game.set_flag("glider_unlocked")
	Game.current_cp = "CP3"
	SaveSystem.save_game()
	assert_not_null(_level().find_enemy("A1"))


func test_cp_argument_starts_there_and_never_saves() -> void:
	Debug.set_arg("nosave", "")
	Debug.set_arg("cp", "CP3")
	var level: Cap1Level = _level()
	await wait_physics_frames(SETTLE)
	assert_eq(Game.current_cp, "CP3")
	assert_true(Game.has_flag("glider_unlocked"))
	assert_eq(Game.bag.total(), 12)
	var cp3: Vector3 = _pos_of("CP3")
	assert_lt(_player(level).global_position.distance_to(cp3), 2.0)
	assert_false(FileAccess.file_exists(SAVE_PATH))


func test_saving_and_loading_keeps_the_run() -> void:
	Debug.set_arg("nosave", "")
	var level: Cap1Level = _level()
	var pickups: PickupSystem = level.get_node("PickupSystem") as PickupSystem
	var total: int = pickups.count()
	_freeze(level)
	await _tp(_pos_of("v_z0_1"))
	var taken: Array[String] = Game.collected_pickups.duplicate()
	assert_gt(taken.size(), 0)
	level.find_enemy("S1").kill()
	var world: VoxelWorld = level.get_node("VoxelWorld") as VoxelWorld
	var cp0: Vector3 = _pos_of("CP0")
	var broken: Vector3i = Vector3i(cp0) + Vector3i.DOWN
	world.set_block(broken, Types.BlockId.AIR)
	Game.changed_blocks.append([broken.x, broken.y, broken.z, Types.BlockId.AIR])
	await _tp(_ground_of("CP1"))
	var bag: int = Game.bag.total()
	level.free()
	Game.reset()

	var again: Cap1Level = _level()
	await wait_physics_frames(SETTLE)
	assert_eq(Game.current_cp, "CP1")
	assert_eq(Game.bag.total(), bag)
	assert_eq(Game.collected_pickups, taken)
	var left: PickupSystem = again.get_node("PickupSystem") as PickupSystem
	assert_eq(left.count(), total - taken.size())
	assert_null(again.find_enemy("S1"))
	var loaded: VoxelWorld = again.get_node("VoxelWorld") as VoxelWorld
	assert_eq(loaded.grid.get_block(broken), Types.BlockId.AIR)
	assert_lt(_player(again).global_position.distance_to(_pos_of("CP1")), 2.0)


func test_the_whole_level_keeps_the_physics_step_light() -> void:
	_level()
	for group: String in ["ambush", "glider_unlocked", "bird_a4"]:
		EventBus.story.emit(group)
	await wait_physics_frames(60)
	var steps: Array[float] = []
	# The monitor keeps the worst step of about the last second, so it takes several
	# seconds of samples for the median to skip a hiccup of the machine.
	for _i: int in 300:
		await wait_physics_frames(1)
		steps.append(Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS))
	steps.sort()
	var median_ms: float = steps[steps.size() / 2] * 1000.0
	var awake: int = get_tree().get_nodes_in_group(EnemyBase.GROUP).size()
	gut.p("cap1, %d enemies: median physics step %.2f ms" % [awake, median_ms])
	assert_eq(awake, _of_kind("enemy").size())
	assert_lt(median_ms, 12.0)
