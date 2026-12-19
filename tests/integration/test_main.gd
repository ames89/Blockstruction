extends GutTest

const MAIN_SCENE: PackedScene = preload("res://src/main.tscn")


func test_main_runs_60_physics_frames() -> void:
	var main: Node = MAIN_SCENE.instantiate()
	add_child_autofree(main)
	await wait_physics_frames(60)
	assert_true(main.is_inside_tree())
	assert_not_null(get_viewport().get_camera_3d())
