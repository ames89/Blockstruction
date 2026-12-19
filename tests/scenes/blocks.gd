extends Node3D
## Test scene: a 64 x 64 terrain with every block in a row and a fixed camera.
## Click breaks the aimed block (testing only).

const AREA: int = 64
const GROUND_TOP: int = 6  ## y of the grass layer
const ROW_Z: int = 32
const ROW_X: int = 10
const BREAK_RANGE: float = 60.0

@onready var _world: VoxelWorld = $VoxelWorld
@onready var _camera: Camera3D = $Camera3D


func _ready() -> void:
	var grid: VoxelGrid = _world.grid
	grid.fill_box(Vector3i.ZERO, Vector3i(AREA - 1, GROUND_TOP - 1, AREA - 1), Types.BlockId.DIRT)
	grid.fill_box(
		Vector3i(0, GROUND_TOP, 0), Vector3i(AREA - 1, GROUND_TOP, AREA - 1), Types.BlockId.GRASS
	)
	for id: int in range(1, Cfg.Blocks.COUNT):
		var x: int = ROW_X + id * 2
		grid.set_block(Vector3i(x, GROUND_TOP + 1, ROW_Z), id)
		grid.set_block(Vector3i(x, GROUND_TOP + 2, ROW_Z), id)
	_world.build_all()


func _unhandled_input(event: InputEvent) -> void:
	var button: InputEventMouseButton = event as InputEventMouseButton
	if button == null or not button.pressed or button.button_index != MOUSE_BUTTON_LEFT:
		return
	var origin: Vector3 = _camera.project_ray_origin(button.position)
	var direction: Vector3 = _camera.project_ray_normal(button.position)
	var hit: Dictionary = VoxelRaycast.cast(_world.grid, origin, direction, BREAK_RANGE)
	if not hit.is_empty():
		var pos: Vector3i = hit["pos"]
		_world.set_block(pos, Types.BlockId.AIR)
