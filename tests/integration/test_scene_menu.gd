extends GutTest

const MENU: PackedScene = preload("res://src/ui/scene_menu.tscn")
const MENU_SCRIPT: GDScript = preload("res://src/ui/scene_menu.gd")


func test_every_button_opens_an_existing_scene() -> void:
	var menu: Node = MENU.instantiate()
	add_child_autofree(menu)
	var scenes: Dictionary[String, String] = MENU_SCRIPT.get_script_constant_map()["SCENES"]
	assert_gt(scenes.size(), 0)
	for button_name: String in scenes:
		var button: Button = menu.get_node("Center/Rows/" + button_name) as Button
		assert_eq(button.pressed.get_connections().size(), 1, button_name)
		assert_true(ResourceLoader.exists(scenes[button_name]), scenes[button_name])


func test_the_web_build_starts_in_the_menu() -> void:
	var start: String = ProjectSettings.get_setting("application/run/main_scene.web")
	assert_eq(start, MENU.resource_path)


func test_the_help_opens_from_the_menu() -> void:
	var menu: Node = MENU.instantiate()
	add_child_autofree(menu)
	(menu.get_node("Center/Rows/Help") as Button).pressed.emit()
	var help: HelpScreen = menu.get_node("HelpScreen") as HelpScreen
	assert_true(help.visible)
	help.close()
	assert_false(get_tree().paused)
