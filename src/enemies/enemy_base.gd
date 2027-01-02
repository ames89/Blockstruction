class_name EnemyBase
extends CharacterBody3D
## One enemy node. It feeds its brain (pure), applies the movement the brain asks
## for, resolves what the brain attacks and draws the cube model. The origin is
## the center of the body. The bird has no collision with the world: its mask is 0.

enum Kind { SOLDIER, THIEF, TURRET, BIRD, HOPPER, WORM }

const GROUP: StringName = &"enemies"
const HITTABLE: StringName = &"hittable"
const LAYER: int = 2  ## bit value of the enemy collision layer

@export var type: Kind = Kind.SOLDIER
@export var elite: bool = false
@export var id: String = ""
@export var fragment_id: String = "F1"
## Soldier: second patrol point relative to where it spawns. Zero stands guard.
@export var patrol_offset: Vector3 = Vector3.ZERO

var state: String:
	get:
		return brain.state_name() if brain != null else ""
var hp: int = 1
var spawn_pos: Vector3 = Vector3.ZERO
var alert_target: Vector3 = Vector3.ZERO
var brain: EnemyBrain = null
var last_source: String = ""
var dead: bool = false
var stagger: StaggerMeter = null

var _bar: StaggerBar = null
var _dealt: int = 0  ## damage of the last hit that landed

var _material: StandardMaterial3D = StandardMaterial3D.new()
var _parts: EnemyModel.Parts = null
var _flash: float = 0.0
var _strike_landed: bool = false
var _wing_phase: float = 0.0
var _sink: float = 0.0
var _world: VoxelWorld = null
var _start_yaw: float = 0.0


func _ready() -> void:
	if not id.is_empty() and Game.dead_enemies.has(id):
		dead = true  # it may still get a physics step before it is freed
		queue_free()
		return
	add_to_group(GROUP)
	add_to_group(HITTABLE)
	spawn_pos = global_position
	_start_yaw = rotation.y
	_build_visuals()
	_bar = StaggerBar.new()
	_bar.position.y = half_height() + Cfg.Parry.BAR_LIFT
	add_child(_bar)
	reset_to_spawn()
	if type == Kind.BIRD:
		collision_layer = 0
		collision_mask = 0
	else:
		collision_layer = LAYER
		collision_mask = 1
		_build_collision()


func _physics_process(delta: float) -> void:
	if dead:
		return
	var player: PlayerBody = _player()
	var sense: EnemyBrain.Sense = _build_sense(player)
	if player != null and brain.is_idle():
		if CombatRules.hears(global_position, player.global_position, Game.noise.value):
			alert_target = Game.noise.last_position
			brain.alert(alert_target)
	stagger.step(delta)
	brain.step(delta, sense)
	_move(delta)
	if player != null:
		_attack(player)
	_update_visuals(delta)
	_bar.show_meter(stagger)


## Back to how it started: place, health and a new brain (a thief loses what it
## stole). The dead stay dead.
func reset_to_spawn() -> void:
	if dead:
		return
	global_position = _start_position()
	rotation.y = _start_yaw
	velocity = Vector3.ZERO
	brain = _make_brain()
	brain.elite = elite
	hp = _max_hp()
	stagger = StaggerMeter.new(Cfg.Parry.STAGGER_MAX_ELITE if elite else Cfg.Parry.STAGGER_MAX)
	_bar.show_meter(stagger)
	alert_target = Vector3.ZERO
	last_source = ""
	_flash = 0.0
	_strike_landed = false
	_wing_phase = 0.0
	_sink = 0.0
	_parts.root.position.y = 0.0
	_material.emission_energy_multiplier = 0.0


## Dies no matter what, even a buried thief (console).
func kill() -> void:
	if not dead:
		_die()


## The point of the body closest to `_from`. Attacks measure their reach to it.
func contact_point(_from: Vector3) -> Vector3:
	return global_position


## Damage from the player or the staff. Returns whether it landed. `_at` is where
## the attack comes from; only bodies with several parts use it.
func take_hit(damage: int, source: String, _at: Vector3 = Vector3.INF) -> bool:
	if dead or damage <= 0 or not brain.can_be_hit():
		return false
	_dealt = stagger.damage(damage)
	hp -= _dealt
	last_source = source
	_flash = Cfg.Attack.FLASH_TIME
	if not brain.is_attacking() or CombatRules.interrupts(source):
		brain.stun(Cfg.Enemies.SOLDIER_STUN)
	add_stagger(Cfg.Parry.STAGGER_HIT)
	EventBus.enemy_hit.emit(id)
	HitStop.trigger(get_tree())
	if hp <= 0:
		_die()
	return true


