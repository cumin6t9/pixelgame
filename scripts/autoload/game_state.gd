extends Node
## Autoload: owns every gameplay system and wires them together.
## Systems themselves are plain RefCounted classes (scripts/systems/)
## with no Node dependency, so they stay testable headless.
## Input actions are registered here at runtime (see README).

signal hud_changed
signal message_logged(text: String)
signal player_died(cause: String)
signal time_rewound
signal new_world_started(new_seed: int)
signal teleport_requested(region: String)
signal day_rolled_over(new_day: int)

var rng := RandomNumberGenerator.new()

var stats := CharacterStats.new()
var survival := SurvivalState.new()
var inventory := Inventory.new()
var jobs := JobSystem.new()
var economy := Economy.new()
var npcs := NPCSystem.new()
var growth := GrowthSystem.new()
var potions := PotionSystem.new()
var status := StatusEffects.new()
var scp686 := SCP686.new()
var world := WorldGen.new(20261209)
var housing := HousingSystem.new()
var combat := CombatSystem.new()
var medical := MedicalSystem.new()

var current_region: String = "town"
var current_region_hot: bool = false
var player_position := Vector2(640, 360)
var cheat_menu_open: bool = false
var _last_day: int = 1
# Death-rewind history (design ruling 2026-12-09): rolling snapshots of
# the full saveable state, one per in-game minute, keeping the last
# 10 in-game minutes. Each entry: {"game_seconds": float, "data": Dictionary}
# where "data" is the same dict save_game() writes (deep-copied).
var _snapshots: Array = []
var _last_snapshot_game_seconds: float = -1.0
var _death_game_seconds: float = 0.0
# Repeated-death streak (design ruling 2026-12-09): 10 deaths in a row,
# same spot + same cause, with no 30-in-game-minute survival gap, prompts
# the player to create a new world (prompt only — never forced). Meta
# progress about repeated failure: it survives a death rewind and is
# persisted in the save payload (see _apply_save_data). Definitions and
# the one place the brief contradicted itself (load-reset vs persist)
# are in docs/dev/ASSUMPTIONS_AND_DECISIONS.md (Death).
const DEATH_STREAK_PROMPT_AT := 10
const DEATH_STREAK_SAME_SPOT_PX := 128.0  # 4 tiles at WorldGen.TILE = 32
const DEATH_STREAK_SURVIVAL_GAP_GAME_SECONDS := 1800.0  # 30 in-game min
var death_streak_count: int = 0
var last_death_cause: String = ""
var last_death_region: String = ""
var last_death_position := Vector2.ZERO
var new_world_prompt_pending: bool = false
var _streak_alive_game_seconds: float = 0.0

## SCP-686 acquisition scope (design ruling 2026-12-09): the bottle only
## appears when sleeping outside. Safe sleep (hotel / rented room /
## owned house) is exactly 0%. Outdoors: 5% base + 2% per 10 tiles deep,
## capped at 25% total.
const SCP686_BASE_CHANCE := 0.05
const SCP686_PER_10_TILES := 0.02
const SCP686_MAX_CHANCE := 0.25
## Town exit in procedural regions (RegionBuilder): south-edge centre
## of the 2x2 exit pad, Vector2(size_px / 2, size_px - 32) with
## size_px = 48 * 32 = 1536. The pad's top-left corner is (736, 1472).
const REGION_TOWN_EXIT := Vector2(768, 1504)

func _ready() -> void:
	rng.randomize()
	_register_input()
	var tm: Node = get_node_or_null("/root/TimeManager")
	if tm != null:
		tm.day_changed.connect(_on_day_changed)
	# Starting kit (doc §12): small waist bag is the default, a small
	# bottle of water, one stick on a leg attachment.
	_apply_starting_kit()

## Starting kit shared by session start and start_new_world().
func _apply_starting_kit() -> void:
	inventory.add_item("water_bottle", 1, stats)
	survival.carried_water_litres = 2.0
	inventory.add_item("stick", 1, stats)
	inventory.equip_weapon("stick", stats)
	inventory.add_item("bread", 2, stats)

func _register_input() -> void:
	_add_key_action("move_left", [KEY_A, KEY_LEFT])
	_add_key_action("move_right", [KEY_D, KEY_RIGHT])
	_add_key_action("move_up", [KEY_W, KEY_UP])
	_add_key_action("move_down", [KEY_S, KEY_DOWN])
	_add_key_action("jump", [KEY_SPACE])
	_add_key_action("interact", [KEY_E])
	_add_key_action("attack", [KEY_J])
	_add_key_action("block", [KEY_K])
	_add_key_action("sleep", [KEY_B])
	_add_key_action("inventory", [KEY_TAB, KEY_I])
	_add_key_action("status_menu", [KEY_C])
	_add_key_action("pause_game", [KEY_ESCAPE, KEY_P])
	_add_key_action("cheat_menu", [KEY_F1])
	# Mouse: left = attack, right = block.
	var attack_mouse := InputEventMouseButton.new()
	attack_mouse.button_index = MOUSE_BUTTON_LEFT
	InputMap.action_add_event("attack", attack_mouse)
	var block_mouse := InputEventMouseButton.new()
	block_mouse.button_index = MOUSE_BUTTON_RIGHT
	InputMap.action_add_event("block", block_mouse)

func _add_key_action(action_name: String, keys: Array) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)
	for key in keys:
		var ev := InputEventKey.new()
		ev.physical_keycode = key
		InputMap.action_add_event(action_name, ev)

