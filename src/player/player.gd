class_name PlayerBody
extends CharacterBody3D
## The sphere: feeds PlayerMotor with input and contacts, and moves the body.

const GROUP: StringName = &"player"

var motor: PlayerMotor = PlayerMotor.new()
var cam_yaw: float = 0.0  ## set by the camera
var last_input: Types.InputState = Types.InputState.new()  ## read by the camera

var _contacts: PlayerMotor.Contacts = PlayerMotor.Contacts.new()
var _step_time: float = 0.0  ## time left of the current step up
var _step_from: Vector3 = Vector3.ZERO
var _step_to: Vector3 = Vector3.ZERO
var _hurt_invuln: float = 0.0


func _ready() -> void:
	floor_snap_length = Cfg.Player.FLOOR_SNAP
	floor_max_angle = Cfg.Player.FLOOR_MAX_ANGLE
	add_to_group(GROUP)


func _physics_process(delta: float) -> void:
	_hurt_invuln = maxf(_hurt_invuln - delta, 0.0)
	last_input = InputRouter.read()
	motor.set_glider_unlocked(Game.has_flag("glider_unlocked"))
	motor.set_glider_inventory(Game.bag.generic, Game.bag.crystal, Game.bag.brisa)
	_contacts.floor_soon = _is_floor_soon()
	var result: PlayerMotor.Result = motor.step(last_input, delta, _contacts, cam_yaw)
	_emit_events(result)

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
	_check_fall()


## Back to a standing start at a point, without keeping any speed.
func respawn_at(at: Vector3) -> void:
	var was_gliding: bool = motor.state == PlayerMotor.State.GLIDE
	motor.reset()
	if was_gliding:
		_emit_glide_ended(PlayerGlider.EndReason.RESPAWN)
	velocity = Vector3.ZERO
	global_position = at
	_step_time = 0.0
	_hurt_invuln = 0.0
	_contacts = PlayerMotor.Contacts.new()


func is_hurt_invulnerable() -> bool:
	return _hurt_invuln > 0.0


## Applies damage following BAG rules. Returns false if ignored (invulnerable or dead).
func hurt(amount: int, from: Vector3) -> bool:
	if motor.state == PlayerMotor.State.DEAD:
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


## For glides cut short from outside the motor's step().
func _emit_glide_ended(reason: PlayerGlider.EndReason) -> void:
	EventBus.glide_ended.emit(PlayerGlider.reason_text(reason))


func _emit_events(result: PlayerMotor.Result) -> void:
	for event: PlayerMotor.Event in result.events:
		match event:
			PlayerMotor.Event.JUMPED:
				EventBus.jumped.emit()
			PlayerMotor.Event.DASHED:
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
				EventBus.glide_ended.emit(result.glide_ended_reason)


func _gather_contacts() -> void:
	_contacts.on_floor = is_on_floor()
	_contacts.floor_normal = get_floor_normal() if is_on_floor() else Vector3.UP
	_contacts.on_ceiling = is_on_ceiling()
	_contacts.wall_normal = Vector3.ZERO
	for i: int in get_slide_collision_count():
		var collision: KinematicCollision3D = get_slide_collision(i)
		for j: int in collision.get_collision_count():
			var normal: Vector3 = collision.get_normal(j)
			var flat: Vector3 = Vector3(normal.x, 0.0, normal.z)
			if flat.length() >= Cfg.Player.WALL_MIN_NORMAL_H:
				_contacts.wall_normal = flat.normalized()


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


func _check_fall() -> void:
	if global_position.y >= Cfg.Player.KILL_Y or motor.state == PlayerMotor.State.DEAD:
		return
	var was_gliding: bool = motor.state == PlayerMotor.State.GLIDE
	motor.kill()
	if was_gliding:
		_emit_glide_ended(PlayerGlider.EndReason.RESPAWN)
	EventBus.died.emit("fall")
