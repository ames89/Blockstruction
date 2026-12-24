extends Node3D
## Test scene for T07: a flat stone arena with one enemy of each type.
## `-- --scene=arena --enemy=soldier` spawns only that one (soldier, thief, turret,
## bird, hopper, worm, soldier_elite, turret_elite; `none` spawns nothing). `--count=20` spawns
## that many soldiers, thieves and turrets in a grid instead, to measure the
## frame rate.

const AREA: int = 48
const TOP: int = 5  ## y of the grass layer; the floor surface is at TOP + 1
const FLOOR: float = TOP + 1.0
const SPAWN: Vector3 = Vector3(24.5, FLOOR + 0.6, 40.5)
const START_VOXELS: int = 30
const ROW_Z: float = 32.5
const SOLDIER_SCENE: PackedScene = preload("res://src/enemies/soldier.tscn")
const THIEF_SCENE: PackedScene = preload("res://src/enemies/thief.tscn")
const TURRET_SCENE: PackedScene = preload("res://src/enemies/turret.tscn")
const BIRD_SCENE: PackedScene = preload("res://src/enemies/bird.tscn")
const HOPPER_SCENE: PackedScene = preload("res://src/enemies/hopper.tscn")
const WORM_SCENE: PackedScene = preload("res://src/enemies/worm.tscn")
const ORDER: Array[String] = [
	"soldier", "thief", "turret", "bird", "soldier_elite", "turret_elite", "hopper", "worm"
]
const FLOOR_GAP: float = 0.05  ## m above the floor so it falls into place
const GRID_STEP: float = 4.0
const GRID_COLUMNS: int = 7

@onready var _world: VoxelWorld = $VoxelWorld
@onready var _player: PlayerBody = $Player
@onready var _camera: OrbitCamera = $OrbitCamera
@onready var _pickups: PickupSystem = $PickupSystem


func _ready() -> void:
	var grid: VoxelGrid = _world.grid
	grid.fill_box(Vector3i.ZERO, Vector3i(AREA - 1, TOP - 1, AREA - 1), Types.BlockId.DIRT)
	grid.fill_box(Vector3i(0, TOP, 0), Vector3i(AREA - 1, TOP, AREA - 1), Types.BlockId.STONE)
	_world.build_all()
	_pickups.grid = grid
	_pickups.target = _player
	Game.bag.reset()
	Game.bag.add(Types.VoxelKind.GENERIC, START_VOXELS)
	Game.set_flag("staff_unlocked", true)
	Game.set_flag("glider_unlocked", true)
	_player.respawn_at(SPAWN)
	_camera.snap()
	EventBus.died.connect(_on_died)
	var count: int = int(Debug.get_arg("count", "0"))
	if count > 0:
		spawn_grid(count)
		return
	var only: String = Debug.get_arg("enemy")
	if only == "none":
		return
	if only.is_empty():
		for index: int in ORDER.size():
			spawn(ORDER[index], Vector2(10.5 + index * 5.0, ROW_Z), index > 0)
	else:
		spawn(only, Vector2(SPAWN.x, ROW_Z), false)


func _physics_process(_delta: float) -> void:
	if _player.last_input.respawn_pressed:
		_on_died("")


## Spawns one enemy by name at floor level. `patrol` makes soldiers walk.
func spawn(kind: String, at: Vector2, patrol: bool = false) -> EnemyBase:
	var scene: PackedScene = SOLDIER_SCENE
	match kind.trim_suffix("_elite"):
		"thief":
			scene = THIEF_SCENE
		"turret":
			scene = TURRET_SCENE
		"bird":
			scene = BIRD_SCENE
		"hopper":
			scene = HOPPER_SCENE
		"worm":
			scene = WORM_SCENE
	var enemy: EnemyBase = scene.instantiate() as EnemyBase
	enemy.elite = kind.ends_with("_elite")
	if enemy.elite:
		enemy.id = "arena_%s" % kind
	if patrol and enemy.type == EnemyBase.Kind.SOLDIER:
		enemy.patrol_offset = Vector3(Cfg.Enemies.PATROL_LENGTH, 0.0, 0.0)
	# Placed before it enters the tree: it takes its spawn point from there.
	enemy.rotation.y = PI  # faces the player, who starts to the south
	enemy.position = Vector3(at.x, FLOOR + enemy.half_height() + FLOOR_GAP, at.y)
	add_child(enemy)
	return enemy


func spawn_grid(count: int) -> void:
	var kinds: Array[String] = ["soldier", "thief", "turret"]
	for index: int in count:
		var column: int = index % GRID_COLUMNS
		var row: int = index / GRID_COLUMNS
		var at: Vector2 = Vector2(6.5 + column * GRID_STEP, 6.5 + row * GRID_STEP)
		spawn(kinds[index % kinds.size()], at, true)


func _on_died(reason: String) -> void:
	CheckpointNode.respawn_player(_player, SPAWN, reason)
	_camera.snap()
