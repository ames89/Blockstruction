class_name EnemyModel
extends RefCounted
## Builds the cube models of the enemies (no external files). The origin is the
## center of the body; the front looks toward -Z.

const SYMBOL_PIXELS: int = 32
const SYMBOL_SIZE: float = 0.5  ## m, side of the Council symbol
const SYMBOL_COLOR: Color = Color(0.9, 0.9, 0.95)
const ARC_DEPTH: float = 0.3  ## how much the inner arc bends, in radii

static var _symbol: ImageTexture = null


## The pieces the node moves after building.
class Parts:
	var root: Node3D = null
	var barrel: Node3D = null  ## turret: turns with the aim
	var wing_left: Node3D = null  ## bird
	var wing_right: Node3D = null  ## bird
	var limbs: Dictionary[int, MultiMeshInstance3D] = {}  ## what can be cut, by its number


static func build(type: int, elite: bool, material: Material) -> Parts:
	var parts: Parts = Parts.new()
	parts.root = Node3D.new()
	parts.root.name = "Model"
	match type:
		EnemyBase.Kind.SOLDIER:
			_soldier(parts, material)
		EnemyBase.Kind.THIEF:
			_thief(parts, material)
		EnemyBase.Kind.TURRET:
			_turret(parts, material)
		EnemyBase.Kind.BIRD:
			_bird(parts, material)
		EnemyBase.Kind.HOPPER:
			_hopper(parts, material)
	if elite:
		parts.root.scale = Vector3.ONE * Cfg.Enemies.ELITE_SIZE_SCALE
		parts.root.add_child(_symbol_sprite(type))
	return parts


## One MultiMesh with a cube per cell of a box of `cells` cubes whose center is
## `center` (meters) in the parent.
static func cube_block(cells: Vector3i, center: Vector3, material: Material) -> MultiMeshInstance3D:
	var size: float = Cfg.Enemies.CUBE_SIZE
	var box: BoxMesh = BoxMesh.new()
	box.size = Vector3.ONE * size
	var multi: MultiMesh = MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = box
	multi.instance_count = cells.x * cells.y * cells.z
	var half: Vector3 = Vector3(cells) * size * 0.5
	multi.custom_aabb = AABB(-half, half * 2.0)  # also the size of a cut limb
	var index: int = 0
	for x: int in cells.x:
		for y: int in cells.y:
			for z: int in cells.z:
				var at: Vector3 = Vector3(x + 0.5, y + 0.5, z + 0.5) * size - half
				multi.set_instance_transform(index, Transform3D(Basis.IDENTITY, at))
				index += 1
	var instance: MultiMeshInstance3D = MultiMeshInstance3D.new()
	instance.multimesh = multi
	instance.material_override = material
	instance.position = center
	return instance


static func _soldier(parts: Parts, material: Material) -> void:
	parts.root.add_child(cube_block(Vector3i(3, 4, 2), Vector3(0, 0, 0), material))
	parts.root.add_child(cube_block(Vector3i(2, 2, 2), Vector3(0, 0.75, 0), material))
	for part: int in SoldierBody.CENTERS:
		parts.limbs[part] = soldier_limb(part, material)
		parts.root.add_child(parts.limbs[part])


## One limb, in its place on the body. The weapon arm holds the staff: 4 cubes
## pointing up.
static func soldier_limb(part: int, material: Material) -> MultiMeshInstance3D:
	var limb: MultiMeshInstance3D = cube_block(
		SoldierBody.CELLS[part], SoldierBody.CENTERS[part], material
	)
	if part == SoldierBody.Part.WEAPON_ARM:
		var staff: Node3D = cube_block(Vector3i(1, 4, 1), Vector3.ZERO, material)
		staff.name = "Staff"
		staff.transform = SoldierBody.staff_place(0.0)
		limb.add_child(staff)
	return limb


static func _thief(parts: Parts, material: Material) -> void:
	parts.root.add_child(cube_block(Vector3i(4, 3, 4), Vector3.ZERO, material))
	# Long hands reaching forward.
	for part: int in LimbSet.HANDS:
		parts.limbs[part] = cube_block(Vector3i(1, 1, 4), LimbSet.HANDS[part], material)
		parts.root.add_child(parts.limbs[part])


static func _turret(parts: Parts, material: Material) -> void:
	parts.root.add_child(cube_block(Vector3i(3, 1, 3), Vector3(0, -0.375, 0), material))
	parts.root.add_child(cube_block(Vector3i(1, 2, 1), Vector3(0, 0.0, 0), material))
	parts.barrel = Node3D.new()
	parts.barrel.name = "Barrel"
	parts.barrel.position = Vector3(0, 0.4, 0)
	for part: int in LimbSet.BARREL:
		parts.limbs[part] = cube_block(Vector3i.ONE, LimbSet.BARREL[part], material)
		parts.barrel.add_child(parts.limbs[part])
	parts.root.add_child(parts.barrel)


