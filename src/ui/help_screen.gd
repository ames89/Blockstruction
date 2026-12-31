class_name HelpScreen
extends ModalScreen
## How to play, with the controls of the device in use. Opened from the pause and
## from the web menu.

var _close_button: Button = Button.new()
var _scroll: ScrollContainer = ScrollContainer.new()
var _content: VBoxContainer = VBoxContainer.new()
var _intro: Label = Label.new()
var _grid: GridContainer = GridContainer.new()


func _build() -> void:
	layer = Cfg.Menu.LAYER + 1  # above the pause that opens it
	var header: HBoxContainer = HBoxContainer.new()
	_title.text = HelpTexts.TITLE
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(_title)
	_close_button.name = "Close"
	_close_button.text = "Cerrar"
	_close_button.pressed.connect(close)
	header.add_child(_close_button)
	_rows.add_child(header)

	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_rows.add_child(_scroll)
	_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.add_child(_content)
	_intro.text = HelpTexts.INTRO
	_intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_content.add_child(_intro)
	_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content.add_child(_grid)
	# The wrapped texts only know their height once they have a width.
	_content.minimum_size_changed.connect(_fit_height)


func open() -> void:
	if visible:
		return
	var rows: Array[PackedStringArray] = HelpTexts.rows(
		InputRouter.current_device(),
		Game.has_flag("staff_unlocked"),
		Game.has_flag("glider_unlocked")
	)
	_fill(rows)
	_scroll.scroll_vertical = 0
	super.open()


func _physics_process(_delta: float) -> void:
	if not visible:
		return
	if (
		Input.is_action_just_pressed(InputRouter.PAUSE)
		or Input.is_action_just_pressed(&"ui_cancel")
	):
		close()


func _first_focus() -> Control:
	return _close_button


func _fill(rows: Array[PackedStringArray]) -> void:
	for old: Node in _grid.get_children():
		_grid.remove_child(old)
		old.queue_free()
	for row: PackedStringArray in rows:
		var line: HBoxContainer = HBoxContainer.new()
		line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var key: Label = _add_label(line, row[0])
		key.add_theme_color_override("font_color", Cfg.Menu.ACCENT_COLOR)
		var text: Label = _add_label(line, row[1])
		text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_grid.add_child(line)


func _add_label(line: HBoxContainer, text: String) -> Label:
	var label: Label = Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	line.add_child(label)
	return label


func _layout() -> void:
	super._layout()
	var gap: int = roundi(Cfg.Menu.GAP * _scale)
	var screen: float = get_viewport().get_visible_rect().size.x / _scale
	var width: float = minf(screen - Cfg.Menu.MARGIN * 2.0, Cfg.Menu.PANEL_WIDTH)
	_panel.custom_minimum_size.x = width * _scale
	_size_button(_close_button, Cfg.Menu.CLOSE_WIDTH)
	_content.add_theme_constant_override("separation", gap)
	_grid.columns = 2 if width >= Cfg.Menu.TWO_COLUMNS_WIDTH else 1
	_grid.add_theme_constant_override("v_separation", gap)
	_grid.add_theme_constant_override("h_separation", roundi(Cfg.Menu.COLUMN_GAP * _scale))
	for line: Node in _grid.get_children():
		(line as HBoxContainer).add_theme_constant_override("separation", gap)
		(line.get_child(0) as Label).custom_minimum_size.x = Cfg.Menu.KEY_WIDTH * _scale
	_fit_height()


## As tall as the text, up to the screen; the rest scrolls.
func _fit_height() -> void:
	var screen: float = get_viewport().get_visible_rect().size.y
	var frame: float = _panel.get_combined_minimum_size().y - _scroll.custom_minimum_size.y
	var room: float = screen - Cfg.Menu.MARGIN * 2.0 * _scale - frame
	_scroll.custom_minimum_size.y = minf(_content.get_combined_minimum_size().y, room)
