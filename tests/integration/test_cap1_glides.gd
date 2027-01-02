extends GutTest
## Glides of the map with 25 voxels: from CP3 to U1 and the crossing of the canyon.

const VOXELS: int = 25
const MAX_FRAMES: int = 600

var world: VoxelWorld
var player: PlayerBody
var input: Types.InputState
var updrafts: Dictionary[String, UpdraftArea] = {}


func before_all() -> void:
	world = VoxelWorld.new()
	world.grid.load_from(BuildCap1.VOXELS_PATH)
	add_child(world)
	world.build_all()
	for entity: Dictionary in Cap1Entities.from_grid(world.grid):
		if entity["kind"] != "updraft":
			continue
		var area: UpdraftArea = UpdraftArea.new()
		var base: Vector3 = entity["base"]
		var id: String = entity["id"]
		area.radius = entity["radius"]
		area.height = entity["height"]
		area.position = base + Vector3.UP * area.height * 0.5
		world.add_child(area)
		updrafts[id] = area


func after_all() -> void:
	world.free()


func before_each() -> void:
	Game.reset()
	Game.bag.add(Types.VoxelKind.GENERIC, VOXELS)
	Game.set_flag("glider_unlocked", true)
	player = (load("res://src/player/player.tscn") as PackedScene).instantiate()
	add_child_autofree(player)
	input = Types.InputState.new()
	InputRouter.override(input)


func after_each() -> void:
	InputRouter.clear_override()
	Game.reset()


## Rolls east from `from`, jumps at `edge_x` and opens the wings.
func _launch(from: Vector3, edge_x: float) -> void:
	player.respawn_at(from + Vector3.UP * 0.6)
	await wait_physics_frames(20)
	input.move = Vector2.RIGHT
	for _frame: int in MAX_FRAMES:
		await wait_physics_frames(1)
		if player.global_position.x > edge_x:
			break
	input.jump_held = true
	input.jump_pressed = true
	await wait_physics_frames(18)
	input.jump_pressed = true
	await wait_physics_frames(3)
	assert_eq(player.motor.state, PlayerMotor.State.GLIDE)


func test_cp3_ramp_glides_straight_into_u1() -> void:
	await _launch(Vector3(182, 20, 92), 189.2)
	for _frame: int in MAX_FRAMES:
		if player.motor.is_in_updraft() or player.is_on_floor():
			break
		await wait_physics_frames(1)
	assert_true(player.motor.is_in_updraft())


func test_cp4_ramp_glides_straight_into_u4() -> void:
	await _launch(Vector3(198, 20, 64), 207.2)
	for _frame: int in MAX_FRAMES:
		if player.motor.is_in_updraft() or player.global_position.y < 10.0:
			break
		await wait_physics_frames(1)
	assert_true(player.motor.is_in_updraft())


## Steers to each current, rides it up and goes on to the mesa.
func test_the_canyon_can_be_crossed() -> void:
	await _launch(Vector3(198, 20, 64), 207.2)
	for id: String in ["U4", "U5", "U6"]:
		var area: UpdraftArea = updrafts[id]
		var top: float = area.position.y + area.height * 0.5
		for _frame: int in MAX_FRAMES:
			_steer(area.position)
			await wait_physics_frames(1)
			var at: Vector3 = player.global_position
			var aside: float = Vector2(at.x - area.position.x, at.z - area.position.z).length()
			if aside < area.radius and at.y > top - 3.0:
				break
		gut.p("%s: %s, %.2f s left" % [id, player.global_position, player.motor.glider.time_left])
	for _frame: int in MAX_FRAMES:
		_steer(Vector3(250, 26, 64))
		await wait_physics_frames(1)
		if player.is_on_floor() or player.global_position.y < 10.0:
			break
	gut.p("landed: %s, %.2f s left" % [player.global_position, player.motor.glider.time_left])
	assert_gt(player.global_position.x, 247.0, "room to spare past the cliff")
	assert_gt(player.global_position.y, 26.0)


## Optional detour of the south strip: from current to current up to the prize.
func test_the_glide_challenge_can_be_done() -> void:
	var start: Vector3 = updrafts["U11"].position
	await _launch(Vector3(start.x - 9.0, 20.0, start.z), start.x - 4.0)
	for id: String in ["U11", "U12", "U13"]:
		var area: UpdraftArea = updrafts[id]
		var top: float = area.position.y + area.height * 0.5
		for _frame: int in MAX_FRAMES:
			_steer(area.position)
			await wait_physics_frames(1)
			var at: Vector3 = player.global_position
			var aside: float = Vector2(at.x - area.position.x, at.z - area.position.z).length()
			if at.y > top - 5.0 and aside < 2.0 * area.radius:
				break
		gut.p("%s: %s, %.2f s left" % [id, player.global_position, player.motor.glider.time_left])
	var goal: Vector3 = Vector3(BuildCap1.GLIDE_GOAL) + Vector3(0.5, 1.0, 0.5)
	for _frame: int in MAX_FRAMES:
		_steer(goal)
		await wait_physics_frames(1)
		if player.is_on_floor():
			break
	assert_almost_eq(player.global_position.y, goal.y + 0.5, 0.6)
	var off: Vector3 = player.global_position - goal
	assert_lt(Vector2(off.x, off.z).length(), 5.0, str(player.global_position))


func _steer(target: Vector3) -> void:
	var to: Vector3 = target - player.global_position
	input.move = Vector2(to.x, to.z).normalized()
