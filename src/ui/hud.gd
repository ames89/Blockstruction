extends CanvasLayer
## Minimal HUD: voxel count (top-left), crystal/brisa if present, hurt shake/flash.

var _hurt_timer: float = 0.0
var _blink_time: float = 0.0
var _base_pos: Vector2 = Vector2.ZERO
var _rng: Rng = Rng.new(Cfg.World.SEED + Cfg.Hud.SEED_OFFSET)

@onready var _panel: Control = $Container
@onready var _count_label: Label = $Container/MainRow/CountLabel
@onready var _extra_label: Label = $Container/ExtraLabel
@onready var _staff_label: Label = $Container/StaffMessage
@onready var _noise_label: Label = $Container/NoiseLabel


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
		_count_label.modulate = Cfg.Hud.HURT_COLOR
	elif Game.bag.total() == 0:
		_panel.position = _base_pos
		_blink_time += delta
		var on: bool = int(_blink_time * Cfg.Hud.EMPTY_BLINK_RATE) % 2 == 0
		_count_label.modulate = Cfg.Hud.HURT_COLOR if on else Cfg.Hud.NORMAL_COLOR
	else:
		_panel.position = _base_pos
		_blink_time = 0.0
		_count_label.modulate = Cfg.Hud.NORMAL_COLOR


func _refresh() -> void:
	_count_label.text = "%d / %d" % [Game.bag.total(), Game.bag.capacity()]
	var extras: PackedStringArray = PackedStringArray()
	if Game.bag.crystal > 0:
		extras.append("Cristal: %d" % Game.bag.crystal)
	if Game.bag.brisa > 0:
		extras.append("Brisa: %d" % Game.bag.brisa)
	_extra_label.visible = not extras.is_empty()
	_extra_label.text = "  ".join(extras)
	_noise_label.text = _noise_text()
	_staff_label.visible = _staff_locked_time() > 0.0
	if _staff_label.visible:
		_staff_label.text = "Faltan %d" % maxi(Cfg.Staff.ARM_COST - Game.bag.total(), 0)


func _staff_locked_time() -> float:
	var player: PlayerBody = get_tree().get_first_node_in_group(PlayerBody.GROUP) as PlayerBody
	return player.staff_locked_time() if player != null else 0.0


func _noise_text() -> String:
	var amount: float = Game.noise.value
	var first: String = "■" if amount > Cfg.NoiseLevel.BAR_1 else "□"
	var second: String = "■" if amount > Cfg.NoiseLevel.BAR_2 else "□"
	var third: String = "■" if amount > Cfg.NoiseLevel.BAR_3 else "□"
	return "◖ %s%s%s" % [first, second, third]


func _on_hurt(_amount: int) -> void:
	_hurt_timer = Cfg.Hud.HURT_FLASH_TIME
