class_name Cfg
## Every tunable number of the game. Names and values mirror
## docs/plan/capitulo-1/02-valores.md: change both files together.
## Units: meters, seconds, radians, voxels.


class Player:
	const RADIUS: float = 0.45
	const GRAVITY: float = 26.0
	const MAX_FALL_SPEED: float = 30.0
	const ROLL_SPEED: float = 8.5
	const GROUND_ACCEL: float = 12.0
	const AIR_ACCEL: float = 3.5
	const AIR_ACCEL_NO_INPUT: float = 0.4
	const STEP_UP_HEIGHT: float = 1.0
	const STEP_UP_MIN_SPEED: float = 1.5
	const STEP_UP_TIME: float = 0.08
	## Air needed above the step, measured from its top.
	const STEP_UP_HEADROOM: float = 2.0
	const JUMP_SPEED: float = 9.2
	const JUMP_HOLD_TIME: float = 0.22
	const JUMP_HOLD_GRAVITY_SCALE: float = 0.85
	const JUMP_CUT_SCALE: float = 0.93
	const JUMP_CUT_WINDOW: float = 0.08
	const COYOTE_TIME: float = 0.10
	const JUMP_BUFFER: float = 0.14
	const DASH_SPEED: float = 21.0
	const DASH_TIME: float = 0.16
	const DASH_COOLDOWN: float = 0.4
	const DASH_EXIT_KEEP: float = 0.55
	const DASH_BUFFER: float = 0.12
	## Below this horizontal speed, a dash without input follows the camera.
	const DASH_DIR_MIN_SPEED: float = 0.5
	const AIR_DASHES: int = 1
	const DASH_CAMERA_FREEZE: float = 0.05
	const WALL_JUMP_H: float = 10.4
	const WALL_JUMP_V: float = 10.8
	const WALL_JUMP_WINDOW: float = 0.14
	const WALL_JUMP_LOCK: float = 0.15
	const WALL_JUMP_LOCK_ACCEL: float = 0.5
	const WALL_SAME_REGRAB: float = 0.25
	## Two wall normals with a dot product above this are the same wall.
	const WALL_SAME_DOT: float = 0.9
	const WALL_SLIDE_MAX_FALL: float = 3.5
	const WALL_MIN_NORMAL_H: float = 0.7
	const FLOOR_SNAP: float = 0.2
	const FLOOR_MAX_ANGLE: float = deg_to_rad(45.0)
	const POUND_HANG: float = 0.12
	const POUND_SPEED: float = 30.0
	const POUND_BOUNCE: float = 4.0
	const POUND_RADIUS: float = 2.0
	const POUND_COOLDOWN: float = 0.3
	const STOMP_MIN_FALL: float = 4.0
	const STOMP_BOUNCE: float = 9.0
	const KILL_Y: float = 0.0
	const FALL_PENALTY: int = 5
	const HURT_INVULN: float = 1.0
	## Extra invulnerability after the dash ends and after the pound lands.
	const DASH_INVULN_EXTRA: float = 0.05
	const POUND_INVULN_EXTRA: float = 0.1
	const HURT_KNOCKBACK_H: float = 6.0
	const HURT_KNOCKBACK_V: float = 4.0
	const HURT_LOCK_TIME: float = 0.25


class Camera:
	const DISTANCE: float = 9.0
	const FOV: float = deg_to_rad(60.0)
	const DISTANCE_PORTRAIT: float = 10.5
	const FOV_PORTRAIT: float = deg_to_rad(72.0)
	## Negative looks up. Under PITCH_ORBIT_MIN the camera stays put and only tilts.
	const PITCH_MIN: float = -0.5
	const LOOK_UP_DROP: float = 1.0  ## m the camera sinks at PITCH_MIN, to keep the sphere in view
	const LOOK_UP_FOCUS_MIN: float = -0.2  ## lowest look point, from the sphere center
	const PITCH_ORBIT_MIN: float = 0.05
	const PITCH_MAX: float = 1.2
	const PITCH_START: float = 0.38
	const LOOK_OFFSET_Y: float = 0.8
	const MOUSE_SENS: float = 0.005
	const TOUCH_SENS: float = 0.008
	const KEY_ROTATE_SPEED: float = 2.0
	const GAMEPAD_ROTATE_SPEED: float = 3.0
	const FOLLOW_LERP: float = 12.0
	const SHAKE_POUND_TIME: float = 0.15
	const SHAKE_POUND_AMOUNT: float = 0.25
	const SHAKE_HURT_TIME: float = 0.2
	const SHAKE_HURT_AMOUNT: float = 0.2
	const SHAKE_STAFF_TIME: float = 0.08
	const SHAKE_STAFF_AMOUNT: float = 0.08
	const SHAKE_BOSS_SLAM_TIME: float = 0.4
	const SHAKE_BOSS_SLAM_AMOUNT: float = 0.5
	## Radius of the sphere cast that measures rooms and holds the look point.
	const COLLISION_RADIUS: float = 0.3
	## A room is small when it is narrower than this along both world axes.
	const ROOM_SMALL_WIDTH: float = 8.0
	const ROOM_DISTANCE: float = 7.0
	const DISTANCE_LERP: float = 3.0
	## Cutaway: blocks between the camera and the player are dithered away.
	const CUTAWAY_RADIUS: float = 2.0  ## m at the player; a fixed size on screen
	const CUTAWAY_SOFT_EDGE: float = 0.4  ## fraction of the radius that fades
	const CUTAWAY_MIN_ALPHA: float = 0.15  ## what is left of a block in the middle
	const CUTAWAY_FADE_SPEED: float = 10.0  ## m of radius per second, opening or closing
	const CUTAWAY_PROBE: float = 0.8  ## how far out, in player radii, cover is checked
	## A face stays if the player is at least this far on its visible side.
	const CUTAWAY_FACE_MARGIN: float = 0.2


