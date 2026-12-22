extends RefCounted
## Searches the bundled GeoNames index without loading the full catalog into memory.

const DATA_PATH := "res://data/weather/cities.bin"
const HEADER_SIZE := 8
const ENTRY_SIZE := 8
const RESULT_LIMIT := 16


static func search(query: String) -> Array[Dictionary]:
	var parts := query.replace("，", ",").split(",", true, 1)
	var key := _normalize(parts[0])
	var region := _normalize(parts[1]) if parts.size() > 1 else ""
	var results: Array[Dictionary] = []
	if key.is_empty():
		return results
	var file := FileAccess.open(DATA_PATH, FileAccess.READ)
	if file == null:
		return results
	var count := file.get_32()
	var city_table := file.get_32()
	var low := 0
	var high := count
	while low < high:
		var middle := (low + high) >> 1
		file.seek(HEADER_SIZE + ENTRY_SIZE * middle)
		file.seek(file.get_32())
		if file.get_pascal_string() < key:
			low = middle + 1
		else:
			high = middle
	var seen := {}
	for index in range(low, count):
		file.seek(HEADER_SIZE + ENTRY_SIZE * index)
		var name_offset := file.get_32()
		var city_offset := city_table + file.get_32()
		file.seek(name_offset)
		if not file.get_pascal_string().begins_with(key):
			break
		if seen.has(city_offset):
			continue
		seen[city_offset] = true
		file.seek(city_offset)
		var label := file.get_pascal_string()
		if not region.is_empty() and not _normalize(label.substr(label.find(",") + 1)).contains(region):
			continue
		var latitude := file.get_float()
		var longitude := file.get_float()
		results.append({"label": label, "point": Vector2(latitude, longitude)})
		if results.size() == RESULT_LIMIT:
			break
	return results


static func _normalize(value: String) -> String:
	return TextServerManager.get_primary_interface().strip_diacritics(value.strip_edges().to_lower())
