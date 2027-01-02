class_name StaggerMeter
extends RefCounted
## Pure stagger bar of an enemy: parries and hits fill it, it drains after a while
## and, once full, the enemy is staggered and takes more damage.

var max_value: float = Cfg.Parry.STAGGER_MAX
var value: float = 0.0
var left: float = 0.0  ## s left staggered

var _quiet: float = 0.0


func _init(maximum: float = Cfg.Parry.STAGGER_MAX) -> void:
	max_value = maximum


## Returns true when this fills the bar.
func add(amount: float) -> bool:
	if left > 0.0 or amount <= 0.0:
		return false
	_quiet = 0.0
	value = minf(value + amount, max_value)
	if value < max_value:
		return false
	left = Cfg.Parry.STAGGER_TIME
	return true


func step(delta: float) -> void:
	if left > 0.0:
		left = maxf(left - delta, 0.0)
		if left <= 0.0:
			value = 0.0
		return
	_quiet += delta
	if _quiet > Cfg.Parry.STAGGER_DECAY_DELAY:
		value = maxf(value - Cfg.Parry.STAGGER_DECAY * delta, 0.0)


func is_staggered() -> bool:
	return left > 0.0


func ratio() -> float:
	return value / max_value


func damage(base: int) -> int:
	return base * Cfg.Parry.STAGGER_DAMAGE_MULT if is_staggered() else base
