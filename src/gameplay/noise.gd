class_name GameNoise
extends RefCounted
## Pure noise meter with the last position that caused noise.

var value: float = 0.0
var last_position: Vector3 = Vector3.ZERO


func add(amount: float, at: Vector3) -> void:
	value = clampf(value + amount, 0.0, Cfg.NoiseLevel.MAX)
	last_position = at


func staff_hit(at: Vector3) -> void:
	add(Cfg.NoiseLevel.PER_STAFF_HIT, at)


func pound(at: Vector3) -> void:
	add(Cfg.NoiseLevel.PER_POUND, at)


func block_broken(at: Vector3) -> void:
	add(Cfg.NoiseLevel.PER_BLOCK_BREAK, at)


func step(delta: float) -> void:
	value = maxf(value - Cfg.NoiseLevel.DECAY * delta, 0.0)
