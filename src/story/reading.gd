class_name Reading
extends RefCounted
## How long a text stays on screen and how a long one is split in pages (pure).


## Seconds to read the text: a minimum per letter, never under `minimum`.
static func read_time(text: String, minimum: float) -> float:
	return maxf(minimum, text.length() * Cfg.Story.READ_TIME_PER_CHAR)


## Pages of at most PAGE_CHARS, cut after a sentence when there is one, else between words.
static func pages(text: String) -> Array[String]:
	var result: Array[String] = []
	var rest: String = text
	while rest.length() > Cfg.Story.PAGE_CHARS:
		var cut: int = _cut(rest)
		result.append(rest.left(cut).strip_edges())
		rest = rest.substr(cut).strip_edges()
	result.append(rest)
	return result


static func _cut(text: String) -> int:
	var head: String = text.left(Cfg.Story.PAGE_CHARS + 1)
	var sentence: int = -1
	for mark: String in [". ", "? ", "! ", "… ", ": "]:
		sentence = maxi(sentence, head.rfind(mark))
	if sentence >= 0:
		return sentence + 1
	var space: int = head.rfind(" ")
	return space if space > 0 else Cfg.Story.PAGE_CHARS
