class_name NPCSystem
extends RefCounted
## NPCs: schedules, respect, appearance/behaviour reactions, trade.
## Reputation is GLOBAL (locked decision): job progress improves standing
## everywhere. Poor reputation raises prices (Economy) and can mean
## refusal to trade here.

const REFUSE_BELOW_REPUTATION := -10
const CONCERN_REPUTATION_HIT := -1

# npc_id -> {"name":, "role":, "home":, "schedule": {hour: place}, "respect": int}
var npcs: Dictionary = {}

func _init() -> void:
	_add("baker_mara", "Mara", "baker", "bakery")
	_add("smith_bram", "Bram", "blacksmith", "smithy")
	_add("farmer_tess", "Tess", "farmer", "farm")
	_add("apothecary_ilen", "Ilen", "apothecary", "potion_shop")
	_add("shopkeeper_ren", "Ren", "shopkeeper", "general_store")
	_add("innkeeper_soll", "Soll", "innkeeper", "hotel")
	_add("doctor_vey", "Vey", "doctor", "clinic")
	_add("guard_kett", "Kett", "guard", "town_square")

func _add(npc_id: String, npc_name: String, role: String, home: String) -> void:
	npcs[npc_id] = {
		"id": npc_id, "name": npc_name, "role": role, "home": home,
		# Simple schedule: at home/shop during the day, at home at night.
		"schedule": {"day": home, "night": "home"},
		"respect": 0,
	}

func place_at(npc_id: String, hour: float) -> String:
	var npc: Dictionary = npcs.get(npc_id, {})
	if npc.is_empty():
		return "unknown"
	var sched: Dictionary = npc.get("schedule", {})
	if hour >= 6.0 and hour < 20.0:
		return String(sched.get("day", npc.get("home", "")))
	return String(sched.get("night", "home"))

## Reaction to the player. `visible_alteration` = noticeable growth level
## with no concealment; `concealed` = heavy/magical clothing hides it
## (appearance only — physical penalties remain, handled elsewhere).
## Returns {"respect_delta": int, "note": String}.
func react_to_player(npc_id: String, visible_alteration: bool,
		concealed: bool, modest: bool, sleeping_in_public: bool) -> Dictionary:
	var delta := 0
	var note := ""
	if sleeping_in_public:
		delta += CONCERN_REPUTATION_HIT
		note = "concerned to see you sleeping here"
	if visible_alteration and not concealed:
		delta -= 1
		note = "startled by your appearance"
	if modest:
		delta += 1
	if npcs.has(npc_id):
		npcs[npc_id]["respect"] = int(npcs[npc_id]["respect"]) + delta
	return {"respect_delta": delta, "note": note}

func will_trade(reputation: int) -> bool:
	return reputation >= REFUSE_BELOW_REPUTATION

func total_respect() -> int:
	var total := 0
	for npc_id in npcs:
		total += int(npcs[npc_id]["respect"])
	return total

func to_dict() -> Dictionary:
	return {"npcs": npcs}

func from_dict(d: Dictionary) -> void:
	for npc_id in d.get("npcs", {}):
		if npcs.has(npc_id):
			npcs[npc_id]["respect"] = int(d["npcs"][npc_id].get("respect", 0))
