class_name PlayerBody
extends CharacterBody3D
## The sphere: feeds PlayerMotor with input and contacts, and moves the body.

const GROUP: StringName = &"player"

var motor: PlayerMotor = PlayerMotor.new()
var staff: PlayerStaff = PlayerStaff.new()
var cam_yaw: float = 0.0  ## set by the camera
var parry: ParryRules = ParryRules.new()
var control_locked: bool = false  ## story scenes: no input, no harm
var last_input: Types.InputState = Types.InputState.new()  ## read by the camera

var _contacts: PlayerMotor.Contacts = PlayerMotor.Contacts.new()
var _step_time: float = 0.0  ## time left of the current step up
var _step_from: Vector3 = Vector3.ZERO
var _step_to: Vector3 = Vector3.ZERO
var _hurt_invuln: float = 0.0
var _dash_age: float = INF  ## s since the last dash began; it outlives a rebound
var _staff_locked_time: float = 0.0
var _air_time: float = 0.0
var _dash_hits: Array[Node] = []  ## enemies this dash already hit
var _mine_rng: Rng = Rng.new(Cfg.World.SEED + Cfg.Bag.SEED_OFFSET)
var _burst_rng: Rng = Rng.new(Cfg.World.SEED + Cfg.HitBurst.SEED_OFFSET)


## Seconds since the sphere left the floor.
func air_time() -> float:
	return _air_time


func staff_locked_time() -> float:
	return _staff_locked_time


func _ready() -> void:
	floor_snap_length = Cfg.Player.FLOOR_SNAP
	floor_max_angle = Cfg.Player.FLOOR_MAX_ANGLE
	add_to_group(GROUP)


func _exit_tree() -> void:
	if staff.armed:
		disarm_staff()


func _physics_process(delta: float) -> void:
	_hurt_invuln = maxf(_hurt_invuln - delta, 0.0)
	last_input = InputRouter.read()
	if control_locked:
		last_input = Types.InputState.new()
	staff.step(delta)
	parry.step(delta)
	_dash_age += delta
	_staff_locked_time = maxf(_staff_locked_time - delta, 0.0)
	if Game.has_flag("staff_unlocked") and last_input.quick_form == 2 and not staff.armed:
		_arm_staff()
	elif last_input.quick_form == 1 and staff.armed:
		_disarm_staff()
	if last_input.attack_pressed:
		if staff.armed:
			parry.press(_is_threatened())
			_attack_staff()
		elif Game.has_flag("staff_unlocked"):
			_arm_staff()
	motor.set_glider_unlocked(Game.has_flag("glider_unlocked"))
	motor.set_glider_inventory(Game.bag.generic, Game.bag.crystal, Game.bag.brisa)
	_contacts.floor_soon = _is_floor_soon()
	var result: PlayerMotor.Result = motor.step(last_input, delta, _contacts, cam_yaw)
	_emit_events(result)
	if result.events.has(PlayerMotor.Event.POUNDED):
		_mine_pound()
		_pound_enemies()

	if _step_time > 0.0 and not _leaves_floor(result):
		_advance_step_up(delta)
		return
	_step_time = 0.0

	if _contacts.on_floor and _try_start_step_up(result.velocity, delta):
		_advance_step_up(delta)
		return

	velocity = result.velocity
	move_and_slide()
	_gather_contacts()
	_air_time = 0.0 if _contacts.on_floor else _air_time + delta
	_hit_enemies()
	if global_position.y < Cfg.Player.KILL_Y:
		fall()


## Back to a standing start at a point, without keeping any speed.
func respawn_at(at: Vector3) -> void:
	var was_gliding: bool = motor.state == PlayerMotor.State.GLIDE
	if staff.armed:
		disarm_staff()
	motor.reset()
	parry.reset()
	_dash_age = INF
	control_locked = false
	if was_gliding:
		_emit_glide_ended(PlayerGlider.EndReason.RESPAWN)
	velocity = Vector3.ZERO
	global_position = at
	_step_time = 0.0
	_hurt_invuln = 0.0
	_air_time = 0.0
	_dash_hits.clear()
	_contacts = PlayerMotor.Contacts.new()


func is_hurt_invulnerable() -> bool:
	return _hurt_invuln > 0.0


## Whether an attack that arrived now would be parried.
func can_parry() -> bool:
	if ParryRules.dash_parries(_dash_age):
		return true
	return staff.armed and parry.ready()


