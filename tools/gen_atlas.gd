extends SceneTree
## Generates assets/atlas.png (16x16 tiles, seeded noise).
## Run: godot --headless --script tools/gen_atlas.gd

const T: int = Cfg.Atlas.TILE_SIZE
const TILE_GRASS_TOP: int = 0
const TILE_GRASS_SIDE: int = 1
const TILE_DIRT: int = 2
const TILE_STONE: int = 3
const TILE_WOOD_TOP: int = 4
const TILE_WOOD_SIDE: int = 5
const TILE_LEAVES: int = 6
const TILE_CRYSTAL: int = 7
const TILE_RUIN_METAL: int = 8
const TILE_BASALT: int = 9
const TILE_FRAGILE: int = 10
const TILE_VENT: int = 11
const TILE_GRID_CUBE: int = 12
const TILE_SAND: int = 13

const GRASS_EDGE_MIN: int = 2
const GRASS_EDGE_MAX: int = 5
const DARK: float = 0.7
const LIGHT: float = 1.25
const LEAF_HOLE_CHANCE: float = 0.2
const STONE_SPECK_CHANCE: float = 0.06
const SAND_SPECK_CHANCE: float = 0.08
const RING_WIDTH: float = 2.0
const BARK_STRIPE_CHANCE: float = 0.3
const RIVET_INSET: int = 2
const VENT_SLAT_HEIGHT: int = 3
const GRID_LINE_STEP: int = 8
const GRID_LINE_LIGHT: float = 1.5
const CRYSTAL_FACET: int = 5
const CRACK_STEPS: int = 15
const CRACK_BRANCHES: int = 3
const CRACK_ALPHA: float = 0.85
const FRAGILE_CRACKS: int = 3

var _rng: Rng = Rng.new(Cfg.World.SEED + Cfg.Atlas.SEED_OFFSET)
var _image: Image


func _initialize() -> void:
	var image: Image = build_image()
	var path: String = ProjectSettings.globalize_path(Cfg.Atlas.PATH)
	var error: Error = image.save_png(path)
	if error != OK:
		push_error("Could not save %s (%s)" % [path, error_string(error)])
	quit(0 if error == OK else 1)


func build_image() -> Image:
	_image = Image.create(Cfg.Atlas.COLUMNS * T, Cfg.Atlas.ROWS * T, false, Image.FORMAT_RGBA8)
	_image.fill(Color(0.0, 0.0, 0.0, 0.0))
	_paint_grass_top()
	_paint_grass_side()
	_paint_flat(TILE_DIRT, Cfg.Blocks.BASE_COLOR[Types.BlockId.DIRT])
	_paint_stone(TILE_STONE, Cfg.Blocks.BASE_COLOR[Types.BlockId.STONE])
	_paint_wood_top()
	_paint_wood_side()
	_paint_leaves()
	_paint_crystal()
	_paint_ruin_metal()
	_paint_flat(TILE_BASALT, Cfg.Blocks.BASE_COLOR[Types.BlockId.BASALT])
	_paint_fragile()
	_paint_vent()
	_paint_grid_cube()
	_paint_sand()
	for level: int in Cfg.Atlas.CRACK_LEVELS:
		_paint_cracks(Cfg.Atlas.CRACK_FIRST_TILE + level, level + 1)
	return _image


func _tile_origin(tile: int) -> Vector2i:
	return Vector2i((tile % Cfg.Atlas.COLUMNS) * T, (tile / Cfg.Atlas.COLUMNS) * T)


func _put(tile: int, x: int, y: int, color: Color) -> void:
	var origin: Vector2i = _tile_origin(tile)
	_image.set_pixel(origin.x + x, origin.y + y, color)


func _read(tile: int, x: int, y: int) -> Color:
	var origin: Vector2i = _tile_origin(tile)
	return _image.get_pixel(origin.x + x, origin.y + y)


## Base color with +-NOISE_AMOUNT brightness noise, one random value per pixel.
func _noisy(base: Color) -> Color:
	var factor: float = 1.0 + _rng.range_float(-Cfg.Atlas.NOISE_AMOUNT, Cfg.Atlas.NOISE_AMOUNT)
	return _scaled(base, factor)


func _scaled(color: Color, factor: float) -> Color:
	return Color(
		clampf(color.r * factor, 0.0, 1.0),
		clampf(color.g * factor, 0.0, 1.0),
		clampf(color.b * factor, 0.0, 1.0),
		color.a
	)


func _paint_flat(tile: int, base: Color) -> void:
	for y: int in T:
		for x: int in T:
			_put(tile, x, y, _noisy(base))


func _paint_grass_top() -> void:
	_paint_flat(TILE_GRASS_TOP, Cfg.Blocks.BASE_COLOR[Types.BlockId.GRASS])


func _paint_grass_side() -> void:
	var dirt: Color = Cfg.Blocks.BASE_COLOR[Types.BlockId.DIRT]
	var grass: Color = Cfg.Blocks.BASE_COLOR[Types.BlockId.GRASS]
	for x: int in T:
		var edge: int = _rng.range_int(GRASS_EDGE_MIN, GRASS_EDGE_MAX)
		for y: int in T:
			_put(TILE_GRASS_SIDE, x, y, _noisy(grass if y < edge else dirt))


func _paint_stone(tile: int, base: Color) -> void:
	for y: int in T:
		for x: int in T:
			var color: Color = _noisy(base)
			if _rng.next_float() < STONE_SPECK_CHANCE:
				color = _scaled(color, DARK)
			_put(tile, x, y, color)


