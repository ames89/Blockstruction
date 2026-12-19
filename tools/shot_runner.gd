extends SceneTree
## Opens a scene, waits a few frames and saves the viewport. Used by shot.sh.

const WAIT_FRAMES: int = 30
const SCENE_ARG: String = "--shot-scene="
const OUT_ARG: String = "--shot-out="


func _initialize() -> void:
	var scene_path: String = ""
	var out_path: String = ""
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with(SCENE_ARG):
			scene_path = arg.trim_prefix(SCENE_ARG)
		elif arg.begins_with(OUT_ARG):
			out_path = arg.trim_prefix(OUT_ARG)
	_take_shot(scene_path, out_path)


func _take_shot(scene_path: String, out_path: String) -> void:
	var error: Error = change_scene_to_file(scene_path)
	if error == OK:
		for _frame: int in WAIT_FRAMES:
			await process_frame
		await RenderingServer.frame_post_draw
		error = root.get_texture().get_image().save_png(out_path)
	if error != OK:
		push_error("Shot failed: %s (%s)" % [scene_path, error_string(error)])
	quit(0 if error == OK else 1)
