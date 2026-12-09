extends RefCounted
## Pixel furniture is baked into the room backdrop, including its transparency.

const ASSETS := {
	&"girl_desk_lamp": "res://art/resident/girl/desk_lamp.png",
	&"boy_bookcase": "res://art/resident/boy/space_bookcase.png",
	&"boy_shelf": "res://art/resident/boy/space_wall_shelf.png",
	&"boy_pendant": "res://art/resident/boy/space_wall_sconce.png",
	&"boy_orbit_print": "res://art/resident/boy/astronaut_print.png",
	&"boy_lamp_cabinet": "res://art/resident/boy/space_helmet_walnut_cabinet.png",
	&"girl_bookcase": "res://art/resident/girl/bookcase.png",
	&"boy_window": "res://art/resident/boy/curtain_window.png",
	&"girl_window": "res://art/resident/girl/curtain_window.png",
	&"girl_tv": "res://art/resident/girl/media_console_aligned.png",
	&"girl_shelf": "res://art/resident/girl/wall_shelf.png",
	&"girl_pendant": "res://art/resident/girl/wall_sconce.png",
	&"girl_desk": "res://art/resident/girl/desk_oak_pedestal.png",
	&"boy_desk": "res://art/resident/boy/desk_walnut_pedestal.png",
	&"boy_desk_books": "res://art/resident/boy/orbit_desk_books.png",
	&"boy_mouse_pad": "res://art/resident/boy/orbit_mousepad.png",
	&"boy_desk_lamp": "res://art/resident/boy/orbit_desk_lamp_lit.png",
	&"apartment_desk_books": "res://art/apartment/desk_books.png",
	&"apartment_mouse_pad": "res://art/apartment/desk_mousepad.png",
	&"apartment_lamp": "res://art/apartment/mushroom_lamp.png",
	&"boy_tv": "res://art/resident/boy/media_console_sofa.png",
	&"desk_lamp": "res://art/reference_01/desk_lamp.png",
	&"pendant": "res://art/reference_01/pendant.png",
	&"ivy": "res://art/reference_01/ivy.png",
	&"posters": "res://art/resident/boy/desk_space_posters.png",
	&"botanical_prints": "res://art/reference_01/botanical_prints.png",
	&"wall_shelf": "res://art/reference_01/wall_shelf.png",
	&"wall_shelf_bare": "res://art/reference_01/wall_shelf_bare.png",
	&"wide_sofa": "res://art/reference_01/wide_sofa.png",
	&"beanbag": "res://art/reference_01/beanbag.png",
	&"bed": "res://art/reference_01/bed.png",
	&"desk": "res://art/reference_01/workstation.png",
	&"television": "res://art/reference_01/television.png",
	&"shelf": "res://art/reference_01/bookshelf.png",
	&"lamp": "res://art/reference_01/lamp_cabinet.png",
	&"plant": "res://art/reference_01/potted_plant.png",
	&"boy_desk_plant": "res://art/resident/boy/desk_monstera.png",
	&"boy_tv_plant": "res://art/resident/boy/tv_floor_plant.png",
	&"girl_floor_bouquet": "res://art/resident/girl/floor_bouquet.png",
	&"girl_tv_plant": "res://art/resident/girl/tv_tall_flowers.png",
	&"girl_window_flowers": "res://art/resident/girl/windowsill_flowers.png",
	&"rug": "res://art/reference_01/amber_rug.png",
	&"botanical_rug": "res://art/resident/girl/botanical_rug.png",
	&"window_frame": "res://art/reference_01/window_trim.png",
	&"sky_dawn": "res://art/reference_01/neighborhood_dawn.png",
	&"sky_day": "res://art/reference_01/neighborhood_day.png",
	&"sky_dusk": "res://art/reference_01/neighborhood_dusk.png",
	&"sky_night": "res://art/reference_01/neighborhood_night.png",
	&"rain_dawn": "res://art/reference_01/neighborhood_rain_dawn.png",
	&"rain_day": "res://art/reference_01/neighborhood_rain_day.png",
	&"rain_dusk": "res://art/reference_01/neighborhood_rain_dusk.png",
	&"rain_night": "res://art/reference_01/neighborhood_rain_night.png",
	&"snow_dawn": "res://art/reference_01/neighborhood_snow_dawn.png",
	&"snow_day": "res://art/reference_01/neighborhood_snow_day.png",
	&"snow_dusk": "res://art/reference_01/neighborhood_snow_dusk.png",
	&"snow_night": "res://art/reference_01/neighborhood_snow_night.png",
	&"cooler": "res://art/reference_01/water_dispenser.png",
	&"portrait": "res://art/reference_01/framed_picture.png",
	&"moonlit_hills": "res://art/reference_01/moonlit_hills.png",
	&"calendar": "res://art/reference_01/office_calendar.png",
	&"wall": "res://art/reference_01/wall_plaster.png",
	&"floor": "res://art/reference_01/walnut_floor.png",
	&"computer": "res://art/reference_01/computer_tower.png",
}