## The player blocked its attack with `source`: the attack is cut.
func on_parried(source: String) -> void:
	brain.stun(Cfg.Parry.PARRY_STUN)
	add_stagger(ParryRules.stagger_of(source))


func add_stagger(amount: float) -> void:
	if stagger.add(amount):
		brain.stun(Cfg.Parry.STAGGER_TIME)


func _die() -> void:
	dead = true
	var gone_id: String = id if _is_last_piece() else ""
	if not gone_id.is_empty() and not Game.dead_enemies.has(gone_id):
		Game.dead_enemies.append(gone_id)
	EventBus.enemy_died.emit(gone_id, global_position)
	var stolen: int = 0
	if brain is ThiefBrain:
		stolen = (brain as ThiefBrain).stolen
	var loot: int = CombatRules.loot_count(
		_base_loot(), stolen, last_source, stagger.is_staggered()
	)
	_burst(global_position, loot)
	if elite:
		_drop_fragment()
	queue_free()


## Whether nothing of this enemy stays alive when this body dies.
func _is_last_piece() -> bool:
	return true


func _burst(at: Vector3, loot: int) -> void:
	var pickups: Node = get_tree().get_first_node_in_group(PickupSystem.GROUP)
	if pickups is PickupSystem:
		(pickups as PickupSystem).scatter(
			at + Vector3.UP * Cfg.Enemies.DEATH_HEIGHT,
			{Types.VoxelKind.GENERIC: loot},
			Cfg.Bag.LOOT_LIFETIME
		)


func _drop_fragment() -> void:
	var fragment: FragmentPickup = FragmentPickup.new()
	fragment.fragment_id = fragment_id
	get_parent().add_child(fragment)
	fragment.global_position = global_position


func _make_brain() -> EnemyBrain:
	match type:
		Kind.THIEF:
			return ThiefBrain.new()
		Kind.TURRET:
			return TurretBrain.new()
		Kind.BIRD:
			# The node is placed at the anchor; the bird starts on its circle above.
			var bird: BirdBrain = BirdBrain.new()
			bird.anchor = spawn_pos
			return bird
		Kind.HOPPER:
			var hopper: HopperBrain = HopperBrain.new()
			hopper.home = spawn_pos
			return hopper
	var soldier: SoldierBrain = SoldierBrain.new()
	soldier.set_patrol(spawn_pos, spawn_pos + patrol_offset)
	return soldier


## A bird spawns at its anchor and starts on its circle above it.
func _start_position() -> Vector3:
	if type != Kind.BIRD:
		return spawn_pos
	return (
		spawn_pos
		+ Vector3.UP * Cfg.Enemies.BIRD_CIRCLE_HEIGHT
		+ Vector3.RIGHT * Cfg.Enemies.BIRD_CIRCLE_RADIUS
	)


func _max_hp() -> int:
	match type:
		Kind.THIEF:
			return Cfg.Enemies.THIEF_HP
		Kind.TURRET:
			return Cfg.Enemies.ELITE_TURRET_HP if elite else Cfg.Enemies.TURRET_HP
		Kind.BIRD:
			return Cfg.Enemies.BIRD_HP
		Kind.HOPPER:
			return Cfg.Enemies.HOPPER_HP
	return Cfg.Enemies.ELITE_SOLDIER_HP if elite else Cfg.Enemies.SOLDIER_HP


func _base_loot() -> int:
	if elite:
		return Cfg.Enemies.ELITE_LOOT
	match type:
		Kind.THIEF:
			return Cfg.Enemies.THIEF_LOOT
		Kind.TURRET:
			return Cfg.Enemies.TURRET_LOOT
		Kind.BIRD:
			return Cfg.Enemies.BIRD_LOOT
		Kind.HOPPER:
			return Cfg.Enemies.HOPPER_LOOT
	return Cfg.Enemies.SOLDIER_LOOT


func _damage() -> int:
	match type:
		Kind.TURRET:
			return Cfg.Enemies.ELITE_TURRET_DAMAGE if elite else Cfg.Enemies.TURRET_DAMAGE
		Kind.BIRD:
			return Cfg.Enemies.BIRD_DAMAGE
		Kind.HOPPER:
			return Cfg.Enemies.HOPPER_DAMAGE
	return Cfg.Enemies.ELITE_SOLDIER_DAMAGE if elite else Cfg.Enemies.SOLDIER_DAMAGE


