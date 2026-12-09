extends RefCounted
## A short pixel-art display, keyed to the local calendar instead of the scene or app uptime.

const Weather := preload("res://scripts/window_weather.gd")
const START := 20 * 3600
const END := 24 * 3600
const DURATION := 60.0
const MAX_POLL_GAP := 3
const SOUND_TRAVEL_TIME := 0.17
const OFFICE_LANES := [0, 3, 1, 4, 2, 3, 1, 4, 0, 2, 4, 1, 3, 0, 2, 4, 1]
const OFFICE_PAIRS := [0, 3, 5, 8, 10, 13, 15, 16]
const PALETTES := [
	[Color("#ff8fbf"), Color("#c399ff"), Color("#ffe2ad")],
	[Color("#80ecff"), Color("#5c9aff"), Color("#f3e2ff")],
	[Color("#ffbb62"), Color("#f57a86"), Color("#fff0bb")],
	[Color("#d1b5ff"), Color("#ffaff3"), Color("#bbf8fd")],
]

class Shell:
	var launch: float
	var rise: float
	var center: Vector2
	var color: Color
	var accent: Color
	var gold: Color
	var willow: bool
	var office_lane: int
	var office_only := false
	var sparks := PackedVector2Array()
	var phases := PackedFloat32Array()

var _day := ""
var _latest_second := -1
var _slots := PackedInt32Array()
var _elapsed := -1.0
var _shells: Array[Shell] = []
var _pixels: Image
var _texture: ImageTexture


static func weather_allows(condition: int) -> bool:
	return not Weather.has_rain(condition) and condition != Weather.Condition.SNOW


static func slots_for(day: String) -> PackedInt32Array:
	var random := RandomNumberGenerator.new()
	random.seed = (day + "/Desk Days/fireworks").hash()
	if random.randi_range(1, 2) == 1:
		return PackedInt32Array([random.randi_range(START + 300, END - 300)])
	return PackedInt32Array([random.randi_range(START + 300, 21 * 3600 + 30 * 60),
		random.randi_range(22 * 3600 + 25 * 60, END - 300)])


func poll(day: String, second: int, eligible: bool) -> void:
	if day != _day:
		_day = day
		_latest_second = second
		_slots = slots_for(day)
		stop()
		return
	if second <= _latest_second:
		return
	var previous := _latest_second
	_latest_second = second
	if not eligible or second < START or second >= END or second - previous > MAX_POLL_GAP:
		return
	for slot in _slots:
		if previous < slot and second >= slot:
			_start((day + "/" + str(slot)).hash())
			return


func active() -> bool:
	return _elapsed >= 0.0


func stop() -> void:
	_elapsed = -1.0
	_shells.clear()
	_pixels = null
	_texture = null


func advance(delta: float, office := false) -> bool:
	if not active():
		return false
	var previous := _elapsed
	_elapsed += delta
	if _elapsed >= DURATION:
		stop()
		return false
	# Do not replay old booms on a long frame or after a pause.
	var earliest := maxf(previous, _elapsed - 0.25)
	for shell in _shells:
		var arrival := shell.launch + shell.rise + SOUND_TRAVEL_TIME
		if (office or not shell.office_only) and arrival > earliest and arrival <= _elapsed:
			return true
	return false


func _start(seed_value: int) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = seed_value
	_shells.clear()
	var palette_index := random.randi_range(0, PALETTES.size() - 1)
	var flip := -1.0 if random.randf() < 0.5 else 1.0
	var launches := [1.2, 4.8, 8.4, 10.3, 14.8, 18.6, 21.0, 25.4,
		29.8, 34.0, 37.7, 40.1, 44.9, 48.5, 52.5, 54.4, 55.6]
	for index in launches.size():
		var offset_x: float = [0.025, 0.20, -0.19][index % 3]
		var lane: int = OFFICE_LANES[index]
		if flip < 0.0:
			lane = 4 - lane
		var hue := (palette_index + index) % PALETTES.size()
		_shells.append(_make_shell(random, launches[index], 0.5 + flip * offset_x, lane, hue, 42 if index % 3 != 1 else 31))
		if index in OFFICE_PAIRS:
			var partner_lane := 4 - lane if lane != 2 else (4 if flip > 0.0 else 0)
			var partner := _make_shell(random, launches[index] + 0.29, 0.5, partner_lane, (hue + 2) % PALETTES.size(), 34)
			partner.office_only = true
			_shells.append(partner)
	_elapsed = 0.0


