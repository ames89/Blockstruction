extends Node3D
## The far tower to the east. Boxes with no collision and no fog.


func _ready() -> void:
	position = Cfg.Aguja.POSITION
	var body: StandardMaterial3D = _material(Cfg.Aguja.COLOR)
	var line: StandardMaterial3D = _material(Cfg.Aguja.LINE_COLOR)
	line.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var total: float = 0.0
	for i: int in Cfg.Aguja.FLOORS:
		total += pow(Cfg.Aguja.SHRINK, i)
	var bottom: float = 0.0
	for i: int in Cfg.Aguja.FLOORS:
		var shrink: float = pow(Cfg.Aguja.SHRINK, i)
		var width: float = Cfg.Aguja.WIDTH * shrink
		var height: float = Cfg.Aguja.HEIGHT * shrink / total
		_box(Vector3(width, height, width), Vector3(0.0, bottom + height * 0.5, 0.0), body)
		_lines(width, height, bottom, line)
		bottom += height


## A glowing ring at the bottom of the floor and vertical lines on its faces.
func _lines(width: float, height: float, bottom: float, material: Material) -> void:
	var thick: float = Cfg.Aguja.LINE_WIDTH
	var out: float = width + thick
	_box(Vector3(out, thick, out), Vector3(0.0, bottom + thick * 0.5, 0.0), material)
	var middle: float = bottom + height * 0.5
	for i: int in Cfg.Aguja.LINES_PER_FACE:
		var side: float = width * ((i + 1.0) / (Cfg.Aguja.LINES_PER_FACE + 1.0) - 0.5)
		_box(Vector3(out, height, thick), Vector3(0.0, middle, side), material)
		_box(Vector3(thick, height, out), Vector3(side, middle, 0.0), material)


func _box(size: Vector3, at: Vector3, material: Material) -> void:
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = size
	mesh.material = material
	var node: MeshInstance3D = MeshInstance3D.new()
	node.mesh = mesh
	node.position = at
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)


func _material(color: Color) -> StandardMaterial3D:
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_color = color
	material.disable_fog = true
	return material
