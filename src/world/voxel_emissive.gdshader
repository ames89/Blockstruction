shader_type spatial;
render_mode unshaded;

#include "res://src/world/voxel_cutaway.gdshaderinc"

void fragment() {
	// The shadow pass sees from the sun: shadows stay whole.
	if (!IN_SHADOW_PASS && is_cut(CAMERA_POSITION_WORLD, FRAGCOORD.xy)) {
		discard;
	}
	ALBEDO = texture(atlas, UV).rgb * COLOR.rgb;
}
