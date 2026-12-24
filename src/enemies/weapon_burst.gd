class_name WeaponBurst
extends MultiMeshInstance3D
## Voxel sparks and a flash where a weapon lands. It runs in real time, so it keeps
## moving while HitStop freezes the game, and frees itself.

const FLASH_INDEX: int = 0  ## the first cube is the flash; the rest are sparks

var _velocities: PackedVector3Array = PackedVector3Array()
var _flash_size: float = Cfg.HitBurst.FLASH_SIZE
var _last_usec: int = 0
var _age: float = 0.0


## `away` is the direction of the blow: the sparks spray up and back from it.
static func spawn(parent: Node, at: Vector3, away: Vector3, killed: bool, rng: Rng) -> WeaponBurst:
	var low: bool = Debug.get_arg("quality", Platform.default_quality()) == "low"
	var burst: WeaponBurst = WeaponBurst.new()
	burst._build(spark_count(low, killed), away, rng)
	if killed:
		burst._flash_size *= Cfg.HitBurst.FINISHER_MULT
	burst.position = at
	parent.add_child(burst)
	return burst


static func spark_count(low: bool, killed: bool) -> int:
	var count: int = Cfg.HitBurst.COUNT_LOW if low else Cfg.HitBurst.COUNT_HIGH
	return roundi(count * Cfg.HitBurst.FINISHER_MULT) if killed else count


## Where a spark is after `age` seconds: it brakes with the air and falls.
static func spark_offset(velocity: Vector3, age: float) -> Vector3:
	var travel: float = (1.0 - exp(-Cfg.HitBurst.DRAG * age)) / Cfg.HitBurst.DRAG
	return velocity * travel + Vector3.DOWN * Cfg.HitBurst.GRAVITY * age * age * 0.5


func _ready() -> void:
	_last_usec = Time.get_ticks_usec()
	_draw_at(0.0)


func _process(_delta: float) -> void:
	var now: int = Time.get_ticks_usec()
	# Capped, so a slow frame does not skip the whole burst.
	_age += minf(float(now - _last_usec) / 1000000.0, Cfg.HitBurst.MAX_STEP)
	_last_usec = now
	if _age >= Cfg.HitBurst.LIFETIME:
		queue_free()
		return
	_draw_at(_age)


func _build(sparks: int, away: Vector3, rng: Rng) -> void:
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var box: BoxMesh = BoxMesh.new()
	box.size = Vector3.ONE
	box.material = material
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = true
	multimesh.mesh = box
	multimesh.instance_count = sparks + 1
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	multimesh.set_instance_color(FLASH_INDEX, Cfg.HitBurst.FLASH_COLOR)
	_velocities.append(Vector3.ZERO)
	var lean: Vector3 = Vector3.UP * Cfg.HitBurst.UP_BIAS - away * Cfg.HitBurst.BACK_BIAS
	for index: int in range(1, sparks + 1):
		var side: Vector3 = Vector3(
			rng.range_float(-1.0, 1.0), rng.range_float(-1.0, 1.0), rng.range_float(-1.0, 1.0)
		)
		var direction: Vector3 = (side.normalized() + lean).normalized()
		var speed: float = rng.range_float(Cfg.HitBurst.SPEED_MIN, Cfg.HitBurst.SPEED_MAX)
		_velocities.append(direction * speed)
		var color: Color = Cfg.HitBurst.COLORS[index % Cfg.HitBurst.COLORS.size()]
		multimesh.set_instance_color(index, color)


func _draw_at(age: float) -> void:
	var flash: float = maxf(1.0 - age / Cfg.HitBurst.FLASH_TIME, 0.0) * _flash_size
	# On its corner, so it reads as a star and not as one more block.
	var tilted: Basis = Basis.from_euler(Vector3(PI * 0.25, PI * 0.25, 0.0))
	multimesh.set_instance_transform(
		FLASH_INDEX, Transform3D(tilted.scaled(Vector3.ONE * flash), Vector3.ZERO)
	)
	var left: float = maxf(1.0 - age / Cfg.HitBurst.LIFETIME, 0.0)
	var side: float = Cfg.HitBurst.SIZE * left
	var length: float = side * lerpf(1.0, Cfg.HitBurst.STRETCH, left)
	for index: int in range(1, _velocities.size()):
		var velocity: Vector3 = _velocities[index]
		var turned: Basis = Basis.IDENTITY
		if not velocity.is_zero_approx():
			var up: Vector3 = Vector3.UP
			if absf(velocity.normalized().y) > 0.99:
				up = Vector3.RIGHT
			turned = Basis.looking_at(velocity, up)
		var shape: Basis = turned * Basis.from_scale(Vector3(side, side, length))
		multimesh.set_instance_transform(index, Transform3D(shape, spark_offset(velocity, age)))
