extends GutTest

const LEVEL: PackedScene = preload("res://levels/cap1/cap1.tscn")

var _saved_nosave: String = ""


func before_each() -> void:
	_saved_nosave = Debug.get_arg("nosave")
	Debug.set_arg("nosave")


func after_each() -> void:
	Game.reset()
	Debug.set_arg("nosave", _saved_nosave)


func test_the_start_scene_is_the_level() -> void:
	var start: String = ProjectSettings.get_setting("application/run/main_scene")
	assert_eq(start, LEVEL.resource_path)


func test_main_runs_60_physics_frames() -> void:
	var main: Node = LEVEL.instantiate()
	add_child_autofree(main)
	await wait_physics_frames(60)
	assert_true(main.is_inside_tree())
	assert_not_null(get_viewport().get_camera_3d())
