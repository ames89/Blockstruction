extends Control
## First screen of the web build: opens chapter 1 or a test scene. Temporary, until
## the title screen (T11).

const SCENES: Dictionary[String, String] = {
	"Level1": "res://levels/cap1/cap1.tscn",
	"Arena": "res://tests/scenes/arena.tscn",
	"Movement": "res://tests/scenes/movement.tscn",
	"Glide": "res://tests/scenes/glide.tscn",
	"Cap1": "res://tests/scenes/cap1_view.tscn",
}

@onready var _rows: VBoxContainer = $Center/Rows
@onready var _loading: Label = $Center/Rows/Loading
@onready var _help: HelpScreen = $HelpScreen
@onready var _fullscreen: Button = $Fullscreen


func _ready() -> void:
	for button_name: String in SCENES:
		var button: Button = _rows.get_node(button_name) as Button
		button.pressed.connect(_open.bind(SCENES[button_name]))
	(_rows.get_node("Level1") as Button).grab_focus()
	(_rows.get_node("Help") as Button).pressed.connect(_help.open)
	# Only in a browser tab: the installed app is already full screen.
	_fullscreen.visible = OS.has_feature("web") and not _is_installed_app()
	_fullscreen.pressed.connect(_toggle_fullscreen)
	# The installed app keeps the old build cached until it is told to reload.
	if OS.has_feature("web"):
		JavaScriptBridge.pwa_update_available.connect(JavaScriptBridge.pwa_update)
		if JavaScriptBridge.pwa_needs_update():
			JavaScriptBridge.pwa_update()


func _is_installed_app() -> bool:
	var query: String = "matchMedia('(display-mode: fullscreen), (display-mode: standalone)').matches"
	return JavaScriptBridge.eval(query) == true


func _toggle_fullscreen() -> void:
	var full: bool = DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
	DisplayServer.window_set_mode(
		DisplayServer.WINDOW_MODE_WINDOWED if full else DisplayServer.WINDOW_MODE_FULLSCREEN
	)


func _open(path: String) -> void:
	for button_name: String in SCENES:
		(_rows.get_node(button_name) as Button).disabled = true
	_loading.text = "Cargando…"
	# Building the terrain blocks the page: draw the message before that.
	await get_tree().process_frame
	await get_tree().process_frame
	get_tree().change_scene_to_file(path)
