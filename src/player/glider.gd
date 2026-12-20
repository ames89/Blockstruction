class_name PlayerGlider
extends RefCounted
## Pure glide rules: duration, size tiers, turn speed and updraft scaling.

enum EndReason {
	JUMP,
	FLOOR,
	WALL,
	WALL_SIDE,
	HURT,
	TIME,
	POUND,
	RESPAWN,
	DASH,
}

var active: bool = false
var time_left: float = 0.0
var duration: float = 0.0
var total_voxels: int = 0
var effective_voxels: int = 0
var generic_count: int = 0
var crystal_count: int = 0
var brisa_count: int = 0
var wing_scale: float = 0.0
var turn_speed: float = 0.0
var updraft_scale: float = 0.0


static func effective_voxels_for(generic: int, crystal: int = 0, brisa: int = 0) -> int:
	return (
		maxi(0, generic)
		+ maxi(0, crystal) * Cfg.Glider.CRYSTAL_WEIGHT
		+ maxi(0, brisa) * Cfg.Glider.BRISA_WEIGHT
	)


static func max_duration_for(brisa: int) -> float:
	return Cfg.Glider.DURATION_MAX_BRISA if brisa > 0 else Cfg.Glider.DURATION_MAX


static func duration_for(generic: int, crystal: int = 0, brisa: int = 0) -> float:
	var effective: int = effective_voxels_for(generic, crystal, brisa)
	var seconds: float = Cfg.Glider.DURATION_BASE + Cfg.Glider.DURATION_PER_VOXEL * float(effective)
	return minf(seconds, max_duration_for(brisa))


static func reason_text(reason: EndReason) -> String:
	const NAMES: Array[String] = [
		"jump", "floor", "wall", "wall_side", "hurt", "time", "pound", "respawn", "dash"
	]
	var index: int = int(reason)
	if index >= 0 and index < NAMES.size():
		return NAMES[index]
	return "time"


func can_start(total: int) -> bool:
	return total >= Cfg.Glider.MIN_VOXELS


func start(generic: int, crystal: int = 0, brisa: int = 0) -> bool:
	generic_count = maxi(0, generic)
	crystal_count = maxi(0, crystal)
	brisa_count = maxi(0, brisa)
	total_voxels = generic_count + crystal_count + brisa_count
	if not can_start(total_voxels):
		return false
	effective_voxels = effective_voxels_for(generic_count, crystal_count, brisa_count)
	duration = duration_for(generic_count, crystal_count, brisa_count)
	time_left = duration
	wing_scale = _wing_scale(total_voxels)
	turn_speed = _turn_speed(total_voxels)
	updraft_scale = _updraft_scale(total_voxels)
	active = true
	return true


## Advances glide timer. Returns false when time runs out.
func step(delta: float, in_updraft: bool) -> bool:
	if not active:
		return false
	if not (in_updraft and Cfg.Updraft.PAUSE_TIMER):
		time_left = maxf(time_left - delta, 0.0)
	if time_left <= 0.0:
		active = false
		return false
	return true


## How much of the flight is spent: 0 when the wings open, 1 when time runs out.
func used_fraction() -> float:
	return 1.0 - time_left / duration if duration > 0.0 else 0.0


func end() -> void:
	active = false


func reset() -> void:
	active = false
	time_left = 0.0
	duration = 0.0
	total_voxels = 0
	effective_voxels = 0
	generic_count = 0
	crystal_count = 0
	brisa_count = 0
	wing_scale = 0.0
	turn_speed = 0.0
	updraft_scale = 0.0


func _wing_scale(total: int) -> float:
	if total >= Cfg.Glider.LARGE_MIN_VOXELS:
		return Cfg.Glider.LARGE_WING_SCALE
	if total >= Cfg.Glider.MEDIUM_MIN_VOXELS:
		return Cfg.Glider.MEDIUM_WING_SCALE
	return Cfg.Glider.SMALL_WING_SCALE


func _turn_speed(total: int) -> float:
	if total >= Cfg.Glider.LARGE_MIN_VOXELS:
		return Cfg.Glider.LARGE_TURN_SPEED
	if total >= Cfg.Glider.MEDIUM_MIN_VOXELS:
		return Cfg.Glider.MEDIUM_TURN_SPEED
	return Cfg.Glider.SMALL_TURN_SPEED


func _updraft_scale(total: int) -> float:
	if total >= Cfg.Glider.LARGE_MIN_VOXELS:
		return Cfg.Glider.LARGE_UPDRAFT_SCALE
	if total >= Cfg.Glider.MEDIUM_MIN_VOXELS:
		return Cfg.Glider.MEDIUM_UPDRAFT_SCALE
	return Cfg.Glider.SMALL_UPDRAFT_SCALE
