class_name WheelUI
extends CanvasLayer
## Slow-time form selector. Input is read by InputRouter; UI stays available in any scene.

var _forms: PlayerForms = PlayerForms.new()
var _was_open: bool = false
var _selected: PlayerForms.Form = PlayerForms.Form.SPHERE
var _player: PlayerBody

@onready var _panel: PanelContainer = $Panel
@onready var _choices: RichTextLabel = $Panel/Content/Choices
@onready var _hint: Label = $Panel/Content/Hint


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_panel.visible = false


func _exit_tree() -> void:
	if _was_open:
		Engine.time_scale = 1.0


func _process(_delta: float) -> void:
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group(PlayerBody.GROUP) as PlayerBody
	if _player == null:
		return
	var input: Types.InputState = _player.last_input
	if input.wheel_held:
		if not _was_open:
			_was_open = true
			Engine.time_scale = Cfg.Wheel.TIME_SCALE
			if not InputRouter.touch_active:
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			_open()
		_select(input.wheel_aim)
	elif _was_open:
		_was_open = false
		Engine.time_scale = 1.0
		_apply_selection()
		_panel.visible = false
		if not InputRouter.touch_active:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if input.quick_form != 0:
		_select_quick(input.quick_form)


func _open() -> void:
	_panel.visible = true
	var staff_unlocked: bool = Game.has_flag("staff_unlocked")
	var glider_unlocked: bool = Game.has_flag("glider_unlocked")
	var labels: PackedStringArray = ["[color=#ffffff]Esfera[/color]"]
	if staff_unlocked:
		var missing: int = _forms.missing_staff_voxels(Game.bag.total())
		var staff_label: String = "Bastón"
		if missing > 0:
			staff_label = "[color=#777777]Bastón · Faltan %d[/color]" % missing
		labels.append(staff_label)
	if glider_unlocked:
		labels.append("[color=#ffffff]Planeador[/color]")
	_choices.text = "[center]%s[/center]" % "   ·   ".join(labels)
	_hint.text = ""


func _select(aim: Vector2) -> void:
	var forms: Array[PlayerForms.Form] = _forms.visible_forms(
		Game.has_flag("staff_unlocked"), Game.has_flag("glider_unlocked")
	)
	_selected = _forms.select_from_aim(aim, forms)
	if aim.length() < Cfg.Wheel.DEADZONE:
		return
	if aim.y < -Cfg.Wheel.DEADZONE and Game.has_flag("glider_unlocked"):
		_selected = PlayerForms.Form.GLIDER
	elif aim.x > Cfg.Wheel.DEADZONE and Game.has_flag("staff_unlocked"):
		_selected = PlayerForms.Form.STAFF
	else:
		_selected = PlayerForms.Form.SPHERE
	if _selected == PlayerForms.Form.GLIDER:
		_hint.text = "doble salto"
	elif _selected == PlayerForms.Form.STAFF:
		var missing: int = _forms.missing_staff_voxels(Game.bag.total())
		_hint.text = "Faltan %d" % missing if missing > 0 else ""
	else:
		_hint.text = ""


func _apply_selection() -> void:
	if _player == null:
		return
	match _selected:
		PlayerForms.Form.SPHERE:
			_player.disarm_staff()
		PlayerForms.Form.STAFF:
			if Game.has_flag("staff_unlocked"):
				_player.arm_staff()
		PlayerForms.Form.GLIDER:
			_hint.text = "doble salto"


func _select_quick(form: int) -> void:
	if form == 1:
		_player.disarm_staff()
	elif form == 2 and Game.has_flag("staff_unlocked"):
		_player.arm_staff()
