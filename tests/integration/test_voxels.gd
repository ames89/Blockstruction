extends GutTest

const SCENE: PackedScene = preload("res://tests/scenes/movement.tscn")

## Never the real save: these tests delete the file.
const TEST_SAVE: String = "user://test_save.json"
const FAR: Vector3 = Vector3(20.5, 6.5, 55.5)

var _saved_nosave: String = ""


func before_each() -> void:
	_saved_nosave = Debug.get_arg("nosave")
	SaveSystem.path = TEST_SAVE
	_allow_save()
	SaveSystem.delete_save()
	Debug.set_arg("nosave")
	Game.reset()
	InputRouter.clear_override()


func after_each() -> void:
	InputRouter.clear_override()
	_allow_save()
	SaveSystem.delete_save()
	SaveSystem.path = SaveSystem.SAVE_PATH
	Debug.set_arg("nosave", _saved_nosave)
	Game.reset()


func _allow_save() -> void:
	Debug.set_arg("nosave", "")


func _spawn_scene() -> Node3D:
	var scene: Node3D = SCENE.instantiate() as Node3D
	add_child_autofree(scene)
	return scene


func test_hurt_drops_clamped_pickups_and_zero_kills() -> void:
	var scene: Node3D = _spawn_scene()
	var player: PlayerBody = scene.get_node("Player") as PlayerBody
	var pickups: PickupSystem = scene.get_node("PickupSystem") as PickupSystem
	pickups.clear()
	Game.bag.add(Types.VoxelKind.GENERIC, 2)

	watch_signals(EventBus)
	assert_true(player.hurt(3, player.global_position + Vector3.RIGHT))
	assert_eq(Game.bag.total(), 0)
	assert_eq(pickups.count(), 2)
	assert_signal_emitted_with_parameters(EventBus, "hurt", [3])

	# Reset hurt invuln and hit at 0 voxels -> died("hit").
	player.respawn_at(player.global_position)
	assert_true(player.hurt(1, player.global_position + Vector3.RIGHT))
	assert_signal_emitted_with_parameters(EventBus, "died", ["hit"])


func test_dash_ignores_hurt_but_void_still_kills() -> void:
	var scene: Node3D = _spawn_scene()
	var player: PlayerBody = scene.get_node("Player") as PlayerBody
	Game.bag.add(Types.VoxelKind.GENERIC, 5)
	await wait_physics_frames(3)

	var dash: Types.InputState = Types.InputState.new()
	dash.dash_pressed = true
	InputRouter.override(dash)
	await wait_physics_frames(1)
	assert_eq(player.motor.state, PlayerMotor.State.DASH)

	watch_signals(EventBus)
	assert_false(player.hurt(3, player.global_position + Vector3.RIGHT))
	assert_eq(Game.bag.total(), 5)
	assert_signal_not_emitted(EventBus, "hurt")

	# Falling below KILL_Y while dashing must still kill.
	player.global_position = Vector3(
		player.global_position.x, Cfg.Player.KILL_Y - 1.0, player.global_position.z
	)
	await wait_physics_frames(2)
	assert_signal_emitted_with_parameters(EventBus, "died", ["fall"])


func test_collect_spike_and_drop_expiry() -> void:
	var scene: Node3D = _spawn_scene()
	var player: PlayerBody = scene.get_node("Player") as PlayerBody
	var pickups: PickupSystem = scene.get_node("PickupSystem") as PickupSystem
	pickups.clear()

	for i: int in 10:
		pickups.spawn(Types.VoxelKind.GENERIC, player.global_position, Vector3.ZERO, -1.0, "")
	await wait_physics_frames(2)
	assert_eq(Game.bag.total(), 10)
	assert_eq(pickups.count(), 0)

	# Move next to the spike block (25, 6, 40) to take 3 damage.
	player.global_position = Vector3(24.5, 6.5, 40.5)
	await wait_physics_frames(2)
	assert_eq(Game.bag.total(), 7)
	assert_eq(pickups.count(), 3)

	# Move away so magnet does not re-collect drops, wait 186 steps (3.1 s).
	player.global_position = Vector3(15.5, 6.5, 45.5)
	await wait_physics_frames(186)
	assert_eq(pickups.count(), 0)


