extends Node
## Saves and loads the run in user://save_v1.json, at checkpoints and on pause.
## With --nosave or --cp it never touches the file.

const SAVE_PATH: String = "user://save_v1.json"

var path: String = SAVE_PATH  ## tests point this at their own file


func _physics_process(_delta: float) -> void:
	if Input.is_action_just_pressed(InputRouter.PAUSE):
		save_on_pause()


## Saves the current bag. Does nothing before the first checkpoint.
func save_on_pause() -> bool:
	return not Game.current_cp.is_empty() and save_game(true)


func is_disabled() -> bool:
	return Debug.has_arg("nosave") or Debug.has_arg("cp")


func save_game(live_bag: bool = false) -> bool:
	if is_disabled():
		return false
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(Game.to_save_data(live_bag).to_dict()))
	file.close()
	return true


func load_game() -> SaveData:
	if is_disabled() or not FileAccess.file_exists(path):
		return null
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		return null
	var text: String = file.get_as_text()
	file.close()
	var parsed: Variant = JSON.parse_string(text)
	if not (parsed is Dictionary):
		return null
	var dict: Dictionary = parsed
	return SaveData.from_dict(dict)


func has_save() -> bool:
	return not is_disabled() and FileAccess.file_exists(path)


func delete_save() -> void:
	if has_save():
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
