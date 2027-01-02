class_name RadioPanel
extends CanvasLayer
## Eco's subtitles: queued, typed letter by letter, each line once per run.
## The level calls say() when the player opens a radio icon.
## Long lines come in pages; "next" skips ahead.
## Where dialogs are held, only "next" turns the page.

const PLAYED: String = "radio_played"

var lines: Dictionary[String, String] = {}  ## id -> text, set by the level

var _queue: Array[String] = []
var _time: float = 0.0  ## since the current page started
var _pages: Array[String] = []  ## of the current line, not shown yet
var _current: String = ""
var _box: PanelContainer = PanelContainer.new()
var _label: Label = Label.new()
var _icon: WaveIcon = WaveIcon.new()
var _next: Label = Label.new()


class WaveIcon:
	extends Control

	func _draw() -> void:
		var color: Color = Cfg.Story.RADIO_COLOR
		var origin: Vector2 = Vector2(0.0, size.y * 0.5)
		draw_circle(origin + Vector2(size.x * 0.15, 0.0), size.x * 0.1, color)
		for ring: int in range(1, 4):
			var radius: float = size.x * 0.25 * ring
			draw_arc(origin, radius, -PI / 4.0, PI / 4.0, 12, color, 2.0, true)


func _ready() -> void:
	layer = Cfg.Story.LAYER
	var row: HBoxContainer = HBoxContainer.new()
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = Cfg.Story.BACK_COLOR
	style.set_content_margin_all(Cfg.Story.PADDING)
	_box.add_theme_stylebox_override("panel", style)
	_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	row.add_child(_icon)
	row.add_child(_label)
	var column: VBoxContainer = VBoxContainer.new()
	_next.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_next.add_theme_color_override("font_color", Cfg.Story.RADIO_COLOR)
	column.add_child(row)
	column.add_child(_next)
	_box.add_child(column)
	_box.visible = false
	add_child(_box)


func say(id: String) -> void:
	if not lines.has(id):
		push_warning("Unknown radio line %s" % id)
		return
	if was_played(id) or _queue.has(id):
		return
	_queue.append(id)


## The line on screen or "".
func current() -> String:
	return _current


func waiting() -> Array[String]:
	return _queue


func was_played(id: String) -> bool:
	return _played().has(id)


func _process(delta: float) -> void:
	if _current.is_empty():
		if _queue.is_empty():
			return
		var next: String = _queue.pop_front()
		_start(next)
	_time += delta
	_label.visible_characters = mini(_label.text.length(), int(_time * Cfg.Story.TYPE_SPEED))
	var held: bool = Platform.holds_dialogs()
	_next.visible = held or not _pages.is_empty() or not _queue.is_empty()
	_next.text = NextPrompt.text()
	_place()
	if not held and _time >= _typing_time() + Reading.read_time(_label.text, Cfg.Story.RADIO_HOLD):
		_turn_page()


func _input(event: InputEvent) -> void:
	if _current.is_empty() or not NextPrompt.pressed(event, _box.get_global_rect()):
		return
	get_viewport().set_input_as_handled()
	advance()


## Writes the whole page, or goes to the next one if it is already written.
func advance() -> void:
	if _current.is_empty():
		return
	if _time < _typing_time():
		_time = _typing_time()
		_label.visible_characters = _label.text.length()
	else:
		_turn_page()


func _typing_time() -> float:
	return _label.text.length() / Cfg.Story.TYPE_SPEED


func _turn_page() -> void:
	if _pages.is_empty():
		_current = ""
		_box.visible = false
	else:
		_show_page()


func _show_page() -> void:
	var page: String = _pages.pop_front()
	_time = 0.0
	_label.text = page
	_label.visible_characters = 0


func _start(id: String) -> void:
	_current = id
	_pages = Reading.pages(lines[id])
	_show_page()
	var played: Array = _played()
	played.append(id)
	Game.set_flag(PLAYED, played)
	_box.visible = true


func _played() -> Array:
	var value: Variant = Game.flags.get(PLAYED, [])
	if value is Array:
		return value
	return []


## Bottom left, above where the thumb rolls.
func _place() -> void:
	var view: Vector2 = get_viewport().get_visible_rect().size
	var ui: float = maxf(1.0, Platform.unit_scale(get_viewport()))
	_label.add_theme_font_size_override("font_size", roundi(Cfg.Story.FONT_SIZE * ui))
	_label.custom_minimum_size.x = minf(Cfg.Story.RADIO_WIDTH * ui, view.x * Cfg.Story.MAX_WIDTH)
	_next.add_theme_font_size_override("font_size", roundi(Cfg.Story.FONT_SIZE * ui))
	_icon.custom_minimum_size = Vector2.ONE * Cfg.Story.ICON_SIZE * ui
	_box.reset_size()
	var margin: float = Cfg.Story.PADDING * ui
	var bottom: float = view.y * Cfg.Story.RADIO_BOTTOM
	_box.position = Vector2(margin, view.y - bottom - _box.size.y)
