extends RefCounted

const ScreenMap := preload("res://scripts/screen_projection.gd")
const UV_BOUNDS := Rect2(0, 0, 1, 1)


static func paint(canvas: CanvasItem, corners: PackedVector2Array, content: Rect2,
		program: int, seconds: float, girl_apartment := false) -> void:
	if girl_apartment:
		_paint_girl_game(canvas, corners, content, program, seconds)
		return
	match program:
		0:
			_paint_platformer(canvas, corners, content, seconds)
		1:
			_paint_space(canvas, corners, content, seconds)
		2:
			_paint_forest(canvas, corners, content, seconds)


static func _paint_girl_game(canvas: CanvasItem, corners: PackedVector2Array, content: Rect2,
		program: int, seconds: float) -> void:
	match program:
		0:
			var walk := 1.0 - absf(1.0 - fposmod(seconds * 0.8, 2.0))
			var x := lerpf(0.20, 0.75, walk)
			var y := 0.60 + 0.02 * absf(sin(seconds * 12.0))
			_pixel(canvas, corners, content, Rect2(x - 0.033, y - 0.09, 0.066, 0.045), Color("#ffeea1"))
			_pixel(canvas, corners, content, Rect2(x - 0.022, y - 0.054, 0.044, 0.041), Color("#a25073"))
			_pixel(canvas, corners, content, Rect2(x - 0.028, y - 0.017, 0.056, 0.039), Color("#5563a1"))
		1:
			var y := 0.10 + floorf(fposmod(seconds * 2.7, 7.0)) * 0.075
			var x := 0.46 + floorf(fposmod(seconds * 0.7, 3.0)) * 0.04
			for offset: Vector2 in [Vector2.ZERO, Vector2(0.04, 0), Vector2(0.08, 0), Vector2(0.04, 0.07)]:
				_pixel(canvas, corners, content, Rect2(Vector2(x, y) + offset, Vector2(0.037, 0.066)), Color("#ffc774"))
		2:
			var x := 0.18 + fposmod(seconds * 0.21, 0.59)
			var y := 0.54 + 0.10 * sin(seconds * 2.8)
			_pixel(canvas, corners, content, Rect2(x, y, 0.075, 0.025), Color("#ffe5a8"))
			_pixel(canvas, corners, content, Rect2(x + 0.024, y - 0.044, 0.026, 0.111), Color("#ffe5a8"))
			for spark in 3:
				_pixel(canvas, corners, content,
					Rect2(x - 0.035 * (spark + 1), y + 0.012 * spark, 0.018, 0.025), Color("#f2a5d7"))


static func _paint_platformer(canvas: CanvasItem, corners: PackedVector2Array, content: Rect2,
		seconds: float) -> void:
	var phase := fposmod(seconds * 0.45, 2.0)
	var x := lerpf(0.30, 0.70, 1.0 - absf(1.0 - phase))
	var jump := maxf(0.0, sin(seconds * 3.0)) * 0.18
	var foot := Vector2(x, 0.85 - jump)
	_pixel(canvas, corners, content, Rect2(foot - Vector2(0.026, 0.17), Vector2(0.062, 0.040)), Color("#f7595e"))
	_pixel(canvas, corners, content, Rect2(foot - Vector2(0.020, 0.13), Vector2(0.049, 0.048)), Color("#ffdc99"))
	_pixel(canvas, corners, content, Rect2(foot - Vector2(0.027, 0.082), Vector2(0.055, 0.065)), Color("#544ab5"))
	var stride := 0.010 if int(seconds * 8.0) % 2 == 0 else -0.010
	_pixel(canvas, corners, content, Rect2(foot + Vector2(stride - 0.031, -0.022), Vector2(0.061, 0.022)), Color("#442a58"))


static func _paint_space(canvas: CanvasItem, corners: PackedVector2Array, content: Rect2,
		seconds: float) -> void:
	# The source already contains three shots. Cover that short row and draw the moving volley.
	_pixel(canvas, corners, content, Rect2(0.36, 0.435, 0.23, 0.072), Color("#110d29"))
	for shot in range(3):
		var x := 0.32 + fposmod(seconds * 0.58 + shot * 0.20, 0.65)
		_pixel(canvas, corners, content, Rect2(x, 0.454, 0.070, 0.039), Color("#fba653"))
		_pixel(canvas, corners, content, Rect2(x + 0.033, 0.460, 0.030, 0.019), Color("#fff3c4"))
	var exhaust := 0.025 + 0.045 * absf(sin(seconds * 17.0))
	_pixel(canvas, corners, content, Rect2(0.159 - exhaust, 0.454, exhaust, 0.047), Color("#58caf2aa"))


static func _paint_forest(canvas: CanvasItem, corners: PackedVector2Array, content: Rect2,
		seconds: float) -> void:
	for stream in range(3):
		var ripple := fposmod(seconds * 1.7 + stream * 0.31, 1.0)
		var drop := Vector2(0.829 + stream * 0.021, 0.56 + ripple * 0.17)
		_pixel(canvas, corners, content, Rect2(drop, Vector2(0.021, 0.067)), Color("#b8f7ffe0"))
	var splash := absf(sin(seconds * 5.0)) * 0.07
	_pixel(canvas, corners, content, Rect2(0.867 - splash, 0.815, 0.026 + splash * 2, 0.027), Color("#78e4edbd"))
	for torch in range(2):
		var flame := 0.028 + 0.035 * absf(sin(seconds * 11.0 + torch * 1.5))
		_pixel(canvas, corners, content, Rect2(0.635 + torch * 0.18, 0.224 - flame, 0.025, flame), Color("#ffdd6b"))
	for spark in range(3):
		var angle := seconds * 2.6 + spark * 2.1
		var point := Vector2(0.45, 0.55) + Vector2(cos(angle) * 0.11, sin(angle) * 0.09)
		_pixel(canvas, corners, content, Rect2(point, Vector2(0.024, 0.036)), Color("#e3ff87"))


static func _pixel(canvas: CanvasItem, corners: PackedVector2Array, content: Rect2,
		region: Rect2, color: Color) -> void:
	region = region.intersection(UV_BOUNDS)
	if not region.has_area():
		return
	var start := content.position + region.position * content.size
	var finish := content.position + region.end * content.size
	var points := PackedVector2Array([
		ScreenMap.point(corners, start), ScreenMap.point(corners, Vector2(finish.x, start.y)),
		ScreenMap.point(corners, finish), ScreenMap.point(corners, Vector2(start.x, finish.y)),
	])
	canvas.draw_colored_polygon(points, color)
