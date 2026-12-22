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
		storm: bool, sleet: bool, level := Level.HEAVY, opacity := 1.0) -> void:
	if mask == null:
		return
	var pixels := mask.get_data()
	var offset := Vector2(frame.position)
	var scale_factor := clampf(sqrt(frame.size.x * frame.size.y / 3796.0), 0.45, 1.25)
	# Panoramic office glazing shows distant rain. Keep streaks behind the people.
	if frame.size.x > frame.size.y * 3:
		scale_factor *= 0.62
	var profile: Dictionary = LEVELS[level]
	for layer in LAYERS.size():
		var model: Vector4 = LAYERS[layer]
		var streaks := _points(frame.size, pixels, seconds, layer, scale_factor, storm, sleet, offset, level)
		var color: Color = COLORS[layer]
		color.a *= profile.opacity * opacity
		if not streaks[0].is_empty():
			canvas.draw_multiline(streaks[0], Color(color, color.a * 0.40),
				model.w * scale_factor, true)
		if not streaks[1].is_empty():
			canvas.draw_multiline(streaks[1], color, model.w * scale_factor, true)
	if not sleet:
		_glass_beads(canvas, frame, pixels, seconds, scale_factor, profile.beads, profile.opacity * opacity)


static func points(size: Vector2i, mask: Image, seconds: float, layer: int, scale_factor: float,
		storm: bool, sleet: bool, offset := Vector2.ZERO, level := Level.HEAVY) -> Array[PackedVector2Array]:
	return _points(size, mask.get_data(), seconds, layer, scale_factor, storm, sleet, offset, level)


# Keep just the latest configuration per layer. Use doubles for the starting
# positions and speeds so long-running rain follows the original trajectories.
class Streaks:
	var key: Array
	var origins_x := PackedFloat64Array()
	var origins_y := PackedFloat64Array()
	var speeds := PackedFloat64Array()
	var lengths := PackedFloat64Array()


static var _layers: Array[Streaks] = [Streaks.new(), Streaks.new(), Streaks.new()]


# A summed-area table of blocked pixels lets an entire streak pass through
# clear glass at once. Keep one mask and fall back to sampling at the edges.
static var _mask_size := Vector2i.ZERO
static var _mask_pixels := PackedByteArray()
static var _blocked := PackedInt32Array()
static var _opening := Rect2i()


static func _prepare_glass(size: Vector2i, pixels: PackedByteArray) -> void:
	if size == _mask_size and pixels == _mask_pixels:
		return
	_mask_size = size
	_mask_pixels = pixels
	var stride := size.x + 1
	_blocked.resize(stride * (size.y + 1))
	_blocked.fill(0)
	var first := size
	var end := Vector2i.ZERO
	for y in size.y:
		var row := 0
		for x in size.x:
			if pixels[y * size.x + x] <= 127:
				row += 1
			else:
				first = first.min(Vector2i(x, y))
				end = end.max(Vector2i(x + 1, y + 1))
			var above := y * stride + x + 1
			_blocked[above + stride] = _blocked[above] + row
	_opening = Rect2i(first, end - first)


static func _points(size: Vector2i, pixels: PackedByteArray, seconds: float, layer: int, scale_factor: float,
		storm: bool, sleet: bool, offset: Vector2, level: Level) -> Array[PackedVector2Array]:
	var span := Vector2(size) + Vector2.ONE * PADDING * 2.0
	var direction := WIND + Vector2(-0.09, 0.0) if storm else WIND
	var data := _layers[layer]
	var key := [size, scale_factor, storm, sleet, level]
	if data.key != key:
		var model: Vector4 = LAYERS[layer]
		var profile: Dictionary = LEVELS[level]
		var area := clampf(size.x * size.y / 3796.0, 0.16, 1.4)
		var density: float = (1.38 if storm else (0.34 if sleet else 1.0)) * profile.density
		var count := maxi(3, roundi(model.x * area * density))
		data = Streaks.new()
		data.key = key
		for index in count:
			var seed := index + layer * 101
			var rand_speed := 0.77 + _noise(seed, 6) * 0.51
			data.speeds.append(model.y * scale_factor * rand_speed * (1.19 if storm else 1.0) * profile.speed)
			data.origins_x.append(_noise(seed, 13) * span.x)
			data.origins_y.append(_noise(seed, 27) * span.y)
			data.lengths.append(model.z * scale_factor * (0.71 + _noise(seed, 43) * 0.71) * profile.length)
		_layers[layer] = data
	var tails := PackedVector2Array()
	var tips := PackedVector2Array()
	_prepare_glass(size, pixels)
	var stride := size.x + 1
	var blocked := _blocked
	var start := _opening.position
	var end := _opening.end
	var speeds := data.speeds
	var lengths := data.lengths
	var origins_x := data.origins_x
	var origins_y := data.origins_y
	for index in speeds.size():
		var motion := seconds * speeds[index]
		var head := Vector2(
			fposmod(origins_x[index] + direction.x * motion, span.x),
			fposmod(origins_y[index] + motion, span.y)
		) - Vector2.ONE * PADDING
		var tail := head - direction * lengths[index]
		# Both wind directions travel downward and left. Reject the padded
		# part of the simulation before sampling the glass at subpixel steps.
		if head.x >= end.x or tail.x < start.x or head.y < start.y or tail.y >= end.y:
			continue
		var middle := tail.lerp(head, 0.50)
		if head.x >= 0 and tail.y >= 0 and tail.x < size.x and head.y < size.y:
			var left := int(head.x)
			var right := int(tail.x) + 1
			var top := int(tail.y) * stride
			var bottom := (int(head.y) + 1) * stride
			var covered := blocked[bottom + right] - blocked[bottom + left] - blocked[top + right] + blocked[top + left]
			if covered * stride == (bottom - top) * (right - left):
				continue
			if covered == 0:
				tails.append(offset + tail)
				tails.append(offset + tail.lerp(middle, 1.0))
				tips.append(offset + middle)
				tips.append(offset + middle.lerp(head, 1.0))
				continue
		_clip_pixels(tails, pixels, size, tail, middle, offset)
		_clip_pixels(tips, pixels, size, middle, head, offset)
	return [tails, tips]


static func _glass_beads(canvas: CanvasItem, frame: Rect2i, pixels: PackedByteArray, seconds: float, weight: float,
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
		_clip_pixels(heads, pixels, frame.size, bead + Vector2(0, -length), bead + Vector2(0, 0.28), offset)
		_clip_pixels(glints, pixels, frame.size, bead + Vector2(-0.33, -length * 0.45), bead + Vector2(-0.30, 0.10), offset)
		if slide > 0.06:
			var top := bead - Vector2(0.16, minf(11.0, slide * frame.size.y * 0.30))
			_clip_pixels(trails, pixels, frame.size, top, bead - Vector2(0, length), offset)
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
	_clip_pixels(lines, mask.get_data(), mask.get_size(), start, finish, offset)


static func _clip_pixels(lines: PackedVector2Array, pixels: PackedByteArray, size: Vector2i,
		start: Vector2, finish: Vector2, offset: Vector2) -> void:
	# Sampling at subpixel intervals preserves each short visible run through a mullion or occluder.
	var step_count := maxi(1, ceili(start.distance_to(finish) * 2.5))
	var bounds := Rect2i(Vector2i.ZERO, size)
	var run := -1
	for index in range(step_count + 1):
		var point := start.lerp(finish, float(index) / step_count)
		var pixel := Vector2i(point.floor())
		var visible := bounds.has_point(pixel) and pixels[pixel.y * size.x + pixel.x] > 127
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
