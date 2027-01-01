class_name PlayerMotor
extends RefCounted
## Movement rules of the sphere (pure). Owns the velocity: the node applies what
## step() returns and reports the contacts back on the next step.

enum State { GROUND, AIR, DASH, WALL_SLIDE, POUND, GLIDE, HURT, DEAD }

enum Event { JUMPED, DASHED, WALL_JUMPED, LANDED, POUNDED, GLIDE_STARTED, GLIDE_ENDED }

## Absorbs float error when a timer is compared with a window.
const EPSILON: float = 0.0001


## What the body touched on the previous step.
class Contacts:
	var on_floor: bool = false
	var floor_normal: Vector3 = Vector3.UP
	var wall_normal: Vector3 = Vector3.ZERO  ## zero when touching no wall
	var wall_slick: bool = false  ## level limit: no grab, no wall jump
	var on_ceiling: bool = false
	## Falling onto a floor that the jump buffer will still reach: the press is an
	## early jump, not a request to open the wings.
	var floor_soon: bool = false


class Result:
	var velocity: Vector3 = Vector3.ZERO  ## velocity to move with during this step
	var events: Array[Event] = []
	var landed_speed: float = 0.0  ## downward speed, with LANDED
	var glide_ended_reason: String = ""


var state: State = State.AIR
var velocity: Vector3 = Vector3.ZERO
var air_dashes: int = Cfg.Player.AIR_DASHES
var air_glides: int = Cfg.Glider.AIR_GLIDES  ## recharges like the air dash
var glider: PlayerGlider = PlayerGlider.new()

var _jump_buffer: float = 0.0
var _dash_buffer: float = 0.0
var _time_since_floor: float = INF
var _time_since_wall: float = INF
var _wall_normal: Vector3 = Vector3.ZERO
var _time_since_jump: float = INF  ## only ground jumps, for hold and cut
var _jump_cut_done: bool = true
var _time_since_wall_jump: float = INF
var _wall_jump_normal: Vector3 = Vector3.ZERO
var _dash_time: float = 0.0
var _dash_cooldown: float = 0.0
var _dash_direction: Vector3 = Vector3.FORWARD
var _dash_invuln: float = 0.0
var _pound_hang: float = 0.0
var _pound_cooldown: float = 0.0
var _pound_falling: bool = false
var _pound_invuln: float = 0.0
var _hurt_lock: float = 0.0
var _glider_unlocked: bool = false
var _glider_generic: int = 0
var _glider_crystal: int = 0
var _glider_brisa: int = 0
var _updraft_count: int = 0


## Back to a standing start, for respawns and tests. Keeps the updraft count: the
## areas own it, and they report the exit when the body teleports out.
func reset() -> void:
	state = State.AIR
	velocity = Vector3.ZERO
	air_dashes = Cfg.Player.AIR_DASHES
	air_glides = Cfg.Glider.AIR_GLIDES
	_jump_buffer = 0.0
	_dash_buffer = 0.0
	_time_since_floor = INF
	_time_since_wall = INF
	_time_since_jump = INF
	_time_since_wall_jump = INF
	_jump_cut_done = true
	_dash_time = 0.0
	_dash_cooldown = 0.0
	_dash_invuln = 0.0
	_pound_hang = 0.0
	_pound_cooldown = 0.0
	_pound_falling = false
	_pound_invuln = 0.0
	_hurt_lock = 0.0
	_glider_unlocked = false
	_glider_generic = 0
	_glider_crystal = 0
	_glider_brisa = 0
	glider.reset()


func set_glider_unlocked(unlocked: bool) -> void:
	_glider_unlocked = unlocked


func set_glider_inventory(generic: int, crystal: int = 0, brisa: int = 0) -> void:
	_glider_generic = maxi(0, generic)
	_glider_crystal = maxi(0, crystal)
	_glider_brisa = maxi(0, brisa)


func enter_updraft() -> void:
	_updraft_count += 1


func exit_updraft() -> void:
	_updraft_count = maxi(0, _updraft_count - 1)


func is_in_updraft() -> bool:
	return _updraft_count > 0


