class_name GrowthSystem
extends RefCounted
## Natural growth: every 100 in-game days IF the healthy routine held
## (locked). All eligible regions +1 level per event. 12 levels total;
## natural growth stops at 10; levels 11-12 carry penalties and are only
## reachable via potions (see ASSUMPTIONS). Regions under unwanted growth
## are excluded from ordinary natural growth (locked).

const MAX_LEVEL := 12
const NATURAL_CAP := 10
const GROWTH_INTERVAL_DAYS := 100
const REGIONS := ["body", "chest", "hips", "height", "tail"]

var levels: Dictionary = {}  # region -> int (0..12)
var days_since_growth: int = 0
var healthy_days_in_window: int = 0
var unwanted_regions: Dictionary = {}  # region -> {"deadline_day": int, "level": int}
var current_day: int = 1

func _init() -> void:
	for region in REGIONS:
		levels[region] = 0

## Call once per in-game day with whether the day counted as healthy.
## Returns true when a natural growth event fired.
func on_new_day(healthy: bool, day: int) -> bool:
	current_day = day
	days_since_growth += 1
	if healthy:
		healthy_days_in_window += 1
	if days_since_growth >= GROWTH_INTERVAL_DAYS:
		days_since_growth = 0
		var qualified: bool = healthy_days_in_window >= 80
		healthy_days_in_window = 0
		if qualified:
			apply_natural_growth()
			return true
	return false

func apply_natural_growth() -> void:
	for region in REGIONS:
		if unwanted_regions.has(region):
			continue
		var lvl: int = int(levels[region])
		if lvl < NATURAL_CAP:
			levels[region] = lvl + 1

## Immediate growth event (potion): +1 to every eligible region, may
## exceed the natural cap up to MAX_LEVEL.
func apply_immediate_growth() -> void:
	for region in REGIONS:
		if unwanted_regions.has(region):
			continue
		levels[region] = mini(MAX_LEVEL, int(levels[region]) + 1)

func apply_region_growth(region: String) -> bool:
	if not REGIONS.has(region) or unwanted_regions.has(region):
		return false
	levels[region] = mini(MAX_LEVEL, int(levels[region]) + 1)
	return true

func advance_timer(days: int) -> void:
	days_since_growth = maxi(0, days_since_growth - days)

## Penalty for levels 11-12: -10% speed/agility per level above 10.
func penalty_mult() -> float:
	var over := 0
	for region in REGIONS:
		over += maxi(0, int(levels[region]) - NATURAL_CAP)
	return maxf(0.5, 1.0 - 0.10 * over)

func add_unwanted_growth(region: String, day: int, deadline_days: int = 10) -> void:
	unwanted_regions[region] = {"deadline_day": day + deadline_days, "level": 1}

func cure_unwanted(region: String, day: int) -> bool:
	if not unwanted_regions.has(region):
		return false
	if day > int(unwanted_regions[region]["deadline_day"]):
		return false  # past deadline: permanent, ordinary cures fail
	unwanted_regions.erase(region)
	return true

func is_permanent_unwanted(region: String, day: int) -> bool:
	return unwanted_regions.has(region) and day > int(unwanted_regions[region]["deadline_day"])

func to_dict() -> Dictionary:
	return {"levels": levels, "days_since_growth": days_since_growth,
		"healthy_days_in_window": healthy_days_in_window,
		"unwanted_regions": unwanted_regions, "current_day": current_day}

func from_dict(d: Dictionary) -> void:
	for region in REGIONS:
		levels[region] = int(d.get("levels", {}).get(region, 0))
	days_since_growth = int(d.get("days_since_growth", 0))
	healthy_days_in_window = int(d.get("healthy_days_in_window", 0))
	unwanted_regions = d.get("unwanted_regions", {})
	current_day = int(d.get("current_day", 1))
