class_name GameTime
extends RefCounted
## In-game clock. Locked: 1 in-game day = 20 real minutes (1200 s).
## Month = 30 in-game days (assumption, see docs/dev/ASSUMPTIONS_AND_DECISIONS.md).
## Time scale cheat (pause / speed) is applied by TimeManager only.

const SECONDS_PER_DAY := 1200.0
const DAYS_PER_MONTH := 30
const DAY_START_HOUR := 6.0
const NIGHT_START_HOUR := 20.0

var day: int = 1
var seconds_into_day: float = DAY_START_HOUR * 3600.0  # day 1 starts 06:00

func advance(real_seconds: float) -> void:
	var game_seconds: float = real_seconds * (86400.0 / SECONDS_PER_DAY)
	seconds_into_day += game_seconds
	while seconds_into_day >= 86400.0:
		seconds_into_day -= 86400.0
		day += 1

func advance_days(days: int) -> void:
	day += days

func hour() -> float:
	return seconds_into_day / 3600.0

func is_night() -> bool:
	var h: float = hour()
	return h >= NIGHT_START_HOUR or h < DAY_START_HOUR

func month_index() -> int:
	return (day - 1) / DAYS_PER_MONTH

func time_string() -> String:
	var h: int = int(hour())
	var m: int = int(fmod(seconds_into_day, 3600.0) / 60.0)
	return "Day %d %02d:%02d" % [day, h, m]

func to_dict() -> Dictionary:
	return {"day": day, "seconds_into_day": seconds_into_day}

func from_dict(d: Dictionary) -> void:
	day = int(d.get("day", 1))
	seconds_into_day = float(d.get("seconds_into_day", DAY_START_HOUR * 3600.0))