## Sizes in screen units (dp on phones, pixels on a landscape PC).
class Touch:
	const STICK_RADIUS: float = 55.0
	const STICK_KNOB_RADIUS: float = 24.0
	const STICK_ZONE: float = 0.45
	const LOOK_ZONE: float = 0.5
	const JUMP_SIZE: float = 92.0
	const DASH_SIZE: float = 72.0
	const ATTACK_SIZE: float = 72.0
	const POUND_SIZE: float = 60.0
	const INTERACT_SIZE: float = 64.0
	const MENU_SIZE: float = 56.0
	const MARGIN: float = 24.0
	const GAP: float = 14.0
	const IDLE_ALPHA: float = 0.3
	const PRESSED_ALPHA: float = 0.65
	const FONT_SIZE: float = 14.0
	## Portrait without a phone (--touch on PC): the short side counts as this.
	const PORTRAIT_REFERENCE: float = 400.0
	const ANDROID_BASE_DPI: float = 160.0


## Pause and help screens (ModalScreen). Sizes in the same units as Touch, but never
## smaller than the canvas ones.
class Menu:
	const LAYER: int = 20  ## above the HUD and the touch controls
	const FONT_SIZE: float = 15.0
	const TITLE_SIZE: float = 24.0
	const BUTTON_HEIGHT: float = 48.0
	const BUTTON_WIDTH: float = 240.0
	const CLOSE_WIDTH: float = 110.0
	const PANEL_WIDTH: float = 820.0
	const KEY_WIDTH: float = 104.0
	## From this panel width the help uses two columns.
	const TWO_COLUMNS_WIDTH: float = 600.0
	const MARGIN: float = 10.0
	const PADDING: float = 14.0
	const GAP: float = 10.0
	const COLUMN_GAP: float = 24.0
	const BORDER: float = 2.0
	const BACKDROP_COLOR: Color = Color(0.0, 0.0, 0.0, 0.55)
	const PANEL_COLOR: Color = Color(0.12, 0.14, 0.2, 1.0)
	const ACCENT_COLOR: Color = Color(0.94902, 0.662745, 0.231373, 1.0)


class Gamepad:
	const STICK_DEADZONE: float = 0.2


## Looks of the sphere.
class View:
	const COLOR_A: Color = Color("#f2a93b")
	const COLOR_B: Color = Color("#fff1d0")
	const TEXTURE_SIZE: int = 32
	const SHADOW_RADIUS: float = 0.55
	const SHADOW_ALPHA: float = 0.5
	const SHADOW_MAX_DROP: float = 20.0
	const SHADOW_LIFT: float = 0.02
	const ATTACHED_CUBE_SIZE: float = 0.18
	const ATTACHED_CUBE_OFFSET: float = 0.06
	const HURT_BLINK_RATE: float = 16.0
	const CUBES_SEED_OFFSET: int = 300
	const FACE_LIFT: float = 1.012  ## radius of the face over the sphere
	## Attached cubes this close to the face direction (dot) are hidden.
	const FACE_CLEAR_DOT: float = 0.55
	## From the first cube's inner face to the tip of the last one, with 4 cubes.
	const STAFF_LENGTH: float = 0.96 * Staff.LENGTH_SCALE
	const STAFF_CUBE_GAP: float = (STAFF_LENGTH - ATTACHED_CUBE_SIZE) / 3.0
	const STAFF_START: float = 0.8
	const STAFF_REST_ANGLE: float = 1.2
	const SMEAR_COLOR: Color = Color("#fff1d0")
	const SMEAR_ALPHA: float = 0.55
	const SMEAR_RIM_WIDTH: float = 0.18
	const SMEAR_FADE_TIME: float = 0.14
	const SMEAR_SEGMENTS: int = 24


class Bag:
	const CAPACITY: int = 99  ## generic, Brisa and Relicario
	const CRYSTAL_CAPACITY: int = 100
	const START_GENERIC: int = 0
	const MAGNET_RADIUS: float = 3.2
	const PICKUP_RADIUS: float = 1.0
	const MAGNET_ACCEL: float = 40.0
	const MAGNET_MAX_SPEED: float = 14.0
	const ATTACHED_CUBES_MAX: int = 40
	const LOOT_LIFETIME: float = 3.0
	const LOOT_BLINK_TIME: float = 0.8
	const DROP_LIFETIME: float = 3.0
	const DROP_PICKUP_DELAY: float = 0.5
	const MINED_LIFETIME: float = 8.0
	const SCATTER_SPEED_MIN: float = 4.0
	const SCATTER_SPEED_MAX: float = 6.0
	const SCATTER_SPREAD: float = 0.7  ## sideways speed per unit of upward speed
	const SEED_OFFSET: int = 200
	const PICKUP_SIZE: float = 0.3
	const PICKUP_BOB_HEIGHT: float = 0.12
	const PICKUP_BOB_SPEED: float = 3.0
	const PICKUP_SPIN_SPEED: float = 2.0
	const PICKUP_BOUNCE: float = 0.4
	const PICKUP_REST_SPEED: float = 1.5
	const PICKUP_FRICTION: float = 8.0
	const PICKUP_BLINK_RATE: float = 12.0
	const GENERIC_COLOR: Color = Color("#f2a93b")
	const CRYSTAL_COLOR: Color = Color("#7fd8ff")
	const BRISA_COLOR: Color = Color("#7fffd4")
	const RELIC_COLOR: Color = Color("#ffe066")
	## The Relicario is never lost, so RELIC is not listed.
	const LOSE_ORDER: Array[Types.VoxelKind] = [
		Types.VoxelKind.GENERIC,
		Types.VoxelKind.CRYSTAL,
		Types.VoxelKind.BRISA,
	]


