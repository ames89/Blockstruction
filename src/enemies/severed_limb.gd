class_name SeveredLimb
extends RigidBody3D
## A limb cut from an enemy: it flies off, lies on the floor and shrinks away. It
## is only seen: nobody collides with it and it gives no voxels.

var _model: MultiMeshInstance3D = null
var _size: Vector3 = Vector3.ONE
var _age: float = 0.0


## Copies `source` where it is now, with the scale of its body.
static func spawn(
	parent: Node, source: MultiMeshInstance3D, material: StandardMaterial3D, away: Vector3, rng: Rng
) -> SeveredLimb:
	var limb: SeveredLimb = SeveredLimb.new()
	var place: Transform3D = source.global_transform
	var own: StandardMaterial3D = material.duplicate() as StandardMaterial3D
	own.emission_enabled = false  # the flash of the hit stays on the body
	limb._size = place.basis.get_scale()
	limb._model = source.duplicate() as MultiMeshInstance3D
	limb._model.material_override = own
	for held: Node in limb._model.get_children():
		(held as GeometryInstance3D).material_override = own
	limb._model.transform = Transform3D(Basis.from_scale(limb._size), Vector3.ZERO)
	limb.add_child(limb._model)
	var box: BoxShape3D = BoxShape3D.new()
	box.size = source.multimesh.custom_aabb.size * limb._size
	var shape: CollisionShape3D = CollisionShape3D.new()
	shape.shape = box
	limb.add_child(shape)
	limb.collision_layer = 0
	limb.collision_mask = 1
	limb.transform = place.orthonormalized()
	limb.linear_velocity = away * Cfg.Enemies.LIMB_PUSH + Vector3.UP * Cfg.Enemies.LIMB_LIFT
	var spin: float = Cfg.Enemies.LIMB_SPIN
	limb.angular_velocity = Vector3(
		rng.range_float(-spin, spin), rng.range_float(-spin, spin), rng.range_float(-spin, spin)
	)
	parent.add_child(limb)
	return limb


func _physics_process(delta: float) -> void:
	_age += delta
	var left: float = Cfg.Enemies.LIMB_LIFETIME - _age
	if left <= 0.0:
		queue_free()
		return
	_model.scale = _size * minf(left / Cfg.Enemies.LIMB_SHRINK_TIME, 1.0)
