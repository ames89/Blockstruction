extends Control
## Marks on screen where the staff is about to hit. Only shown while armed.

var _color: Color = Cfg.Hud.CROSSHAIR_IDLE_COLOR


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false


func _process(_delta: float) -> void:
	var player: PlayerBody = get_tree().get_first_node_in_group(PlayerBody.GROUP) as PlayerBody
	var aim: Dictionary = player.staff_aim() if player != null else {}
	visible = not aim.is_empty()
	if not visible:
		return
	var point: Vector3 = aim["point"]
	var camera: Camera3D = get_viewport().get_camera_3d()
	visible = not camera.is_position_behind(point)
	position = camera.unproject_position(point)
	var on_target: bool = aim["on_target"]
	_color = Cfg.Hud.CROSSHAIR_TARGET_COLOR if on_target else Cfg.Hud.CROSSHAIR_IDLE_COLOR
	queue_redraw()


func _draw() -> void:
	var radius: float = Cfg.Hud.CROSSHAIR_RADIUS
	var width: float = Cfg.Hud.CROSSHAIR_WIDTH
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 32, _color, width, true)
	for side: Vector2 in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
		var inner: Vector2 = side * radius
		draw_line(inner, inner + side * Cfg.Hud.CROSSHAIR_TICK, _color, width, true)
