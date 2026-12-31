class_name OrbitCamera
extends Node3D
## Orbits the player at a steady distance, cuts away the blocks in the way and shakes.

var yaw: float = 0.0
var pitch: float = Cfg.Camera.PITCH_START

var _player: PlayerBody
var _focus: Vector3 = Vector3.ZERO
var _distance: float = Cfg.Camera.DISTANCE
var _cut_radius: float = 0.0
var _freeze_time: float = 0.0
var _shake_time: float = 0.0
var _shake_total: float = 0.0
var _shake_amount: float = 0.0
var _rng: Rng = Rng.new()
var _probe: SphereShape3D = SphereShape3D.new()
var _spot: Vector3 = Vector3.ZERO  ## what a story scene looks at
var _spot_weight: float = 0.0
var _spot_goal: float = 0.0
var _spot_speed: float = 1.0

@onready var _camera: Camera3D = $Camera3D


func _ready() -> void:
	_probe.radius = Cfg.Camera.COLLISION_RADIUS
	EventBus.dashed.connect(_on_dashed)
	EventBus.pounded.connect(_on_pounded)
	EventBus.hurt.connect(_on_hurt)
	EventBus.attacked.connect(_on_attacked)


func _physics_process(delta: float) -> void:
	if _player == null:
		_find_player()
		return
	_apply_input(_player.last_input)
	_follow(delta)
	_place(delta)
	_player.cam_yaw = yaw


## Radius of the hole in the blocks; 0 while nothing covers the player.
func cutaway_radius() -> float:
	return _cut_radius


## Current distance from the point the camera looks at.
func distance() -> float:
	return _distance


func shake(time: float, amount: float) -> void:
	_shake_time = time
	_shake_total = time
	_shake_amount = amount


## Eases towards a point, for story scenes.
func focus_on(point: Vector3, seconds: float) -> void:
	_spot = point
	_spot_goal = 1.0
	_spot_speed = 1.0 / seconds


func release() -> void:
	_spot_goal = 0.0


## How much the camera looks at the story point, 0 to 1.
func focus_weight() -> float:
	return _spot_weight


## Jumps to the player, for respawns.
func snap() -> void:
	if _player == null:
		return
	_focus = _target()
	_spot_goal = 0.0
	_spot_weight = 0.0
	_place(0.0)


func _find_player() -> void:
	_player = get_tree().get_first_node_in_group(PlayerBody.GROUP) as PlayerBody
	snap()


func _apply_input(input: Types.InputState) -> void:
	yaw = wrapf(yaw + input.cam_delta.x, -PI, PI)
	pitch = clampf(pitch + input.cam_delta.y, Cfg.Camera.PITCH_MIN, Cfg.Camera.PITCH_MAX)


func _target() -> Vector3:
	return _player.global_position + Vector3.UP * Cfg.Camera.LOOK_OFFSET_Y


func _follow(delta: float) -> void:
	if _freeze_time > 0.0:
		_freeze_time -= delta
		return
	_focus = _focus.lerp(_target(), minf(1.0, Cfg.Camera.FOLLOW_LERP * delta))


func _is_portrait() -> bool:
	var size: Vector2 = get_viewport().get_visible_rect().size
	return size.y > size.x


func _base_distance() -> float:
	return Cfg.Camera.DISTANCE_PORTRAIT if _is_portrait() else Cfg.Camera.DISTANCE


func _place(delta: float) -> void:
	_camera.fov = rad_to_deg(Cfg.Camera.FOV_PORTRAIT if _is_portrait() else Cfg.Camera.FOV)
	var from: Vector3 = _clear_focus()
	var wanted: float = _base_distance()
	var used_pitch: float = maxf(pitch, Cfg.Camera.PITCH_ORBIT_MIN)
	# Looking up: the rest of the pitch only turns the view, or the camera would
	# go into the floor.
	var tilt: float = used_pitch - pitch
	if tilt > 0.0:
		var span: float = Cfg.Camera.PITCH_ORBIT_MIN - Cfg.Camera.PITCH_MIN
		var lowest: float = _player.global_position.y + Cfg.Camera.LOOK_UP_FOCUS_MIN
		from.y = maxf(from.y - Cfg.Camera.LOOK_UP_DROP * tilt / span, lowest)
	if _is_small_room(from):
		wanted = minf(wanted, Cfg.Camera.ROOM_DISTANCE)
	# delta 0 is a snap (respawn): no easing.
	var weight: float = minf(1.0, Cfg.Camera.DISTANCE_LERP * delta) if delta > 0.0 else 1.0
	_distance = lerpf(_distance, wanted, weight)
	var direction: Vector3 = _direction(used_pitch)
	_spot_weight = move_toward(_spot_weight, _spot_goal, _spot_speed * delta)
	var eased: float = smoothstep(0.0, 1.0, _spot_weight)
	from = from.lerp(_spot, eased)
	var away: float = lerpf(_distance, Cfg.Story.FOCUS_DISTANCE, eased)
	_camera.global_position = from + direction * away + _shake_offset(delta)
	_camera.global_basis = Basis.looking_at(-_direction(used_pitch - tilt))
	_cut_away(delta)


