extends RefCounted

const Atmosphere := preload("res://scripts/room_atmosphere.gd")
const NIGHT_AMBIENT := Color(0.50, 0.56, 0.71)
const DESK_LIGHT := Color(1.30, 1.03, 0.70)
const ROOM_FILL := Color(0.72, 0.71, 0.78)
const DRINK_LIGHT := Color("#ffe4b5")


const Weather := preload("res://scripts/window_weather.gd").Condition
const Period := Atmosphere.Period


static func lamps_on(period: int, weather: int) -> bool:
	return Atmosphere.lamp_period(period) or weather in [
		Weather.MODERATE_RAIN, Weather.HEAVY_RAIN, Weather.THUNDER, Weather.SLEET]


static func daylight(period: int, weather: int) -> Color:
	if Atmosphere.is_night(period):
		var moon := Color("#abbbea") if period == Period.LATE else Color.WHITE
		if weather == Weather.SNOW:
			return moon * Color(1.12, 1.14, 1.12)
		if weather in [Weather.HEAVY_RAIN, Weather.THUNDER, Weather.MODERATE_RAIN, Weather.SLEET]:
			return moon * Color(0.78, 0.83, 0.91)
		return moon
	var sky := Color.WHITE
	match weather:
		Weather.PARTLY_CLOUDY: sky = Color(0.95, 0.96, 1.0)
		Weather.CLOUDY: sky = Color(0.84, 0.89, 0.98)
		Weather.FOG: sky = Color(0.88, 0.91, 0.97)
		Weather.LIGHT_RAIN: sky = Color(0.79, 0.85, 0.94)
		Weather.MODERATE_RAIN, Weather.SLEET: sky = Color(0.69, 0.76, 0.89)
		Weather.HEAVY_RAIN: sky = Color(0.55, 0.64, 0.79)
		Weather.THUNDER: sky = Color(0.48, 0.55, 0.72)
		Weather.SNOW: sky = Color(0.94, 1.01, 1.12)
	if period in [Period.DAWN, Period.DUSK]:
		var warm := Color(1.04, 0.83, 0.77) if period == Period.DUSK else Color(1.02, 0.83, 0.95)
		sky *= warm if weather in [Weather.CLEAR, Weather.PARTLY_CLOUDY] else Color(0.86, 0.84, 0.93)
	return sky


static func tint(night: bool, point: Vector2, desk_lamps := -1, sky := Color.WHITE) -> Color:
	var mask := (3 if night else 0) if desk_lamps < 0 else desk_lamps
	var left := _desk_light(point, Vector2(116, 46), Vector2(124, 31.5)) if mask & 1 else 0.0
	var right := _desk_light(point, Vector2(178, 45), Vector2(188, 31)) if mask & 2 else 0.0
	var task_light := maxf(left, right)
	if not night:
		return sky.lerp(Color(1.24, 1.00, 0.69), task_light)
	var fill := _falloff(point, Vector2(168, 38), Vector2(124, 71)) * 0.45
	var counter := _falloff(point, Vector2(16, 39), Vector2(20, 24)) * 0.72
	var lounge := _falloff(point, Vector2(46, 48), Vector2(24, 23))
	var ambient := NIGHT_AMBIENT.lerp(ROOM_FILL.lerp(NIGHT_AMBIENT, 0.38), fill)
	# Reflected cool light on the teal sofa, separate from the amber coffee station.
	ambient = ambient.lerp(Color(0.61, 0.75, 0.90), lounge * 0.85)
	return (ambient * sky).lerp(DESK_LIGHT, task_light).lerp(DRINK_LIGHT * sky, counter)


static func _desk_light(point: Vector2, desk: Vector2, shade: Vector2) -> float:
	var surface := _falloff(point, desk, Vector2(30, 18)) * 0.83
	var lamp := _falloff(point, shade, Vector2(11, 10)) * 0.43
	return maxf(surface, lamp)


static func _falloff(point: Vector2, center: Vector2, radius: Vector2) -> float:
	return 1.0 - smoothstep(0.10, 1.0, ((point - center) / radius).length())


