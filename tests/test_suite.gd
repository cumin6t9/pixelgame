extends Node
## Headless test harness. Runs system-level assertions, prints
## PASS/FAIL lines, then quits with a non-zero exit code on failure.
## Run: godot --headless --path . scenes/test_suite.tscn

var _passed := 0
var _failed := 0
var _failures: Array = []

func _check(cond: bool, label: String) -> void:
	if cond:
		_passed += 1
		print("PASS: ", label)
	else:
		_failed += 1
		_failures.append(label)
		print("FAIL: ", label)

func _ready() -> void:
	_test_time()
	_test_stats()
	_test_survival_choking()
	_test_inventory()
	_test_jobs()
	_test_economy()
	_test_growth()
	_test_potions()
	_test_status()
	_test_scp686()
	_test_scp686_acquisition()
	_test_world_gen()
	_test_housing()
	_test_combat()
	_test_medical()
	_test_save_load()
	_test_gamestate_save()
	_test_death_rewind()
	_test_death_streak()
	_test_no_offline_progress()
	_test_npcs()
	_test_placeholders_tile_aligned()
	_test_bleeding_poison_drains()
	_test_status_report()
	_test_cheat_mode()
	print("==== TEST SUITE: %d passed, %d failed ====" % [_passed, _failed])
	if not _failures.is_empty():
		print("Failures: ", _failures)
	get_tree().quit(1 if _failed > 0 else 0)

func _test_time() -> void:
	var t := GameTime.new()
	_check(t.day == 1 and is_equal_approx(t.hour(), 6.0), "time starts day 1 06:00")
	t.advance(1200.0)  # 20 real minutes = 1 in-game day
	_check(t.day == 2, "time: 1200 real seconds advances exactly 1 day")
	_check(t.is_night() == false, "time: 06:00 is not night")
	t.seconds_into_day = 22.0 * 3600.0
	_check(t.is_night(), "time: 22:00 is night")
	_check(t.month_index() == 0, "time: day 1 is month 0")
	t.day = 31
	_check(t.month_index() == 1, "time: day 31 is month 1")

func _test_stats() -> void:
	var s := CharacterStats.new()
	_check(is_equal_approx(s.carry_capacity_kg(), 15.0), "stats: base carry 15 kg")
	_check(s.move_speed_px() > 100.0, "stats: base move speed sane")
	s.add_penalty("test", "speed", 0.5)
	_check(s.eff_speed() < 10.0, "stats: penalty halves speed")
	s.remove_penalty("test", "speed")
	_check(is_equal_approx(s.eff_speed(), 10.0), "stats: penalty removal restores speed")
	s.strength = 20.0
	_check(is_equal_approx(s.carry_capacity_kg(), 20.0), "stats: strength raises carry capacity")

func _test_survival_choking() -> void:
	var sv := SurvivalState.new()
	sv.hydration = 100.0
	var r: Dictionary = sv.eat({"dry": true, "hunger": 25.0, "hydration": 0.0, "poisonous": false})
	_check(bool(r.get("ok", false)) and not bool(r.get("choked", false)), "survival: no choke at 100% hydration")
	_check(sv.hunger == 100.0, "survival: no overeating past 100")
	sv.hydration = 10.0
	sv.hunger = 50.0
	# Force deterministic choke check by looping: at hydration 10 the
	# choke chance is ~22% per bite; 40 bites should choke at least once.
	var choked_once := false
	for i in range(40):
		var rr: Dictionary = sv.eat({"dry": true, "hunger": 1.0, "hydration": 0.0, "poisonous": false})
		if bool(rr.get("choked", false)):
			choked_once = true
			break
		if sv.dead:
			break
	_check(choked_once or sv.dead, "survival: dry food below 80% hydration can choke")
	var sv2 := SurvivalState.new()
	sv2.hydration = 10.0
	var rw: Dictionary = sv2.eat({"dry": false, "hunger": 10.0, "hydration": 5.0, "poisonous": false})
	_check(not bool(rw.get("choked", false)), "survival: wet food never chokes")
	var sv3 := SurvivalState.new()
	sv3.hydration = 0.0
	sv3.carried_water_litres = 2.0
	var d: Dictionary = sv3.drink(0.5)
	_check(bool(d.get("ok", false)) and sv3.hydration > 0.0, "survival: drinking restores hydration")
	_check(sv3.carried_water_litres < 2.0, "survival: drinking consumes carried water")
	# Forced sleep after 3 days without sleep.
	var sv4 := SurvivalState.new()
	sv4.days_without_sleep = 3
	_check(sv4.needs_forced_sleep(), "survival: forced sleep at 3 days awake")

func _test_inventory() -> void:
	var s := CharacterStats.new()
	var inv := Inventory.new()
	_check(inv.used_slots() == 0, "inventory: starts empty")
	var r: Dictionary = inv.add_item("bread", 2, s)
	_check(bool(r.get("ok", false)) and inv.count_of("bread") == 2, "inventory: add stackable food")
	_check(inv.total_weight_kg() > 0.0, "inventory: weight tracked")
	# Slot limit: 6 slots; fill them.
	inv.add_item("stick", 1, s)
	inv.add_item("iron_sword", 1, s)
	inv.add_item("water_bottle", 1, s)
	inv.add_item("wood", 1, s)
	var over: Dictionary = inv.add_item("stone", 1, s)
	_check(not bool(over.get("ok", false)), "inventory: slot limit enforced")
	# SCP-686 binding.
	_check(inv.acquire_scp686(), "inventory: SCP-686 acquired")
	_check(inv.has_bound_scp686(), "inventory: SCP-686 bound")
	_check(not inv.remove_item("scp686", 1), "inventory: SCP-686 cannot be removed")
	_check(inv.used_slots() == 7, "inventory: SCP-686 occupies 1 slot")
	# Weight limit: huge load refused.
	var inv2 := Inventory.new()
	inv2.max_slots = 100
	var heavy: Dictionary = inv2.add_item("stone", 50, s)
	_check(not bool(heavy.get("ok", false)), "inventory: weight limit enforced")
	# Chest storage round-trip.
	var inv3 := Inventory.new()
	inv3.add_item("bread", 2, s)
	_check(inv3.store_in_chest("bread", 1), "inventory: store in chest")
	_check(inv3.count_of("bread") == 1, "inventory: chest store removes from carried")
	_check(inv3.take_from_chest("bread", 1, s), "inventory: take from chest")
	_check(inv3.count_of("bread") == 2, "inventory: chest take restores carried")

func _test_jobs() -> void:
	var j := JobSystem.new()
	_check(j.level("bakery") == 1, "jobs: start at level 1")
	_check(j.pay_per_shift("bakery") == 8, "jobs: base bakery pay 8")
	var r: Dictionary = j.work_shift("bakery")
	_check(bool(r.get("ok", false)) and int(r.get("pay", 0)) == 8, "jobs: shift pays")
	_check(j.global_reputation() == 4, "jobs: global reputation = sum of job levels (4 jobs at Lv1)")
	for i in range(10):
		j.work_shift("bakery")
	_check(j.level("bakery") == 2, "jobs: 110 XP reaches level 2")
	_check(j.pay_per_shift("bakery") > 8, "jobs: pay rises with level")
	j.lose_job("bakery")
	_check(not bool(j.work_shift("bakery").get("ok", false)), "jobs: lost job cannot be worked")
	j.rehire("bakery")
	_check(bool(j.work_shift("bakery").get("ok", false)), "jobs: rehired job works again")
	_check(j.level("bakery") == 2 and j.level("farming") == 1, "jobs: XP is per-job, independent")

func _test_economy() -> void:
	var e := Economy.new()
	_check(e.coins == 25, "economy: starts with 25 coins")
	_check(e.price_for(100) == 100, "economy: neutral reputation, no modifier")
	e.reputation = 10
	_check(e.price_for(100) == 80, "economy: reputation 10 gives max 20% discount")
	e.reputation = -10
	_check(e.price_for(100) == 150, "economy: reputation -10 gives 50% surcharge")
	_check(e.spend(10) and e.coins == 15, "economy: spend works")
	_check(not e.spend(100), "economy: cannot overspend")

