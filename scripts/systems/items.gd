class_name ItemDatabase
extends RefCounted
## Static item definitions. Data only — no Node dependency.
## Item dict keys: id, name, kind, weight_kg, price, stackable,
## plus kind-specific keys (food: dry/hunger/hydration/poisonous;
## potion: effect; bag: extra_slots/extra_kg; weapon: damage).

const ITEMS := {
	"bread": {"id": "bread", "name": "Bread", "kind": "food", "weight_kg": 0.3,
		"price": 3, "stackable": true, "dry": true, "hunger": 25.0,
		"hydration": 0.0, "poisonous": false},
	"stew": {"id": "stew", "name": "Vegetable stew", "kind": "food", "weight_kg": 0.5,
		"price": 6, "stackable": true, "dry": false, "hunger": 35.0,
		"hydration": 15.0, "poisonous": false},
	"apple": {"id": "apple", "name": "Apple", "kind": "food", "weight_kg": 0.2,
		"price": 2, "stackable": true, "dry": false, "hunger": 12.0,
		"hydration": 8.0, "poisonous": false},
	"mushroom": {"id": "mushroom", "name": "Wild mushroom", "kind": "food",
		"weight_kg": 0.1, "price": 1, "stackable": true, "dry": true,
		"hunger": 8.0, "hydration": 0.0, "poisonous": true},
	"water_bottle": {"id": "water_bottle", "name": "Water bottle (2L)",
		"kind": "water", "weight_kg": 2.0, "price": 2, "stackable": true,
		"litres": 2.0},
	"potion_healing": {"id": "potion_healing", "name": "Healing potion",
		"kind": "potion", "weight_kg": 0.3, "price": 15, "stackable": true,
		"effect": "heal", "power": 40.0},
	"potion_growth_timer": {"id": "potion_growth_timer",
		"name": "Growth potion (timer)", "kind": "potion", "weight_kg": 0.3,
		"price": 40, "stackable": true, "effect": "growth_timer", "power": 20.0},
	"potion_growth_instant": {"id": "potion_growth_instant",
		"name": "Growth potion (immediate)", "kind": "potion", "weight_kg": 0.3,
		"price": 120, "stackable": true, "effect": "growth_instant", "power": 1.0},
	"potion_growth_region": {"id": "potion_growth_region",
		"name": "Growth potion (region)", "kind": "potion", "weight_kg": 0.3,
		"price": 80, "stackable": true, "effect": "growth_region", "power": 1.0},
	"potion_strength": {"id": "potion_strength", "name": "Strength potion",
		"kind": "potion", "weight_kg": 0.3, "price": 30, "stackable": true,
		"effect": "strength", "power": 5.0},
	"potion_speed": {"id": "potion_speed", "name": "Speed potion",
		"kind": "potion", "weight_kg": 0.3, "price": 30, "stackable": true,
		"effect": "speed", "power": 5.0},
	"potion_cure": {"id": "potion_cure", "name": "Cure potion (specific)",
		"kind": "potion", "weight_kg": 0.3, "price": 60, "stackable": true,
		"effect": "cure", "power": 1.0},
	"potion_mysterious": {"id": "potion_mysterious", "name": "Mysterious potion",
		"kind": "potion", "weight_kg": 0.3, "price": 10, "stackable": true,
		"effect": "mysterious", "power": 1.0},
	"potion_curse_weakness": {"id": "potion_curse_weakness",
		"name": "Curse potion (weakness)", "kind": "potion", "weight_kg": 0.3,
		"price": 5, "stackable": true, "effect": "curse_weakness", "power": 1.0},
	"scp686": {"id": "scp686", "name": "SCP-686", "kind": "scp686",
		"weight_kg": 1.0, "price": 0, "stackable": false, "bound": true},
	"wood": {"id": "wood", "name": "Wood", "kind": "resource", "weight_kg": 1.0,
		"price": 2, "stackable": true},
	"stone": {"id": "stone", "name": "Stone", "kind": "resource", "weight_kg": 2.0,
		"price": 2, "stackable": true},
	"coal": {"id": "coal", "name": "Coal", "kind": "resource", "weight_kg": 1.5,
		"price": 4, "stackable": true},
	"iron_ore": {"id": "iron_ore", "name": "Iron ore", "kind": "resource",
		"weight_kg": 2.5, "price": 6, "stackable": true},
	"stick": {"id": "stick", "name": "Wooden stick", "kind": "weapon",
		"weight_kg": 0.8, "price": 5, "stackable": false, "damage": 6.0},
	"iron_sword": {"id": "iron_sword", "name": "Iron sword", "kind": "weapon",
		"weight_kg": 2.0, "price": 80, "stackable": false, "damage": 14.0},
	"bag_small": {"id": "bag_small", "name": "Small satchel", "kind": "bag",
		"weight_kg": 0.5, "price": 40, "stackable": false,
		"extra_slots": 6, "extra_kg": 5.0},
	"bag_large": {"id": "bag_large", "name": "Large backpack", "kind": "bag",
		"weight_kg": 1.0, "price": 120, "stackable": false,
		"extra_slots": 12, "extra_kg": 15.0},
	"concealed_pouch": {"id": "concealed_pouch",
		"name": "Concealed valuables pouch", "kind": "accessory",
		"weight_kg": 0.1, "price": 150, "stackable": false,
		"max_coins": 50, "max_jewelry": 2},
	"jewelry_trinket": {"id": "jewelry_trinket", "name": "Silver trinket",
		"kind": "jewelry", "weight_kg": 0.1, "price": 60, "stackable": false},
}

static func get_item(item_id: String) -> Dictionary:
	return ITEMS.get(item_id, {})

static func has_item(item_id: String) -> bool:
	return ITEMS.has(item_id)

static func items_of_kind(kind: String) -> Array:
	var out: Array = []
	for key in ITEMS:
		if ITEMS[key]["kind"] == kind:
			out.append(ITEMS[key])
	return out