const UNLIT_LAMPS := {
	&"boy_pendant": "res://art/resident/boy/space_wall_sconce_off.png",
	&"boy_lamp_cabinet": "res://art/resident/boy/space_helmet_walnut_cabinet_off.png",
	&"boy_desk_lamp": "res://art/resident/boy/orbit_desk_lamp_off.png",
	&"girl_desk_lamp": "res://art/resident/girl/desk_lamp_off.png",
	&"girl_pendant": "res://art/resident/girl/wall_sconce_off.png",
	&"pendant": "res://art/reference_01/pendant_off.png",
	&"desk_lamp": "res://art/reference_01/desk_lamp_off.png",
	&"lamp": "res://art/reference_01/lamp_cabinet_off.png",
	&"apartment_lamp": "res://art/apartment/mushroom_lamp_off.png",
}

var _images: Dictionary[String, Image] = {}
var _overlay_name := &""
var _overlay_texture: Texture2D


func overlay_texture(name: StringName, size: Vector2i) -> Texture2D:
	if _overlay_name != name:
		_overlay_name = name
		# The depth-sorted console overlay only needs desktop display resolution.
		var image := source_image(ASSETS[name])
		image.resize(size.x, size.y, Image.INTERPOLATE_LANCZOS)
		_overlay_texture = ImageTexture.create_from_image(image)
	return _overlay_texture


static func source_image(path: String) -> Image:
	var source := load(path)
	if source is Image:
		source.fix_alpha_edges()
		return source
	var texture := source as Texture2D
	var pixels := texture.get_image() if texture != null else null
	# Headless runs can still compose backdrops without uploaded texture pixels.
	return pixels if pixels != null else Image.load_from_file(path)


func paint(canvas: Image, name: StringName, rect: Rect2i, tint: Color, opacity := 1.0, lit := true, cover := false) -> void:
	var unlit := not lit and UNLIT_LAMPS.has(name)
	var path: String = UNLIT_LAMPS[name] if unlit else ASSETS[name]
	var key := "%s|%s|%s" % [path, rect.size, cover]
	if not _images.has(key):
		var asset := source_image(path)
		if asset == null or asset.is_empty():
			return
		asset.convert(Image.FORMAT_RGBA8)
		if cover:
			var size := Vector2(asset.get_size())
			var crop := (Vector2(rect.size) * minf(size.x / rect.size.x, size.y / rect.size.y)).round()
			asset = asset.get_region(Rect2i((size - crop) * 0.5, crop))
		asset.resize(rect.size.x, rect.size.y, Image.INTERPOLATE_LANCZOS)
		# Keep the small compositing layers, never the full-resolution source images.
		if _images.size() >= 96:
			_images.clear()
		_images[key] = asset
	var image := _images[key]
	if tint.a > 0.0 or opacity < 1.0:
		image = image.duplicate()
		for y in image.get_height():
			for x in image.get_width():
				var pixel := image.get_pixel(x, y)
				if pixel.a > 0.0:
					var color := pixel.lerp(tint, tint.a)
					color.a = pixel.a * opacity
					image.set_pixel(x, y, color)
	canvas.blend_rect(image, Rect2i(Vector2i.ZERO, rect.size), rect.position)