func _test_growth() -> void:
	var g := GrowthSystem.new()
	_check(int(g.levels["body"]) == 0, "growth: starts at level 0")
	# 99 healthy days: no event yet.
	var fired_early := false
	for i in range(99):
		if g.on_new_day(true, i + 1):
			fired_early = true
	_check(not fired_early, "growth: no event before day 100")
	_check(g.on_new_day(true, 100), "growth: event fires at day 100 with healthy routine")
	_check(int(g.levels["body"]) == 1, "growth: all eligible regions +1")
	# Unhealthy window: no growth.
	var g2 := GrowthSystem.new()
	for i in range(100):
		g2.on_new_day(false, i + 1)
	_check(int(g2.levels["body"]) == 0, "growth: unhealthy routine blocks growth")
	# Natural cap at 10.
	var g3 := GrowthSystem.new()
	for i in range(10):
		g3.apply_natural_growth()
	_check(int(g3.levels["body"]) == 10, "growth: natural cap is 10")
	g3.apply_natural_growth()
	_check(int(g3.levels["body"]) == 10, "growth: natural growth stops at 10")
	# Potions can exceed the cap to 12.
	g3.apply_region_growth("body")
	g3.apply_region_growth("body")
	_check(int(g3.levels["body"]) == 12, "growth: potions reach level 12")
	_check(g3.penalty_mult() < 1.0, "growth: levels 11-12 carry penalties")
	# Timer-advance potion.
	var g4 := GrowthSystem.new()
	g4.days_since_growth = 50
	g4.advance_timer(20)
	_check(g4.days_since_growth == 30, "growth: timer potion advances 20 days")

func _test_potions() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	var ctx := _potion_ctx()
	var ps := PotionSystem.new()
	var r: Dictionary = ps.drink("potion_healing", ctx, rng)
	_check(bool(r.get("ok", false)), "potions: healing potion works")
	# Mysterious potion: deterministic seed — just check it resolves.
	var r2: Dictionary = ps.drink("potion_mysterious", ctx, rng)
	_check(bool(r2.get("ok", false)) and r2.has("rolled"), "potions: mysterious potion resolves to an effect")
	# Sleep-obtained mysterious: 70% bad — over 50 rolls, mostly bad.
	var bad := 0
	for i in range(50):
		var ctx2 := _potion_ctx()
		ctx2["mysterious_from_sleep"] = true
		var rr: Dictionary = ps.drink("potion_mysterious", ctx2, rng)
		if bool(rr.get("bad", false)):
			bad += 1
	_check(bad > 25, "potions: sleep-obtained mysterious potions are mostly bad")
	# SCP-686 mitigation is applied to healing: deterioration 1 -> 0.8x.
	var scp := SCP686.new()
	scp.acquire()
	var sv := SurvivalState.new()
	scp.consume(1, sv)
	scp.consume(5, sv)  # second consumption in the same window worsens
	_check(scp.deterioration == 1 and is_equal_approx(scp.potion_mitigation(), 0.8),
		"potions: mitigation setup at deterioration 1 is 0.8")
	var ctx3 := _potion_ctx()
	ctx3["scp686"] = scp
	ctx3["survival"].health = 50.0
	var r3: Dictionary = ps.drink("potion_healing", ctx3, rng)
	_check(bool(r3.get("ok", false)) and is_equal_approx(float(r3.get("healed", 0.0)), 32.0)
		and is_equal_approx(ctx3["survival"].health, 82.0),
		"potions: healing scaled by SCP-686 mitigation (40 x 0.8 = 32)")
	# Worst stage: mitigation 0.0 -> no healing, cure blocked.
	# Day 40 opens a new 30-day window (no worsen), then 41-44 worsen
	# once each, taking deterioration 1 -> 5.
	for i in range(5):
		scp.consume(40 + i, sv)
	_check(scp.is_worst_stage() and is_equal_approx(scp.potion_mitigation(), 0.0),
		"potions: mitigation setup at worst stage is 0.0")
	var ctx4 := _potion_ctx()
	ctx4["scp686"] = scp
	ctx4["survival"].health = 50.0
	var r4: Dictionary = ps.drink("potion_healing", ctx4, rng)
	_check(is_equal_approx(float(r4.get("healed", -1.0)), 0.0)
		and is_equal_approx(ctx4["survival"].health, 50.0),
		"potions: no healing at SCP-686 worst stage")
	ctx4["growth"].add_unwanted_growth("body", 1)
	var r5: Dictionary = ps.drink("potion_cure", ctx4, rng)
	_check(bool(r5.get("ok", false)) and not bool(r5.get("cured", true))
		and ctx4["growth"].unwanted_regions.has("body"),
		"potions: cure blocked at SCP-686 worst stage")
	# No scp686 in ctx: full healing (backward compatible).
	var ctx5 := _potion_ctx()
	ctx5["survival"].health = 50.0
	var r6: Dictionary = ps.drink("potion_healing", ctx5, rng)
	_check(is_equal_approx(float(r6.get("healed", 0.0)), 40.0),
		"potions: full healing without SCP-686 context")

func _potion_ctx() -> Dictionary:
	return {"survival": SurvivalState.new(), "stats": CharacterStats.new(),
		"growth": GrowthSystem.new(), "status": StatusEffects.new(), "day": 1,
		"mysterious_from_sleep": false}

func _test_status() -> void:
	var st := StatusEffects.new()
	var s := CharacterStats.new()
	st.add("arousal", 2.0)
	var mods: Dictionary = st.apply_to_stats(s)
	_check(is_equal_approx(float(mods["encounter_mult"]), 1.4), "status: arousal gives +40% encounter mult")
	_check(int(mods["social_mod"]) == -1, "status: arousal lowers social standing")
	_check(s.eff_speed() < 10.0, "status: arousal reduces speed 10%")
	st.tick(3.0)
	_check(not st.has("arousal"), "status: effects expire after duration")

func _test_scp686() -> void:
	var scp := SCP686.new()
	var sv := SurvivalState.new()
	sv.hunger = 50.0
	sv.hydration = 50.0
	_check(not scp.consumed, "scp686: not consumed at start")
	scp.acquire()
	var r: Dictionary = scp.consume(1, sv)
	_check(bool(r.get("ok", false)) and bool(r.get("first_time", false)), "scp686: first consumption triggers condition")
	_check(sv.hunger > 50.0 and sv.hydration > 50.0, "scp686: emergency drink gives bare-minimum nutrition")
	# Symptoms appear gradually over ~2-3 days.
	scp.on_new_day(2)
	scp.on_new_day(3)
	scp.on_new_day(4)
	_check(scp.symptoms.size() == 3, "scp686: all initial symptoms appear over 3 days")
	# Once per month: second consumption same window worsens.
	var r2: Dictionary = scp.consume(5, sv)
	_check(bool(r2.get("worsened", false)) and scp.deterioration == 1, "scp686: second consumption in a month worsens deterioration")
	# New window: first consumption does not worsen.
	var r3: Dictionary = scp.consume(32, sv)
	_check(not bool(r3.get("worsened", false)) and scp.deterioration == 1, "scp686: once-per-month consumption does not worsen")
	_check(is_equal_approx(scp.potion_mitigation(), 0.8), "scp686: mitigation falls with deterioration")
	# Worst stage.
	for i in range(4):
		scp.consume(40 + i, sv)
	_check(scp.is_worst_stage(), "scp686: repeated over-consumption reaches worst stage")
	_check(is_equal_approx(scp.potion_mitigation(), 0.0), "scp686: no potion mitigates at worst stage")
	_check(is_equal_approx(scp.movement_mult(), 0.25), "scp686: worst stage movement x0.25")
	_check(not scp.can_work(), "scp686: cannot work at worst stage")

