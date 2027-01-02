class_name StaggerBar
extends Node3D
## The stagger bar over an enemy. Only shown while it holds something.

var _back: MeshInstance3D = null
var _fill: MeshInstance3D = null


func _ready() -> void:
	_back = _quad(Cfg.Parry.BAR_BACK_COLOR, 0)
	_fill = _quad(Cfg.Parry.BAR_FILL_COLOR, 1)
	visible = false


func show_meter(meter: StaggerMeter) -> void:
	visible = meter.value > 0.0
	if not visible:
		return
	var width: float = Cfg.Parry.BAR_WIDTH * meter.ratio()
	var quad: QuadMesh = _fill.mesh as QuadMesh
	quad.size.x = width
	quad.center_offset.x = (width - Cfg.Parry.BAR_WIDTH) * 0.5
	var color: Color = Cfg.Parry.BAR_FILL_COLOR
	if meter.is_staggered():
		color = Cfg.Parry.BAR_STAGGERED_COLOR
	(quad.material as StandardMaterial3D).albedo_color = color


func _quad(color: Color, priority: int) -> MeshInstance3D:
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_color = color
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.no_depth_test = true
	material.render_priority = priority
	var quad: QuadMesh = QuadMesh.new()
	quad.size = Vector2(Cfg.Parry.BAR_WIDTH, Cfg.Parry.BAR_HEIGHT)
	quad.material = material
	var mesh: MeshInstance3D = MeshInstance3D.new()
	mesh.mesh = quad
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mesh)
	return mesh
