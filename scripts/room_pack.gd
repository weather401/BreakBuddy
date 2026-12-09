class_name IdleRoomWallPack
extends RefCounted
## Version 1 imports a transparent PNG confined to the room's back wall.

const STORAGE := "user://room_wall_pack.json"
const VERSION := 1
const MAX_MANIFEST_BYTES := 12 * 1024
const MAX_PNG_BYTES := 512 * 1024
const MAX_SAVED_BYTES := 720 * 1024
const WALL := Rect2i(14, 12, 228, 51)
const PNG_HEADER := [137, 80, 78, 71, 13, 10, 26, 10]

var title: String
var origin: Vector2i
var image: Image
var _bytes: PackedByteArray


static func import_manifest(path: String) -> IdleRoomWallPack:
	var field: Variant = _read_json(path, MAX_MANIFEST_BYTES)
	if not field is Dictionary:
		return null
	var filename: Variant = field.get("png")
	if not filename is String or not filename.ends_with(".png") or filename.contains("/") or (
			filename.contains("\\") or filename.contains(":") or filename.begins_with(".")):
		return null
	var directory := DirAccess.open(path.get_base_dir())
	if directory == null or directory.is_link(path.get_file()) or directory.is_link(filename):
		return null
	var bytes := _read_file(path.get_base_dir().path_join(filename), MAX_PNG_BYTES)
	return _decode(field, bytes)


static func load_saved(path := STORAGE) -> IdleRoomWallPack:
	var value: Variant = _read_json(path, MAX_SAVED_BYTES)
	if not value is Dictionary or not value.get("data") is String:
		return null
	return _decode(value, Marshalls.base64_to_raw(value.data))


func save(path := STORAGE) -> Error:
	var temporary := path + ".tmp"
	var file := FileAccess.open(temporary, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_string(JSON.stringify({"version": VERSION, "name": title, "x": origin.x,
		"y": origin.y, "data": Marshalls.raw_to_base64(_bytes)}))
	var result := file.get_error()
	file.close()
	return DirAccess.rename_absolute(temporary, path) if result == OK else result


static func _decode(field: Dictionary, bytes: PackedByteArray) -> IdleRoomWallPack:
	if field.get("version") != VERSION or not field.get("name") is String:
		return null
	var name: String = field.name.strip_edges()
	var x: Variant = field.get("x")
	var y: Variant = field.get("y")
	if name.is_empty() or name.length() > 36 or not _integer(x) or not _integer(y):
		return null
	if not WALL.has_point(Vector2i(int(x), int(y))):
		return null
	var offset := Vector2i(int(x), int(y))
	if bytes.size() < 33 or bytes.size() > MAX_PNG_BYTES or bytes.slice(0, 8) != PackedByteArray(PNG_HEADER):
		return null
	if bytes.slice(12, 16).get_string_from_ascii() != "IHDR":
		return null
	var width := _read_uint32(bytes, 16)
	var height := _read_uint32(bytes, 20)
	if width < 1 or height < 1 or width > WALL.size.x or height > WALL.size.y:
		return null
	var dimensions := Vector2i(width, height)
	if not WALL.encloses(Rect2i(offset, dimensions)):
		return null
	var sprite := Image.new()
	if sprite.load_png_from_buffer(bytes) != OK or sprite.get_size() != dimensions:
		return null
	sprite.convert(Image.FORMAT_RGBA8)
	var result := IdleRoomWallPack.new()
	result.title = name
	result.origin = offset
	result.image = sprite
	result._bytes = bytes
	return result


static func _integer(value: Variant) -> bool:
	return (value is int or value is float) and is_finite(float(value)) and (
		value >= -1024 and value <= 1024 and float(value) == floorf(float(value)))


static func _read_uint32(bytes: PackedByteArray, offset: int) -> int:
	return (bytes[offset] << 24) | (bytes[offset + 1] << 16) | (bytes[offset + 2] << 8) | bytes[offset + 3]


static func _read_json(path: String, limit: int) -> Variant:
	var parser := JSON.new()
	var content := _read_file(path, limit)
	return parser.data if not content.is_empty() and parser.parse(content.get_string_from_utf8()) == OK else null


static func _read_file(path: String, limit: int) -> PackedByteArray:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null or file.get_length() > limit:
		return PackedByteArray()
	return file.get_buffer(file.get_length())
