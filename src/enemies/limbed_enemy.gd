class_name LimbedEnemy
extends EnemyBase
## An enemy that loses limbs. Each point of damage of a weapon cuts the one closest
## to the attacker, and its brain works worse (`limb_scale`). The rules of which
## limbs are left are in `LimbSet`.

var limbs: LimbSet = null

var _rng: Rng = Rng.new(Cfg.World.SEED)


func reset_to_spawn() -> void:
	super()
	if dead:
		return
	limbs = _make_limbs()
	_parts.root.rotation.z = 0.0
	for limb: Node3D in _parts.limbs.values():
		limb.visible = true


## Without `at`, the hit comes from where the player is.
func take_hit(damage: int, source: String, at: Vector3 = Vector3.INF) -> bool:
	if not super(damage, source, at):
		return false
	if dead or not CombatRules.cuts(source):
		return true
	var from: Vector3 = at
	if not from.is_finite():
		var player: PlayerBody = _player()
		from = player.global_position if player != null else global_position
	var away: Vector3 = EnemyBrain.flat_dir(from, global_position)
	for part: int in limbs.cut(_parts.root.to_local(from), damage):
		SeveredLimb.spawn(get_parent(), _parts.limbs[part], _material, away, _rng)
		_parts.limbs[part].visible = false
	brain.limb_scale = _limb_scale()
	return true


func _make_limbs() -> LimbSet:
	match type:
		Kind.THIEF:
			return LimbSet.new(LimbSet.HANDS)
		Kind.TURRET:
			return LimbSet.new(LimbSet.BARREL, true)
		Kind.BIRD:
			return LimbSet.new(LimbSet.WINGS)
	return LimbSet.new(LimbSet.TOAD_LEGS)


func _limb_scale() -> float:
	match type:
		Kind.THIEF:
			return limbs.scale(Cfg.Enemies.THIEF_NO_HANDS_SCALE)
		Kind.TURRET:
			return limbs.scale(Cfg.Enemies.TURRET_NO_BARREL_SCALE)
		Kind.BIRD:
			return limbs.scale(Cfg.Enemies.BIRD_NO_WINGS_SCALE)
	return limbs.scale(Cfg.Enemies.HOPPER_NO_LEGS_SCALE)


## Turns the model toward the side it lost. A negative angle around Z is its right.
func _update_visuals(delta: float) -> void:
	super(delta)
	if type != Kind.BIRD and type != Kind.HOPPER:
		return
	_lean_to(limbs.lean(), delta)


func _lean_to(side: float, delta: float) -> void:
	var root: Node3D = _parts.root
	var lean: float = -side * Cfg.Enemies.LIMP_LEAN
	root.rotation.z = move_toward(root.rotation.z, lean, Cfg.Enemies.LIMB_LEAN_SPEED * delta)