## Blocks the attack that is arriving, if the timing allows it. A bullet has no
## `attacker`.
func _parries(attacker: EnemyBase, from: Vector3) -> bool:
	if not can_parry():
		return false
	var source: String = "dash"
	if not ParryRules.dash_parries(_dash_age):
		source = "staff"
		parry.try_parry()
	if attacker != null:
		attacker.on_parried(source)
	var away: Vector3 = (from - global_position).normalized()
	var at: Vector3 = global_position + away * Cfg.Player.RADIUS
	HitStop.trigger(get_tree(), Cfg.Attack.WEAPON_HITSTOP)
	WeaponBurst.spawn(get_parent(), at, away, false, _burst_rng)
	EventBus.parried.emit(at)
	return true


## An announced attack is close: pressing early now locks the parry.
func _is_threatened() -> bool:
	for node: Node in get_tree().get_nodes_in_group(EnemyBase.GROUP):
		var enemy: EnemyBase = node as EnemyBase
		if enemy == null or enemy.dead or not enemy.brain.is_attacking():
			continue
		var near: Vector3 = enemy.contact_point(global_position)
		if global_position.distance_to(near) <= Cfg.Parry.THREAT_RANGE:
			return true
	return false


## Applies damage following BAG rules. Returns false if ignored (parried,
## invulnerable or dead).
func hurt(amount: int, from: Vector3, attacker: EnemyBase = null) -> bool:
	if motor.state == PlayerMotor.State.DEAD or control_locked:
		return false
	if _hurt_invuln <= 0.0 and _parries(attacker, from):
		return false
	if motor.is_attack_invulnerable() or _hurt_invuln > 0.0:
		return false
	var was_gliding: bool = motor.state == PlayerMotor.State.GLIDE
	if Game.bag.total() == 0:
		motor.kill()
		if was_gliding:
			_emit_glide_ended(PlayerGlider.EndReason.HURT)
		EventBus.died.emit("hit")
		return true
	var lost: Dictionary = Game.bag.remove(amount)
	var pickups: Node = get_tree().get_first_node_in_group(PickupSystem.GROUP)
	if pickups is PickupSystem:
		(pickups as PickupSystem).scatter(global_position, lost, Cfg.Bag.DROP_LIFETIME)
	var away: Vector3 = global_position - from
	away.y = 0.0
	if away.length_squared() < 0.0001:
		away = Vector3.BACK
	else:
		away = away.normalized()
	motor.apply_hurt(away * Cfg.Player.HURT_KNOCKBACK_H + Vector3.UP * Cfg.Player.HURT_KNOCKBACK_V)
	if was_gliding:
		_emit_glide_ended(PlayerGlider.EndReason.HURT)
	velocity = motor.velocity
	_contacts.on_floor = false
	_hurt_invuln = Cfg.Player.HURT_INVULN
	EventBus.hurt.emit(amount)
	return true


## A thief takes up to `amount` voxels. Returns how many it took, or -1 if the
## player cannot be robbed now (invulnerable or dead).
func steal(amount: int, attacker: EnemyBase = null) -> int:
	if motor.state == PlayerMotor.State.DEAD or control_locked:
		return -1
	var from: Vector3 = global_position if attacker == null else attacker.global_position
	if _hurt_invuln <= 0.0 and _parries(attacker, from):
		return -1
	if motor.is_attack_invulnerable() or _hurt_invuln > 0.0:
		return -1
	var lost: Dictionary = Game.bag.remove(mini(amount, Game.bag.total()))
	var taken: int = 0
	for kind: Variant in lost:
		var count: Variant = lost[kind]
		if count is int:
			taken += count
	if taken > 0:
		EventBus.hurt.emit(taken)
	return taken


## Dash, stomp and pound against enemies. They are decided by the motor state, never
## by the speed, and they need no weapon.
func _hit_enemies() -> void:
	if motor.state != PlayerMotor.State.DASH:
		_dash_hits.clear()
	for node: Node in get_tree().get_nodes_in_group(EnemyBase.GROUP):
		if not node is EnemyBase or (node as EnemyBase).dead:
			continue
		var enemy: EnemyBase = node as EnemyBase
		var contact: Vector3 = enemy.contact_point(global_position)
		if motor.state == PlayerMotor.State.DASH:
			if _dash_hits.has(enemy) or not CombatRules.dash_lands(global_position, contact):
				continue
			_dash_hits.append(enemy)
			if enemy.take_hit(Cfg.Attack.DASH_DAMAGE, "dash", global_position):
				motor.rebound()
				return
		elif (
			motor.state == PlayerMotor.State.AIR
			and CombatRules.stomp_lands(global_position, -motor.velocity.y, contact)
		):
			if enemy.take_hit(Cfg.Attack.STOMP_DAMAGE, "stomp", global_position):
				motor.velocity.y = Cfg.Attack.STOMP_BOUNCE
				return


