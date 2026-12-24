class_name SoldierBody
extends RefCounted
## Which limbs a soldier still has and what losing them costs (pure).

enum Part { LEFT_LEG, RIGHT_LEG, WEAPON_ARM, FREE_ARM }

const LEGS: Array[Part] = [Part.LEFT_LEG, Part.RIGHT_LEG]
## Size in cubes and center in meters, from the center of the whole body.
const CELLS: Dictionary[Part, Vector3i] = {
	Part.LEFT_LEG: Vector3i(1, 2, 1),
	Part.RIGHT_LEG: Vector3i(1, 2, 1),
	Part.WEAPON_ARM: Vector3i(1, 3, 1),
	Part.FREE_ARM: Vector3i(1, 3, 1),
}
const CENTERS: Dictionary[Part, Vector3] = {
	Part.LEFT_LEG: Vector3(-1.0, -3.0, 0.0) * Cfg.Enemies.CUBE_SIZE,
	Part.RIGHT_LEG: Vector3(1.0, -3.0, 0.0) * Cfg.Enemies.CUBE_SIZE,
	Part.WEAPON_ARM: Vector3(2.0, 0.5, 0.0) * Cfg.Enemies.CUBE_SIZE,
	Part.FREE_ARM: Vector3(-2.0, 0.5, 0.0) * Cfg.Enemies.CUBE_SIZE,
}

var _lost: Array[Part] = []


func has(part: Part) -> bool:
	return not _lost.has(part)


## Cuts the `count` limbs closest to `from` (same space as CENTERS), closest first.
func cut(from: Vector3, count: int) -> Array[Part]:
	var gone: Array[Part] = []
	for _i: int in count:
		var closest: int = -1
		var best: float = INF
		for part: Part in CENTERS:
			var distance: float = CENTERS[part].distance_to(from)
			if has(part) and distance < best:
				best = distance
				closest = part
		if closest < 0:
			break
		_lost.append(closest as Part)
		gone.append(closest as Part)
	return gone


func legs() -> int:
	return LEGS.filter(has).size()


func speed_scale() -> float:
	match legs():
		0:
			return Cfg.Enemies.SOLDIER_CRAWL_SCALE
		1:
			return Cfg.Enemies.SOLDIER_LIMP_SCALE
	return 1.0


## Damage of its strike, from the `base` it does with both arms.
func damage(base: int) -> int:
	if not has(Part.WEAPON_ARM):
		return mini(base, Cfg.Enemies.SOLDIER_UNARMED_DAMAGE)
	if not has(Part.FREE_ARM):
		return maxi(base - Cfg.Enemies.SOLDIER_ONE_HAND_LOSS, 1)
	return base


## How far the body hangs below its place (m): without legs it lies on the floor.
func drop() -> float:
	if legs() > 0:
		return 0.0
	return CELLS[Part.LEFT_LEG].y * Cfg.Enemies.CUBE_SIZE


## Which way it leans: -1 left, 1 right, 0 straight.
func lean() -> float:
	if legs() != 1:
		return 0.0
	return 1.0 if has(Part.LEFT_LEG) else -1.0
