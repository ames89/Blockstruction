extends GutTest

const SCENE: PackedScene = preload("res://tests/scenes/movement.tscn")

var _saved_nosave: String = ""


func before_each() -> void:
	_saved_nosave = Debug.get_arg("nosave")
	Debug.set_arg("nosave", "true")
	Game.reset()
	SaveSystem.delete_save()
	InputRouter.clear_override()


func after_each() -> void:
	InputRouter.clear_override()
	SaveSystem.delete_save()
	Debug.set_arg("nosave", _saved_nosave)
	Game.reset()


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
	Debug.set_arg("nosave", "")
	Game.bag.add(Types.VoxelKind.GENERIC, 12)
	var scene1: Node3D = _spawn_scene()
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
