extends Node
## Command line arguments, FPS label and debug console (F1).

const FLAG_ON: String = "true"
const HELP_TEXT: String = "Comandos: fps, help, unlock staff|glider, voxels N [cristal]"

var _args: Dictionary[String, String] = {}
var _fps_label: Label = Label.new()
var _console: PanelContainer = PanelContainer.new()
var _console_output: Label = Label.new()
var _console_input: LineEdit = LineEdit.new()


func _init() -> void:
	_args = parse_args(OS.get_cmdline_user_args())


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_overlay()
	_fps_label.visible = has_arg("fps") or OS.is_debug_build()


func _process(_delta: float) -> void:
	if _fps_label.visible:
		_fps_label.text = "FPS %d" % int(Engine.get_frames_per_second())


func _input(event: InputEvent) -> void:
	if not OS.is_debug_build():
		return
	var key: InputEventKey = event as InputEventKey
	if key == null or not key.pressed or key.echo or key.keycode != KEY_F1:
		return
	_console.visible = not _console.visible
	if _console.visible:
		_console_input.grab_focus()
	else:
		_console_input.release_focus()
	get_viewport().set_input_as_handled()


## Turns ["--cp=CP2", "--nosave"] into {"cp": "CP2", "nosave": "true"}.
func parse_args(raw: PackedStringArray) -> Dictionary[String, String]:
	var parsed: Dictionary[String, String] = {}
	for arg: String in raw:
		if not arg.begins_with("--"):
			continue
		var body: String = arg.trim_prefix("--")
		var split_at: int = body.find("=")
		if split_at < 0:
			parsed[body] = FLAG_ON
		else:
			parsed[body.left(split_at)] = body.substr(split_at + 1)
	return parsed


func has_arg(arg_name: String) -> bool:
	return _args.has(arg_name)


func get_arg(arg_name: String, default_value: String = "") -> String:
	return _args.get(arg_name, default_value)


## Turns an argument on for tests; an empty value removes it.
func set_arg(arg_name: String, value: String = FLAG_ON) -> void:
	if value.is_empty():
		_args.erase(arg_name)
	else:
		_args[arg_name] = value


## Runs a console command and returns the text to show.
func run_command(text: String) -> String:
	var words: PackedStringArray = text.strip_edges().split(" ", false)
	if words.is_empty():
		return ""
	match words[0]:
		"fps":
			_fps_label.visible = not _fps_label.visible
			return "fps: %s" % ("sí" if _fps_label.visible else "no")
		"help":
			return HELP_TEXT
		"unlock":
			return _unlock(words)
		"voxels":
			return _give_voxels(words)
	return "Comando desconocido: %s. %s" % [words[0], HELP_TEXT]


func _unlock(words: PackedStringArray) -> String:
	if words.size() != 2 or not words[1] in ["staff", "glider"]:
		return "Uso: unlock staff|glider"
	Game.set_flag("%s_unlocked" % words[1])
	return "Desbloqueado: %s" % words[1]


func _give_voxels(words: PackedStringArray) -> String:
	if words.size() < 2 or not words[1].is_valid_int():
		return "Uso: voxels N [cristal]"
	Game.bag.add(Types.VoxelKind.GENERIC, words[1].to_int())
	if words.size() > 2 and words[2].is_valid_int():
		Game.bag.add(Types.VoxelKind.CRYSTAL, words[2].to_int())
	return "Bolsa: %d" % Game.bag.total()


func _build_overlay() -> void:
	var layer: CanvasLayer = CanvasLayer.new()
	layer.layer = 100
	add_child(layer)

	_fps_label.name = "FpsLabel"
	_fps_label.set_anchors_and_offsets_preset(
		Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE, 8
	)
	_fps_label.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_fps_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_fps_label.add_theme_constant_override("outline_size", 4)
	layer.add_child(_fps_label)

	var rows: VBoxContainer = VBoxContainer.new()
	rows.add_child(_console_output)
	rows.add_child(_console_input)
	_console_input.keep_editing_on_text_submit = true
	_console_input.text_submitted.connect(_on_command_submitted)
	_console.add_child(rows)
	_console.visible = false
	_console.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_console.grow_vertical = Control.GROW_DIRECTION_BEGIN
	layer.add_child(_console)


func _on_command_submitted(text: String) -> void:
	_console_output.text = run_command(text)
	_console_input.clear()
