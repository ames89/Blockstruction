class_name PlayerMotor
extends RefCounted
## Movement rules of the sphere (pure). Owns the velocity: the node applies what
## step() returns and reports the contacts back on the next step.

enum State { GROUND, AIR, DASH, WALL_SLIDE, POUND, GLIDE, HURT, DEAD }

enum Event { JUMPED, DASHED, WALL_JUMPED, LANDED, POUNDED }

## Absorbs float error when a timer is compared with a window.
const EPSILON: float = 0.0001


## What the body touched on the previous step.
class Contacts:
	var on_floor: bool = false
	var floor_normal: Vector3 = Vector3.UP
	var wall_normal: Vector3 = Vector3.ZERO  ## zero when touching no wall
	var on_ceiling: bool = false


class Result:
	var velocity: Vector3 = Vector3.ZERO  ## velocity to move with during this step
	var events: Array[Event] = []
	var landed_speed: float = 0.0  ## downward speed, with LANDED


var state: State = State.AIR
var velocity: Vector3 = Vector3.ZERO
var air_dashes: int = Cfg.Player.AIR_DASHES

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


## Back to a standing start, for respawns and tests.
func reset() -> void:
	state = State.AIR
	velocity = Vector3.ZERO
	air_dashes = Cfg.Player.AIR_DASHES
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


## Starts hurt knockback: ignores player input until HURT_LOCK_TIME expires.
func apply_hurt(knockback: Vector3) -> void:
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
	state = State.AIR
	velocity = push
	_pound_hang = 0.0
	_pound_falling = false
	_time_since_floor = INF
	_time_since_jump = INF
	_jump_cut_done = true


func kill() -> void:
	state = State.DEAD
	velocity = Vector3.ZERO


func step(
	input: Types.InputState, delta: float, contacts: Contacts, cam_yaw: float = 0.0
) -> Result:
	var result: Result = Result.new()
	# GLIDE (T05) is not implemented yet. HURT is unused: a hit goes back to AIR
	# through knock_back(). DEAD never moves.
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
	var grounded: bool = _is_grounded(contacts)
	_try_jump(grounded, result)
	if _try_pound(input, delta, result):
		return result
	_try_dash(grounded, wish, cam_yaw, result)
	if state == State.DASH:
		_step_dash(delta, result)
		return result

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
		_wall_normal = contacts.wall_normal
		_time_since_wall = 0.0
		var into: float = velocity.dot(_wall_normal)
		if into < 0.0:
			velocity -= _wall_normal * into
	if not _is_grounded(contacts):
		return
	if state != State.GROUND and state != State.DASH and velocity.y < 0.0:
		result.events.append(Event.LANDED)
		result.landed_speed = -velocity.y
	_time_since_floor = 0.0
	if state != State.DASH:
		air_dashes = Cfg.Player.AIR_DASHES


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
	var flat: Vector3 = Vector3(velocity.x, 0.0, velocity.z)
	if wish != Vector3.ZERO:
		_dash_direction = wish.normalized()
	elif flat.length() >= Cfg.Player.DASH_DIR_MIN_SPEED:
		_dash_direction = flat.normalized()
	else:
		_dash_direction = Vector3.FORWARD.rotated(Vector3.UP, cam_yaw)
	state = State.DASH
	_dash_time = Cfg.Player.DASH_TIME
	_dash_cooldown = Cfg.Player.DASH_COOLDOWN
	_dash_buffer = 0.0
	_time_since_jump = INF
	result.events.append(Event.DASHED)


func _step_dash(delta: float, result: Result) -> void:
	velocity = _dash_direction * Cfg.Player.DASH_SPEED
	result.velocity = velocity
	_dash_time -= delta
	if _dash_time <= EPSILON:
		velocity *= Cfg.Player.DASH_EXIT_KEEP
		_dash_invuln = Cfg.Player.DASH_INVULN_EXTRA
		state = State.AIR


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
	return Cfg.Player.GRAVITY * (Cfg.Player.JUMP_HOLD_GRAVITY_SCALE if holding else 1.0)
