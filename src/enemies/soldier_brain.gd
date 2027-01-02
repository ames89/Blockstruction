class_name SoldierBrain
extends EnemyBrain
## Soldier (and elite): patrols, chases, charges 0.45 s (glows), strikes 0.15 s and rests.

enum State { PATROL, ALERT, CHASE, TELEGRAPH, STRIKE, RECOVER }

var patrol_a: Vector3 = Vector3.ZERO
var patrol_b: Vector3 = Vector3.ZERO
var strike_facing: Vector3 = Vector3.FORWARD  ## locked when the strike starts
var striking: bool = false  ## true while the strike can hurt
var strike_started: bool = false  ## one step: a strike began

var _to_b: bool = true
var _alert_point: Vector3 = Vector3.ZERO
var _last_seen: Vector3 = Vector3.ZERO
var _lost_time: float = 0.0
var _timer: float = 0.0


func _init() -> void:
	state = State.PATROL


func set_patrol(from: Vector3, to: Vector3) -> void:
	patrol_a = from
	patrol_b = to


func is_idle() -> bool:
	return state == State.PATROL


func alert(at: Vector3) -> void:
	if state != State.PATROL:
		return
	state = State.ALERT
	_alert_point = at
	_lost_time = 0.0


func is_attacking() -> bool:
	return state == State.TELEGRAPH or state == State.STRIKE


func state_name() -> String:
	return State.keys()[state]


## Seconds left of the rest after a strike; 0 in any other state.
func rest_left() -> float:
	return _timer if state == State.RECOVER else 0.0


## Whether a target at `target_pos` is inside the strike: reach and arc, from the
## facing locked at the start of the strike.
func strike_hits(from: Vector3, target_pos: Vector3) -> bool:
	var offset: Vector3 = target_pos - from
	if absf(offset.y) > Cfg.Enemies.SOLDIER_HEIGHT:
		return false
	if flat(offset).length() > Cfg.Enemies.SOLDIER_ATTACK_REACH + Cfg.Player.RADIUS:
		return false
	return in_cone(from, strike_facing, target_pos, Cfg.Enemies.SOLDIER_ATTACK_ARC)


func _think(delta: float, s: Sense) -> void:
	striking = false
	strike_started = false
	wish = Vector3.ZERO
	face = Vector3.ZERO
	var dist: float = flat_distance(s.self_pos, s.target_pos)
	var in_range: bool = s.target_alive and dist <= Cfg.Enemies.SOLDIER_SIGHT and s.can_see
	match state:
		State.PATROL:
			var cone: bool = in_cone(
				s.self_pos, s.facing, s.target_pos, Cfg.Enemies.SOLDIER_SIGHT_CONE
			)
			if in_range and cone:
				_start_chase(s)
			else:
				_patrol(s)
		State.ALERT:
			if in_range:
				_start_chase(s)
			else:
				_go_to_alert_point(delta, s)
		State.CHASE:
			_chase(delta, s, in_range, dist)
		State.TELEGRAPH:
			telegraph = true
			face = flat_dir(s.self_pos, s.target_pos)
			_timer -= delta
			if _timer <= 0.0:
				state = State.STRIKE
				_timer = Cfg.Enemies.SOLDIER_ATTACK_TIME
				strike_facing = flat(s.facing) if face == Vector3.ZERO else face
				strike_started = true
				striking = true
		State.STRIKE:
			striking = true
			_timer -= delta
			if _timer <= 0.0:
				striking = false
				state = State.RECOVER
				_timer = Cfg.Enemies.SOLDIER_ATTACK_COOLDOWN
		State.RECOVER:
			_timer -= delta
			if _timer <= 0.0:
				state = State.CHASE
				_lost_time = 0.0


func _on_stunned() -> void:
	striking = false
	telegraph = false
	if state == State.TELEGRAPH or state == State.STRIKE:
		state = State.CHASE
		_lost_time = 0.0


func _start_chase(s: Sense) -> void:
	state = State.CHASE
	_lost_time = 0.0
	_last_seen = s.target_pos


func _patrol(s: Sense) -> void:
	var goal: Vector3 = patrol_b if _to_b else patrol_a
	if flat_distance(s.self_pos, goal) <= Cfg.Enemies.PATROL_ARRIVE:
		_to_b = not _to_b
		return
	face = flat_dir(s.self_pos, goal)
	wish = face * Cfg.Enemies.SOLDIER_PATROL_SPEED * limb_scale


func _go_to_alert_point(delta: float, s: Sense) -> void:
	if flat_distance(s.self_pos, _alert_point) > Cfg.Enemies.ALERT_ARRIVE:
		face = flat_dir(s.self_pos, _alert_point)
		wish = face * Cfg.Enemies.SOLDIER_CHASE_SPEED * limb_scale
		return
	_lost_time += delta
	if _lost_time >= Cfg.Enemies.SOLDIER_LOSE_SIGHT_TIME:
		state = State.PATROL


func _chase(delta: float, s: Sense, in_range: bool, dist: float) -> void:
	if in_range:
		_lost_time = 0.0
		_last_seen = s.target_pos
	else:
		_lost_time += delta
		if _lost_time >= Cfg.Enemies.SOLDIER_LOSE_SIGHT_TIME:
			state = State.PATROL
			return
	if in_range and dist <= Cfg.Enemies.SOLDIER_ATTACK_RANGE:
		state = State.TELEGRAPH
		_timer = _warn_time(Cfg.Enemies.SOLDIER_TELEGRAPH)
		telegraph = true
		face = flat_dir(s.self_pos, s.target_pos)
		return
	if flat_distance(s.self_pos, _last_seen) > Cfg.Enemies.PATROL_ARRIVE:
		face = flat_dir(s.self_pos, _last_seen)
		wish = face * Cfg.Enemies.SOLDIER_CHASE_SPEED * limb_scale