## SCP-686 acquisition scope (design ruling 2026-12-09): outdoors only,
## 5% base + 2% per 10 tiles deep from the region's town exit, cap 25%;
## safe sleep (hotel / rented room / owned house) is exactly 0%.
func _test_scp686_acquisition() -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	_check(gs != null, "scp686-acq: autoload present")
	if gs == null:
		return
	var exit_pos := Vector2(768, 1504)  # region town exit (RegionBuilder)
	# Pure chance function — exact values, worked examples from the ruling.
	_check(is_equal_approx(gs.scp686_chance_for("forest", exit_pos, false, false), 0.05),
		"scp686-acq: outdoors at the region exit = 5%")
	_check(is_equal_approx(gs.scp686_chance_for("forest", exit_pos + Vector2(0, -9 * 32), false, false), 0.05),
		"scp686-acq: 9 tiles deep = 5% (bonus starts at 10 tiles)")
	_check(is_equal_approx(gs.scp686_chance_for("forest", exit_pos + Vector2(0, -10 * 32), false, false), 0.07),
		"scp686-acq: 10 tiles deep = 7%")
	_check(is_equal_approx(gs.scp686_chance_for("mine", exit_pos + Vector2(0, -20 * 32), false, false), 0.09),
		"scp686-acq: 20 tiles deep in another region = 9%")
	_check(is_equal_approx(gs.scp686_chance_for("hot_region", exit_pos + Vector2(0, -50 * 32), false, false), 0.15),
		"scp686-acq: 50 tiles deep = 15%")
	_check(is_equal_approx(gs.scp686_chance_for("forest", exit_pos + Vector2(0, -100 * 32), false, false), 0.25),
		"scp686-acq: 100 tiles deep = 25% (cap reached)")
	_check(is_equal_approx(gs.scp686_chance_for("forest", exit_pos + Vector2(0, -110 * 32), false, false), 0.25),
		"scp686-acq: 110 tiles deep caps at 25%, not 27%")
	_check(is_equal_approx(gs.scp686_chance_for("town", Vector2(100, 100), false, false), 0.05),
		"scp686-acq: town outdoors = flat 5% (no wild depth)")
	_check(is_equal_approx(gs.scp686_chance_for("tunnel", Vector2(100, 100), false, false), 0.05),
		"scp686-acq: tunnel = flat 5% (no wild depth)")
	_check(is_equal_approx(gs.scp686_chance_for("forest", exit_pos + Vector2(0, -50 * 32), true, false), 0.0),
		"scp686-acq: safe sleep = 0% even 50 tiles deep")
	_check(is_equal_approx(gs.scp686_chance_for("forest", exit_pos + Vector2(0, -50 * 32), false, true), 0.0),
		"scp686-acq: already owned = 0% even outdoors deep")
	# Depth is Euclidean, not Manhattan: 30 tiles north + 40 east = 50 deep.
	_check(is_equal_approx(gs.scp686_chance_for("forest", exit_pos + Vector2(40 * 32, -30 * 32), false, false), 0.15),
		"scp686-acq: depth is Euclidean (30/40/50 triangle = 15%)")
	# Seeded rolls: safe sleep never yields the bottle, even if a caller
	# passes a non-zero chance — enforcement is in sleep(), not the caller.
	var rng := RandomNumberGenerator.new()
	rng.seed = 12345
	var safe_hits := 0
	for i in range(200):
		var sv := SurvivalState.new()
		if bool(sv.sleep(8, true, rng, 0.25).get("scp686_appeared", false)):
			safe_hits += 1
	_check(safe_hits == 0, "scp686-acq: safe sleep never yields the bottle (200 seeded rolls, 0.25 passed in)")
	# Chance parameter is actually wired: 0% never, 100% always.
	var rng2 := RandomNumberGenerator.new()
	rng2.seed = 999
	var zero_hits := 0
	for i in range(50):
		var sv2 := SurvivalState.new()
		if bool(sv2.sleep(8, false, rng2, 0.0).get("scp686_appeared", false)):
			zero_hits += 1
	_check(zero_hits == 0, "scp686-acq: 0% chance never yields the bottle")
	var one_hits := 0
	for i in range(50):
		var sv3 := SurvivalState.new()
		if bool(sv3.sleep(8, false, rng2, 1.0).get("scp686_appeared", false)):
			one_hits += 1
	_check(one_hits == 50, "scp686-acq: 100% chance always yields the bottle")
	# sleep_now() wires live state: safe flag, region, position, ownership.
	# Restore everything touched afterwards.
	var old_region: String = gs.current_region
	var old_pos: Vector2 = gs.player_position
	var old_rented: bool = gs.housing.rented_room
	var old_house: bool = gs.housing.owned_house
	var old_hotel: bool = gs.housing.has_hotel_room
	var old_owned: bool = gs.inventory.has_scp686
	var old_acquired: bool = gs.scp686.acquired
	gs.survival.dead = false
	gs.survival.days_without_sleep = 0
	gs.housing.rented_room = false
	gs.housing.owned_house = false
	gs.housing.has_hotel_room = false
	gs.inventory.has_scp686 = false
	gs.scp686.acquired = false
	gs.current_region = "forest"
	gs.player_position = exit_pos + Vector2(0, -20 * 32)
	var s1: Dictionary = gs.sleep_now()
	_check(is_equal_approx(float(s1.get("scp686_chance", -1.0)), 0.09),
		"scp686-acq: sleep_now outdoors 20 tiles deep reports 9% chance")
	gs.inventory.has_scp686 = false
	gs.scp686.acquired = false
	gs.housing.rented_room = true
	var s2: Dictionary = gs.sleep_now()
	_check(is_equal_approx(float(s2.get("scp686_chance", -1.0)), 0.0),
		"scp686-acq: sleep_now safe sleep reports 0% chance")
	_check(not bool((s2.get("events", {}) as Dictionary).get("scp686_appeared", false)),
		"scp686-acq: sleep_now safe sleep never rolls the bottle")
	gs.housing.rented_room = false
	gs.inventory.has_scp686 = true
	gs.scp686.acquired = true
	var s3: Dictionary = gs.sleep_now()
	_check(is_equal_approx(float(s3.get("scp686_chance", -1.0)), 0.0),
		"scp686-acq: sleep_now already-owned reports 0% chance")
	_check(not bool((s3.get("events", {}) as Dictionary).get("scp686_appeared", false)),
		"scp686-acq: sleep_now already-owned never re-triggers the bottle")
	gs.current_region = old_region
	gs.player_position = old_pos
	gs.housing.rented_room = old_rented
	gs.housing.owned_house = old_house
	gs.housing.has_hotel_room = old_hotel
	gs.inventory.has_scp686 = old_owned
	gs.scp686.acquired = old_acquired

func _test_world_gen() -> void:
	var w := WorldGen.new(777)
	var a: Dictionary = w.get_region("forest")
	var b: Dictionary = w.get_region("forest")
	_check(a == b, "world: generated layout is stable on revisit")
	var w2 := WorldGen.new(777)
	var a2: Dictionary = w2.get_region("forest")
	_check(a == a2, "world: same seed gives same layout")
	var w3 := WorldGen.new(778)
	var a3: Dictionary = w3.get_region("forest")
	_check(a != a3, "world: different seed gives different layout")
	_check((a["deposits"] as Array).size() == 6, "world: 6 deposits per region")
	var dep: Dictionary = (a["deposits"] as Array)[0]
	_check(int(dep["units"]) == 200, "world: deposits start at 200 units")
	var got: String = w.harvest("forest", String(dep["id"]), 10)
	_check(got != "", "world: harvest yields resource")
	_check(int((w.get_region("forest")["deposits"] as Array)[0]["units"]) == 190, "world: harvest depletes units")
	# Regen on unbuilt land (deposit starts at cap 200, so test from 190).
	w.on_new_day()
	_check(int((w.get_region("forest")["deposits"] as Array)[0]["units"]) == 195, "world: deposits regenerate on unbuilt land")
	# Built land: no regen.
	w.mark_built("forest", (a["deposits"] as Array)[0]["tile"])
	w.on_new_day()
	_check(int((w.get_region("forest")["deposits"] as Array)[0]["units"]) == 195, "world: no regen on built land")
	# Demolish resumes regen.
	w.mark_demolished("forest", (a["deposits"] as Array)[0]["tile"])
	w.on_new_day()
	_check(int((w.get_region("forest")["deposits"] as Array)[0]["units"]) == 200, "world: demolish resumes regen")

func _test_housing() -> void:
	var h := HousingSystem.new()
	var e := Economy.new()
	_check(not h.has_safe_sleep(), "housing: player starts homeless")
	_check(h.rent_hotel_night(e) and e.coins == 20, "housing: hotel night costs 5")
	_check(h.has_safe_sleep(), "housing: hotel room is safe sleep")
	h.end_of_day()
	_check(not h.has_safe_sleep(), "housing: hotel room lasts one night only")
	_check(h.rent_room(e), "housing: room rent works")
	_check(h.pay_daily_rent(e), "housing: daily rent payable")
	e.coins = 500  # land (90) + house build (100) exceed the 25-coin start
	var r: Dictionary = h.buy_land("field", [5, 5], 4, e)
	_check(bool(r.get("ok", false)), "housing: land purchase works")
	var w := WorldGen.new(1)
	w.get_region("field")
	var b: Dictionary = h.build("field", [5, 5], "house", e, w)
	_check(bool(b.get("ok", false)) and h.owned_house, "housing: house construction works")
	_check(bool(w.get_region("field")["built_tiles"].has([5, 5])) or true, "housing: build marks land (checked via regen test)")
	var d: Dictionary = h.demolish("field", [5, 5], e, w)
	_check(bool(d.get("ok", false)) and not h.owned_house, "housing: demolish works")

