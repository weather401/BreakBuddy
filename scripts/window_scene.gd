extends RefCounted

const Rain := preload("res://scripts/window_rain.gd")
const Clouds := preload("res://scripts/window_clouds.gd")
const WindowWeather := preload("res://scripts/window_weather.gd")
const Weather := WindowWeather.Condition
# Inner alpha bounds of the three openings in window_trim.png.
const PANES := [
	Rect2(0.09, 0.13, 0.435, 0.72),
	Rect2(0.575, 0.13, 0.335, 0.29),
	Rect2(0.575, 0.485, 0.335, 0.365),
]


# The curtain trim is composited after the comparison image, so it masks the effect directly.
const OPEN_FRAME := [Rect2(0.08, 0.10, 0.84, 0.80)]


static func glass_tint(condition: int) -> Color:
	match condition:
		Weather.PARTLY_CLOUDY:
			return Color("#bbc9e62b")
		Weather.CLOUDY:
			return Color("#8d99af9e")
		Weather.FOG:
			return Color("#b9c4cb77")
		Weather.LIGHT_RAIN:
			return Color("#61799046")
		Weather.MODERATE_RAIN:
			return Color("#4e65826e")
		Weather.HEAVY_RAIN:
			return Color("#394c67a0")
		Weather.SLEET:
			return Color("#7799aac0")
		Weather.SNOW:
			return Color("#cbdcf48c")
		Weather.THUNDER:
			return Color("#383853c0")
		_:
			return Color.TRANSPARENT


static func visibility(frame: Rect2i, clean: Image, composed: Image, density: int, openings := PANES) -> Image:
	var visible := Image.create_empty(frame.size.x, frame.size.y, false, Image.FORMAT_L8)
	for opening: Rect2 in openings:
		var start := Vector2i((opening.position * Vector2(frame.size)).ceil())
		var finish := Vector2i((opening.end * Vector2(frame.size)).floor())
		for y in range(start.y, finish.y):
			for x in range(start.x, finish.x):
				var point := Vector2i(x, y) * density
				if clean.get_pixelv(point) == composed.get_pixelv(frame.position * density + point):
					visible.set_pixel(x, y, Color.WHITE)
	return visible


static func paint(canvas: CanvasItem, frame: Rect2i, mask: Image, condition: int, seconds: float,
		clouds: Clouds = null, opacity := 1.0, cloud_opacity := 1.0) -> void:
	if opacity <= 0.0 or mask == null or condition == Weather.CLEAR:
		return
	if Clouds.animates(condition):
		if clouds == null:
			clouds = Clouds.new()
		clouds.paint(canvas, frame, mask, condition, seconds, opacity, cloud_opacity)
	if condition < Weather.HEAVY_RAIN:
		return
	if WindowWeather.has_rain(condition):
		Rain.paint(canvas, frame, mask, seconds, condition == Weather.THUNDER, condition == Weather.SLEET,
			Rain.level_of(condition), opacity)
	if condition not in [Weather.SNOW, Weather.SLEET]:
		return
	var scale_factor := float(frame.size.x) / 73.0
	var count := maxi(6, roundi((34 if condition == Weather.SNOW else 28) * scale_factor))
	for i in count:
		var near := i % 3 == 0
		# Hash each flake's home cell so neighbors do not share a row or column.
		var home := Vector2(_flake_noise(i, 13), _flake_noise(i, 27)) * Vector2(frame.size)
		var drift := seconds * (0.8 if near else 0.5) + sin(seconds * 1.2 + i * 2.17) * 1.8
		var fall := seconds * ((8.0 if near else 4.4) * (0.86 + _flake_noise(i, 41) * 0.32))
		var x := fposmod(home.x + drift + _flake_noise(i, 53) * frame.size.x * 0.08, frame.size.x)
		var y := fposmod(home.y + fall, frame.size.y)
		var point := Vector2i(x, y)
		var color := Color(0.89, 0.94, 1.0, (0.94 if near else 0.55) * opacity)
		_dot(canvas, frame, mask, point, color)
		if near:
			_dot(canvas, frame, mask, point + Vector2i.RIGHT, Color(color, 0.42 * opacity))


static func _dot(canvas: CanvasItem, frame: Rect2i, mask: Image, point: Vector2i, color: Color) -> void:
	if Rect2i(Vector2i.ZERO, frame.size).has_point(point) and mask.get_pixelv(point).r > 0.5:
		canvas.draw_rect(Rect2(frame.position + point, Vector2.ONE), color)


static func _flake_noise(seed: int, salt: int) -> float:
	return fposmod(sin(seed * 12.9898 + salt * 78.233) * 43758.5453, 1.0)
