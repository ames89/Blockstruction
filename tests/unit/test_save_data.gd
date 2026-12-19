extends GutTest


func test_round_trip_preserves_state() -> void:
	var save: SaveData = SaveData.new()
	save.checkpoint = "CP2"
	save.bag = {"generic": 12, "crystal": 3, "brisa": 1, "relic": 2}
	save.flags = {"glider_unlocked": true}
	save.collected_pickups = ["p1", "p2"]
	save.dead_enemies = ["e1"]
	save.changed_blocks = [[10, 5, 20, 0]]
	save.revealed_cells = [[1, 2], [1, 3]]
	save.huella = 42
	save.time = 123.5

	var loaded: SaveData = SaveData.from_dict(save.to_dict())
	assert_not_null(loaded)
	assert_eq(loaded.version, SaveData.VERSION)
	assert_eq(loaded.checkpoint, "CP2")
	assert_eq(loaded.bag, save.bag)
	assert_eq(loaded.flags, save.flags)
	assert_eq(loaded.collected_pickups, save.collected_pickups)
	assert_eq(loaded.dead_enemies, save.dead_enemies)
	assert_eq(loaded.changed_blocks, save.changed_blocks)
	assert_eq(loaded.revealed_cells, save.revealed_cells)
	assert_eq(loaded.huella, 42)
	assert_eq(loaded.time, 123.5)


func test_wrong_version_returns_null() -> void:
	var data: Dictionary = {"version": SaveData.VERSION + 1, "checkpoint": "CP1"}
	assert_null(SaveData.from_dict(data))


func test_blocks_and_cells_stay_int_through_json() -> void:
	var save: SaveData = SaveData.new()
	save.changed_blocks = [[10, 5, 20, 0]]
	save.revealed_cells = [[1, 2]]
	var parsed: Variant = JSON.parse_string(JSON.stringify(save.to_dict()))
	var data: Dictionary = parsed
	var loaded: SaveData = SaveData.from_dict(data)
	assert_eq(loaded.changed_blocks, save.changed_blocks)
	assert_eq(loaded.revealed_cells, save.revealed_cells)