## Starts hurt knockback: ignores player input until HURT_LOCK_TIME expires.
func apply_hurt(knockback: Vector3) -> void:
	glider.end()
	state = State.HURT
	velocity = knockback
	_hurt_lock = Cfg.Player.HURT_LOCK_TIME
	_jump_buffer = 0.0
	_dash_buffer = 0.0
	_time_since_jump = INF
	_pound_falling = false


## Attack invulnerability (pure): active during DASH (+ extra) and during
## POUND fall (+ extra). POUND hang and normal falls remain vulnerable.
func is_attack_invulnerable() -> bool:
	return (
		state == State.DASH
		or _dash_invuln > 0.0
		or (state == State.POUND and _pound_falling)
		or _pound_invuln > 0.0
	)


## Throws the sphere back after a hit, cancelling a pound and any jump in progress.
func knock_back(push: Vector3) -> void:
	glider.end()
	state = State.AIR
	velocity = push
	_pound_hang = 0.0
	_pound_falling = false
	_time_since_floor = INF
	_time_since_jump = INF
	_jump_cut_done = true


## A dash that lands on an enemy: bounces back and recharges the air dash and the
## dash wait, so the next dash is free. Keeps the extra invulnerability.
func rebound() -> void:
	if state != State.DASH:
		return
	glider.end()
	velocity = -_dash_direction * Cfg.Attack.DASH_REBOUND
	state = State.AIR
	_dash_time = 0.0
	_dash_cooldown = 0.0
	_dash_invuln = Cfg.Player.DASH_INVULN_EXTRA
	air_dashes = Cfg.Player.AIR_DASHES


func kill() -> void:
	glider.end()
	state = State.DEAD
	velocity = Vector3.ZERO


func step(
	input: Types.InputState, delta: float, contacts: Contacts, cam_yaw: float = 0.0
) -> Result:
	var result: Result = Result.new()
	# HURT is handled via _hurt_lock. DEAD never moves.
	if state == State.DEAD:
		return result

	_tick_timers(input, delta)
	_read_contacts(contacts, result)
	if _hurt_lock > 0.0:
		state = State.HURT
		var old_hurt_vy: float = velocity.y
		velocity.y = maxf(old_hurt_vy - Cfg.Player.GRAVITY * delta, -Cfg.Player.MAX_FALL_SPEED)
		result.velocity = Vector3(velocity.x, (old_hurt_vy + velocity.y) * 0.5, velocity.z)
		return result
	if state == State.POUND:
		_step_pound(delta, result)
		return result

	var wish: Vector3 = _wish_direction(input.move, cam_yaw)
	if state == State.GLIDE:
		_step_glide(input, delta, contacts, wish, cam_yaw, result)
	else:
		var grounded: bool = _is_grounded(contacts)
		_try_jump(grounded, result)
		if _try_open_wings(contacts, wish, cam_yaw, result):
			return result
		if not _try_pound(input, delta, result):
			_try_dash(grounded, wish, cam_yaw, result)
			if state == State.DASH:
				_step_dash(delta, result)
			else:
				_move_horizontal(wish, grounded, delta)
				var old_vy: float = velocity.y
				if _is_grounded(contacts):
					state = State.GROUND
					velocity.y = 0.0
					old_vy = 0.0
				else:
					state = State.AIR
					old_vy = _apply_jump_cut(input, old_vy)
					velocity.y = maxf(old_vy - _gravity(input) * delta, -Cfg.Player.MAX_FALL_SPEED)
					if _wall_is_usable() and _time_since_wall <= 0.0 and velocity.y < 0.0:
						state = State.WALL_SLIDE
						velocity.y = maxf(velocity.y, -Cfg.Player.WALL_SLIDE_MAX_FALL)
						old_vy = maxf(old_vy, -Cfg.Player.WALL_SLIDE_MAX_FALL)
				# The average of the old and new speed gives exact jump heights.
				result.velocity = Vector3(velocity.x, (old_vy + velocity.y) * 0.5, velocity.z)
	return result


