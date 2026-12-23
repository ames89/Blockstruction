class_name Platform
extends RefCounted
## Where the game runs. On the web the "mobile" feature is always off: phone
## browsers report "web_android" or "web_ios" instead.

const MOBILE_FEATURES: Array[String] = ["mobile", "web_android", "web_ios"]


static func is_mobile() -> bool:
	return MOBILE_FEATURES.any(func(feature: String) -> bool: return OS.has_feature(feature))


static func default_quality() -> String:
	return "low" if is_mobile() else "high"


## Screen pixels per dp. Browsers do not know the real dpi, only their own scale.
static func pixels_per_dp() -> float:
	if OS.has_feature("web"):
		return DisplayServer.screen_get_scale()
	return DisplayServer.screen_get_dpi() / Cfg.Touch.ANDROID_BASE_DPI