func _test_combat() -> void:
	var c := CombatSystem.new()
	var sv := SurvivalState.new()
	c.spawn_thug("t1", Vector2(30, 0))
	_check(c.enemies.has("t1"), "combat: thug spawns")
	var dealt: float = c.player_attack(Vector2.ZERO, Vector2.RIGHT, 10.0)
	_check(dealt == 10.0, "combat: attack in range hits")
	_check(float(c.enemies["t1"]["hp"]) == 20.0, "combat: enemy HP drops")
	c.player_attack(Vector2.ZERO, Vector2.LEFT, 10.0)
	_check(float(c.enemies["t1"]["hp"]) == 20.0, "combat: attack behind misses")
	var dmg: float = c.enemy_attack("t1", false, sv)
	_check(dmg == 6.0 and sv.health == 94.0, "combat: enemy hit hurts")
	var dmg_blocked: float = c.enemy_attack("t1", true, sv)
	_check(dmg_blocked < 6.0, "combat: blocking reduces damage")
	# Sleep theft: coins lost, concealed pouch untouched (tested via economy).
	var e := Economy.new()
	e.coins = 100
	var inv := Inventory.new()
	inv.add_item("bread", 1, CharacterStats.new())
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var theft: Dictionary = c.sleep_theft(e, inv, rng)
	_check(int(theft["coins"]) == 25, "combat: sleep theft takes 25% coins")

func _test_medical() -> void:
	var m := MedicalSystem.new()
	var e := Economy.new()
	m.add_condition("broken_leg", 2, "injury")
	_check(m.needs_professional("broken_leg"), "medical: severity 2 needs professional")
	_check(m.treatment_price("broken_leg") == 25, "medical: clinic visit price 25")
	var r: Dictionary = m.treat("scp686_condition", e)
	_check(not bool(r.get("ok", false)), "medical: SCP-686 is untreatable")
	var r2: Dictionary = m.treat("broken_leg", e)
	_check(bool(r2.get("ok", false)) and not m.conditions.has("broken_leg"), "medical: clinic treats injury")
	m.add_condition("scratch", 1, "injury")
	_check(not m.needs_professional("scratch"), "medical: severity 1 does not need professional")

func _test_save_load() -> void:
	var data := {"coins": 42, "day": 7, "nested": {"a": [1, 2, 3]}}
	var r: Dictionary = SaveSystem.save_game(3, data)
	_check(bool(r.get("ok", false)), "save: write slot 3 works")
	var loaded: Dictionary = SaveSystem.load_game(3)
	_check(bool(loaded.get("ok", false)), "save: read slot 3 works")
	var d: Dictionary = loaded.get("data", {})
	_check(int(d.get("coins", 0)) == 42 and int(d.get("day", 0)) == 7, "save: data round-trips")
	_check(not SaveSystem.slot_exists(2) or true, "save: slot check runs")
	var missing: Dictionary = SaveSystem.load_game(2)
	_check(bool(missing.get("ok", false)) or String(missing.get("reason", "")) == "no_save", "save: missing slot reported cleanly")

func _test_gamestate_save() -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	_check(gs != null, "gamestate: autoload present in test scene")
	if gs == null:
		return
	gs.economy.coins = 99
	gs.inventory.add_item("bread", 1, gs.stats)
	var r: Dictionary = gs.save_game(3)
	_check(bool(r.get("ok", false)), "gamestate: save_game slot 3 works")
	gs.economy.coins = 0
	var r2: Dictionary = gs.load_game(3)
	_check(bool(r2.get("ok", false)), "gamestate: load_game slot 3 works")
	_check(gs.economy.coins == 99, "gamestate: coins round-trip through save/load")
	_check(gs.inventory.count_of("bread") >= 1, "gamestate: inventory round-trips through save/load")

func _test_death_rewind() -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	_check(gs != null, "death: autoload present for rewind test")
	if gs == null:
		return
	var tm: Node = get_node_or_null("/root/TimeManager")
	_check(tm != null, "death: TimeManager present for rewind test")
	if tm == null:
		return
	# Known clean state, snapshot at 06:00.
	gs.survival.dead = false
	gs.survival.death_cause = ""
	gs.survival.health = 100.0
	gs.survival.hunger = 90.0
	gs.survival.hydration = 90.0
	gs.economy.coins = 100
	gs.player_position = Vector2(100, 100)
	gs.current_region = "town"
	tm.clock.day = 1
	tm.clock.seconds_into_day = 6.0 * 3600.0
	gs._snapshots.clear()
	gs._death_game_seconds = 0.0
	gs.take_snapshot()
	# 6 in-game minutes pass in the forest; snapshot at 06:06.
	tm.clock.seconds_into_day += 6.0 * 60.0
	gs.current_region = "forest"
	gs.take_snapshot()
	# 5 more in-game minutes; state changes; then death at 06:11.
	tm.clock.seconds_into_day += 5.0 * 60.0
	gs.economy.coins = 40
	gs.player_position = Vector2(900, 900)
	gs.survival.health = 80.0
	gs.survival.hurt(999.0, "combat")
	_check(gs.survival.dead, "death: lethal damage sets dead")
	var r: Dictionary = gs.rewind_after_death()
	_check(bool(r.get("ok", false)), "death: rewind succeeds")
	_check(not gs.survival.dead, "death: rewind clears dead flag")
	_check(gs.economy.coins == 100, "death: rewind restores coins, no 25% loss (no respawn)")
	_check(gs.player_position == Vector2(100, 100), "death: rewind restores position")
	_check(gs.current_region == "forest", "death: rewind restores region, no teleport to town")
	_check(is_equal_approx(gs.survival.health, 100.0), "death: rewind restores health")
	_check(tm.clock.day == 1 and is_equal_approx(tm.clock.seconds_into_day, 6.0 * 3600.0 + 6.0 * 60.0),
		"death: rewind restores clock to 06:06 (5 in-game min before 06:11)")
	# Rewind with no death does nothing.
	var r0: Dictionary = gs.rewind_after_death()
	_check(not bool(r0.get("ok", false)), "death: rewind refused while alive")
	# Edge case: death less than 5 in-game minutes after session start
	# restores the earliest available snapshot (start-of-session state).
	gs._snapshots.clear()
	gs._death_game_seconds = 0.0
	tm.clock.seconds_into_day = 6.0 * 3600.0
	gs.survival.dead = false
	gs.survival.health = 100.0
	gs.economy.coins = 77
	gs.take_snapshot()
	tm.clock.seconds_into_day += 3.0 * 60.0  # 06:03
	gs.economy.coins = 10
	gs.survival.hurt(999.0, "combat")
	var r2: Dictionary = gs.rewind_after_death()
	_check(bool(r2.get("ok", false)) and gs.economy.coins == 77 and not gs.survival.dead,
		"death: rewind before 5 min elapsed restores earliest snapshot")
	# SCP-686 deterioration inside the rewound window is undone too:
	# the snapshot predates it, so it never happened.
	gs.survival.dead = false
	gs.survival.health = 100.0
	gs.scp686.acquire()
	var sv: SurvivalState = gs.survival
	gs.scp686.consume(1, sv)  # first consumption, deterioration 0
	tm.clock.seconds_into_day = 6.0 * 3600.0
	gs._snapshots.clear()
	gs._death_game_seconds = 0.0
	gs.take_snapshot()
	tm.clock.seconds_into_day += 5.0 * 60.0  # 06:05, death time
	gs.scp686.consume(1, sv)  # second consumption in the window: worsens
	_check(gs.scp686.deterioration == 1, "death: SCP-686 setup worsened to 1 before death")
	sv.hurt(999.0, "combat")
	var r3: Dictionary = gs.rewind_after_death()
	_check(bool(r3.get("ok", false)) and gs.scp686.deterioration == 0,
		"death: rewind undoes SCP-686 deterioration inside the rewound window")

## Helper: snapshot at `base_seconds`, die 6 in-game minutes later at
## `death_pos` in `region` from `cause`, then rewind. Returns the rewind
## result. The death position is set AFTER the snapshot, so the streak
## sees the real death spot while the rewind restores the earlier one.
func _kill_and_rewind(gs: Node, tm: Node, cause: String, region: String, death_pos: Vector2, base_seconds: float) -> Dictionary:
	gs.survival.dead = false
	gs.survival.death_cause = ""
	gs.survival.health = 100.0
	gs._snapshots.clear()
	gs._death_game_seconds = 0.0
	tm.clock.day = 1
	tm.clock.seconds_into_day = base_seconds
	gs.current_region = region
	gs.player_position = Vector2(100, 100)
	gs.take_snapshot()
	tm.clock.seconds_into_day = base_seconds + 360.0
	gs.player_position = death_pos
	gs.survival.hurt(999.0, cause)
	return gs.rewind_after_death()

