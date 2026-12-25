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


func _ready() -> void:
	for button_name: String in SCENES:
		var button: Button = _rows.get_node(button_name) as Button
		button.pressed.connect(_open.bind(SCENES[button_name]))
	(_rows.get_node("Level1") as Button).grab_focus()
	(_rows.get_node("Help") as Button).pressed.connect(_help.open)


func _open(path: String) -> void:
	for button_name: String in SCENES:
		(_rows.get_node(button_name) as Button).disabled = true
	_loading.text = "Cargando…"
	# Building the terrain blocks the page: draw the message before that.
	await get_tree().process_frame
	await get_tree().process_frame
	get_tree().change_scene_to_file(path)
