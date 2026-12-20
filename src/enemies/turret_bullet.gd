class_name TurretBullet
extends Area3D
## A voxel bullet. Walls, the staff and the player destroy it.

var velocity: Vector3 = Vector3.ZERO
var damage: int = 0

var _life: float = Cfg.Enemies.TURRET_BULLET_LIFETIME


func _ready() -> void:
	add_to_group(&"hittable")
	collision_layer = 0
	collision_mask = 1
	var shape: CollisionShape3D = CollisionShape3D.new()
	var sphere: SphereShape3D = SphereShape3D.new()
	sphere.radius = Cfg.Enemies.TURRET_BULLET_RADIUS
	shape.shape = sphere
	add_child(shape)
	var mesh: MeshInstance3D = MeshInstance3D.new()
	var box: BoxMesh = BoxMesh.new()
	box.size = Vector3.ONE * Cfg.Enemies.BULLET_SIZE
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_color = Cfg.Enemies.BULLET_COLOR
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	box.material = material
	mesh.mesh = box
	add_child(mesh)
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	global_position += velocity * delta
	rotate_y(delta * 6.0)
	_life -= delta
	if _life <= 0.0 or _inside_block():
		queue_free()


## The staff cuts it.
func take_hit(_amount: int, _source: String) -> bool:
	queue_free()
	return true


func _inside_block() -> bool:
	var world: Node = get_tree().get_first_node_in_group(VoxelWorld.GROUP)
	if not world is VoxelWorld:
		return false
	var at: Vector3 = global_position
	return (world as VoxelWorld).grid.is_solid(Vector3i(floori(at.x), floori(at.y), floori(at.z)))


func _on_body_entered(body: Node3D) -> void:
	if body is PlayerBody:
		(body as PlayerBody).hurt(damage, global_position)
	queue_free()