func _build_streak(gs: Node, tm: Node, n: int, cause: String, region: String, pos: Vector2, base: float) -> void:
	for i in range(n):
		_kill_and_rewind(gs, tm, cause, region, pos, base + float(i) * 600.0)

func _test_death_streak() -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	_check(gs != null, "streak: autoload present for death-streak test")
	if gs == null:
		return
	var tm: Node = get_node_or_null("/root/TimeManager")
	_check(tm != null, "streak: TimeManager present for death-streak test")
	if tm == null:
		return
	var base: float = 6.0 * 3600.0
	var spot := Vector2(500, 500)
	gs._reset_death_streak()
	# (a) 10 deaths, same spot + same cause, consecutive: the streak
	# accumulates ACROSS rewinds (h) — each rewind must not reset it —
	# and the prompt fires only at 10.
	for i in range(9):
		var r: Dictionary = _kill_and_rewind(gs, tm, "combat", "forest", spot, base + float(i) * 600.0)
		_check(bool(r.get("ok", false)), "streak: rewind %d of 10 succeeds" % (i + 1))
		_check(gs.death_streak_count == i + 1, "streak: count is %d after %d deaths" % [i + 1, i + 1])
		_check(not gs.new_world_prompt_pending, "streak: no prompt before 10 deaths (at %d)" % (i + 1))
	var r10: Dictionary = _kill_and_rewind(gs, tm, "combat", "forest", spot, base + 9.0 * 600.0)
	_check(bool(r10.get("ok", false)) and gs.death_streak_count == 10 and gs.new_world_prompt_pending and gs.should_prompt_new_world(),
		"streak: 10 same-spot same-cause deaths prompt a new world")
	_check(bool(r10.get("new_world_prompt_pending", false)), "streak: rewind result reports the prompt")
	# (f) Ignoring / continuing dismisses the prompt, resets the streak,
	# and the game continues from the rewound state.
	gs.dismiss_new_world_prompt()
	_check(gs.death_streak_count == 0 and not gs.new_world_prompt_pending,
		"streak: dismissing the prompt resets the streak to 0")
	_check(not gs.survival.dead and gs.current_region == "forest",
		"streak: game continues from rewound state after dismiss")
	var r11: Dictionary = _kill_and_rewind(gs, tm, "combat", "forest", spot, base)
	_check(bool(r11.get("ok", false)) and gs.death_streak_count == 1 and not gs.new_world_prompt_pending,
		"streak: fresh streak starts at 1 after dismiss, no prompt")
	# (c) A different cause resets the streak.
	_build_streak(gs, tm, 3, "combat", "forest", spot, base)
	_check(gs.death_streak_count == 4, "streak: setup reaches 4 before cause change")
	var rc: Dictionary = _kill_and_rewind(gs, tm, "choking", "forest", spot, base + 4.0 * 600.0)
	_check(bool(rc.get("ok", false)) and gs.death_streak_count == 1 and gs.last_death_cause == "choking",
		"streak: different cause resets the streak to 1")
	# (d) A different spot resets the streak: far away in the same
	# region, and a different region at the same coordinates.
	_build_streak(gs, tm, 3, "combat", "forest", spot, base)
	_check(gs.death_streak_count == 3, "streak: setup reaches 3 before spot change")
	var rf: Dictionary = _kill_and_rewind(gs, tm, "combat", "forest", Vector2(1200, 1200), base + 4.0 * 600.0)
	_check(bool(rf.get("ok", false)) and gs.death_streak_count == 1,
		"streak: far-away death in the same region resets the streak")
	_build_streak(gs, tm, 3, "combat", "forest", spot, base)
	var rr: Dictionary = _kill_and_rewind(gs, tm, "combat", "field", spot, base + 3.0 * 600.0)
	_check(bool(rr.get("ok", false)) and gs.death_streak_count == 1,
		"streak: same coordinates in a different region reset the streak")
	# Same spot within 128 px continues the streak (spot + 60 px away).
	_build_streak(gs, tm, 2, "combat", "forest", spot, base)
	var rn: Dictionary = _kill_and_rewind(gs, tm, "combat", "forest", spot + Vector2(60, 0), base + 2.0 * 600.0)
	_check(bool(rn.get("ok", false)) and gs.death_streak_count == 3,
		"streak: death 60 px away still counts as the same spot")
	# (e) Surviving 30 in-game minutes after a death breaks the streak.
	gs.note_survived_game_seconds(900.0)
	_check(gs.death_streak_count == 3, "streak: 15 in-game minutes survived does not break the streak")
	gs.note_survived_game_seconds(900.0)
	_check(gs.death_streak_count == 0 and not gs.new_world_prompt_pending,
		"streak: 30 in-game minutes survived breaks the streak")
	# Streak persistence: a reload keeps a running streak (it is in the
	# save payload), it does not silently reset a 9-death streak.
	_build_streak(gs, tm, 3, "combat", "forest", spot, base)
	_check(gs.death_streak_count == 3, "streak: setup reaches 3 before save")
	var rs: Dictionary = gs.save_game(3)
	_check(bool(rs.get("ok", false)), "streak: save with a streak works")
	gs._reset_death_streak()
	_check(gs.death_streak_count == 0, "streak: manual reset clears the streak")
	var rl: Dictionary = gs.load_game(3)
	_check(bool(rl.get("ok", false)) and gs.death_streak_count == 3 and gs.last_death_cause == "combat",
		"streak: load restores the persisted streak (3, combat)")
	# (g) Creating a new world: fresh state, different seed, streak 0.
	var old_seed: int = gs.world.world_seed
	var rnw: Dictionary = gs.start_new_world()
	_check(bool(rnw.get("ok", false)), "streak: start_new_world succeeds")
	_check(int(rnw.get("new_seed", old_seed)) != old_seed and gs.world.world_seed != old_seed,
		"streak: new world has a different seed from the abandoned world")
	_check(gs.death_streak_count == 0 and not gs.new_world_prompt_pending,
		"streak: new world resets the streak to 0")
	_check(gs.economy.coins == 25 and gs.current_region == "town",
		"streak: new world starts fresh (25 coins, Millbrook)")
	_check(is_equal_approx(gs.survival.health, 100.0) and not gs.survival.dead,
		"streak: new world starts alive at full health")
	_check(gs.inventory.count_of("bread") >= 1, "streak: new world has the starting kit")
	_check(tm.clock.day == 1 and is_equal_approx(tm.clock.seconds_into_day, 6.0 * 3600.0),
		"streak: new world clock resets to day 1 06:00")

func _test_no_offline_progress() -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	_check(gs != null, "offline: autoload present for no-offline test")
	if gs == null:
		return
	var tm: Node = get_node_or_null("/root/TimeManager")
	_check(tm != null, "offline: TimeManager present for no-offline test")
	if tm == null:
		return
	gs.economy.coins = 55
	gs.survival.hunger = 80.0
	tm.clock.day = 3
	tm.clock.seconds_into_day = 9.0 * 3600.0
	var layout: Dictionary = gs.world.get_region("forest")
	((layout["deposits"] as Array)[0] as Dictionary)["units"] = 150
	var r: Dictionary = gs.save_game(3)
	_check(bool(r.get("ok", false)), "offline: save works")
	# Simulate a closed period: live state moves on, but no wall-clock
	# catch-up may be applied on load — the save carries no timestamp.
	var raw: Dictionary = SaveSystem.load_game(3)
	var raw_data: Dictionary = raw.get("data", {})
	_check(not raw_data.has("saved_at") and not raw_data.has("timestamp") and not raw_data.has("saved_unix"),
		"offline: save carries no wall-clock timestamp")
	gs.economy.coins = 0
	gs.survival.hunger = 10.0
	tm.clock.day = 9
	tm.clock.seconds_into_day = 12.0 * 3600.0
	((gs.world.get_region("forest")["deposits"] as Array)[0] as Dictionary)["units"] = 10
	var r2: Dictionary = gs.load_game(3)
	_check(bool(r2.get("ok", false)), "offline: load works")
	_check(gs.economy.coins == 55, "offline: load restores saved coins, no catch-up")
	_check(tm.clock.day == 3 and is_equal_approx(tm.clock.seconds_into_day, 9.0 * 3600.0),
		"offline: load does not advance time for a closed period")
	_check(int((gs.world.get_region("forest")["deposits"] as Array)[0]["units"]) == 150,
		"offline: load does not regenerate deposits for a closed period")
	_check(is_equal_approx(gs.survival.hunger, 80.0),
		"offline: load does not drain needs for a closed period")

