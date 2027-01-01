extends Node3D
## Look around the baked chapter 1 with its entities as markers (T08).
## Click captures the mouse, WASD moves, Shift goes faster, G shows a 16 m grid.
## `-- --view=spawn|puesto7|hangar|arena|overlook|bridge|pit|glide` starts at a fixed point.

const SPEED: float = 14.0
const FAST_SPEED: float = 60.0
const GRID_STEP: int = 16
const GRID_LIFT: float = 0.1
const MARKER_SIZE: float = 0.6
const LABEL_LIFT: float = 1.3
const LABEL_RANGE: float = 60.0
const DEFAULT_VIEW: String = "spawn"
## Camera position and the point it looks at.
const VIEWS: Dictionary[String, Array] = {
	"spawn": [Vector3(18.0, 19.0, 64.0), Vector3(62.0, 24.0, 64.0)],
	"puesto7": [Vector3(80.0, 36.0, 56.0), Vector3(90.0, 20.0, 36.0)],
	"hangar": [Vector3(148.0, 32.0, 92.0), Vector3(176.0, 22.0, 92.0)],
	"overlook": [Vector3(294.5, 29.0, 64.0), Vector3(900.0, 200.0, 64.0)],
	"bridge": [Vector3(250.0, 38.0, 34.0), Vector3(262.0, 22.0, 10.0)],
	"arena": [Vector3(247.0, 46.0, 64.0), Vector3(276.0, 26.0, 64.0)],
	"pit": [Vector3(128.0, 46.0, 136.0), Vector3(102.0, 20.0, 158.0)],
	"glide": [Vector3(142.0, 50.0, 184.0), Vector3(174.0, 24.0, 160.0)],
}
const COLORS: Dictionary[String, Color] = {
	"spawn": Color.WHITE,
	"checkpoint": Color.LIME,
	"voxel": Color.YELLOW,
	"enemy": Color.RED,
	"updraft": Color.SKY_BLUE,
	"chapa": Color.MAGENTA,
	"trigger": Color.WHITE,
	"kill_volume": Color.DARK_RED,
}
const OTHER_COLOR: Color = Color.ORANGE

var _look: Vector2 = Vector2.ZERO  ## yaw, pitch
var _ground_grid: MeshInstance3D = null

@onready var _world: VoxelWorld = $VoxelWorld
@onready var _camera: Camera3D = $Camera3D


func _ready() -> void:
	var start: int = Time.get_ticks_msec()
	_world.grid.load_from(BuildCap1.VOXELS_PATH)
	_world.build_all()
	print("cap1: cargado y armado en %d ms" % (Time.get_ticks_msec() - start))
	for entity: Dictionary in Cap1Entities.from_grid(_world.grid):
		_mark(entity)
	_camera.far = Cfg.Aguja.CAMERA_FAR
	show_view(Debug.get_arg("view", DEFAULT_VIEW))


func show_view(view: String) -> void:
	var points: Array = VIEWS.get(view, VIEWS[DEFAULT_VIEW])
	var from: Vector3 = points[0]
	var to: Vector3 = points[1]
	_camera.position = from
	_camera.look_at(to)
	_look = Vector2(_camera.rotation.y, _camera.rotation.x)


func _physics_process(delta: float) -> void:
	var input: Types.InputState = InputRouter.read()
	_look += Vector2(input.cam_delta.x, -input.cam_delta.y)
	_look.y = clampf(_look.y, -PI * 0.49, PI * 0.49)
	_camera.rotation = Vector3(_look.y, _look.x, 0.0)
	var speed: float = FAST_SPEED if input.dash_held else SPEED
	_camera.position += _camera.basis * Vector3(input.move.x, 0.0, input.move.y) * speed * delta


func _unhandled_key_input(event: InputEvent) -> void:
	var key: InputEventKey = event as InputEventKey
	if key != null and key.pressed and not key.echo and key.physical_keycode == KEY_G:
		_toggle_grid()


func _toggle_grid() -> void:
	if _ground_grid == null:
		_ground_grid = _build_grid()
		add_child(_ground_grid)
	else:
		_ground_grid.visible = not _ground_grid.visible


## Lines over the terrain every GRID_STEP blocks.
func _build_grid() -> MeshInstance3D:
	var points: PackedVector3Array = PackedVector3Array()
	for x: int in range(GRID_STEP, Cfg.World.SIZE_X, GRID_STEP):
		for z: int in Cfg.World.SIZE_Z:
			var y: float = _world.grid.ground_at(x, z) + GRID_LIFT
			points.append_array([Vector3(x, y, z), Vector3(x, y, z + 1)])
	for z: int in range(GRID_STEP, Cfg.World.SIZE_Z, GRID_STEP):
		for x: int in Cfg.World.SIZE_X:
			var y: float = _world.grid.ground_at(x, z) + GRID_LIFT
			points.append_array([Vector3(x, y, z), Vector3(x + 1, y, z)])
	return _line_node(points, Color.WHITE)


func _mark(entity: Dictionary) -> void:
	var kind: String = entity["kind"]
	var color: Color = COLORS.get(kind, OTHER_COLOR)
	var id: String = entity.get("id", kind)
	if entity.has("box"):
		var box: AABB = entity["box"]
		_mark_box(box, color, id)
	elif kind == "updraft":
		var base: Vector3 = entity["base"]
		var height: float = entity["height"]
		var column: CylinderMesh = CylinderMesh.new()
		column.top_radius = entity["radius"]
		column.bottom_radius = column.top_radius
		column.height = height
		_add_mesh(column, base + Vector3.UP * height * 0.5, Color(color, 0.3))
		_add_label(id, base + Vector3.UP * LABEL_LIFT, color)
	elif entity.has("center"):
		var center: Vector3 = entity["center"]
		var r: float = entity.get("r", entity.get("radius", 0.0))
		_mark_box(AABB(center - Vector3.ONE * r, Vector3.ONE * r * 2.0), color, id)
	else:
		var pos: Vector3 = entity["pos"]
		var cube: BoxMesh = BoxMesh.new()
		cube.size = Vector3.ONE * MARKER_SIZE
		_add_mesh(cube, pos, color)
		_add_label(id, pos + Vector3.UP * LABEL_LIFT, color)


func _mark_box(box: AABB, color: Color, id: String) -> void:
	var points: PackedVector3Array = PackedVector3Array()
	for i: int in 8:
		for j: int in range(i + 1, 8):
			var a: Vector3 = box.get_endpoint(i)
			var b: Vector3 = box.get_endpoint(j)
			if int(a.x != b.x) + int(a.y != b.y) + int(a.z != b.z) == 1:
				points.append_array([a, b])
	add_child(_line_node(points, color))
	_add_label(id, box.get_center(), color)


func _line_node(points: PackedVector3Array, color: Color) -> MeshInstance3D:
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	var mesh: ArrayMesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_LINES, arrays)
	var node: MeshInstance3D = MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = _flat_material(color)
	return node


func _add_mesh(mesh: Mesh, at: Vector3, color: Color) -> void:
	var node: MeshInstance3D = MeshInstance3D.new()
	node.mesh = mesh
	node.position = at
	node.material_override = _flat_material(color)
	add_child(node)


func _add_label(text: String, at: Vector3, color: Color) -> void:
	var label: Label3D = Label3D.new()
	label.text = text
	label.position = at
	label.modulate = color
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.visibility_range_end = LABEL_RANGE
	add_child(label)


func _flat_material(color: Color) -> StandardMaterial3D:
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_color = color
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	if color.a < 1.0:
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return material
