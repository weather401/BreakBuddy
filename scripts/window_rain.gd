extends RefCounted

const Weather := preload("res://scripts/window_weather.gd").Condition

# Each layer uses a different speed, streak length, and density.
const LAYERS := [
	Vector4(84, 28, 3.3, 0.60),
	Vector4(43, 42, 5.6, 0.82),
	Vector4(13, 61, 8.1, 1.12),
]
const COLORS := [Color("#c4d8ec65"), Color("#d2e3f68a"), Color("#e4edffc0")]
const WIND := Vector2(-0.30, 1.0)
const PADDING := 18.0

enum Level { LIGHT, MODERATE, HEAVY }
## Every level reuses the same layered streaks. HEAVY is the original look; lighter rain thins the
## streaks and slows, shortens and fades them. "haze" scales the sky tint and mist behind the glass.
const LEVELS := [
	{"density": 0.30, "speed": 0.78, "length": 0.70, "opacity": 0.70, "beads": 0.45, "haze": 0.45},
	{"density": 0.72, "speed": 0.90, "length": 0.93, "opacity": 1.00, "beads": 0.85, "haze": 0.75},
	{"density": 1.00, "speed": 1.00, "length": 1.00, "opacity": 1.00, "beads": 1.00, "haze": 1.00},
]


## Sleet and thunderstorms share the heavy streaks and adjust them through their own flags.
static func level_of(condition: int) -> Level:
	if condition == Weather.LIGHT_RAIN:
		return Level.LIGHT
	return Level.MODERATE if condition == Weather.MODERATE_RAIN else Level.HEAVY


static func haze(condition: int) -> float:
	var profile: Dictionary = LEVELS[level_of(condition)]
	return profile.haze


static func paint(canvas: CanvasItem, frame: Rect2i, mask: Image, seconds: float,
		storm: bool, sleet: bool, level := Level.HEAVY) -> void:
	if mask == null:
		return
	var offset := Vector2(frame.position)
	var scale_factor := clampf(sqrt(frame.size.x * frame.size.y / 3796.0), 0.45, 1.25)
	var profile: Dictionary = LEVELS[level]
	for layer in LAYERS.size():
		var model: Vector4 = LAYERS[layer]
		var streaks := points(frame.size, mask, seconds, layer, scale_factor, storm, sleet, offset, level)
		var color: Color = COLORS[layer]
		color.a *= profile.opacity
		if not streaks[0].is_empty():
			canvas.draw_multiline(streaks[0], Color(color, color.a * 0.40),
				model.w * scale_factor, true)
		if not streaks[1].is_empty():
			canvas.draw_multiline(streaks[1], color, model.w * scale_factor, true)
	if not sleet:
		_glass_beads(canvas, frame, mask, seconds, scale_factor, profile.beads, profile.opacity)


static func points(size: Vector2i, mask: Image, seconds: float, layer: int, scale_factor: float,
		storm: bool, sleet: bool, offset := Vector2.ZERO, level := Level.HEAVY) -> Array[PackedVector2Array]:
	var model: Vector4 = LAYERS[layer]
	var profile: Dictionary = LEVELS[level]
	var area := clampf(size.x * size.y / 3796.0, 0.16, 1.4)
	var density: float = (1.38 if storm else (0.34 if sleet else 1.0)) * profile.density
	var count := maxi(3, roundi(model.x * area * density))
	var span := Vector2(size) + Vector2.ONE * PADDING * 2.0
	var direction := WIND + Vector2(-0.09, 0.0) if storm else WIND
	var tails := PackedVector2Array()
	var tips := PackedVector2Array()
	for index in count:
		var seed := index + layer * 101
		var rand_speed := 0.77 + _noise(seed, 6) * 0.51
		var speed: float = model.y * scale_factor * rand_speed * (1.19 if storm else 1.0) * profile.speed
		var motion := seconds * speed
		var head := Vector2(
			fposmod(_noise(seed, 13) * span.x + direction.x * motion, span.x),
			fposmod(_noise(seed, 27) * span.y + motion, span.y)
		) - Vector2.ONE * PADDING
		var length: float = model.z * scale_factor * (0.71 + _noise(seed, 43) * 0.71) * profile.length
		var tail := head - direction * length
		var middle := tail.lerp(head, 0.50)
		_append_clipped(tails, mask, tail, middle, offset)
		_append_clipped(tips, mask, middle, head, offset)
	return [tails, tips]


static func _glass_beads(canvas: CanvasItem, frame: Rect2i, mask: Image, seconds: float, weight: float,
		amount := 1.0, opacity := 1.0) -> void:
	var offset := Vector2(frame.position)
	var heads := PackedVector2Array()
	var glints := PackedVector2Array()
	var trails := PackedVector2Array()
	for index in maxi(2, roundi((5 if frame.size.x >= 50 else 3) * amount)):
		var cycle := 5.8 + index * 0.95
		var time := (seconds + index * 2.09) / cycle
		var seed := index + floori(time) * 17
		var phase := fposmod(time, 1.0)
		var slide := smoothstep(0.32, 0.91, phase)
		var x := (0.12 + _noise(seed, 69) * 0.78) * frame.size.x + sin(slide * TAU) * 0.62
		var y := (0.16 + _noise(seed, 77) * 0.39) * frame.size.y + slide * frame.size.y * 0.31
		var bead := Vector2(x, y)
		var length := weight * lerpf(1.15, 2.45, slide)
		_append_clipped(heads, mask, bead + Vector2(0, -length), bead + Vector2(0, 0.28), offset)
		_append_clipped(glints, mask, bead + Vector2(-0.33, -length * 0.45), bead + Vector2(-0.30, 0.10), offset)
		if slide > 0.06:
			var top := bead - Vector2(0.16, minf(11.0, slide * frame.size.y * 0.30))
			_append_clipped(trails, mask, top, bead - Vector2(0, length), offset)
	if not trails.is_empty():
		canvas.draw_multiline(trails, _faded("#edf4fc3c", opacity), 0.40, true)
	if not heads.is_empty():
		canvas.draw_multiline(heads, _faded("#314d6c94", opacity), 1.23 * weight, true)
	if not glints.is_empty():
		canvas.draw_multiline(glints, _faded("#ecf7ffc0", opacity), 0.64 * weight, true)


static func _faded(hex: String, opacity: float) -> Color:
	var color := Color(hex)
	color.a *= opacity
	return color


static func _append_clipped(lines: PackedVector2Array, mask: Image, start: Vector2, finish: Vector2,
		offset: Vector2) -> void:
	# Sampling at subpixel intervals preserves each short visible run through a mullion or occluder.
	var step_count := maxi(1, ceili(start.distance_to(finish) * 2.5))
	var run := -1
	for index in range(step_count + 1):
		var point := start.lerp(finish, float(index) / step_count)
		var pixel := Vector2i(point.floor())
		var visible := Rect2i(Vector2i.ZERO, mask.get_size()).has_point(pixel) and mask.get_pixelv(pixel).r > 0.5
		if visible:
			if run < 0:
				run = index
		if run >= 0 and (not visible or index == step_count):
			var last := index if visible else index - 1
			if last > run:
				lines.append(offset + start.lerp(finish, float(run) / step_count))
				lines.append(offset + start.lerp(finish, float(last) / step_count))
			run = -1


static func _noise(seed: int, salt: int) -> float:
	return fposmod(sin(seed * 12.9898 + salt * 78.233) * 43758.5453, 1.0)
