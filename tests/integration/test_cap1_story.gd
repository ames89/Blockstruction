extends GutTest
## Radio, hints, terminal and Brisa in the level (T09b).

const LEVEL: PackedScene = preload("res://levels/cap1/cap1.tscn")
const SAVE_PATH: String = "user://test_cap1_story.json"
const SETTLE: int = 4

var _saved_nosave: String = ""
var _saved_cp: String = ""
var _radio_ids: Array[String] = []
var _hint_ids: Array[String] = []


func before_each() -> void:
	_saved_nosave = Debug.get_arg("nosave")
	_saved_cp = Debug.get_arg("cp")
	Debug.set_arg("nosave", "")
	Debug.set_arg("cp", "")
	SaveSystem.path = SAVE_PATH
	SaveSystem.delete_save()
	Game.reset()
	InputRouter.override(Types.InputState.new())
	_radio_ids.clear()
	_hint_ids.clear()
	EventBus.radio.connect(_on_radio)
	EventBus.hint.connect(_on_hint)


func after_each() -> void:
	Debug.set_arg("hold-dialogs", "")
	EventBus.radio.disconnect(_on_radio)
	EventBus.hint.disconnect(_on_hint)
	get_tree().paused = false
	InputRouter.clear_override()
	SaveSystem.delete_save()
	SaveSystem.path = SaveSystem.SAVE_PATH
	Game.reset()
	Debug.set_arg("nosave", _saved_nosave)
	Debug.set_arg("cp", _saved_cp)


func test_held_dialogs_wait_for_a_press() -> void:
	Debug.set_arg("hold-dialogs", "1")
	var level: Cap1Level = _level()
	var radio: RadioPanel = level.get_node("Radio") as RadioPanel
	radio.say("E08")
	await _seconds(Reading.read_time(Cap1Texts.RADIO["E08"], Cfg.Story.RADIO_HOLD) + 2.0)
	assert_eq(radio.current(), "E08")
	radio.advance()
	assert_ne(radio.current(), "E08")


func test_a_place_radio_is_read_only_by_using_its_icon() -> void:
	var level: Cap1Level = _level()
	var radio: RadioPanel = level.get_node("Radio") as RadioPanel
	var player: PlayerBody = level.get_node("Player") as PlayerBody
	var spot: RadioSpot = level.radio_spot("E03")
	assert_not_null(spot)
	player.global_position = spot.global_position - Vector3.UP * 0.5
	player.set_physics_process(false)
	await wait_physics_frames(SETTLE)
	assert_eq(radio.current(), "")
	var press: Types.InputState = Types.InputState.new()
	press.interact_pressed = true
	player.last_input = press
	await wait_physics_frames(SETTLE)
	assert_eq(radio.current(), "E03")
	assert_null(level.radio_spot("E03"))


func _talk_time(lines: Array[String]) -> float:
	var total: float = 0.0
	for line: String in lines:
		for page: String in Reading.pages(line):
			total += Reading.read_time(page, Cfg.Story.BUBBLE_TIME)
	return total


func _on_radio(id: String) -> void:
	_radio_ids.append(id)


func _on_hint(id: String) -> void:
	_hint_ids.append(id)


func _level() -> Cap1Level:
	var level: Cap1Level = LEVEL.instantiate() as Cap1Level
	add_child_autofree(level)
	for node: Node in get_tree().get_nodes_in_group(EnemyBase.GROUP):
		node.set_physics_process(false)
	return level


func _player(level: Cap1Level) -> PlayerBody:
	return level.get_node("Player") as PlayerBody


func _story(level: Cap1Level) -> Cap1Story:
	return level.get_node("Story") as Cap1Story


func _brisa(level: Cap1Level) -> Brisa:
	for node: Node in level.get_children():
		if node is Brisa:
			return node
	return null


## Also counts while the tree is paused, unlike wait_seconds.
func _seconds(time: float) -> void:
	await get_tree().create_timer(time, true).timeout


func _play_again(level: Cap1Level) -> Cap1Level:
	level.free()
	Game.reset()
	return _level()


func test_closing_the_terminal_gives_map_and_staff_in_order() -> void:
	var level: Cap1Level = _level()
	var terminal: TerminalScreen = level.get_node("Terminal") as TerminalScreen
	terminal.open()
	assert_true(get_tree().paused)
	assert_eq((terminal.find_child("Body", true, false) as Label).text, Cap1Texts.TERMINAL)
	assert_eq((terminal.find_child("Close", true, false) as Button).text, Cap1Texts.CLOSE)
	assert_eq(Input.mouse_mode, Input.MOUSE_MODE_VISIBLE)
	_radio_ids.clear()
	_hint_ids.clear()
	terminal.close()
	assert_false(get_tree().paused)
	assert_true(Game.has_flag("map_unlocked"))
	assert_true(Game.has_flag("staff_unlocked"))
	assert_eq(_radio_ids, ["E05"] as Array[String])
	assert_eq(_hint_ids, ["H08", "H07", "H09"] as Array[String])
	_hint_ids.clear()
	terminal.open()
	terminal.close()
	assert_eq(_hint_ids, [] as Array[String])