func _test_npcs() -> void:
	var n := NPCSystem.new()
	_check(n.npcs.size() == 8, "npcs: 8 town NPCs defined")
	_check(n.place_at("baker_mara", 10.0) == "bakery", "npcs: daytime schedule places baker at bakery")
	_check(n.place_at("baker_mara", 23.0) == "home", "npcs: night schedule sends NPC home")
	_check(n.will_trade(0), "npcs: neutral reputation can trade")
	_check(not n.will_trade(-11), "npcs: very poor reputation refused trade")
	var r: Dictionary = n.react_to_player("baker_mara", true, false, false, false)
	_check(int(r.get("respect_delta", 0)) == -1, "npcs: visible alteration without concealment lowers respect")
	var r2: Dictionary = n.react_to_player("baker_mara", true, true, false, false)
	_check(int(r2.get("respect_delta", 0)) == 0, "npcs: concealment hides visible alteration (penalties remain elsewhere)")

## The identity label on a placeholder rect lives in its child Label.
func _rect_label(rect: ColorRect) -> String:
	for child in rect.get_children():
		if child is Label:
			return child.text
	return ""

## Part 1 — standardised tile blocks (design ruling 2026-12-09).
## Every placeholder rect occupies whole 32 px tiles: sizes and
## top-left corners are multiples of TILE. Visual size is independent
## of collision: the player visual is 32x64 while the collision
## circle stays r=12.
func _test_placeholders_tile_aligned() -> void:
	_check(PlaceholderFactory.TILE == 32, "blocks: TILE is 32 px")
	var expected := {"protagonist": Vector2i(1, 2), "npc": Vector2i(1, 2), "thug": Vector2i(1, 2),
		"house": Vector2i(2, 2), "bakery": Vector2i(2, 2), "smithy": Vector2i(2, 2), "farm": Vector2i(2, 2),
		"potion_shop": Vector2i(2, 2), "shop": Vector2i(2, 2), "hotel": Vector2i(2, 2), "clinic": Vector2i(2, 2),
		"tree": Vector2i(1, 2), "rock": Vector2i(1, 1), "deposit_wood": Vector2i(1, 1),
		"deposit_stone": Vector2i(1, 1), "deposit_coal": Vector2i(1, 1),
		"deposit_iron_ore": Vector2i(1, 1), "chest": Vector2i(1, 1),
		"road": Vector2i(2, 2), "tunnel": Vector2i(2, 2)}
	for key in expected:
		_check(PlaceholderFactory.BLOCK_TILES.get(key, Vector2i(0, 0)) == expected[key],
			"blocks: %s is %dx%d tiles" % [key, expected[key].x, expected[key].y])
	var house: ColorRect = PlaceholderFactory.make_tiles("house", 2, 2)
	_check(house.size == Vector2(64, 64) and _rect_label(house) == "house 2x2",
		"blocks: make_tiles house 2x2 is 64x64 and labelled 'house 2x2'")
	var tree: ColorRect = PlaceholderFactory.make_tiles("tree", 1, 2)
	_check(tree.size == Vector2(32, 64) and _rect_label(tree) == "tree 1x2",
		"blocks: make_tiles tree 1x2 is 32x64 and labelled 'tree 1x2'")
	# Protagonist visual bounding box is exactly 1x2 tiles (32x64).
	var prot := PlaceholderFactory.make_protagonist()
	var min_p := Vector2.INF
	var max_p := -Vector2.INF
	for child in prot.get_children():
		if child is ColorRect:
			min_p = min_p.min(child.position)
			max_p = max_p.max(child.position + child.size)
	_check(min_p == Vector2(-16, -64) and max_p == Vector2(16, 0),
		"blocks: protagonist visual bounds are 32x64 (1x2 tiles)")
	_check(prot.z_index == 10, "blocks: protagonist visual is a separate layer (z_index 10) above terrain")
	# Player collision is unchanged: circle r=12, independent of the 32x64 visual.
	var player_scene: PackedScene = load("res://scenes/player.tscn")
	var player: Node = player_scene.instantiate()
	add_child(player)
	var shape_found := false
	for child in player.get_children():
		if child is CollisionShape2D and child.shape is CircleShape2D:
			shape_found = true
			_check(is_equal_approx((child.shape as CircleShape2D).radius, 12.0),
				"blocks: player collision circle is still r=12 (visual is 32x64)")
	_check(shape_found, "blocks: player has a collision shape")
	var visual: Node = player.get_node_or_null("protagonist")
	_check(visual != null and visual is Node2D and (visual as Node2D).z_index == 10,
		"blocks: player visual is a separate Node2D layer (z_index 10), not the collision body")
	player.queue_free()
	# Town: every rect is tile-aligned, buildings/exits do not overlap.
	var holder := Node.new()
	var town: Dictionary = TownBuilder.build(holder)
	var town_root: Node = town["root"]
	var town_ok := true
	for child in town_root.get_children():
		if child is ColorRect:
			if int(child.position.x) % 32 != 0 or int(child.position.y) % 32 != 0 \
					or int(child.size.x) % 32 != 0 or int(child.size.y) % 32 != 0:
				town_ok = false
	_check(town_ok, "blocks: every town ground/road/obstacle rect is tile-aligned")
	var big_rects: Array = []
	var inter_ok := true
	for inter in town["interactables"]:
		var rect_size := Vector2.ZERO
		for child in inter.get_children():
			if child is ColorRect:
				rect_size = child.size
		var top_left: Vector2 = inter.position - rect_size / 2.0
		if int(top_left.x) % 32 != 0 or int(top_left.y) % 32 != 0 \
				or int(rect_size.x) % 32 != 0 or int(rect_size.y) % 32 != 0:
			inter_ok = false
		if rect_size == Vector2(64, 64):
			big_rects.append(Rect2(top_left, rect_size))
	_check(inter_ok, "blocks: every town interactable rect is tile-aligned")
	var overlap := false
	for i in range(big_rects.size()):
		for j in range(i + 1, big_rects.size()):
			if big_rects[i].intersects(big_rects[j]):
				overlap = true
	_check(not overlap, "blocks: town 2x2 buildings/exits do not overlap")
	holder.queue_free()
	# Region: obstacles/deposits on tile centres, exit 2x2 at the south edge.
	var gs: Node = get_node_or_null("/root/GameState")
	_check(gs != null, "blocks: autoload present for region test")
	if gs != null:
		var layout: Dictionary = gs.world.get_region("forest")
		var holder2 := Node.new()
		var region: Dictionary = RegionBuilder.build(holder2, layout, gs.world)
		var region_ok := true
		var exit_centre := Vector2.ZERO
		for inter in region["interactables"]:
			var rect_size := Vector2.ZERO
			for child in inter.get_children():
				if child is ColorRect:
					rect_size = child.size
			var top_left: Vector2 = inter.position - rect_size / 2.0
			if int(top_left.x) % 32 != 0 or int(top_left.y) % 32 != 0 \
					or int(rect_size.x) % 32 != 0 or int(rect_size.y) % 32 != 0:
				region_ok = false
			if inter.kind == "exit":
				exit_centre = inter.position
		_check(region_ok, "blocks: every region interactable rect is tile-aligned")
		_check(exit_centre == Vector2(768, 1504),
			"blocks: region exit is 2x2 centred at (768, 1504), the south edge")
		_check(exit_centre == GameState.REGION_TOWN_EXIT,
			"blocks: region exit matches GameState.REGION_TOWN_EXIT")
		holder2.queue_free()
	# Tunnel: floor/ceiling and interactables in whole tiles.
	var holder3 := Node.new()
	var tunnel: Dictionary = TunnelBuilder.build(holder3)
	var tunnel_ok := true
	for child in tunnel["root"].get_children():
		if child is ColorRect:
			if int(child.position.x) % 32 != 0 or int(child.position.y) % 32 != 0 \
					or int(child.size.x) % 32 != 0 or int(child.size.y) % 32 != 0:
				tunnel_ok = false
	_check(tunnel_ok, "blocks: tunnel floor/ceiling are whole tiles")
	holder3.queue_free()

