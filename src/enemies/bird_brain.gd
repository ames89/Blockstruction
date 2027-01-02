class_name BirdBrain
extends EnemyBrain
## Bird: circles 8 m wide and 8 m above its anchor. If you stay in the air it
## screeches 0.5 s, dives at where you will be, hangs there a moment so it can be
## hit, climbs back and waits 2.5 s.

enum State { PATROL, TELEGRAPH, DIVE, HOVER, RISE, WAIT }

var anchor: Vector3 = Vector3.ZERO
var dive_target: Vector3 = Vector3.ZERO
var diving: bool = false  ## true while a dive can hit

var _timer: float = 0.0
var _dive_time: float = 0.0


func _init() -> void:
	state = State.PATROL


func is_idle() -> bool:
	return state == State.PATROL


func is_attacking() -> bool:
	return state == State.TELEGRAPH or state == State.DIVE


func state_name() -> String:
	return State.keys()[state]


## The dive landed.
func on_hit_target() -> void:
	if state == State.DIVE:
		_start_hover()


## Whether the target is somewhere the bird goes for.
func detects(s: Sense) -> bool:
	return (
		s.target_alive
		and s.self_pos.distance_to(s.target_pos) <= Cfg.Enemies.BIRD_SIGHT
		and (s.target_gliding or s.target_air_time > Cfg.Enemies.BIRD_MIN_AIR_TIME)
	)


func _on_stunned() -> void:
	diving = false
	if state == State.TELEGRAPH or state == State.DIVE or state == State.HOVER:
		state = State.RISE


func _think(delta: float, s: Sense) -> void:
	diving = false
	wish = Vector3.ZERO
	face = Vector3.ZERO
	match state:
		State.PATROL:
			_fly_circle(s)
			if detects(s):
				state = State.TELEGRAPH
				_timer = _warn_time(Cfg.Enemies.BIRD_TELEGRAPH)
		State.TELEGRAPH:
			telegraph = true
			face = flat_dir(s.self_pos, s.target_pos)
			_timer -= delta
			if _timer <= 0.0:
				dive_target = s.target_pos + s.target_vel * Cfg.Enemies.BIRD_PREDICT_TIME
				state = State.DIVE
				_dive_time = 0.0
		State.DIVE:
			diving = true
			telegraph = true
			_dive_time += delta
			var to_target: Vector3 = dive_target - s.self_pos
			if (
				to_target.length() <= Cfg.Enemies.BIRD_ARRIVE_DIST
				or _dive_time >= Cfg.Enemies.BIRD_DIVE_MAX_TIME
			):
				diving = false
				_start_hover()
			else:
				wish = to_target.normalized() * Cfg.Enemies.BIRD_DIVE_SPEED * limb_scale
				face = flat_dir(s.self_pos, dive_target)
		State.HOVER:
			_timer -= delta
			if _timer <= 0.0:
				state = State.RISE
		State.RISE:
			_fly_circle(s)
			if (
				s.self_pos.y
				>= anchor.y + Cfg.Enemies.BIRD_CIRCLE_HEIGHT - Cfg.Enemies.BIRD_ARRIVE_DIST
			):
				state = State.WAIT
				_timer = Cfg.Enemies.BIRD_COOLDOWN
		State.WAIT:
			_fly_circle(s)
			_timer -= delta
			if _timer <= 0.0:
				state = State.PATROL


func _start_hover() -> void:
	state = State.HOVER
	_timer = Cfg.Enemies.BIRD_HOVER_TIME


## Flies around the circle above the anchor: along the tangent, pulled toward the
## circle (radius and height) so it also finds its way back after a dive.
func _fly_circle(s: Sense) -> void:
	var around: Vector3 = flat(s.self_pos - anchor)
	var radial: Vector3 = (
		around.normalized() if around.length_squared() > 0.000001 else Vector3.RIGHT
	)
	var tangent: Vector3 = Vector3(-radial.z, 0.0, radial.x)
	var circle_point: Vector3 = (
		anchor
		+ radial * Cfg.Enemies.BIRD_CIRCLE_RADIUS
		+ Vector3.UP * Cfg.Enemies.BIRD_CIRCLE_HEIGHT
	)
	var pull: Vector3 = (circle_point - s.self_pos) * Cfg.Enemies.BIRD_CIRCLE_PULL
	wish = (tangent * Cfg.Enemies.BIRD_PATROL_SPEED * limb_scale + pull).limit_length(
		Cfg.Enemies.BIRD_PATROL_SPEED * limb_scale
	)
	face = flat(wish).normalized() if flat(wish).length_squared() > 0.000001 else Vector3.ZERO