func _process(delta: float) -> void:
	var tm: Node = get_node_or_null("/root/TimeManager")
	if tm == null:
		return
	if survival.dead:
		# Death may have been caused outside the survival tick (e.g.
		# combat); make sure the death is surfaced exactly once.
		if _death_game_seconds <= 0.0:
			_death_game_seconds = _game_seconds_total()
			player_died.emit(survival.death_cause)
		return
	# Death-streak survival gap: surviving 30 in-game minutes after a
	# death breaks the streak. Accumulated here in in-game seconds
	# (1 real second = 72 in-game seconds at the locked time scale),
	# NOT from the in-game clock — the rewind moves the clock back
	# ~5 minutes each death, so clock distance between deaths would
	# under-count survival. See note_survived_game_seconds().
	if death_streak_count > 0:
		note_survived_game_seconds(delta * tm.time_scale * 72.0)
	# Rolling death-rewind snapshot: one per in-game minute (60 in-game
	# seconds ≈ 0.83 real seconds at 1×), first snapshot on session start.
	if _snapshots.is_empty() or _game_seconds_total() - _last_snapshot_game_seconds >= 60.0:
		take_snapshot()
	survival.tick(delta * tm.time_scale, current_region_hot, stats, status.has("poison"))
	status.apply_to_stats(stats)
	combat.tick(delta)
	if survival.needs_forced_sleep():
		force_sleep()
	if survival.dead:
		_death_game_seconds = _game_seconds_total()
		player_died.emit(survival.death_cause)
	hud_changed.emit()

func _on_day_changed(new_day: int) -> void:
	_last_day = new_day
	survival.new_day()
	var healthy: bool = survival.is_healthy_today()
	var grew: bool = growth.on_new_day(healthy, new_day)
	if grew:
		log_message("Natural growth: all eligible regions advanced one level.")
	world.on_new_day()
	scp686.on_new_day(new_day)
	status.tick(1.0)
	if not housing.pay_daily_rent(economy):
		log_message("You could not pay rent and lost your rented room.")
	housing.end_of_day()
	day_rolled_over.emit(new_day)

func log_message(text: String) -> void:
	message_logged.emit(text)

## Effective movement speed in px/s after weight, status, SCP-686.
func effective_move_speed() -> float:
	var speed_px: float = stats.move_speed_px()
	var ratio: float = inventory.weight_ratio(stats)
	speed_px *= 1.0 - minf(0.5, ratio * 0.5)
	if ratio > 1.0:
		speed_px *= 0.5
	speed_px *= scp686.movement_mult()
	return maxf(20.0, speed_px)

func can_jump() -> bool:
	return inventory.weight_ratio(stats) <= 1.0 and scp686.can_work()

## Encounter probability multiplier for the current region
## (arousal: +40% in forest/field — doc §18/§19).
func encounter_mult() -> float:
	var mult := 1.0
	if status.has("arousal") and current_region in ["forest", "field"]:
		mult = 1.4
	return mult

## SCP-686 appearance chance for sleeping at `position` in `region`.
## Pure function (no live state) so tests can assert exact values.
## - `safe` (hotel / rented room / owned house) → exactly 0.0, whatever
##   the region or depth: safe wins over distance.
## - `already_owned` → 0.0: the bottle is unique, it must not re-trigger.
##   (Belt and braces: Inventory.acquire_scp686() is already idempotent
##   — it returns false when owned — and SCP686.acquire() just sets a
##   flag, so even an unguarded roll could not duplicate the bottle;
##   the guard keeps the event from firing at all, including its log line.)
## - Procedural wild regions (WorldGen.REGION_DEFS): "deep" is the
##   Euclidean distance in tiles from the region's town exit
##   (REGION_TOWN_EXIT) to the sleep position. Bonus = 2% * floor(depth
##   / 10 tiles); total = min(25%, 5% + bonus).
## - Town outdoors and tunnel: no wild depth to measure, so flat 5%.
##   Millbrook is home; the tunnel has no town-exit point either.
##   (Recorded assumptions — see docs/dev/ASSUMPTIONS_AND_DECISIONS.md, SCP-686.)
func scp686_chance_for(region: String, position: Vector2, safe: bool, already_owned: bool) -> float:
	if safe or already_owned:
		return 0.0
	if WorldGen.REGION_DEFS.has(region):
		var depth_tiles: float = position.distance_to(REGION_TOWN_EXIT) / WorldGen.TILE
		var bonus: float = SCP686_PER_10_TILES * floor(depth_tiles / 10.0)
		return minf(SCP686_MAX_CHANCE, SCP686_BASE_CHANCE + bonus)
	return SCP686_BASE_CHANCE

## SCP-686 appearance chance for the player's current sleep spot.
func scp686_sleep_chance() -> float:
	return scp686_chance_for(current_region, player_position,
		housing.has_safe_sleep(), inventory.has_bound_scp686())

## Sleep where the player stands. Returns the event summary for the HUD.
func sleep_now() -> Dictionary:
	var safe: bool = housing.has_safe_sleep()
	var chance: float = scp686_sleep_chance()
	var events: Dictionary = survival.sleep(8, safe, rng, chance)
	var summary := {"events": events, "safe": safe, "notes": [], "scp686_chance": chance}
	if events["scp686_appeared"] and not inventory.has_bound_scp686():
		inventory.acquire_scp686()
		scp686.acquire()
		summary["notes"].append("A strange bottle appeared in your bag: SCP-686. It cannot be removed.")
	if events["mysterious_potion"]:
		inventory.add_item("potion_mysterious", 1, stats)
		summary["notes"].append("A mysterious potion appeared in your inventory.")
	if events["thug_attack"]:
		var theft: Dictionary = combat.sleep_theft(economy, inventory, rng)
		summary["notes"].append("Thugs attacked while you slept and took %d coins." % theft["coins"])
		if String(theft["item"]) != "":
			summary["notes"].append("They also stole: %s." % theft["item"])
		survival.hurt(10.0, "combat")
		if not survival.dead:
			# A thug hit bleeds (severity 1) — see ASSUMPTIONS.
			survival.start_bleeding(1)
			summary["notes"].append("You are bleeding (severity 1).")
	elif events["sneak_theft"]:
		var theft2: Dictionary = combat.sleep_theft(economy, inventory, rng)
		summary["notes"].append("A thief stole %d coins while you slept." % theft2["coins"])
	if events["npc_concern"]:
		economy.reputation -= 1
		summary["notes"].append("NPCs saw you sleeping in public and are concerned.")
	# Advance the clock 8 in-game hours.
	var tm: Node = get_node_or_null("/root/TimeManager")
	if tm != null:
		tm.clock.seconds_into_day += 8.0 * 3600.0
		while tm.clock.seconds_into_day >= 86400.0:
			tm.clock.seconds_into_day -= 86400.0
			tm.clock.day += 1
	hud_changed.emit()
	return summary

