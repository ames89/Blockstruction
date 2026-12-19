class_name CheckpointNode
extends Node3D
## Light pillar checkpoint: activates within RADIUS, saves bag snapshot and game.

@export var id: String = "CP0"
@export var min_voxels: int = 0

var _pillar: MeshInstance3D = MeshInstance3D.new()
var _material: StandardMaterial3D = StandardMaterial3D.new()
var _active: bool = false


func _ready() -> void:
	_build_pillar()
	_set_active(Game.current_cp == id)


func _physics_process(_delta: float) -> void:
	var player: Node = get_tree().get_first_node_in_group(PlayerBody.GROUP)
	if not (player is Node3D):
		return
	var dist: float = (player as Node3D).global_position.distance_to(global_position)
	if dist <= Cfg.Checkpoint.RADIUS and Game.current_cp != id:
		activate()


func activate() -> void:
	Game.current_cp = id
	Game.take_bag_snapshot()
	SaveSystem.save_game()
	_set_active(true)
	EventBus.checkpoint_reached.emit(id)


func spawn_position() -> Vector3:
	return global_position + Vector3.UP * (Cfg.Player.RADIUS + 0.5)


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
