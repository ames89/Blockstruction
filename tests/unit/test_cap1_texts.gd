extends GutTest


func test_every_id_of_the_level_triggers_has_a_text() -> void:
	for entity: Dictionary in Cap1Entities.all():
		if entity["kind"] == "radio":
			var line: String = entity["line"]
			assert_true(Cap1Texts.RADIO.has(line), line)
		if entity["kind"] != "trigger":
			continue
		var event: String = entity["event"]
		var id: String = event.get_slice(":", 1)
		match event.get_slice(":", 0):
			"radio":
				assert_true(Cap1Texts.RADIO.has(id), id)
			"hint":
				assert_true(Cap1Texts.HINTS_PC.has(id), id)


func test_every_id_of_the_story_script_has_a_text() -> void:
	var source: String = FileAccess.get_file_as_string("res://levels/cap1/story_script.gd")
	var regex: RegEx = RegEx.create_from_string('"(E\\d+[ab]?|H\\d\\d)"')
	var found: Array[RegExMatch] = regex.search_all(source)
	assert_gt(found.size(), 8)
	for result: RegExMatch in found:
		var id: String = result.get_string(1)
		var known: Dictionary = Cap1Texts.HINTS_PC if id.begins_with("H") else Cap1Texts.RADIO
		assert_true(known.has(id), id)