static func paint_interior(image: Image, view_origin: Vector2, scale: float, period: int, weather: int, desk_lamps: int) -> void:
	# Bake only when rebuilding the backdrop. Projection stays in full-room coordinates.
	var night := Atmosphere.is_night(period)
	var sky := daylight(period, weather)
	var sun := 0.0
	if not night and weather in [Weather.CLEAR, Weather.PARTLY_CLOUDY]:
		sun = [0.42, 0.21, 0.68][period] * (1.0 if weather == Weather.CLEAR else 0.36)
	var slope := -0.62 if period == Period.DAWN else (0.24 if period == Period.DAY else 0.88)
	var size := image.get_size()
	var data := image.get_data()
	var close_up := view_origin.x > 60.0
	var evening := period == Period.DUSK
	var cool := Color(0.69, 0.72, 1.04) if close_up else Color(0.87, 0.88, 1.02)
	for y in size.y:
		for x in size.x:
			var offset := (y * size.x + x) * 4
			if data[offset + 3] == 0:
				continue
			var point := view_origin + (Vector2(x, y) + Vector2(0.5, 0.5)) / scale
			var light := tint(night, point, desk_lamps, sky)
			# Keep the wall recess cool behind the warm work surface.
			var desk := (point.x > 78 and point.x < 138) or (point.x > 142 and point.x < 198)
			if desk and point.y >= 50.0 and point.y < 64.0:
				var shade := 1.0 - smoothstep(50.0, 64.0, point.y)
				light *= cool * (0.87 - shade * 0.26)
			elif desk and point.y > 44.0 and point.y < 49.0:
				var grain := sin(point.y * 8.4 + 0.38 * sin(point.x * 0.64))
				light *= 1.0 + grain * 0.038
			elif close_up and evening and point.y < 64.0:
				light *= cool
			elif sun > 0.0 and evening and point.y < 35.0 and point.x < 71.0:
				var stripe := fposmod(point.x + 1.22 * point.y, 19.3)
				var edge := smoothstep(0.8, 2.2, minf(stripe, 19.3 - stripe))
				var beam := edge * (1.0 - smoothstep(8.0, 32.0, point.y))
				light = light.lerp(Color(1.32, 1.04, 0.77), sun * beam)
			if point.y >= 64.0:
				var depth := point.y - 64.0
				var ray := point.x + (depth + 25.0) * slope
				if sun > 0.0 and not close_up and ray > 53.0 and ray < 280.0:
					var pane := fposmod(ray - 73.0, 19.3)
					var edge := smoothstep(0.7, 1.85, minf(pane, 19.3 - pane))
					var beam := edge * smoothstep(64.0, 68.0, point.y)
					var axis := point.x + slope * depth
					var cross := minf(absf(axis - 110.0), absf(axis - 172.0))
					beam *= smoothstep(4.2, 7.5, cross)
					light = light.lerp(Color(0.53, 0.53, 0.82).lerp(Color(1.12, 1.05, 0.98), beam), sun)
				elif night or sky.r < 0.8:
					var reflected := 0.0
					for slot in 2:
						if desk_lamps & (1 << slot):
							reflected += _falloff(point, Vector2(119 + slot * 62, 67), Vector2(19, 21))
					light = light.lerp(DESK_LIGHT, reflected * 0.48)
				if night and not close_up:
					var spill := _falloff(point, Vector2(15, 65), Vector2(14, 13))
					light = light.lerp(DRINK_LIGHT * sky, 0.36 * spill)
				if evening:
					light *= Color(0.94, 0.97, 1.16)
				# Stagger plank ends and keep the contact band under the furniture cool.
				var row := floori(depth / 4.5)
				var board := fposmod(point.x + row * 19.0, 47.0)
				if board < 0.55:
					light *= 0.81
				elif board < 1.1:
					light *= 1.07
				var grain := sin(point.x * 0.19 + row * 2.4)
				light *= 1.0 + 0.04 * grain * sin(depth * 5.3 + grain)
				if depth < 4.0:
					var base := 1.0 - smoothstep(0.0, 4.0, depth)
					light *= Color.WHITE.lerp(Color(0.69, 0.64, 0.71), base)
				var joint := fposmod(depth, 4.5)
				if joint < 0.48:
					light *= Color(0.87, 0.84, 0.85)
				elif joint < 0.98:
					light *= Color(1.06, 1.06, 1.05)
			data[offset] = mini(255, roundi(data[offset] * light.r))
			data[offset + 1] = mini(255, roundi(data[offset + 1] * light.g))
			data[offset + 2] = mini(255, roundi(data[offset + 2] * light.b))
	image.set_data(size.x, size.y, false, Image.FORMAT_RGBA8, data)
