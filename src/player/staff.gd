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
