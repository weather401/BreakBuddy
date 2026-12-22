extends RefCounted
## One reversible timeline: plant feet, sit, pause, swing legs in, settle on the pillow.
const Apartment := preload("res://scripts/apartment_art.gd")
const Resident := preload("res://scripts/resident_art.gd")
const Bed := preload("res://scripts/apartment_bed.gd")
const ENTER := 2.0
const EXIT := 1.62
const SETTLE := 0.86
# Stop at the trouser cuffs. The shoes in the seated atlas never rotate with the legs.
const CUFF := 0.875
const SIDE_SEAT := Vector2(Apartment.BED.end.x - 5.0, Apartment.BED.position.y + 19.5)
const SHOE_FOOT := Vector2(Apartment.BED.end.x + 0.6, Apartment.BED_ENTRY.y)
const SHOE_START := 0.245
const SHOE_OFF := 0.38

var _shoe_character := -1
var _shoes: ImageTexture
var _shoe_region := Rect2()
var _shoe_size := Vector2.ZERO
var progress := 0.0
var pose := Apartment.Pose.DEFAULT


func snap(target: Vector2, next_pose: int) -> void:
	progress = 1.0 if target == Apartment.BED_ENTRY else 0.0
	pose = next_pose


func active(path: Apartment.Route) -> bool:
	return path.position == Apartment.BED_ENTRY and (progress > 0.0 if path.is_moving() else progress < 1.0)


func advance(path: Apartment.Route, delta: float, next_pose: int) -> void:
	# Keep the route's destination live while the feet are still on the mattress.
	if path.position != Apartment.BED_ENTRY:
		progress = 0.0
	if path.is_moving() and progress > 0.0:
		var delay := minf(delta, progress * EXIT)
		progress = move_toward(progress, 0.0, delta / EXIT)
		delta -= delay
	if path.is_moving():
		path.advance(delta)
	elif path.position == Apartment.BED_ENTRY:
		progress = minf(1, progress + delta / ENTER)
	if not path.is_moving() and path.position == Apartment.BED_ENTRY:
		pose = next_pose


func hip_position(t: float, lying: bool) -> Vector2:
	var lower := smoothstep(0.08, SHOE_START, t)
	var hip := SIDE_SEAT + Vector2(3.0, -1.25) * (1.0 - lower)
	# Shift onto the mattress only after both feet have slipped free.
	var pivot := smoothstep(SHOE_OFF, 0.555, t)
	var settle := smoothstep(0.50, 0.72, t)
	hip += Vector2(-10, -2.0) * pivot
	hip += Vector2(-10, 2.5) * settle
	if lying:
		hip += Vector2(2.2, 0.6) * smoothstep(0.62, SETTLE, t)
	return hip


func draw(canvas: CanvasItem, resident: Resident, bed: Bed, seconds: float, lamp: float) -> void:
	_draw_transfer(canvas, resident, bed, seconds, lamp)
	if progress < 0.65:
		# The front post occludes the legs on the far side of the rail.
		var texture := Apartment.empty_bed_frame(resident.character)
		var uv := PackedVector2Array([Vector2(0.886, 0.58), Vector2(0.925, 0.545),
			Vector2(0.97, 0.545), Vector2(1, 0.58), Vector2(1, 0.96),
			Vector2(0.895, 0.96), Vector2(0.895, 0.625), Vector2(0.886, 0.615)])
		var outline := PackedVector2Array()
		for p in uv:
			outline.append(Vector2(Apartment.BED.position) + p * Bed.SIZE)
		canvas.draw_polygon(outline, PackedColorArray([Color.WHITE]), uv, texture)