func _pound_enemies() -> void:
	var feet: Vector3 = global_position + Vector3.DOWN * Cfg.Player.RADIUS
	for node: Node in get_tree().get_nodes_in_group(EnemyBase.GROUP):
		if node is EnemyBase and not (node as EnemyBase).dead:
			var enemy: EnemyBase = node as EnemyBase
			if CombatRules.pound_lands(feet, enemy.contact_point(feet)):
				enemy.take_hit(Cfg.Attack.POUND_DAMAGE, "pound", feet)


## For glides cut short from outside the motor's step().
func _emit_glide_ended(reason: PlayerGlider.EndReason) -> void:
	# A respawn restores the checkpoint bag: that flight costs nothing.
	if reason != PlayerGlider.EndReason.RESPAWN:
		_spend_flight_voxels()
	EventBus.glide_ended.emit(PlayerGlider.reason_text(reason))


## The voxels of the wings are gone once the flight is over.
func _spend_flight_voxels() -> void:
	Game.bag.remove(Cfg.Glider.FLIGHT_COST)


func _arm_staff() -> void:
	if staff.armed:
		return
	if Game.bag.total() < Cfg.Staff.ARM_COST:
		_staff_locked_time = Cfg.Staff.LOCK_MESSAGE_TIME
		return
	var taken: Dictionary = Game.bag.remove(Cfg.Staff.ARM_COST)
	for kind: Types.VoxelKind in taken:
		var count: int = taken[kind]
		Game.staff_bag.add(kind, count)
	staff.arm(Cfg.Staff.ARM_COST)


func _disarm_staff() -> void:
	_sync_staff_bag()
	staff.disarm()
	for kind: Types.VoxelKind in Cfg.Bag.LOSE_ORDER:
		Game.bag.add(kind, Game.staff_bag.get_count(kind))
	Game.staff_bag.reset()


## Drops from the held voxels what the staff has worn out.
func _sync_staff_bag() -> void:
	Game.staff_bag.remove(Game.staff_bag.total() - staff.voxels)


func arm_staff() -> bool:
	var was_armed: bool = staff.armed
	_arm_staff()
	return was_armed or staff.armed


func disarm_staff() -> void:
	_disarm_staff()


func _attack_staff() -> void:
	if not staff.armed or staff.cooldown > 0.0:
		return
	staff.combo.advance()
	EventBus.swung.emit()
	var target: Dictionary = _staff_target()
	if target.is_empty():
		return
	var broke_weapon: bool = staff.register_attack(true)
	_sync_staff_bag()
	Game.noise.staff_hit(global_position)
	EventBus.attacked.emit()
	if target.has("enemies"):
		var enemies: Array[Node3D] = target["enemies"]
		for enemy: Node3D in enemies:
			if not enemy.has_method("take_hit"):
				continue
			var spot: Vector3 = _hit_spot(enemy)
			var landed: bool = false
			if enemy is EnemyBase:
				landed = (enemy as EnemyBase).take_hit(Cfg.Staff.DAMAGE, "staff", global_position)
			else:
				landed = enemy.call("take_hit", Cfg.Staff.DAMAGE, "staff")
			if landed:
				_weapon_impact(enemy, spot)
	else:
		var world: VoxelWorld = _voxel_world()
		if world != null:
			var block_pos: Vector3i = target["pos"]
			_break_or_damage(world, block_pos, BlockDamage.Tool.STAFF)
	if broke_weapon:
		EventBus.weapon_broken.emit()
		_spawn_staff_splinters()


## Freeze and sparks when a weapon lands on `target`. `spot` is where it was hit,
## taken before the hit: a dead or cut target may no longer be there.
func _weapon_impact(target: Node3D, spot: Vector3) -> void:
	var killed: bool = target is EnemyBase and (target as EnemyBase).dead
	var away: Vector3 = (spot - global_position).normalized()
	var at: Vector3 = spot - away * Cfg.HitBurst.SURFACE_OFFSET
	HitStop.trigger(get_tree(), CombatRules.weapon_pause(killed))
	WeaponBurst.spawn(get_parent(), at, away, killed, _burst_rng)
	EventBus.weapon_hit.emit(at, killed)


