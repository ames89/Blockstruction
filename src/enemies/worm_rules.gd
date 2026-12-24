class_name WormRules
extends RefCounted
## Pure rules of the worm: which voxels break, which pieces live and what they do.


## The `amount` voxels closest to `from`, by index.
static func nearest(voxels: PackedVector3Array, from: Vector3, amount: int) -> Array[int]:
	var order: Array[int] = []
	order.assign(range(voxels.size()))
	order.sort_custom(
		func(a: int, b: int) -> bool:
			return voxels[a].distance_squared_to(from) < voxels[b].distance_squared_to(from)
	)
	return order.slice(0, amount)


## The worms left after those voxels break, front to back: (first voxel, length).
## A piece under the minimum length does not live.
static func split(length: int, broken: Array[int]) -> Array[Vector2i]:
	var pieces: Array[Vector2i] = []
	var start: int = 0
	for index: int in length + 1:
		if index < length and not broken.has(index):
			continue
		if index - start >= Cfg.Enemies.WORM_MIN_LENGTH:
			pieces.append(Vector2i(start, index - start))
		start = index + 1
	return pieces


static func damage(length: int) -> int:
	return ceili(float(length) / Cfg.Enemies.WORM_VOXELS_PER_DAMAGE)


static func speed(length: int) -> float:
	var whole: float = inverse_lerp(Cfg.Enemies.WORM_MIN_LENGTH, Cfg.Enemies.WORM_LENGTH, length)
	return lerpf(Cfg.Enemies.WORM_SMALL_SPEED, Cfg.Enemies.WORM_SPEED, clampf(whole, 0.0, 1.0))
