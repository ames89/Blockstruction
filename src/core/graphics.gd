class_name Graphics
extends RefCounted
## Applies the graphics quality to the scene that asks for it (T11 adds settings).


static func apply(
	environment: Environment, sun: DirectionalLight3D, viewport: Viewport, low: bool
) -> void:
	environment.fog_depth_end = (
		Cfg.Quality.LOW_FOG_DISTANCE if low else Cfg.Quality.HIGH_FOG_DISTANCE
	)
	environment.ssao_enabled = not low
	sun.shadow_enabled = not low
	viewport.scaling_3d_scale = Cfg.Quality.LOW_SCALE_3D if low else Cfg.Quality.HIGH_SCALE_3D
	viewport.msaa_3d = Viewport.MSAA_DISABLED if low else Viewport.MSAA_2X
