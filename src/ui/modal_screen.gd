class_name ModalScreen
extends CanvasLayer
## Base of the screens that cover the game. While open it pauses the tree, shows the
## mouse and keeps the clicks. Subclasses fill `_rows` in _build().

signal closed

var _rows: VBoxContainer = VBoxContainer.new()
var _panel: PanelContainer = PanelContainer.new()
var _panel_style: StyleBoxFlat = StyleBoxFlat.new()
var _root: Control = Control.new()
var _theme: Theme = Theme.new()
var _title: Label = Label.new()
var _scale: float = 1.0  ## canvas units per Cfg.Menu unit
var _was_paused: bool = false  ## another screen was already open


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = Cfg.Menu.LAYER
	visible = false
	_root.name = "Root"
	_root.theme = _theme
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_root)
	var backdrop: ColorRect = ColorRect.new()
	backdrop.color = Cfg.Menu.BACKDROP_COLOR
	backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.add_child(backdrop)
	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(center)
	_panel_style.bg_color = Cfg.Menu.PANEL_COLOR
	_panel_style.border_color = Cfg.Menu.ACCENT_COLOR
	_panel.add_theme_stylebox_override("panel", _panel_style)
	center.add_child(_panel)
	_panel.add_child(_rows)
	_title.add_theme_color_override("font_color", Cfg.Menu.ACCENT_COLOR)
	_build()
	get_viewport().size_changed.connect(_layout)


func _exit_tree() -> void:
	if visible and not _was_paused:
		get_tree().paused = false


func open() -> void:
	if visible:
		return
	_was_paused = get_tree().paused
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	visible = true
	_layout()
	_first_focus().grab_focus()


func close() -> void:
	if not visible:
		return
	visible = false
	get_tree().paused = _was_paused
	if not _was_paused:
		InputRouter.read()  # drops the input piled up while it was open
		if not InputRouter.touch_active and get_tree().has_group(PlayerBody.GROUP):
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	closed.emit()


## Creates the content. Called once.
func _build() -> void:
	pass


## The control that gets the focus on open, for keyboard and gamepad.
func _first_focus() -> Control:
	return _rows


## Sizes that depend on the screen. Extend it to size the content.
func _layout() -> void:
	_scale = maxf(1.0, Platform.unit_scale(get_viewport()))
	_theme.default_font_size = roundi(Cfg.Menu.FONT_SIZE * _scale)
	_title.add_theme_font_size_override("font_size", roundi(Cfg.Menu.TITLE_SIZE * _scale))
	_rows.add_theme_constant_override("separation", roundi(Cfg.Menu.GAP * _scale))
	_panel_style.set_border_width_all(roundi(Cfg.Menu.BORDER * _scale))
	_panel_style.set_content_margin_all(Cfg.Menu.PADDING * _scale)


func _size_button(button: Button, width: float) -> void:
	button.custom_minimum_size = Vector2(width, Cfg.Menu.BUTTON_HEIGHT) * _scale
