extends RefCounted
## A sample holds the already baked room, never the actors. When a weather
## update interrupts a fade, continue from the visible mixture.
const Atmosphere := preload("res://scripts/room_atmosphere.gd")
const Lighting := preload("res://scripts/office_lighting.gd")
const Clouds := preload("res://scripts/window_clouds.gd")
const AUTO_SECONDS := 600.0
const WEATHER_SECONDS := 4.0
const PREVIEW_SECONDS := 1.6

class Sample:
	var backdrop: Texture2D
	var period: int
	var weather: int
	var lamps: int
	var automatic: bool
	var lit: bool
	var sky: Color
	var clouds := Clouds.new()
	var birth: float
	var weight := 1.0
	var initial := 1.0

var layers: Array[Sample] = []
var _key := -1
var _start := 0.0
var duration := 0.0
var now := 0.0


func reset() -> void:
	layers.clear()
	duration = 0.0


func update(key: int, texture: Texture2D, period: int, weather: int, lamps: int, lit: bool,
		auto: bool, active: bool, seconds: float, weather_time: float) -> void:
	now = seconds
	if not active or key != _key:
		reset()
	_key = key
	if not layers.is_empty():
		_advance()
		var last := layers[-1]
		if last.period == period and last.weather == weather and last.lamps == lamps and last.lit == lit:
			last.automatic = auto
			last.backdrop = texture
			return
		duration = PREVIEW_SECONDS
		if last.weather != weather:
			duration = WEATHER_SECONDS if auto else PREVIEW_SECONDS
		elif last.period != period and auto and last.automatic:
			duration = AUTO_SECONDS
		elif last.period == period:
			# Manual task lamp clicks should give immediate feedback.
			duration = 0.24
		_start = now
	var next := Sample.new()
	next.backdrop = texture
	next.automatic = auto
	next.period = period
	next.weather = weather
	next.lamps = lamps
	next.lit = lit
	next.sky = Lighting.daylight(period, weather)
	next.birth = seconds - weather_time
	if not layers.is_empty():
		var last := layers[-1]
		if last.weather == weather:
			next.clouds = last.clouds
		# Bound texture retention during rapid manual switching.
		for i in range(layers.size() - 1, -1, -1):
			if layers[i].weight < 0.001 and layers.size() > 1:
				layers.remove_at(i)
		if layers.size() >= 4:
			var least := 0
			for i in range(1, layers.size()):
				if layers[i].weight < layers[least].weight:
					least = i
			layers.remove_at(least)
		var total := 0.0
		for layer in layers:
			total += layer.weight
		for layer in layers:
			layer.initial = layer.weight / total
			layer.weight = layer.initial
		next.weight = 0.0
	layers.append(next)


func _advance() -> void:
	if layers.size() < 2:
		return
	var t := smoothstep(0.0, duration, now - _start)
	if t >= 1.0:
		var target := layers[-1]
		layers.clear()
		layers.append(target)
		target.weight = 1.0
		duration = 0.0
		return
	for i in layers.size() - 1:
		layers[i].weight = layers[i].initial * (1.0 - t)
	layers[-1].weight = t


func draw_background(canvas: CanvasItem, rect: Rect2, tint_color := Color.WHITE) -> void:
	# Source-over alpha relative to the sum so far keeps the wall opaque.
	var total := 0.0
	for layer in layers:
		if layer.weight <= 0.0:
			continue
		total += layer.weight
		canvas.draw_texture_rect(layer.backdrop, rect, false, Color(tint_color, layer.weight / total))


func tint(point: Vector2) -> Color:
	var color := Color(0, 0, 0, 0)
	for layer in layers:
		color += Lighting.tint(Atmosphere.is_night(layer.period), point, layer.lamps, layer.sky) * layer.weight
	return color


func lamp(slot := -1) -> float:
	var level := 0.0
	for layer in layers:
		var on := layer.lit if slot < 0 else bool(layer.lamps & (1 << slot))
		if on:
			level += layer.weight
	return level

func night_weight() -> float:
	var result := 0.0
	for layer in layers:
		if Atmosphere.is_night(layer.period):
			result += layer.weight
	return result


func late_weight() -> float:
	var result := 0.0
	for layer in layers:
		if layer.period == Atmosphere.Period.LATE:
			result += layer.weight
	return result
