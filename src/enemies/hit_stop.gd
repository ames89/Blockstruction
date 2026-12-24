class_name HitStop
extends RefCounted
## Freezes the simulation for some real seconds when a hit lands.

static var enabled: bool = true
static var _active: bool = false
static var _seconds: float = 0.0  ## length of the active freeze
static var _generation: int = 0


## A longer freeze replaces the active one. Equal or shorter ones are ignored, so
## repeated hits cannot keep the game frozen.
static func trigger(tree: SceneTree, seconds: float = Cfg.Attack.HITSTOP) -> void:
	if not enabled or (_active and seconds <= _seconds):
		return
	_active = true
	_seconds = seconds
	_generation += 1
	var mine: int = _generation
	Engine.time_scale = 0.0
	# Always processes, in real time: the timer must outlive the frozen time.
	await tree.create_timer(seconds, true, false, true).timeout
	# A reset() or a longer freeze may have started in between.
	if mine == _generation:
		reset()


## Restores normal time now and drops any freeze still waiting on its timer.
static func reset() -> void:
	_generation += 1
	Engine.time_scale = 1.0
	_active = false
	_seconds = 0.0