class Glider:
	const MIN_VOXELS: int = 8
	const FLIGHT_COST: int = 4  ## voxels used up when a flight ends
	const SPEED: float = 10.5
	const DURATION_BASE: float = 1.0
	const DURATION_PER_VOXEL: float = 0.1
	const DURATION_MAX: float = 7.0
	const DURATION_MAX_BRISA: float = 8.0
	const CRYSTAL_WEIGHT: int = 2
	const BRISA_WEIGHT: int = 2
	const LIFT_START: float = 0.6
	const SINK_ACCEL: float = 5.0
	const SINK_MAX: float = 1.6
	const WINGS_CUBES_MAX: int = 40
	## Sizes by total voxels (unweighted). Small starts at MIN_VOXELS.
	const MEDIUM_MIN_VOXELS: int = 15
	const LARGE_MIN_VOXELS: int = 25
	const SMALL_WING_SCALE: float = 0.6
	const MEDIUM_WING_SCALE: float = 0.8
	const LARGE_WING_SCALE: float = 1.0
	const SMALL_TURN_SPEED: float = 1.2
	const MEDIUM_TURN_SPEED: float = 2.4
	const LARGE_TURN_SPEED: float = 2.8
	const SMALL_UPDRAFT_SCALE: float = 0.4
	const MEDIUM_UPDRAFT_SCALE: float = 0.75
	const LARGE_UPDRAFT_SCALE: float = 1.0
	## Above this, the hit is head-on and ends the glide; below, it grabs the wall.
	const HEAD_ON_NORMAL: float = 0.7
	const AIR_GLIDES: int = 1
	const FLATTEN_Y: float = 0.35
	const TRANSITION_TIME: float = 0.15
	const WING_SPAN_BASE: float = 0.55
	const WING_SPAN_STEP: float = 0.18
	const WING_ROW_STEP: float = 0.18
	const WING_COLS: int = 5
	const BRISA_WING_COLOR: Color = Color(0.55, 0.9, 1.0)
	const BRISA_EDGE_COLOR: Color = Color(1.0, 0.84, 0.25)


class Updraft:
	const GLIDE_ACCEL: float = 14.0
	const GLIDE_MAX_UP: float = 6.0
	const PAUSE_TIMER: bool = true
	const SPHERE_GRAVITY_SCALE: float = 0.3
	const PARTICLES_HIGH: int = 30
	const PARTICLES_LOW: int = 10
	const PARTICLE_LIFETIME: float = 1.2
	const PARTICLE_SPEED_MIN: float = 3.0
	const PARTICLE_SPEED_MAX: float = 5.0
	const PARTICLE_SIZE: float = 0.12
	const PARTICLE_STRETCH: float = 2.5
	const PARTICLE_COLOR: Color = Color(0.85, 0.95, 1.0, 0.75)


## Arrays are indexed by Types.BlockId.
class Blocks:
	const UNBREAKABLE: int = -1
	const BLOCK_DAMAGE_RESET: float = 10.0
	const SPARK_TIME: float = 0.15
	const SPARK_SIZE: float = 0.12
	const SPARK_COLOR: Color = Color(1.0, 0.8, 0.3)
	const SOLID: Array[bool] = [
		false, true, true, true, true, true, true, true, true, true, true, true, true
	]
	const STAFF_HITS: Array[int] = [-1, 1, 1, 3, 2, 1, 4, -1, -1, 1, -1, 2, 1]
	const POUND_HITS: Array[int] = [-1, 1, 1, 3, 2, 1, 5, -1, -1, 1, -1, 2, 1]
	const DROP_KIND: Array[Types.VoxelKind] = [
		Types.VoxelKind.GENERIC,
		Types.VoxelKind.GENERIC,
		Types.VoxelKind.GENERIC,
		Types.VoxelKind.GENERIC,
		Types.VoxelKind.GENERIC,
		Types.VoxelKind.GENERIC,
		Types.VoxelKind.CRYSTAL,
		Types.VoxelKind.GENERIC,
		Types.VoxelKind.GENERIC,
		Types.VoxelKind.GENERIC,
		Types.VoxelKind.GENERIC,
		Types.VoxelKind.GENERIC,
		Types.VoxelKind.GENERIC,
	]
	const DROP_MIN: Array[int] = [0, 1, 1, 1, 2, 1, 2, 0, 0, 1, 0, 2, 1]
	const DROP_MAX: Array[int] = [0, 2, 2, 1, 2, 1, 3, 0, 0, 1, 0, 2, 1]
	## Air is transparent. Fragile reuses the Stone color; the plan gives no hex
	## for Vent ("dark metal grille"), so it uses a darker RuinMetal.
	const BASE_COLOR: Array[Color] = [
		Color(0.0, 0.0, 0.0, 0.0),
		Color("#5c9e3c"),
		Color("#7a5232"),
		Color("#8a8d91"),
		Color("#8b6a3e"),
		Color("#3f7d32"),
		Color("#7fd8ff"),
		Color("#5b5f66"),
		Color("#2b2b33"),
		Color("#8a8d91"),
		Color("#3a3d42"),
		Color("#6b4fa3"),
		Color("#cdb67a"),
	]

	const COUNT: int = 13
	const NAMES: Array[String] = [
		"Air",
		"Grass",
		"Dirt",
		"Stone",
		"Wood",
		"Leaves",
		"Crystal",
		"RuinMetal",
		"Basalt",
		"Fragile",
		"Vent",
		"GridCube",
		"Sand",
	]
	## Atlas tile indices (see Atlas.TILE_*). Air uses tile 0 and is never drawn.
	const TILE_TOP: Array[int] = [0, 0, 2, 3, 4, 6, 7, 8, 9, 10, 11, 12, 13]
	const TILE_SIDE: Array[int] = [0, 1, 2, 3, 5, 6, 7, 8, 9, 10, 11, 12, 13]
	const TILE_BOTTOM: Array[int] = [0, 2, 2, 3, 4, 6, 7, 8, 9, 10, 11, 12, 13]
	const EMISSIVE: Array[bool] = [
		false, false, false, false, false, false, true, false, false, false, false, true, false
	]


