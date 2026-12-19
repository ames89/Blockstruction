extends GutTest

const SAMPLES: int = 50


func test_same_seed_gives_same_sequence() -> void:
	assert_eq(_sequence(7), _sequence(7))


func test_different_seed_gives_different_sequence() -> void:
	assert_ne(_sequence(7), _sequence(8))


func test_ranges_stay_inside_limits() -> void:
	var rng: Rng = Rng.new(1)
	for _i: int in SAMPLES:
		assert_between(rng.range_int(1, 3), 1, 3)
		assert_between(rng.range_float(4.0, 6.0), 4.0, 6.0)


func _sequence(seed_value: int) -> Array[float]:
	var rng: Rng = Rng.new(seed_value)
	var values: Array[float] = []
	for _i: int in SAMPLES:
		values.append(rng.next_float())
		values.append(rng.range_float(-5.0, 5.0))
		values.append(float(rng.range_int(0, 1000)))
	return values
