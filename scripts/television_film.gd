extends RefCounted

const FRAME_SIZE := Vector2i(160, 90)
const PROGRAMS := [preload("res://art/apartment/television_railway.png"),
	preload("res://art/apartment/television_coast.png"), preload("res://art/apartment/television_city.png")]
const GIRL_PROGRAMS := [preload("res://art/resident/girl/television_blossoms.png"),
	preload("res://art/resident/girl/television_aquarium.png"),
	preload("res://art/resident/girl/television_cottage.png")]
const RAIL := 69
var elapsed := 0.0
var _program := 0
var _girl_apartment := false
var _background: Image
var _working_frame: Image
var _texture: ImageTexture


func texture() -> ImageTexture:
	if _texture == null:
		_texture = ImageTexture.create_from_image(_animation_frame())
	return _texture


func advance(delta: float) -> void:
	elapsed += delta
	if _texture != null:
		_texture.update(_animation_frame())


func set_program(index: int, girl_apartment := false) -> void:
	if _program == index and _girl_apartment == girl_apartment:
		return
	_program = index
	_girl_apartment = girl_apartment
	elapsed = 0.0
	_background = null
	if _texture != null:
		_texture.update(_animation_frame())


func release_frames() -> void:
	_background = null
	_working_frame = null
	_texture = null


func _animation_frame() -> Image:
	_load_background()
	if _working_frame == null:
		_working_frame = Image.create_empty(FRAME_SIZE.x, FRAME_SIZE.y, false, Image.FORMAT_RGBA8)
	_working_frame.blit_rect(_background, Rect2i(Vector2i.ZERO, FRAME_SIZE), Vector2i.ZERO)
	return _paint_frame(_working_frame, elapsed)


func frame(seconds: float) -> Image:
	_load_background()
	return _paint_frame(_background.duplicate(), seconds)


func _load_background() -> void:
	if _background == null:
		var artwork: Texture2D = GIRL_PROGRAMS[_program] if _girl_apartment else PROGRAMS[_program]
		_background = artwork.get_image()
		if _background == null:
			_background = Image.load_from_file(artwork.resource_path)
		_background.convert(Image.FORMAT_RGBA8)


func _paint_frame(image: Image, seconds: float) -> Image:
	if _girl_apartment:
		_paint_girl_program(image, seconds)
		return image
	if _program == 1:
		for wave in 5:
			var offset := sin(seconds * (1.9 + wave * 0.10) + wave * 1.4)
			var x := 112 + wave * 5 + roundi(offset * 6.0)
			_rect(image, Rect2i(x, 49 + wave * 7, 4 + wave, 1), Color("#96f2dc"))
		return image
	if _program == 2:
		var position := 89 + floori(fposmod(seconds * 10.0, 71))
		_rect(image, Rect2i(position, 78 + (position - 89) / 13, 2, 1), Color("#fdac7d"))
		return image
	for cloud in 3:
		var x := roundi(fposmod(seconds * (1.4 + cloud * 0.3) + cloud * 54.0, 197.0)) - 22
		var y := 9 + cloud * 8
		_rect(image, Rect2i(x, y + 2, 19, 2), Color("#ffe7c9"))
		_rect(image, Rect2i(x + 4, y, 10, 3), Color("#ffe7c9"))
	var train := roundi(fposmod(seconds * 14.0, 254.0)) - 73
	for carriage in 3:
		var x := train + carriage * 18
		_rect(image, Rect2i(x + 1, RAIL - 8, 16, 8), Color("#483850"))
		_rect(image, Rect2i(x + 2, RAIL - 9, 14, 7), Color("#bf6458"))
		_rect(image, Rect2i(x + 3, RAIL - 5, 12, 1), Color("#f0b472"))
		for window in 3:
			_rect(image, Rect2i(x + 4 + window * 4, RAIL - 8, 2, 2), Color("#fff0ba"))
		_rect(image, Rect2i(x + 3, RAIL - 1, 3, 2), Color("#3b354b"))
		_rect(image, Rect2i(x + 11, RAIL - 1, 3, 2), Color("#3b354b"))
	var engine := train + 54
	_rect(image, Rect2i(engine, RAIL - 10, 15, 10), Color("#5b3b51"))
	_rect(image, Rect2i(engine + 1, RAIL - 9, 15, 6), Color("#d27564"))
	_rect(image, Rect2i(engine + 9, RAIL - 8, 4, 3), Color("#ffdda4"))
	_rect(image, Rect2i(engine + 14, RAIL - 4, 2, 1), Color("#ffeeaa"))
	_rect(image, Rect2i(engine + 2, RAIL - 1, 3, 2), Color("#3b354b"))
	_rect(image, Rect2i(engine + 10, RAIL - 1, 3, 2), Color("#3b354b"))
	return image


func _paint_girl_program(image: Image, seconds: float) -> void:
	match _program:
		0:
			for petal in 7:
				var y := fposmod(seconds * (8.0 + petal % 3) + 13.0 * petal, 94.0)
				var x := 36.0 + petal * 13.0 + sin(y * 0.12 + petal) * 7.0
				_rect(image, Rect2i(roundi(x), roundi(y), 3, 2), Color("#ffb0ca"))
				_rect(image, Rect2i(roundi(x) + 1, roundi(y) - 1, 2, 1), Color("#ffdeea"))
		1:
			for fish in 4:
				var phase := fposmod(seconds * (0.11 + fish * 0.012) + fish * 0.26, 2.0)
				var x := roundi(lerpf(28.0, 126.0, 1.0 - absf(1.0 - phase)))
				var y := 24 + fish * 11 + roundi(3.0 * sin(seconds * 1.8 + fish))
				var tail := x - 2 if phase < 1.0 else x + 7
				var color := Color("#ffd38b") if fish % 2 == 0 else Color("#fc9ba8")
				_rect(image, Rect2i(x, y, 7, 3), color)
				_rect(image, Rect2i(x + 1, y - 1, 4, 1), color)
				_rect(image, Rect2i(tail, y - 1, 2, 4), color)
		2:
			for fly in 6:
				var x := roundi(39.0 + fly * 13.0 + sin(seconds * 1.2 + fly) * 7.0)
				var y := roundi(72.0 + sin(seconds * 1.7 + fly * 2.0) * 8.0)
				if sin(seconds * 3.0 + fly * 1.8) > -0.25:
					_rect(image, Rect2i(x, y, 2, 2), Color("#f8d77e"))
					_rect(image, Rect2i(x + 1, y, 1, 1), Color("#fff2b5"))


func _rect(image: Image, region: Rect2i, color: Color) -> void:
	var clipped := region.intersection(Rect2i(Vector2i.ZERO, FRAME_SIZE))
	if clipped.has_area():
		image.fill_rect(clipped, color)
