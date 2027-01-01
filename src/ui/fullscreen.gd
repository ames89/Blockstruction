class_name FullscreenToggle
extends RefCounted
## Browser full screen, shared by the first menu and the pause.


## Only in a browser tab: the installed app is already full screen.
## A tab made full screen by the button keeps it, to get back out.
static func available() -> bool:
	if not OS.has_feature("web"):
		return false
	var query: String = (
		"!document.fullscreenElement"
		+ " && matchMedia('(display-mode: fullscreen), (display-mode: standalone)').matches"
	)
	# eval() gives a JavaScript boolean back as an int, which can't be compared with a bool.
	var hidden: int = JavaScriptBridge.eval(query)
	return hidden == 0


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