static func _make_shell(random: RandomNumberGenerator, launch: float, x: float, lane: int, hue: int, rays: int) -> Shell:
	var shell := Shell.new()
	shell.launch = launch
	shell.rise = random.randf_range(0.78, 1.12)
	shell.center = Vector2(x + random.randf_range(-0.025, 0.025), random.randf_range(0.30, 0.43))
	shell.office_lane = lane
	var palette: Array = PALETTES[hue]
	shell.color = palette[0]
	shell.accent = palette[1]
	shell.gold = palette[2]
	shell.willow = hue == 2
	var offset := random.randf() * TAU
	for ray in rays:
		var angle := offset + TAU * (ray + random.randf_range(-0.28, 0.28)) / rays
		var length := random.randf_range(0.82, 1.07)
		if ray % 4 == 0:
			length *= 0.56
		shell.sparks.append(Vector2.from_angle(angle) * length)
		shell.phases.append(random.randf() * TAU)
	return shell


func paint(canvas: CanvasItem, frame: Rect2i, mask: Image, opacity: float, window_panes := 0) -> void:
	if not active() or mask == null or not frame.has_area():
		return
	var pixels := render(mask, opacity, window_panes)
	if _texture == null or _texture.get_size() != Vector2(pixels.get_size()):
		_texture = ImageTexture.create_from_image(pixels)
	else:
		_texture.update(pixels)
	canvas.draw_texture(_texture, frame.position)


func render(mask: Image, opacity := 1.0, window_panes := 0) -> Image:
	var size := mask.get_size()
	if _pixels == null or _pixels.get_size() != size:
		_pixels = Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	_pixels.fill(Color.TRANSPARENT)
	if active():
		for shell in _shells:
			if window_panes > 0 or not shell.office_only:
				_paint_shell(mask, shell, opacity, window_panes)
	return _pixels


func _paint_shell(mask: Image, shell: Shell, opacity: float, window_panes: int) -> void:
	var age := _elapsed - shell.launch
	if age < 0.0 or age > shell.rise + 3.2:
		return
	var size := Vector2(mask.get_size())
	var center := shell.center * size
	if window_panes > 0:
		var pane := roundi(shell.office_lane * (window_panes - 1) / 4.0)
		center.x = size.x * (pane + 0.5 + (shell.center.y - 0.365)) / window_panes
	if age < shell.rise:
		for i in 11:
			var progress := clampf((age - i * 0.029) / shell.rise, 0.0, 1.0)
			var point := center + Vector2(sin(progress * PI) * 2.2, (size.y * 0.89 - center.y) * pow(1.0 - progress, 1.55))
			_dot(mask, point, shell.gold, opacity * (1.0 - i / 11.0) * 0.85)
			if i == 0:
				_glint(mask, point, shell.gold, opacity * 0.75)
		return
	var t := age - shell.rise
	var radius := minf(size.y * (0.32 if window_panes == 0 else 0.40), size.x * 0.25)
	if shell.office_only:
		radius *= 0.83
	var flash := (1.0 - smoothstep(0.0, 0.30, t)) * opacity
	if flash > 0.0:
		_glint(mask, center, shell.gold, flash)
	for i in shell.sparks.size():
		var phase := shell.phases[i]
		var fade := (1.0 - smoothstep(1.28 + phase * 0.08, 3.2, t)) * opacity
		var twinkle := 0.68 + 0.32 * sin(t * (11.0 + i % 5) + phase)
		var hue := shell.accent if i % 4 == 0 else shell.color
		var velocity := shell.sparks[i] * radius
		var point := _spark_position(center, velocity, t, radius, shell.willow)
		for trail in range(1, 5):
			var earlier := maxf(0.0, t - trail * (0.067 if shell.willow else 0.048))
			_dot(mask, _spark_position(center, velocity, earlier, radius, shell.willow),
				shell.gold if shell.willow else hue, fade * (0.52 - trail * 0.09))
		if i % 5 == 0 and twinkle > 0.79:
			_glint(mask, point, hue, fade * twinkle * 0.68)
		_dot(mask, point, hue.lerp(shell.gold, twinkle * 0.44), fade * twinkle)


static func _spark_position(center: Vector2, velocity: Vector2, t: float, radius: float, willow: bool) -> Vector2:
	return center + velocity * (1.0 - exp(-t * 2.55)) + Vector2(0.0, radius * t * t * (0.089 if willow else 0.051))


func _glint(mask: Image, point: Vector2, hue: Color, strength: float) -> void:
	for direction in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
		_dot(mask, point + direction, hue, strength * 0.29)
	_dot(mask, point, hue.lerp(Color.WHITE, 0.54), strength)


func _dot(mask: Image, position: Vector2, hue: Color, alpha: float) -> void:
	var point := Vector2i(position.floor())
	if alpha < 0.025 or not Rect2i(Vector2i.ZERO, mask.get_size()).has_point(point) or mask.get_pixelv(point).r < 0.5:
		return
	_pixels.set_pixelv(point, _pixels.get_pixelv(point).blend(Color(hue, alpha)))