func force_sleep() -> void:
	log_message("Exhaustion overwhelms you — you fall asleep where you stand.")
	sleep_now()

## Total in-game seconds elapsed since day 1 00:00 (day + clock).
## 1 in-game day = 20 real minutes, so 5 in-game minutes ≈ 4.2 real
## seconds of play at 1× — the rewind is short in real time by design.
func _game_seconds_total() -> float:
	var tm: Node = get_node_or_null("/root/TimeManager")
	if tm != null:
		return float(tm.clock.day - 1) * 86400.0 + tm.clock.seconds_into_day
	return float(_last_day - 1) * 86400.0 + 6.0 * 3600.0

## Same payload save_game() writes (state + clock), for snapshots.
func _save_data_with_clock() -> Dictionary:
	var tm: Node = get_node_or_null("/root/TimeManager")
	var data: Dictionary = save_to_dict()
	if tm != null:
		data["clock"] = tm.clock.to_dict()
	return data

## Record a rolling snapshot of the full saveable state.
func take_snapshot() -> void:
	var snap := {"game_seconds": _game_seconds_total(),
		"data": _save_data_with_clock().duplicate(true)}
	_snapshots.append(snap)
	_last_snapshot_game_seconds = float(snap["game_seconds"])
	# Keep the last 10 in-game minutes (600 s) plus at least one snapshot.
	while _snapshots.size() > 1 and float(_snapshots[0]["game_seconds"]) < _last_snapshot_game_seconds - 600.0:
		_snapshots.pop_front()

## Death (design ruling 2026-12-09): NO respawn, NO coin loss, NO town
## teleport. The game rewinds in-game time 5 minutes: the newest
## snapshot at least 5 in-game minutes before death is restored, so
## coins, inventory, health, position, region, time, jobs, growth and
## SCP-686 state all revert to that moment — including any SCP-686
## deterioration that occurred inside those 5 minutes, because the
## snapshot predates it. If fewer than 5 in-game minutes have elapsed
## since session start / last load, the earliest available snapshot
## (start-of-session state) is restored instead.
## INTERPRETATION FLAG — RESOLVED 2026-12-09: confirmed the
## rewind reading ("Death resets to 5 minute point earlier"), NOT a
## new-game wipe. No save is deleted on death. A new world is only ever
## started from the repeated-death prompt (see start_new_world), and
## only after a confirmation.
func rewind_after_death() -> Dictionary:
	if not survival.dead:
		return {"ok": false, "reason": "not_dead"}
	if _snapshots.is_empty():
		return {"ok": false, "reason": "no_snapshot"}
	var cause: String = survival.death_cause
	var death_seconds: float = _death_game_seconds if _death_game_seconds > 0.0 else _game_seconds_total()
	# --- Death streak: compute BEFORE restoring the snapshot, from the
	# death's own spot + cause. The streak is meta-progress, so it must
	# survive the rewind: the snapshot would restore the streak as it
	# was 5 minutes ago (one death short), so re-apply it after.
	var new_streak: Dictionary = _advance_death_streak(cause, current_region, player_position)
	var target: Dictionary = _snapshots[0]
	for snap in _snapshots:
		if float(snap["game_seconds"]) <= death_seconds - 300.0:
			target = snap
		else:
			break
	_apply_save_data((target["data"] as Dictionary).duplicate(true))
	death_streak_count = int(new_streak["count"])
	last_death_cause = String(new_streak["cause"])
	last_death_region = String(new_streak["region"])
	last_death_position = new_streak["position"]
	new_world_prompt_pending = bool(new_streak["prompt_pending"])
	# History restarts at the rewound moment: dying again rewinds from
	# here, never further back than the rewind point.
	_snapshots.clear()
	_death_game_seconds = 0.0
	take_snapshot()
	log_message("You died (%s). Time rewinds 5 minutes." % cause)
	if new_world_prompt_pending:
		log_message("You have died %d times in a row here to %s. A new world awaits — or keep going." % [death_streak_count, cause])
	time_rewound.emit()
	hud_changed.emit()
	return {"ok": true, "rewound_to_game_seconds": float(target["game_seconds"]),
		"death_cause": cause, "death_streak": death_streak_count,
		"new_world_prompt_pending": new_world_prompt_pending}

## Advance the repeated-death streak for a death at `region`/`position`
## with `cause`. Same cause (exact death_cause string) AND same spot
## (same region, within DEATH_STREAK_SAME_SPOT_PX of the previous death
## position) continues the streak; anything else restarts it at 1.
## Returns the new streak state; also resets the survival-gap timer.
func _advance_death_streak(cause: String, region: String, position: Vector2) -> Dictionary:
	if death_streak_count > 0 and cause == last_death_cause and region == last_death_region and position.distance_to(last_death_position) <= DEATH_STREAK_SAME_SPOT_PX:
		death_streak_count += 1
	else:
		death_streak_count = 1
	last_death_cause = cause
	last_death_region = region
	last_death_position = position
	_streak_alive_game_seconds = 0.0
	new_world_prompt_pending = death_streak_count >= DEATH_STREAK_PROMPT_AT
	return {"count": death_streak_count, "cause": last_death_cause,
		"region": last_death_region, "position": last_death_position,
		"prompt_pending": new_world_prompt_pending}

## True while the new-world prompt is waiting for an answer.
func should_prompt_new_world() -> bool:
	return new_world_prompt_pending

## Player ignored the prompt and keeps playing: dismiss it and reset
## the streak, so a fresh streak of 10 is needed to prompt again. The
## game continues from the rewound state exactly as before.
func dismiss_new_world_prompt() -> void:
	_reset_death_streak()
	hud_changed.emit()

func _reset_death_streak() -> void:
	death_streak_count = 0
	last_death_cause = ""
	last_death_region = ""
	last_death_position = Vector2.ZERO
	new_world_prompt_pending = false
	_streak_alive_game_seconds = 0.0

## Record `in_game_seconds` survived while alive with a streak running.
## At 30 in-game minutes (1800 s) the streak breaks: the deaths are no
## longer "in a row in a short period". Called from _process; also
## directly callable so tests can drive it without frames.
func note_survived_game_seconds(in_game_seconds: float) -> void:
	if death_streak_count <= 0 or survival.dead:
		return
	_streak_alive_game_seconds += in_game_seconds
	if _streak_alive_game_seconds >= DEATH_STREAK_SURVIVAL_GAP_GAME_SECONDS:
		_reset_death_streak()
		log_message("You survived 30 minutes — the run of deaths is broken.")
		hud_changed.emit()