func test_checkpoint_persists_across_reload() -> void:
	_allow_save()
	var scene1: Node3D = _spawn_scene()
	(scene1.get_node("PickupSystem") as PickupSystem).clear()
	await wait_physics_frames(2)
	assert_eq(Game.current_cp, "", "the start is not a checkpoint")
	Game.bag.add(Types.VoxelKind.GENERIC, 12)
	var player1: PlayerBody = scene1.get_node("Player") as PlayerBody
	var cp1: CheckpointNode = scene1.get_node("Checkpoint0") as CheckpointNode
	player1.global_position = cp1.global_position
	await wait_physics_frames(2)
	assert_eq(Game.current_cp, "CP0")
	assert_true(SaveSystem.has_save())

	# Simulate fresh reload.
	scene1.queue_free()
	await wait_physics_frames(1)
	Game.reset()

	var scene2: Node3D = _spawn_scene()
	var player2: PlayerBody = scene2.get_node("Player") as PlayerBody
	var cp2: CheckpointNode = scene2.get_node("Checkpoint0") as CheckpointNode
	await wait_physics_frames(1)
	assert_eq(Game.current_cp, "CP0")
	assert_eq(Game.bag.total(), 12)
	assert_almost_eq(player2.global_position.x, cp2.spawn_position().x, 0.2)
	assert_almost_eq(player2.global_position.z, cp2.spawn_position().z, 0.2)


func test_checkpoint_saves_again_on_return_but_not_on_respawn() -> void:
	var scene: Node3D = _spawn_scene()
	var player: PlayerBody = scene.get_node("Player") as PlayerBody
	var cp: CheckpointNode = scene.get_node("Checkpoint0") as CheckpointNode
	(scene.get_node("PickupSystem") as PickupSystem).clear()
	player.respawn_at(cp.spawn_position())
	await wait_physics_frames(2)
	assert_eq(Game.current_cp, "CP0")
	player.respawn_at(FAR)
	await wait_physics_frames(2)
	Game.bag.add(Types.VoxelKind.GENERIC, 20)
	player.respawn_at(cp.spawn_position())
	await wait_physics_frames(2)
	assert_eq(_snapshot_generic(), 20)

	# A fall comes back here with 5 less, without lowering the snapshot.
	player.respawn_at(FAR)
	await wait_physics_frames(2)
	watch_signals(EventBus)
	player.global_position.y = Cfg.Player.KILL_Y - 1.0
	await wait_physics_frames(3)
	assert_signal_emitted_with_parameters(EventBus, "respawned", ["CP0"])
	assert_eq(Game.bag.total(), 20 - Cfg.Player.FALL_PENALTY)
	assert_eq(_snapshot_generic(), 20)


func test_only_the_last_checkpoint_stays_lit() -> void:
	var first: CheckpointNode = CheckpointNode.new()
	var second: CheckpointNode = CheckpointNode.new()
	second.id = "CP1"
	add_child_autofree(first)
	add_child_autofree(second)
	first.activate()
	second.activate()
	assert_false(first._active)
	assert_true(second._active)


func test_pause_saves_the_current_bag() -> void:
	_allow_save()
	assert_false(SaveSystem.save_on_pause(), "no checkpoint yet")
	Game.current_cp = "CP0"
	Game.bag.add(Types.VoxelKind.GENERIC, 7)
	Input.action_press(InputRouter.PAUSE)
	await wait_physics_frames(2)
	Input.action_release(InputRouter.PAUSE)
	var save: SaveData = SaveSystem.load_game()
	assert_not_null(save)
	Game.apply_save_data(save)
	assert_eq(Game.bag.total(), 7)


func test_nosave_keeps_the_file() -> void:
	_allow_save()
	assert_true(SaveSystem.save_game())
	Debug.set_arg("nosave")
	SaveSystem.delete_save()
	assert_true(FileAccess.file_exists(TEST_SAVE))


func test_scatter_speed_range() -> void:
	var pickups: PickupSystem = PickupSystem.new()
	add_child_autofree(pickups)
	pickups.scatter(Vector3.ZERO, {Types.VoxelKind.GENERIC: 100})
	for pickup: PickupSystem.Pickup in pickups._pickups:
		assert_between(
			pickup.vel.length(),
			Cfg.Bag.SCATTER_SPEED_MIN - 0.001,
			Cfg.Bag.SCATTER_SPEED_MAX + 0.001
		)


func _snapshot_generic() -> int:
	var value: int = Game.bag_snapshot["generic"]
	return value


