class_name HopperBrain
extends EnemyBrain
## Hopper: moves only by leaping, like a toad. It crouches (glows if it is after
## you), leaps where you are, hurts while it is in the air and rests on landing.

enum State { REST, CROUCH, AIR }

const IDLE_TURN: float = 2.4  ## rad between two idle hops, so they go around

var home: Vector3 = Vector3.ZERO
var aware: bool = false  ## it has noticed the target
var hurting: bool = false  ## true while touching it hurts

var _last_seen: Vector3 = Vector3.ZERO
var _lost_time: float = 0.0
var _timer: float = Cfg.Enemies.HOPPER_IDLE_REST
var _air_time: float = 0.0
var _air_wish: Vector3 = Vector3.ZERO
var _has_hit: bool = false
var _hops: int = 0


func _init() -> void:
	state = State.REST


## `reach` is the fraction of its whole leap.
static func jump_speed(reach: float = 1.0) -> float:
	return sqrt(2.0 * Cfg.Player.GRAVITY * Cfg.Enemies.HOPPER_LEAP_HEIGHT * reach)


## Seconds a leap takes to come back to the same height.
static func flight_time(reach: float = 1.0) -> float:
	return 2.0 * jump_speed(reach) / Cfg.Player.GRAVITY


func is_idle() -> bool:
	return not aware


func alert(at: Vector3) -> void:
	if not aware:
		_notice(at)


func is_attacking() -> bool:
	return aware and (state == State.CROUCH or state == State.AIR)


func state_name() -> String:
	return State.keys()[state]


## Each leap hurts once. It bounces off, so it does not stay on top of the target.
func on_hit_target() -> void:
	_air_wish = -_air_wish
	_has_hit = true
	hurting = false


func _think(delta: float, s: Sense) -> void:
	wish = Vector3.ZERO
	face = Vector3.ZERO
	hurting = false
	_watch(delta, s)
	var goal: Vector3 = _goal()
	match state:
		State.REST:
			_timer -= delta
			if aware:
				face = flat_dir(s.self_pos, goal)
			if _timer <= 0.0 and s.on_floor:
				state = State.CROUCH
				_timer = Cfg.Enemies.HOPPER_CROUCH
		State.CROUCH:
			telegraph = aware
			face = flat_dir(s.self_pos, goal)
			_timer -= delta
			if _timer <= 0.0:
				_leap(s, goal)
		State.AIR:
			wish = _air_wish
			hurting = not _has_hit
			telegraph = aware and hurting
			_air_time += delta
			if s.on_floor and _air_time >= Cfg.Enemies.HOPPER_MIN_AIR_TIME:
				_land()


func _on_stunned() -> void:
	hurting = false
	telegraph = false
	jump = 0.0
	_land()


func _watch(delta: float, s: Sense) -> void:
	var near: bool = s.self_pos.distance_to(s.target_pos) <= Cfg.Enemies.HOPPER_SIGHT
	if s.target_alive and s.can_see and near:
		_notice(s.target_pos)
	elif aware:
		_lost_time += delta
		if _lost_time >= Cfg.Enemies.HOPPER_LOSE_SIGHT_TIME:
			aware = false


func _notice(at: Vector3) -> void:
	if not aware and state == State.REST:
		_timer = minf(_timer, Cfg.Enemies.HOPPER_REST)
	aware = true
	_last_seen = at
	_lost_time = 0.0


func _goal() -> Vector3:
	if aware:
		return _last_seen
	var around: Vector3 = Vector3.FORWARD.rotated(Vector3.UP, IDLE_TURN * _hops)
	return home + around * Cfg.Enemies.HOPPER_IDLE_RADIUS


func _leap(s: Sense, goal: Vector3) -> void:
	var longest: float = Cfg.Enemies.HOPPER_LEAP_RANGE * limb_scale
	var distance: float = minf(flat_distance(s.self_pos, goal), longest)
	face = flat_dir(s.self_pos, goal)
	_air_wish = face * distance / flight_time(limb_scale)
	wish = _air_wish
	jump = jump_speed(limb_scale)
	state = State.AIR
	telegraph = false
	_air_time = 0.0
	_has_hit = false
	_hops += 1


func _land() -> void:
	state = State.REST
	_timer = Cfg.Enemies.HOPPER_REST if aware else Cfg.Enemies.HOPPER_IDLE_REST
	wish = Vector3.ZERO
	hurting = false
