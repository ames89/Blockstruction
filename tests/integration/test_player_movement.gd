extends GutTest

const PLAYER_SCENE: PackedScene = preload("res://src/player/player.tscn")
const FLAT: PackedScene = preload("res://tests/scenes/flat.tscn")
const STEPS: PackedScene = preload("res://tests/scenes/steps.tscn")
const SHAFT: PackedScene = preload("res://tests/scenes/shaft.tscn")
const GAP: PackedScene = preload("res://tests/scenes/gap.tscn")
const WALLS: PackedScene = preload("res://tests/scenes/walls.tscn")
const REST_Y: float = 0.5  ## center height when standing on y = 0

var player: PlayerBody
var input: Types.InputState


func before_each() -> void:
	input = Types.InputState.new()
	InputRouter.override(input)


func after_each() -> void:
	InputRouter.clear_override()


func _spawn(level: PackedScene, at: Vector3) -> void:
	add_child_autofree(level.instantiate())
	await wait_physics_frames(2)  # CSG builds its collision late
	player = PLAYER_SCENE.instantiate()
	player.position = at
	add_child_autofree(player)
	await wait_physics_frames(10)


func _press_jump() -> void:
	input.jump_pressed = true
	input.jump_held = true


func test_rolls_on_flat_ground() -> void:
	await _spawn(FLAT, Vector3(0.0, REST_Y, 0.0))
	assert_eq(player.motor.state, PlayerMotor.State.GROUND)
	input.move = Vector2(1.0, 0.0)
	await wait_physics_frames(120)
	assert_almost_eq(player.velocity.x, 8.5, 8.5 * 0.05)
	assert_almost_eq(player.position.y, REST_Y, 0.05)
	assert_eq(player.motor.state, PlayerMotor.State.GROUND)


func test_jump_and_land() -> void:
	await _spawn(FLAT, Vector3(0.0, REST_Y, 0.0))
	watch_signals(EventBus)
	_press_jump()
	var top: float = 0.0
	for _i: int in 90:
		await wait_physics_frames(1)
		top = maxf(top, player.position.y - REST_Y)
	assert_almost_eq(top, 1.85, 1.85 * 0.05)
	assert_signal_emit_count(EventBus, "jumped", 1)
	assert_signal_emit_count(EventBus, "landed", 1)


func _roll_into_step(lane_z: float) -> void:
	await _spawn(STEPS, Vector3(0.0, REST_Y, lane_z))
	input.move = Vector2(1.0, 0.0)
	await wait_physics_frames(60)


func test_climbs_a_step_of_one() -> void:
	await _roll_into_step(0.0)
	assert_almost_eq(player.position.y, 1.0 + REST_Y, 0.05)
	assert_gt(player.position.x, 5.0)


func test_does_not_climb_a_step_of_two() -> void:
	await _roll_into_step(6.0)
	assert_almost_eq(player.position.y, REST_Y, 0.05)
	assert_lt(player.position.x, 4.0)


func test_does_not_climb_a_step_of_three() -> void:
	await _roll_into_step(12.0)
	assert_almost_eq(player.position.y, REST_Y, 0.05)
	assert_lt(player.position.x, 4.0)


func test_climbs_the_shaft_with_wall_jumps() -> void:
	await _spawn(SHAFT, Vector3(0.0, REST_Y, 0.0))
	watch_signals(EventBus)
	var side: float = 1.0
	input.move = Vector2(side, 0.0)
	_press_jump()
	var seen: int = 0
	for _i: int in 600:
		await wait_physics_frames(1)
		var wall_jumps: int = get_signal_emit_count(EventBus, "wall_jumped")
		if wall_jumps > seen:
			seen = wall_jumps
			side = -side
			input.move = Vector2(side, 0.0)
		if player.position.y > 10.0 + REST_Y:
			break
		# Press again as soon as the other wall is touched.
		if (
			player.motor.state != PlayerMotor.State.GROUND
			and player.get_slide_collision_count() > 0
		):
			_press_jump()
	var jumps: int = get_signal_emit_count(EventBus, "jumped") + seen
	assert_gt(player.position.y, 10.0 + REST_Y, "reaches the top")
	assert_lt(jumps, 8)


