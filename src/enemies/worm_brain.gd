class_name WormBrain
extends EnemyBrain
## Worm: crawls around its start, snakes toward you, raises the head 0.5 s (glows)
## and lunges. The shorter it is, the faster it goes and the less it hurts.

enum State { CRAWL, CHASE, REAR, LUNGE, REST }

const CRAWL_TURN: float = 2.4  ## rad between two crawl points

var home: Vector3 = Vector3.ZERO
var length: int = Cfg.Enemies.WORM_LENGTH
var phase: float = 0.0  ## rad, so two pieces do not snake in step
var hurting: bool = false  ## true while the head can hurt

var _last_seen: Vector3 = Vector3.ZERO
var _lost_time: float = 0.0
var _timer: float = 0.0
var _lunge_dir: Vector3 = Vector3.FORWARD
var _has_hit: bool = false
var _legs: int = 0


func _init() -> void:
	state = State.CRAWL


func is_idle() -> bool:
	return state == State.CRAWL


func alert(at: Vector3) -> void:
	if state == State.CRAWL:
		chase(at)


## Goes after a target at `at`.
func chase(at: Vector3) -> void:
	state = State.CHASE
	_last_seen = at
	_lost_time = 0.0


func is_attacking() -> bool:
	return state == State.REAR or state == State.LUNGE


func state_name() -> String:
	return State.keys()[state]


## Each lunge hurts once.
func on_hit_target() -> void:
	_has_hit = true
	hurting = false


func _think(delta: float, s: Sense) -> void:
	wish = Vector3.ZERO
	face = Vector3.ZERO
	hurting = false
	phase += Cfg.Enemies.WORM_WEAVE_SPEED * delta
	var dist: float = s.self_pos.distance_to(s.target_pos)
	var sees: bool = s.target_alive and s.can_see and dist <= Cfg.Enemies.WORM_SIGHT
	match state:
		State.CRAWL:
			if sees:
				chase(s.target_pos)
			else:
				_crawl(s)
		State.CHASE:
			_chase(delta, s, sees, dist)
		State.REAR:
			telegraph = true
			face = flat_dir(s.self_pos, s.target_pos)
			_timer -= delta
			if _timer <= 0.0:
				state = State.LUNGE
				_timer = Cfg.Enemies.WORM_LUNGE_TIME
				_lunge_dir = flat(s.facing).normalized() if face == Vector3.ZERO else face
				_has_hit = false
		State.LUNGE:
			hurting = not _has_hit
			face = _lunge_dir
			wish = _lunge_dir * Cfg.Enemies.WORM_LUNGE_SPEED
			_timer -= delta
			if _timer <= 0.0:
				state = State.REST
				_timer = Cfg.Enemies.WORM_REST
		State.REST:
			_timer -= delta
			if _timer <= 0.0:
				chase(_last_seen)


func _on_stunned() -> void:
	hurting = false
	telegraph = false
	if state == State.REAR or state == State.LUNGE:
		chase(_last_seen)


func _crawl(s: Sense) -> void:
	var around: Vector3 = Vector3.FORWARD.rotated(Vector3.UP, CRAWL_TURN * _legs)
	var goal: Vector3 = home + around * Cfg.Enemies.WORM_CRAWL_RADIUS
	if flat_distance(s.self_pos, goal) <= Cfg.Enemies.PATROL_ARRIVE:
		_legs += 1
		return
	face = flat_dir(s.self_pos, goal)
	wish = face * WormRules.speed(length) * Cfg.Enemies.WORM_CRAWL_SCALE


func _chase(delta: float, s: Sense, sees: bool, dist: float) -> void:
	if sees:
		_last_seen = s.target_pos
		_lost_time = 0.0
		if dist <= Cfg.Enemies.WORM_LUNGE_RANGE:
			state = State.REAR
			_timer = Cfg.Enemies.WORM_REAR_TIME
			telegraph = true
			return
	else:
		_lost_time += delta
		if _lost_time >= Cfg.Enemies.WORM_LOSE_SIGHT_TIME:
			state = State.CRAWL
			return
	if flat_distance(s.self_pos, _last_seen) > Cfg.Enemies.PATROL_ARRIVE:
		var weave: float = sin(phase) * Cfg.Enemies.WORM_WEAVE_ANGLE
		face = flat_dir(s.self_pos, _last_seen).rotated(Vector3.UP, weave)
		wish = face * WormRules.speed(length)
