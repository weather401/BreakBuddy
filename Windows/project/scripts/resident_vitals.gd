extends RefCounted
## Persistent mood / energy / focus that drifts with the current action and recovers on scene touches.

const ActivityTracker := preload("res://scripts/activity_tracker.gd")
const Activity := ActivityTracker.Activity

enum Touch { PET, BOWL, COWORKER, WINDOW, MUG, LAMP }

const DEFAULT := Vector3(80, 80, 80)
const WORKDAY_SECONDS := 8.0 * 60.0 * 60.0
## Workday costs before the low-value taper and background music modifier.
const WORKDAY_MOOD_COST := 12.0
const WORKDAY_ENERGY_COST := 28.0
const COOLDOWN_MS := 25000
const FOCUS_SOFT_CAP := 95.0
const MIN_MOOD := 60.0
const MIN_ENERGY := 35.0
const MIN_VALUES := Vector3(MIN_MOOD, MIN_ENERGY, 0.0)
const LOW_BAND := 20.0
## Keep some motion near the floor/ceiling so bars linger instead of slamming into rails.
const DRIFT_FLOOR := 0.28


var values := DEFAULT
var dirty := false
var _cooldowns := {}


func load_from(config: ConfigFile) -> void:
	var saved := Vector3(
		_load_value(config, "mood", DEFAULT.x),
		_load_value(config, "energy", DEFAULT.y),
		_load_value(config, "focus", DEFAULT.z))
	values = saved.max(MIN_VALUES)
	dirty = values != saved


static func _load_value(config: ConfigFile, key: String, fallback: float) -> float:
	var value: Variant = config.get_value("vitals", key, fallback)
	if (value is float or value is int) and is_finite(float(value)):
		return clampf(float(value), 0.0, 100.0)
	return fallback


func save_to(config: ConfigFile) -> void:
	config.set_value("vitals", "mood", values.x)
	config.set_value("vitals", "energy", values.y)
	config.set_value("vitals", "focus", values.z)


func displayed() -> Vector3i:
	return Vector3i(roundi(values.x), roundi(values.y), roundi(values.z))


func mood_label() -> String:
	## Composite read: stamina sets tiredness first, then mood supplies the tone.
	if values.y < 40.0:
		return "疲惫"
	if values.x < 70.0:
		return "平静"
	if values.x < 80.0:
		return "愉快"
	return "开心"


func tick(activity: int, dt: float, with_music := false) -> bool:
	var before := values
	var delta := _shaped_delta(_rate(activity) * dt, activity, with_music)
	values = (values + delta).clamp(MIN_VALUES, Vector3.ONE * 100.0)
	dirty = dirty or values != before
	return displayed() != Vector3i(roundi(before.x), roundi(before.y), roundi(before.z))


func apply_touch(kind: int) -> bool:
	var now := Time.get_ticks_msec()
	var last: int = int(_cooldowns.get(kind, -COOLDOWN_MS))
	if now - last < COOLDOWN_MS:
		return false
	_cooldowns[kind] = now
	var before := displayed()
	values = (values + _bump(kind)).clamp(Vector3.ZERO, Vector3.ONE * 100.0)
	var changed := displayed() != before
	if changed:
		dirty = true
	return changed


func _shaped_delta(delta: Vector3, activity: int, with_music: bool) -> Vector3:
	var shaped := Vector3(
		_soft_axis(delta.x, values.x),
		_soft_axis(delta.y, values.y),
		_soft_axis(delta.z, values.z))
	if shaped.x < 0.0:
		shaped.x *= clampf((values.x - MIN_MOOD) / LOW_BAND, 0.0, 1.0)
	if shaped.y < 0.0:
		shaped.y *= clampf((values.y - MIN_ENERGY) / LOW_BAND, 0.0, 1.0)
	if activity == Activity.WORK:
		if shaped.z > 0.0:
			if values.z >= FOCUS_SOFT_CAP:
				shaped.z = 0.0
			elif values.y < 40.0:
				# Once stamina is in the tired band, focus barely climbs.
				shaped.z *= 0.15
		if with_music and shaped.x < 0.0:
			# Background music softens the grind without erasing it.
			shaped.x *= 0.55
	return shaped


func _soft_axis(rate: float, current: float) -> float:
	## Drain slows near empty; recovery slows near full — keeps mid/low states readable.
	if rate < 0.0:
		return rate * (DRIFT_FLOOR + (1.0 - DRIFT_FLOOR) * current / 100.0)
	if rate > 0.0:
		return rate * (DRIFT_FLOOR + (1.0 - DRIFT_FLOOR) * (1.0 - current / 100.0))
	return 0.0


func _rate(activity: int) -> Vector3:
	## Points per second of the current activity.
	match activity:
		Activity.WORK:
			return Vector3(-WORKDAY_MOOD_COST / WORKDAY_SECONDS, -WORKDAY_ENERGY_COST / WORKDAY_SECONDS, 0.025)
		Activity.VIDEO:
			# Watching renews some energy while focus softens.
			return Vector3(0.026, 0.022, -0.025)
		Activity.GAME:
			# Play is more exciting and more draining than video.
			return Vector3(0.03, -0.025, -0.04)
		Activity.MUSIC:
			return Vector3(0.026, 0.028, -0.015)
		Activity.REST:
			# A real break mainly restores stamina.
			return Vector3(0.016, 0.088, -0.01)
		Activity.IDLE:
			# Zoning out lifts mood more than it restores stamina.
			return Vector3(0.032, 0.045, -0.008)
		Activity.SLEEP:
			return Vector3(0.012, 0.11, -0.025)
		_:
			return Vector3.ZERO


func _bump(kind: int) -> Vector3:
	match kind:
		Touch.PET:
			return Vector3(6.0, 2.0, 0.0)
		Touch.BOWL:
			return Vector3(4.0, 0.0, 0.0)
		Touch.COWORKER:
			return Vector3(5.0, 0.0, 0.0)
		Touch.WINDOW:
			return Vector3(3.0, 4.0, 0.0)
		Touch.MUG:
			return Vector3(0.0, 3.0, 0.0)
		Touch.LAMP:
			return Vector3(1.0, 0.0, 0.0)
		_:
			return Vector3.ZERO