## Where the next staff hit lands, for the crosshair. Empty while not armed.
## Returns {point: Vector3, on_target: bool}.
func staff_aim() -> Dictionary:
	if not staff.armed or get_viewport().get_camera_3d() == null:
		return {}
	var target: Dictionary = _staff_target()
	if target.has("enemies"):
		var enemies: Array[Node3D] = target["enemies"]
		return {"point": _hit_spot(enemies[0]), "on_target": true}
	if target.has("point"):
		return {"point": target["point"], "on_target": true}
	return {"point": _aim_origin() + _aim_direction() * Cfg.Staff.BLOCK_RAY, "on_target": false}


func _aim_origin() -> Vector3:
	return global_position + Vector3.UP * Cfg.Staff.AIM_HEIGHT


## The camera direction tilted up by AIM_LIFT, within the pitch limit.
func _aim_direction() -> Vector3:
	var forward: Vector3 = -get_viewport().get_camera_3d().global_basis.z
	var horizontal: Vector3 = Vector3(forward.x, 0.0, forward.z).normalized()
	var limit: float = Cfg.Staff.BLOCK_RAY_PITCH_MAX
	var pitch: float = clampf(
		asin(clampf(forward.y, -1.0, 1.0)) + Cfg.Staff.AIM_LIFT, -limit, limit
	)
	return horizontal * cos(pitch) + Vector3.UP * sin(pitch)


## Every enemy the swing covers or, with none, the one block it lands on.
func _staff_target() -> Dictionary:
	if get_viewport().get_camera_3d() == null:
		return {}
	var aim: Vector3 = _aim_direction()
	var enemies: Array[Node3D] = []
	for candidate: Node in get_tree().get_nodes_in_group(&"hittable"):
		if not candidate is Node3D:
			continue
		var node: Node3D = candidate as Node3D
		if PlayerStaff.in_sweep(_hit_spot(node) - global_position, aim):
			enemies.append(node)
	if not enemies.is_empty():
		return {"enemies": enemies}
	return _staff_block(aim)


## Where an attack from here touches a target.
func _hit_spot(target: Node3D) -> Vector3:
	if target is EnemyBase:
		return (target as EnemyBase).contact_point(global_position)
	return target.global_position


## The aimed block first; otherwise the closest to the aim across the swing,
## level with the sphere.
func _staff_block(aim: Vector3) -> Dictionary:
	var world: VoxelWorld = _voxel_world()
	if world == null:
		return {}
	var hit: Dictionary = _cast_staff(world, _aim_origin(), aim)
	var flat: Vector3 = Vector3(aim.x, 0.0, aim.z).normalized()
	for angle: float in PlayerStaff.sweep_angles():
		if not hit.is_empty():
			break
		hit = _cast_staff(world, global_position, flat.rotated(Vector3.UP, angle))
	return hit


func _cast_staff(world: VoxelWorld, origin: Vector3, direction: Vector3) -> Dictionary:
	var hit: Dictionary = VoxelRaycast.cast(world.grid, origin, direction, Cfg.Staff.BLOCK_RAY)
	if not hit.is_empty():
		var distance: float = hit["dist"]
		hit["point"] = origin + direction * distance
	return hit


func _mine_pound() -> void:
	var world: VoxelWorld = _voxel_world()
	Game.noise.pound(global_position)
	if world == null:
		return
	var center: Vector3i = Vector3i(
		floori(global_position.x),
		floori(global_position.y - Cfg.Player.RADIUS - 0.01),
		floori(global_position.z)
	)
	for at: Vector3i in VoxelMining.pound_layer(center):
		_break_or_damage(world, at, BlockDamage.Tool.POUND)