func _cut_away(delta: float) -> void:
	var world: VoxelWorld = get_tree().get_first_node_in_group(VoxelWorld.GROUP) as VoxelWorld
	if world == null:
		return
	var goal: float = Cfg.Camera.CUTAWAY_RADIUS if _is_covered(world.grid) else 0.0
	# delta 0 is a snap (respawn): no fading.
	var step: float = Cfg.Camera.CUTAWAY_FADE_SPEED * delta if delta > 0.0 else INF
	_cut_radius = move_toward(_cut_radius, goal, step)
	var center: Vector3 = _player.global_position
	world.set_cutaway(center, center.y - Cfg.Player.RADIUS, _cut_radius)


## True if a block hides the middle or one side of the player.
func _is_covered(grid: VoxelGrid) -> bool:
	var eye: Vector3 = _camera.global_position
	var reach: float = Cfg.Player.RADIUS * Cfg.Camera.CUTAWAY_PROBE
	var right: Vector3 = _camera.global_basis.x * reach
	var up: Vector3 = _camera.global_basis.y * reach
	for offset: Vector3 in [Vector3.ZERO, right, -right, up, -up]:
		var ray: Vector3 = _player.global_position + offset - eye
		var length: float = ray.length() - Cfg.Player.RADIUS
		if not VoxelRaycast.cast(grid, eye, ray, length).is_empty():
			return true
	return false


func _is_small_room(from: Vector3) -> bool:
	var limit: float = Cfg.Camera.ROOM_SMALL_WIDTH
	for axis: Vector3 in [Vector3.RIGHT, Vector3.BACK]:
		var width: float = _free_distance(from, axis, limit) + _free_distance(from, -axis, limit)
		if width >= limit:
			return false
	return true


## From the focus point towards the camera.
func _direction(at_pitch: float) -> Vector3:
	return Vector3.BACK.rotated(Vector3.RIGHT, -at_pitch).rotated(Vector3.UP, yaw)


## The focus, pulled back if a ceiling or a wall is between it and the player.
func _clear_focus() -> Vector3:
	var center: Vector3 = _player.global_position
	var offset: Vector3 = _focus - center
	var length: float = offset.length()
	if length <= 0.0:
		return _focus
	return center + offset / length * _free_distance(center, offset / length, length)


## How far the probe can travel before touching a block, up to `length`.
func _free_distance(from: Vector3, direction: Vector3, length: float) -> float:
	var query: PhysicsShapeQueryParameters3D = PhysicsShapeQueryParameters3D.new()
	query.shape = _probe
	query.transform = Transform3D(Basis.IDENTITY, from)
	query.motion = direction * length
	query.exclude = [_player.get_rid()]
	var fractions: PackedFloat32Array = get_world_3d().direct_space_state.cast_motion(query)
	return length * fractions[0]


func _shake_offset(delta: float) -> Vector3:
	if _shake_time <= 0.0:
		return Vector3.ZERO
	_shake_time -= delta
	var strength: float = _shake_amount * maxf(_shake_time / _shake_total, 0.0)
	var offset: Vector2 = Vector2(_rng.range_float(-1.0, 1.0), _rng.range_float(-1.0, 1.0))
	return _camera.global_basis * Vector3(offset.x, offset.y, 0.0) * strength


func _on_dashed() -> void:
	_freeze_time = Cfg.Player.DASH_CAMERA_FREEZE


func _on_pounded(_at: Vector3) -> void:
	shake(Cfg.Camera.SHAKE_POUND_TIME, Cfg.Camera.SHAKE_POUND_AMOUNT)


func _on_hurt(_amount: int) -> void:
	shake(Cfg.Camera.SHAKE_HURT_TIME, Cfg.Camera.SHAKE_HURT_AMOUNT)


func _on_attacked() -> void:
	shake(Cfg.Camera.SHAKE_STAFF_TIME, Cfg.Camera.SHAKE_STAFF_AMOUNT)
