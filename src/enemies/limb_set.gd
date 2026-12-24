class_name LimbSet
extends RefCounted
## Which limbs an enemy still has (pure). A limb is a number with its place on the
## whole body, in meters from the center.

const C: float = Cfg.Enemies.CUBE_SIZE
const HANDS: Dictionary[int, Vector3] = {
	0: Vector3(-2.5, 0.0, -3.5) * C,
	1: Vector3(2.5, 0.0, -3.5) * C,
}
const WINGS: Dictionary[int, Vector3] = {
	0: Vector3(-3.0, 0.0, 0.0) * C,
	1: Vector3(3.0, 0.0, 0.0) * C,
}
const TOAD_LEGS: Dictionary[int, Vector3] = {
	0: Vector3(-2.5, -0.5, 1.0) * C,
	1: Vector3(2.5, -0.5, 1.0) * C,
}
## The cubes of the turret barrel, from the tip to the base.
const BARREL: Dictionary[int, Vector3] = {
	0: Vector3(0.0, 0.0, -2.5) * C,
	1: Vector3(0.0, 0.0, -1.5) * C,
	2: Vector3(0.0, 0.0, -0.5) * C,
}

var _centers: Dictionary[int, Vector3] = {}
var _in_order: bool = false
var _lost: Array[int] = []


## With `in_order` the limbs go from the first to the last, wherever the hit lands.
func _init(centers: Dictionary[int, Vector3], in_order: bool = false) -> void:
	_centers = centers
	_in_order = in_order


func has(part: int) -> bool:
	return not _lost.has(part)


## Cuts `count` limbs, the closest to `from` first (same space as the centers).
func cut(from: Vector3, count: int) -> Array[int]:
	var gone: Array[int] = []
	for _i: int in count:
		var closest: int = -1
		var best: float = INF
		for part: int in _centers:
			var distance: float = float(part) if _in_order else _centers[part].distance_to(from)
			if has(part) and distance < best:
				best = distance
				closest = part
		if closest < 0:
			break
		_lost.append(closest)
		gone.append(closest)
	return gone


## How well it still works: 1 whole, `none` without any limb.
func scale(none: float) -> float:
	return lerpf(1.0, none, float(_lost.size()) / _centers.size())


## Which side lost more limbs: -1 left, 1 right, 0 none.
func lean() -> float:
	var side: float = 0.0
	for part: int in _lost:
		side += _centers[part].x
	return signf(side)
