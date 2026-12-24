class_name WormTrail
extends RefCounted
## The path the head of a worm walked (pure). The other voxels follow it, so the
## body bends where the head turned. The first point is always the head.

var points: PackedVector3Array = PackedVector3Array()


## A straight trail behind `head`, for a worm that has not moved.
static func straight(head: Vector3, back: Vector3, length: int) -> WormTrail:
	var trail: WormTrail = WormTrail.new()
	var reach: float = length * Cfg.Enemies.WORM_SPACING
	trail.points.append(head)
	trail.points.append(head + back.normalized() * reach)
	return trail


func advance(head: Vector3, length: int) -> void:
	points[0] = head
	if points.size() < 2 or head.distance_to(points[1]) >= Cfg.Enemies.WORM_TRAIL_STEP:
		points.insert(0, head)
		_trim(length * Cfg.Enemies.WORM_SPACING)


## Where each of the first `length` voxels goes.
func place(length: int) -> PackedVector3Array:
	var placed: PackedVector3Array = PackedVector3Array()
	var walked: float = 0.0
	var index: int = 1
	for voxel: int in length:
		var wanted: float = voxel * Cfg.Enemies.WORM_SPACING
		while (
			index < points.size() - 1
			and walked + points[index - 1].distance_to(points[index]) < wanted
		):
			walked += points[index - 1].distance_to(points[index])
			index += 1
		if points.size() < 2:
			placed.append(points[0])
			continue
		var step: float = points[index - 1].distance_to(points[index])
		var part: float = clampf((wanted - walked) / step, 0.0, 1.0) if step > 0.0 else 0.0
		placed.append(points[index - 1].lerp(points[index], part))
	return placed


## The trail of a worm that starts at voxel `first` of this one.
func from_voxel(first: int) -> WormTrail:
	var rest: WormTrail = WormTrail.new()
	rest.points.append(place(first + 1)[first])
	var skip: float = first * Cfg.Enemies.WORM_SPACING
	var walked: float = 0.0
	for index: int in range(1, points.size()):
		walked += points[index - 1].distance_to(points[index])
		if walked > skip:
			rest.points.append(points[index])
	return rest


## Forgets the points past `reach` meters from the head.
func _trim(reach: float) -> void:
	var walked: float = 0.0
	for index: int in range(1, points.size()):
		walked += points[index - 1].distance_to(points[index])
		if walked >= reach:
			points.resize(index + 1)
			return
