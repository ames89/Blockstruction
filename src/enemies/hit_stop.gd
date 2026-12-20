class_name HitStop
extends RefCounted
## Freezes the simulation for HITSTOP real seconds when a hit lands.

static var enabled: bool = true
static var _active: bool = false
static var _generation: int = 0


static func trigger(tree: SceneTree) -> void:
	if not enabled or _active:
		return
	_active = true
	_generation += 1
	var mine: int = _generation
	Engine.time_scale = 0.0
	# Always processes, in real time: the timer must outlive the frozen time.
	await tree.create_timer(Cfg.Attack.HITSTOP, true, false, true).timeout
	# A reset() in between (test, menu, scene change) may have started a newer freeze.
	if mine == _generation:
		reset()


## Restores normal time now and drops any freeze still waiting on its timer.
static func reset() -> void:
	_generation += 1
	Engine.time_scale = 1.0
	_active = false
