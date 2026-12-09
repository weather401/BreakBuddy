extends RefCounted
## Bakes the slow cloud layer of one window into a single small texture.
##
## Clouds drift below one pixel per second, so the layer is rebuilt only when a cloud has
## moved by a quarter pixel and is otherwise drawn with one call.

const Weather := preload("res://scripts/window_weather.gd").Condition
const STEPS_PER_PIXEL := 4.0
const FLASH_INTERVAL := 13.8
const FIRST_FLASH_SECONDS := 2.0

var rebuilds := 0
var _image: Image
var _texture: ImageTexture
var _stamp := PackedInt32Array()
var _mask: Image


static func animates(condition: int) -> bool:
	return condition in [Weather.PARTLY_CLOUDY, Weather.CLOUDY, Weather.THUNDER]


static func flashing(condition: int, seconds: float) -> bool:
	return condition == Weather.THUNDER and flash_index(seconds) >= 0 and (
		fposmod(seconds - FIRST_FLASH_SECONDS, FLASH_INTERVAL) < 0.19)


static func flash_index(seconds: float) -> int:
	return floori((seconds - FIRST_FLASH_SECONDS) / FLASH_INTERVAL)


func paint(canvas: CanvasItem, frame: Rect2i, mask: Image, condition: int, seconds: float) -> void:
	if refresh(frame, mask, condition, seconds):
		canvas.draw_texture(_texture, Vector2(frame.position))


## Brings the baked texture up to date. Returns false when there is nothing to draw.
## The mask is compared by identity: callers must keep passing the same cached Image, and
## pass a new one whenever the glass changes. Regenerating it every frame defeats the cache.
func refresh(frame: Rect2i, mask: Image, condition: int, seconds: float) -> bool:
	if not animates(condition) or mask == null:
		return false
	var flash := flashing(condition, seconds)
	var centers := _centers(frame, condition, seconds)
	var stamp := PackedInt32Array([condition, 1 if flash else 0, frame.size.x, frame.size.y])
	for center in centers:
		stamp.append(floori(center * STEPS_PER_PIXEL))
	if _texture == null or mask != _mask or stamp != _stamp:
		_rebuild(frame, mask, condition, flash, centers)
		_mask = mask
		_stamp = stamp
	return true


func _rebuild(frame: Rect2i, mask: Image, condition: int, flash: bool, centers: PackedFloat32Array) -> void:
	rebuilds += 1
	if _image == null or _image.get_size() != frame.size:
		_image = Image.create_empty(frame.size.x, frame.size.y, false, Image.FORMAT_RGBA8)
		_texture = null
	var color := Color("#d1d7e2") if condition == Weather.PARTLY_CLOUDY else Color("#8d9caf")
	if flash:
		color = Color("#e4edff")
	var strength := 0.45 if flash else 0.31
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
