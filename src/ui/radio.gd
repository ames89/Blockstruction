class_name RadioPanel
extends CanvasLayer
## Eco's subtitles: queued, typed letter by letter, each line once per run.

const PLAYED: String = "radio_played"

var lines: Dictionary[String, String] = {}  ## id -> text, set by the level

var _queue: Array[String] = []
var _time: float = 0.0  ## since the current line started
var _current: String = ""
var _box: PanelContainer = PanelContainer.new()
var _label: Label = Label.new()
var _icon: WaveIcon = WaveIcon.new()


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
	_box.add_child(row)
	_box.visible = false
	add_child(_box)
	EventBus.radio.connect(say)


func say(id: String) -> void:
	if not lines.has(id):
		push_warning("Unknown radio line %s" % id)
		return
	if _played().has(id) or _queue.has(id):
		return
	_queue.append(id)


## The line on screen or "".
func current() -> String:
	return _current


func waiting() -> Array[String]:
	return _queue


func _process(delta: float) -> void:
	if _current.is_empty():
		if _queue.is_empty():
			return
		var next: String = _queue.pop_front()
		_start(next)
	_time += delta
	var length: int = lines[_current].length()
	_label.visible_characters = mini(length, int(_time * Cfg.Story.TYPE_SPEED))
	_place()
	if _time >= length / Cfg.Story.TYPE_SPEED + Cfg.Story.RADIO_HOLD:
		_current = ""
		_box.visible = false


func _start(id: String) -> void:
	_current = id
	_time = 0.0
	_label.text = lines[id]
	_label.visible_characters = 0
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
	_icon.custom_minimum_size = Vector2.ONE * Cfg.Story.ICON_SIZE * ui
	_box.reset_size()
	var margin: float = Cfg.Story.PADDING * ui
	var bottom: float = view.y * Cfg.Story.RADIO_BOTTOM
	_box.position = Vector2(margin, view.y - bottom - _box.size.y)