## Start a fresh world (design ruling 2026-12-09, via the new-world
## prompt after 10 repeated deaths). Reuses the same fresh-state path
## as session start: every system is re-instantiated with defaults, a
## new random world seed (guaranteed different from the abandoned
## world's), the clock resets to day 1 06:00, the player starts in
## Millbrook with the starting kit, snapshots and the death streak
## reset. The old save file is NOT touched here: the old world is only
## overwritten when the player next saves in the new world, so a
## mistaken "new world" can still be recovered by loading the old slot
## — until that save happens. Emits new_world_started for main.gd to
## rebuild the town scene.
func start_new_world() -> Dictionary:
	var old_seed: int = world.world_seed
	var new_seed: int = old_seed
	while new_seed == old_seed:
		new_seed = rng.randi_range(1, 2147483647)
	stats = CharacterStats.new()
	survival = SurvivalState.new()
	inventory = Inventory.new()
	jobs = JobSystem.new()
	economy = Economy.new()
	npcs = NPCSystem.new()
	growth = GrowthSystem.new()
	potions = PotionSystem.new()
	status = StatusEffects.new()
	scp686 = SCP686.new()
	world = WorldGen.new(new_seed)
	housing = HousingSystem.new()
	combat = CombatSystem.new()
	medical = MedicalSystem.new()
	current_region = "town"
	current_region_hot = false
	player_position = Vector2(640, 360)
	cheat_menu_open = false
	_last_day = 1
	var tm: Node = get_node_or_null("/root/TimeManager")
	if tm != null:
		tm.clock.day = 1
		tm.clock.seconds_into_day = 6.0 * 3600.0
		tm._last_day = 1
		tm._last_hour = 6
	_apply_starting_kit()
	_snapshots.clear()
	_last_snapshot_game_seconds = -1.0
	_death_game_seconds = 0.0
	_reset_death_streak()
	take_snapshot()
	log_message("A new world begins (seed %d). The old world is gone — unless you load its save before saving here." % new_seed)
	new_world_started.emit(new_seed)
	hud_changed.emit()
	return {"ok": true, "old_seed": old_seed, "new_seed": new_seed}

## Drink SCP-686 (emergency drink + condition trigger).
func drink_scp686() -> Dictionary:
	var result: Dictionary = scp686.consume(_current_day(), survival)
	if bool(result.get("first_time", false)):
		log_message("You drank SCP-686. Something has changed. Symptoms will appear over the next few days.")
	elif bool(result.get("worsened", false)):
		log_message("Deterioration worsened (level %d). Potions are less effective now." % scp686.deterioration)
	return result

func _current_day() -> int:
	var tm: Node = get_node_or_null("/root/TimeManager")
	if tm != null:
		return tm.clock.day
	return _last_day

func use_item(item_id: String) -> Dictionary:
	var def: Dictionary = ItemDatabase.get_item(item_id)
	if def.is_empty():
		return {"ok": false, "reason": "unknown_item"}
	if inventory.count_of(item_id) <= 0 and item_id != "scp686":
		return {"ok": false, "reason": "not_carried"}
	match String(def.get("kind", "")):
		"food":
			var result: Dictionary = survival.eat(def)
			if bool(result.get("poisoned", false)):
				# Poisonous food gives the ongoing poison status (drain
				# in SurvivalState.tick), not just the instant -15 HP.
				status.add("poison", 1.0, 1)
			if bool(result.get("ok", false)) or bool(result.get("choked", false)):
				inventory.remove_item(item_id, 1)
			return result
		"water":
			var drank: Dictionary = survival.drink(float(def.get("litres", 2.0)))
			if bool(drank.get("ok", false)):
				inventory.remove_item(item_id, 1)
			return drank
		"potion":
			var ctx := {"survival": survival, "stats": stats, "growth": growth,
				"status": status, "day": _current_day(), "scp686": scp686,
				"mysterious_from_sleep": false}
			var presult: Dictionary = potions.drink(item_id, ctx, rng)
			if bool(presult.get("ok", false)):
				inventory.remove_item(item_id, 1)
			# SCP-686 mitigation is applied inside PotionSystem.drink via
			# the scp686 in ctx (heal scaled, cure blocked at 0.0).
			return presult
		"scp686":
			return drink_scp686()
	return {"ok": false, "reason": "not_usable"}

func buy_item(item_id: String) -> Dictionary:
	var def: Dictionary = ItemDatabase.get_item(item_id)
	if def.is_empty():
		return {"ok": false, "reason": "unknown_item"}
	if not npcs.will_trade(economy.reputation):
		return {"ok": false, "reason": "refused_trade"}
	var price: int = economy.price_for(int(def.get("price", 0)))
	if not economy.can_afford(price):
		return {"ok": false, "reason": "cannot_afford"}
	var check: Dictionary = inventory.can_add(item_id, 1, stats)
	if not bool(check.get("ok", false)):
		return check
	economy.spend(price)
	inventory.add_item(item_id, 1, stats)
	return {"ok": true, "price": price}

func work_job(job_id: String) -> Dictionary:
	if scp686.is_worst_stage():
		return {"ok": false, "reason": "too_weak_to_work"}
	var result: Dictionary = jobs.work_shift(job_id)
	if bool(result.get("ok", false)):
		economy.earn(int(result["pay"]))
		economy.reputation = jobs.global_reputation()
	return result

