class_name PickupSystem
extends Node3D
## Manages loose voxel pickups with simple grid physics, magnet and MultiMesh drawing.

const GROUP: StringName = &"pickup_system"
const KIND_COUNT: int = 4

var grid: VoxelGrid = null
var target: Node3D = null
var _rng: Rng = Rng.new(Cfg.World.SEED + Cfg.Bag.SEED_OFFSET)
var _pickups: Array[Pickup] = []
var _taken: Array[Pickup] = []  ## map pickups collected since the level loaded
var _meshes: Array[MultiMeshInstance3D] = []


class Pickup:
	var id: String = ""
	var kind: int = Types.VoxelKind.GENERIC
	var pos: Vector3 = Vector3.ZERO
	var home: Vector3 = Vector3.ZERO  ## where it was spawned
	var vel: Vector3 = Vector3.ZERO
	var lifetime: float = -1.0  ## -1 = permanent map pickup
	var pickup_delay: float = 0.0  ## seconds before magnet/collection starts
	var age: float = 0.0
	var pulled: bool = false  ## the magnet moved it on the previous step


func _ready() -> void:
	add_to_group(GROUP)
	EventBus.respawned.connect(_on_respawned)
	_build_meshes()


func _physics_process(delta: float) -> void:
	var player_pos: Vector3 = Vector3(INF, INF, INF)
	var player: Node3D = _get_target()
	if player != null:
		player_pos = player.global_position
	step(delta, player_pos)
	_update_meshes()


## Adds a pickup unless its permanent id was already collected.
func spawn(
	kind: int,
	pos: Vector3,
	vel: Vector3 = Vector3.ZERO,
	lifetime: float = -1.0,
	id: String = "",
	pickup_delay: float = 0.0
) -> Pickup:
	if not id.is_empty() and Game.is_pickup_collected(id):
		return null
	var pickup: Pickup = Pickup.new()
	pickup.id = id
	pickup.kind = kind
	pickup.pos = pos
	pickup.home = pos
	pickup.vel = vel
	pickup.lifetime = lifetime
	pickup.pickup_delay = pickup_delay
	_pickups.append(pickup)
	return pickup


## Scatters voxels outward from `pos` using the seeded RNG.
func scatter(pos: Vector3, counts: Dictionary, lifetime: float = Cfg.Bag.DROP_LIFETIME) -> void:
	for kind_variant: Variant in counts.keys():
		if not (kind_variant is int):
			continue
		var kind: int = kind_variant
		var raw_amount: Variant = counts[kind_variant]
		if not (raw_amount is int):
			continue
		var amount: int = raw_amount
		for _i: int in amount:
			var angle: float = _rng.range_float(0.0, TAU)
			var speed: float = _rng.range_float(
				Cfg.Bag.SCATTER_SPEED_MIN, Cfg.Bag.SCATTER_SPEED_MAX
			)
			var spread: float = Cfg.Bag.SCATTER_SPREAD
			var direction: Vector3 = Vector3(cos(angle) * spread, 1.0, sin(angle) * spread)
			var vel: Vector3 = direction.normalized() * speed
			spawn(
				kind,
				pos + Vector3.UP * Cfg.Bag.PICKUP_SIZE,
				vel,
				lifetime,
				"",
				Cfg.Bag.DROP_PICKUP_DELAY
			)


## Advances pickup physics, magnet, collection and lifetime. Returns count collected.
func step(delta: float, player_pos: Vector3) -> int:
	var collected: int = 0
	var i: int = _pickups.size() - 1
	var has_player: bool = is_finite(player_pos.x)
	while i >= 0:
		var pickup: Pickup = _pickups[i]
		pickup.age += delta
		pickup.pickup_delay = maxf(pickup.pickup_delay - delta, 0.0)
		if pickup.lifetime >= 0.0:
			pickup.lifetime -= delta
			if pickup.lifetime <= 0.0:
				_pickups.remove_at(i)
				i -= 1
				continue

		var dist: float = pickup.pos.distance_to(player_pos) if has_player else INF
		var can_fit: bool = (
			pickup.kind == Types.VoxelKind.RELIC or Game.bag.total() < Game.bag.capacity()
		)
		var can_grab: bool = has_player and can_fit and pickup.pickup_delay <= 0.0
		if can_grab and dist <= Cfg.Bag.PICKUP_RADIUS:
			if Game.bag.add(pickup.kind, 1) > 0:
				if not pickup.id.is_empty():
					Game.mark_pickup_collected(pickup.id)
					_taken.append(pickup)
				EventBus.picked_up.emit(pickup.kind)
				_pickups.remove_at(i)
				collected += 1
				i -= 1
				continue

		if can_grab and dist <= Cfg.Bag.MAGNET_RADIUS:
			_pull(pickup, player_pos, delta)
		else:
			if pickup.pulled:
				pickup.pulled = false
				pickup.vel = Vector3.ZERO
			if pickup.lifetime >= 0.0:
				_step_voxel_physics(pickup, delta)
		i -= 1
	return collected


func count() -> int:
	return _pickups.size()


func clear() -> void:
	_pickups.clear()
	_taken.clear()
	_update_meshes()