func _draw_transfer(canvas: CanvasItem, resident: Resident, bed: Bed, seconds: float, lamp: float) -> void:
	var character := resident.character
	var girl := character == Resident.Character.GIRL
	var area := Rect2(Apartment.BED)
	var t := progress
	if t >= SETTLE:
		var rest := smoothstep(SETTLE, 1.0, t)
		bed.paint(canvas, Apartment.occupied_bed_frame(pose, character), area, pose, girl,
			seconds, (1.0 - rest) * 2.4 - 0.4 * sin(PI * rest), lamp)
		draw_shoes(canvas, character)
		return
	bed.paint(canvas, Apartment.empty_bed_frame(character), area, -1, girl, 0.0, 0.0, lamp)
	var bend := smoothstep(0.0, 0.25, t)
	var tuck := smoothstep(SHOE_OFF, 0.64, t)
	var foot := Apartment.BED_ENTRY.lerp(SHOE_FOOT + Vector2(4.5, 0), bend)
	canvas.draw_set_transform(foot, 0, Vector2(1, 0.18))
	canvas.draw_circle(Vector2.ZERO, 6.0 * (1.0 - tuck), Color("#31172855"))
	canvas.draw_set_transform(Vector2.ZERO)
	if t < 0.12:
		var stand := resident.walking_frame(8, Vector2.RIGHT)
		var height := 39.0 - 2.0 * bend
		var width := height * stand.get_width() / stand.get_height()
		canvas.draw_set_transform(foot, 0.12 * bend)
		canvas.draw_texture_rect(stand, Rect2(-width * 0.5, -height, width, height), false)
		canvas.draw_set_transform(Vector2.ZERO)
		return

	var frame := Apartment.LOUNGE[character][0] as AtlasTexture
	var lying := pose == Apartment.Pose.DEFAULT
	var reach := smoothstep(0.26, 0.39, t) - smoothstep(0.39, 0.55, t)
	var recline := smoothstep(0.62, SETTLE, t)
	var hip := hip_position(t, lying)
	var lean := 0.14 * (1.0 - smoothstep(0.12, 0.31, t)) + 0.12 * reach
	lean -= 0.18 * sin(PI * tuck)
	lean -= (1.06 if lying else 0.12) * recline
	var size := frame.get_size() * ((35.0 - 6.0 * tuck) / frame.get_height())
	var pivot := Vector2(0.40, 0.74)
	var body := Transform2D(lean, hip)
	var grip_uv := Vector2(0.63, 0.716) if girl else Vector2(0.63, 0.704)
	var elbow := (Vector2(0.44, 0.665) - pivot) * size
	var tug := smoothstep(0.59, 0.66, t) - smoothstep(0.66, 0.735, t)
	var arm := body.translated_local(elbow).rotated_local(-0.46 * tug).translated_local(-elbow)
	var grip := arm * ((grip_uv - pivot) * size)
	# Bring the heels above the footboard before passing them behind the fold.
	var swing := smoothstep(SHOE_OFF, 0.49, t)
	var legs := Transform2D(-0.80 * swing + 0.29 * tuck + 0.43 * recline, hip)
	var seated := smoothstep(0.12, SHOE_START, t)
	var extension := 1.0 - smoothstep(0.29, SHOE_OFF, t)
	legs.y *= lerpf(1.0, (SHOE_FOOT.y - hip.y) / 9.1, extension)
	var source := frame.region
	var split := 0.735
	# Keep the loose corner behind the thighs while the feet lift.
	if t > 0.425 and t < 0.625:
		_pull_quilt(canvas, character, lying, grip, t, lamp, true)
	if t < 0.625:
		canvas.draw_set_transform(hip + Vector2(1, 1.5), 0, Vector2(1, 0.24))
		canvas.draw_circle(Vector2.ZERO, 7.0, Color(0.19, 0.10, 0.18, 0.28 * seated))
		canvas.draw_set_transform(Vector2.ZERO)
	canvas.draw_set_transform_matrix(legs)
	_draw_socks(canvas, size, t, girl)
	canvas.draw_texture_rect_region(frame.atlas, Rect2(Vector2(-pivot.x, split - pivot.y) * size,
		size * Vector2(1, CUFF - split)), Rect2(source.position + Vector2(0, split * source.size.y),
		source.size * Vector2(1, CUFF - split)))
	canvas.draw_set_transform_matrix(body)
	canvas.draw_texture_rect_region(frame.atlas, Rect2(-pivot * size, size * Vector2(1, 0.78)),
		Rect2(source.position, source.size * Vector2(1, 0.78)))
	canvas.draw_set_transform(Vector2.ZERO)
	draw_shoes(canvas, character)
	if t < 0.505:
		return
	_pull_quilt(canvas, character, lying, grip, t, lamp)
	var contact := 1.0 - smoothstep(0.05, 0.40, grip.y - edge_height(grip.x, grip, t, lying))
	if contact <= 0:
		return
	# Rotate the near sleeve around the elbow and keep the fingers over the piping.
	var hand := [Vector2(0.495, 0.655), Vector2(0.545, 0.645),
		Vector2(0.61, 0.66), Vector2(0.68, 0.66), Vector2(0.72, 0.70),
		Vector2(0.71, 0.733), Vector2(0.525, 0.734), Vector2(0.495, 0.71)]
	var fingers := PackedVector2Array()
	var uv := PackedVector2Array()
	for point: Vector2 in hand:
		var local := point + Vector2(0, 0.012 if girl else 0)
		fingers.append(arm * ((local - pivot) * size))
		uv.append((source.position + local * source.size) / frame.atlas.get_size())
	canvas.draw_polygon(fingers, PackedColorArray([Color(1, 1, 1, contact)]), uv, frame.atlas)


