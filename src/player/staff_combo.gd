class_name StaffCombo
extends RefCounted
## Pure look of each swing in a chain of three: flat, tilted to a random side and
## tilted across the second one. It never changes what a swing hits.


## Angles are yaws inside the swing plane, 0 = ahead, positive = left.
class Swing:
	extends RefCounted
	var tilt: float = 0.0  ## roll of the plane around the aim; positive lifts the right side
	var from: float = Cfg.Staff.ARC * 0.5
	var to: float = -Cfg.Staff.ARC * 0.5

	func angle(progress: float) -> float:
		return lerpf(from, to, clampf(progress, 0.0, 1.0))

	## How far along (0 to 1) it crosses a target at `offset`, with -Z as the aim. It
	## never reaches the end, so the staff is still seen swinging.
	func progress_at(offset: Vector3) -> float:
		var yaw: float = Vector3.FORWARD.signed_angle_to(
			Vector3(offset.x, 0.0, offset.z), Vector3.UP
		)
		# The yaw in the tilted plane that looks like `yaw` from above.
		var inside: float = atan2(sin(yaw), cos(yaw) * cos(tilt))
		return clampf((inside - from) / (to - from), 0.0, Cfg.Staff.SWING_HOLD_MAX)

	## Tilted swings pivot higher, so the low end does not sink in the floor.
	func lift() -> float:
		return 0.0 if is_zero_approx(tilt) else Cfg.Staff.COMBO_LIFT

	func plane(aim_yaw: float) -> Basis:
		return Basis(Vector3.UP, aim_yaw) * Basis(Vector3.BACK, tilt)


var swing: Swing = Swing.new()

var _next: int = 0
var _time_left: float = 0.0
var _side: float = 1.0
var _rng: Rng = Rng.new(Cfg.World.SEED + Cfg.Staff.COMBO_SEED_OFFSET)


func step(delta: float) -> void:
	_time_left = maxf(_time_left - delta, 0.0)


## Starts the next swing of the chain, or the first one after a pause.
func advance() -> void:
	if _time_left <= 0.0:
		_next = 0
	swing = Swing.new()
	if _next == 0:
		_side = 1.0 if _rng.next_float() < 0.5 else -1.0
	else:
		var side: float = _side if _next == 1 else -_side
		swing.tilt = side * Cfg.Staff.COMBO_TILT
		# From the high side down to the front, past the aim.
		swing.from = -side * Cfg.Staff.ARC * 0.5
		swing.to = side * Cfg.Staff.COMBO_LOW_ANGLE
	_next = (_next + 1) % Cfg.Staff.COMBO_SWINGS
	_time_left = Cfg.Staff.COMBO_RESET