## The NOISE table. Not called Noise because that is a native Godot class.
class NoiseLevel:
	const PER_STAFF_HIT: float = 1.5
	const PER_POUND: float = 3.0
	const PER_BLOCK_BREAK: float = 0.5
	const MAX: float = 10.0
	const DECAY: float = 1.0
	const ALERT_RADIUS_BASE: float = 8.0
	const ALERT_RADIUS_PER_NOISE: float = 2.0
	## The HUD ear lights one bar above each threshold.
	const BAR_1: float = 0.0
	const BAR_2: float = 3.5
	const BAR_3: float = 7.0


class Staff:
	const ARM_COST: int = 4
	const LOCK_MESSAGE_TIME: float = 1.0
	const HITS_PER_VOXEL: int = 4
	const DAMAGE: int = 1
	## Scales the staff you see and how far it hits. 1.0 = the T06 size.
	const LENGTH_SCALE: float = 1.1
	const REACH: float = 2.3 * LENGTH_SCALE
	const ARC: float = deg_to_rad(180.0)
	const ARC_MARGIN: float = 0.001
	## Side rays on each half of the arc, to find a block when the aim finds none.
	const SWEEP_RAYS: int = 9
	const BLOCK_RAY: float = 2.3 * LENGTH_SCALE
	## The aim starts above the center and tilts up, so the sphere does not cover it.
	const AIM_HEIGHT: float = 0.35
	const AIM_LIFT: float = 0.25
	const BLOCK_RAY_PITCH_MAX: float = deg_to_rad(45.0)
	const ACTIVE_TIME: float = 0.12
	## Added in T18: how each swing of the chain looks. The reach never changes.
	const COMBO_SWINGS: int = 3
	const COMBO_RESET: float = 0.7  ## s without swinging to start over
	const COMBO_TILT: float = deg_to_rad(45.0)  ## so the second and the third cross at 90°
	const COMBO_LOW_ANGLE: float = deg_to_rad(35.0)  ## how far past the aim a tilted swing ends
	const COMBO_LIFT: float = 0.45  ## m the pivot of a tilted swing rises
	const COMBO_SEED_OFFSET: int = 500
	const SWING_HOLD_MAX: float = 0.8  ## furthest point of the swing where a hit freezes it (T17)
	const COOLDOWN: float = 0.25
	const FINISHER_LOOT_MULT: float = 1.5


class Attack:
	const DASH_DAMAGE: int = 1
	const DASH_REBOUND: float = 6.0
	## Stomp fall speed and pound radius live in Player.
	const STOMP_DAMAGE: int = 1
	const POUND_DAMAGE: int = 2
	const HITSTOP: float = 0.05
	const FLASH_TIME: float = 0.08
	## Added in T17: hits with a weapon in hand (staff, and the sword of T13).
	const WEAPON_HITSTOP: float = 0.09  ## real s
	const FINISHER_HITSTOP: float = 0.14  ## real s, when that hit kills
	## Added in T07.
	const STOMP_MIN_SPEED: float = 4.0  ## m/s of fall needed to stomp
	const STOMP_BOUNCE: float = 8.0  ## m/s up after stomping an enemy
	const CONTACT_REACH: float = 2.0  ## m between centers for a dash or a stomp to land
	const POUND_HEIGHT_TOLERANCE: float = 2.0  ## m above or below the feet the pound reaches


## Added in T25: parry and stagger.
class Parry:
	const PARRY_WINDOW: float = 0.2  ## s before the impact, with a weapon
	const PARRY_WHIFF_LOCK: float = 0.5  ## s without parry after pressing early
	const DASH_PARRY_WINDOW: float = 0.08  ## s from the start of a dash
	const THREAT_RANGE: float = 6.0  ## m, a warning this close makes an early press count
	const PARRY_STUN: float = 0.6  ## s the attacker recoils
	const THIEF_WARN_DISTANCE: float = 3.0  ## m, the thief glows before touching
	const STAGGER_MAX: float = 100.0
	const STAGGER_MAX_ELITE: float = 150.0
	const STAGGER_MAX_BOSS: float = 250.0
	const STAGGER_SWORD_PARRY: float = 60.0
	const STAGGER_STAFF_PARRY: float = 50.0
	const STAGGER_DASH_PARRY: float = 25.0
	const STAGGER_HIT: float = 10.0
	const STAGGER_DECAY_DELAY: float = 3.0  ## s
	const STAGGER_DECAY: float = 15.0  ## per s
	const STAGGER_TIME: float = 2.5  ## s
	const STAGGER_DAMAGE_MULT: int = 2
	const STAGGER_LOOT_MULT: float = 1.5
	const BAR_WIDTH: float = 1.2  ## m
	const BAR_HEIGHT: float = 0.14  ## m
	const BAR_LIFT: float = 0.4  ## m over the head
	const BAR_BACK_COLOR: Color = Color(0.05, 0.05, 0.08, 0.75)
	const BAR_FILL_COLOR: Color = Color(1.0, 0.75, 0.2)
	const BAR_STAGGERED_COLOR: Color = Color(1.0, 1.0, 1.0)
	const SOUND_HZ: float = 1320.0
	const SOUND_TIME: float = 0.18  ## s
	const SOUND_RATE: int = 22050
	const SOUND_DB: float = -8.0


