extends RefCounted
## Colors are separated from the furniture geometry so each period reuses its artwork.

enum Period { DAWN, DAY, DUSK, NIGHT, LATE }

const AUTO := 0
const LIGHTS_ON_HOUR := 16
const BEDTIME_HOUR := 22
const MORNING_HOUR := 5
const TITLES := ["跟随时间", "清晨", "白天", "傍晚", "夜间", "深夜"]
const PALETTES := [
	{
		"sky": Color("#746f91"), "horizon": Color("#dc9690"), "city": Color("#715c71"),
		"celestial": Color("#ffe0a2"), "wall": Color("#b8846b"), "wall_shadow": Color("#a47161"),
		"pool": Color("#ffac871e"), "lamp": Color("#e6b395"), "lamp_edge": Color("#f1c3a6"),
		"reflection": Color("#daada3"), "floor": Color("#ba8868"),
	},
	{
		"sky": Color("#75abba"), "horizon": Color("#b9d4bb"), "city": Color("#5f8790"),
		"celestial": Color("#fae8bd"), "wall": Color("#c39774"), "wall_shadow": Color("#b38363"),
		"pool": Color("#fff1b72a"), "lamp": Color("#c09f79"), "lamp_edge": Color("#d2b58e"),
		"reflection": Color("#a2c7c4"), "floor": Color("#c3946d"),
	},
	{
		"sky": Color("#725d82"), "horizon": Color("#c68173"), "city": Color("#665369"),
		"celestial": Color("#ffc48d"), "wall": Color("#b77d60"), "wall_shadow": Color("#9c674e"),
		"pool": Color("#f6a05d49"), "lamp": Color("#e8a866"), "lamp_edge": Color("#ffd091"),
		"reflection": Color("#d4ac9a"), "floor": Color("#bb805a"),
	},
	{
		"sky": Color("#26344b"), "horizon": Color("#46536b"), "city": Color("#334157"),
		"celestial": Color("#f2c68d"), "wall": Color("#ac795f"), "wall_shadow": Color("#906651"),
		"pool": Color("#f4ae7b42"), "lamp": Color("#f6c986"), "lamp_edge": Color("#ffe0a2"),
		"reflection": Color("#8eb2bd"), "floor": Color("#af7857"),
	},
]


static func period_for_hour(hour: int, minute := 0) -> Period:
	if hour >= MORNING_HOUR and hour < 8:
		return Period.DAWN
	if hour >= 8 and hour < LIGHTS_ON_HOUR:
		return Period.DAY
	if hour >= LIGHTS_ON_HOUR and hour * 60 + minute < 18 * 60 + 30:
		return Period.DUSK
	return Period.LATE if hour >= 23 or hour < MORNING_HOUR else Period.NIGHT


static func resolve(mode: int, local_hour: int, minute := 0) -> Period:
	if mode <= AUTO or mode >= TITLES.size():
		return period_for_hour(local_hour, minute)
	return (mode - 1) as Period


static func lamp_period(period: Period) -> bool:
	return period == Period.DUSK or is_night(period)


static func is_night(period: int) -> bool:
	return period in [Period.NIGHT, Period.LATE]


static func art_index(period: int) -> int:
	# Midnight shares the city geometry with night, with its own lighting.
	return mini(period, Period.NIGHT)


static func bedtime(local_hour: int) -> bool:
	return local_hour >= BEDTIME_HOUR or local_hour < MORNING_HOUR