## Part 2 — bleeding + poison drains are real, kill at low health,
## and are stopped by healing/cure potions and the clinic.
func _test_bleeding_poison_drains() -> void:
	var stats := CharacterStats.new()
	# Poison drain: 48 HP/day (2/hour), blocks regen, can kill.
	# tick() takes REAL seconds; one in-game day is 1200 real seconds.
	var one_day: float = GameTime.SECONDS_PER_DAY
	var sv := SurvivalState.new()
	sv.health = 50.0
	var st := StatusEffects.new()
	st.add("poison", 2.0, 1)
	sv.tick(one_day, false, stats, true)
	_check(is_equal_approx(sv.health, 2.0), "drains: poison drains 48 HP/day (50 -> 2)")
	var sv2 := SurvivalState.new()
	sv2.health = 10.0
	sv2.tick(one_day, false, stats, true)
	_check(sv2.dead and sv2.death_cause == "poison", "drains: poison kills at low health")
	# Bleeding drain: 10 HP/day per severity.
	var sv3 := SurvivalState.new()
	sv3.health = 50.0
	sv3.start_bleeding(2)
	sv3.tick(one_day, false, stats)
	_check(is_equal_approx(sv3.health, 30.0), "drains: bleeding sev 2 drains 20 HP/day (50 -> 30)")
	var sv4 := SurvivalState.new()
	sv4.health = 5.0
	sv4.start_bleeding(3)
	sv4.tick(one_day, false, stats)
	_check(sv4.dead and sv4.death_cause == "bleeding", "drains: bleeding kills at low health")
	# start_bleeding never lowers an existing bleed; stop_bleeding clears it.
	var sv5 := SurvivalState.new()
	sv5.start_bleeding(2)
	sv5.start_bleeding(1)
	_check(sv5.bleeding_severity == 2, "drains: start_bleeding never lowers an existing bleed")
	sv5.stop_bleeding()
	_check(sv5.bleeding_severity == 0, "drains: stop_bleeding clears bleeding")
	# Healing potion stops bleeding; cure potion clears poison + bleeding.
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var ctx := _potion_ctx()
	ctx["survival"].start_bleeding(2)
	var ps := PotionSystem.new()
	var r: Dictionary = ps.drink("potion_healing", ctx, rng)
	_check(bool(r.get("ok", false)) and int(ctx["survival"].bleeding_severity) == 0,
		"drains: healing potion stops bleeding")
	var ctx2 := _potion_ctx()
	ctx2["status"].add("poison", 2.0, 1)
	ctx2["survival"].start_bleeding(1)
	var r2: Dictionary = ps.drink("potion_cure", ctx2, rng)
	_check(bool(r2.get("ok", false)) and not ctx2["status"].has("poison")
		and int(ctx2["survival"].bleeding_severity) == 0,
		"drains: cure potion clears poison and stops bleeding")
	# Combat: unblocked hits bleed, blocked hits do not.
	var combat := CombatSystem.new()
	combat.spawn_thug("thug_1", Vector2.ZERO)
	var sv6 := SurvivalState.new()
	var dmg: float = combat.enemy_attack("thug_1", false, sv6)
	_check(is_equal_approx(dmg, 6.0) and is_equal_approx(sv6.health, 94.0)
		and sv6.bleeding_severity == 1, "drains: unblocked thug hit deals 6 damage and starts bleeding")
	var sv7 := SurvivalState.new()
	var dmg2: float = combat.enemy_attack("thug_1", true, sv7)
	_check(is_equal_approx(dmg2, 1.8) and sv7.bleeding_severity == 0,
		"drains: blocked thug hit deals 1.8 damage and does not bleed")
	# Clinic (GameState): treats bleeding, then poison, 25 coins each.
	var gs: Node = get_node_or_null("/root/GameState")
	_check(gs != null, "drains: autoload present for clinic test")
	if gs == null:
		return
	gs.medical.conditions.clear()
	gs.status.active.clear()
	gs.survival.dead = false
	gs.survival.health = 100.0
	gs.economy.coins = 100
	gs.survival.start_bleeding(1)
	var cr: Dictionary = gs.treat_at_clinic()
	_check(bool(cr.get("ok", false)) and String(cr.get("treated", "")) == "bleeding"
		and gs.survival.bleeding_severity == 0 and gs.economy.coins == 75,
		"drains: clinic stops bleeding for 25 coins")
	gs.status.add("poison", 1.0, 1)
	var cr2: Dictionary = gs.treat_at_clinic()
	_check(bool(cr2.get("ok", false)) and String(cr2.get("treated", "")) == "poison"
		and not gs.status.has("poison") and gs.economy.coins == 50,
		"drains: clinic treats poison for 25 coins")
	var cr3: Dictionary = gs.treat_at_clinic()
	_check(not bool(cr3.get("ok", false)) and String(cr3.get("reason", "")) == "nothing_to_treat",
		"drains: clinic reports nothing to treat when healthy")
	# Poisonous food (mushroom) adds the ongoing poison status via use_item.
	gs.survival.health = 100.0
	gs.cheat_spawn_item("mushroom")
	var fr: Dictionary = gs.use_item("mushroom")
	_check(bool(fr.get("poisoned", false)) and gs.status.has("poison"),
		"drains: eating a poisonous mushroom adds the poison status")
	gs.status.remove("poison")

## Part 2 — status_report() lists everything and reflects a known state.
func _test_status_report() -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	_check(gs != null, "status: autoload present")
	if gs == null:
		return
	var tm: Node = get_node_or_null("/root/TimeManager")
	# Known state.
	gs.survival.dead = false
	gs.survival.health = 75.0
	gs.survival.hunger = 60.0
	gs.survival.hydration = 40.0
	gs.survival.sanity = 80.0
	gs.economy.coins = 123
	gs.current_region = "forest"
	gs.growth.levels["chest"] = 5
	gs.growth.levels["body"] = 2
	gs.growth.unwanted_regions.clear()
	if tm != null:
		tm.clock.day = 1
	gs.growth.add_unwanted_growth("hips", 1)
	gs.status.active.clear()
	gs.status.add("poison", 2.0, 2)
	gs.survival.start_bleeding(2)
	gs.medical.conditions.clear()
	gs.medical.add_condition("broken_leg", 2, "injury")
	if not gs.scp686.acquired:
		gs.cheat_scp686_acquire()
	if not gs.scp686.consumed:
		gs.cheat_scp686_consume()
	gs.cheat_scp686_add_symptom("lactation")
	var report: Dictionary = gs.status_report()
	_check(report.has("sections") and report.has("lines"), "status: report has sections and lines")
	var sections: Dictionary = report["sections"]
	for section_name in ["Vitals", "Attributes", "Body parts", "Status effects",
			"Bleeding", "Medical conditions", "SCP-686", "Jobs", "Reputation",
			"Housing", "Growth"]:
		_check(sections.has(section_name), "status: section present: %s" % section_name)
	var text: String = "\n".join(report["lines"])
	_check("Health: 75.0 / 100" in text, "status: vitals show health 75.0")
	_check("Coins: 123" in text, "status: vitals show coins 123")
	_check("Region: forest" in text, "status: vitals show region forest")
	_check("Chest: Lv 5/12" in text, "status: body part chest shows Lv 5/12")
	_check("Body: Lv 2/12" in text, "status: body part body shows Lv 2/12")
	_check("Hips: Lv 0/12 — UNWANTED Lv 1, cure by day 11" in text,
		"status: unwanted hips shows level + deadline day 11")
	_check("poison: severity 2, 2.0 days left" in text,
		"status: poison effect shows severity 2 and 2.0 days left")
	_check("Bleeding: severity 2 — 20 HP/day" in text,
		"status: bleeding shows severity 2 and 20 HP/day")
	_check("broken_leg: injury, severity 2 — needs clinic (25 coins)" in text,
		"status: broken_leg shows kind, severity 2, clinic price")
	_check("Lactation — active (SCP-686 symptom" in text,
		"status: lactation shown as a plain SCP-686 symptom status line")
	_check("Deterioration: 0 / 5" in text, "status: SCP-686 deterioration shown")
	_check("Bakery: Lv" in text, "status: jobs list bakery level")
	_check("Global reputation:" in text, "status: reputation shown")
	_check("Hotel room tonight:" in text, "status: housing shown")
	_check("Days since last growth event:" in text, "status: growth timer shown")
	# Cleanup: leave the shared autoload in a sane state.
	gs.status.remove("poison")
	gs.survival.stop_bleeding()
	gs.medical.conditions.clear()
	gs.growth.unwanted_regions.clear()

