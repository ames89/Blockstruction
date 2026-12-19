extends GutTest

const WORLD_SCENE: PackedScene = preload("res://src/world/voxel_world.tscn")
const FLOOR_TOP: int = 8  ## solid blocks fill y 0..7, so the surface is at y = 8
const SPHERE_RADIUS: float = 0.5
const DROP_HEIGHT: float = 14.0

var world: VoxelWorld


func before_each() -> void:
	world = WORLD_SCENE.instantiate()
	add_child_autofree(world)
	world.grid.fill_box(Vector3i(0, 0, 0), Vector3i(31, FLOOR_TOP - 1, 31), Types.BlockId.STONE)
	world.build_all()


func _drop_sphere(x: float, z: float) -> RigidBody3D:
	var body: RigidBody3D = RigidBody3D.new()
	var shape: CollisionShape3D = CollisionShape3D.new()
	var sphere: SphereShape3D = SphereShape3D.new()
	sphere.radius = SPHERE_RADIUS
	shape.shape = sphere
	body.add_child(shape)
	body.can_sleep = false  # a sleeping body would not notice the floor changing
	body.position = Vector3(x, DROP_HEIGHT, z)
	add_child_autofree(body)
	return body


func test_builds_a_node_pair_per_chunk() -> void:
	assert_eq(world.chunk_count(), world.grid.chunk_coords().size())
	assert_gt(world.chunk_count(), 0)


func test_sphere_rests_on_the_terrain() -> void:
	var body: RigidBody3D = _drop_sphere(16.5, 16.5)
	await wait_physics_frames(180)
	assert_almost_eq(body.position.y, FLOOR_TOP + SPHERE_RADIUS, 0.1)
	assert_lt(body.linear_velocity.length(), 0.5)


func test_sphere_does_not_fall_through_chunk_borders() -> void:
	# x = 16 and z = 16 are chunk borders.
	var body: RigidBody3D = _drop_sphere(16.0, 16.0)
	await wait_physics_frames(180)
	assert_gt(body.position.y, FLOOR_TOP)


func test_breaking_blocks_rebuilds_collision() -> void:
	var body: RigidBody3D = _drop_sphere(16.5, 16.5)
	await wait_physics_frames(180)
	assert_gt(body.position.y, FLOOR_TOP)
	for z: int in range(15, 18):
		for x: int in range(15, 18):
			world.set_block(Vector3i(x, FLOOR_TOP - 1, z), Types.BlockId.AIR)
	await wait_physics_frames(60)
	assert_almost_eq(body.position.y, FLOOR_TOP - 1 + SPHERE_RADIUS, 0.1)
