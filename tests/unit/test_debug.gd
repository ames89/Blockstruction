extends GutTest


func test_parse_args_reads_values_and_flags() -> void:
	var args: Dictionary[String, String] = Debug.parse_args(
		PackedStringArray(["--cp=CP2", "--nosave", "ignored"])
	)
	assert_eq(args, {"cp": "CP2", "nosave": "true"} as Dictionary[String, String])


func test_commands() -> void:
	assert_string_contains(Debug.run_command("help"), "fps")
	assert_ne(Debug.run_command("fps"), Debug.run_command("fps"))
	assert_string_contains(Debug.run_command("nope 1"), "desconocido")
