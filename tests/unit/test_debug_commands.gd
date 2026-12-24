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


func test_flag_command() -> void:
	Debug.run_command("flag glider_unlocked true")
	assert_true(Game.has_flag("glider_unlocked"))
	Debug.run_command("flag glider_unlocked false")
	assert_false(Game.has_flag("glider_unlocked"))


func test_new_commands_reject_bad_arguments() -> void:
	for command: String in ["tp", "tp 1 2", "tp a b c"]:
		assert_string_starts_with(Debug.run_command(command), "Uso: tp")
	assert_string_starts_with(Debug.run_command("cp"), "Uso: cp")
	assert_string_starts_with(Debug.run_command("kill"), "Uso: kill")
	assert_string_starts_with(Debug.run_command("kill some"), "Uso: kill")
	assert_string_starts_with(Debug.run_command("flag x"), "Uso: flag")
	assert_string_starts_with(Debug.run_command("flag x maybe"), "Uso: flag")
	assert_false(Game.flags.has("x"))


func test_commands_without_a_level() -> void:
	assert_eq(Debug.run_command("tp 1 2 3"), "No hay jugador en esta escena")
	assert_string_contains(Debug.run_command("cp CP9"), "No existe")
	assert_eq(Debug.run_command("kill all"), "Enemigos eliminados: 0")


func test_starting_at_a_checkpoint_grants_what_came_before() -> void:
	Game.start_at_checkpoint("CP2", 15)
	assert_true(Game.has_flag("staff_unlocked"))
	assert_true(Game.has_flag("map_unlocked"))
	assert_false(Game.has_flag("glider_unlocked"))
	assert_eq(Game.bag.total(), 15)
	Game.start_at_checkpoint("CP3", 12)
	assert_true(Game.has_flag("glider_unlocked"))
	assert_eq(Game.bag.total(), 15, "it never takes voxels away")
