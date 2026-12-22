extends SceneTree
## Draws docs/plan/capitulo-1/mapa-cap1.png: the level from above, 1 px = 1 block,
## north up, with the entities over it. Run it after tools/bake_cap1.gd.
## Run: godot --headless --script tools/map_png.gd

const OUT_PATH: String = "res://docs/plan/capitulo-1/mapa-cap1.png"
const KIND_COLORS: Dictionary[String, Color] = {
	"spawn": Color.WHITE,
	"checkpoint": Color.LIME,
	"voxel": Color.YELLOW,
	"enemy": Color.RED,
	"updraft": Color.CYAN,
	"chapa": Color.MAGENTA,
	"terminal": Color.ORANGE,
	"beacon": Color.ORANGE,
	"brisa": Color.DEEP_SKY_BLUE,
	"overlook": Color.ORANGE,
}


func _initialize() -> void:
	var grid: VoxelGrid = BuildCap1.load_baked()
	var image: Image = Image.create(Cfg.World.SIZE_X, Cfg.World.SIZE_Z, false, Image.FORMAT_RGB8)
	for z: int in Cfg.World.SIZE_Z:
		for x: int in Cfg.World.SIZE_X:
			var top: int = grid.ground_at(x, z) - 1
			var block: int = grid.get_block(Vector3i(x, top, z))
			image.set_pixel(x, z, Cfg.Blocks.BASE_COLOR[block])
	for entity: Dictionary in Cap1Entities.from_grid(grid):
		_draw_entity(image, entity)
	var error: Error = image.save_png(ProjectSettings.globalize_path(OUT_PATH))
	if error != OK:
		push_error("Could not save %s (%s)" % [OUT_PATH, error_string(error)])
	quit(0 if error == OK else 1)


## Voxels are one pixel, the rest a cross. Areas have no marker of their own.
func _draw_entity(image: Image, entity: Dictionary) -> void:
	var kind: String = entity["kind"]
	if not KIND_COLORS.has(kind):
		return
	var at: Vector3 = entity["base"] if kind == "updraft" else entity["pos"]
	var pixel: Vector2i = Vector2i(floori(at.x), floori(at.z))
	var arm: int = 0 if kind == "voxel" else 1
	for i: int in range(-arm, arm + 1):
		image.set_pixel(pixel.x + i, pixel.y, KIND_COLORS[kind])
		image.set_pixel(pixel.x, pixel.y + i, KIND_COLORS[kind])