func test_wall_slide_speed() -> void:
	await _spawn(SHAFT, Vector3(0.9, 8.0, 0.0))
	input.move = Vector2(1.0, 0.0)
	await wait_physics_frames(40)
	assert_eq(player.motor.state, PlayerMotor.State.WALL_SLIDE)
	assert_almost_eq(player.velocity.y, -3.5, 3.5 * 0.05)


func test_rolling_into_the_gap_dies_below() -> void:
	await _spawn(GAP, Vector3(-1.0, REST_Y, 0.0))
	watch_signals(EventBus)
	input.move = Vector2(1.0, 0.0)
	await wait_physics_frames(120)
	assert_signal_emitted_with_parameters(EventBus, "died", ["fall"])
	assert_signal_emit_count(EventBus, "died", 1)
	assert_eq(player.motor.state, PlayerMotor.State.DEAD)


func test_pound_bounces_on_the_floor() -> void:
	await _spawn(FLAT, Vector3(0.0, 6.0, 0.0))
	watch_signals(EventBus)
	input.pound_pressed = true
	await wait_physics_frames(30)
	assert_signal_emit_count(EventBus, "pounded", 1)


func test_never_goes_through_a_wall_at_full_speed() -> void:
	await _spawn(WALLS, Vector3(0.0, 3.0, 0.0))
	var directions: Array[Vector3] = [
		Vector3.LEFT, Vector3.RIGHT, Vector3.UP, Vector3.DOWN, Vector3.FORWARD, Vector3.BACK
	]
	for direction: Vector3 in directions:
		player.motor.reset()
		player.position = Vector3(0.0, 3.0, 0.0)
		for _i: int in 20:
			player.motor.velocity = direction * 30.0
			await wait_physics_frames(1)
			var offset: Vector3 = player.position - Vector3(0.0, 3.0, 0.0)
			assert_lt(absf(offset.x), 2.6, "x %s" % direction)
			assert_lt(absf(offset.y), 2.6, "y %s" % direction)
			assert_lt(absf(offset.z), 2.6, "z %s" % direction)


func test_the_face_rolls_with_the_ball() -> void:
	var scene: Node3D = (load("res://tests/scenes/movement.tscn") as PackedScene).instantiate()
	add_child_autofree(scene)
	var player: PlayerBody = scene.get_node("Player") as PlayerBody
	var face: Node3D = player.find_child("Face", true, false) as Node3D
	await wait_physics_frames(1)
	var before: Basis = face.global_basis
	var input: Types.InputState = Types.InputState.new()
	input.move = Vector2(1.0, 0.0)
	InputRouter.override(input)
	await wait_physics_frames(10)
	InputRouter.clear_override()
	assert_false(face.global_basis.is_equal_approx(before))


## Pushes into a voxel wall while falling and returns the motor state.
func _fall_against(block: int) -> PlayerMotor.State:
	var world: VoxelWorld = preload("res://src/world/voxel_world.tscn").instantiate() as VoxelWorld
	add_child_autofree(world)
	for y: int in range(0, 12):
		for z: int in range(0, 3):
			world.grid.set_block(Vector3i(3, y, z), block)
	world.build_all()
	player = PLAYER_SCENE.instantiate()
	player.position = Vector3(2.4, 9.0, 1.5)
	add_child_autofree(player)
	input.move = Vector2(1.0, 0.0)
	await wait_physics_frames(30)
	return player.motor.state


func test_stone_wall_can_be_grabbed() -> void:
	assert_eq(await _fall_against(Types.BlockId.STONE), PlayerMotor.State.WALL_SLIDE)


func test_basalt_wall_cannot_be_grabbed() -> void:
	assert_eq(await _fall_against(Types.BlockId.BASALT), PlayerMotor.State.AIR)