func _break_or_damage(world: VoxelWorld, at: Vector3i, tool: BlockDamage.Tool) -> void:
	var block: int = world.grid.get_block(at)
	var result: int = world.get_block_damage().hit(at, tool, Game.time)
	if result == BlockDamage.Result.NOTHING:
		if block != Types.BlockId.AIR:
			EventBus.block_hit.emit(at, block)
			world.show_impact_spark(at)
		return
	EventBus.block_hit.emit(at, block)
	if result == BlockDamage.Result.BROKEN:
		world.set_block(at, Types.BlockId.AIR)
		Game.changed_blocks.append([at.x, at.y, at.z, Types.BlockId.AIR])
		var count: int = VoxelMining.drop_count(block, _mine_rng)
		var pickup_node: Node = get_tree().get_first_node_in_group(PickupSystem.GROUP)
		if count > 0 and pickup_node is PickupSystem:
			(pickup_node as PickupSystem).scatter(
				Vector3(at) + Vector3.ONE * 0.5,
				{Cfg.Blocks.DROP_KIND[block]: count},
				Cfg.Bag.MINED_LIFETIME
			)
		Game.noise.block_broken(Vector3(at) + Vector3.ONE * 0.5)
		EventBus.block_broken.emit(at, block)
	else:
		world.refresh_block_crack(at, world.get_block_damage().crack_level(at, Game.time))


func _spawn_staff_splinters() -> void:
	var rng: Rng = Rng.new(Cfg.World.SEED + Cfg.Bag.SEED_OFFSET)
	for _i: int in Cfg.Staff.ARM_COST:
		var fragment: RigidBody3D = RigidBody3D.new()
		var mesh_instance: MeshInstance3D = MeshInstance3D.new()
		var collision: CollisionShape3D = CollisionShape3D.new()
		var cube: BoxMesh = BoxMesh.new()
		cube.size = Vector3.ONE * Cfg.View.ATTACHED_CUBE_SIZE
		var material: StandardMaterial3D = StandardMaterial3D.new()
		material.albedo_color = Cfg.Bag.GENERIC_COLOR
		cube.material = material
		mesh_instance.mesh = cube
		var box: BoxShape3D = BoxShape3D.new()
		box.size = cube.size
		collision.shape = box
		fragment.add_child(mesh_instance)
		fragment.add_child(collision)
		# No layer: the player and the camera never hit the splinters.
		fragment.collision_layer = 0
		fragment.position = global_position + Vector3.UP * Cfg.Player.RADIUS
		fragment.linear_velocity = Vector3(
			rng.range_float(-Cfg.Bag.SCATTER_SPREAD, Cfg.Bag.SCATTER_SPREAD),
			rng.range_float(Cfg.Bag.SCATTER_SPEED_MIN, Cfg.Bag.SCATTER_SPEED_MAX),
			rng.range_float(-Cfg.Bag.SCATTER_SPREAD, Cfg.Bag.SCATTER_SPREAD)
		)
		fragment.add_to_group(&"staff_splinters")
		get_parent().add_child(fragment)
		var timer: SceneTreeTimer = get_tree().create_timer(Cfg.Bag.MINED_LIFETIME)
		timer.timeout.connect(fragment.queue_free)


func _voxel_world() -> VoxelWorld:
	var world: Node = get_tree().get_first_node_in_group(VoxelWorld.GROUP)
	return world as VoxelWorld if world is VoxelWorld else null


func _emit_events(result: PlayerMotor.Result) -> void:
	for event: PlayerMotor.Event in result.events:
		match event:
			PlayerMotor.Event.JUMPED:
				EventBus.jumped.emit()
			PlayerMotor.Event.DASHED:
				_dash_age = 0.0
				EventBus.dashed.emit()
			PlayerMotor.Event.WALL_JUMPED:
				EventBus.wall_jumped.emit()
			PlayerMotor.Event.LANDED:
				EventBus.landed.emit(result.landed_speed)
			PlayerMotor.Event.POUNDED:
				EventBus.pounded.emit(global_position + Vector3.DOWN * Cfg.Player.RADIUS)
			PlayerMotor.Event.GLIDE_STARTED:
				EventBus.glide_started.emit()
			PlayerMotor.Event.GLIDE_ENDED:
				_spend_flight_voxels()
				EventBus.glide_ended.emit(result.glide_ended_reason)


func _gather_contacts() -> void:
	_contacts.on_floor = is_on_floor()
	_contacts.floor_normal = get_floor_normal() if is_on_floor() else Vector3.UP
	_contacts.on_ceiling = is_on_ceiling()
	_contacts.wall_normal = Vector3.ZERO
	_contacts.wall_slick = false
	var world: VoxelWorld = _voxel_world()
	for i: int in get_slide_collision_count():
		var collision: KinematicCollision3D = get_slide_collision(i)
		for j: int in collision.get_collision_count():
			var normal: Vector3 = collision.get_normal(j)
			var flat: Vector3 = Vector3(normal.x, 0.0, normal.z)
			if flat.length() < Cfg.Player.WALL_MIN_NORMAL_H:
				continue
			var slick: bool = _is_slick(world, collision, j)
			# A wall that can be grabbed wins over a slick one, as in a corner.
			if slick and _contacts.wall_normal != Vector3.ZERO and not _contacts.wall_slick:
				continue
			_contacts.wall_normal = flat.normalized()
			_contacts.wall_slick = slick


