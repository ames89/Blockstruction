class_name ChoiceScreen
extends ModalScreen
## A decision between two buttons, with no explanation and no way around it.

signal chosen(index: int)

var title: String = ""  ## set before adding it to the tree
var options: Array[String] = []

var _buttons: Array[Button] = []


func _build() -> void:
	_title.text = title
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_rows.add_child(_title)
	for i: int in options.size():
		var button: Button = Button.new()
		button.name = "Option%d" % i
		button.text = options[i]
		button.pressed.connect(_choose.bind(i))
		_rows.add_child(button)
		_buttons.append(button)


func _choose(index: int) -> void:
	if not visible:
		return
	close()
	chosen.emit(index)


func _first_focus() -> Control:
	return _buttons[0]


func _layout() -> void:
	super._layout()
	for button: Button in _buttons:
		_size_button(button, Cfg.Menu.BUTTON_WIDTH)