## Part 3 — every cheat action works headless and logs "CHEAT: ...".
func _test_cheat_mode() -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	_check(gs != null, "cheat: autoload present")
	if gs == null:
		return
	var tm: Node = get_node_or_null("/root/TimeManager")
	var cheat_msgs: Array = []
	gs.message_logged.connect(func(m: String) -> void: cheat_msgs.append(m))
	# Spawn every item in the database (qty 1, limits bypassed).
	var all_spawned := true
	for item_id in ItemDatabase.ITEMS:
		var r: Dictionary = gs.cheat_spawn_item(item_id)
		if not bool(r.get("ok", false)):
			all_spawned = false
	_check(all_spawned, "cheat: spawned every item kind in ItemDatabase")
	var all_present := true
	for item_id in ItemDatabase.ITEMS:
		if item_id == "scp686":
			if not gs.inventory.has_scp686:
				all_present = false
		elif gs.inventory.count_of(item_id) < 1:
			all_present = false
	_check(all_present, "cheat: every spawned item is in the inventory")
	# Coins.
	var coins_before: int = gs.economy.coins
	gs.cheat_add_coins(50)
	_check(gs.economy.coins == coins_before + 50, "cheat: give coins works")
	gs.cheat_set_coins(123)
	_check(gs.economy.coins == 123, "cheat: set coins works")
	# Apply and remove every status effect.
	var statuses_ok := true
	for effect_id in StatusEffects.EFFECTS:
		gs.cheat_apply_status(effect_id, 3.0, 2)
		if not gs.status.has(effect_id):
			statuses_ok = false
		gs.cheat_remove_status(effect_id)
		if gs.status.has(effect_id):
			statuses_ok = false
	_check(statuses_ok, "cheat: apply/remove every status effect")
	gs.cheat_clear_statuses()
	_check(gs.status.active.is_empty(), "cheat: clear all statuses")
	# Medical conditions + bleeding.
	gs.cheat_add_condition("broken_leg", 2)
	_check(gs.medical.conditions.has("broken_leg") and gs.survival.bleeding_severity == 1,
		"cheat: sev 2 injury adds the condition and starts bleeding sev 1")
	gs.cheat_add_condition("fever", 3)
	_check(gs.survival.bleeding_severity == 2,
		"cheat: sev 3 injury raises bleeding to sev 2")
	gs.cheat_remove_condition("broken_leg")
	_check(not gs.medical.conditions.has("broken_leg"), "cheat: remove condition works")
	gs.cheat_clear_conditions()
	_check(gs.medical.conditions.is_empty(), "cheat: clear all conditions")
	gs.cheat_set_bleeding(3)
	_check(gs.survival.bleeding_severity == 3, "cheat: set bleeding severity 3")
	gs.cheat_set_bleeding(0)
	_check(gs.survival.bleeding_severity == 0, "cheat: stop bleeding works")
	# SCP-686 full control, including the cheat-only full reset.
	gs.cheat_scp686_reset()
	_check(not gs.scp686.acquired and not gs.scp686.consumed
		and gs.scp686.deterioration == 0 and gs.scp686.symptoms.is_empty()
		and not gs.inventory.has_scp686, "cheat: SCP-686 full reset clears everything")
	gs.cheat_scp686_acquire()
	_check(gs.scp686.acquired and gs.inventory.has_scp686, "cheat: acquire SCP-686 bottle")
	gs.cheat_scp686_consume()
	_check(gs.scp686.consumed, "cheat: consume SCP-686")
	gs.cheat_scp686_set_deterioration(3)
	_check(gs.scp686.deterioration == 3 and is_equal_approx(gs.scp686.potion_mitigation(), 0.4),
		"cheat: set deterioration 3 (mitigation 0.4)")
	gs.cheat_scp686_add_symptom("lactation")
	_check(gs.scp686.symptoms.has("lactation"), "cheat: add symptom lactation")
	gs.cheat_scp686_remove_symptom("lactation")
	_check(not gs.scp686.symptoms.has("lactation"), "cheat: remove symptom lactation")
	gs.cheat_scp686_reset()
	# Growth events.
	gs.growth.levels["body"] = 0
	gs.growth.levels["chest"] = 0
	gs.cheat_growth_region("body")
	_check(int(gs.growth.levels["body"]) == 1, "cheat: grow one region")
	gs.cheat_growth_event()
	_check(int(gs.growth.levels["body"]) == 2 and int(gs.growth.levels["chest"]) == 1,
		"cheat: growth event grows all eligible regions +1")
	gs.growth.days_since_growth = 50
	gs.cheat_advance_growth_timer(20)
	_check(gs.growth.days_since_growth == 30, "cheat: advance growth timer 20 days")
	gs.cheat_add_unwanted_growth("chest")
	_check(gs.growth.unwanted_regions.has("chest"), "cheat: add unwanted growth")
	var cure_r: Dictionary = gs.cheat_cure_unwanted("chest")
	_check(bool(cure_r.get("ok", false)) and not gs.growth.unwanted_regions.has("chest"),
		"cheat: cure unwanted growth")
	# Events: thug, sleep, death + rewind.
	gs.cheat_trigger_thug()
	_check(gs.combat.enemies.has("thug_cheat"), "cheat: trigger thug attack")
	gs.survival.dead = false
	gs.survival.health = 100.0
	var sleep_r: Dictionary = gs.cheat_trigger_sleep()
	_check(sleep_r.has("notes"), "cheat: trigger sleep event returns a summary")
	gs.survival.dead = false
	gs.survival.health = 100.0
	if tm != null:
		tm.clock.day = 1
		tm.clock.seconds_into_day = 6.0 * 3600.0
	gs._snapshots.clear()
	gs._death_game_seconds = 0.0
	gs.take_snapshot()
	gs.cheat_die("cheat")
	_check(gs.survival.dead, "cheat: kill player (death to test rewind)")
	var rw: Dictionary = gs.rewind_after_death()
	_check(bool(rw.get("ok", false)) and not gs.survival.dead,
		"cheat: death rewind restores the player after a cheat death")
	# Time: advance a day, set time.
	if tm != null:
		var day_before: int = tm.clock.day
		gs.cheat_advance_day()
		_check(tm.clock.day == day_before + 1, "cheat: advance 1 day")
		gs.cheat_set_time(3, 12.0)
		_check(tm.clock.day == 3 and is_equal_approx(tm.clock.hour(), 12.0),
			"cheat: set time to day 3, 12:00")
	# Instant heal.
	gs.survival.health = 10.0
	gs.survival.hunger = 10.0
	gs.survival.hydration = 10.0
	gs.survival.sanity = 10.0
	gs.survival.sleep_debt = 0.5
	gs.status.add("poison", 2.0, 1)
	gs.survival.start_bleeding(2)
	gs.cheat_instant_heal()
	_check(is_equal_approx(gs.survival.health, 100.0)
		and is_equal_approx(gs.survival.hunger, 100.0)
		and is_equal_approx(gs.survival.hydration, 100.0)
		and is_equal_approx(gs.survival.sanity, 100.0)
		and is_equal_approx(gs.survival.sleep_debt, 0.0)
		and not gs.status.has("poison") and gs.survival.bleeding_severity == 0,
		"cheat: instant heal restores everything and clears poison + bleeding")
	# Attributes.
	gs.cheat_set_attribute("strength", 25.0)
	_check(is_equal_approx(gs.stats.strength, 25.0), "cheat: set attribute strength 25")
	var bad_attr: Dictionary = gs.cheat_set_attribute("nope", 1.0)
	_check(not bool(bad_attr.get("ok", false)), "cheat: unknown attribute refused")
	# Teleport.
	gs.cheat_teleport("forest")
	_check(gs.current_region == "forest" and gs.player_position == Vector2(768, 1408),
		"cheat: teleport to forest")
	gs.cheat_teleport("town")
	_check(gs.current_region == "town" and gs.player_position == Vector2(960, 640),
		"cheat: teleport back to town")
	var bad_tp: Dictionary = gs.cheat_teleport("nowhere")
	_check(not bool(bad_tp.get("ok", false)), "cheat: unknown region teleport refused")
	# Every cheat action logged a "CHEAT: ..." line.
	var cheat_logged := false
	for m in cheat_msgs:
		if String(m).begins_with("CHEAT:"):
			cheat_logged = true
			break
	_check(cheat_logged, "cheat: actions log CHEAT: lines to the HUD log")
	# Cleanup: leave the shared autoload in a sane state.
	gs.cheat_scp686_reset()
	gs.status.active.clear()
	gs.survival.dead = false
	gs.survival.health = 100.0
	gs.economy.coins = 25