func test_magnet_does_not_orbit() -> void:
	var pickups: PickupSystem = PickupSystem.new()
	add_child_autofree(pickups)
	pickups.set_physics_process(false)
	# Sideways speed that a plain pull turns into an orbit around the player.
	var speed: float = sqrt(Cfg.Bag.MAGNET_ACCEL * 2.0)
	pickups.spawn(Types.VoxelKind.GENERIC, Vector3(2.0, 0.0, 0.0), Vector3(0.0, 0.0, speed))
	for _i: int in 30:
		pickups.step(1.0 / 60.0, Vector3.ZERO)
	assert_eq(Game.bag.total(), 1)


func test_magnet_follows_a_turning_player() -> void:
	var pickups: PickupSystem = PickupSystem.new()
	add_child_autofree(pickups)
	pickups.set_physics_process(false)
	pickups.spawn(Types.VoxelKind.GENERIC, Vector3(0.0, 0.0, 2.5))
	var player_pos: Vector3 = Vector3.ZERO
	for i: int in 60:
		var angle: float = i * 0.15
		player_pos += Vector3(cos(angle), 0.0, sin(angle)) * Cfg.Player.ROLL_SPEED / 60.0
		pickups.step(1.0 / 60.0, player_pos)
	assert_eq(Game.bag.total(), 1)


func test_pickup_stops_when_it_leaves_the_magnet() -> void:
	var pickups: PickupSystem = PickupSystem.new()
	add_child_autofree(pickups)
	pickups.set_physics_process(false)
	var pickup: PickupSystem.Pickup = pickups.spawn(Types.VoxelKind.GENERIC, Vector3(3.0, 0.0, 0.0))
	for _i: int in 5:
		pickups.step(1.0 / 60.0, Vector3.ZERO)
	assert_gt(pickup.vel.length(), 0.0)
	pickups.step(1.0 / 60.0, Vector3(50.0, 0.0, 0.0))
	assert_eq(pickup.vel, Vector3.ZERO)


func _take_one(pickups: PickupSystem, player: PlayerBody, kind: int) -> int:
	pickups.clear()
	pickups.spawn(kind, player.global_position)
	return pickups.step(0.0, player.global_position)


func test_full_generic_still_takes_crystal() -> void:
	var scene: Node3D = _spawn_scene()
	var player: PlayerBody = scene.get_node("Player") as PlayerBody
	var pickups: PickupSystem = scene.get_node("PickupSystem") as PickupSystem
	Game.bag.add(Types.VoxelKind.GENERIC, Cfg.Bag.CAPACITY)

	assert_eq(_take_one(pickups, player, Types.VoxelKind.CRYSTAL), 1)
	assert_eq(_take_one(pickups, player, Types.VoxelKind.GENERIC), 0)
	assert_eq(pickups.count(), 1)


func test_hit_takes_crystal_when_there_is_no_generic() -> void:
	var scene: Node3D = _spawn_scene()
	var player: PlayerBody = scene.get_node("Player") as PlayerBody
	Game.bag.add(Types.VoxelKind.CRYSTAL, 3)

	watch_signals(EventBus)
	assert_true(player.hurt(3, player.global_position + Vector3.RIGHT))
	assert_eq(Game.bag.total(), 0)
	assert_signal_not_emitted(EventBus, "died")


func test_staff_spends_generic_first_and_gives_both_back() -> void:
	var scene: Node3D = _spawn_scene()
	var player: PlayerBody = scene.get_node("Player") as PlayerBody
	var from_generic: int = Cfg.Staff.ARM_COST - 1
	Game.set_flag("staff_unlocked")
	Game.bag.add(Types.VoxelKind.GENERIC, from_generic)
	Game.bag.add(Types.VoxelKind.CRYSTAL, 5)

	player.arm_staff()
	assert_eq([Game.bag.generic, Game.bag.crystal], [0, 4])
	player.disarm_staff()
	assert_eq([Game.bag.generic, Game.bag.crystal], [from_generic, 5])


func test_save_keeps_both_materials_full() -> void:
	_allow_save()
	Game.bag.add(Types.VoxelKind.GENERIC, Cfg.Bag.CAPACITY)
	Game.bag.add(Types.VoxelKind.CRYSTAL, Cfg.Bag.CRYSTAL_CAPACITY)
	Game.current_cp = "CP1"
	Game.take_bag_snapshot()
	SaveSystem.save_game()
	Game.reset()

	Game.apply_save_data(SaveSystem.load_game())
	assert_eq([Game.bag.generic, Game.bag.crystal], [Cfg.Bag.CAPACITY, Cfg.Bag.CRYSTAL_CAPACITY])
