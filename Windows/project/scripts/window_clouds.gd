extends RefCounted
## Bakes the slow cloud layer of one window into a single small texture.
##
## Clouds drift below one pixel per second, so the layer is rebuilt only when a cloud has
## moved by a quarter pixel and is otherwise drawn with one call.

const Weather := preload("res://scripts/window_weather.gd").Condition
const STEPS_PER_PIXEL := 4.0
const FLASH_INTERVAL := 13.8
const FIRST_FLASH_SECONDS := 2.0

const FLASH_DURATION := 0.48
const STRIKE_SCALE := 3
var _strike_index := -1
var _strike_mask: Image
var _strike: ImageTexture
var rebuilds := 0
var _image: Image
var _texture: ImageTexture
var _stamp := PackedInt32Array()
var _mask: Image


static func animates(condition: int) -> bool:
	return condition in [Weather.PARTLY_CLOUDY, Weather.CLOUDY, Weather.THUNDER]


static func flashing(condition: int, seconds: float) -> bool:
	return condition == Weather.THUNDER and flash_index(seconds) >= 0 and (
		fposmod(seconds - FIRST_FLASH_SECONDS, FLASH_INTERVAL) < FLASH_DURATION)


static func flash_index(seconds: float) -> int:
	return floori((seconds - FIRST_FLASH_SECONDS) / FLASH_INTERVAL)


static func flash_strength(seconds: float) -> float:
	if not flashing(Weather.THUNDER, seconds):
		return 0.0
	var t := fposmod(seconds - FIRST_FLASH_SECONDS, FLASH_INTERVAL)
	# Fast onset and a longer, dim ionized trail. No repeated strobe.
	return smoothstep(0.0, 0.045, t) * (1.0 - smoothstep(0.055, FLASH_DURATION, t)) * exp(-4.4 * t)


func paint(canvas: CanvasItem, frame: Rect2i, mask: Image, condition: int, seconds: float,
		opacity := 1.0, cloud_opacity := 1.0) -> void:
	if not refresh(frame, mask, condition, seconds):
		return
	var origin := Vector2(frame.position)
	canvas.draw_texture(_texture, origin, Color(Color.WHITE, opacity * cloud_opacity))
	if flashing(condition, seconds):
		var index := flash_index(seconds)
		if index != _strike_index or mask != _strike_mask:
			_strike = ImageTexture.create_from_image(_lightning(mask, index))
			_strike_index = index
			_strike_mask = mask
		canvas.draw_texture_rect(_strike, Rect2(frame), false, Color(Color.WHITE, opacity * flash_strength(seconds)))


static func _lightning(mask: Image, index: int) -> Image:
	# Scale by height so the panorama cannot stretch the bolt horizontally.
	var size := mask.get_size() * STRIKE_SCALE
	var image := Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1777 + index
	var anchor: float = [0.295, 0.72, 0.455, 0.83, 0.36][index % 5]
	var h := float(size.y)
	var start := Vector2(anchor * size.x, h * 0.09)
	var direction := -1.0 if index % 2 == 0 else 1.0
	var path := PackedVector2Array([start])
	for i in 8:
		var dx := direction * (rng.randf_range(0.068, 0.112) if i % 2 == 0 else -rng.randf_range(0.03, 0.061))
		path.append(path[-1] + Vector2(dx, rng.randf_range(0.048, 0.082)) * h)
	var branch := PackedVector2Array([path[3], path[3] + Vector2(-direction * 0.091, 0.045) * h,
		path[3] + Vector2(-direction * 0.078, 0.098) * h, path[3] + Vector2(-direction * 0.17, 0.17) * h])
	for y in range(ceili(h * 0.78)):
		for x in range(maxi(0, floori(start.x - h * 0.55)), mini(size.x, ceili(start.x + h * 0.55))):
			if mask.get_pixel(x / STRIKE_SCALE, y / STRIKE_SCALE).r < 0.5:
				continue
			var point := Vector2(x + 0.5, y + 0.5)
			var glow := 0.29 * exp(-point.distance_squared_to(path[1]) / (h * h * 0.042))
			var core := 0.0
			if absf(point.x - start.x) < h * 0.4 and y < path[-1].y:
				core = maxf(_stroke(point, path, 1.0), _stroke(point, branch, 0.74))
			var alpha := maxf(glow, core)
			if alpha > 0.004:
				image.set_pixel(x, y, Color(Color("#a5b8ff").lerp(Color.WHITE, core), alpha))
	return image


