extends Node3D
## The visible sphere: rolls with the distance travelled and casts a contact shadow.

var _squash: Node3D = Node3D.new()  ## flattens along world up, whatever the roll
var _ball: MeshInstance3D = MeshInstance3D.new()
var _cubes: MultiMeshInstance3D = MultiMeshInstance3D.new()
var _cube_positions: Array[Vector3] = []
var _shadow: MeshInstance3D = MeshInstance3D.new()
var _glide_wings: MultiMeshInstance3D = MultiMeshInstance3D.new()
var _staff: MultiMeshInstance3D = MultiMeshInstance3D.new()
var _staff_sweep: float = 0.0
var _swing: StaffCombo.Swing = StaffCombo.Swing.new()
var _smear: MeshInstance3D = MeshInstance3D.new()
var _smear_mesh: ImmediateMesh = ImmediateMesh.new()
var _smear_time: float = 0.0  ## time left of the swing plus its fade
var _wings_open: float = 0.0  ## 0 = sphere, 1 = wings
var _last_position: Vector3 = Vector3.ZERO
var _blink_time: float = 0.0
## The face does not roll: it stays upright over the sphere and turns around it.
var _face: MeshInstance3D = MeshInstance3D.new()
var _face_yaw: float = 0.0
var _still_time: float = 0.0

@onready var _body: PlayerBody = get_parent() as PlayerBody


func _ready() -> void:
	_build_ball()
	_build_face()
	_build_cubes()
	_build_glide_wings()
	_build_staff()
	_build_smear()
	_build_shadow()
	_last_position = _body.global_position


func _physics_process(delta: float) -> void:
	var travel: Vector3 = _body.global_position - _last_position
	_last_position = _body.global_position
	if _body.motor.state != PlayerMotor.State.GLIDE:
		_roll(Vector3(travel.x, 0.0, travel.z))
	_turn_face(Vector3(travel.x, 0.0, travel.z), delta)
	_place_shadow()
	_update_cubes()
	_update_glide(delta)
	_update_staff(delta)
	_update_smear(delta)
	_update_blink(delta)


func _roll(travel: Vector3) -> void:
	var length: float = travel.length()
	# A jump longer than the radius in one step is a teleport, not rolling.
	if is_zero_approx(length) or length > Cfg.Player.RADIUS * 2.0:
		return
	var axis: Vector3 = Vector3.UP.cross(travel / length).normalized()
	_ball.basis = (Basis(axis, length / Cfg.Player.RADIUS) * _ball.basis).orthonormalized()


## Yaw the face looks at; 0 is -Z.
func face_yaw() -> float:
	return _face_yaw


## Looks where it rolls; standing still, it turns to the camera.
func _turn_face(travel: Vector3, delta: float) -> void:
	var goal: float = _face_yaw
	var teleport: bool = travel.length() > Cfg.Player.RADIUS * 2.0
	if not teleport and travel.length() > Cfg.View.FACE_MOVE_MIN * delta:
		_still_time = 0.0
		goal = atan2(-travel.x, -travel.z)
	else:
		_still_time += delta
		if _still_time >= Cfg.View.FACE_IDLE_TIME:
			goal = _body.cam_yaw + PI
	var weight: float = minf(1.0, Cfg.View.FACE_TURN_SPEED * delta)
	_face_yaw = lerp_angle(_face_yaw, goal, weight)
	_face.rotation.y = _face_yaw


func _build_face() -> void:
	var mesh: SphereMesh = SphereMesh.new()
	mesh.radius = Cfg.Player.RADIUS * Cfg.View.FACE_LIFT
	mesh.height = mesh.radius * 2.0
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_texture = preload("res://assets/face.svg")
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	mesh.material = material
	_face.name = "Face"
	_face.mesh = mesh
	_squash.add_child(_face)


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
	_squash.name = "Squash"
	_squash.add_child(_ball)
	add_child(_squash)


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
	var front: Vector3 = Vector3.FORWARD.rotated(Vector3.UP, _face_yaw)
	# All cubes sit at the same radius, so the dot needs no normalizing.
	var limit: float = Cfg.View.FACE_CLEAR_DOT * (Cfg.Player.RADIUS + Cfg.View.ATTACHED_CUBE_OFFSET)
	for i: int in total:
		var pos: Vector3 = _cube_positions[i]
		# Cubes that would cover the face are not drawn.
		var covers: bool = (_ball.basis * pos).dot(front) > limit
		var basis: Basis = Basis.from_scale(Vector3.ZERO) if covers else Basis.IDENTITY
		mm.set_instance_transform(i, Transform3D(basis, pos))
		var color: Color = Cfg.Bag.GENERIC_COLOR
		if i < crystal_count:
			color = Cfg.Bag.CRYSTAL_COLOR
		elif i < crystal_count + brisa_count:
			color = Cfg.Bag.BRISA_COLOR
		mm.set_instance_color(i, color)


