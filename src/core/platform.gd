class_name Platform
extends RefCounted
## Where the game runs. On the web the "mobile" feature is always off: phone
## browsers report "web_android" or "web_ios" instead.

const MOBILE_FEATURES: Array[String] = ["mobile", "web_android", "web_ios"]


static func is_mobile() -> bool:
	return MOBILE_FEATURES.any(func(feature: String) -> bool: return OS.has_feature(feature))


## Radio and talk pages stay until pressed: on a phone browser they were missed.
static func holds_dialogs() -> bool:
	return OS.has_feature("web_android") or Debug.has_arg("hold-dialogs")


static func default_quality() -> String:
	return "low" if is_mobile() else "high"


## Screen pixels per dp. Browsers do not know the real dpi, only their own scale.
static func pixels_per_dp() -> float:
	if OS.has_feature("web"):
		return DisplayServer.screen_get_scale()
	return DisplayServer.screen_get_dpi() / Cfg.Touch.ANDROID_BASE_DPI


## Canvas units per Cfg.Touch unit: dp on phones, pixels on a landscape PC.
static func unit_scale(viewport: Viewport) -> float:
	var size: Vector2 = viewport.get_visible_rect().size
	var stretch: float = viewport.get_final_transform().get_scale().x
	var pixels: float = 1.0
	if is_mobile():
		pixels = pixels_per_dp()
	elif size.y > size.x:
		pixels = minf(size.x, size.y) * stretch / Cfg.Touch.PORTRAIT_REFERENCE
	return pixels / stretch