## Sparks where a weapon lands (T17). They run in real time, so they fly in the freeze.
class HitBurst:
	const COUNT_HIGH: int = 16
	const COUNT_LOW: int = 10
	const FINISHER_MULT: float = 1.75  ## more sparks and a bigger flash on a kill
	const LIFETIME: float = 0.35  ## s
	const MAX_STEP: float = 0.034  ## s, the most a single frame advances the sparks
	const SPEED_MIN: float = 7.0  ## m/s
	const SPEED_MAX: float = 15.0
	const DRAG: float = 7.0  ## 1/s, how fast a spark loses its speed
	const GRAVITY: float = 9.0  ## m/s²
	const BACK_BIAS: float = 0.4  ## toward the player, so the target does not hide them
	const UP_BIAS: float = 0.35
	const SIZE: float = 0.2  ## m, side of a spark
	const STRETCH: float = 3.0  ## length of a spark when it starts, in sides
	const FLASH_SIZE: float = 0.5  ## m, side of the cube that flashes at the center
	const FLASH_TIME: float = 0.1  ## s
	const SURFACE_OFFSET: float = 0.4  ## m from the target's center toward the player
	const SEED_OFFSET: int = 400
	const FLASH_COLOR: Color = Color(1.0, 0.98, 0.85)
	const COLORS: Array[Color] = [
		Color(1.0, 1.0, 1.0), Color(1.0, 0.9, 0.35), Color(1.0, 0.5, 0.15)
	]


