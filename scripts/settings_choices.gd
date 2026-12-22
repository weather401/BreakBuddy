extends HBoxContainer
## Each option is a real keyboard-focusable button. Programmatic changes stay silent.

const Resident := preload("res://scripts/resident_art.gd")
const Pets := preload("res://scripts/pet_art.gd")
const Themes := preload("res://scripts/room_theme.gd")

signal item_selected(index: int)

var selected := -1
var buttons: Array[Button] = []
var _group := ButtonGroup.new()


func _init(labels: Array, change: Callable, height := 34) -> void:
	add_theme_constant_override("separation", 8)
	for index in labels.size():
		var option := Button.new()
		option.text = labels[index]
		option.custom_minimum_size.y = height
		option.theme_type_variation = &"ChoiceButton"
		option.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		option.toggle_mode = true
		option.button_group = _group
		option.pressed.connect(_choose.bind(index))
		option.expand_icon = true
		option.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		option.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		if height > 40:
			option.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
			option.draw.connect(_draw_mark.bind(option))
		add_child(option)
		buttons.append(option)
	item_selected.connect(change)


func _draw_mark(option: Button) -> void:
	if not option.button_pressed:
		return
	var center := Vector2(option.size.x - 11, 11)
	var color := option.get_theme_color("font_pressed_color")
	option.draw_circle(center, 7, color, true, -1, true)
	var tick := PackedVector2Array([center + Vector2(-3, 0), center + Vector2(-1, 2), center + Vector2(3, -2)])
	option.draw_polyline(tick, option.get_theme_stylebox("pressed").bg_color, 1.6, true)


func _choose(index: int) -> void:
	if selected != index:
		select(index)
		item_selected.emit(index)


func select(index: int) -> void:
	selected = index
	for i in buttons.size():
		buttons[i].set_pressed_no_signal(i == index)


# Keep only the small icons when the settings window is hidden.
static var _portraits: Array[Texture2D] = []
static var _pets: Array[Texture2D] = []


static func portrait(character: int) -> Texture2D:
	if _portraits.is_empty():
		for row in Resident.DEPTH_WALK:
			var front: AtlasTexture = row[0]
			var width := mini(front.get_width(), front.get_height())
			_portraits.append(ImageTexture.create_from_image(front.get_image().get_region(Rect2i(0, 0, width, width))))
		Resident.DEPTH_WALK = []
	return _portraits[character]


# Identical canvas proportions keep Button captions on one baseline.
const PET_CANVAS := Vector2i(156, 120)


static func pet(index: int) -> Texture2D:
	if _pets.is_empty():
		var pair := Image.create(PET_CANVAS.x, PET_CANVAS.y, false, Image.FORMAT_RGBA8)
		for i in 2:
			var actor: Image = Pets.STILL[i][Pets.Frame.LOOK].get_image()
			actor.convert(Image.FORMAT_RGBA8)
			actor = actor.get_region(actor.get_used_rect())
			var single := Image.create(PET_CANVAS.x, PET_CANVAS.y, false, Image.FORMAT_RGBA8)
			_place_pet(single, actor, 78, 111, 116 if i == 0 else 132)
			_pets.append(ImageTexture.create_from_image(single))
			_place_pet(pair, actor, 41 if i == 0 else 112, 108, 82 if i == 0 else 88)
		_pets.append(ImageTexture.create_from_image(pair))
		Pets.STILL = []
	return _pets[index]


static func _place_pet(canvas: Image, actor: Image, center: int, bottom: int, width: int) -> void:
	var height := roundi(float(width) * actor.get_height() / actor.get_width())
	actor.resize(width, height, Image.INTERPOLATE_LANCZOS)
	canvas.blend_rect(actor, Rect2i(Vector2i.ZERO, actor.get_size()), Vector2i(center - width / 2, bottom - height))


static func no_pet(dark: bool) -> Texture2D:
	var svg := '''<svg xmlns="http://www.w3.org/2000/svg" width="156" height="120">
	<g fill="%s">
	<ellipse cx="44" cy="57" rx="8" ry="11" transform="rotate(-24 44 57)"/>
	<ellipse cx="62" cy="42" rx="9" ry="12"/>
	<ellipse cx="84" cy="42" rx="9" ry="12"/>
	<ellipse cx="102" cy="57" rx="8" ry="11" transform="rotate(24 102 57)"/>
	<path d="M73 58 C62 58 48 75 48 84 Q49 98 64 94 Q73 90 82 94 Q97 98 98 84 C98 75 84 58 73 58Z"/>
	</g>
	<circle cx="101" cy="88" r="17" fill="#fff5df" stroke="#b6794d" stroke-width="4"/>
	<path d="M93 88H109" stroke="#92552e" stroke-width="5" stroke-linecap="round"/>
	</svg>'''
	var icon := Image.new()
	icon.load_svg_from_string(svg % ("#a0bcaf" if dark else "#68887b"))
	return ImageTexture.create_from_image(icon)


# The offline sheets contain five periods, first plain then decorated. Only load
# the selected combinations. No second Room or live viewport runs in Settings.
static func scene(style: int, layout: int, actor: int, pets: int, period: int, decorated: bool) -> AtlasTexture:
	var path := "res://art/settings/scene_%d%d%d%d.png" % [
		style, layout, actor, pets if style == Themes.Style.APARTMENT else 0]
	var frame := AtlasTexture.new()
	frame.atlas = load(path)
	var tile := frame.atlas.get_size() / Vector2(5, 2)
	frame.region = Rect2(tile * Vector2(period, int(decorated)), tile)
	frame.filter_clip = true
	return frame


static func preview(height: int) -> TextureRect:
	var view := TextureRect.new()
	view.custom_minimum_size.y = height
	view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	view.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	view.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	return view
