extends Node
## Saves and loads the run in user://save_v1.json. Respects --nosave.

const SAVE_PATH: String = "user://save_v1.json"


func save_game() -> bool:
	if Debug.has_arg("nosave"):
		return false
	var file: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(Game.to_save_data().to_dict()))
	file.close()
	return true


func load_game() -> SaveData:
	if Debug.has_arg("nosave") or not FileAccess.file_exists(SAVE_PATH):
		return null
	var file: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.READ)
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
	return not Debug.has_arg("nosave") and FileAccess.file_exists(SAVE_PATH)


func delete_save() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
