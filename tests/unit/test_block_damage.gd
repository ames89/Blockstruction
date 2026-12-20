extends GutTest

const STONE_POS: Vector3i = Vector3i(2, 2, 2)
const GRASS_POS: Vector3i = Vector3i(3, 2, 2)
const METAL_POS: Vector3i = Vector3i(4, 2, 2)

var grid: VoxelGrid
var damage: BlockDamage


func before_each() -> void:
	grid = VoxelGrid.new()
	grid.set_block(STONE_POS, Types.BlockId.STONE)
	grid.set_block(GRASS_POS, Types.BlockId.GRASS)
	grid.set_block(METAL_POS, Types.BlockId.RUIN_METAL)
	damage = BlockDamage.new(grid)


func test_stone_takes_three_staff_hits() -> void:
	assert_eq(damage.hit(STONE_POS, BlockDamage.Tool.STAFF, 0.0), BlockDamage.Result.DAMAGED)
	assert_eq(damage.hit(STONE_POS, BlockDamage.Tool.STAFF, 1.0), BlockDamage.Result.DAMAGED)
	assert_eq(damage.hit(STONE_POS, BlockDamage.Tool.STAFF, 2.0), BlockDamage.Result.BROKEN)


func test_grass_breaks_in_one_hit() -> void:
	assert_eq(damage.hit(GRASS_POS, BlockDamage.Tool.STAFF, 0.0), BlockDamage.Result.BROKEN)


func test_unbreakable_and_air_do_nothing() -> void:
	assert_eq(damage.hit(METAL_POS, BlockDamage.Tool.STAFF, 0.0), BlockDamage.Result.NOTHING)
	assert_eq(damage.hit(METAL_POS, BlockDamage.Tool.POUND, 0.0), BlockDamage.Result.NOTHING)
	assert_eq(
		damage.hit(Vector3i(9, 9, 9), BlockDamage.Tool.STAFF, 0.0), BlockDamage.Result.NOTHING
	)


func test_damage_resets_after_ten_seconds() -> void:
	damage.hit(STONE_POS, BlockDamage.Tool.STAFF, 0.0)
	damage.hit(STONE_POS, BlockDamage.Tool.STAFF, 1.0)
	var late: float = 1.0 + Cfg.Blocks.BLOCK_DAMAGE_RESET
	assert_eq(damage.crack_level(STONE_POS, late), 0)
	assert_eq(damage.hit(STONE_POS, BlockDamage.Tool.STAFF, late), BlockDamage.Result.DAMAGED)
	assert_eq(damage.hit(STONE_POS, BlockDamage.Tool.STAFF, late + 1.0), BlockDamage.Result.DAMAGED)


func test_hits_just_inside_the_window_keep_damage() -> void:
	damage.hit(STONE_POS, BlockDamage.Tool.STAFF, 0.0)
	damage.hit(STONE_POS, BlockDamage.Tool.STAFF, 9.0)
	assert_eq(damage.hit(STONE_POS, BlockDamage.Tool.STAFF, 18.0), BlockDamage.Result.BROKEN)


func test_crystal_needs_four_staff_hits_and_five_pound_hits() -> void:
	grid.set_block(Vector3i(5, 2, 2), Types.BlockId.CRYSTAL)
	var p: Vector3i = Vector3i(5, 2, 2)
	for i: int in 3:
		assert_eq(damage.hit(p, BlockDamage.Tool.STAFF, float(i)), BlockDamage.Result.DAMAGED)
	assert_eq(damage.hit(p, BlockDamage.Tool.STAFF, 3.0), BlockDamage.Result.BROKEN)
	grid.set_block(p, Types.BlockId.CRYSTAL)
	damage = BlockDamage.new(grid)
	for i: int in 4:
		assert_eq(damage.hit(p, BlockDamage.Tool.POUND, float(i)), BlockDamage.Result.DAMAGED)
	assert_eq(damage.hit(p, BlockDamage.Tool.POUND, 4.0), BlockDamage.Result.BROKEN)


func test_crack_level_grows_up_to_three() -> void:
	assert_eq(damage.crack_level(STONE_POS, 0.0), 0)
	damage.hit(STONE_POS, BlockDamage.Tool.STAFF, 0.0)
	assert_eq(damage.crack_level(STONE_POS, 0.0), 1)
	damage.hit(STONE_POS, BlockDamage.Tool.STAFF, 0.0)
	assert_eq(damage.crack_level(STONE_POS, 0.0), 2)
