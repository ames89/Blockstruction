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

## Where the arms turn, from the center of each one, and where the hand holds the staff.
const SHOULDER: Vector3 = Vector3(0.0, 1.5, 0.0) * Cfg.Enemies.CUBE_SIZE
const HAND: Vector3 = Vector3(0.0, -1.0, 0.0) * Cfg.Enemies.CUBE_SIZE
const STAFF_FROM_HAND: Vector3 = Vector3(0.0, 2.0, -1.0) * Cfg.Enemies.CUBE_SIZE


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


## Forward tilt (rad) it wants while attacking. Without legs or without the weapon arm
## it hits with the body: it leans back as a warning, drops on the target, lies there and gets up.
func attack_pitch(brain: SoldierBrain) -> float:
	if legs() > 0 and has(Part.WEAPON_ARM):
		return 0.0
	if brain.telegraph:
		return -Cfg.Enemies.BUTT_WINDUP
	if _is_down(brain):
		return Cfg.Enemies.BUTT_ANGLE if legs() > 0 else Cfg.Enemies.BUTT_FALL_ANGLE
	return 0.0


## How far (rad) the arms rise forward (x) and the wrist turns the staff (y) it wants
## while attacking: up as a warning, then down on the target.
func attack_pose(brain: SoldierBrain) -> Vector2:
	if brain.telegraph:
		return Cfg.Enemies.SWING_WINDUP
	if _is_down(brain):
		return Cfg.Enemies.SWING_HIT if legs() > 0 else Cfg.Enemies.SWING_FALL
	return Vector2.ZERO


## Hitting, or still down after it.
func _is_down(brain: SoldierBrain) -> bool:
	return brain.striking or brain.rest_left() > Cfg.Enemies.BUTT_RISE_TIME


## An arm in its place on the body, turned `angle` around the shoulder.
static func arm_place(part: int, angle: float) -> Transform3D:
	var turn: Basis = Basis(Vector3.RIGHT, angle)
	return Transform3D(turn, CENTERS[part] + SHOULDER - turn * SHOULDER)


## The staff inside its arm, turned `angle` around the hand.
static func staff_place(angle: float) -> Transform3D:
	var turn: Basis = Basis(Vector3.RIGHT, angle)
	return Transform3D(turn, HAND + turn * STAFF_FROM_HAND)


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
