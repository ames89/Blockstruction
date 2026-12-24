class_name SoldierBody
extends LimbSet
## The limbs of a soldier and what losing them costs (pure).

enum Part { LEFT_LEG, RIGHT_LEG, WEAPON_ARM, FREE_ARM }

const LEGS: Array[int] = [Part.LEFT_LEG, Part.RIGHT_LEG]
## Size in cubes and center in meters, from the center of the whole body.
const CELLS: Dictionary[int, Vector3i] = {
	Part.LEFT_LEG: Vector3i(1, 2, 1),
	Part.RIGHT_LEG: Vector3i(1, 2, 1),
	Part.WEAPON_ARM: Vector3i(1, 3, 1),
	Part.FREE_ARM: Vector3i(1, 3, 1),
}
const CENTERS: Dictionary[int, Vector3] = {
	Part.LEFT_LEG: Vector3(-1.0, -3.0, 0.0) * Cfg.Enemies.CUBE_SIZE,
	Part.RIGHT_LEG: Vector3(1.0, -3.0, 0.0) * Cfg.Enemies.CUBE_SIZE,
	Part.WEAPON_ARM: Vector3(2.0, 0.5, 0.0) * Cfg.Enemies.CUBE_SIZE,
	Part.FREE_ARM: Vector3(-2.0, 0.5, 0.0) * Cfg.Enemies.CUBE_SIZE,
}


func _init() -> void:
	super(CENTERS)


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


## Forward tilt (rad) it wants while attacking. Without the weapon arm it hits with the
## body: it leans back as a warning, drops on the target, lies there and gets up.
func attack_pitch(brain: SoldierBrain) -> float:
	if has(Part.WEAPON_ARM):
		return 0.0
	if brain.telegraph:
		return -Cfg.Enemies.BUTT_WINDUP
	if brain.striking or brain.rest_left() > Cfg.Enemies.BUTT_RISE_TIME:
		return Cfg.Enemies.BUTT_ANGLE if legs() > 0 else Cfg.Enemies.BUTT_FALL_ANGLE
	return 0.0


## The point it tips over: the front edge of what touches the floor.
func tip() -> Vector3:
	if legs() > 0:
		return Vector3(0.0, -4.0, -0.5) * Cfg.Enemies.CUBE_SIZE
	return Vector3(0.0, -2.0, -1.0) * Cfg.Enemies.CUBE_SIZE


## Which way it leans: -1 left, 1 right, 0 straight.
func lean() -> float:
	if legs() != 1:
		return 0.0
	return 1.0 if has(Part.LEFT_LEG) else -1.0
