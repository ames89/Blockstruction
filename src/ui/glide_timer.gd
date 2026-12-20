class_name GlideTimer
extends Control
## Small pie next to the sphere while gliding. It fills up as the flight time is
## spent: a full circle means the wings are about to close.

var _gliding_time: float = 0.0  ## very short glides never show the pie
var _used: float = 0.0  ## 0 = just opened, 1 = out of time
var _color: Color = Cfg.Hud.PIE_COLOR


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false


func _process(delta: float) -> void:
	var player: PlayerBody = get_tree().get_first_node_in_group(PlayerBody.GROUP) as PlayerBody
	var camera: Camera3D = get_viewport().get_camera_3d()
	var gliding: bool = player != null and player.motor.state == PlayerMotor.State.GLIDE
	_gliding_time = _gliding_time + delta if gliding else 0.0
	visible = (
		_gliding_time >= Cfg.Hud.PIE_DELAY
		and camera != null
		and not camera.is_position_behind(player.global_position)
	)
	if not visible:
		return
	position = camera.unproject_position(player.global_position) + Cfg.Hud.PIE_OFFSET
	_used = player.motor.glider.used_fraction()
	_color = (Cfg.Hud.PIE_UPDRAFT_COLOR if player.motor.is_in_updraft() else Cfg.Hud.PIE_COLOR)
	queue_redraw()


func _draw() -> void:
	var radius: float = Cfg.Hud.PIE_RADIUS
	draw_circle(Vector2.ZERO, radius + Cfg.Hud.PIE_BORDER, Cfg.Hud.PIE_BACK_COLOR, true, -1.0, true)
	var steps: int = ceili(_used * Cfg.Hud.PIE_SEGMENTS)
	if steps == 0:
		return
	# Clockwise from the top, like a clock.
	var points: PackedVector2Array = [Vector2.ZERO]
	for i: int in steps + 1:
		var angle: float = TAU * minf(float(i) / Cfg.Hud.PIE_SEGMENTS, _used)
		points.append(Vector2.UP.rotated(angle) * radius)
	# Triangles instead of one polygon: a full turn would close over itself.
	for i: int in range(1, points.size() - 1):
		draw_primitive([points[0], points[i], points[i + 1]], [_color, _color, _color], [])
