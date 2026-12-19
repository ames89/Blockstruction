extends GutTest

var grid: VoxelGrid


func before_each() -> void:
	grid = VoxelGrid.new()


func _faces(chunk: Vector3i = Vector3i.ZERO) -> int:
	var surfaces: Array[Array] = ChunkMesher.build(grid, chunk)
	return ChunkMesher.face_count(surfaces[0]) + ChunkMesher.face_count(surfaces[1])


func test_empty_chunk_has_no_mesh() -> void:
	var surfaces: Array[Array] = ChunkMesher.build(grid, Vector3i(2, 2, 2))
	assert_true(surfaces[0].is_empty())
	assert_true(surfaces[1].is_empty())


func test_one_block_has_six_faces() -> void:
	grid.set_block(Vector3i(5, 5, 5), Types.BlockId.STONE)
	assert_eq(_faces(), 6)


func test_two_adjacent_blocks_have_ten_faces() -> void:
	grid.set_block(Vector3i(5, 5, 5), Types.BlockId.STONE)
	grid.set_block(Vector3i(6, 5, 5), Types.BlockId.STONE)
	assert_eq(_faces(), 10)


func test_faces_between_chunks_are_culled() -> void:
	var edge: int = Cfg.World.CHUNK - 1
	grid.set_block(Vector3i(edge, 5, 5), Types.BlockId.STONE)
	grid.set_block(Vector3i(edge + 1, 5, 5), Types.BlockId.STONE)
	assert_eq(_faces(Vector3i(0, 0, 0)), 5)
	assert_eq(_faces(Vector3i(1, 0, 0)), 5)


func test_world_boundary_face_is_culled() -> void:
	grid.set_block(Vector3i(0, 0, 0), Types.BlockId.BASALT)
	assert_eq(_faces(), 3)


func test_emissive_blocks_go_to_second_surface() -> void:
	grid.set_block(Vector3i(5, 5, 5), Types.BlockId.CRYSTAL)
	grid.set_block(Vector3i(9, 5, 5), Types.BlockId.STONE)
	var surfaces: Array[Array] = ChunkMesher.build(grid, Vector3i.ZERO)
	assert_eq(ChunkMesher.face_count(surfaces[ChunkMesher.SURFACE_OPAQUE]), 6)
	assert_eq(ChunkMesher.face_count(surfaces[ChunkMesher.SURFACE_EMISSIVE]), 6)


func test_arrays_are_consistent_and_uvs_inside_atlas() -> void:
	grid.set_block(Vector3i(5, 5, 5), Types.BlockId.GRASS)
	var arrays: Array = ChunkMesher.build(grid, Vector3i.ZERO)[0]
	var positions: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	var colors: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	assert_eq(positions.size(), 24)
	assert_eq(uvs.size(), 24)
	assert_eq(colors.size(), 24)
	assert_eq(normals.size(), 24)
	for uv: Vector2 in uvs:
		assert_between(uv.x, 0.0, 1.0)
		assert_between(uv.y, 0.0, 1.0)


func test_triangles_wind_clockwise_seen_from_outside() -> void:
	grid.set_block(Vector3i(5, 5, 5), Types.BlockId.STONE)
	var arrays: Array = ChunkMesher.build(grid, Vector3i.ZERO)[0]
	var positions: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	for t: int in indices.size() / 3:
		var a: Vector3 = positions[indices[t * 3]]
		var b: Vector3 = positions[indices[t * 3 + 1]]
		var c: Vector3 = positions[indices[t * 3 + 2]]
		# Godot front faces are clockwise: (b-a) x (c-a) points inward.
		var cross: Vector3 = (b - a).cross(c - a)
		assert_lt(cross.dot(normals[indices[t * 3]]), 0.0)


func test_ambient_occlusion_darkens_a_corner_next_to_a_wall() -> void:
	grid.set_block(Vector3i(5, 5, 5), Types.BlockId.STONE)
	grid.set_block(Vector3i(6, 6, 5), Types.BlockId.STONE)
	var arrays: Array = ChunkMesher.build(grid, Vector3i.ZERO)[0]
	var colors: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	var darkest: float = 1.0
	for color: Color in colors:
		darkest = minf(darkest, color.r)
	assert_lt(darkest, 1.0)
	assert_gte(darkest, Cfg.Mesher.AO_LEVELS[Cfg.Mesher.AO_LEVELS.size() - 1])
