class_name Types
## Shared enums and small data classes.

## Ids match the BLOCKS table in 02-valores.md and are stored in level files.
enum BlockId {
	AIR = 0,
	GRASS = 1,
	DIRT = 2,
	STONE = 3,
	WOOD = 4,
	LEAVES = 5,
	CRYSTAL = 6,
	RUIN_METAL = 7,
	BASALT = 8,
	FRAGILE = 9,
	VENT = 10,
	GRID_CUBE = 11,
	SAND = 12,
}

enum VoxelKind {
	GENERIC = 0,
	CRYSTAL = 1,
	BRISA = 2,
	RELIC = 3,
}


## Player input for one physics step.
class InputState:
	var move: Vector2 = Vector2.ZERO  ## -1..1, camera relative; x right, y back
	var cam_delta: Vector2 = Vector2.ZERO  ## radians this step
	var jump_held: bool = false
	var jump_pressed: bool = false  ## first step only
	var dash_held: bool = false
	var dash_pressed: bool = false
	var attack_pressed: bool = false
	var pound_pressed: bool = false
	var interact_pressed: bool = false
	var wheel_held: bool = false
	var wheel_aim: Vector2 = Vector2.ZERO
	var quick_form: int = 0  ## 0 none, 1 sphere, 2 staff
	var map_pressed: bool = false
	var pause_pressed: bool = false
	var respawn_pressed: bool = false
