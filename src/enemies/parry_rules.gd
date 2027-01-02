class_name ParryRules
extends RefCounted
## Pure timing of the weapon parry. A press opens a short window; a press that
## answers a warning and catches nothing locks the parry, so mashing does not work.

var window: float = 0.0  ## s left in which a hit is parried
var lock: float = 0.0  ## s left without parry

var _answered: bool = false  ## a warning was on when the button was pressed


func press(threatened: bool) -> void:
	if lock > 0.0:
		if threatened:
			lock = Cfg.Parry.PARRY_WHIFF_LOCK
		return
	if window <= 0.0:
		window = Cfg.Parry.PARRY_WINDOW
		_answered = false
	_answered = _answered or threatened


func step(delta: float) -> void:
	lock = maxf(lock - delta, 0.0)
	if window <= 0.0:
		return
	window = maxf(window - delta, 0.0)
	if window <= 0.0 and _answered:
		lock = Cfg.Parry.PARRY_WHIFF_LOCK


func ready() -> bool:
	return window > 0.0


## Spends the window on a hit. Returns whether it was parried.
func try_parry() -> bool:
	if window <= 0.0:
		return false
	window = 0.0
	_answered = false
	return true


func reset() -> void:
	window = 0.0
	lock = 0.0
	_answered = false


## Whether a hit that arrives `dash_age` seconds into a dash is parried.
static func dash_parries(dash_age: float) -> bool:
	return dash_age <= Cfg.Parry.DASH_PARRY_WINDOW


## What a parry with `source` ("staff" or "dash") adds to the stagger bar.
static func stagger_of(source: String) -> float:
	match source:
		"sword":
			return Cfg.Parry.STAGGER_SWORD_PARRY
		"staff":
			return Cfg.Parry.STAGGER_STAFF_PARRY
		"dash":
			return Cfg.Parry.STAGGER_DASH_PARRY
	return 0.0
