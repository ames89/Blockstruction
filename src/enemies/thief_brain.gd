class_name ThiefBrain
extends EnemyBrain
## Thief: half buried until you come near, runs at you, steals and flees. If it is
## not killed in 6 s it buries itself again, still holding what it stole.

enum State { BURIED, CHASE, FLEE }

var stolen: int = 0
var steal_request: int = 0  ## one step: how many voxels it tries to take

var _flee_time: float = 0.0


func _init() -> void:
	state = State.BURIED


func can_be_hit() -> bool:
	return state != State.BURIED


func is_idle() -> bool:
	return state == State.BURIED


func is_warning() -> bool:
	return telegraph


func state_name() -> String:
	return State.keys()[state]


## Voxels it can hold in the hands it has left.
func steal_amount() -> int:
	return roundi(Cfg.Enemies.THIEF_STEAL * limb_scale)


func _on_stunned() -> void:
	steal_request = 0


## The node reports how many voxels the player really lost.
func on_stolen(amount: int) -> void:
	stolen += amount
	state = State.FLEE
	_flee_time = 0.0


func _think(delta: float, s: Sense) -> void:
	steal_request = 0
	wish = Vector3.ZERO
	face = Vector3.ZERO
	var dist: float = s.self_pos.distance_to(s.target_pos)
	match state:
		State.BURIED:
			if s.target_alive and dist <= Cfg.Enemies.THIEF_SIGHT:
				state = State.CHASE
		State.CHASE:
			telegraph = dist <= Cfg.Parry.THIEF_WARN_DISTANCE
			face = flat_dir(s.self_pos, s.target_pos)
			wish = face * Cfg.Enemies.THIEF_CHASE_SPEED
			if s.target_alive and s.target_vulnerable and dist <= Cfg.Enemies.THIEF_TOUCH_RADIUS:
				steal_request = mini(steal_amount(), s.target_voxels)
		State.FLEE:
			face = flat_dir(s.target_pos, s.self_pos)
			wish = face * Cfg.Enemies.THIEF_FLEE_SPEED
			_flee_time += delta
			if _flee_time >= Cfg.Enemies.THIEF_ESCAPE_TIME:
				state = State.BURIED
				wish = Vector3.ZERO