func test_the_terminal_is_used_with_interact() -> void:
	var level: Cap1Level = _level()
	var player: PlayerBody = _player(level)
	var spot: Usable = level.get_node("TerminalSpot") as Usable
	player.respawn_at(spot.global_position)
	var press: Types.InputState = Types.InputState.new()
	press.interact_pressed = true
	InputRouter.override(press)
	await wait_physics_frames(SETTLE)
	assert_true((level.get_node("Terminal") as TerminalScreen).visible)


func _decide(level: Cap1Level, choice: String, generic: int, armed: bool) -> void:
	Game.bag.reset()
	Game.bag.add(Types.VoxelKind.GENERIC, generic)
	if armed:
		_player(level).arm_staff()
		assert_true(_player(level).staff.armed)
	_story(level).decide(choice)


func test_each_choice_keeps_its_twelve_parts_even_when_full() -> void:
	var level: Cap1Level = _level()
	var pickups: PickupSystem = level.get_node("PickupSystem") as PickupSystem
	for armed: bool in [false, true]:
		for generic: int in [0, Cfg.Bag.CAPACITY]:
			for choice: String in ["use", "keep"]:
				var before: int = pickups.count()
				_decide(level, choice, maxi(generic, Cfg.Staff.ARM_COST), armed)
				var parts: int = Game.bag.brisa if choice == "use" else Game.bag.relic
				assert_eq(parts, Cfg.Story.BRISA_PARTS, choice)
				var dropped: int = pickups.count() - before
				assert_eq(dropped, Cfg.Story.BRISA_PARTS if generic > 0 else 0)
				if choice == "keep":
					var limit: int = Game.bag.capacity(Types.VoxelKind.GENERIC)
					assert_eq(limit, Cfg.Bag.CAPACITY - Cfg.Story.BRISA_PARTS)


func test_parts_survive_a_death_and_a_load() -> void:
	for choice: String in ["use", "keep"]:
		SaveSystem.delete_save()
		Game.reset()
		var level: Cap1Level = _level()
		await wait_physics_frames(SETTLE)
		_decide(level, choice, 20, false)
		var player: PlayerBody = _player(level)
		CheckpointNode.respawn_player(player, Vector3.ZERO, "hit")
		var parts: int = Game.bag.brisa if choice == "use" else Game.bag.relic
		assert_eq(parts, Cfg.Story.BRISA_PARTS, choice)
		level = _play_again(level)
		parts = Game.bag.brisa if choice == "use" else Game.bag.relic
		assert_eq(parts, Cfg.Story.BRISA_PARTS, choice)
		assert_null(_brisa(level))
		level.free()


func test_brisa_gives_the_glider_and_resumes_after_loading() -> void:
	var level: Cap1Level = _level()
	var player: PlayerBody = _player(level)
	var brisa: Brisa = _brisa(level)
	assert_null(level.find_enemy("A1"))
	player.respawn_at(brisa.global_position + Vector3.RIGHT)
	await wait_physics_frames(SETTLE)
	assert_eq(brisa.step, Brisa.Step.TALKING)
	assert_true(player.control_locked)
	assert_false(player.hurt(1, Vector3.ZERO))
	await _seconds(_talk_time(Cap1Texts.BRISA_INTRO) + 0.5)
	assert_true(Game.has_flag("glider_unlocked"))
	assert_false(player.control_locked)
	assert_has(_hint_ids, "H10")
	assert_not_null(level.find_enemy("A1"))

	Game.current_cp = "CP3"
	SaveSystem.save_game()
	level = _play_again(level)
	brisa = _brisa(level)
	assert_eq(brisa.step, Brisa.Step.WAITING)
	assert_not_null(level.find_enemy("A1"))
	EventBus.glide_started.emit()
	_player(level).respawn_at(brisa.global_position + Vector3.RIGHT * 2.0)
	await _seconds(_talk_time(Cap1Texts.BRISA_RETURN) + Cfg.Story.BREAK_TIME + 1.5)
	assert_true(get_tree().paused, "the choice is open")
	var choice: ChoiceScreen = null
	for node: Node in brisa.get_children():
		if node is ChoiceScreen:
			choice = node
	(choice.find_child("Option0", true, false) as Button).pressed.emit()
	await _seconds(0.2)
	assert_false(get_tree().paused)
	assert_eq(Game.bag.brisa, Cfg.Story.BRISA_PARTS)
	assert_has(_radio_ids, "E12a")
	assert_null(_brisa(level))


func test_the_ambush_won_says_e08_and_nothing_repeats_after_loading() -> void:
	var level: Cap1Level = _level()
	var radio: RadioPanel = level.get_node("Radio") as RadioPanel
	EventBus.story.emit("ambush_done")
	assert_has(_radio_ids, "E08")
	await wait_physics_frames(SETTLE)
	assert_eq(radio.current(), "")
	level.radio_spot("E08").used.emit()
	await wait_physics_frames(SETTLE)
	assert_eq(radio.current(), "E08")
	assert_null(level.radio_spot("E08"))
	Game.current_cp = "CP1"
	SaveSystem.save_game()
	level = _play_again(level)
	radio = level.get_node("Radio") as RadioPanel
	EventBus.radio.emit("E08")
	await wait_physics_frames(SETTLE)
	assert_ne(radio.current(), "E08")
	assert_does_not_have(radio.waiting(), "E08")
	assert_null(level.radio_spot("E08"))
