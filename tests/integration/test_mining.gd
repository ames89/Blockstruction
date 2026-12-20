extends GutTest

const SCENE: PackedScene = preload("res://tests/scenes/movement.tscn")

var _saved_nosave: String = ""


func before_each() -> void:
	_saved_nosave = Debug.get_arg("nosave")
	Debug.set_arg("nosave")
	Game.reset()
	InputRouter.clear_override()


func after_each() -> void:
	InputRouter.clear_override()
	Game.reset()
	Debug.set_arg("nosave", _saved_nosave)


func _spawn_scene() -> Node3D:
	var scene: Node3D = SCENE.instantiate() as Node3D
	add_child_autofree(scene)
	return scene


func test_pound_breaks_fragile_cover_and_drops_nine_voxels() -> void:
	var scene: Node3D = _spawn_scene()
	var player: PlayerBody = scene.get_node("Player") as PlayerBody
	var world: VoxelWorld = scene.get_node("VoxelWorld") as VoxelWorld
	var pickups: PickupSystem = scene.get_node("PickupSystem") as PickupSystem
	pickups.clear()
	pickups.set_physics_process(false)
	player.respawn_at(Vector3(23.5, 10.0, 49.5))
	var pound: Types.InputState = Types.InputState.new()
	pound.pound_pressed = true
	InputRouter.override(pound)
	watch_signals(EventBus)
	await wait_physics_frames(60)
	assert_eq(world.grid.get_block(Vector3i(23, 5, 49)), Types.BlockId.AIR)
	assert_eq(pickups.count(), 9)
	assert_lt(player.global_position.y, 5.0, "falls into the room below")
	assert_signal_emit_count(EventBus, "block_broken", 9)


func test_staff_form_spends_and_returns_remaining_voxels() -> void:
	var scene: Node3D = _spawn_scene()
	var player: PlayerBody = scene.get_node("Player") as PlayerBody
	Game.set_flag("staff_unlocked")
	Game.bag.add(Types.VoxelKind.GENERIC, 2)
	Game.bag.add(Types.VoxelKind.CRYSTAL, 2)
	var select_staff: Types.InputState = Types.InputState.new()
	select_staff.quick_form = 2
	InputRouter.override(select_staff)
	await wait_physics_frames(1)
	assert_true(player.staff.armed)
	assert_eq(Game.bag.total(), 0)
	player.staff.hit()
	player.staff.step(Cfg.Staff.COOLDOWN)
	player.staff.hit()
	assert_eq(player.staff.voxels, 3)
	var select_sphere: Types.InputState = Types.InputState.new()
	select_sphere.quick_form = 1
	InputRouter.override(select_sphere)
	await wait_physics_frames(1)
	assert_false(player.staff.armed)
	assert_eq(Game.bag.generic, 1)
	assert_eq(Game.bag.crystal, 2)
