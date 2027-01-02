class_name WormEnemy
extends EnemyBase
## A worm made of voxels. The node is the head; the other voxels follow its trail.
## A hit breaks the closest voxel and the worm splits there: this node keeps the
## front piece and each other piece becomes a new worm. All the pieces share
## `family`: the enemy is dead when none is left, and its first piece is the one
## that becomes the whole worm again on a respawn.

var family: Array[WormEnemy] = []
var trail: WormTrail = null
var voxels: PackedVector3Array = PackedVector3Array()  ## center of each one, head first

var _segments: Array[Node3D] = []
var _stripe: StandardMaterial3D = null
var _climbed: float = 0.0
var _wave: float = 0.0
var _rear: float = 0.0
var _is_new_piece: bool = false  ## just cut: whoever cut it gives it its shape


func contact_point(from: Vector3) -> Vector3:
	return voxels[WormRules.nearest(voxels, from, 1)[0]]


func reset_to_spawn() -> void:
	if dead:
		return
	if _is_new_piece:
		_is_new_piece = false
		super()
		return
	if family.is_empty():
		family.append(self)
	if family[0] != self:
		dead = true
		queue_free()
		return
	family.clear()
	family.append(self)
	super()
	_become(
		WormTrail.straight(global_position, global_basis.z, Cfg.Enemies.WORM_LENGTH),
		Cfg.Enemies.WORM_LENGTH
	)


## Without `at`, the hit comes from where the player is.
func take_hit(damage: int, source: String, at: Vector3 = Vector3.INF) -> bool:
	if dead or damage <= 0:
		return false
	var from: Vector3 = at
	if not from.is_finite():
		var player: PlayerBody = _player()
		from = player.global_position if player != null else global_position
	last_source = source
	EventBus.enemy_hit.emit(id)
	HitStop.trigger(get_tree())
	var broken: Array[int] = WormRules.nearest(voxels, from, stagger.damage(damage))
	add_stagger(Cfg.Parry.STAGGER_HIT)
	var pieces: Array[Vector2i] = WormRules.split(hp, broken)
	if pieces.is_empty():
		_die()
		return true
	for index: int in hp:
		if not pieces.any(
			func(piece: Vector2i) -> bool: return index >= piece.x and index < piece.x + piece.y
		):
			_burst(voxels[index], 1)
	_split(pieces)
	return true


func _split(pieces: Array[Vector2i]) -> void:
	var whole: WormTrail = trail
	for index: int in range(1, pieces.size()):
		_spawn_piece(whole.from_voxel(pieces[index].x), pieces[index].y, index)
	_become(whole.from_voxel(pieces[0].x), pieces[0].y)
	_startle(0)


func _spawn_piece(piece_trail: WormTrail, length: int, index: int) -> void:
	var piece: WormEnemy = WormEnemy.new()
	piece.type = Kind.WORM
	piece.id = id
	piece.position = piece_trail.points[0]
	piece.rotation.y = rotation.y
	piece._is_new_piece = true
	get_parent().add_child(piece)
	piece.spawn_pos = spawn_pos
	piece._start_yaw = _start_yaw
	piece.family = family
	family.append(piece)
	piece._become(piece_trail, length)
	piece._startle(index)


## Takes that shape and length.
func _become(new_trail: WormTrail, length: int) -> void:
	trail = new_trail
	hp = length
	global_position = trail.points[0]
	voxels = trail.place(length)
	var worm: WormBrain = brain as WormBrain
	worm.home = spawn_pos
	worm.length = length
	_climbed = 0.0
	_build_segments()
	_place_segments()


## After a cut: a moment without reacting, then it goes for the player.
func _startle(index: int) -> void:
	_flash = Cfg.Attack.FLASH_TIME
	var worm: WormBrain = brain as WormBrain
	worm.phase += PI * index
	var player: PlayerBody = _player()
	if player != null:
		worm.chase(player.global_position)
	worm.stun(Cfg.Enemies.WORM_SPLIT_STUN)


func _die() -> void:
	family.erase(self)
	super()


func _is_last_piece() -> bool:
	return family.is_empty()


func _make_brain() -> EnemyBrain:
	return WormBrain.new()


func _max_hp() -> int:
	return Cfg.Enemies.WORM_LENGTH


## One for each voxel it had left.
func _base_loot() -> int:
	return hp


func _damage() -> int:
	return WormRules.damage(hp)


## Climbs the wall in its way up to WORM_CLIMB_MAX.
func _vertical_speed(delta: float) -> float:
	if is_on_floor():
		_climbed = 0.0
	var pushing: bool = is_on_wall() and brain.wish.dot(get_wall_normal()) < 0.0
	if pushing and _climbed < Cfg.Enemies.WORM_CLIMB_MAX:
		_climbed += Cfg.Enemies.WORM_CLIMB_SPEED * delta
		return Cfg.Enemies.WORM_CLIMB_SPEED
	return super(delta)


func _move(delta: float) -> void:
	super(delta)
	trail.advance(global_position, hp)
	voxels = trail.place(hp)


func _attack(player: PlayerBody) -> void:
	var worm: WormBrain = brain as WormBrain
	if (
		worm.hurting
		and global_position.distance_to(player.global_position) <= Cfg.Enemies.WORM_HIT_RADIUS
		and player.hurt(_damage(), global_position, self)
	):
		worm.on_hit_target()


func _build_visuals() -> void:
	super()
	# The voxels are placed in the world, not relative to the head.
	_parts.root.top_level = true  # keeps where it was, so it is moved to the origin
	_parts.root.global_transform = Transform3D.IDENTITY
	_stripe = _material.duplicate() as StandardMaterial3D
	_stripe.albedo_color = Cfg.Enemies.WORM_STRIPE_COLOR


func _build_segments() -> void:
	for segment: Node3D in _segments:
		segment.queue_free()
	_segments.clear()
	for index: int in hp:
		var material: StandardMaterial3D = _material if index % 2 == 0 else _stripe
		var segment: Node3D = EnemyModel.worm_segment(index == 0, material)
		_segments.append(segment)
		_parts.root.add_child(segment)


func _update_visuals(delta: float) -> void:
	super(delta)
	_stripe.emission_energy_multiplier = _material.emission_energy_multiplier
	if brain.wish != Vector3.ZERO:
		_wave += Cfg.Enemies.WORM_WAVE_SPEED * delta
	var rearing: bool = brain.state == WormBrain.State.REAR
	_rear = move_toward(_rear, 1.0 if rearing else 0.0, delta / Cfg.Enemies.WORM_REAR_TIME)
	_place_segments()


## The back rises in a wave and the front voxels rise before a lunge.
func _place_segments() -> void:
	for index: int in _segments.size():
		var wave: float = maxf(sin(_wave - index * Cfg.Enemies.WORM_WAVE_STEP), 0.0)
		var raised: float = maxf(1.0 - float(index) / Cfg.Enemies.WORM_REAR_VOXELS, 0.0)
		var lift: float = (
			wave * Cfg.Enemies.WORM_WAVE_HEIGHT + raised * _rear * Cfg.Enemies.WORM_REAR_HEIGHT
		)
		_segments[index].position = voxels[index] + Vector3.UP * lift
		var ahead: Vector3 = -global_basis.z
		if index > 0:
			ahead = voxels[index - 1] - voxels[index]
		if Vector2(ahead.x, ahead.z).length_squared() > 0.0001:
			_segments[index].rotation.y = atan2(-ahead.x, -ahead.z)
