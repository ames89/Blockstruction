extends CanvasLayer
## Minimal HUD: generic and Brisa count (top-left), crystal/Brisa if present,
## hurt shake/flash.

var _hurt_timer: float = 0.0
var _blink_time: float = 0.0
var _base_pos: Vector2 = Vector2.ZERO
var _rng: Rng = Rng.new(Cfg.World.SEED + Cfg.Hud.SEED_OFFSET)

@onready var _panel: Control = $Container
@onready var _count_label: Label = $Container/MainRow/CountLabel
@onready var _extra_label: Label = $Container/ExtraLabel
@onready var _staff_label: Label = $Container/StaffMessage
@onready var _coords_label: Label = $Container/CoordsLabel


func _ready() -> void:
	if Platform.is_mobile():
		_panel.scale = Vector2.ONE * Cfg.Hud.MOBILE_SCALE
	_base_pos = _panel.position
	_coords_label.visible = Cfg.Hud.SHOW_COORDS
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
	var bag: VoxelBag = Game.bag
	_count_label.text = (
		"%d / %d" % [bag.generic + bag.brisa, bag.capacity(Types.VoxelKind.GENERIC)]
	)
	var extras: PackedStringArray = PackedStringArray()
	if Game.bag.crystal > 0:
		extras.append("Cristal: %d / %d" % [bag.crystal, bag.capacity(Types.VoxelKind.CRYSTAL)])
	if Game.bag.brisa > 0:
		extras.append("Brisa: %d" % Game.bag.brisa)
	_extra_label.visible = not extras.is_empty()
	_extra_label.text = "  ".join(extras)
	_refresh_coords()
	_staff_label.visible = _staff_locked_time() > 0.0
	if _staff_label.visible:
		_staff_label.text = "Faltan %d" % maxi(Cfg.Staff.ARM_COST - Game.bag.total(), 0)


## The block the player is in, as the map plan counts them.
func _refresh_coords() -> void:
	if not Cfg.Hud.SHOW_COORDS:
		return
	var player: PlayerBody = get_tree().get_first_node_in_group(PlayerBody.GROUP) as PlayerBody
	if player == null:
		_coords_label.text = ""
		return
	var at: Vector3i = Vector3i(player.global_position.floor())
	_coords_label.text = "X %d  Y %d  Z %d" % [at.x, at.y, at.z]


func _staff_locked_time() -> float:
	var player: PlayerBody = get_tree().get_first_node_in_group(PlayerBody.GROUP) as PlayerBody
	return player.staff_locked_time() if player != null else 0.0


func _on_hurt(_amount: int) -> void:
	_hurt_timer = Cfg.Hud.HURT_FLASH_TIME
