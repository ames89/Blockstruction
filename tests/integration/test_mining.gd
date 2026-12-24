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
	for _i: int in Cfg.Staff.HITS_PER_VOXEL:
		player.staff.hit()
		player.staff.step(Cfg.Staff.COOLDOWN)
	assert_eq(player.staff.voxels, 3)
	var select_sphere: Types.InputState = Types.InputState.new()
	select_sphere.quick_form = 1
	InputRouter.override(select_sphere)
	await wait_physics_frames(1)
	assert_false(player.staff.armed)
	assert_eq(Game.bag.generic, 1)
	assert_eq(Game.bag.crystal, 2)


func _armed_player(scene: Node3D, voxels: int) -> PlayerBody:
	var player: PlayerBody = scene.get_node("Player") as PlayerBody
	Game.set_flag("staff_unlocked")
	Game.bag.add(Types.VoxelKind.GENERIC, voxels)
	Game.take_bag_snapshot()
	assert_true(player.arm_staff())
	return player


func test_dying_with_the_staff_armed_does_not_duplicate_voxels() -> void:
	var player: PlayerBody = _armed_player(_spawn_scene(), 20)
	CheckpointNode.respawn_player(player, player.global_position, "hit")
	assert_false(player.staff.armed)
	assert_eq(Game.bag.total(), 20)


func test_saving_with_the_staff_armed_keeps_its_voxels() -> void:
	_armed_player(_spawn_scene(), 20)
	assert_eq(Game.bag.total(), 16)
	Game.take_bag_snapshot()
	for saved: Dictionary in [
		Game.bag_snapshot, Game.to_save_data().bag, Game.to_save_data(true).bag
	]:
		var generic: int = saved["generic"]
		assert_eq(generic, 20)


func test_rearming_does_not_dodge_wear() -> void:
	var player: PlayerBody = _armed_player(_spawn_scene(), 20)
	for _i: int in Cfg.Staff.HITS_PER_VOXEL:
		player.staff.step(Cfg.Staff.COOLDOWN)
		player.staff.hit()
		player.disarm_staff()
		player.arm_staff()
	player.disarm_staff()
	assert_eq(Game.bag.total(), 19)


func test_missing_voxels_message_shows_on_the_hud() -> void:
	var scene: Node3D = _spawn_scene()
	var player: PlayerBody = scene.get_node("Player") as PlayerBody
	var label: Label = scene.get_node("Hud/Container/StaffMessage") as Label
	Game.set_flag("staff_unlocked")
	Game.bag.add(Types.VoxelKind.GENERIC, 1)
	assert_false(player.arm_staff())
	await wait_process_frames(2)
	assert_true(label.visible)
	assert_eq(label.text, "Faltan 3")


func test_staff_is_held_to_the_right_of_the_camera_view() -> void:
	var scene: Node3D = _spawn_scene()
	var player: PlayerBody = _armed_player(scene, 4)
	var input: Types.InputState = Types.InputState.new()
	input.cam_delta = Vector2(1.0, 0.0)
	InputRouter.override(input)
	await wait_physics_frames(1)
	input.cam_delta = Vector2.ZERO
	await wait_physics_frames(30)
	var cubes: Node3D = player.find_child("StaffCubes", true, false) as Node3D
	var camera: Camera3D = scene.get_viewport().get_camera_3d()
	var forward: Vector3 = -camera.global_basis.z
	forward = Vector3(forward.x, 0.0, forward.z).normalized()
	var rest: float = Cfg.View.STAFF_REST_ANGLE
	assert_almost_eq(cubes.global_basis.x.dot(forward), cos(rest), 0.01)
	assert_almost_eq(cubes.global_basis.x.dot(camera.global_basis.x), sin(rest), 0.01)


func test_breaking_the_staff_drops_harmless_splinters() -> void:
	var scene: Node3D = _spawn_scene()
	var pickups: PickupSystem = scene.get_node("PickupSystem") as PickupSystem
	pickups.clear()
	pickups.set_physics_process(false)
	var player: PlayerBody = _armed_player(scene, 4)
	await wait_physics_frames(30)
	var forward: Vector3 = -scene.get_viewport().get_camera_3d().global_basis.z
	var target: Node3D = Node3D.new()
	target.add_to_group(&"hittable")
	scene.add_child(target)
	target.global_position = (
		player.global_position + Vector3(forward.x, 0.0, forward.z).normalized()
	)
	watch_signals(EventBus)
	var input: Types.InputState = Types.InputState.new()
	InputRouter.override(input)
	for _i: int in Cfg.Staff.ARM_COST * Cfg.Staff.HITS_PER_VOXEL:
		input.attack_pressed = true
		await wait_physics_frames(ceili(Cfg.Staff.COOLDOWN * 60.0) + 2)
	assert_signal_emit_count(EventBus, "weapon_broken", 1)
	assert_eq(Game.bag.total() + Game.staff_bag.total(), 0)
	var splinters: Array[Node] = get_tree().get_nodes_in_group(&"staff_splinters")
	assert_eq(splinters.size(), Cfg.Staff.ARM_COST)
	for splinter: Node in splinters:
		assert_eq((splinter as RigidBody3D).collision_layer, 0)


