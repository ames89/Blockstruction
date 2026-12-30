class_name FullscreenToggle
extends RefCounted
## Browser full screen, shared by the first menu and the pause.


## Only in a browser tab: the installed app is already full screen.
static func available() -> bool:
	if not OS.has_feature("web"):
		return false
	var query: String = "matchMedia('(display-mode: fullscreen), (display-mode: standalone)').matches"
	return JavaScriptBridge.eval(query) != true


## Browsers only allow it from a button press.
static func toggle() -> void:
	var mode: DisplayServer.WindowMode = DisplayServer.window_get_mode()
	var full: bool = (
		mode == DisplayServer.WINDOW_MODE_FULLSCREEN
		or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN
	)
	DisplayServer.window_set_mode(
		DisplayServer.WINDOW_MODE_WINDOWED if full else DisplayServer.WINDOW_MODE_FULLSCREEN
	)
