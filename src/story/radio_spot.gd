class_name RadioSpot
extends Usable
## A radio message in the world: a floating icon. Using it from close by plays
## the line; then the icon is gone.

var line_id: String = ""
var prompt: Dictionary[int, String] = {}  ## InputRouter.Device -> text, set by the level

var _time: float = 0.0
var _icon: Node3D = Node3D.new()
var _label: Label3D = Label3D.new()


func _ready() -> void:
	super()
	radius = Cfg.Story.RADIO_SPOT_RADIUS
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = Cfg.Story.RADIO_COLOR
	var size: float = Cfg.Story.RADIO_SPOT_SIZE
	var dot: SphereMesh = SphereMesh.new()
	dot.radius = size * 0.2
	dot.height = size * 0.4
	_add_part(dot, material)
	# Two rings around the dot read as a radio signal from any side.
	for ring: int in [1, 2]:
		var torus: TorusMesh = TorusMesh.new()
		torus.outer_radius = size * 0.35 * ring + size * 0.08
		torus.inner_radius = size * 0.35 * ring
		_add_part(torus, material).rotation.x = PI / 2.0
	add_child(_icon)
	_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_label.position.y = size * 1.4
	_label.font_size = Cfg.Story.BUBBLE_FONT_SIZE
	_label.pixel_size = Cfg.Story.BUBBLE_PIXEL_SIZE
	_label.outline_size = Cfg.Story.BUBBLE_OUTLINE
	_label.modulate = Cfg.Story.RADIO_COLOR
	add_child(_label)


func _process(delta: float) -> void:
	_time += delta
	_icon.position.y = sin(_time * Cfg.Story.BOB_SPEED) * Cfg.Story.BOB
	_icon.rotation.y = _time * Cfg.Story.RADIO_SPOT_SPIN
	var player: PlayerBody = get_tree().get_first_node_in_group(PlayerBody.GROUP) as PlayerBody
	# The distance first: nearest() walks every usable.
	_label.visible = (
		player != null
		and global_position.distance_to(player.global_position) <= radius
		and Usable.nearest(get_tree(), player.global_position) == self
	)
	if _label.visible:
		_label.text = prompt.get(InputRouter.current_device(), "")


## Out of the group at once, so another usable speaks for the rest.
func consume() -> void:
	remove_from_group(GROUP)
	var touch: TouchControls = (
		get_tree().get_first_node_in_group(TouchControls.GROUP) as TouchControls
	)
	if touch != null:
		touch.set_usable(false)
	queue_free()


func _add_part(mesh: Mesh, material: Material) -> MeshInstance3D:
	var part: MeshInstance3D = MeshInstance3D.new()
	part.mesh = mesh
	part.material_override = material
	_icon.add_child(part)
	return part