func _draw_socks(canvas: CanvasItem, size: Vector2, t: float, girl: bool) -> void:
	var ink := Color("#372738")
	var sock := Color("#efc6cc") if girl else Color("#aebdd5")
	var scale := size.y / 35.0
	for far in [true, false]:
		var lift := smoothstep(0.26, 0.34, t) if far else smoothstep(0.30, SHOE_OFF, t)
		var ankle := Vector2(9.0 if far else 6.0, 4.1) * scale
		var toe := ankle + Vector2(1.65 - 0.45 * lift, 2.7 - 0.8 * lift) * scale
		var path := PackedVector2Array([ankle, Vector2(ankle.x, toe.y), toe])
		canvas.draw_polyline(path, ink, 3.4 * scale)
		canvas.draw_circle(toe, 1.7 * scale, ink)
		canvas.draw_circle(path[1], 1.7 * scale, ink)
		var color := sock.darkened(0.17 if far else 0.0)
		canvas.draw_polyline(path, color, 2.55 * scale)
		canvas.draw_circle(toe, 1.27 * scale, color)
		canvas.draw_circle(path[1], 1.27 * scale, color)
		canvas.draw_line(path[1] + Vector2(-0.4, 0.85) * scale, toe + Vector2(0.25, 0.85) * scale,
			color.darkened(0.25), 0.5 * scale)
		canvas.draw_line(ankle + Vector2(-1.15, 0.86) * scale, ankle + Vector2(1.15, 0.86) * scale,
			Color("#fdf3df"), 0.5 * scale)


func shoe_anchor() -> Vector2:
	var sit := smoothstep(0.08, SHOE_START, progress)
	return SHOE_FOOT + Vector2(3.0 * (1.0 - sit), 0)


func draw_shoes(canvas: CanvasItem, character: int) -> void:
	# Both slippers stay on the floor until the feet slide back in.
	var start := 0.89 if character == Resident.Character.GIRL else 0.895
	var origin := shoe_anchor() - Vector2(0, 35.0 * (1.0 - start))
	if _shoe_character != character:
		# Preserve the fractional crop and a filtering border without pinning the full sheet.
		var frame := Apartment.LOUNGE[character][0] as AtlasTexture
		var source := frame.region
		var crop := Vector2(0.556, start)
		var region := Rect2(source.position + crop * source.size, (Vector2.ONE - crop) * source.size)
		var corner := region.position.floor() - Vector2.ONE
		var pixels := Rect2i(corner, source.end - corner + Vector2.ONE)
		_shoes = ImageTexture.create_from_image(frame.atlas.get_image().get_region(pixels))
		_shoe_region = Rect2(region.position - corner, region.size)
		_shoe_size = region.size * (35.0 / source.size.y)
		_shoe_character = character
	canvas.draw_set_transform(shoe_anchor() + Vector2(4.5, 0), 0, Vector2(1, 0.17))
	canvas.draw_circle(Vector2.ZERO, 5.7, Color("#25172872"))
	canvas.draw_set_transform(Vector2.ZERO)
	canvas.draw_texture_rect_region(_shoes, Rect2(origin, _shoe_size), _shoe_region)
	for far in [true, false]:
		var open := smoothstep(0.275, 0.345, progress) if far else smoothstep(0.31, SHOE_OFF, progress)
		if open > 0:
			var center := origin + (Vector2(6.12, 0.52) if far else Vector2(2.5, 0.86))
			canvas.draw_set_transform(center, -0.08, Vector2(1, 0.44 * open))
			canvas.draw_circle(Vector2.ZERO, 1.83, Color("#462633"))
			canvas.draw_circle(Vector2.ZERO, 1.42, Color("#80564c"))
			canvas.draw_set_transform(Vector2.ZERO)


# Source seams in the two sleeping drawings, sampled just inside the fabric.
const SEAM := [0.55, 0.485, 0.47, 0.458, 0.432, 0.38, 0.365, 0.379, 0.41, 0.49]
const COLUMNS := 36


func _sample(curve: Array, u: float) -> float:
	var x := clampf(u, 0, 1) * (curve.size() - 1)
	var i := mini(int(x), curve.size() - 2)
	return lerpf(curve[i], curve[i + 1], x - i)


