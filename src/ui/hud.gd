extends CanvasLayer
## Minimal HUD: voxel count (top-left), crystal/brisa if present, hurt shake/flash.

const NORMAL_COLOR: Color = Color.WHITE
const HURT_COLOR: Color = Color(1.0, 0.25, 0.25)

var _hurt_timer: float = 0.0
var _blink_time: float = 0.0
var _base_pos: Vector2 = Vector2.ZERO
var _rng: Rng = Rng.new(Cfg.World.SEED + 400)

@onready var _panel: Control = $Container
@onready var _count_label: Label = $Container/MainRow/CountLabel
@onready var _extra_label: Label = $Container/ExtraLabel


func _ready() -> void:
	_base_pos = _panel.position
	EventBus.hurt.connect(_on_hurt)
	_refresh()


func _process(delta: float) -> void:
	_refresh()
	if _hurt_timer > 0.0:
		_hurt_timer = maxf(_hurt_timer - delta, 0.0)
		var amount: float = Cfg.Hud.HURT_SHAKE_PX * (_hurt_timer / Cfg.Hud.HURT_FLASH_TIME)
		_panel.position = (
			_base_pos
			+ Vector2(_rng.range_float(-amount, amount), _rng.range_float(-amount, amount))
		)
		_count_label.modulate = HURT_COLOR
	elif Game.bag.total() == 0:
		_panel.position = _base_pos
		_blink_time += delta
		var on: bool = int(_blink_time * Cfg.Hud.EMPTY_BLINK_RATE) % 2 == 0
		_count_label.modulate = HURT_COLOR if on else NORMAL_COLOR
	else:
		_panel.position = _base_pos
		_blink_time = 0.0
		_count_label.modulate = NORMAL_COLOR


func _refresh() -> void:
	_count_label.text = "%d / %d" % [Game.bag.total(), Game.bag.capacity()]
	var extras: PackedStringArray = PackedStringArray()
	if Game.bag.crystal > 0:
		extras.append("Cristal: %d" % Game.bag.crystal)
	if Game.bag.brisa > 0:
		extras.append("Brisa: %d" % Game.bag.brisa)
	_extra_label.visible = not extras.is_empty()
	_extra_label.text = "  ".join(extras)


func _on_hurt(_amount: int) -> void:
	_hurt_timer = Cfg.Hud.HURT_FLASH_TIME
