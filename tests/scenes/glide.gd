extends Node3D
## Test scene for T05: 6 m tower, gaps of 14, 20 and 31 m, and one updraft.

const SPAWN: Vector3 = Vector3(-2.0, 6.5, 0.0)
const VOXELS: int = 20

@onready var _player: PlayerBody = $Player
@onready var _camera: OrbitCamera = $OrbitCamera


func _ready() -> void:
	Game.bag.reset()
	Game.bag.add(Types.VoxelKind.GENERIC, VOXELS)
	Game.set_flag("glider_unlocked", true)
	EventBus.died.connect(_on_died)


func _physics_process(_delta: float) -> void:
	if _player.last_input.respawn_pressed:
		_on_died("")


func _on_died(_reason: String) -> void:
	_player.respawn_at(SPAWN)
	_camera.snap()
