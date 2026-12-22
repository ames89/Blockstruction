class_name CheckpointNode
extends Node3D
## Light pillar checkpoint: each time the player comes in range it saves the
## bag snapshot and the game. Also holds the respawn rule.

const GROUP: StringName = &"checkpoints"

@export var id: String = "CP0"
@export var min_voxels: int = 0
## Global box where it activates. Without volume, RADIUS around the node is used.
@export var area: AABB = AABB()

var _pillar: MeshInstance3D = MeshInstance3D.new()
var _material: StandardMaterial3D = StandardMaterial3D.new()
var _active: bool = false
var _inside: bool = false  ## the player was in range on the previous step


func _ready() -> void:
	add_to_group(GROUP)
	EventBus.checkpoint_reached.connect(_on_checkpoint_reached)
	EventBus.respawned.connect(_on_respawned)
	_build_pillar()
	_set_active(Game.current_cp == id)


func _physics_process(_delta: float) -> void:
	var player: Node = get_tree().get_first_node_in_group(PlayerBody.GROUP)
	if not (player is Node3D):
		return
	var inside: bool = is_in_range((player as Node3D).global_position)
	if inside and not _inside:
		activate()
	_inside = inside


func is_in_range(at: Vector3) -> bool:
	if area.has_volume():
		return area.has_point(at)
	return at.distance_to(global_position) <= Cfg.Checkpoint.RADIUS


func activate() -> void:
	Game.current_cp = id
	Game.take_bag_snapshot()
	SaveSystem.save_game()
	EventBus.checkpoint_reached.emit(id)


func spawn_position() -> Vector3:
	return global_position + Vector3.UP * (Cfg.Player.RADIUS + Cfg.Checkpoint.SPAWN_LIFT)


## The checkpoint to come back to, or null before reaching the first one.
static func find_current(tree: SceneTree) -> CheckpointNode:
	for node: Node in tree.get_nodes_in_group(GROUP):
		if node is CheckpointNode and (node as CheckpointNode).id == Game.current_cp:
			return node as CheckpointNode
	return null


## Puts the player back at the current checkpoint, or at `fallback` without one.
## `reason` is the one from EventBus.died; empty for a manual respawn.
static func respawn_player(player: PlayerBody, fallback: Vector3, reason: String = "") -> void:
	var current: CheckpointNode = find_current(player.get_tree())
	# Before the death rules, so the staff voxels are neither doubled nor spared.
	player.disarm_staff()
	Game.apply_death(reason, current.min_voxels if current != null else 0)
	player.respawn_at(current.spawn_position() if current != null else fallback)
	EventBus.respawned.emit(Game.current_cp)


func _on_checkpoint_reached(reached: String) -> void:
	_set_active(reached == id)


## Coming back here is not a new visit: it must not save over the snapshot.
func _on_respawned(cp: String) -> void:
	_set_active(cp == id)
	_inside = cp == id


func _set_active(active: bool) -> void:
	_active = active
	_material.albedo_color = Cfg.Checkpoint.ACTIVE_COLOR if active else Cfg.Checkpoint.IDLE_COLOR


func _build_pillar() -> void:
	var mesh: CylinderMesh = CylinderMesh.new()
	mesh.top_radius = Cfg.Checkpoint.PILLAR_RADIUS
	mesh.bottom_radius = Cfg.Checkpoint.PILLAR_RADIUS
	mesh.height = Cfg.Checkpoint.PILLAR_HEIGHT
	_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_material.albedo_color = Cfg.Checkpoint.IDLE_COLOR
	mesh.material = _material
	_pillar.name = "Pillar"
	_pillar.mesh = mesh
	_pillar.position = Vector3.UP * (Cfg.Checkpoint.PILLAR_HEIGHT * 0.5)
	_pillar.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_pillar)