func edge_height(x: float, grip: Vector2, t: float, lying: bool) -> float:
	var u := (x - 13.0) / 40.0
	var pull := smoothstep(0.425, 0.545, t)
	var spread := smoothstep(0.43, 0.78, t)
	var release := smoothstep(0.73, SETTLE, t)
	var clear := smoothstep(0.46, 0.57, t)
	var distance := absf(grip.x - x)
	if x > grip.x:
		distance *= 1.0 + (1.0 - clear) * 2.0
	# Slack propagates away from the gripping hand, across the knees to the far corner.
	var tension := 1.0 - smoothstep(1.5, 15.0 + 17.0 * spread, distance)
	var drape := 76.9 - 10.0 * spread
	var edge := lerpf(drape, grip.y + 0.12, tension)
	var knee := 1.0 - smoothstep(0.0, 4.4, absf(x - grip.x - 4.5))
	edge -= knee * smoothstep(0.46, 0.55, t) * (1.0 - smoothstep(0.70, 0.86, t)) * 1.85
	if lying:
		edge -= 1.4 * smoothstep(0.66, 0.78, t) * (1.0 - smoothstep(0.78, SETTLE, t))
	var rest := 48.0 + 35.0 * _sample(SEAM, u) if lying else 66.25
	return lerpf(76.9, lerpf(edge, rest, release), pull)


func wrap_height(x: float, grip: Vector2, t: float, lying: bool) -> float:
	# The toe enters first. The front fold rolls over the shin and finally the lap.
	var lag := 0.048 * (1.0 - smoothstep(-2.0, 7.0, x - grip.x))
	var wrap := smoothstep(0.505 + lag, 0.575 + lag, t)
	return lerpf(76.9, edge_height(x, grip, t, lying), wrap)


func _pull_quilt(canvas: CanvasItem, character: int, lying: bool, grip: Vector2, t: float,
		lamp: float, behind := false) -> void:
	var folded := smoothstep(0.425, 0.535, t) - smoothstep(0.75, SETTLE, t)
	var spill := smoothstep(0.61, 0.82, t) if lying and not behind else 0.0
	var light := Color.WHITE.lerp(Color(1.16, 1.01, 0.87), lamp)
	var rim := PackedVector2Array()
	var vertices := PackedVector2Array()
	var indices := PackedInt32Array()
	var colors := PackedColorArray()
	var plaid := PackedVector2Array()
	var draped := PackedVector2Array()
	for i in COLUMNS + 1:
		var u := float(i) / COLUMNS
		var x := 13.0 + 40.0 * u
		var y := edge_height(x, grip, t, lying) if behind else wrap_height(x, grip, t, lying)
		if behind:
			# The fold behind the thighs ends at the wrist, hidden by the knees.
			y = lerpf(y, 76.9, smoothstep(grip.x - 1.5, grip.x + 2.5, x))
		var uv_x := (x - Apartment.BED.position.x) / Apartment.BED.size.x
		var ridge := 1.0 - smoothstep(0.0, 3.0, absf(x - grip.x))
		var shade := 1.0 + folded * (ridge * 0.17 - 0.105)
		var edge := Vector2(x, y)
		rim.append(edge)
		vertices.append(edge)
		vertices.append(Vector2(x, 77.0))
		colors.append(Color(shade, shade, shade) * light)
		colors.append(Color.WHITE)
		var depth := clampf((77.0 - y) / 35.0, 0, 0.38)
		plaid.append(Vector2(uv_x, 0.822 - depth * (1.0 + 0.12 * folded)))
		plaid.append(Vector2(uv_x, 0.822))
		draped.append(Vector2(uv_x, _sample(SEAM, u)))
		draped.append(Vector2(uv_x, 1.0))
		if i < COLUMNS:
			var n := i * 2
			indices.append_array([n, n+2, n+1, n+2, n+3, n+1])
	var ink := Color("#493047") if character == Resident.Character.GIRL else Color("#22203e")
	var strength := folded
	if behind:
		strength *= 1.0 - smoothstep(0.51, 0.58, t)
		rim.resize(clampi(roundi((grip.x - 13.0) * COLUMNS / 40.0), 2, COLUMNS))
	else:
		strength *= smoothstep(0.51, 0.58, t)
	canvas.draw_polyline(rim, Color(ink, 0.48 * strength), 1.25)
	if spill < 1:
		RenderingServer.canvas_item_add_triangle_array(canvas.get_canvas_item(), indices, vertices,
			colors, plaid, [], [], Apartment.empty_bed_frame(character).get_rid())
	if spill > 0:
		# The loose hem falls over the rail after the knees have lifted the fabric.
		for i in vertices.size():
			if i % 2 == 1:
				vertices[i].y += 6.0 * spill
			colors[i].a = spill
		var cover := Apartment.occupied_bed_frame(Apartment.Pose.DEFAULT, character)
		RenderingServer.canvas_item_add_triangle_array(canvas.get_canvas_item(), indices, vertices,
			colors, draped, [], [], cover.get_rid())
	if strength > 0.0:
		canvas.draw_polyline(rim, Color(ink, strength), 0.48)
		var piping := Color("#f3dce3") if character == Resident.Character.GIRL else Color("#adb2e0")
		for i in rim.size():
			rim[i].y += 0.55
		canvas.draw_polyline(rim, Color(piping, strength * 0.82), 0.47)
