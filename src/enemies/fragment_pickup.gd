class_name FragmentPickup
extends Area3D
## A marked fragment. It has no lifetime. Picking it up says `fragment:<id>`.

const GROUP: StringName = &"fragments"

var fragment_id: String = "F1"

var _mesh: MeshInstance3D = null


func _ready() -> void:
	add_to_group(GROUP)
	collision_layer = 0
	collision_mask = 1
	var shape: CollisionShape3D = CollisionShape3D.new()
	var sphere: SphereShape3D = SphereShape3D.new()
	sphere.radius = Cfg.Enemies.FRAGMENT_RADIUS
	shape.shape = sphere
	add_child(shape)
	_mesh = MeshInstance3D.new()
	var box: BoxMesh = BoxMesh.new()
	box.size = Vector3.ONE * Cfg.Enemies.FRAGMENT_SIZE
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_color = Cfg.Enemies.FRAGMENT_COLOR
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	box.material = material
	_mesh.mesh = box
	add_child(_mesh)
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	_mesh.rotate_y(delta * Cfg.Bag.PICKUP_SPIN_SPEED)


func _on_body_entered(body: Node3D) -> void:
	if body is PlayerBody:
		EventBus.story.emit("fragment:%s" % fragment_id)
		queue_free()