## Full status report (design ruling 2026-12-09): EVERYTHING checkable,
## as pure data — the HUD only renders it, so tests can assert on it.
## Returns {"sections": {name: [lines]}, "lines": [flat lines with headers]}.
func status_report() -> Dictionary:
	var tm: Node = get_node_or_null("/root/TimeManager")
	var time_str: String = tm.clock.time_string() if tm != null else "Day %d 06:00" % _current_day()
	var sections := {}
	sections["Vitals"] = [
		"Health: %.1f / 100" % survival.health,
		"Hunger: %.1f / 100" % survival.hunger,
		"Hydration: %.1f / 100" % survival.hydration,
		"Sanity: %.1f / 100" % survival.sanity,
		"Sleep debt: %.0f%% (days without sleep: %d)" % [survival.sleep_debt * 100.0, survival.days_without_sleep],
		"Carried water: %.1f L" % survival.carried_water_litres,
		"Weight: %.1f / %.1f kg" % [inventory.total_weight_kg(), inventory.max_weight_kg(stats)],
		"Coins: %d" % economy.coins,
		"Time: %s (%s)" % [time_str, "night" if (tm != null and tm.clock.is_night()) else "day"],
		"Region: %s" % current_region,
		"SCP-686 sleep chance here: %.0f%%" % (scp686_sleep_chance() * 100.0),
		"Dead: %s%s" % ["yes" if survival.dead else "no", (" (cause: %s)" % survival.death_cause) if survival.dead else ""],
	]
	var attr_lines: Array = []
	for entry in [["strength", stats.strength, stats.eff_strength()],
			["speed", stats.speed, stats.eff_speed()],
			["agility", stats.agility, stats.eff_agility()],
			["reaction", stats.reaction, stats.eff_reaction()]]:
		var pens: Array = []
		for p in stats.penalties:
			if String(p["stat"]) == String(entry[0]):
				pens.append("%s x%.2f" % [String(p["source"]), float(p["mult"])])
		attr_lines.append("%s: %.1f (effective %.1f)%s" % [
			String(entry[0]).capitalize(), float(entry[1]), float(entry[2]),
			(" — penalties: " + ", ".join(pens)) if not pens.is_empty() else ""])
	attr_lines.append("Jump multiplier: %.2f" % stats.eff_jump_mult())
	attr_lines.append("Carry capacity: %.1f kg" % stats.carry_capacity_kg())
	attr_lines.append("Move speed: %.0f px/s" % effective_move_speed())
	sections["Attributes"] = attr_lines
	var body_lines: Array = []
	for region in GrowthSystem.REGIONS:
		var lvl: int = int(growth.levels.get(region, 0))
		var line: String = "%s: Lv %d/12" % [String(region).capitalize(), lvl]
		if growth.unwanted_regions.has(region):
			var uw: Dictionary = growth.unwanted_regions[region]
			var deadline: int = int(uw.get("deadline_day", 0))
			if growth.is_permanent_unwanted(region, _current_day()):
				line += " — UNWANTED Lv %d, PERMANENT (deadline day %d passed)" % [int(uw.get("level", 1)), deadline]
			else:
				line += " — UNWANTED Lv %d, cure by day %d" % [int(uw.get("level", 1)), deadline]
		if lvl > GrowthSystem.NATURAL_CAP:
			line += " (above natural cap — penalty)"
		body_lines.append(line)
	sections["Body parts"] = body_lines
	var fx_lines: Array = []
	if status.active.is_empty():
		fx_lines.append("None active")
	else:
		for effect_id in status.active:
			var fx: Dictionary = status.active[effect_id]
			fx_lines.append("%s: severity %d, %.1f days left" % [
				effect_id, int(fx.get("severity", 1)), float(fx.get("days_left", 0.0))])
	sections["Status effects"] = fx_lines
	if survival.bleeding_severity > 0:
		sections["Bleeding"] = ["Bleeding: severity %d — %.0f HP/day (stops: healing potion / clinic)" % [
			survival.bleeding_severity,
			SurvivalState.BLEED_HP_PER_DAY_PER_SEVERITY * float(survival.bleeding_severity)]]
	else:
		sections["Bleeding"] = ["None"]
	var med_lines: Array = []
	if medical.conditions.is_empty():
		med_lines.append("None")
	else:
		for cond_name in medical.conditions:
			var c: Dictionary = medical.conditions[cond_name]
			var sev: int = int(c.get("severity", 1))
			med_lines.append("%s: %s, severity %d — %s" % [cond_name,
				String(c.get("kind", "?")), sev,
				("needs clinic (%d coins)" % medical.treatment_price(cond_name)) if sev >= 2 else "potions/food OK"])
	sections["Medical conditions"] = med_lines
	var scp_lines: Array = [
		"Bottle acquired: %s" % ["yes" if scp686.acquired else "no"],
		"Condition consumed: %s" % ["yes" if scp686.consumed else "no"],
		"Deterioration: %d / 5" % scp686.deterioration,
		"Potion mitigation: %.0f%%" % (scp686.potion_mitigation() * 100.0),
		"Symptoms: %s" % [", ".join(scp686.symptoms) if not scp686.symptoms.is_empty() else "none yet"],
		"Symptom recurrence: every %.1f days" % scp686.symptom_recurrence_days,
		"Can work: %s" % ["yes" if scp686.can_work() else "no (worst stage)"],
	]
	if scp686.symptoms.has("lactation"):
		scp_lines.append("Lactation — active (SCP-686 symptom; status only, animation variant deferred)")
	sections["SCP-686"] = scp_lines
	var job_lines: Array = []
	for job_id in JobSystem.JOBS:
		var jd: Dictionary = JobSystem.JOBS[job_id]
		job_lines.append("%s: Lv %d (%s), %d XP, %d shifts, %s — pay %d/shift" % [
			String(jd.get("name", job_id)), jobs.level(job_id), jobs.rank(job_id),
			int(jobs.xp.get(job_id, 0)), int(jobs.shifts_worked.get(job_id, 0)),
			"employed" if bool(jobs.employed.get(job_id, true)) else "NOT employed",
			jobs.pay_per_shift(job_id)])
	sections["Jobs"] = job_lines
	sections["Reputation"] = [
		"Global reputation: %d" % economy.reputation,
		"Total NPC respect: %d" % npcs.total_respect(),
		"Trade: %s" % ["allowed" if npcs.will_trade(economy.reputation) else "REFUSED (reputation below -10)"],
		"Death streak: %d in a row (%s)" % [death_streak_count, last_death_cause if death_streak_count > 0 else "—"],
	]
	var house_lines: Array = [
		"Hotel room tonight: %s" % ["yes" if housing.has_hotel_room else "no"],
		"Rented room: %s" % ["yes" if housing.rented_room else "no"],
		"Owned house: %s" % ["yes" if housing.owned_house else "no"],
		"Land parcels: %d" % housing.owned_land.size(),
		"Buildings: %d" % housing.buildings.size(),
	]
	for parcel in housing.owned_land:
		house_lines.append("  Land: %s tile %s, %d tiles" % [
			String(parcel.get("region", "?")), str(parcel.get("tile", [])),
			int(parcel.get("size", 0))])
	for b in housing.buildings:
		house_lines.append("  Building: %s at %s tile %s" % [
			String(b.get("kind", "?")), String(b.get("region", "?")), str(b.get("tile", []))])
	sections["Housing"] = house_lines
	sections["Growth"] = [
		"Days since last growth event: %d / 100" % growth.days_since_growth,
		"Healthy days in window: %d (need 80 of 100 to qualify)" % growth.healthy_days_in_window,
		"Days to next growth event: %d" % (GrowthSystem.GROWTH_INTERVAL_DAYS - growth.days_since_growth),
		"Growth penalty multiplier: x%.2f" % growth.penalty_mult(),
	]
	var lines: Array = []
	for section_name in sections:
		lines.append("== %s ==" % section_name)
		for line in sections[section_name]:
			lines.append(String(line))
	return {"sections": sections, "lines": lines}

