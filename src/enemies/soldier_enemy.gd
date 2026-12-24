class_name SoldierEnemy
extends LimbedEnemy
## The soldier: without legs it slows down, without arms it hits less. `SoldierBody`
## has the rules.

var body: SoldierBody:
	get:
		return limbs as SoldierBody

var _limp: float = 0.0
var _rise: float = 0.0  ## m the model is moved up
var _pitch: float = 0.0  ## rad it is tipped forward
var _pose: Vector2 = Vector2.ZERO  ## rad of the arms and of the wrist


func _make_limbs() -> LimbSet:
	_limp = 0.0
	_rise = 0.0
	_pitch = 0.0
	_pose = Vector2.ZERO
	_place_arms()
	_parts.root.position = Vector3.ZERO
	_parts.root.rotation.x = 0.0
	return SoldierBody.new()


func _place_arms() -> void:
	for part: int in [SoldierBody.Part.WEAPON_ARM, SoldierBody.Part.FREE_ARM]:
		_parts.limbs[part].transform = SoldierBody.arm_place(part, _pose.x)
	var staff: Node3D = _parts.limbs[SoldierBody.Part.WEAPON_ARM].get_node("Staff") as Node3D
	staff.transform = SoldierBody.staff_place(_pose.y)


func _limb_scale() -> float:
	return body.speed_scale()


func _damage() -> int:
	return body.damage(super())


func _update_visuals(delta: float) -> void:
	super(delta)
	var root: Node3D = _parts.root
	var moving: bool = brain.wish != Vector3.ZERO
	_limp = _limp + Cfg.Enemies.LIMP_SPEED * delta if moving else 0.0
	var hop: float = absf(sin(_limp)) * Cfg.Enemies.LIMP_HEIGHT if body.legs() < 2 else 0.0
	var height: float = (hop - body.drop()) * _scale()
	_rise = move_toward(_rise, height, Cfg.Enemies.LIMB_FALL_SPEED * delta)
	_lean_to(body.lean(), delta)
	var pose: Vector2 = body.attack_pose(brain as SoldierBrain)
	var resting: bool = pose == Vector2.ZERO
	var turn_speed: float = Cfg.Enemies.SWING_REST_SPEED if resting else Cfg.Enemies.SWING_SPEED
	_pose = _pose.move_toward(pose, turn_speed * delta)
	_place_arms()
	var wanted: float = body.attack_pitch(brain as SoldierBrain)
	var falling: bool = wanted > _pitch and wanted > 0.0
	var speed: float = Cfg.Enemies.BUTT_FALL_SPEED if falling else Cfg.Enemies.BUTT_RISE_SPEED
	_pitch = move_toward(_pitch, wanted, speed * delta)
	root.rotation.x = -_pitch
	# Tips over its front edge, so it does not sink in the floor.
	var tip: Vector3 = body.tip() * _scale()
	var turn: Basis = Basis(Vector3.RIGHT, -_pitch)
	root.position = Vector3.UP * _rise + tip - turn * tip
