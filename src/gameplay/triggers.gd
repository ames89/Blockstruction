class_name TriggerArea
extends Area3D
## Fires once per load of the level when the player enters it: `event` is
## "type:value", with type hint, radio or story. Nothing is saved, so story
## triggers (the ambush) fire again after loading.

var event: String = ""
var box: AABB = AABB()  ## global box; without volume, a sphere of `radius`
var center: Vector3 = Vector3.ZERO
var radius: float = 0.0

var _fired: bool = false


func _ready() -> void:
	monitorable = false
	var collision: CollisionShape3D = CollisionShape3D.new()
	if box.has_volume():
		var shape: BoxShape3D = BoxShape3D.new()
		shape.size = box.size
		collision.shape = shape
		position = box.get_center()
	else:
		var sphere: SphereShape3D = SphereShape3D.new()
		sphere.radius = radius
		collision.shape = sphere
		position = center
	add_child(collision)
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node3D) -> void:
	if _fired or not body is PlayerBody:
		return
	_fired = true
	var value: String = event.get_slice(":", 1)
	match event.get_slice(":", 0):
		"hint":
			EventBus.hint.emit(value)
		"radio":
			EventBus.radio.emit(value)
		"story":
			EventBus.story.emit(value)
		_:
			push_warning("Unknown trigger event %s" % event)
