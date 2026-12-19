extends Node3D
## The visible sphere: rolls with the distance travelled and casts a contact shadow.

var _ball: MeshInstance3D = MeshInstance3D.new()
var _cubes: MultiMeshInstance3D = MultiMeshInstance3D.new()
var _cube_positions: Array[Vector3] = []
var _shadow: MeshInstance3D = MeshInstance3D.new()
var _last_position: Vector3 = Vector3.ZERO
var _blink_time: float = 0.0

@onready var _body: PlayerBody = get_parent() as PlayerBody


func _ready() -> void:
	_build_ball()
	_build_cubes()
	_build_shadow()
	_last_position = _body.global_position


func _physics_process(delta: float) -> void:
	var travel: Vector3 = _body.global_position - _last_position
	_last_position = _body.global_position
	_roll(Vector3(travel.x, 0.0, travel.z))
	_place_shadow()
	_update_cubes()
	_update_blink(delta)


func _roll(travel: Vector3) -> void:
	var length: float = travel.length()
	# A jump longer than the radius in one step is a teleport, not rolling.
	if is_zero_approx(length) or length > Cfg.Player.RADIUS * 2.0:
		return
	var axis: Vector3 = Vector3.UP.cross(travel / length).normalized()
	_ball.global_basis = Basis(axis, length / Cfg.Player.RADIUS) * _ball.global_basis


func _place_shadow() -> void:
	var from: Vector3 = _body.global_position
	var to: Vector3 = from + Vector3.DOWN * Cfg.View.SHADOW_MAX_DROP
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(from, to)
	query.exclude = [_body.get_rid()]
	var hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(query)
	_shadow.visible = not hit.is_empty()
	if hit.is_empty():
		return
	var point: Vector3 = hit["position"]
	_shadow.global_position = point + Vector3.UP * Cfg.View.SHADOW_LIFT


func _build_ball() -> void:
	var mesh: SphereMesh = SphereMesh.new()
	mesh.radius = Cfg.Player.RADIUS
	mesh.height = Cfg.Player.RADIUS * 2.0
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_texture = _two_tone_texture()
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mesh.material = material
	_ball.name = "Ball"
	_ball.mesh = mesh
	add_child(_ball)


func _build_cubes() -> void:
	var rng: Rng = Rng.new(Cfg.World.SEED + Cfg.View.CUBES_SEED_OFFSET)
	var radius: float = Cfg.Player.RADIUS + Cfg.View.ATTACHED_CUBE_OFFSET
	for _i: int in Cfg.Bag.ATTACHED_CUBES_MAX:
		var z: float = rng.range_float(-1.0, 1.0)
		var theta: float = rng.range_float(0.0, TAU)
		var r: float = sqrt(maxf(0.0, 1.0 - z * z))
		_cube_positions.append(Vector3(r * cos(theta), z, r * sin(theta)) * radius)
	var box: BoxMesh = BoxMesh.new()
	box.size = Vector3.ONE * Cfg.View.ATTACHED_CUBE_SIZE
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	box.material = mat
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = box
	mm.instance_count = 0
	_cubes.name = "AttachedCubes"
	_cubes.multimesh = mm
	_ball.add_child(_cubes)


func _update_cubes() -> void:
	var total: int = mini(Game.bag.total(), Cfg.Bag.ATTACHED_CUBES_MAX)
	var mm: MultiMesh = _cubes.multimesh
	if mm.instance_count != total:
		mm.instance_count = total
	var crystal_count: int = Game.bag.crystal
	var brisa_count: int = Game.bag.brisa
	for i: int in total:
		var pos: Vector3 = _cube_positions[i]
		var basis: Basis = Basis.IDENTITY
		mm.set_instance_transform(i, Transform3D(basis, pos))
		var color: Color = Cfg.Bag.GENERIC_COLOR
		if i < crystal_count:
			color = Cfg.Bag.CRYSTAL_COLOR
		elif i < crystal_count + brisa_count:
			color = Cfg.Bag.BRISA_COLOR
		mm.set_instance_color(i, color)


func _update_blink(delta: float) -> void:
	if _body != null and _body.is_hurt_invulnerable():
		_blink_time += delta
		_ball.visible = int(_blink_time * Cfg.View.HURT_BLINK_RATE) % 2 == 0
	else:
		_blink_time = 0.0
		_ball.visible = true


## Four alternating panels, so the roll is visible from any side.
func _two_tone_texture() -> ImageTexture:
	var size: int = Cfg.View.TEXTURE_SIZE
	var image: Image = Image.create_empty(size, size, false, Image.FORMAT_RGBA8)
	image.fill(Cfg.View.COLOR_A)
	var half: int = size >> 1
	image.fill_rect(Rect2i(half, 0, half, half), Cfg.View.COLOR_B)
	image.fill_rect(Rect2i(0, half, half, half), Cfg.View.COLOR_B)
	return ImageTexture.create_from_image(image)


func _build_shadow() -> void:
	var gradient: Gradient = Gradient.new()
	gradient.set_color(0, Color(0.0, 0.0, 0.0, Cfg.View.SHADOW_ALPHA))
	gradient.set_color(1, Color(0.0, 0.0, 0.0, 0.0))
	gradient.add_point(0.7, Color(0.0, 0.0, 0.0, Cfg.View.SHADOW_ALPHA))
	var texture: GradientTexture2D = GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(1.0, 0.5)
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_texture = texture
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var mesh: PlaneMesh = PlaneMesh.new()
	mesh.size = Vector2.ONE * Cfg.View.SHADOW_RADIUS * 2.0
	mesh.material = material
	_shadow.name = "Shadow"
	_shadow.mesh = mesh
	_shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_shadow.top_level = true
	add_child(_shadow)
