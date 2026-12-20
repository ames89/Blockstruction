extends GutTest


func before_each() -> void:
	Game.reset()


func after_each() -> void:
	Game.reset()


func test_unlock_and_voxels_commands() -> void:
	Debug.run_command("unlock staff")
	Debug.run_command("voxels 30 5")
	assert_true(Game.has_flag("staff_unlocked"))
	assert_eq(Game.bag.generic, 30)
	assert_eq(Game.bag.crystal, 5)


func test_bad_arguments_change_nothing() -> void:
	Debug.run_command("unlock sword")
	Debug.run_command("voxels many")
	assert_false(Game.has_flag("sword_unlocked"))
	assert_eq(Game.bag.total(), 0)
