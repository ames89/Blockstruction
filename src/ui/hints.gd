class_name HintPanel
extends CanvasLayer
## Hints at the top: one at a time, each once per run. A hint leaves after a while
## or when the player does what it says.

const SHOWN: String = "hints_shown"
## Input actions that count as doing what the hint says.
const DONE_ACTIONS: Dictionary[String, Array] = {
	"H01": [&"move_left", &"move_right", &"move_forward", &"move_back"],
	"H02": [&"jump"],
	"H03": [&"dash"],
	"H05": [&"pound"],
	"H06": [&"interact"],
	"H07": [&"attack"],
	"H08": [&"wheel", &"form_2"],
	"H09": [&"map"],
	"H13": [&"interact"],
}

var lines_pc: Dictionary[String, String] = {}  ## set by the level
var lines_touch: Dictionary[String, String] = {}

var _queue: Array[String] = []
var _current: String = ""
var _time: float = 0.0
var _box: PanelContainer = PanelContainer.new()
var _label: Label = Label.new()


func _ready() -> void:
	layer = Cfg.Story.LAYER
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = Cfg.Story.BACK_COLOR
	style.set_content_margin_all(Cfg.Story.PADDING)
	_box.add_theme_stylebox_override("panel", style)
	_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_box.add_child(_label)
	_box.visible = false
	add_child(_box)
	EventBus.hint.connect(push)


func push(id: String) -> void:
	if not lines_pc.has(id):
		push_warning("Unknown hint %s" % id)
		return
	if _shown().has(id) or _queue.has(id):
		return
	_queue.append(id)


## The hint on screen or "".
func current() -> String:
	return _current


func waiting() -> Array[String]:
	return _queue


func text_of(id: String) -> String:
	if InputRouter.touch_active and lines_touch.has(id):
		return lines_touch[id]
	return lines_pc[id]


func _process(delta: float) -> void:
	if _current.is_empty():
		if _queue.is_empty():
			return
		var next: String = _queue.pop_front()
		_start(next)
	_time += delta
	_place()
	var done: bool = _time >= Reading.read_time(_label.text, Cfg.Story.HINT_MIN_TIME) and _did_it()
	if done or _time >= Reading.read_time(_label.text, Cfg.Story.HINT_TIME):
		_current = ""
		_box.visible = false


func _did_it() -> bool:
	for action: StringName in DONE_ACTIONS.get(_current, []):
		if Input.is_action_pressed(action):
			return true
	return false


func _start(id: String) -> void:
	_current = id
	_time = 0.0
	_label.text = text_of(id)
	var shown: Array = _shown()
	shown.append(id)
	Game.set_flag(SHOWN, shown)
	_box.visible = true


func _shown() -> Array:
	var value: Variant = Game.flags.get(SHOWN, [])
	if value is Array:
		return value
	return []


func _place() -> void:
	var view: Vector2 = get_viewport().get_visible_rect().size
	var ui: float = maxf(1.0, Platform.unit_scale(get_viewport()))
	_label.add_theme_font_size_override("font_size", roundi(Cfg.Story.FONT_SIZE * ui))
	_label.custom_minimum_size.x = minf(Cfg.Story.HINT_WIDTH * ui, view.x * Cfg.Story.MAX_WIDTH)
	_box.reset_size()
	_box.position = Vector2((view.x - _box.size.x) * 0.5, view.y * Cfg.Story.HINT_TOP)
