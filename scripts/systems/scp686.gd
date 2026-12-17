class_name SCP686
extends RefCounted
## SCP-686, implemented exactly as documented (doc §8). No embellishment.
## - Carrying alone does nothing; consumption triggers the condition.
## - Curse of Binding: once in inventory it can never be removed and
##   permanently occupies 1 slot (enforced by Inventory).
## - Symptoms appear gradually over ~2-3 in-game days; once fully appeared
##   a symptom never goes away; condition cannot be reversed medically.
## - Once per 30-day window consumption does NOT increase deterioration;
##   more frequent consumption causes permanent irreversible deterioration.
## - Deterioration: shorter symptom intervals, more severe symptoms,
##   potions progressively less effective, eventually no potion mitigates.
## - Worst stage: extreme limitation, may lose jobs, cannot adventure/work
##   effectively, may effectively become jobless; survival on SCP-686 alone
##   is possible but attributes stay at bare minimum.
## - Emergency drink: never-ending, bare-minimum nutrients.

const MAX_DETERIORATION := 5
const SYMPTOM_ONSET_DAYS := 3
const MONTH_WINDOW_DAYS := 30  # assumption: window from first consumption
const MITIGATION_PER_LEVEL := 0.2

var acquired: bool = false
var consumed: bool = false
var first_consumption_day: int = -1
var last_consumption_day: int = -1
var consumptions_in_window: int = 0
var window_start_day: int = -1
var deterioration: int = 0
var onset_days_elapsed: int = 0
var symptoms: Array = []  # fully-appeared symptoms; never removed
var symptom_recurrence_days: float = 7.0

const INITIAL_SYMPTOMS := ["lactation", "periodic_growth", "arousal_episodes"]

func acquire() -> void:
	acquired = true

## Drink SCP-686. Returns a dict describing what happened.
## `day` is the current in-game day.
func consume(day: int, survival: SurvivalState) -> Dictionary:
	if not acquired:
		return {"ok": false, "reason": "not_acquired"}
	# Emergency-drink nutrition: bare minimum only, always available.
	survival.hunger = minf(SurvivalState.MAX_NEED, survival.hunger + 5.0)
	survival.hydration = minf(SurvivalState.MAX_NEED, survival.hydration + 15.0)
	if window_start_day < 0 or day - window_start_day >= MONTH_WINDOW_DAYS:
		window_start_day = day
		consumptions_in_window = 0
	consumptions_in_window += 1
	last_consumption_day = day
	var worsened := false
	if not consumed:
		consumed = true
		first_consumption_day = day
		onset_days_elapsed = 0
	elif consumptions_in_window > 1:
		# More than once per monthly window: permanent deterioration.
		deterioration = mini(MAX_DETERIORATION, deterioration + 1)
		symptom_recurrence_days = maxf(1.0, 7.0 - deterioration * 1.2)
		worsened = true
	return {"ok": true, "first_time": first_consumption_day == day,
		"deterioration": deterioration, "worsened": worsened}

## Advance one in-game day; symptoms appear gradually over ~2-3 days.
func on_new_day(_day: int) -> void:
	if not consumed:
		return
	if onset_days_elapsed < SYMPTOM_ONSET_DAYS:
		onset_days_elapsed += 1
		# One more initial symptom fully appears per day.
		var idx: int = onset_days_elapsed - 1
		if idx < INITIAL_SYMPTOMS.size() and not symptoms.has(INITIAL_SYMPTOMS[idx]):
			symptoms.append(INITIAL_SYMPTOMS[idx])

## Potion mitigation factor at the current deterioration level.
## 1.0 at level 0, falling 20% per level, 0.0 at level 5.
func potion_mitigation() -> float:
	return maxf(0.0, 1.0 - MITIGATION_PER_LEVEL * deterioration)

func is_worst_stage() -> bool:
	return deterioration >= MAX_DETERIORATION

## Movement multiplier from the condition (worst stage: extremely limited).
func movement_mult() -> float:
	if not consumed:
		return 1.0
	if is_worst_stage():
		return 0.25
	return 1.0 - 0.1 * deterioration - (0.05 if symptoms.size() > 0 else 0.0)

## Can the character still work a given job? Worst stage: no NPC-facing
## work and no adventuring (doc §8.5/§8.6). No concrete low-movement
## no-NPC job exists yet (deferred), so this is false at worst stage.
func can_work() -> bool:
	return not is_worst_stage()

func to_dict() -> Dictionary:
	return {
		"acquired": acquired, "consumed": consumed,
		"first_consumption_day": first_consumption_day,
		"last_consumption_day": last_consumption_day,
		"consumptions_in_window": consumptions_in_window,
		"window_start_day": window_start_day,
		"deterioration": deterioration,
		"onset_days_elapsed": onset_days_elapsed,
		"symptoms": symptoms,
		"symptom_recurrence_days": symptom_recurrence_days,
	}

func from_dict(d: Dictionary) -> void:
	acquired = bool(d.get("acquired", false))
	consumed = bool(d.get("consumed", false))
	first_consumption_day = int(d.get("first_consumption_day", -1))
	last_consumption_day = int(d.get("last_consumption_day", -1))
	consumptions_in_window = int(d.get("consumptions_in_window", 0))
	window_start_day = int(d.get("window_start_day", -1))
	deterioration = int(d.get("deterioration", 0))
	onset_days_elapsed = int(d.get("onset_days_elapsed", 0))
	symptoms = d.get("symptoms", [])
	symptom_recurrence_days = float(d.get("symptom_recurrence_days", 7.0))