static func _stroke(point: Vector2, path: PackedVector2Array, strength: float) -> float:
	if point.y < path[0].y - STRIKE_SCALE or point.y >= path[-1].y:
		return 0.0
	var distance := INF
	for i in range(1, path.size()):
		if point.y < path[i - 1].y - 3 * STRIKE_SCALE or point.y > path[i].y + 3 * STRIKE_SCALE:
			continue
		var closest := Geometry2D.get_closest_point_to_segment(point, path[i - 1], path[i])
		distance = minf(distance, point.distance_squared_to(closest))
	var fade := 1.0 - smoothstep(path[-3].y, path[-1].y, point.y)
	return strength * fade * (0.79 * exp(-distance * 0.58) + 0.21 * exp(-distance * 0.044))


## Brings the baked texture up to date. Returns false when there is nothing to draw.
## The mask is compared by identity: callers must keep passing the same cached Image, and
## pass a new one whenever the glass changes. Regenerating it every frame defeats the cache.
func refresh(frame: Rect2i, mask: Image, condition: int, seconds: float) -> bool:
	if not animates(condition) or mask == null:
		return false
	var centers := _centers(frame, condition, seconds)
	var stamp := PackedInt32Array([condition, frame.size.x, frame.size.y])
	for center in centers:
		stamp.append(floori(center * STEPS_PER_PIXEL))
	if _texture == null or mask != _mask or stamp != _stamp:
		_rebuild(frame, mask, condition, centers)
		_mask = mask
		_stamp = stamp
	return true


func _rebuild(frame: Rect2i, mask: Image, condition: int, centers: PackedFloat32Array) -> void:
	rebuilds += 1
	if _image == null or _image.get_size() != frame.size:
		_image = Image.create_empty(frame.size.x, frame.size.y, false, Image.FORMAT_RGBA8)
		_texture = null
	var color := Color("#d1d7e2") if condition == Weather.PARTLY_CLOUDY else Color("#8d9caf")
	var strength := 0.31
	var width := frame.size.x
	var span := float(width)
	var limit := roundi(frame.size.y * 0.50)
	# Work on flat buffers: per-pixel Image calls dominate the cost of a rebuild.
	var visible := mask.get_data()
	var coverage := PackedFloat32Array()
	coverage.resize(width * frame.size.y)
	for i in centers.size():
		var center_x := centers[i]
		var center_y := frame.size.y * (0.22 + 0.08 * i)
		var radius_x := span * (0.21 + 0.013 * i)
		var radius_y := maxf(2.5, frame.size.y * (0.065 + 0.01 * i))
		for y in range(maxi(0, floori(center_y - radius_y)), mini(limit, ceili(center_y + radius_y))):
			for x in range(maxi(0, floori(center_x - radius_x)), mini(frame.size.x, ceili(center_x + radius_x))):
				var taper := Vector2((x - center_x) / radius_x, (y - center_y) / radius_y)
				var contour := taper.length_squared() + sin(x * 0.37 + i) * 0.14
				var index := y * width + x
				if contour >= 0.95 or visible[index] <= 127:
					continue
				var density := (1.0 - smoothstep(0.27, 0.97, contour)) * strength
				# Overlapping puffs blend the same way as consecutive translucent draws.
				var below := coverage[index]
				coverage[index] = below + density * (1.0 - below)
	var pixels := PackedByteArray()
	pixels.resize(coverage.size() * 4)
	var red := roundi(color.r * 255.0)
	var green := roundi(color.g * 255.0)
	var blue := roundi(color.b * 255.0)
	# Clouds never reach below `limit`, so the lower rows stay transparent.
	for index in mini(coverage.size(), limit * width):
		var alpha := coverage[index]
		if alpha > 0.0:
			var offset := index * 4
			pixels[offset] = red
			pixels[offset + 1] = green
			pixels[offset + 2] = blue
			pixels[offset + 3] = roundi(alpha * 255.0)
	_image.set_data(frame.size.x, frame.size.y, false, Image.FORMAT_RGBA8, pixels)
	if _texture == null:
		_texture = ImageTexture.create_from_image(_image)
	else:
		_texture.update(_image)


static func _centers(frame: Rect2i, condition: int, seconds: float) -> PackedFloat32Array:
	var span := float(frame.size.x)
	var result := PackedFloat32Array()
	for i in (2 if condition == Weather.PARTLY_CLOUDY else 3):
		result.append(fposmod(span * (0.18 + 0.38 * i) + seconds * (0.63 + i * 0.11), span + 18.0) - 8.0)
	return result
