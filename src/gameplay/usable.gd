class_name Usable
extends Node3D
## A spot the player can use. Only the nearest one in reach answers `interact`.

signal used

const GROUP: StringName = &"usables"

var radius: float = Cfg.Story.USE_RADIUS


func _ready() -> void:
	add_to_group(GROUP)


func _physics_process(_delta: float) -> void:
	# One of them speaks for all.
	if get_tree().get_first_node_in_group(GROUP) != self:
		return
	var player: PlayerBody = get_tree().get_first_node_in_group(PlayerBody.GROUP) as PlayerBody
	if player == null:
		return
	var near: Usable = nearest(get_tree(), player.global_position)
	var touch: TouchControls = (
		get_tree().get_first_node_in_group(TouchControls.GROUP) as TouchControls
	)
	if touch != null:
		touch.set_usable(near != null)
	if near != null and player.last_input.interact_pressed:
		near.used.emit()


static func nearest(tree: SceneTree, at: Vector3) -> Usable:
	var best: Usable = null
	var best_distance: float = INF
	for node: Node in tree.get_nodes_in_group(GROUP):
		var usable: Usable = node as Usable
		var distance: float = usable.global_position.distance_to(at)
		if distance <= usable.radius and distance < best_distance:
			best = usable
			best_distance = distance
	return best