## Apply an injury/sickness (normal-play entry point for severe harm;
## used by the cheat menu — nothing in normal play calls it yet).
## Severity 3 starts bleeding (sev 2); severity 2 starts bleeding (sev 1).
func apply_injury(cond_name: String, severity: int, kind: String = "injury") -> Dictionary:
	medical.add_condition(cond_name, severity, kind)
	var sev: int = clampi(severity, 1, 3)
	if sev >= 3:
		survival.start_bleeding(2)
		log_message("Severe injury: %s (severity %d). You are bleeding." % [cond_name, sev])
	elif sev == 2:
		survival.start_bleeding(1)
		log_message("Injury: %s (severity %d). You are bleeding." % [cond_name, sev])
	else:
		log_message("Injury: %s (severity %d)." % [cond_name, sev])
	hud_changed.emit()
	return {"ok": true, "condition": cond_name, "severity": sev,
		"bleeding_severity": survival.bleeding_severity}

## Clinic treatment (normal play): worst medical condition first, then
## bleeding, then poison — each for the 25-coin clinic visit price.
## SCP-686 is never treatable here (MedicalSystem refuses it).
func treat_at_clinic() -> Dictionary:
	var worst := ""
	var worst_sev := 0
	for cond_name in medical.conditions:
		var sev: int = int(medical.conditions[cond_name]["severity"])
		if sev > worst_sev:
			worst_sev = sev
			worst = cond_name
	if worst != "":
		var r: Dictionary = medical.treat(worst, economy)
		if bool(r.get("ok", false)):
			log_message("Clinic treated %s for %d coins." % [worst, int(r.get("price", 0))])
		return r
	if survival.bleeding_severity > 0:
		if not economy.spend(MedicalSystem.CLINIC_VISIT_PRICE):
			return {"ok": false, "reason": "cannot_afford"}
		survival.stop_bleeding()
		log_message("Clinic stopped the bleeding (25 coins).")
		hud_changed.emit()
		return {"ok": true, "treated": "bleeding", "price": MedicalSystem.CLINIC_VISIT_PRICE}
	if status.has("poison"):
		if not economy.spend(MedicalSystem.CLINIC_VISIT_PRICE):
			return {"ok": false, "reason": "cannot_afford"}
		status.remove("poison")
		log_message("Clinic treated the poison (25 coins).")
		hud_changed.emit()
		return {"ok": true, "treated": "poison", "price": MedicalSystem.CLINIC_VISIT_PRICE}
	return {"ok": false, "reason": "nothing_to_treat"}

# ------------------------------------------------------------------
# CHEAT MODE (design ruling 2026-12-09): full debug access to
# everything. Every action is a cheat_* method so it is headless-
# testable; HUD buttons only call these. Cheats are never required for
# normal play. Cheat state IS ordinary game state — a save made after
# cheating is just a save of the cheated state. The SCP-686 reset
# deliberately breaks the normal rule that the condition can never be
# undone; that is cheat-only, for testing.
# ------------------------------------------------------------------
func _cheat_log(text: String) -> void:
	log_message("CHEAT: " + text)

## Spawn any item, bypassing weight/slot limits (cheat-only bypass).
func cheat_spawn_item(item_id: String, qty: int = 1) -> Dictionary:
	var def: Dictionary = ItemDatabase.get_item(item_id)
	if def.is_empty():
		return {"ok": false, "reason": "unknown_item"}
	if item_id == "scp686":
		return cheat_scp686_acquire()
	if bool(def.get("stackable", false)):
		inventory.entries[item_id] = int(inventory.entries.get(item_id, 0)) + qty
	else:
		for i in range(qty):
			inventory.entries[inventory._instance_key(item_id)] = 1
	_cheat_log("spawned %s x%d (limits bypassed)" % [item_id, qty])
	hud_changed.emit()
	return {"ok": true, "item": item_id, "qty": qty}

func cheat_add_coins(amount: int) -> Dictionary:
	economy.earn(amount)
	_cheat_log("gave %d coins (now %d)" % [amount, economy.coins])
	hud_changed.emit()
	return {"ok": true, "coins": economy.coins}

func cheat_set_coins(amount: int) -> Dictionary:
	economy.coins = maxi(0, amount)
	_cheat_log("set coins to %d" % economy.coins)
	hud_changed.emit()
	return {"ok": true, "coins": economy.coins}

func cheat_apply_status(effect_id: String, days: float = 3.0, severity: int = 1) -> Dictionary:
	if not status.add(effect_id, days, severity):
		return {"ok": false, "reason": "unknown_effect"}
	_cheat_log("applied status %s (severity %d, %.1f days)" % [effect_id, severity, days])
	hud_changed.emit()
	return {"ok": true, "effect": effect_id}

func cheat_remove_status(effect_id: String) -> Dictionary:
	status.remove(effect_id)
	_cheat_log("removed status %s" % effect_id)
	hud_changed.emit()
	return {"ok": true, "effect": effect_id}

