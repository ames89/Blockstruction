extends SceneTree
## Opens a scene, waits a few frames and saves the viewport. Used by shot.sh.

const WAIT_FRAMES: int = 30
const SCENE_ARG: String = "--shot-scene="
const OUT_ARG: String = "--shot-out="
## Optional "--shot-size=WxH": renders in a viewport of that size, even if it
## does not fit on the screen.
const SIZE_ARG: String = "--shot-size="


func _initialize() -> void:
	var scene_path: String = ""
	var out_path: String = ""
	var size: Vector2i = Vector2i.ZERO
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with(SCENE_ARG):
			scene_path = arg.trim_prefix(SCENE_ARG)
		elif arg.begins_with(OUT_ARG):
			out_path = arg.trim_prefix(OUT_ARG)
		elif arg.begins_with(SIZE_ARG):
			var parts: PackedStringArray = arg.trim_prefix(SIZE_ARG).split("x")
			size = Vector2i(parts[0].to_int(), parts[1].to_int())
	_take_shot(scene_path, out_path, size)


func _take_shot(scene_path: String, out_path: String, size: Vector2i) -> void:
	var target: Viewport = root
	var error: Error = OK
	if size == Vector2i.ZERO:
		error = change_scene_to_file(scene_path)
	else:
		var viewport: SubViewport = SubViewport.new()
		viewport.size = size
		viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		root.add_child.call_deferred(viewport)
		var packed: PackedScene = load(scene_path)
		if packed == null:
			error = ERR_CANT_OPEN
		else:
			viewport.add_child.call_deferred(packed.instantiate())
		target = viewport
	if error == OK:
		for _frame: int in WAIT_FRAMES:
			await process_frame
		await RenderingServer.frame_post_draw
		error = target.get_texture().get_image().save_png(out_path)
	if error != OK:
		push_error("Shot failed: %s (%s)" % [scene_path, error_string(error)])
	quit(0 if error == OK else 1)
