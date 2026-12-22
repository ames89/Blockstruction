class_name BarrierBody
extends StaticBody3D
## Invisible wall over a global box. Used where the world ends without rock.

@export var box: AABB = AABB()


func _ready() -> void:
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = box.size
	var collision: CollisionShape3D = CollisionShape3D.new()
	collision.shape = shape
	add_child(collision)
	global_position = box.get_center()