class Enemies:
	const SOLDIER_HP: int = 3
	const SOLDIER_PATROL_SPEED: float = 2.5
	const SOLDIER_CHASE_SPEED: float = 5.5
	const SOLDIER_DAMAGE: int = 3
	const SOLDIER_LOOT: int = 5
	const SOLDIER_SIGHT: float = 14.0
	const SOLDIER_SIGHT_CONE: float = deg_to_rad(120.0)
	const SOLDIER_ATTACK_RANGE: float = 1.8
	const SOLDIER_TELEGRAPH: float = 0.45
	const SOLDIER_ATTACK_TIME: float = 0.15
	const SOLDIER_ATTACK_ARC: float = deg_to_rad(90.0)
	const SOLDIER_ATTACK_REACH: float = 1.6
	const SOLDIER_ATTACK_COOLDOWN: float = 1.2
	const SOLDIER_STUN: float = 0.3
	const SOLDIER_LOSE_SIGHT_TIME: float = 4.0

	const THIEF_HP: int = 2
	const THIEF_CHASE_SPEED: float = 7.0
	const THIEF_FLEE_SPEED: float = 9.0
	const THIEF_STEAL: int = 5
	const THIEF_LOOT: int = 4
	const THIEF_SIGHT: float = 10.0
	const THIEF_ESCAPE_TIME: float = 6.0

	const TURRET_HP: int = 4
	const TURRET_TURN_SPEED: float = 3.0
	const TURRET_DAMAGE: int = 3
	const TURRET_LOOT: int = 5
	const TURRET_SIGHT: float = 20.0
	const TURRET_TELEGRAPH: float = 0.4
	const TURRET_FIRE_INTERVAL: float = 1.8
	const TURRET_BULLET_SPEED: float = 14.0
	const TURRET_BULLET_RADIUS: float = 0.25
	const TURRET_BULLET_LIFETIME: float = 3.0

	const BIRD_HP: int = 2
	const BIRD_PATROL_SPEED: float = 6.0
	const BIRD_DIVE_SPEED: float = 16.0
	const BIRD_DAMAGE: int = 3
	const BIRD_LOOT: int = 4
	const BIRD_SIGHT: float = 18.0
	const BIRD_MIN_AIR_TIME: float = 0.6
	const BIRD_CIRCLE_RADIUS: float = 8.0
	const BIRD_CIRCLE_HEIGHT: float = 8.0
	const BIRD_TELEGRAPH: float = 0.5
	const BIRD_PREDICT_TIME: float = 0.3
	const BIRD_COOLDOWN: float = 2.5
	const BIRD_HOVER_TIME: float = 0.6

	const ELITE_SOLDIER_HP: int = 6
	const ELITE_SOLDIER_DAMAGE: int = 4
	const ELITE_TURRET_HP: int = 8
	const ELITE_TURRET_DAMAGE: int = 4
	const ELITE_LOOT: int = 10
	const ELITE_TELEGRAPH_SCALE: float = 0.8
	const ELITE_SIZE_SCALE: float = 1.25

	## Added in T07.
	const CUBE_SIZE: float = 0.25  ## m, side of the cubes that make the models
	const BODY_RADIUS: float = 0.45  ## m, collision and hit radius of ground enemies
	const SOLDIER_HEIGHT: float = 2.0
	const THIEF_HEIGHT: float = 0.75
	const TURRET_HEIGHT: float = 1.0
	const BIRD_HEIGHT: float = 0.5
	const TURN_SPEED: float = 10.0  ## rad/s, how fast a body turns to face its way
	const PATROL_LENGTH: float = 6.0  ## m between the two patrol points
	const PATROL_ARRIVE: float = 0.5  ## m, patrol point counts as reached
	const ALERT_ARRIVE: float = 1.0  ## m, noise point counts as reached
	const THIEF_TOUCH_RADIUS: float = 1.1  ## m between centers to steal
	const TURRET_AIM_TOLERANCE: float = 0.3  ## rad, how well aimed before it fires
	const TURRET_MUZZLE: float = 1.6  ## m from the center to the muzzle
	const BIRD_HIT_RADIUS: float = 1.0  ## m between centers to hit in a dive
	const BIRD_DIVE_MAX_TIME: float = 1.5  ## s, a dive that misses ends here
	const BIRD_ARRIVE_DIST: float = 0.6  ## m, dive target or perch counts as reached
	const BIRD_CIRCLE_PULL: float = 2.0  ## 1/s, how hard the bird is pulled back onto its circle
	const LOS_EYE_HEIGHT: float = 0.4  ## m above the center where sight rays start
	const FRAGMENT_RADIUS: float = 0.8  ## m, pickup radius of a fragment
	const FLASH_GLOW: float = 3.0  ## emission when hit
	const TELEGRAPH_GLOW: float = 1.5  ## emission while an attack is announced
	const BURY_SPEED: float = 6.0  ## 1/s, how fast the thief sinks or rises
	const BURY_DEPTH: float = 0.6  ## fraction of its height the thief sinks
	const TURRET_MUZZLE_HEIGHT: float = 0.4  ## m above the center where bullets leave
	const FRAGMENT_SIZE: float = 0.45  ## m, side of the fragment cube
	const FRAGMENT_COLOR: Color = Color(1.0, 0.35, 0.9)
	const ELITE_COLOR: Color = Color(0.16, 0.16, 0.2)
	const BULLET_SIZE: float = 0.3  ## m, side of the bullet cube
	const BULLET_COLOR: Color = Color(1.0, 0.6, 0.15)
	const STUN_FLASH_COLOR: Color = Color(1.0, 1.0, 1.0)
	const DEATH_HEIGHT: float = 0.3  ## m above the center where loot bursts
	const WING_FLAP_SPEED: float = 14.0  ## rad/s
	const WING_FLAP_ANGLE: float = 0.6  ## rad

	## Added in T16: the hopper.
	const HOPPER_HP: int = 2
	const HOPPER_DAMAGE: int = 2
	const HOPPER_LOOT: int = 4
	const HOPPER_SIGHT: float = 14.0
	const HOPPER_LOSE_SIGHT_TIME: float = 4.0
	const HOPPER_HEIGHT: float = 0.75
	const HOPPER_LEAP_HEIGHT: float = 2.2  ## m, enough to land on a ledge of 2 blocks
	const HOPPER_LEAP_RANGE: float = 5.0  ## m, longest leap at the player
	const HOPPER_CROUCH: float = 0.35  ## s it crouches (and glows) before a leap
	const HOPPER_REST: float = 0.6  ## s on the floor between leaps
	const HOPPER_IDLE_REST: float = 1.6  ## s between hops while nobody is near
	const HOPPER_IDLE_RADIUS: float = 1.5  ## m around its start where it hops
	const HOPPER_HIT_RADIUS: float = 1.1  ## m between centers to hurt in the air
	const HOPPER_MIN_AIR_TIME: float = 0.1  ## s before the floor counts as a landing
	const HOPPER_SQUASH: float = 0.65  ## height scale while crouching
	const HOPPER_STRETCH: float = 1.2  ## height scale in the air
	const HOPPER_SCALE_SPEED: float = 6.0  ## 1/s, how fast it squashes and stretches

	## Added in T16: the worm. Its health is its length.
	const WORM_LENGTH: int = 8  ## voxels
	const WORM_MIN_LENGTH: int = 2  ## voxels; a shorter piece dies
	const WORM_SEGMENT: float = 0.55  ## m, side of a voxel
	const WORM_SPACING: float = 0.6  ## m between voxels
	const WORM_SPEED: float = 3.0  ## m/s, whole
	const WORM_SMALL_SPEED: float = 5.0  ## m/s, at the minimum length
	const WORM_CRAWL_SCALE: float = 0.5  ## fraction of its speed while nobody is near
	const WORM_VOXELS_PER_DAMAGE: int = 3  ## 1 of damage for each 3 voxels, rounded up
	const WORM_SIGHT: float = 14.0
	const WORM_LOSE_SIGHT_TIME: float = 4.0
	const WORM_CRAWL_RADIUS: float = 2.5  ## m around its start where it crawls
	const WORM_WEAVE_ANGLE: float = 0.7  ## rad, how far it swings to the sides
	const WORM_WEAVE_SPEED: float = 4.0  ## rad/s
	const WORM_LUNGE_RANGE: float = 3.5  ## m
	const WORM_REAR_TIME: float = 0.5  ## s it raises the head (and glows)
	const WORM_LUNGE_TIME: float = 0.35  ## s
	const WORM_LUNGE_SPEED: float = 10.0  ## m/s
	const WORM_REST: float = 0.9  ## s after a lunge
	const WORM_HIT_RADIUS: float = 1.0  ## m from the head to hurt in a lunge
	const WORM_CLIMB_SPEED: float = 3.0  ## m/s up a wall
	const WORM_CLIMB_MAX: float = 3.0  ## m it climbs before it falls
	const WORM_SPLIT_STUN: float = 0.5  ## s a new worm takes to react
	const WORM_TRAIL_STEP: float = 0.1  ## m between the points of its trail
	const WORM_WAVE_HEIGHT: float = 0.18  ## m the back rises as it crawls
	const WORM_WAVE_SPEED: float = 8.0  ## rad/s
	const WORM_WAVE_STEP: float = 1.1  ## rad between neighbor voxels
	const WORM_REAR_HEIGHT: float = 0.6  ## m the head rises before a lunge
	const WORM_REAR_VOXELS: int = 3  ## voxels that rise with the head
	const WORM_STRIPE_COLOR: Color = Color(0.72, 0.5, 0.95)  ## every other voxel
	const EYE_COLOR: Color = Color(1.0, 0.85, 0.35)  ## hopper and worm

	## Added in T20: the soldier loses limbs.
	const SOLDIER_LIMP_SCALE: float = 0.55  ## fraction of its speed with one leg
	const SOLDIER_CRAWL_SCALE: float = 0.25  ## fraction of its speed with no legs
	const SOLDIER_ONE_HAND_LOSS: int = 1  ## damage it loses without the free arm
	const SOLDIER_UNARMED_DAMAGE: int = 1  ## damage without the arm that holds the staff
	const LIMP_LEAN: float = 0.15  ## rad it leans toward the missing leg
	const LIMP_HEIGHT: float = 0.12  ## m it hops as it moves
	const LIMP_SPEED: float = 9.0  ## rad/s of the hops
	const LIMB_FALL_SPEED: float = 4.0  ## m/s the body drops when it loses its legs
	const LIMB_LEAN_SPEED: float = 1.5  ## rad/s
	const LIMB_PUSH: float = 3.5  ## m/s away from the attacker
	const LIMB_LIFT: float = 4.0  ## m/s up
	const LIMB_SPIN: float = 8.0  ## rad/s, at most on each axis
	const LIMB_LIFETIME: float = 4.0  ## s a cut limb is seen
	const LIMB_SHRINK_TIME: float = 0.5  ## s it takes to shrink away at the end
	## Added in T23: the soldier swings. x: rad the arms rise forward; y: rad the wrist turns.
	const SWING_WINDUP: Vector2 = Vector2(2.6, -2.1)  ## arms up, staff back
	const SWING_HIT: Vector2 = Vector2(0.9, -3.05)  ## arms down, staff at the feet of the target
	const SWING_FALL: Vector2 = Vector2(3.4, -3.4)  ## without legs: stretched ahead on the floor
	const SWING_SPEED: float = 16.0  ## rad/s, so it lands within the strike
	const SWING_REST_SPEED: float = 5.0  ## rad/s, back to rest
	## Added in T22: the soldier without legs or weapon arm drops on you.
	const BUTT_WINDUP: float = 0.3  ## rad it leans back as a warning, without the weapon arm
	const BUTT_ANGLE: float = 0.8  ## rad it tips forward to hit, with legs
	const BUTT_FALL_ANGLE: float = deg_to_rad(90.0)  ## the same without legs: flat on its face
	const BUTT_FALL_SPEED: float = 13.0  ## rad/s, so it lands within the strike
	const BUTT_RISE_SPEED: float = 2.5  ## rad/s, getting up
	const BUTT_RISE_TIME: float = 0.8  ## s before the end of its rest when it starts to get up
	## Added in T21: how well the others work without any limb. With some left, in between.
	const THIEF_NO_HANDS_SCALE: float = 0.2  ## of what it steals: 5, 3 with one hand, 1
	const TURRET_NO_BARREL_SCALE: float = 0.4  ## of the bullet speed; the barrel has 3 cubes
	const BIRD_NO_WINGS_SCALE: float = 0.3  ## of its speed; 0.65 with one wing
	const HOPPER_NO_LEGS_SCALE: float = 0.2  ## of its leap; 0.6 with one leg


