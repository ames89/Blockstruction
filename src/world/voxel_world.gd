class_name VoxelWorld
extends Node3D
## Draws and collides a VoxelGrid: one MeshInstance3D and one StaticBody3D per chunk.

signal chunk_rebuilt(chunk: Vector3i)

const ATLAS_PATH: String = Cfg.Atlas.PATH
const GROUP: StringName = &"voxel_world"
const OPAQUE_SHADER_PATH: String = "res://src/world/voxel.gdshader"
const EMISSIVE_SHADER_PATH: String = "res://src/world/voxel_emissive.gdshader"

var grid: VoxelGrid = VoxelGrid.new()
var _block_damage: BlockDamage
var _crack_nodes: Dictionary[Vector3i, MeshInstance3D] = {}
## Built once and shared: every staff hit asks for a crack and a spark.
var _crack_mesh: ArrayMesh
var _crack_materials: Dictionary[int, StandardMaterial3D] = {}
var _spark_mesh: BoxMesh

var _opaque_material: ShaderMaterial
var _emissive_material: ShaderMaterial
var _chunk_nodes: Dictionary[Vector3i, ChunkNodes] = {}


class ChunkNodes:
	var mesh_instance: MeshInstance3D
	var body: StaticBody3D


class ChunkData:
	var arrays: Array[Array] = []
	var boxes: Array[AABB] = []


func _init() -> void:
	_block_damage = BlockDamage.new(grid)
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
	for p: Vector3i in _crack_nodes.keys():
		if grid.get_block(p) == Types.BlockId.AIR or _block_damage.crack_level(p, Game.time) == 0:
			_remove_crack(p)


func _ready() -> void:
	add_to_group(GROUP)


func get_block_damage() -> BlockDamage:
	return _block_damage


func refresh_block_crack(at: Vector3i, level: int) -> void:
	if level <= 0:
		_remove_crack(at)
		return
	var crack: MeshInstance3D = _crack_nodes.get(at)
	if crack == null:
		crack = MeshInstance3D.new()
		crack.name = "Crack_%d_%d_%d" % [at.x, at.y, at.z]
		crack.mesh = _get_crack_mesh()
		crack.position = Vector3(at) + Vector3.ONE * 0.5
		crack.material_override = _get_crack_material(level)
		add_child(crack)
		_crack_nodes[at] = crack
	else:
		crack.material_override = _get_crack_material(level)


func show_impact_spark(at: Vector3i) -> void:
	var spark: MeshInstance3D = MeshInstance3D.new()
	spark.mesh = _get_spark_mesh()
	spark.position = Vector3(at) + Vector3.ONE * 0.5
	add_child(spark)
	var timer: SceneTreeTimer = get_tree().create_timer(Cfg.Blocks.SPARK_TIME)
	timer.timeout.connect(spark.queue_free)


func _get_crack_mesh() -> ArrayMesh:
	if _crack_mesh == null:
		_crack_mesh = ArrayMesh.new()
		_crack_mesh.add_surface_from_arrays(
			Mesh.PRIMITIVE_TRIANGLES, ChunkMesher.crack_cube_arrays(Cfg.Atlas.CRACK_OVERLAY_SIZE)
		)
	return _crack_mesh


func _get_crack_material(level: int) -> StandardMaterial3D:
	if not _crack_materials.has(level):
		_crack_materials[level] = _crack_material(level)
	return _crack_materials[level]


func _get_spark_mesh() -> BoxMesh:
	if _spark_mesh != null:
		return _spark_mesh
	_spark_mesh = BoxMesh.new()
	_spark_mesh.size = Vector3.ONE * Cfg.Blocks.SPARK_SIZE
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_color = Cfg.Blocks.SPARK_COLOR
	material.emission_enabled = true
	material.emission = Cfg.Blocks.SPARK_COLOR
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_spark_mesh.material = material
	return _spark_mesh


func _remove_crack(at: Vector3i) -> void:
	var crack: MeshInstance3D = _crack_nodes.get(at)
	if crack == null:
		return
	crack.queue_free()
	_crack_nodes.erase(at)


func _crack_material(level: int) -> StandardMaterial3D:
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_texture = load(ATLAS_PATH)
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.albedo_color = Color(1.0, 1.0, 1.0, Cfg.Atlas.CRACK_OVERLAY_ALPHA)
	var tile: int = Cfg.Atlas.CRACK_FIRST_TILE + clampi(level, 1, Cfg.Atlas.CRACK_LEVELS) - 1
	material.uv1_scale = Vector3(1.0 / Cfg.Atlas.COLUMNS, 1.0 / Cfg.Atlas.ROWS, 1.0)
	material.uv1_offset = Vector3(
		float(tile % Cfg.Atlas.COLUMNS) / Cfg.Atlas.COLUMNS,
		float(tile / Cfg.Atlas.COLUMNS) / Cfg.Atlas.ROWS,
		0.0
	)
	return material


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


func _make_material(emissive: bool) -> ShaderMaterial:
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = load(EMISSIVE_SHADER_PATH if emissive else OPAQUE_SHADER_PATH)
	material.set_shader_parameter(&"atlas", load(ATLAS_PATH))
	material.set_shader_parameter(&"soft_edge", Cfg.Camera.CUTAWAY_SOFT_EDGE)
	material.set_shader_parameter(&"min_alpha", Cfg.Camera.CUTAWAY_MIN_ALPHA)
	return material


## Dithers away the blocks between the camera and `target`, above `floor_y`.
func set_cutaway(target: Vector3, floor_y: float, radius: float) -> void:
	for material: ShaderMaterial in [_opaque_material, _emissive_material]:
		material.set_shader_parameter(&"cut_target", target)
		material.set_shader_parameter(&"cut_floor", floor_y)
		material.set_shader_parameter(&"cut_radius", radius)
		material.set_shader_parameter(&"cut_margin", Cfg.Player.RADIUS)
		material.set_shader_parameter(&"cut_face_margin", Cfg.Camera.CUTAWAY_FACE_MARGIN)