## The limits of a level (basalt and invisible barriers) give no wall jump.
func _is_slick(world: VoxelWorld, collision: KinematicCollision3D, index: int) -> bool:
	if collision.get_collider(index) is BarrierBody:
		return true
	if world == null:
		return false
	# Half a block into the wall, to land inside the cell that was hit.
	var inside: Vector3 = collision.get_position(index) - collision.get_normal(index) * 0.5
	var cell: Vector3i = Vector3i(world.to_local(inside).floor())
	return world.grid.get_block(cell) == Types.BlockId.BASALT


## Whether the fall reaches a floor before a jump pressed now leaves the buffer.
func _is_floor_soon() -> bool:
	if _contacts.on_floor or motor.velocity.y > 0.0:
		return false
	var time: float = Cfg.Player.JUMP_BUFFER
	var drop: float = -motor.velocity.y * time + 0.5 * Cfg.Player.GRAVITY * time * time
	return test_move(global_transform, Vector3.DOWN * drop)


func _leaves_floor(result: PlayerMotor.Result) -> bool:
	return result.velocity.y > 0.0 or motor.state == PlayerMotor.State.POUND


## Starts climbing when the body pushes against a ledge one block high with
## enough air above it.
func _try_start_step_up(wanted: Vector3, delta: float) -> bool:
	var flat: Vector3 = Vector3(wanted.x, 0.0, wanted.z)
	if wanted.y > 0.0:
		return false
	var into: Vector3 = _ledge_direction(flat, delta)
	if into == Vector3.ZERO or not _can_climb(into):
		return false
	_step_time = Cfg.Player.STEP_UP_TIME
	_step_from = global_position
	_step_to = global_position + _step_rise() + into * Cfg.Player.RADIUS
	return true


## Direction into the wall that `flat` pushes against fast enough, or zero.
func _ledge_direction(flat: Vector3, delta: float) -> Vector3:
	var hit: KinematicCollision3D = KinematicCollision3D.new()
	if flat.length() <= Cfg.Player.STEP_UP_MIN_SPEED:
		return Vector3.ZERO
	if not test_move(global_transform, flat * delta, hit):
		return Vector3.ZERO
	var normal: Vector3 = Vector3(hit.get_normal().x, 0.0, hit.get_normal().z)
	if normal.length() < Cfg.Player.WALL_MIN_NORMAL_H:
		return Vector3.ZERO
	var into: Vector3 = -normal.normalized()
	return into if flat.dot(into) > Cfg.Player.STEP_UP_MIN_SPEED else Vector3.ZERO


func _can_climb(into: Vector3) -> bool:
	var forward: Vector3 = into * Cfg.Player.RADIUS
	if test_move(global_transform, _step_rise()):
		return false
	var raised: Transform3D = global_transform.translated(_step_rise())
	if test_move(raised, forward):
		return false
	var headroom: float = Cfg.Player.STEP_UP_HEADROOM - 2.0 * Cfg.Player.RADIUS
	return not test_move(raised.translated(forward), Vector3.UP * headroom)


func _step_rise() -> Vector3:
	return Vector3.UP * (Cfg.Player.STEP_UP_HEIGHT + safe_margin)


func _advance_step_up(delta: float) -> void:
	_step_time = maxf(_step_time - delta, 0.0)
	var progress: float = 1.0 - _step_time / Cfg.Player.STEP_UP_TIME
	global_position = _step_from.lerp(_step_to, progress)
	velocity = Vector3.ZERO
	_contacts.on_floor = true
	_contacts.wall_normal = Vector3.ZERO
	_contacts.on_ceiling = false


## Dies by falling: out of the world or inside a kill volume. Once per death.
func fall() -> void:
	if motor.state == PlayerMotor.State.DEAD:
		return
	var was_gliding: bool = motor.state == PlayerMotor.State.GLIDE
	motor.kill()
	if was_gliding:
		_emit_glide_ended(PlayerGlider.EndReason.RESPAWN)
	EventBus.died.emit("fall")