func _height() -> float:
	match type:
		Kind.THIEF:
			return Cfg.Enemies.THIEF_HEIGHT
		Kind.TURRET:
			return Cfg.Enemies.TURRET_HEIGHT
		Kind.BIRD:
			return Cfg.Enemies.BIRD_HEIGHT
		Kind.HOPPER:
			return Cfg.Enemies.HOPPER_HEIGHT
		Kind.WORM:
			return Cfg.Enemies.WORM_SPACING
	return Cfg.Enemies.SOLDIER_HEIGHT


## Half the body height, to put the origin on the floor.
func half_height() -> float:
	return _height() * _scale() * 0.5


func _scale() -> float:
	return Cfg.Enemies.ELITE_SIZE_SCALE if elite else 1.0


func _build_collision() -> void:
	var shape: CollisionShape3D = CollisionShape3D.new()
	var capsule: CapsuleShape3D = CapsuleShape3D.new()
	capsule.height = _height() * _scale()
	capsule.radius = minf(Cfg.Enemies.BODY_RADIUS, _height() * 0.5) * _scale()
	shape.shape = capsule
	add_child(shape)


func _build_visuals() -> void:
	_material.albedo_color = (
		Cfg.Enemies.ELITE_COLOR if elite else Cfg.Blocks.BASE_COLOR[Types.BlockId.GRID_CUBE]
	)
	_material.emission_enabled = true
	_material.emission = Cfg.Enemies.STUN_FLASH_COLOR
	_material.emission_energy_multiplier = 0.0
	_parts = EnemyModel.build(type, elite, _material)
	add_child(_parts.root)


func _player() -> PlayerBody:
	var found: Node = get_tree().get_first_node_in_group(PlayerBody.GROUP)
	return found as PlayerBody if found is PlayerBody else null


func _voxel_world() -> VoxelWorld:
	if _world == null or not is_instance_valid(_world):
		var found: Node = get_tree().get_first_node_in_group(VoxelWorld.GROUP)
		_world = found as VoxelWorld if found is VoxelWorld else null
	return _world


func _build_sense(player: PlayerBody) -> EnemyBrain.Sense:
	var sense: EnemyBrain.Sense = EnemyBrain.Sense.new()
	sense.self_pos = global_position
	sense.on_floor = is_on_floor()
	var forward: Vector3 = -global_basis.z
	sense.facing = Vector3(forward.x, 0.0, forward.z)
	if player == null:
		sense.target_alive = false
		sense.can_see = false
		return sense
	sense.target_pos = player.global_position
	sense.target_vel = player.velocity
	sense.target_alive = player.motor.state != PlayerMotor.State.DEAD
	sense.target_vulnerable = (
		player.can_parry()
		or not (player.motor.is_attack_invulnerable() or player.is_hurt_invulnerable())
	)
	sense.target_air_time = player.air_time()
	sense.target_gliding = player.motor.state == PlayerMotor.State.GLIDE
	sense.target_voxels = Game.bag.total()
	sense.can_see = _line_of_sight(sense.target_pos)
	return sense


## Whether no block lies between the eyes and `to`. Far targets are not checked.
func _line_of_sight(to: Vector3) -> bool:
	var from: Vector3 = global_position + Vector3.UP * Cfg.Enemies.LOS_EYE_HEIGHT
	var offset: Vector3 = to - from
	var distance: float = offset.length()
	if distance > Cfg.Enemies.TURRET_SIGHT + Cfg.Enemies.SOLDIER_SIGHT:
		return false
	var world: VoxelWorld = _voxel_world()
	if world == null or distance < 0.001:
		return true
	return VoxelRaycast.cast(world.grid, from, offset, distance).is_empty()


func _move(delta: float) -> void:
	var wish: Vector3 = brain.wish
	if type == Kind.BIRD:
		global_position += wish * delta
		velocity = wish
	elif type != Kind.TURRET:
		velocity.x = wish.x
		velocity.z = wish.z
		velocity.y = _vertical_speed(delta)
		move_and_slide()
	if type != Kind.TURRET and brain.face != Vector3.ZERO:
		var wanted: float = atan2(-brain.face.x, -brain.face.z)
		rotation.y = lerp_angle(rotation.y, wanted, minf(Cfg.Enemies.TURN_SPEED * delta, 1.0))


