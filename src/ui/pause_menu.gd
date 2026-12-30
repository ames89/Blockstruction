class_name PauseMenu
extends ModalScreen
## Pause: keep playing, read the controls or go full screen. T11 adds the rest. Place it after the
## player, so the press that closes it does not reach the game.

var _resume: Button = Button.new()
var _help_button: Button = Button.new()
var _fullscreen: Button = Button.new()

@onready var _help: HelpScreen = $HelpScreen


func _build() -> void:
	_title.text = "Pausa"
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_rows.add_child(_title)
	_resume.name = "Resume"
	_resume.text = "Seguir"
	_resume.pressed.connect(close)
	_rows.add_child(_resume)
	_help_button.name = "Help"
	_help_button.text = "Cómo jugar"
	_help_button.pressed.connect(_help.open)
	_rows.add_child(_help_button)
	_help.closed.connect(_help_button.grab_focus)
	_fullscreen.name = "Fullscreen"
	_fullscreen.text = "Pantalla completa"
	_fullscreen.visible = FullscreenToggle.available()
	_fullscreen.pressed.connect(FullscreenToggle.toggle)
	_rows.add_child(_fullscreen)


## Polled, not read from events: the touch button presses the action without one.
func _physics_process(_delta: float) -> void:
	if _help.visible or Debug.is_console_open():
		return
	if Input.is_action_just_pressed(InputRouter.PAUSE):
		if visible:
			close()
		elif not get_tree().paused:  # not over another screen
			open()


func _first_focus() -> Control:
	return _resume


func _layout() -> void:
	super._layout()
	_size_button(_resume, Cfg.Menu.BUTTON_WIDTH)
	_size_button(_help_button, Cfg.Menu.BUTTON_WIDTH)
	_size_button(_fullscreen, Cfg.Menu.BUTTON_WIDTH)
