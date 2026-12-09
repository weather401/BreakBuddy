extends RefCounted
## Keeps recent desktop-pet state transitions in memory for the current local day.

const LIMIT := 10

var _day := ""
var _entries: Array[Dictionary] = []


func observe(title: String, local_time: Dictionary) -> bool:
	var day := "%04d-%02d-%02d" % [local_time.year, local_time.month, local_time.day]
	if day != _day:
		_day = day
		_entries.clear()
	if not _entries.is_empty() and _entries.back().title == title:
		return false
	_entries.append({"title": title, "minute": local_time.hour * 60 + local_time.minute})
	if _entries.size() > LIMIT:
		_entries.pop_front()
	return true


func entries() -> Array[Dictionary]:
	return _entries.duplicate(true)