func _build_glide_wings() -> void:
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
	_glide_wings.name = "GlideWings"
	_glide_wings.multimesh = mm
	_glide_wings.visible = false
	add_child(_glide_wings)


func _build_staff() -> void:
	var box: BoxMesh = BoxMesh.new()
	box.size = Vector3.ONE * Cfg.View.ATTACHED_CUBE_SIZE
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_color = Cfg.Bag.GENERIC_COLOR
	box.material = material
	var multimesh: MultiMesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.mesh = box
	multimesh.instance_count = 0
	_staff.name = "StaffCubes"
	_staff.multimesh = multimesh
	_staff.visible = false
	add_child(_staff)
	EventBus.swung.connect(_on_swung)
	EventBus.weapon_hit.connect(_on_weapon_hit)


func _update_staff(delta: float) -> void:
	var active: bool = _body.staff.armed
	_staff.visible = active
	if not active:
		return
	var count: int = mini(_body.staff.voxels, Cfg.Staff.ARM_COST)
	var multimesh: MultiMesh = _staff.multimesh
	if multimesh.instance_count != count:
		multimesh.instance_count = count
	var swinging: bool = _staff_sweep > 0.0
	for i: int in count:
		var cube: Transform3D = Transform3D(
			Basis.IDENTITY,
			Vector3(Cfg.View.STAFF_START + float(i) * Cfg.View.STAFF_CUBE_GAP, 0.0, 0.0)
		)
		if swinging:
			# Smear frame: the cubes stretch into one bar that ends at the reach.
			var length: float = (Cfg.Staff.REACH - Cfg.View.STAFF_START) / float(count)
			cube.basis = Basis.from_scale(Vector3(length / Cfg.View.ATTACHED_CUBE_SIZE, 1.0, 1.0))
			cube.origin.x = Cfg.View.STAFF_START + (float(i) + 0.5) * length
		multimesh.set_instance_transform(i, cube)
	# The cubes lie along +X; a quarter turn points them where the camera looks.
	# At rest they are held to the right, where the sphere does not hide them.
	var held: float = -Cfg.View.STAFF_REST_ANGLE
	var plane: Basis = Basis(Vector3.UP, _body.cam_yaw)
	var lift: float = 0.0
	if swinging:
		_staff_sweep = maxf(_staff_sweep - delta, 0.0)
		held = _swing.angle(1.0 - _staff_sweep / Cfg.Staff.ACTIVE_TIME)
		plane = _swing.plane(_body.cam_yaw)
		lift = _swing.lift()
	_staff.basis = plane * Basis(Vector3.UP, PI * 0.5 + held)
	_staff.position.y = lift


func _on_swung() -> void:
	_staff_sweep = Cfg.Staff.ACTIVE_TIME
	_smear_time = Cfg.Staff.ACTIVE_TIME + Cfg.View.SMEAR_FADE_TIME
	_swing = _body.staff.combo.swing
	_smear.basis = _swing.plane(_body.cam_yaw)
	_smear.position.y = _swing.lift()


## Moves the swing on to the target, so the freeze shows the staff touching it.
## With several targets it stops at the last one it crosses.
func _on_weapon_hit(at: Vector3, _killed: bool) -> void:
	var offset: Vector3 = (at - _body.global_position).rotated(Vector3.UP, -_body.cam_yaw)
	var progress: float = _swing.progress_at(offset)
	var left: float = Cfg.Staff.ACTIVE_TIME * (1.0 - progress)
	if left < _staff_sweep:
		_staff_sweep = left
		_smear_time = left + Cfg.View.SMEAR_FADE_TIME


func _build_smear() -> void:
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	_smear.name = "StaffSmear"
	_smear.mesh = _smear_mesh
	_smear.material_override = material
	_smear.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_smear)


