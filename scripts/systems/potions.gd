class_name PotionSystem
extends RefCounted
## Potions. The potion shop sells every type except SCP-686 (locked).
## Mysterious potion: random effect; sleep-obtained ones have a higher
## bad-effect chance (normal 40% bad / sleep-obtained 70% bad — assumption).

const NORMAL_BAD_CHANCE := 0.40
const SLEEP_BAD_CHANCE := 0.70
const BUFF_DURATION_DAYS := 1.0

const GOOD_EFFECTS := ["heal", "strength", "speed", "cure"]
const BAD_EFFECTS := ["weakness", "slowness", "fatigue", "dizziness", "poison"]

## Drink a potion by item id. Returns a result dict describing the effect.
## `context` provides the systems the effect touches; kept as a Dictionary
## of object refs so this class stays decoupled from GameState.
func drink(item_id: String, ctx: Dictionary, rng: RandomNumberGenerator) -> Dictionary:
	var def: Dictionary = ItemDatabase.get_item(item_id)
	var effect: String = String(def.get("effect", ""))
	match effect:
		"heal":
			var heal_amount: float = float(def.get("power", 40.0)) * _mitigation(ctx)
			ctx["survival"].health = minf(SurvivalState.MAX_HEALTH,
				ctx["survival"].health + heal_amount)
			# A healing potion also stops bleeding (see ASSUMPTIONS).
			ctx["survival"].stop_bleeding()
			return {"ok": true, "effect": "heal", "healed": heal_amount,
				"mitigation": _mitigation(ctx)}
		"strength":
			ctx["stats"].bonus_strength += float(def.get("power", 5.0))
			return {"ok": true, "effect": "strength"}
		"speed":
			ctx["stats"].bonus_speed += float(def.get("power", 5.0))
			return {"ok": true, "effect": "speed"}
		"growth_timer":
			ctx["growth"].advance_timer(int(def.get("power", 20.0)))
			return {"ok": true, "effect": "growth_timer"}
		"growth_instant":
			ctx["growth"].apply_immediate_growth()
			return {"ok": true, "effect": "growth_instant"}
		"growth_region":
			var region: String = String(ctx.get("growth_region", "body"))
			ctx["growth"].apply_region_growth(region)
			return {"ok": true, "effect": "growth_region", "region": region}
		"cure":
			# Cure is all-or-nothing, so only the 0.0 endpoint blocks it:
			# at worst stage no potion mitigates (doc §8.4). Intermediate
			# levels do not partially cure; doc §8.9 leaves per-effect
			# mapping open, so no finer scaling is invented here.
			if _mitigation(ctx) <= 0.0:
				return {"ok": true, "effect": "cure", "cured": false,
					"mitigation": 0.0, "blocked": "scp686_worst_stage"}
			var cured: bool = false
			for region in ctx["growth"].unwanted_regions.keys():
				if ctx["growth"].cure_unwanted(region, ctx["day"]):
					cured = true
			# A cure potion also clears poison and stops bleeding.
			if ctx["status"].has("poison"):
				ctx["status"].remove("poison")
				cured = true
			if int(ctx["survival"].bleeding_severity) > 0:
				ctx["survival"].stop_bleeding()
				cured = true
			return {"ok": true, "effect": "cure", "cured": cured,
				"mitigation": _mitigation(ctx)}
		"curse_weakness":
			ctx["status"].add("weakness", BUFF_DURATION_DAYS)
			return {"ok": true, "effect": "curse_weakness"}
		"mysterious":
			var from_sleep: bool = bool(ctx.get("mysterious_from_sleep", false))
			var bad_chance: float = SLEEP_BAD_CHANCE if from_sleep else NORMAL_BAD_CHANCE
			var is_bad: bool = rng.randf() < bad_chance
			var pool: Array = BAD_EFFECTS if is_bad else GOOD_EFFECTS
			var picked: String = pool[rng.randi_range(0, pool.size() - 1)]
			_apply_named(picked, ctx)
			return {"ok": true, "effect": "mysterious", "rolled": picked, "bad": is_bad}
	return {"ok": false, "reason": "not_a_potion"}

## Potion-mitigation factor from SCP-686 deterioration (1.0 when the
## condition was never consumed, or when no scp686 is passed in ctx).
func _mitigation(ctx: Dictionary) -> float:
	if not ctx.has("scp686"):
		return 1.0
	var scp = ctx["scp686"]
	if scp == null or not scp.consumed:
		return 1.0
	return float(scp.potion_mitigation())

func _apply_named(effect: String, ctx: Dictionary) -> void:
	match effect:
		"heal":
			ctx["survival"].health = minf(SurvivalState.MAX_HEALTH,
				ctx["survival"].health + 30.0 * _mitigation(ctx))
		"strength":
			ctx["stats"].bonus_strength += 3.0
		"speed":
			ctx["stats"].bonus_speed += 3.0
		"cure":
			if _mitigation(ctx) <= 0.0:
				return
			for region in ctx["growth"].unwanted_regions.keys():
				ctx["growth"].cure_unwanted(region, ctx["day"])
		"weakness":
			ctx["status"].add("weakness", BUFF_DURATION_DAYS)
		"slowness":
			ctx["status"].add("slowness", BUFF_DURATION_DAYS)
		"fatigue":
			ctx["status"].add("fatigue", BUFF_DURATION_DAYS)
		"dizziness":
			ctx["status"].add("dizziness", BUFF_DURATION_DAYS)
		"poison":
			ctx["status"].add("poison", BUFF_DURATION_DAYS)
