class_name CharacterStats
extends RefCounted
## Physical attributes. Job XP NEVER improves these (locked decision);
## they improve only via equipment, potions, and permanent upgrades.
## Growth levels 11-12 carry penalties (see growth.gd).

const BASE_STRENGTH := 10.0
const BASE_SPEED := 10.0
const BASE_AGILITY := 10.0
const BASE_REACTION := 10.0
const BASE_CARRY_KG := 15.0
const BASE_JUMP_MULT := 1.0

var strength: float = BASE_STRENGTH
var speed: float = BASE_SPEED
var agility: float = BASE_AGILITY
var reaction: float = BASE_REACTION
var jump_mult: float = BASE_JUMP_MULT
# Permanent upgrades / equipment bonuses, applied additively.
var bonus_strength: float = 0.0
var bonus_speed: float = 0.0
var bonus_agility: float = 0.0
var bonus_reaction: float = 0.0
var bonus_carry_kg: float = 0.0
# Multiplicative penalties from status effects / growth / sleep debt.
# Each entry: {"source": String, "stat": String, "mult": float}
var penalties: Array = []

func add_penalty(source: String, stat: String, mult: float) -> void:
	remove_penalty(source, stat)
	penalties.append({"source": source, "stat": stat, "mult": mult})

func remove_penalty(source: String, stat: String) -> void:
	for i in range(penalties.size() - 1, -1, -1):
		var p: Dictionary = penalties[i]
		if p["source"] == source and p["stat"] == stat:
			penalties.remove_at(i)

func _mult_for(stat: String) -> float:
	var m := 1.0
	for p in penalties:
		if p["stat"] == stat:
			m *= float(p["mult"])
	return m

func eff_strength() -> float:
	return maxf(1.0, (strength + bonus_strength) * _mult_for("strength"))

func eff_speed() -> float:
	return maxf(1.0, (speed + bonus_speed) * _mult_for("speed"))

func eff_agility() -> float:
	return maxf(1.0, (agility + bonus_agility) * _mult_for("agility"))

func eff_reaction() -> float:
	return maxf(1.0, (reaction + bonus_reaction) * _mult_for("reaction"))

func eff_jump_mult() -> float:
	return maxf(0.1, jump_mult * _mult_for("jump"))

func carry_capacity_kg() -> float:
	# Strength above 10 adds 0.5 kg per point; boosts add directly.
	var from_strength: float = maxf(0.0, eff_strength() - 10.0) * 0.5
	return BASE_CARRY_KG + from_strength + bonus_carry_kg

## Pixels/second at full speed, before weight/status modifiers.
func move_speed_px() -> float:
	return 40.0 + eff_speed() * 8.0

func to_dict() -> Dictionary:
	return {
		"strength": strength, "speed": speed, "agility": agility,
		"reaction": reaction, "jump_mult": jump_mult,
		"bonus_strength": bonus_strength, "bonus_speed": bonus_speed,
		"bonus_agility": bonus_agility, "bonus_reaction": bonus_reaction,
		"bonus_carry_kg": bonus_carry_kg,
	}

func from_dict(d: Dictionary) -> void:
	strength = float(d.get("strength", BASE_STRENGTH))
	speed = float(d.get("speed", BASE_SPEED))
	agility = float(d.get("agility", BASE_AGILITY))
	reaction = float(d.get("reaction", BASE_REACTION))
	jump_mult = float(d.get("jump_mult", BASE_JUMP_MULT))
	bonus_strength = float(d.get("bonus_strength", 0.0))
	bonus_speed = float(d.get("bonus_speed", 0.0))
	bonus_agility = float(d.get("bonus_agility", 0.0))
	bonus_reaction = float(d.get("bonus_reaction", 0.0))
	bonus_carry_kg = float(d.get("bonus_carry_kg", 0.0))
	penalties.clear()
