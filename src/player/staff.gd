class_name PlayerStaff
extends RefCounted
## Pure staff state: cooldown, remaining voxels and impact wear.

var armed: bool = false
var voxels: int = 0
var hits: int = 0
var cooldown: float = 0.0


func arm(count: int) -> bool:
	if count < Cfg.Staff.ARM_COST:
		return false
	armed = true
	voxels = Cfg.Staff.ARM_COST
	return true


## Wear and cooldown stay, so re-arming cannot dodge either of them.
func disarm() -> int:
	var returned: int = voxels
	armed = false
	voxels = 0
	return returned


## Whether a target at `offset` from the sphere is inside the horizontal swing:
## within reach, from the left side to the right side of `forward`.
static func in_sweep(offset: Vector3, forward: Vector3) -> bool:
	if offset.length() > Cfg.Staff.REACH:
		return false
	var flat: Vector3 = Vector3(offset.x, 0.0, offset.z)
	var ahead: Vector3 = Vector3(forward.x, 0.0, forward.z)
	# The margin keeps the exact sides in despite float rounding.
	return ahead.angle_to(flat) <= Cfg.Staff.ARC * 0.5 + Cfg.Staff.ARC_MARGIN


## How far along the swing (0 = left side, 1 = right side) it crosses a target at
## `offset`, with -Z as the direction of the swing. It never reaches the end, so the
## staff is still seen swinging.
static func swing_progress(offset: Vector3) -> float:
	var yaw: float = Vector3.FORWARD.signed_angle_to(Vector3(offset.x, 0.0, offset.z), Vector3.UP)
	return clampf(0.5 - yaw / Cfg.Staff.ARC, 0.0, Cfg.Staff.SWING_HOLD_MAX)


## Yaw offsets from the aim to look for blocks: center first, then both sides.
static func sweep_angles() -> Array[float]:
	var angles: Array[float] = [0.0]
	for i: int in range(1, Cfg.Staff.SWEEP_RAYS + 1):
		var angle: float = Cfg.Staff.ARC * 0.5 * float(i) / float(Cfg.Staff.SWEEP_RAYS)
		angles.append(angle)
		angles.append(-angle)
	return angles


func step(delta: float) -> void:
	cooldown = maxf(cooldown - delta, 0.0)


## Registers an actual hit. Returns true when this hit breaks the staff.
func hit() -> bool:
	if not armed or cooldown > 0.0:
		return false
	cooldown = Cfg.Staff.COOLDOWN
	hits += 1
	if hits >= Cfg.Staff.HITS_PER_VOXEL:
		hits = 0
		voxels -= 1
		if voxels <= 0:
			_reset()
			return true
	return false


## A missed swing does not start cooldown or wear the weapon.
func register_attack(target_found: bool) -> bool:
	return hit() if target_found else false


func _reset() -> void:
	armed = false
	voxels = 0
	hits = 0
	cooldown = 0.0
