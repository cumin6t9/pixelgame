extends Node
## Autoload: in-game clock. 1 in-game day = 20 real minutes (locked).
## Normal play is continuous real-time; pause / speed-up exist ONLY via
## the cheat/creative menu (locked) — `set_time_scale` / `set_paused`.

signal day_changed(new_day: int)
signal hour_changed(hour: float)

var clock := GameTime.new()
var time_scale: float = 1.0
var cheat_paused: bool = false
var _last_day: int = 1
var _last_hour: int = 6

func _process(delta: float) -> void:
	if cheat_paused:
		return
	clock.advance(delta * time_scale)
	if clock.day != _last_day:
		_last_day = clock.day
		day_changed.emit(clock.day)
	var h: int = int(clock.hour())
	if h != _last_hour:
		_last_hour = h
		hour_changed.emit(clock.hour())

## Cheat/creative menu only.
func set_time_scale(scale: float) -> void:
	time_scale = clampf(scale, 0.0, 8.0)

func set_paused(paused: bool) -> void:
	cheat_paused = paused

func is_night() -> bool:
	return clock.is_night()