func _tick_timers(input: Types.InputState, delta: float) -> void:
	_jump_buffer = maxf(_jump_buffer - delta, 0.0)
	_dash_buffer = maxf(_dash_buffer - delta, 0.0)
	if input.jump_pressed:
		_jump_buffer = Cfg.Player.JUMP_BUFFER
	if input.dash_pressed:
		_dash_buffer = Cfg.Player.DASH_BUFFER
	_time_since_floor += delta
	_time_since_wall += delta
	_time_since_jump += delta
	_time_since_wall_jump += delta
	_dash_cooldown = maxf(_dash_cooldown - delta, 0.0)
	_dash_invuln = maxf(_dash_invuln - delta, 0.0)
	_pound_cooldown = maxf(_pound_cooldown - delta, 0.0)
	_pound_invuln = maxf(_pound_invuln - delta, 0.0)
	_hurt_lock = maxf(_hurt_lock - delta, 0.0)


func _read_contacts(contacts: Contacts, result: Result) -> void:
	if contacts.on_ceiling and velocity.y > 0.0:
		velocity.y = 0.0
	if contacts.wall_normal != Vector3.ZERO:
		var into: float = velocity.dot(contacts.wall_normal)
		if into < 0.0 and state != State.GLIDE:
			velocity -= contacts.wall_normal * into
		if not contacts.wall_slick:
			_wall_normal = contacts.wall_normal
			_time_since_wall = 0.0
	if not _is_grounded(contacts):
		return
	if state != State.GROUND and state != State.DASH and velocity.y < 0.0:
		result.events.append(Event.LANDED)
		result.landed_speed = -velocity.y
	_time_since_floor = 0.0
	if state != State.DASH:
		air_dashes = Cfg.Player.AIR_DASHES
		air_glides = Cfg.Glider.AIR_GLIDES


## A floor contact does not count while moving up: the body is leaving it.
func _is_grounded(contacts: Contacts) -> bool:
	return contacts.on_floor and velocity.y <= 0.0


func _wish_direction(move: Vector2, cam_yaw: float) -> Vector3:
	var clamped: Vector2 = move.limit_length(1.0)
	return Vector3(clamped.x, 0.0, clamped.y).rotated(Vector3.UP, cam_yaw)


func _wall_is_usable() -> bool:
	if _time_since_wall_jump > Cfg.Player.WALL_SAME_REGRAB:
		return true
	return _wall_normal.dot(_wall_jump_normal) <= Cfg.Player.WALL_SAME_DOT


func _try_jump(grounded: bool, result: Result) -> void:
	if _jump_buffer <= 0.0 or state == State.DASH:
		return
	if grounded or _time_since_floor <= Cfg.Player.COYOTE_TIME + EPSILON:
		velocity.y = Cfg.Player.JUMP_SPEED
		_time_since_jump = 0.0
		_jump_cut_done = false
		result.events.append(Event.JUMPED)
	elif _time_since_wall <= Cfg.Player.WALL_JUMP_WINDOW + EPSILON and _wall_is_usable():
		velocity = _wall_normal * Cfg.Player.WALL_JUMP_H
		velocity.y = Cfg.Player.WALL_JUMP_V
		_wall_jump_normal = _wall_normal
		_time_since_wall_jump = 0.0
		_time_since_wall = INF
		_time_since_jump = INF
		air_dashes = Cfg.Player.AIR_DASHES
		air_glides = Cfg.Glider.AIR_GLIDES
		result.events.append(Event.WALL_JUMPED)
	else:
		return
	_jump_buffer = 0.0
	_time_since_floor = INF
	state = State.AIR


func _try_pound(input: Types.InputState, delta: float, result: Result) -> bool:
	var airborne: bool = state == State.AIR or state == State.WALL_SLIDE
	var left_floor: bool = _time_since_floor > 0.0
	if not input.pound_pressed or not airborne or not left_floor or _pound_cooldown > 0.0:
		return false
	state = State.POUND
	velocity = Vector3.ZERO
	_pound_hang = Cfg.Player.POUND_HANG - delta  # this step already hangs
	_pound_falling = false
	_jump_buffer = 0.0
	_time_since_jump = INF
	result.velocity = Vector3.ZERO
	return true


