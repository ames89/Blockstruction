class_name TurretBrain
extends EnemyBrain
## Turret (and elite): turns toward you, glows 0.4 s and fires every 1.8 s.

enum State { IDLE, AIM }

var yaw: float = 0.0  ## the barrel looks along (-sin yaw, 0, -cos yaw)
var fire: bool = false  ## one step: shoot now

var _cooldown: float = Cfg.Enemies.TURRET_FIRE_INTERVAL


func _init() -> void:
	state = State.IDLE


func is_idle() -> bool:
	return state == State.IDLE


func state_name() -> String:
	return State.keys()[state]


static func yaw_to(dir: Vector3) -> float:
	return atan2(-dir.x, -dir.z)


static func direction_of(yaw_value: float) -> Vector3:
	return Vector3(-sin(yaw_value), 0.0, -cos(yaw_value))


func _on_stunned() -> void:
	fire = false


func _think(delta: float, s: Sense) -> void:
	fire = false
	wish = Vector3.ZERO
	var sees: bool = (
		s.target_alive
		and s.can_see
		and s.self_pos.distance_to(s.target_pos) <= Cfg.Enemies.TURRET_SIGHT
	)
	if not sees:
		state = State.IDLE
		_cooldown = Cfg.Enemies.TURRET_FIRE_INTERVAL
		return
	state = State.AIM
	var wanted: float = yaw_to(flat(s.target_pos - s.self_pos))
	var diff: float = wrapf(wanted - yaw, -PI, PI)
	var turn: float = Cfg.Enemies.TURRET_TURN_SPEED * delta
	yaw = wrapf(yaw + clampf(diff, -turn, turn), -PI, PI)
	var aligned: bool = absf(wrapf(wanted - yaw, -PI, PI)) <= Cfg.Enemies.TURRET_AIM_TOLERANCE
	_cooldown = maxf(_cooldown - delta, 0.0)
	telegraph = _cooldown <= _warn_time(Cfg.Enemies.TURRET_TELEGRAPH)
	if _cooldown <= 0.0 and aligned:
		fire = true
		telegraph = false
		_cooldown = Cfg.Enemies.TURRET_FIRE_INTERVAL
