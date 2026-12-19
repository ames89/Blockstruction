extends Node3D
## Entry scene: sky, sun, test floor and camera.

const TEST_SCENE_PATH: String = "res://tests/scenes/%s.tscn"

@onready var _world_environment: WorldEnvironment = $WorldEnvironment
@onready var _sun: DirectionalLight3D = $Sun


func _ready() -> void:
	if _open_requested_scene():
		return
	var default_quality: String = "low" if OS.has_feature("mobile") else "high"
	_apply_quality(Debug.get_arg("quality", default_quality) == "low")


func _apply_quality(low: bool) -> void:
	var environment: Environment = _world_environment.environment
	environment.fog_depth_end = (
		Cfg.Quality.LOW_FOG_DISTANCE if low else Cfg.Quality.HIGH_FOG_DISTANCE
	)
	environment.ssao_enabled = not low
	_sun.shadow_enabled = not low
	var viewport: Viewport = get_viewport()
	viewport.scaling_3d_scale = Cfg.Quality.LOW_SCALE_3D if low else Cfg.Quality.HIGH_SCALE_3D
	viewport.msaa_3d = Viewport.MSAA_DISABLED if low else Viewport.MSAA_2X


## `--scene=name` jumps to a test scene.
func _open_requested_scene() -> bool:
	var scene_name: String = Debug.get_arg("scene")
	if scene_name.is_empty():
		return false
	var path: String = TEST_SCENE_PATH % scene_name
	if not ResourceLoader.exists(path):
		push_warning("No existe la escena %s" % path)
		return false
	get_tree().change_scene_to_file.call_deferred(path)
	return true