func _step_pound(delta: float, result: Result) -> void:
	# Landing is seen by _read_contacts() while velocity.y is still negative.
	if result.events.has(Event.LANDED):
		result.events.erase(Event.LANDED)
		result.events.append(Event.POUNDED)
		velocity = Vector3(0.0, Cfg.Player.POUND_BOUNCE, 0.0)
		_pound_cooldown = Cfg.Player.POUND_COOLDOWN
		_pound_falling = false
		_pound_invuln = Cfg.Player.POUND_INVULN_EXTRA
		_time_since_floor = INF
		state = State.AIR
	elif _pound_hang > delta * 0.5:  # nearest whole step
		_pound_hang -= delta
		_pound_falling = false
		velocity = Vector3.ZERO
	else:
		_pound_falling = true
		velocity = Vector3(0.0, -Cfg.Player.POUND_SPEED, 0.0)
	result.velocity = velocity


func _try_dash(grounded: bool, wish: Vector3, cam_yaw: float, result: Result) -> void:
	if _dash_buffer <= 0.0 or _dash_cooldown > 0.0 or state == State.DASH:
		return
	var from_floor: bool = grounded and velocity.y <= 0.0
	if not from_floor:
		if air_dashes <= 0:
			return
		air_dashes -= 1
	_dash_direction = _aim_direction(wish, cam_yaw)
	state = State.DASH
	_dash_time = Cfg.Player.DASH_TIME
	_dash_cooldown = Cfg.Player.DASH_COOLDOWN
	_dash_buffer = 0.0
	_time_since_jump = INF
	result.events.append(Event.DASHED)


## Where a dash or a glide starts: input, then movement, then camera.
func _aim_direction(wish: Vector3, cam_yaw: float) -> Vector3:
	var flat: Vector3 = Vector3(velocity.x, 0.0, velocity.z)
	if wish != Vector3.ZERO:
		return wish.normalized()
	if flat.length() >= Cfg.Player.DASH_DIR_MIN_SPEED:
		return flat.normalized()
	return Vector3.FORWARD.rotated(Vector3.UP, cam_yaw)


func _step_dash(delta: float, result: Result) -> void:
	velocity = _dash_direction * Cfg.Player.DASH_SPEED
	result.velocity = velocity
	_dash_time -= delta
	if _dash_time <= EPSILON:
		velocity *= Cfg.Player.DASH_EXIT_KEEP
		_dash_invuln = Cfg.Player.DASH_INVULN_EXTRA
		state = State.AIR


## Double jump: a jump press in the air that _try_jump() could not use. The press
## stays in the buffer, so touching a floor or wall right away still jumps.
func _try_open_wings(contacts: Contacts, wish: Vector3, cam_yaw: float, result: Result) -> bool:
	if _jump_buffer <= 0.0 or state == State.DASH or not _glider_unlocked or air_glides <= 0:
		return false
	var near_wall: bool = _time_since_wall <= Cfg.Player.WALL_JUMP_WINDOW + EPSILON
	if _is_grounded(contacts) or contacts.floor_soon or near_wall:
		return false
	if not glider.start(_glider_generic, _glider_crystal, _glider_brisa):
		return false
	air_glides -= 1
	velocity = _aim_direction(wish, cam_yaw) * Cfg.Glider.SPEED
	velocity.y = Cfg.Glider.LIFT_START
	_time_since_jump = INF
	state = State.GLIDE
	result.events.append(Event.GLIDE_STARTED)
	result.velocity = velocity
	return true


