class_name WheelUI
extends CanvasLayer
## Slow-time form selector. Input is read by InputRouter; UI stays available in any scene.

const NAMES: Dictionary[PlayerForms.Form, String] = {
	PlayerForms.Form.SPHERE: "Esfera",
	PlayerForms.Form.STAFF: "Bastón",
	PlayerForms.Form.GLIDER: "Planeador",
}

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


func _open() -> void:
	_panel.visible = true
	_selected = PlayerForms.Form.STAFF if _player.staff.armed else PlayerForms.Form.SPHERE


func _select(aim: Vector2) -> void:
	var forms: Array[PlayerForms.Form] = _forms.visible_forms(
		Game.has_flag("staff_unlocked"), Game.has_flag("glider_unlocked")
	)
	_selected = _forms.select_from_aim(aim, forms, _selected)
	_render(forms)


func _render(forms: Array[PlayerForms.Form]) -> void:
	var missing: int = 0 if _player.staff.armed else _forms.missing_staff_voxels(Game.bag.total())
	var labels: PackedStringArray = PackedStringArray()
	for form: PlayerForms.Form in forms:
		var text: String = NAMES[form]
		var color: Color = Cfg.Wheel.IDLE_COLOR
		if form == PlayerForms.Form.STAFF and missing > 0:
			text += " · Faltan %d" % missing
			color = Cfg.Wheel.DISABLED_COLOR
		if form == _selected:
			text = "▶ %s ◀" % text
			if color == Cfg.Wheel.IDLE_COLOR:
				color = Cfg.Wheel.SELECTED_COLOR
		labels.append("[color=#%s]%s[/color]" % [color.to_html(false), text])
	_choices.text = "[center]%s[/center]" % "   ·   ".join(labels)
	_hint.text = "doble salto" if _selected == PlayerForms.Form.GLIDER else ""


func _apply_selection() -> void:
	if _player == null:
		return
	match _selected:
		PlayerForms.Form.SPHERE:
			_player.disarm_staff()
		PlayerForms.Form.STAFF:
			_player.arm_staff()
