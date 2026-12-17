class_name SurvivalState
extends RefCounted
## Health / hunger / hydration / sleep. Thresholds are the doc's:
## water 80% choke-safe, 60% warning, <20% dehydration risk in hot regions.
## Choking: 5% death chance is read as conditional on a choke event
## (see docs/dev/ASSUMPTIONS_AND_DECISIONS.md / docs/dev/DEFERRED_FEATURES.md §2).

const MAX_HEALTH := 100.0
const MAX_NEED := 100.0
const FORCED_SLEEP_DAYS := 3
const RECOVERY_DAYS := 5
const HOT_DRAIN_MULT := 1.5
# Hunger 100->0 in ~3 in-game days; hydration 100->0 in ~2 in-game days.
# Rates are per in-game day, applied via tick(real_seconds).
const HUNGER_PER_DAY := 100.0 / 3.0
const HYDRATION_PER_DAY := 100.0 / 2.0
# Damage-over-time (added 2026-12-09 so the status panel is truthful):
# poison drains 2 HP per in-game hour = 48 HP/day (matches the rate
# already recorded in docs/dev/ASSUMPTIONS_AND_DECISIONS.md, Status effects);
# bleeding drains 10 HP/day per severity level (sev 1 = 10, sev 3 = 30).
# Both can kill at low health (doc §6/§19). Poison is cleared by a cure
# potion or the clinic; bleeding is stopped by a healing potion, the
# clinic, or the cheat menu. See docs/dev/ASSUMPTIONS_AND_DECISIONS.md.
const POISON_HP_PER_DAY := 48.0
const BLEED_HP_PER_DAY_PER_SEVERITY := 10.0

var health: float = MAX_HEALTH
var hunger: float = MAX_NEED
var hydration: float = MAX_NEED
var sanity: float = MAX_NEED
var carried_water_litres: float = 1.0  # starts with a half-full 2L bottle
var days_without_sleep: int = 0
var sleep_debt: float = 0.0  # 0..1 fraction of full recovery still owed
var bleeding_severity: int = 0  # 0 = not bleeding; 1-3 = bleeding
var dead: bool = false
var death_cause: String = ""
var last_choke: bool = false
var _rng := RandomNumberGenerator.new()

func _init() -> void:
	_rng.randomize()

func tick(real_seconds: float, hot_region: bool, stats: CharacterStats, poisoned: bool = false) -> void:
	if dead:
		return
	var days: float = real_seconds / GameTime.SECONDS_PER_DAY
	var drain_mult: float = HOT_DRAIN_MULT if hot_region else 1.0
	hunger = maxf(0.0, hunger - HUNGER_PER_DAY * days)
	hydration = maxf(0.0, hydration - HYDRATION_PER_DAY * days * drain_mult)
	# Starvation / dehydration damage.
	if hunger <= 0.0:
		health -= 5.0 * days
	if hydration <= 0.0:
		health -= 8.0 * days
	elif hydration < 20.0 and hot_region:
		health -= 2.0 * days  # prolonged dehydration in hot regions
	# Damage over time: poison (2 HP/hour) and bleeding (10 HP/day per
	# severity). Both can kill at low health.
	if poisoned:
		health -= POISON_HP_PER_DAY * days
	if bleeding_severity > 0:
		health -= BLEED_HP_PER_DAY_PER_SEVERITY * float(bleeding_severity) * days
	# Sleep deprivation erodes sanity and attributes (via stats penalties).
	if days_without_sleep > 0:
		sanity = maxf(0.0, sanity - 10.0 * days * days_without_sleep)
	# Slow regen only when fed, watered, and not poisoned/bleeding.
	if hunger > 30.0 and hydration > 30.0 and health > 0.0 and not poisoned and bleeding_severity <= 0:
		health = minf(MAX_HEALTH, health + 2.0 * days)
	_apply_sleep_penalties(stats)
	if health <= 0.0:
		if bleeding_severity > 0:
			_die("bleeding")
		elif poisoned:
			_die("poison")
		else:
			_die("starvation" if hunger <= 0.0 else "dehydration")

## Bleeding: severity 1-3. A new bleed never lowers an existing one.
func start_bleeding(severity: int) -> void:
	bleeding_severity = clampi(maxi(bleeding_severity, severity), 1, 3)

func stop_bleeding() -> void:
	bleeding_severity = 0

func _apply_sleep_penalties(stats: CharacterStats) -> void:
	if days_without_sleep >= 1:
		var mult: float = maxf(0.5, 1.0 - 0.1 * days_without_sleep)
		stats.add_penalty("sleep_debt", "strength", mult)
		stats.add_penalty("sleep_debt", "speed", mult)
		stats.add_penalty("sleep_debt", "agility", mult)
		stats.add_penalty("sleep_debt", "reaction", mult)
	else:
		for s in ["strength", "speed", "agility", "reaction"]:
			stats.remove_penalty("sleep_debt", s)

func needs_forced_sleep() -> bool:
	return days_without_sleep >= FORCED_SLEEP_DAYS

