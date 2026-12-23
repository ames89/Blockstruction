extends Control
## The ear: a half circle and three bars. Drawn, because the default font has no
## such symbols and a browser has no system fonts to borrow them from.

const BARS: Array[float] = [Cfg.NoiseLevel.BAR_1, Cfg.NoiseLevel.BAR_2, Cfg.NoiseLevel.BAR_3]


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var side: float = Cfg.Hud.NOISE_BAR_SIZE
	var color: Color = Cfg.Hud.NORMAL_COLOR
	var ear: Vector2 = Vector2(side, side) * 0.5
	draw_arc(ear, side * 0.5, PI * 0.5, PI * 1.5, 12, color, Cfg.Hud.NOISE_LINE_WIDTH, true)
	for i: int in BARS.size():
		var x: float = side + float(i) * (side + Cfg.Hud.NOISE_BAR_GAP)
		var bar: Rect2 = Rect2(x, 0.0, side, side)
		if Game.noise.value > BARS[i]:
			draw_rect(bar, color)
		else:
			draw_rect(bar, color, false, Cfg.Hud.NOISE_LINE_WIDTH)