static func _bird(parts: Parts, material: Material) -> void:
	var c: float = Cfg.Enemies.CUBE_SIZE
	parts.root.add_child(cube_block(Vector3i(2, 1, 3), Vector3.ZERO, material))
	parts.wing_left = Node3D.new()
	parts.wing_left.name = "WingLeft"
	parts.wing_left.position = Vector3(-c, 0.0, 0.0)
	parts.limbs[0] = cube_block(Vector3i(4, 1, 1), Vector3(-c * 2.0, 0, 0), material)
	parts.wing_left.add_child(parts.limbs[0])
	parts.root.add_child(parts.wing_left)
	parts.wing_right = Node3D.new()
	parts.wing_right.name = "WingRight"
	parts.wing_right.position = Vector3(c, 0.0, 0.0)
	parts.limbs[1] = cube_block(Vector3i(4, 1, 1), Vector3(c * 2.0, 0, 0), material)
	parts.wing_right.add_child(parts.limbs[1])
	parts.root.add_child(parts.wing_right)


static func _hopper(parts: Parts, material: Material) -> void:
	var c: float = Cfg.Enemies.CUBE_SIZE
	parts.root.add_child(cube_block(Vector3i(4, 2, 3), Vector3(0, c * 0.5, 0), material))
	for part: int in LimbSet.TOAD_LEGS:
		parts.limbs[part] = cube_block(Vector3i(1, 2, 2), LimbSet.TOAD_LEGS[part], material)
		parts.root.add_child(parts.limbs[part])
	for side: float in [-1.0, 1.0]:
		# Front foot and bulging eye.
		parts.root.add_child(
			cube_block(Vector3i(1, 1, 1), Vector3(side * c * 1.5, -c, -c), material)
		)
		parts.root.add_child(
			cube_block(Vector3i(1, 1, 1), Vector3(side * c * 1.5, c * 2.0, -c), eye_material())
		)


## One voxel of the worm. The first one has eyes toward -Z.
static func worm_segment(head: bool, material: Material) -> Node3D:
	var side: float = Cfg.Enemies.WORM_SEGMENT
	var segment: Node3D = Node3D.new()
	segment.add_child(_box(Vector3.ONE * side, Vector3.ZERO, material))
	if head:
		var eye: Vector3 = Vector3.ONE * side * 0.25
		for x: float in [-0.25, 0.25]:
			segment.add_child(_box(eye, Vector3(x, 0.15, -0.5) * side, eye_material()))
	return segment


static func eye_material() -> StandardMaterial3D:
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_color = Cfg.Enemies.EYE_COLOR
	return material


static func _box(size: Vector3, center: Vector3, material: Material) -> MeshInstance3D:
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = size
	var instance: MeshInstance3D = MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	instance.position = center
	return instance


## The Council symbol on the front face: a circle with a horizontal arc inside.
static func _symbol_sprite(type: int) -> Sprite3D:
	var sprite: Sprite3D = Sprite3D.new()
	sprite.name = "CouncilSymbol"
	sprite.texture = symbol_texture()
	sprite.pixel_size = SYMBOL_SIZE / SYMBOL_PIXELS
	sprite.shaded = false
	sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	sprite.rotation.y = PI  # faces -Z
	match type:
		EnemyBase.Kind.SOLDIER:
			sprite.position = Vector3(0, 0, -Cfg.Enemies.CUBE_SIZE - 0.02)
		_:
			sprite.position = Vector3(0, -0.1, -0.4)
	return sprite


static func symbol_texture() -> ImageTexture:
	if _symbol != null:
		return _symbol
	var image: Image = Image.create(SYMBOL_PIXELS, SYMBOL_PIXELS, false, Image.FORMAT_RGBA8)
	var center: Vector2 = Vector2.ONE * (SYMBOL_PIXELS * 0.5 - 0.5)
	var outer: float = SYMBOL_PIXELS * 0.5 - 1.0
	var inner: float = outer * 0.55
	for x: int in SYMBOL_PIXELS:
		for y: int in SYMBOL_PIXELS:
			var offset: Vector2 = Vector2(x, y) - center
			var ring: bool = absf(offset.length() - outer) <= 1.2
			# Horizontal arc: a shallow curve across the circle.
			var sag: float = (1.0 - pow(offset.x / inner, 2.0)) * inner * ARC_DEPTH
			var arc: bool = (
				absf(offset.x) <= inner and absf(offset.y + sag - inner * ARC_DEPTH) <= 1.2
			)
			if ring or arc:
				image.set_pixel(x, y, SYMBOL_COLOR)
			else:
				image.set_pixel(x, y, Color(0, 0, 0, 0))
	_symbol = ImageTexture.create_from_image(image)
	return _symbol