func _step_glide(
	input: Types.InputState,
	delta: float,
	contacts: Contacts,
	wish: Vector3,
	cam_yaw: float,
	result: Result
) -> void:
	if _is_grounded(contacts):
		_end_glide(PlayerGlider.EndReason.FLOOR, result)
		state = State.GROUND
		velocity.y = 0.0
		result.velocity = velocity
		return
	if input.jump_pressed:
		_end_glide(PlayerGlider.EndReason.JUMP, result)
		state = State.AIR
		_jump_buffer = 0.0
		_time_since_wall = INF
		result.velocity = velocity
		return
	if input.pound_pressed and _pound_cooldown <= 0.0:
		_end_glide(PlayerGlider.EndReason.POUND, result)
		state = State.AIR
		_time_since_floor = INF
		_try_pound(input, delta, result)
		return
	_try_dash(false, wish, cam_yaw, result)
	if state == State.DASH:
		_end_glide(PlayerGlider.EndReason.DASH, result)
		_step_dash(delta, result)
		return
	if _glide_hits_wall(contacts, result):
		return
	if not glider.step(delta, is_in_updraft()):
		_end_glide(PlayerGlider.EndReason.TIME, result)
		state = State.AIR
		result.velocity = velocity
		return

	var flat: Vector3 = Vector3(velocity.x, 0.0, velocity.z)
	var facing: Vector3 = flat.normalized() if flat.length_squared() > 0.0001 else Vector3.FORWARD
	if wish != Vector3.ZERO:
		var wanted: Vector3 = wish.normalized()
		var max_turn: float = glider.turn_speed * delta
		var signed: float = facing.signed_angle_to(wanted, Vector3.UP)
		facing = facing.rotated(Vector3.UP, clampf(signed, -max_turn, max_turn)).normalized()
	flat = facing * Cfg.Glider.SPEED
	velocity.x = flat.x
	velocity.z = flat.z

	var old_vy: float = velocity.y
	if is_in_updraft():
		var max_up: float = Cfg.Updraft.GLIDE_MAX_UP * glider.updraft_scale
		velocity.y = minf(old_vy + Cfg.Updraft.GLIDE_ACCEL * delta, max_up)
	else:
		velocity.y = maxf(old_vy - Cfg.Glider.SINK_ACCEL * delta, -Cfg.Glider.SINK_MAX)
	result.velocity = Vector3(velocity.x, (old_vy + velocity.y) * 0.5, velocity.z)


## Head-on ends in the air; sideways grabs the wall, ready for a wall jump.
## A slick wall cannot be grabbed: sideways the glide just goes on.
func _glide_hits_wall(contacts: Contacts, result: Result) -> bool:
	var wall: Vector3 = contacts.wall_normal
	if wall == Vector3.ZERO:
		return false
	var flat: Vector3 = Vector3(velocity.x, 0.0, velocity.z)
	var head_on: bool = -flat.normalized().dot(wall) > Cfg.Glider.HEAD_ON_NORMAL
	if contacts.wall_slick and not head_on:
		return false
	velocity -= wall * minf(velocity.dot(wall), 0.0)
	if head_on:
		_end_glide(PlayerGlider.EndReason.WALL, result)
		state = State.AIR
	else:
		_end_glide(PlayerGlider.EndReason.WALL_SIDE, result)
		state = State.WALL_SLIDE
		velocity.y = maxf(velocity.y, -Cfg.Player.WALL_SLIDE_MAX_FALL)
	result.velocity = velocity
	return true


func _end_glide(reason: PlayerGlider.EndReason, result: Result) -> void:
	glider.end()
	result.events.append(Event.GLIDE_ENDED)
	result.glide_ended_reason = PlayerGlider.reason_text(reason)


func _move_horizontal(wish: Vector3, grounded: bool, delta: float) -> void:
	var accel: float = Cfg.Player.GROUND_ACCEL
	if not grounded:
		if _time_since_wall_jump < Cfg.Player.WALL_JUMP_LOCK - EPSILON:
			accel = Cfg.Player.WALL_JUMP_LOCK_ACCEL
		elif wish == Vector3.ZERO:
			accel = Cfg.Player.AIR_ACCEL_NO_INPUT
		else:
			accel = Cfg.Player.AIR_ACCEL
	var target: Vector3 = wish * Cfg.Player.ROLL_SPEED
	var weight: float = minf(1.0, accel * delta)
	velocity.x += (target.x - velocity.x) * weight
	velocity.z += (target.z - velocity.z) * weight


func _apply_jump_cut(input: Types.InputState, vy: float) -> float:
	if _jump_cut_done or input.jump_held or vy <= 0.0:
		return vy
	_jump_cut_done = true
	if _time_since_jump > Cfg.Player.JUMP_CUT_WINDOW + EPSILON:
		return vy
	return vy * Cfg.Player.JUMP_CUT_SCALE


func _gravity(input: Types.InputState) -> float:
	var holding: bool = (
		input.jump_held and velocity.y > 0.0 and _time_since_jump < Cfg.Player.JUMP_HOLD_TIME
	)
	var base: float = Cfg.Player.GRAVITY
	if is_in_updraft():
		base *= Cfg.Updraft.SPHERE_GRAVITY_SCALE
	return base * (Cfg.Player.JUMP_HOLD_GRAVITY_SCALE if holding else 1.0)