func _vertical_speed(delta: float) -> float:
	if brain.jump > 0.0:
		return brain.jump
	if is_on_floor():
		return 0.0
	return maxf(velocity.y - Cfg.Player.GRAVITY * delta, -Cfg.Player.MAX_FALL_SPEED)


func _attack(player: PlayerBody) -> void:
	if brain is SoldierBrain:
		_soldier_attack(brain as SoldierBrain, player)
	elif brain is ThiefBrain:
		var thief: ThiefBrain = brain as ThiefBrain
		if thief.steal_request > 0:
			var taken: int = player.steal(thief.steal_request, self)
			if taken >= 0:
				thief.on_stolen(taken)
	elif brain is TurretBrain:
		if (brain as TurretBrain).fire:
			_fire(player)
	elif brain is BirdBrain:
		var bird: BirdBrain = brain as BirdBrain
		if (
			bird.diving
			and global_position.distance_to(player.global_position) <= Cfg.Enemies.BIRD_HIT_RADIUS
			and player.hurt(_damage(), global_position, self)
		):
			bird.on_hit_target()
	elif brain is HopperBrain:
		var hopper: HopperBrain = brain as HopperBrain
		var reach: float = Cfg.Enemies.HOPPER_HIT_RADIUS
		if (
			hopper.hurting
			and global_position.distance_to(player.global_position) <= reach
			and player.hurt(_damage(), global_position, self)
		):
			hopper.on_hit_target()


func _soldier_attack(soldier: SoldierBrain, player: PlayerBody) -> void:
	if soldier.strike_started:
		_strike_landed = false
	if soldier.striking and not _strike_landed:
		if soldier.strike_hits(global_position, player.global_position):
			_strike_landed = true
			player.hurt(_damage(), global_position, self)


func _fire(player: PlayerBody) -> void:
	var turret: TurretBrain = brain as TurretBrain
	var muzzle: Vector3 = (
		global_position
		+ Vector3.UP * Cfg.Enemies.TURRET_MUZZLE_HEIGHT * _scale()
		+ TurretBrain.direction_of(turret.yaw) * Cfg.Enemies.TURRET_MUZZLE * _scale()
	)
	var bullet: TurretBullet = TurretBullet.new()
	bullet.damage = _damage()
	bullet.velocity = (
		(player.global_position - muzzle).normalized()
		* Cfg.Enemies.TURRET_BULLET_SPEED
		* turret.limb_scale
	)
	get_parent().add_child(bullet)
	bullet.global_position = muzzle


func _update_visuals(delta: float) -> void:
	_flash = maxf(_flash - delta, 0.0)
	var glow: float = 0.0
	if _flash > 0.0:
		glow = Cfg.Enemies.FLASH_GLOW
	elif brain.telegraph:
		glow = Cfg.Enemies.TELEGRAPH_GLOW
	_material.emission_energy_multiplier = glow
	if brain is ThiefBrain:
		var buried: bool = brain.state == ThiefBrain.State.BURIED
		_sink = move_toward(_sink, 1.0 if buried else 0.0, delta * Cfg.Enemies.BURY_SPEED)
		_parts.root.position.y = -_sink * Cfg.Enemies.THIEF_HEIGHT * Cfg.Enemies.BURY_DEPTH
	elif brain is TurretBrain:
		_parts.barrel.rotation.y = (brain as TurretBrain).yaw
	elif brain is BirdBrain:
		_wing_phase += delta * Cfg.Enemies.WING_FLAP_SPEED
		var angle: float = sin(_wing_phase) * Cfg.Enemies.WING_FLAP_ANGLE
		_parts.wing_left.rotation.z = -angle
		_parts.wing_right.rotation.z = angle
	elif brain is HopperBrain:
		_stretch_hopper(brain as HopperBrain, delta)


## Squashes to crouch and stretches in the air, with the feet on the floor.
func _stretch_hopper(hopper: HopperBrain, delta: float) -> void:
	var tall: float = 1.0
	if hopper.state == HopperBrain.State.CROUCH:
		tall = Cfg.Enemies.HOPPER_SQUASH
	elif hopper.state == HopperBrain.State.AIR:
		tall = Cfg.Enemies.HOPPER_STRETCH
	var now: float = move_toward(_parts.root.scale.y, tall, Cfg.Enemies.HOPPER_SCALE_SPEED * delta)
	var wide: float = 1.0 / sqrt(now)
	_parts.root.scale = Vector3(wide, now, wide)
	_parts.root.position.y = (now - 1.0) * Cfg.Enemies.HOPPER_HEIGHT * 0.5