func cheat_clear_statuses() -> Dictionary:
	status.active.clear()
	status.clear_penalties(stats)
	_cheat_log("cleared all status effects")
	hud_changed.emit()
	return {"ok": true}

func cheat_add_condition(cond_name: String, severity: int, kind: String = "injury") -> Dictionary:
	return apply_injury(cond_name, severity, kind)

func cheat_remove_condition(cond_name: String) -> Dictionary:
	medical.remove_condition(cond_name)
	_cheat_log("removed condition %s" % cond_name)
	hud_changed.emit()
	return {"ok": true, "condition": cond_name}

func cheat_clear_conditions() -> Dictionary:
	medical.conditions.clear()
	_cheat_log("cleared all medical conditions")
	hud_changed.emit()
	return {"ok": true}

func cheat_set_bleeding(severity: int) -> Dictionary:
	if severity <= 0:
		survival.stop_bleeding()
		_cheat_log("stopped bleeding")
	else:
		survival.start_bleeding(severity)
		_cheat_log("set bleeding severity %d" % survival.bleeding_severity)
	hud_changed.emit()
	return {"ok": true, "bleeding_severity": survival.bleeding_severity}

func cheat_scp686_acquire() -> Dictionary:
	inventory.acquire_scp686()
	scp686.acquire()
	_cheat_log("acquired SCP-686 bottle (bound)")
	hud_changed.emit()
	return {"ok": true}

func cheat_scp686_consume() -> Dictionary:
	if not scp686.acquired:
		cheat_scp686_acquire()
	var r: Dictionary = drink_scp686()
	_cheat_log("consumed SCP-686 (deterioration %d)" % scp686.deterioration)
	return r

func cheat_scp686_set_deterioration(level: int) -> Dictionary:
	scp686.deterioration = clampi(level, 0, SCP686.MAX_DETERIORATION)
	scp686.symptom_recurrence_days = maxf(1.0, 7.0 - scp686.deterioration * 1.2)
	_cheat_log("set SCP-686 deterioration to %d" % scp686.deterioration)
	hud_changed.emit()
	return {"ok": true, "deterioration": scp686.deterioration}

func cheat_scp686_add_symptom(symptom: String) -> Dictionary:
	if not scp686.symptoms.has(symptom):
		scp686.symptoms.append(symptom)
	_cheat_log("added SCP-686 symptom %s" % symptom)
	hud_changed.emit()
	return {"ok": true, "symptom": symptom}

func cheat_scp686_remove_symptom(symptom: String) -> Dictionary:
	scp686.symptoms.erase(symptom)
	_cheat_log("removed SCP-686 symptom %s" % symptom)
	hud_changed.emit()
	return {"ok": true, "symptom": symptom}

## FULL reset of the SCP-686 state — cheat-only. Normal gameplay can
## never undo SCP-686; this deliberately breaks that rule for testing.
## It also removes the bound bottle from the inventory.
func cheat_scp686_reset() -> Dictionary:
	scp686 = SCP686.new()
	inventory.has_scp686 = false
	_cheat_log("RESET SCP-686 completely (cheat-only — normal play can never do this)")
	hud_changed.emit()
	return {"ok": true}

func cheat_growth_event() -> Dictionary:
	growth.apply_immediate_growth()
	_cheat_log("triggered immediate growth event (all eligible regions +1)")
	hud_changed.emit()
	return {"ok": true}

func cheat_growth_region(region: String) -> Dictionary:
	if not growth.apply_region_growth(region):
		return {"ok": false, "reason": "invalid_or_unwanted_region"}
	_cheat_log("grew region %s to Lv %d" % [region, int(growth.levels.get(region, 0))])
	hud_changed.emit()
	return {"ok": true, "region": region}

func cheat_advance_growth_timer(days: int) -> Dictionary:
	growth.advance_timer(days)
	_cheat_log("advanced growth timer by %d days" % days)
	hud_changed.emit()
	return {"ok": true}

func cheat_add_unwanted_growth(region: String) -> Dictionary:
	growth.add_unwanted_growth(region, _current_day())
	_cheat_log("added unwanted growth to %s (cure by day %d)" % [region, _current_day() + 10])
	hud_changed.emit()
	return {"ok": true, "region": region}

func cheat_cure_unwanted(region: String) -> Dictionary:
	var ok: bool = growth.cure_unwanted(region, _current_day())
	_cheat_log("cured unwanted growth on %s: %s" % [region, str(ok)])
	hud_changed.emit()
	return {"ok": ok, "region": region}

func cheat_trigger_thug() -> Dictionary:
	combat.spawn_thug("thug_cheat", player_position + Vector2(64, 0))
	_cheat_log("spawned a thug next to you")
	hud_changed.emit()
	return {"ok": true}

func cheat_trigger_sleep() -> Dictionary:
	var summary: Dictionary = sleep_now()
	_cheat_log("triggered a sleep event (safe: %s)" % str(summary.get("safe", false)))
	return summary

func cheat_die(cause: String = "cheat") -> Dictionary:
	survival.hurt(99999.0, cause)
	_cheat_log("killed the player (%s) — use the death panel to rewind" % cause)
	hud_changed.emit()
	return {"ok": true, "dead": survival.dead}

func cheat_advance_day() -> Dictionary:
	var tm: Node = get_node_or_null("/root/TimeManager")
	if tm == null:
		return {"ok": false, "reason": "no_time_manager"}
	tm.clock.day += 1
	tm._last_day = tm.clock.day
	_on_day_changed(tm.clock.day)
	_cheat_log("advanced 1 day (now day %d)" % tm.clock.day)
	return {"ok": true, "day": tm.clock.day}

func cheat_set_time(day: int, hour: float) -> Dictionary:
	var tm: Node = get_node_or_null("/root/TimeManager")
	if tm == null:
		return {"ok": false, "reason": "no_time_manager"}
	tm.clock.day = maxi(1, day)
	tm.clock.seconds_into_day = clampf(hour, 0.0, 23.99) * 3600.0
	tm._last_day = tm.clock.day
	tm._last_hour = int(tm.clock.hour())
	_last_day = tm.clock.day
	_cheat_log("set time to day %d %02d:00" % [tm.clock.day, int(tm.clock.hour())])
	hud_changed.emit()
	return {"ok": true, "day": tm.clock.day}