func _paint_wood_top() -> void:
	var base: Color = Cfg.Blocks.BASE_COLOR[Types.BlockId.WOOD]
	var center: float = (T - 1) * 0.5
	for y: int in T:
		for x: int in T:
			var distance: float = Vector2(x - center, y - center).length()
			var ring: int = int(distance / RING_WIDTH)
			_put(TILE_WOOD_TOP, x, y, _noisy(_scaled(base, DARK if ring % 2 == 1 else 1.0)))


func _paint_wood_side() -> void:
	var base: Color = Cfg.Blocks.BASE_COLOR[Types.BlockId.WOOD]
	for x: int in T:
		var stripe: bool = _rng.next_float() < BARK_STRIPE_CHANCE
		for y: int in T:
			_put(TILE_WOOD_SIDE, x, y, _noisy(_scaled(base, DARK if stripe else 1.0)))


func _paint_leaves() -> void:
	var base: Color = Cfg.Blocks.BASE_COLOR[Types.BlockId.LEAVES]
	for y: int in T:
		for x: int in T:
			var color: Color = _noisy(base)
			if _rng.next_float() < LEAF_HOLE_CHANCE:
				color = _scaled(color, DARK)
			_put(TILE_LEAVES, x, y, color)


func _paint_crystal() -> void:
	var base: Color = Cfg.Blocks.BASE_COLOR[Types.BlockId.CRYSTAL]
	for y: int in T:
		for x: int in T:
			var facet: int = ((x + y) / CRYSTAL_FACET + (x - y + T) / CRYSTAL_FACET) % 3
			var factor: float = [1.0, LIGHT, DARK][facet]
			_put(TILE_CRYSTAL, x, y, _noisy(_scaled(base, factor)))


func _paint_ruin_metal() -> void:
	var base: Color = Cfg.Blocks.BASE_COLOR[Types.BlockId.RUIN_METAL]
	for y: int in T:
		for x: int in T:
			var border: bool = x == 0 or y == 0 or x == T - 1 or y == T - 1
			_put(TILE_RUIN_METAL, x, y, _noisy(_scaled(base, DARK if border else 1.0)))
	for corner_x: int in [RIVET_INSET, T - 1 - RIVET_INSET]:
		for corner_y: int in [RIVET_INSET, T - 1 - RIVET_INSET]:
			_put(TILE_RUIN_METAL, corner_x, corner_y, _scaled(base, LIGHT))
			_put(TILE_RUIN_METAL, corner_x, corner_y + 1, _scaled(base, DARK))


func _paint_fragile() -> void:
	_paint_stone(TILE_FRAGILE, Cfg.Blocks.BASE_COLOR[Types.BlockId.FRAGILE])
	for _crack: int in FRAGILE_CRACKS:
		var x: int = _rng.range_int(0, T - 1)
		var y: int = _rng.range_int(0, T - 1)
		for _step: int in CRACK_STEPS:
			_put(TILE_FRAGILE, x, y, _scaled(_read(TILE_FRAGILE, x, y), DARK * DARK))
			x = clampi(x + _rng.range_int(-1, 1), 0, T - 1)
			y = clampi(y + 1 if _rng.next_float() < 0.7 else y, 0, T - 1)


func _paint_vent() -> void:
	var base: Color = Cfg.Blocks.BASE_COLOR[Types.BlockId.VENT]
	for y: int in T:
		var slat: int = y % VENT_SLAT_HEIGHT
		var factor: float = [LIGHT, 1.0, DARK][slat]
		for x: int in T:
			_put(TILE_VENT, x, y, _noisy(_scaled(base, factor)))


func _paint_grid_cube() -> void:
	var base: Color = Cfg.Blocks.BASE_COLOR[Types.BlockId.GRID_CUBE]
	for y: int in T:
		for x: int in T:
			var line: bool = x % GRID_LINE_STEP == 0 or y % GRID_LINE_STEP == 0
			_put(TILE_GRID_CUBE, x, y, _noisy(_scaled(base, GRID_LINE_LIGHT if line else 1.0)))


func _paint_sand() -> void:
	var base: Color = Cfg.Blocks.BASE_COLOR[Types.BlockId.SAND]
	for y: int in T:
		for x: int in T:
			var color: Color = _noisy(base)
			if _rng.next_float() < SAND_SPECK_CHANCE:
				color = _scaled(color, DARK)
			_put(TILE_SAND, x, y, color)


## Cracks overlay: transparent with dark pixels. Every level draws a longer
## prefix of the same walks, so each level contains the one before.
func _paint_cracks(tile: int, level: int) -> void:
	var crack_rng: Rng = Rng.new(Cfg.World.SEED + Cfg.Atlas.SEED_OFFSET + 1)
	var steps: int = CRACK_STEPS * level / Cfg.Atlas.CRACK_LEVELS
	for _branch: int in CRACK_BRANCHES:
		var x: int = crack_rng.range_int(0, T - 1)
		var y: int = crack_rng.range_int(0, T - 1)
		for step: int in CRACK_STEPS:
			if step < steps:
				_put(tile, x, y, Color(0.0, 0.0, 0.0, CRACK_ALPHA))
			x = clampi(x + crack_rng.range_int(-1, 1), 0, T - 1)
			y = clampi(y + crack_rng.range_int(-1, 1), 0, T - 1)
