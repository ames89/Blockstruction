class_name KillVolume
extends Area3D
## A global box that counts as falling out of the world.

var box: AABB = AABB()


func _ready() -> void:
	monitorable = false
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = box.size
	var collision: CollisionShape3D = CollisionShape3D.new()
	collision.shape = shape
	add_child(collision)
	position = box.get_center()
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node3D) -> void:
	if body is PlayerBody:
		(body as PlayerBody).fall()
