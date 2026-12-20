extends GutTest


func test_noise_adds_clamps_and_decays() -> void:
	var noise: GameNoise = GameNoise.new()
	noise.staff_hit(Vector3(1.0, 2.0, 3.0))
	assert_eq(noise.value, Cfg.NoiseLevel.PER_STAFF_HIT)
	assert_eq(noise.last_position, Vector3(1.0, 2.0, 3.0))
	noise.pound(Vector3.ZERO)
	assert_gt(noise.value, Cfg.NoiseLevel.PER_STAFF_HIT)
	noise.add(Cfg.NoiseLevel.MAX, Vector3.ONE)
	assert_eq(noise.value, Cfg.NoiseLevel.MAX)
	noise.step(1.0)
	assert_eq(noise.value, Cfg.NoiseLevel.MAX - Cfg.NoiseLevel.DECAY)
	noise.step(Cfg.NoiseLevel.MAX)
	assert_eq(noise.value, 0.0)
