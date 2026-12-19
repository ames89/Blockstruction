extends Node3D
## The visible sphere: rolls with the distance travelled and casts a contact shadow.

var _ball: MeshInstance3D = MeshInstance3D.new()
var _shadow: MeshInstance3D = MeshInstance3D.new()
var _last_position: Vector3 = Vector3.ZERO

@onready var _body: CharacterBody3D = get_parent() as CharacterBody3D


func _ready() -> void:
	_build_ball()
	_build_shadow()
	_last_position = _body.global_position


func _physics_process(_delta: float) -> void:
	var travel: Vector3 = _body.global_position - _last_position
	_last_position = _body.global_position
	_roll(Vector3(travel.x, 0.0, travel.z))
	_place_shadow()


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