## Dying by a hit gives back the map pickups taken since the checkpoint: Game no
## longer has them as collected, so they return to their place.
func _on_respawned(_cp: String) -> void:
	for i: int in range(_taken.size() - 1, -1, -1):
		var pickup: Pickup = _taken[i]
		if not Game.is_pickup_collected(pickup.id):
			_taken.remove_at(i)
			spawn(pickup.kind, pickup.home, Vector3.ZERO, pickup.lifetime, pickup.id)


## Flies straight at the player. Sideways speed is dropped: keeping it makes the
## pickup orbit or fly off when the player turns.
func _pull(pickup: Pickup, player_pos: Vector3, delta: float) -> void:
	var to_player: Vector3 = (player_pos - pickup.pos).normalized()
	var speed: float = maxf(pickup.vel.dot(to_player), 0.0) + Cfg.Bag.MAGNET_ACCEL * delta
	pickup.vel = to_player * minf(speed, Cfg.Bag.MAGNET_MAX_SPEED)
	pickup.pos += pickup.vel * delta
	pickup.pulled = true


func _step_voxel_physics(pickup: Pickup, delta: float) -> void:
	pickup.vel.y = maxf(pickup.vel.y - Cfg.Player.GRAVITY * delta, -Cfg.Player.MAX_FALL_SPEED)
	var half: float = Cfg.Bag.PICKUP_SIZE * 0.5
	var next_x: float = pickup.pos.x + pickup.vel.x * delta
	if _is_solid_at(Vector3(next_x, pickup.pos.y, pickup.pos.z)):
		pickup.vel.x = -pickup.vel.x * Cfg.Bag.PICKUP_BOUNCE
	else:
		pickup.pos.x = next_x
	var next_z: float = pickup.pos.z + pickup.vel.z * delta
	if _is_solid_at(Vector3(pickup.pos.x, pickup.pos.y, next_z)):
		pickup.vel.z = -pickup.vel.z * Cfg.Bag.PICKUP_BOUNCE
	else:
		pickup.pos.z = next_z
	var next_y: float = pickup.pos.y + pickup.vel.y * delta
	if pickup.vel.y < 0.0 and _is_solid_at(Vector3(pickup.pos.x, next_y - half, pickup.pos.z)):
		pickup.pos.y = floorf(next_y - half) + 1.0 + half
		if absf(pickup.vel.y) < Cfg.Bag.PICKUP_REST_SPEED:
			var keep: float = maxf(0.0, 1.0 - Cfg.Bag.PICKUP_FRICTION * delta)
			pickup.vel.y = 0.0
			pickup.vel.x *= keep
			pickup.vel.z *= keep
		else:
			pickup.vel.y = -pickup.vel.y * Cfg.Bag.PICKUP_BOUNCE
	else:
		pickup.pos.y = next_y


func _is_solid_at(p: Vector3) -> bool:
	if grid == null:
		return false
	return grid.is_solid(Vector3i(floori(p.x), floori(p.y), floori(p.z)))


func _get_target() -> Node3D:
	if target != null and is_instance_valid(target):
		return target
	var found: Node = get_tree().get_first_node_in_group(PlayerBody.GROUP)
	if found is Node3D:
		target = found as Node3D
	return target


func _build_meshes() -> void:
	var colors: Array[Color] = [
		Cfg.Bag.GENERIC_COLOR,
		Cfg.Bag.CRYSTAL_COLOR,
		Cfg.Bag.BRISA_COLOR,
		Cfg.Bag.RELIC_COLOR,
	]
	for kind: int in KIND_COUNT:
		var box: BoxMesh = BoxMesh.new()
		box.size = Vector3.ONE * Cfg.Bag.PICKUP_SIZE
		var mat: StandardMaterial3D = StandardMaterial3D.new()
		mat.albedo_color = colors[kind]
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		box.material = mat
		var mm: MultiMesh = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = box
		mm.instance_count = 0
		var mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
		mmi.name = "Pickups_%d" % kind
		mmi.multimesh = mm
		mmi.top_level = true
		add_child(mmi)
		_meshes.append(mmi)


func _update_meshes() -> void:
	if _meshes.size() < KIND_COUNT:
		return
	var buckets: Array[Array] = [[], [], [], []]
	for pickup: Pickup in _pickups:
		if (
			pickup.lifetime >= 0.0
			and pickup.lifetime <= Cfg.Bag.LOOT_BLINK_TIME
			and int(pickup.age * Cfg.Bag.PICKUP_BLINK_RATE) % 2 == 1
		):
			continue
		if pickup.kind >= 0 and pickup.kind < KIND_COUNT:
			buckets[pickup.kind].append(pickup)
	for kind: int in KIND_COUNT:
		var mm: MultiMesh = _meshes[kind].multimesh
		var list: Array = buckets[kind]
		if mm.instance_count != list.size():
			mm.instance_count = list.size()
		for idx: int in list.size():
			var item: Variant = list[idx]
			if not (item is Pickup):
				continue
			var pickup: Pickup = item
			var bob: float = sin(pickup.age * Cfg.Bag.PICKUP_BOB_SPEED) * Cfg.Bag.PICKUP_BOB_HEIGHT
			var basis: Basis = Basis(Vector3.UP, pickup.age * Cfg.Bag.PICKUP_SPIN_SPEED)
			mm.set_instance_transform(idx, Transform3D(basis, pickup.pos + Vector3.UP * bob))
