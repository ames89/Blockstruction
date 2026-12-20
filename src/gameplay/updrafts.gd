class_name UpdraftArea
extends Area3D
## Cylindrical air current, centered on the node. Lifts gliders (pausing the glide
## timer) and slows falling spheres.

@export var radius: float = 4.0
@export var height: float = 12.0

var _particles: GPUParticles3D = GPUParticles3D.new()


func _ready() -> void:
	monitoring = true
	monitorable = false
	var shape: CollisionShape3D = CollisionShape3D.new()
	var cylinder: CylinderShape3D = CylinderShape3D.new()
	cylinder.radius = radius
	cylinder.height = height
	shape.shape = cylinder
	add_child(shape)
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	_build_particles()


func set_high_quality(high: bool) -> void:
	_particles.amount = Cfg.Updraft.PARTICLES_HIGH if high else Cfg.Updraft.PARTICLES_LOW


func _on_body_entered(body: Node3D) -> void:
	if body is PlayerBody:
		(body as PlayerBody).motor.enter_updraft()


func _on_body_exited(body: Node3D) -> void:
	if body is PlayerBody:
		(body as PlayerBody).motor.exit_updraft()


func _build_particles() -> void:
	var default_quality: String = "low" if OS.has_feature("mobile") else "high"
	set_high_quality(Debug.get_arg("quality", default_quality) != "low")
	_particles.lifetime = Cfg.Updraft.PARTICLE_LIFETIME
	_particles.emitting = true
	_particles.visibility_aabb = AABB(
		Vector3(-radius, -height, -radius), Vector3(radius, height, radius) * 2.0
	)
	# Born anywhere in the column, but low enough to die before leaving the top.
	var travel: float = minf(Cfg.Updraft.PARTICLE_SPEED_MAX * Cfg.Updraft.PARTICLE_LIFETIME, height)
	var material: ParticleProcessMaterial = ParticleProcessMaterial.new()
	material.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_RING
	material.emission_ring_axis = Vector3.UP
	material.emission_ring_radius = radius
	material.emission_ring_inner_radius = 0.0
	material.emission_ring_height = maxf(height - travel, 0.0)
	material.direction = Vector3.UP
	material.spread = 0.0
	material.gravity = Vector3.ZERO
	material.initial_velocity_min = Cfg.Updraft.PARTICLE_SPEED_MIN
	material.initial_velocity_max = Cfg.Updraft.PARTICLE_SPEED_MAX
	material.color = Cfg.Updraft.PARTICLE_COLOR
	_particles.process_material = material
	_particles.position = Vector3(0.0, -travel * 0.5, 0.0)
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = Vector3(1.0, Cfg.Updraft.PARTICLE_STRETCH, 1.0) * Cfg.Updraft.PARTICLE_SIZE
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mesh.material = mat
	_particles.draw_pass_1 = mesh
	add_child(_particles)