func test_wheel_marks_the_choice_and_keeps_the_form_without_aim() -> void:
	var scene: Node3D = _spawn_scene()
	var player: PlayerBody = _armed_player(scene, 4)
	var choices: RichTextLabel = scene.get_node("Wheel/Panel/Content/Choices") as RichTextLabel
	var input: Types.InputState = Types.InputState.new()
	input.wheel_held = true
	InputRouter.override(input)
	await wait_physics_frames(2)
	await wait_process_frames(2)
	assert_string_contains(choices.get_parsed_text(), "» Bastón «")
	assert_does_not_have(choices.get_parsed_text().split(" "), "Faltan")
	input.wheel_held = false
	await wait_physics_frames(2)
	await wait_process_frames(2)
	assert_true(player.staff.armed, "releasing without aim keeps the staff")
	input.wheel_held = true
	input.wheel_aim = Vector2.LEFT
	await wait_physics_frames(2)
	await wait_process_frames(2)
	assert_string_contains(choices.get_parsed_text(), "» Esfera «")
	input.wheel_held = false
	await wait_physics_frames(2)
	await wait_process_frames(2)
	assert_false(player.staff.armed)


func test_crosshair_marks_the_hit_above_the_sphere() -> void:
	var scene: Node3D = _spawn_scene()
	var player: PlayerBody = scene.get_node("Player") as PlayerBody
	var world: VoxelWorld = scene.get_node("VoxelWorld") as VoxelWorld
	var crosshair: Control = scene.get_node("Hud/Crosshair") as Control
	await wait_physics_frames(30)
	await wait_process_frames(2)
	assert_false(crosshair.visible, "no staff, no crosshair")
	_armed_player(scene, 4)
	await wait_process_frames(2)
	assert_true(crosshair.visible)
	var camera: Camera3D = scene.get_viewport().get_camera_3d()
	assert_lt(crosshair.position.y, camera.unproject_position(player.global_position).y)
	var aim: Dictionary = player.staff_aim()
	var on_target: bool = aim["on_target"]
	assert_false(on_target, "open ground: nothing in reach")
	var point: Vector3 = aim["point"]
	assert_gt(point.y, player.global_position.y - Cfg.Player.RADIUS, "not buried in the floor")
	var wall: Vector3i = Vector3i(point.floor())
	world.set_block(wall, Types.BlockId.STONE)
	aim = player.staff_aim()
	on_target = aim["on_target"]
	assert_true(on_target)
	var input: Types.InputState = Types.InputState.new()
	input.attack_pressed = true
	watch_signals(EventBus)
	InputRouter.override(input)
	await wait_physics_frames(2)
	assert_signal_emitted_with_parameters(EventBus, "block_hit", [wall, Types.BlockId.STONE])


func test_broken_spike_block_stops_hurting() -> void:
	var scene: Node3D = _spawn_scene()
	var player: PlayerBody = scene.get_node("Player") as PlayerBody
	var world: VoxelWorld = scene.get_node("VoxelWorld") as VoxelWorld
	Game.bag.add(Types.VoxelKind.GENERIC, 10)
	var spike: Vector3i = Vector3i(25, 6, 40)
	world.set_block(spike, Types.BlockId.AIR)
	watch_signals(EventBus)
	player.respawn_at(Vector3(spike) + Vector3.ONE * 0.5)
	await wait_physics_frames(5)
	assert_signal_not_emitted(EventBus, "hurt")


func test_one_swing_hits_both_sides_and_wears_once() -> void:
	var scene: Node3D = _spawn_scene()
	var player: PlayerBody = _armed_player(scene, 4)
	await wait_physics_frames(30)
	var right: Vector3 = scene.get_viewport().get_camera_3d().global_basis.x
	for side: float in [-1.0, 1.0]:
		var target: Node3D = Node3D.new()
		target.add_to_group(&"hittable")
		scene.add_child(target)
		target.global_position = player.global_position + right * side * 1.5
	var input: Types.InputState = Types.InputState.new()
	input.attack_pressed = true
	watch_signals(EventBus)
	InputRouter.override(input)
	await wait_physics_frames(2)
	assert_signal_emit_count(EventBus, "attacked", 1)
	assert_eq(player.staff.hits, 1)


func test_a_miss_still_shows_the_smear() -> void:
	var scene: Node3D = _spawn_scene()
	var player: PlayerBody = _armed_player(scene, 4)
	await wait_physics_frames(30)
	var input: Types.InputState = Types.InputState.new()
	input.attack_pressed = true
	InputRouter.override(input)
	await wait_physics_frames(3)
	var smear: MeshInstance3D = player.find_child("StaffSmear", true, false) as MeshInstance3D
	assert_gt((smear.mesh as ImmediateMesh).get_surface_count(), 0)
	assert_eq(player.staff.hits, 0)


func test_camera_and_aim_reach_well_above_the_horizon() -> void:
	var scene: Node3D = _spawn_scene()
	var player: PlayerBody = _armed_player(scene, 4)
	await wait_physics_frames(30)
	var camera: Camera3D = scene.get_viewport().get_camera_3d()
	var height: float = camera.global_position.y
	var input: Types.InputState = Types.InputState.new()
	input.cam_delta = Vector2(0.0, -10.0)
	InputRouter.override(input)
	await wait_physics_frames(2)
	input.cam_delta = Vector2.ZERO
	await wait_physics_frames(30)
	assert_almost_eq(asin(-camera.global_basis.z.y), -Cfg.Camera.PITCH_MIN, 0.01)
	assert_gt(camera.global_position.y, player.global_position.y, "not in the floor")
	assert_lt(camera.global_position.y, height)
	var point: Vector3 = player.staff_aim()["point"]
	assert_gt(point.y, player.global_position.y + 1.5)
	var screen: Rect2 = scene.get_viewport().get_visible_rect()
	assert_true(screen.has_point(camera.unproject_position(point)), "crosshair on screen")
