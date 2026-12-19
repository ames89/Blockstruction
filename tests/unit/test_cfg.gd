extends GutTest


func test_block_tables_cover_every_block() -> void:
	var count: int = Types.BlockId.size()
	assert_eq(Cfg.Blocks.SOLID.size(), count)
	assert_eq(Cfg.Blocks.STAFF_HITS.size(), count)
	assert_eq(Cfg.Blocks.POUND_HITS.size(), count)
	assert_eq(Cfg.Blocks.DROP_KIND.size(), count)
	assert_eq(Cfg.Blocks.DROP_MIN.size(), count)
	assert_eq(Cfg.Blocks.DROP_MAX.size(), count)
	assert_eq(Cfg.Blocks.BASE_COLOR.size(), count)
