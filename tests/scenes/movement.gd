extends Node3D
## Test scene for T03: voxel terrain with steps of 1, 2 and 3, a shaft 3 wide,
## a trench 8 wide and a pit covered by a Fragile lid.

const AREA: int = 64
const TOP: int = 5  ## y of the grass layer; the floor surface is at TOP + 1
const SPAWN: Vector3 = Vector3(20.5, TOP + 1.5, 40.5)
## Center of the shaft floor. Its inside spans x 9..11, z 39..41.
const SHAFT: Vector3 = Vector3(10.5, TOP + 1.5, 40.5)
const SPIKE_POS: Vector3i = Vector3i(25, TOP + 1, 40)
const SPIKE_DAMAGE: int = 3
const SPIKE_HIT_DIST: float = 1.15
const LOOSE_VOXEL_COUNT: int = 20

@onready var _world: VoxelWorld = $VoxelWorld
@onready var _player: PlayerBody = $Player
@onready var _camera: OrbitCamera = $OrbitCamera
@onready var _pickups: PickupSystem = $PickupSystem
@onready var _checkpoint: CheckpointNode = $Checkpoint0


func _ready() -> void:
	_build_terrain()
	_world.build_all()
	_pickups.grid = _world.grid
	_pickups.target = _player
	var save: SaveData = SaveSystem.load_game()
	if save != null:
		Game.apply_save_data(save)
	if save != null and save.checkpoint == _checkpoint.id:
		_player.position = _checkpoint.spawn_position()
	else:
		_player.position = SPAWN
	_spawn_loose_voxels()
	EventBus.died.connect(_on_died)


func _physics_process(_delta: float) -> void:
	if _player.last_input.respawn_pressed:
		_respawn()
	var spike_center: Vector3 = Vector3(SPIKE_POS) + Vector3(0.5, 0.5, 0.5)
	if _player.global_position.distance_to(spike_center) <= SPIKE_HIT_DIST:
		_player.hurt(SPIKE_DAMAGE, spike_center)


func _build_terrain() -> void:
	var grid: VoxelGrid = _world.grid
	grid.fill_box(Vector3i.ZERO, Vector3i(AREA - 1, TOP - 1, AREA - 1), Types.BlockId.DIRT)
	grid.fill_box(Vector3i(0, TOP, 0), Vector3i(AREA - 1, TOP, AREA - 1), Types.BlockId.GRASS)
	# Steps of 1, 2 and 3 blocks, north of the spawn.
	for height: int in range(1, 4):
		var x: int = 9 + height * 6
		grid.fill_box(
			Vector3i(x, TOP + 1, 26), Vector3i(x + 3, TOP + height, 30), Types.BlockId.STONE
		)
	# Shaft 3 wide, open on the south side at floor level.
	grid.fill_box(Vector3i(8, TOP + 1, 38), Vector3i(12, TOP + 10, 42), Types.BlockId.STONE)
	grid.fill_box(Vector3i(9, TOP + 1, 39), Vector3i(11, TOP + 10, 41), Types.BlockId.AIR)
	grid.fill_box(Vector3i(9, TOP + 1, 42), Vector3i(11, TOP + 3, 42), Types.BlockId.AIR)
	# Trench 8 wide, down to the void.
	grid.fill_box(Vector3i(34, 0, 0), Vector3i(41, TOP, AREA - 1), Types.BlockId.AIR)
	# Pit with a Fragile lid.
	grid.fill_box(Vector3i(22, TOP - 3, 48), Vector3i(25, TOP - 1, 51), Types.BlockId.AIR)
	grid.fill_box(Vector3i(22, TOP, 48), Vector3i(25, TOP, 51), Types.BlockId.FRAGILE)
	# Spike block (GridCube) that deals 3 damage on contact.
	grid.set_block(SPIKE_POS, Types.BlockId.GRID_CUBE)


func _spawn_loose_voxels() -> void:
	for i: int in LOOSE_VOXEL_COUNT:
		var pos: Vector3 = Vector3(14.5 + (i % 5) * 1.4, TOP + 1.5, 33.5 + int(i / 5.0) * 1.4)
		_pickups.spawn(Types.VoxelKind.GENERIC, pos, Vector3.ZERO, -1.0, "mv_%d" % i)


func _respawn() -> void:
	var target: Vector3 = (
		_checkpoint.spawn_position() if Game.current_cp == _checkpoint.id else SPAWN
	)
	_player.respawn_at(target)
	_camera.snap()


func _on_died(reason: String) -> void:
	if reason == "fall":
		Game.bag.remove(Cfg.Player.FALL_PENALTY)
	else:
		Game.restore_bag_for_respawn(_checkpoint.min_voxels)
	_respawn()
