class_name TerminalScreen
extends ModalScreen
## The green terminal: its text types itself, with a button to close.

var text: String = ""  ## set before opening it
var close_text: String = ""

var _body: Label = Label.new()
var _close_button: Button = Button.new()
var _time: float = 0.0


func _build() -> void:
	_title.visible = false  # in the tree all the same, so it is freed with it
	_rows.add_child(_title)
	_body.name = "Body"
	_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body.add_theme_color_override("font_color", Cfg.Story.TERMINAL_COLOR)
	_rows.add_child(_body)
	_close_button.name = "Close"
	_close_button.pressed.connect(close)
	_rows.add_child(_close_button)


func open() -> void:
	_time = 0.0
	# Read here: the level sets the texts after this node is ready.
	_body.text = text
	_close_button.text = close_text
	_body.visible_characters = 0
	super.open()


func _process(delta: float) -> void:
	if visible:
		_time += delta
		_body.visible_characters = int(_time * Cfg.Story.TYPE_SPEED)


func _first_focus() -> Control:
	return _close_button


func _layout() -> void:
	super._layout()
	_panel_style.bg_color = Cfg.Story.TERMINAL_BACK
	_panel_style.border_color = Cfg.Story.TERMINAL_COLOR
	var view: float = get_viewport().get_visible_rect().size.x
	_body.custom_minimum_size.x = minf(
		Cfg.Story.TERMINAL_WIDTH * _scale, view * Cfg.Story.MAX_WIDTH
	)
	_size_button(_close_button, Cfg.Menu.BUTTON_WIDTH)
