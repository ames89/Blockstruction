class_name Rng
extends RefCounted
## Seeded random numbers. The only source of randomness in the game.

var _generator: RandomNumberGenerator = RandomNumberGenerator.new()


func _init(seed_value: int = Cfg.World.SEED) -> void:
	_generator.seed = seed_value


## Float in [0, 1].
func next_float() -> float:
	return _generator.randf()


## Float in [from, to].
func range_float(from: float, to: float) -> float:
	return _generator.randf_range(from, to)


## Integer in [from, to], both ends included.
func range_int(from: int, to: int) -> int:
	return _generator.randi_range(from, to)
