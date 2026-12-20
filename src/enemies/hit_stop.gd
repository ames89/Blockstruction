class_name HitStop
extends RefCounted
## Freezes the simulation for HITSTOP real seconds when a hit lands.

static var enabled: bool = true
static var _active: bool = false


static func trigger(tree: SceneTree) -> void:
	if not enabled or _active:
		return
	_active = true
	Engine.time_scale = 0.0
	# Always processes, in real time: the timer must outlive the frozen time.
	await tree.create_timer(Cfg.Attack.HITSTOP, true, false, true).timeout
	reset()


static func reset() -> void:
	Engine.time_scale = 1.0
	_active = false
