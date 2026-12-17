class_name StatusEffects
extends RefCounted
## Status effects. Arousal is an ABSTRACT gameplay status only
## (doc §19): speed -10%, encounter +40% in forest/field, social
## standing down, movement change; distraction/deception only vs
## hostile actors, never ordinary NPCs. No explicit content anywhere.

const EFFECTS := {
	"weakness": {"stat": "strength", "mult": 0.7},
	"slowness": {"stat": "speed", "mult": 0.7},
	"fatigue": {"stat": "all", "mult": 0.85},
	"dizziness": {"stat": "reaction", "mult": 0.6},
	"blackout": {"stat": "vision", "mult": 0.3},
	"poison": {"stat": "health_drain", "mult": 1.0},
	"arousal": {"stat": "speed", "mult": 0.9},
}

# active: effect_id -> {"days_left": float, "severity": int}
var active: Dictionary = {}

func add(effect_id: String, days: float, severity: int = 1) -> bool:
	if not EFFECTS.has(effect_id):
		return false
	active[effect_id] = {"days_left": days, "severity": severity}
	return true

func remove(effect_id: String) -> void:
	active.erase(effect_id)

func has(effect_id: String) -> bool:
	return active.has(effect_id)

func tick(days: float) -> void:
	for effect_id in active.keys():
		active[effect_id]["days_left"] = float(active[effect_id]["days_left"]) - days
		if float(active[effect_id]["days_left"]) <= 0.0:
			active.erase(effect_id)

## Apply all active effects to stats. Returns encounter/social modifiers.
func apply_to_stats(stats: CharacterStats) -> Dictionary:
	var encounter_mult := 1.0
	var social_mod := 0
	for effect_id in active:
		match effect_id:
			"weakness":
				stats.add_penalty("status_weakness", "strength", 0.7)
			"slowness":
				stats.add_penalty("status_slowness", "speed", 0.7)
			"fatigue":
				for s in ["strength", "speed", "agility", "reaction"]:
					stats.add_penalty("status_fatigue", s, 0.85)
			"dizziness":
				stats.add_penalty("status_dizziness", "reaction", 0.6)
			"arousal":
				stats.add_penalty("status_arousal", "speed", 0.9)
				encounter_mult = 1.4  # +40% in forest/field (doc §18/§19)
				social_mod = -1
	return {"encounter_mult": encounter_mult, "social_mod": social_mod}

func clear_penalties(stats: CharacterStats) -> void:
	for source in ["status_weakness", "status_slowness", "status_fatigue",
			"status_dizziness", "status_arousal"]:
		for s in ["strength", "speed", "agility", "reaction"]:
			stats.remove_penalty(source, s)

func to_dict() -> Dictionary:
	return {"active": active}

func from_dict(d: Dictionary) -> void:
	active = d.get("active", {})