class Boss:
	const SIZE: Vector3i = Vector3i(7, 10, 7)
	const TURN_SPEED: float = 0.8
	const CORE_HP: int = 6
	const CORE_COUNT: int = 3
	const CORE_HIT_DROP: int = 2
	const SLAM_TELEGRAPH: float = 1.0
	const SLAM_DAMAGE: int = 8
	const SLAM_RADIUS: float = 3.0
	const WAVE_SPEED: float = 10.0
	const WAVE_HEIGHT: float = 0.8
	const WAVE_RANGE: float = 16.0
	const WAVE_DAMAGE: int = 5
	const BURST_COUNT: int = 5
	const BURST_ARC: float = deg_to_rad(60.0)
	const BURST_INTERVAL: float = 3.0
	const BURST_DAMAGE: int = 3
	const MAX_BIRDS: int = 2
	const CRUMBLE_TIME: float = 3.0
	const DEATH_LOOT_GENERIC: int = 40
	const DEATH_LOOT_CRYSTAL: int = 15
	const DEATH_LOOT_LIFETIME: float = 6.0


## minVoxels is per checkpoint and lives with the level data (03-mapa.md).
class Checkpoint:
	const RADIUS: float = 2.5
	## First checkpoint number from which `--cp` grants each unlock.
	const STAFF_FROM: int = 2
	const MAP_FROM: int = 2
	const GLIDER_FROM: int = 3
	const SPAWN_LIFT: float = 0.5
	const PILLAR_HEIGHT: float = 6.0
	const PILLAR_RADIUS: float = 0.45
	const IDLE_COLOR: Color = Color(0.5, 0.85, 1.0, 0.25)
	const ACTIVE_COLOR: Color = Color(1.0, 0.85, 0.35, 0.4)


class Story:
	const LAYER: int = 5  ## above the HUD, below the screens
	const TYPE_SPEED: float = 40.0  ## characters per second
	const READ_TIME_PER_CHAR: float = 0.07  ## minimum reading time per letter
	const RADIO_HOLD: float = 2.5  ## least time a written page stays
	const PAGE_CHARS: int = 80  ## longer texts are split in pages
	const HINT_TIME: float = 6.0
	const HINT_MIN_TIME: float = 1.5  ## doing the action cannot hide it before this
	const INTRO_DELAY: float = 2.0  ## E01
	const USE_RADIUS: float = 2.0
	const FONT_SIZE: float = 14.0
	const PADDING: float = 8.0
	const RADIO_WIDTH: float = 340.0
	const RADIO_SPOT_RADIUS: float = 2.5  ## m, to use a radio icon
	const RADIO_SPOT_HEIGHT: float = 1.2  ## m, over the ground
	const RADIO_SPOT_SIZE: float = 0.45  ## m
	const RADIO_SPOT_SPIN: float = 1.5  ## rad/s
	const HINT_WIDTH: float = 420.0
	const TERMINAL_WIDTH: float = 460.0
	const MAX_WIDTH: float = 0.7  ## of the screen
	const RADIO_BOTTOM: float = 0.12  ## of the screen height
	const HINT_TOP: float = 0.16
	const ICON_SIZE: float = 20.0
	const BACK_COLOR: Color = Color(0.08, 0.1, 0.16, 0.7)
	const RADIO_COLOR: Color = Color(0.5, 0.85, 1.0)
	const TERMINAL_COLOR: Color = Color(0.4, 1.0, 0.5)
	const TERMINAL_BACK: Color = Color(0.02, 0.07, 0.03, 1.0)
	const BRISA_RADIUS: float = 3.0
	const BRISA_RETURN_RADIUS: float = 6.0
	const BRISA_PARTS: int = 12
	const BUBBLE_TIME: float = 3.0  ## least time a bubble page stays
	const BREAK_TIME: float = 2.0
	const FOCUS_TIME: float = 1.0
	const FOCUS_DISTANCE: float = 5.0
	const BRISA_BODY_COLOR: Color = Color("#a8e4ff")
	const BRISA_CUBE_COLOR: Color = Color("#9b6dff")
	const CUBE_SIZE: float = 0.18
	const BODY_CUBES: int = 8
	const CUBE_SPREAD: float = 1.25  ## of the sphere radius
	const CIRCLE_RADIUS: float = 1.1
	const BOB: float = 0.12  ## m/s
	const BOB_SPEED: float = 2.0
	const BUBBLE_HEIGHT: float = 0.8
	const BUBBLE_WIDTH: float = 420.0  ## px of the label before pixel_size
	const BUBBLE_FONT_SIZE: int = 32
	const BUBBLE_PIXEL_SIZE: float = 0.005
	const BUBBLE_OUTLINE: int = 10


