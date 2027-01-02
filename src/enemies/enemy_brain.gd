class_name EnemyBrain
extends RefCounted
## Base of the enemy state machines (pure). The node feeds a `Sense` every physics
## step and applies `wish`, `face` and the one-shot outputs the subclass sets.


## What the enemy knows this step.
class Sense:
	var self_pos: Vector3 = Vector3.ZERO
	var facing: Vector3 = Vector3.FORWARD  ## where the body looks (flat)
	var target_pos: Vector3 = Vector3.ZERO
	var target_vel: Vector3 = Vector3.ZERO
	var target_alive: bool = true
	var target_vulnerable: bool = true  ## false while the player is invulnerable
	var can_see: bool = true  ## clear line of sight to the target
	var target_air_time: float = 0.0  ## s since the target left the floor
	var target_gliding: bool = false
	var target_voxels: int = 0
	var on_floor: bool = true


var elite: bool = false
var state: int = 0
var wish: Vector3 = Vector3.ZERO  ## desired velocity, m/s
var face: Vector3 = Vector3.ZERO  ## flat direction to turn toward; zero keeps the facing
var telegraph: bool = false  ## about to attack: the body glows
var jump: float = 0.0  ## one step: speed up of a leap that starts now, m/s
var limb_scale: float = 1.0  ## 1 whole; less when it lost limbs, and it works worse
var stun_left: float = 0.0


func step(delta: float, sense: Sense) -> void:
	telegraph = false
	jump = 0.0
	if stun_left > 0.0:
		stun_left = maxf(stun_left - delta, 0.0)
		wish = Vector3.ZERO
		face = Vector3.ZERO
		return
	_think(delta, sense)


## The hit made it flinch: it cancels the attack in progress.
func stun(time: float) -> void:
	stun_left = maxf(stun_left, time)
	wish = Vector3.ZERO
	_on_stunned()


func is_stunned() -> bool:
	return stun_left > 0.0


## Whether damage lands now. A buried thief says no.
func can_be_hit() -> bool:
	return true


## Whether it is resting, so a noise can alert it.
func is_idle() -> bool:
	return false


## Whether an announced attack is under way: a staff swing or a dash does not cut
## it; a parry, a heavy hit or a full stagger bar does.
func is_attacking() -> bool:
	return false


## Whether it is warning of an attack, so an early parry press locks the parry.
func is_warning() -> bool:
	return is_attacking()


## Goes to where a noise was made. Only brains that listen do something.
func alert(_at: Vector3) -> void:
	pass


func state_name() -> String:
	return str(state)


func _think(_delta: float, _sense: Sense) -> void:
	pass


func _on_stunned() -> void:
	pass


func _warn_time(base: float) -> float:
	return base * Cfg.Enemies.ELITE_TELEGRAPH_SCALE if elite else base


static func flat(v: Vector3) -> Vector3:
	return Vector3(v.x, 0.0, v.z)


static func flat_distance(a: Vector3, b: Vector3) -> float:
	return flat(a - b).length()


## Direction from `from` to `to` on the floor plane, or zero.
static func flat_dir(from: Vector3, to: Vector3) -> Vector3:
	var d: Vector3 = flat(to - from)
	return d.normalized() if d.length_squared() > 0.000001 else Vector3.ZERO


## Whether `to` is within `cone` radians (full angle) of `facing`.
static func in_cone(from: Vector3, facing: Vector3, to: Vector3, cone: float) -> bool:
	var dir: Vector3 = flat_dir(from, to)
	var look: Vector3 = flat(facing)
	if dir == Vector3.ZERO or look.length_squared() < 0.000001:
		return true
	return look.normalized().angle_to(dir) <= cone * 0.5
