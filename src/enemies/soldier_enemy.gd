class_name SoldierEnemy
extends EnemyBase
## The soldier. Each point of damage of a weapon cuts the limb closest to the
## attacker: without legs it slows down, without arms it hits less. `SoldierBody`
## has the rules.

var body: SoldierBody = SoldierBody.new()

var _limp: float = 0.0
var _rng: Rng = Rng.new(Cfg.World.SEED)


func reset_to_spawn() -> void:
	super()
	if dead:
		return
	body = SoldierBody.new()
	_limp = 0.0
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
	for part: SoldierBody.Part in body.cut(_parts.root.to_local(from), damage):
		_throw_limb(part, away)
	(brain as SoldierBrain).speed_scale = body.speed_scale()
	return true


func _throw_limb(part: SoldierBody.Part, away: Vector3) -> void:
	var limb: Node3D = _parts.limbs[part]
	limb.visible = false
	SeveredLimb.spawn(get_parent(), part, limb.global_transform, _material, away, _rng)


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
	# Turning by a negative angle around Z leans it to its right.
	var lean: float = -body.lean() * Cfg.Enemies.LIMP_LEAN
	root.rotation.z = move_toward(root.rotation.z, lean, Cfg.Enemies.LIMB_LEAN_SPEED * delta)