func is_healthy_today() -> bool:
	return hunger >= 50.0 and hydration >= 50.0 and days_without_sleep <= 1

## Eat one food item. `food`: {"dry": bool, "hunger": float,
## "hydration": float, "poisonous": bool}. Returns a result dict.
func eat(food: Dictionary) -> Dictionary:
	last_choke = false
	if dead:
		return {"ok": false, "reason": "dead"}
	if bool(food.get("poisonous", false)):
		health -= 15.0
		if health <= 0.0:
			_die("poison")
		return {"ok": true, "poisoned": true, "choked": false}
	# Choking rule: below 80% hydration, dry food can choke; wet never does.
	if bool(food.get("dry", true)) and hydration < 80.0:
		var choke_chance: float = (80.0 - hydration) / 80.0 * 0.25
		if _rng.randf() < choke_chance:
			last_choke = true
			var death_chance: float = 0.05 + (80.0 - hydration) / 80.0 * 0.15
			if _rng.randf() < death_chance:
				_die("choking")
				return {"ok": false, "choked": true, "died": true}
			health -= 10.0
			if health <= 0.0:
				_die("choking")
				return {"ok": false, "choked": true, "died": true}
			return {"ok": false, "choked": true, "died": false}
	# No overeating: hunger caps at 100, excess is simply wasted.
	hunger = minf(MAX_NEED, hunger + float(food.get("hunger", 10.0)))
	hydration = minf(MAX_NEED, hydration + float(food.get("hydration", 0.0)))
	return {"ok": true, "choked": false}

## Drink `litres` from carried water. 1 L restores 40 hydration.
func drink(litres: float) -> Dictionary:
	if carried_water_litres <= 0.0:
		return {"ok": false, "reason": "no_water"}
	var amount: float = minf(litres, carried_water_litres)
	carried_water_litres -= amount
	hydration = minf(MAX_NEED, hydration + amount * 40.0)
	return {"ok": true, "drank_litres": amount}

func add_water(litres: float) -> void:
	carried_water_litres += litres

## Sleep `hours` in-game hours. Returns rolled sleep events; GameState
## applies their consequences (theft, SCP-686 appearance, etc.).
## `scp686_chance` is the SCP-686 appearance chance the caller computed
## (design ruling 2026-12-09: outdoors only, 5% + 2% per 10 tiles deep,
## cap 25% — see GameState.scp686_chance_for). It is NEVER rolled when
## `safe_place` is true: safe sleep is exactly 0%, enforced here, not
## only in the caller, so a future caller passing a non-zero chance
## cannot reintroduce the old bug (safe sleep used to roll 5% too).
func sleep(hours: int, safe_place: bool, rng: RandomNumberGenerator, scp686_chance: float = 0.05) -> Dictionary:
	var events := {
		"scp686_appeared": false, "mysterious_potion": false,
		"thug_attack": false, "sneak_theft": false, "npc_concern": false,
	}
	if dead:
		return events
	days_without_sleep = 0
	# Recovery: each proper night repays 1/5 of the sleep debt (5 days total).
	sleep_debt = maxf(0.0, sleep_debt - 1.0 / RECOVERY_DAYS)
	sanity = minf(MAX_NEED, sanity + 20.0)
	if not safe_place:
		events["scp686_appeared"] = rng.randf() < scp686_chance
		events["mysterious_potion"] = rng.randf() < 0.10
		events["thug_attack"] = rng.randf() < 0.15
		events["sneak_theft"] = rng.randf() < 0.10
		events["npc_concern"] = rng.randf() < 0.50
	else:
		events["mysterious_potion"] = rng.randf() < 0.02
	return events

func new_day() -> void:
	days_without_sleep += 1
	if days_without_sleep > 0:
		sleep_debt = minf(1.0, sleep_debt + 0.2)

func hurt(amount: float, cause: String) -> void:
	if dead:
		return
	health -= amount
	if health <= 0.0:
		_die(cause)

func _die(cause: String) -> void:
	dead = true
	death_cause = cause
	health = 0.0

func to_dict() -> Dictionary:
	return {
		"health": health, "hunger": hunger, "hydration": hydration,
		"sanity": sanity, "carried_water_litres": carried_water_litres,
		"days_without_sleep": days_without_sleep, "sleep_debt": sleep_debt,
		"bleeding_severity": bleeding_severity,
		"dead": dead, "death_cause": death_cause,
	}

func from_dict(d: Dictionary) -> void:
	health = float(d.get("health", MAX_HEALTH))
	hunger = float(d.get("hunger", MAX_NEED))
	hydration = float(d.get("hydration", MAX_NEED))
	sanity = float(d.get("sanity", MAX_NEED))
	carried_water_litres = float(d.get("carried_water_litres", 1.0))
	days_without_sleep = int(d.get("days_without_sleep", 0))
	sleep_debt = float(d.get("sleep_debt", 0.0))
	bleeding_severity = clampi(int(d.get("bleeding_severity", 0)), 0, 3)
	dead = bool(d.get("dead", false))
	death_cause = String(d.get("death_cause", ""))
