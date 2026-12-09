extends RefCounted

const Atmosphere := preload("res://scripts/room_atmosphere.gd")
const NIGHT_AMBIENT := Color(0.43, 0.49, 0.64)
const DESK_LIGHT := Color(1.08, 0.97, 0.75)
const ROOM_FILL := Color(0.72, 0.71, 0.78)
const DRINK_LIGHT := Color("#ffe4b5")


static func lamps_on(hour: int) -> bool:
	return hour >= 0 and hour < Atmosphere.MORNING_HOUR


static func tint(night: bool, point: Vector2, desk_lamps := -1) -> Color:
	var mask := (3 if night else 0) if desk_lamps < 0 else desk_lamps
	var left := _desk_light(point, Vector2(116, 46), Vector2(124, 31.5)) if mask & 1 else 0.0
	var right := _desk_light(point, Vector2(178, 45), Vector2(188, 31)) if mask & 2 else 0.0
	var task_light := maxf(left, right)
	if not night:
		return Color.WHITE.lerp(Color(1.13, 1.03, 0.83), task_light * 0.52)
	var fill := _falloff(point, Vector2(168, 38), Vector2(124, 71)) * 0.45
	var counter := _falloff(point, Vector2(19, 35), Vector2(15, 18)) * 0.54
	var ambient := NIGHT_AMBIENT.lerp(ROOM_FILL.lerp(NIGHT_AMBIENT, 0.38), fill)
	return ambient.lerp(DESK_LIGHT, task_light).lerp(DRINK_LIGHT, counter)


static func _desk_light(point: Vector2, desk: Vector2, shade: Vector2) -> float:
	var surface := _falloff(point, desk, Vector2(30, 18)) * 0.83
	var lamp := _falloff(point, shade, Vector2(11, 10)) * 0.43
	return maxf(surface, lamp)


static func _falloff(point: Vector2, center: Vector2, radius: Vector2) -> float:
	return 1.0 - smoothstep(0.10, 1.0, ((point - center) / radius).length())


static func paint_interior(image: Image, view_origin: Vector2, scale: float, night: bool, desk_lamps: int) -> void:
	var size := image.get_size()
	var data := image.get_data()
	for y in size.y:
		for x in size.x:
			var offset := (y * size.x + x) * 4
			if data[offset + 3] == 0:
				continue
			var point := view_origin + (Vector2(x, y) + Vector2(0.5, 0.5)) / scale
			var light := tint(night, point, desk_lamps)
			data[offset] = mini(255, roundi(data[offset] * light.r))
			data[offset + 1] = mini(255, roundi(data[offset + 1] * light.g))
			data[offset + 2] = mini(255, roundi(data[offset + 2] * light.b))
	image.set_data(size.x, size.y, false, Image.FORMAT_RGBA8, data)
