class_name VoxelWorld
extends Node3D
## Draws and collides a VoxelGrid: one MeshInstance3D and one StaticBody3D per chunk.

signal chunk_rebuilt(chunk: Vector3i)

const ATLAS_PATH: String = Cfg.Atlas.PATH

var grid: VoxelGrid = VoxelGrid.new()

var _opaque_material: StandardMaterial3D
var _emissive_material: StandardMaterial3D
var _chunk_nodes: Dictionary[Vector3i, ChunkNodes] = {}


class ChunkNodes:
	var mesh_instance: MeshInstance3D
	var body: StaticBody3D


class ChunkData:
	var arrays: Array[Array] = []
	var boxes: Array[AABB] = []


func _init() -> void:
	_opaque_material = _make_material(false)
	_emissive_material = _make_material(true)


func _physics_process(_delta: float) -> void:
	var dirty: Array[Vector3i] = grid.dirty_chunks()
	if dirty.is_empty():
		return
	var focus: Vector3 = Vector3.ZERO
	var camera: Camera3D = get_viewport().get_camera_3d()
	if camera != null:
		focus = camera.global_position
	dirty.sort_custom(
		func(a: Vector3i, b: Vector3i) -> bool:
			return (
				_chunk_center(a).distance_squared_to(focus)
				< _chunk_center(b).distance_squared_to(focus)
			)
	)
	for i: int in mini(dirty.size(), Cfg.Streaming.MAX_DIRTY_PER_FRAME):
		rebuild_chunk(dirty[i])
		grid.clear_dirty_chunk(dirty[i])


## Builds every chunk of the grid now, with worker threads for the meshing.
func build_all() -> void:
	BlockDefs.get_def(Types.BlockId.AIR)  # build shared tables before threads read them
	ChunkMesher.prepare()
	var chunks: Array[Vector3i] = grid.chunk_coords()
	var results: Array[ChunkData] = []
	results.resize(chunks.size())
	var job: Callable = func(i: int) -> void: results[i] = build_chunk_data(grid, chunks[i])
	var group: int = WorkerThreadPool.add_group_task(job, chunks.size(), -1, true)
	WorkerThreadPool.wait_for_group_task_completion(group)
	for i: int in chunks.size():
		_apply(chunks[i], results[i])
	grid.clear_dirty()


## Rebuilds mesh and collision of one chunk on the calling thread.
func rebuild_chunk(chunk: Vector3i) -> void:
	_apply(chunk, build_chunk_data(grid, chunk))
	chunk_rebuilt.emit(chunk)


func set_block(p: Vector3i, id: int) -> void:
	grid.set_block(p, id)


static func build_chunk_data(source: VoxelGrid, chunk: Vector3i) -> ChunkData:
	var data: ChunkData = ChunkData.new()
	data.arrays = ChunkMesher.build(source, chunk)
	data.boxes = ChunkCollider.build(source, chunk)
	return data


func chunk_count() -> int:
	return _chunk_nodes.size()


func _apply(chunk: Vector3i, data: ChunkData) -> void:
	var has_content: bool = not data.boxes.is_empty()
	if not has_content:
		_remove_chunk(chunk)
		return
	var nodes: ChunkNodes = _chunk_nodes.get(chunk)
	if nodes == null:
		nodes = _create_chunk(chunk)
	var mesh: ArrayMesh = ArrayMesh.new()
	for surface: int in data.arrays.size():
		var arrays: Array = data.arrays[surface]
		if arrays.is_empty():
			continue
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		mesh.surface_set_material(
			mesh.get_surface_count() - 1,
			_emissive_material if surface == ChunkMesher.SURFACE_EMISSIVE else _opaque_material
		)
	nodes.mesh_instance.mesh = mesh
	for child: Node in nodes.body.get_children():
		nodes.body.remove_child(child)
		child.queue_free()
	for box: AABB in data.boxes:
		var shape: BoxShape3D = BoxShape3D.new()
		shape.size = box.size
		var collision: CollisionShape3D = CollisionShape3D.new()
		collision.shape = shape
		collision.position = box.get_center()
		nodes.body.add_child(collision)


func _create_chunk(chunk: Vector3i) -> ChunkNodes:
	var nodes: ChunkNodes = ChunkNodes.new()
	var origin: Vector3 = Vector3(chunk * Cfg.World.CHUNK)
	nodes.mesh_instance = MeshInstance3D.new()
	nodes.mesh_instance.position = origin
	nodes.mesh_instance.name = "Mesh_%d_%d_%d" % [chunk.x, chunk.y, chunk.z]
	nodes.body = StaticBody3D.new()
	nodes.body.position = origin
	nodes.body.name = "Body_%d_%d_%d" % [chunk.x, chunk.y, chunk.z]
	add_child(nodes.mesh_instance)
	add_child(nodes.body)
	_chunk_nodes[chunk] = nodes
	return nodes


func _remove_chunk(chunk: Vector3i) -> void:
	var nodes: ChunkNodes = _chunk_nodes.get(chunk)
	if nodes == null:
		return
	nodes.mesh_instance.queue_free()
	nodes.body.queue_free()
	_chunk_nodes.erase(chunk)


func _chunk_center(chunk: Vector3i) -> Vector3:
	var half: float = Cfg.World.CHUNK * 0.5
	return Vector3(chunk * Cfg.World.CHUNK) + Vector3(half, half, half)


func _make_material(emissive: bool) -> StandardMaterial3D:
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_texture = load(ATLAS_PATH)
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	material.vertex_color_use_as_albedo = true
	if emissive:
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return material
