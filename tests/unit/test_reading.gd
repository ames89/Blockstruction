extends GutTest


func test_long_texts_stay_longer() -> void:
	assert_eq(Reading.read_time("Hola", 2.5), 2.5)
	assert_almost_eq(Reading.read_time("a".repeat(100), 2.5), 7.0, 0.001)


func test_pages_keep_every_word_and_fit() -> void:
	for line: String in Cap1Texts.BRISA_INTRO + Cap1Texts.BRISA_RETURN:
		var pages: Array[String] = Reading.pages(line)
		assert_eq(" ".join(pages), line)
		for page: String in pages:
			assert_true(page.length() <= Cfg.Story.PAGE_CHARS, page)


func test_a_short_text_is_one_page() -> void:
	assert_eq(Reading.pages("Haces mucho ruido."), ["Haces mucho ruido."] as Array[String])
