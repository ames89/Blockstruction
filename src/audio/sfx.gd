extends Node
## Listens to EventBus and plays generated sounds. Filled in by T11.

var _parry: AudioStreamPlayer = AudioStreamPlayer.new()


func _ready() -> void:
	_parry.stream = _ping(Cfg.Parry.SOUND_HZ, Cfg.Parry.SOUND_TIME)
	_parry.volume_db = Cfg.Parry.SOUND_DB
	add_child(_parry)
	EventBus.parried.connect(func(_at: Vector3) -> void: _parry.play())


## A metallic ping: two tones that fade out.
func _ping(hz: float, seconds: float) -> AudioStreamWAV:
	var count: int = int(Cfg.Parry.SOUND_RATE * seconds)
	var data: PackedByteArray = PackedByteArray()
	data.resize(count * 2)
	for i: int in count:
		var t: float = float(i) / Cfg.Parry.SOUND_RATE
		var fade: float = pow(1.0 - float(i) / count, 2.0)
		var wave: float = (sin(TAU * hz * t) + sin(TAU * hz * 1.5 * t)) * 0.5
		data.encode_s16(i * 2, int(wave * fade * 32767.0))
	var stream: AudioStreamWAV = AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = Cfg.Parry.SOUND_RATE
	stream.data = data
	return stream