## A flat trail over the area already swept, out to the real reach. It outlives
## the swing for a moment, and the staff breaking does not cut it.
func _update_smear(delta: float) -> void:
	_smear_mesh.clear_surfaces()
	if _smear_time <= 0.0:
		return
	_smear_time = maxf(_smear_time - delta, 0.0)
	var elapsed: float = Cfg.Staff.ACTIVE_TIME + Cfg.View.SMEAR_FADE_TIME - _smear_time
	var head: float = _swing.angle(elapsed / Cfg.Staff.ACTIVE_TIME)
	var fade: float = clampf((elapsed - Cfg.Staff.ACTIVE_TIME) / Cfg.View.SMEAR_FADE_TIME, 0.0, 1.0)
	var tail: float = _swing.angle(fade)
	if is_equal_approx(head, tail):
		return
	var alpha: float = Cfg.View.SMEAR_ALPHA * (1.0 - fade)
	var rim: float = Cfg.Staff.REACH - Cfg.View.SMEAR_RIM_WIDTH
	_add_smear_band(tail, head, Cfg.View.STAFF_START, rim, alpha * 0.5)
	_add_smear_band(tail, head, rim, Cfg.Staff.REACH, minf(alpha * 2.0, 1.0))


## One ring sector, fading towards the tail.
func _add_smear_band(tail: float, head: float, inner: float, outer: float, alpha: float) -> void:
	_smear_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i: int in Cfg.View.SMEAR_SEGMENTS + 1:
		var t: float = float(i) / float(Cfg.View.SMEAR_SEGMENTS)
		var direction: Vector3 = Vector3.FORWARD.rotated(Vector3.UP, lerpf(tail, head, t))
		_smear_mesh.surface_set_color(Color(Cfg.View.SMEAR_COLOR, alpha * t))
		_smear_mesh.surface_add_vertex(direction * inner)
		_smear_mesh.surface_set_color(Color(Cfg.View.SMEAR_COLOR, alpha * t))
		_smear_mesh.surface_add_vertex(direction * outer)
	_smear_mesh.surface_end()


## The attached cubes travel between the ball and the wings while these open or close.
func _update_glide(delta: float) -> void:
	var gliding: bool = _body.motor.state == PlayerMotor.State.GLIDE
	_wings_open = move_toward(
		_wings_open, 1.0 if gliding else 0.0, delta / Cfg.Glider.TRANSITION_TIME
	)
	_squash.scale = Vector3(1.0, lerpf(1.0, Cfg.Glider.FLATTEN_Y, _wings_open), 1.0)
	_glide_wings.visible = _wings_open > 0.0
	_cubes.visible = not _glide_wings.visible
	if not _glide_wings.visible:
		return
	var flat_vel: Vector3 = Vector3(_body.motor.velocity.x, 0.0, _body.motor.velocity.z)
	if gliding and flat_vel.length_squared() > 0.0001:
		_glide_wings.rotation = Vector3(0.0, atan2(-flat_vel.x, -flat_vel.z), 0.0)
	_place_wing_cubes(_body.motor.glider)


func _place_wing_cubes(glider: PlayerGlider) -> void:
	var count: int = mini(glider.total_voxels, Cfg.Glider.WINGS_CUBES_MAX)
	var mm: MultiMesh = _glide_wings.multimesh
	if mm.instance_count != count:
		mm.instance_count = count
	var cols: int = Cfg.Glider.WING_COLS
	var rows: int = maxi(1, ceili(float(count) / float(cols * 2)))
	var cube_basis: Basis = Basis.from_scale(
		Vector3.ONE * lerpf(1.0, glider.wing_scale, _wings_open)
	)
	for i: int in count:
		var side: float = -1.0 if i % 2 == 0 else 1.0
		var pair: int = i >> 1
		var col: int = pair % cols
		var row: int = pair / cols
		var span: float = float(col) * Cfg.Glider.WING_SPAN_STEP * glider.wing_scale
		var x: float = side * (Cfg.Glider.WING_SPAN_BASE + span)
		var from_middle: float = float(row) - float(rows - 1) * 0.5
		var z: float = from_middle * Cfg.Glider.WING_ROW_STEP * glider.wing_scale
		var at: Vector3 = _cube_positions[i].lerp(Vector3(x, 0.0, z), _wings_open)
		mm.set_instance_transform(i, Transform3D(cube_basis, at))
		var is_edge: bool = col == cols - 1 or i >= count - 2
		var color: Color = Cfg.Bag.GENERIC_COLOR
		if glider.brisa_count > 0:
			color = Cfg.Glider.BRISA_EDGE_COLOR if is_edge else Cfg.Glider.BRISA_WING_COLOR
		elif i < glider.crystal_count:
			color = Cfg.Bag.CRYSTAL_COLOR
		mm.set_instance_color(i, color)


func _update_blink(delta: float) -> void:
	if _body != null and _body.is_hurt_invulnerable():
		_blink_time += delta
		_ball.visible = int(_blink_time * Cfg.View.HURT_BLINK_RATE) % 2 == 0
	else:
		_blink_time = 0.0
		_ball.visible = true
	_face.visible = _ball.visible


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
