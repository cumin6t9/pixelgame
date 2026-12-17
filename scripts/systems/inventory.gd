class_name Inventory
extends RefCounted
## Strict weight limit + slot limit. Speed falls with weight (handled by
## the player via weight_ratio()). SCP-686 permanently occupies 1 slot
## once acquired (Curse of Binding) and can never be removed.
## Starting kit: small waist bag (6 slots) + 2 leg weapon attachments.

const START_SLOTS := 6
const MAX_WEAPON_ATTACHMENTS := 2

var slots_used: int = 0  # computed from entries; kept in sync by helpers
var max_slots: int = START_SLOTS
var max_weight_bonus_kg: float = 0.0
# entries: item_id -> count. Weapons/bags are non-stackable: count is 1 each
# but keyed uniquely by instance id ("iron_sword#1") — see add_item.
var entries: Dictionary = {}
var weapons: Array = []  # item_ids on leg attachments
var has_scp686: bool = false
var concealed_coins: int = 0
var concealed_jewelry: Array = []
var has_concealed_pouch: bool = false
# Home chest storage (separate from carried inventory).
var chest: Dictionary = {}

func _instance_key(item_id: String) -> String:
	var n := 1
	while entries.has("%s#%d" % [item_id, n]):
		n += 1
	return "%s#%d" % [item_id, n]

func used_slots() -> int:
	var n := 0
	for key in entries:
		n += int(entries[key])
	if has_scp686:
		n += 1
	return n

func total_weight_kg() -> float:
	var w := 0.0
	for key in entries:
		var base_id: String = key.split("#")[0]
		var def: Dictionary = ItemDatabase.get_item(base_id)
		w += float(def.get("weight_kg", 0.0)) * int(entries[key])
	if has_scp686:
		w += float(ItemDatabase.get_item("scp686").get("weight_kg", 1.0))
	return w

func max_weight_kg(stats: CharacterStats) -> float:
	return stats.carry_capacity_kg() + max_weight_bonus_kg

func weight_ratio(stats: CharacterStats) -> float:
	var cap: float = max_weight_kg(stats)
	if cap <= 0.0:
		return 1.0
	return total_weight_kg() / cap

func can_add(item_id: String, count: int, stats: CharacterStats) -> Dictionary:
	var def: Dictionary = ItemDatabase.get_item(item_id)
	if def.is_empty():
		return {"ok": false, "reason": "unknown_item"}
	if used_slots() + count > max_slots:
		return {"ok": false, "reason": "no_slots"}
	if total_weight_kg() + float(def.get("weight_kg", 0.0)) * count > max_weight_kg(stats):
		return {"ok": false, "reason": "too_heavy"}
	return {"ok": true}

func add_item(item_id: String, count: int, stats: CharacterStats) -> Dictionary:
	var check: Dictionary = can_add(item_id, count, stats)
	if not bool(check.get("ok", false)):
		return check
	var def: Dictionary = ItemDatabase.get_item(item_id)
	if bool(def.get("stackable", false)):
		entries[item_id] = int(entries.get(item_id, 0)) + count
	else:
		for i in range(count):
			entries[_instance_key(item_id)] = 1
	return {"ok": true}

func count_of(item_id: String) -> int:
	var n := 0
	for key in entries:
		if key == item_id or key.begins_with(item_id + "#"):
			n += int(entries[key])
	return n

func remove_item(item_id: String, count: int) -> bool:
	# SCP-686 can never be removed.
	if item_id == "scp686":
		return false
	var remaining: int = count
	for key in entries.keys():
		if remaining <= 0:
			break
		if key == item_id or key.begins_with(item_id + "#"):
			var have: int = int(entries[key])
			if have <= remaining:
				entries.erase(key)
				remaining -= have
			else:
				entries[key] = have - remaining
				remaining = 0
	return remaining == 0

func acquire_scp686() -> bool:
	if has_scp686:
		return false
	has_scp686 = true
	return true

## Called when SCP-686 is consumed; the bottle stays (never-ending drink).
func has_bound_scp686() -> bool:
	return has_scp686

func equip_weapon(item_id: String, stats: CharacterStats) -> Dictionary:
	if weapons.size() >= MAX_WEAPON_ATTACHMENTS:
		return {"ok": false, "reason": "attachments_full"}
	if count_of(item_id) <= 0:
		return {"ok": false, "reason": "not_carried"}
	weapons.append(item_id)
	return {"ok": true}

func equip_bag(item_id: String) -> Dictionary:
	var def: Dictionary = ItemDatabase.get_item(item_id)
	if def.get("kind", "") != "bag":
		return {"ok": false, "reason": "not_a_bag"}
	max_slots += int(def.get("extra_slots", 0))
	max_weight_bonus_kg += float(def.get("extra_kg", 0.0))
	remove_item(item_id, 1)
	return {"ok": true}

func store_in_chest(item_id: String, count: int) -> bool:
	if not remove_item(item_id, count):
		return false
	chest[item_id] = int(chest.get(item_id, 0)) + count
	return true

func take_from_chest(item_id: String, count: int, stats: CharacterStats) -> bool:
	if int(chest.get(item_id, 0)) < count:
		return false
	var check: Dictionary = can_add(item_id, count, stats)
	if not bool(check.get("ok", false)):
		return false
	chest[item_id] = int(chest[item_id]) - count
	if int(chest[item_id]) <= 0:
		chest.erase(item_id)
	add_item(item_id, count, stats)
	return true

func to_dict() -> Dictionary:
	return {
		"entries": entries, "weapons": weapons, "has_scp686": has_scp686,
		"max_slots": max_slots, "max_weight_bonus_kg": max_weight_bonus_kg,
		"concealed_coins": concealed_coins,
		"concealed_jewelry": concealed_jewelry,
		"has_concealed_pouch": has_concealed_pouch, "chest": chest,
	}

func from_dict(d: Dictionary) -> void:
	entries = d.get("entries", {})
	weapons = d.get("weapons", [])
	has_scp686 = bool(d.get("has_scp686", false))
	max_slots = int(d.get("max_slots", START_SLOTS))
	max_weight_bonus_kg = float(d.get("max_weight_bonus_kg", 0.0))
	concealed_coins = int(d.get("concealed_coins", 0))
	concealed_jewelry = d.get("concealed_jewelry", [])
	has_concealed_pouch = bool(d.get("has_concealed_pouch", false))
	chest = d.get("chest", {})
