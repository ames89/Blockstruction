class_name SoldierEnemy
extends LimbedEnemy
## The soldier: without legs it slows down, without arms it hits less. `SoldierBody`
## has the rules.

var body: SoldierBody:
	get:
		return limbs as SoldierBody

var _limp: float = 0.0


func _make_limbs() -> LimbSet:
	_limp = 0.0
	return SoldierBody.new()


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
	root.position.y = move_toward(root.position.y, height, Cfg.Enemies.LIMB_FALL_SPEED * delta)
	_lean_to(body.lean(), delta)