class Hud:
	const MOBILE_SCALE: float = 1.6  ## top-left texts on phones
	const NOISE_BAR_SIZE: float = 12.0
	const NOISE_BAR_GAP: float = 4.0
	const NOISE_LINE_WIDTH: float = 1.5
	const CROSSHAIR_RADIUS: float = 7.0
	const CROSSHAIR_TICK: float = 5.0
	const CROSSHAIR_WIDTH: float = 2.0
	const CROSSHAIR_TARGET_COLOR: Color = Color(1.0, 0.85, 0.3, 1.0)
	const CROSSHAIR_IDLE_COLOR: Color = Color(1.0, 1.0, 1.0, 0.55)
	const HURT_FLASH_TIME: float = 0.3
	const HURT_SHAKE_PX: float = 8.0
	const EMPTY_BLINK_RATE: float = 4.0
	const NORMAL_COLOR: Color = Color.WHITE
	const HURT_COLOR: Color = Color(1.0, 0.25, 0.25)
	const PIE_COLOR: Color = Color(0.5, 0.85, 1.0)
	const PIE_UPDRAFT_COLOR: Color = Color(1.0, 0.65, 0.15)
	const PIE_DELAY: float = 0.3
	const PIE_RADIUS: float = 16.0
	const PIE_BORDER: float = 3.0
	const PIE_OFFSET: Vector2 = Vector2(56.0, -48.0)
	const PIE_SEGMENTS: int = 48
	const PIE_BACK_COLOR: Color = Color(0.08, 0.1, 0.16, 0.65)
	const SEED_OFFSET: int = 400
	## Developer aid: player position on screen. Turn off before release.
	const SHOW_COORDS: bool = true


class Map:
	const CELL: float = 4.0
	const REVEAL_RADIUS: float = 12.0
	const BEACON_COST: int = 10


class Wheel:
	const TIME_SCALE: float = 0.25
	const DEADZONE: float = 0.35
	const IDLE_COLOR: Color = Color(1.0, 1.0, 1.0)
	const SELECTED_COLOR: Color = Color(1.0, 0.85, 0.3)
	const DISABLED_COLOR: Color = Color(0.47, 0.47, 0.47)


class World:
	const CHUNK: int = 16
	const SIZE_X: int = 304
	const SIZE_Y: int = 64
	const SIZE_Z: int = 192
	const SEED: int = 1


## Texture atlas: tiles are laid out left to right, top to bottom.
class Atlas:
	const TILE_SIZE: int = 16
	const COLUMNS: int = 8
	const ROWS: int = 3
	const TILE_COUNT: int = 17
	const CRACK_FIRST_TILE: int = 14
	const CRACK_LEVELS: int = 3
	const NOISE_AMOUNT: float = 0.08
	const SEED_OFFSET: int = 100
	const PATH: String = "res://assets/atlas.png"
	## Atlas uv inset so nearest sampling never bleeds into a neighbor tile.
	const UV_INSET: float = 0.001
	const CRACK_OVERLAY_SIZE: float = 1.005
	const CRACK_OVERLAY_ALPHA: float = 0.9


class Mesher:
	## Vertex color multiplier per ambient occlusion level (0 = fully open).
	const AO_LEVELS: Array[float] = [1.0, 0.85, 0.7, 0.55]
	const EMISSIVE_ENERGY: float = 1.0


class Streaming:
	const MAX_DIRTY_PER_FRAME: int = 4
	const BUILD_BUDGET_MS: float = 8.0


## The far tower, only scenery. Each floor is SHRINK times the one below.
class Aguja:
	const POSITION: Vector3 = Vector3(900.0, 0.0, 64.0)
	const WIDTH: float = 60.0
	const HEIGHT: float = 420.0
	const FLOORS: int = 6
	const SHRINK: float = 0.8
	const COLOR: Color = Color("#1d1b26")
	const LINE_COLOR: Color = Color("#a06bff")
	const LINE_WIDTH: float = 1.6
	const LINES_PER_FACE: int = 3
	const CAMERA_FAR: float = 1500.0


class Quality:
	const LOW_SCALE_3D: float = 0.75
	const HIGH_SCALE_3D: float = 1.0
	const LOW_FOG_DISTANCE: float = 60.0
	const HIGH_FOG_DISTANCE: float = 110.0
	const LOW_MAX_PARTICLES: int = 150
	const HIGH_MAX_PARTICLES: int = 600