func cheat_instant_heal() -> Dictionary:
	survival.health = SurvivalState.MAX_HEALTH
	survival.hunger = SurvivalState.MAX_NEED
	survival.hydration = SurvivalState.MAX_NEED
	survival.sanity = SurvivalState.MAX_NEED
	survival.sleep_debt = 0.0
	survival.days_without_sleep = 0
	survival.stop_bleeding()
	status.remove("poison")
	_cheat_log("instant heal: full health/hunger/hydration/sanity, sleep debt cleared, poison + bleeding cleared")
	hud_changed.emit()
	return {"ok": true}

func cheat_set_attribute(stat_name: String, value: float) -> Dictionary:
	match stat_name:
		"strength":
			stats.strength = value
		"speed":
			stats.speed = value
		"agility":
			stats.agility = value
		"reaction":
			stats.reaction = value
		"jump_mult":
			stats.jump_mult = value
		_:
			return {"ok": false, "reason": "unknown_attribute"}
	_cheat_log("set %s to %.1f" % [stat_name, value])
	hud_changed.emit()
	return {"ok": true, "attribute": stat_name}

func cheat_teleport(region: String) -> Dictionary:
	var spawns := {"town": Vector2(960, 640), "tunnel": Vector2(128, 256),
		"forest": Vector2(768, 1408), "field": Vector2(768, 1408),
		"hot_region": Vector2(768, 1408), "cold_region": Vector2(768, 1408),
		"mine": Vector2(768, 1408)}
	if not spawns.has(region):
		return {"ok": false, "reason": "unknown_region"}
	current_region = region
	player_position = spawns[region]
	current_region_hot = bool(world.get_region(region).get("hot", false)) if WorldGen.REGION_DEFS.has(region) else false
	_cheat_log("teleported to %s" % region)
	teleport_requested.emit(region)
	hud_changed.emit()
	return {"ok": true, "region": region}

func save_to_dict() -> Dictionary:
	return {
		"stats": stats.to_dict(), "survival": survival.to_dict(),
		"inventory": inventory.to_dict(), "jobs": jobs.to_dict(),
		"economy": economy.to_dict(), "npcs": npcs.to_dict(),
		"growth": growth.to_dict(), "status": status.to_dict(),
		"scp686": scp686.to_dict(), "world": world.to_dict(),
		"housing": housing.to_dict(), "combat": combat.to_dict(),
		"medical": medical.to_dict(),
		"current_region": current_region,
		"player_position": [player_position.x, player_position.y],
		"day": _current_day(),
		# Death streak is meta-progress, persisted so a reload does not
		# silently reset a 9-death streak (see ASSUMPTIONS, Death).
		"death_streak": {
			"count": death_streak_count, "cause": last_death_cause,
			"region": last_death_region,
			"position": [last_death_position.x, last_death_position.y],
			"prompt_pending": new_world_prompt_pending,
			"alive_game_seconds": _streak_alive_game_seconds,
		},
	}

func save_game(slot: int) -> Dictionary:
	var tm: Node = get_node_or_null("/root/TimeManager")
	var data: Dictionary = save_to_dict()
	if tm != null:
		data["clock"] = tm.clock.to_dict()
	return SaveSystem.save_game(slot, data)

## Apply a save payload (from disk, or a rewind snapshot) to live state.
## No wall-clock / offline catch-up is applied here or anywhere on load:
## time, needs and deposits come back exactly as stored — when the game
## is closed, nothing runs (design ruling 2026-12-09).
func _apply_save_data(data: Dictionary) -> void:
	stats.from_dict(data.get("stats", {}))
	survival.from_dict(data.get("survival", {}))
	inventory.from_dict(data.get("inventory", {}))
	jobs.from_dict(data.get("jobs", {}))
	economy.from_dict(data.get("economy", {}))
	npcs.from_dict(data.get("npcs", {}))
	growth.from_dict(data.get("growth", {}))
	status.from_dict(data.get("status", {}))
	scp686.from_dict(data.get("scp686", {}))
	world.from_dict(data.get("world", {}))
	housing.from_dict(data.get("housing", {}))
	combat.from_dict(data.get("combat", {}))
	medical.from_dict(data.get("medical", {}))
	current_region = String(data.get("current_region", "town"))
	var pos: Array = data.get("player_position", [640, 360])
	player_position = Vector2(float(pos[0]), float(pos[1]))
	# Death streak: restored from the payload when present, so a reload
	# keeps a running streak (documented deviation from the brief's
	# "reset on load" line — see ASSUMPTIONS, Death). Old saves without
	# the key default to a clean streak.
	var ds: Dictionary = data.get("death_streak", {})
	death_streak_count = int(ds.get("count", 0))
	last_death_cause = String(ds.get("cause", ""))
	last_death_region = String(ds.get("region", ""))
	var dpos: Array = ds.get("position", [0, 0])
	last_death_position = Vector2(float(dpos[0]), float(dpos[1]))
	new_world_prompt_pending = bool(ds.get("prompt_pending", false))
	_streak_alive_game_seconds = float(ds.get("alive_game_seconds", 0.0))
	var tm: Node = get_node_or_null("/root/TimeManager")
	if tm != null and data.has("clock"):
		tm.clock.from_dict(data["clock"])
		# Keep TimeManager's day/hour edge detection in sync with the
		# restored clock, or it would fire a spurious day change.
		tm._last_day = tm.clock.day
		tm._last_hour = int(tm.clock.hour())
		_last_day = tm.clock.day
	# Region heat follows the restored region (town is never hot).
	if current_region == "town":
		current_region_hot = false
	else:
		current_region_hot = bool(world.get_region(current_region).get("hot", false))
	hud_changed.emit()

func load_game(slot: int) -> Dictionary:
	var result: Dictionary = SaveSystem.load_game(slot)
	if not bool(result.get("ok", false)):
		return result
	_apply_save_data(result["data"])
	# A load is a new baseline: snapshot history restarts here.
	_snapshots.clear()
	_death_game_seconds = 0.0
	take_snapshot()
	return {"ok": true}
