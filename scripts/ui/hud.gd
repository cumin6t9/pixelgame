class_name HUD
extends CanvasLayer
## In-code HUD: status bars, clock, coins, region, message log,
## inventory panel, shop panel, cheat menu, death screen.
## All values come from GameState / TimeManager — the HUD never owns
## gameplay state.

var _time_label: Label
var _coins_label: Label
var _region_label: Label
var _health_bar: ProgressBar
var _hunger_bar: ProgressBar
var _hydration_bar: ProgressBar
var _weight_label: Label
var _log: Label
var _log_lines: Array = []
var _inventory_panel: PanelContainer
var _inventory_list: VBoxContainer
var _shop_panel: PanelContainer
var _shop_list: VBoxContainer
var _cheat_panel: PanelContainer
var _cheat_sections: Dictionary = {}
var _status_panel: PanelContainer
var _status_label: Label
var _death_panel: PanelContainer
var _new_world_panel: PanelContainer
var _new_world_label: Label
var _confirm_new_world_panel: PanelContainer
var _pause_label: Label

func _ready() -> void:
	layer = 10
	var top := HBoxContainer.new()
	top.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top.add_theme_constant_override("separation", 24)
	add_child(top)
	_time_label = _label(top, "Day 1 06:00")
	_coins_label = _label(top, "0 coins")
	_region_label = _label(top, "Millbrook")
	_health_bar = _bar(top, "HP")
	_hunger_bar = _bar(top, "Food")
	_hydration_bar = _bar(top, "Water")
	_weight_label = _label(top, "0.0/15 kg")
	_log = Label.new()
	_log.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_log.position = Vector2(8, -120)
	_log.size = Vector2(700, 112)
	_log.add_theme_font_size_override("font_size", 13)
	_log.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(_log)
	_pause_label = Label.new()
	_pause_label.text = "PAUSED — Esc to resume"
	_pause_label.set_anchors_preset(Control.PRESET_CENTER)
	_pause_label.visible = false
	add_child(_pause_label)
	_inventory_panel = _make_panel("Inventory (Tab to close)", Vector2(300, 8))
	_inventory_list = _inventory_panel.get_child(0) as VBoxContainer
	_shop_panel = _make_panel("Shop (E to close)", Vector2(620, 8))
	_shop_list = _shop_panel.get_child(0) as VBoxContainer
	_cheat_panel = _make_panel("Cheat menu (F1 to close)", Vector2(300, 240))
	var cheat_box: VBoxContainer = _cheat_panel.get_child(0)
	_add_button(cheat_box, "Pause time", _on_cheat_pause)
	_add_button(cheat_box, "Time speed 1x", func() -> void: _set_time_scale(1.0))
	_add_button(cheat_box, "Time speed 4x", func() -> void: _set_time_scale(4.0))
	_add_button(cheat_box, "Save slot 1 (F5)", func() -> void: _save_slot(1))
	_add_button(cheat_box, "Load slot 1 (F9)", func() -> void: _load_slot(1))
	_add_button(cheat_box, "Items…", func() -> void: _show_cheat_section("Items"))
	_add_button(cheat_box, "Conditions…", func() -> void: _show_cheat_section("Conditions"))
	_add_button(cheat_box, "SCP-686…", func() -> void: _show_cheat_section("SCP-686"))
	_add_button(cheat_box, "Events…", func() -> void: _show_cheat_section("Events"))
	_add_button(cheat_box, "Vitals / attributes…", func() -> void: _show_cheat_section("Vitals"))
	_add_button(cheat_box, "Teleport…", func() -> void: _show_cheat_section("Teleport"))
	_build_cheat_sections()
	# Full status menu (C): every vital, attribute, body part level,
	# condition and system state, built from GameState.status_report().
	_status_panel = _make_panel("Status (C to close)", Vector2(40, 8))
	var status_box: VBoxContainer = _status_panel.get_child(0)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(680, 500)
	status_box.add_child(scroll)
	_status_label = Label.new()
	_status_label.add_theme_font_size_override("font_size", 13)
	_status_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	scroll.add_child(_status_label)
	_death_panel = _make_panel("You died", Vector2(480, 300))
	var death_box: VBoxContainer = _death_panel.get_child(0)
	_add_button(death_box, "Rewind 5 minutes — return to just before death", _on_rewind)
	# Repeated-death prompt (design ruling 2026-12-09): shown after the
	# rewind when the player has died 10 times in a row, same spot +
	# same cause. Prompt only — the player can always continue.
	_new_world_panel = _make_panel("You keep dying here", Vector2(400, 260))
	var nw_box: VBoxContainer = _new_world_panel.get_child(0)
	_new_world_label = Label.new()
	_new_world_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_new_world_label.custom_minimum_size = Vector2(360, 60)
	nw_box.add_child(_new_world_label)
	_add_button(nw_box, "Create new world", _on_new_world_create)
	_add_button(nw_box, "Continue in this world", _on_new_world_continue)
	# One confirmation before abandoning the current world.
	_confirm_new_world_panel = _make_panel("Start a new world?", Vector2(400, 260))
	var confirm_box: VBoxContainer = _confirm_new_world_panel.get_child(0)
	var confirm_label := Label.new()
	confirm_label.text = "This abandons the current world. Your old save file stays on disk until you next save in the new world — load it before then to go back."
	confirm_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	confirm_label.custom_minimum_size = Vector2(360, 60)
	confirm_box.add_child(confirm_label)
	_add_button(confirm_box, "Yes, start a new world", _on_new_world_confirm)
	_add_button(confirm_box, "Cancel", _on_new_world_cancel)

func _label(parent: Control, text: String) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", 14)
	parent.add_child(l)
	return l

func _bar(parent: Control, title: String) -> ProgressBar:
	var box := VBoxContainer.new()
	var l := Label.new()
	l.text = title
	l.add_theme_font_size_override("font_size", 11)
	box.add_child(l)
	var bar := ProgressBar.new()
	bar.min_value = 0
	bar.max_value = 100
	bar.value = 100
	bar.custom_minimum_size = Vector2(110, 14)
	bar.show_percentage = false
	box.add_child(bar)
	parent.add_child(box)
	return bar

func _make_panel(title: String, pos: Vector2) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.position = pos
	panel.visible = false
	var box := VBoxContainer.new()
	var title_label := Label.new()
	title_label.text = title
	box.add_child(title_label)
	panel.add_child(box)
	add_child(panel)
	return panel

func _add_button(parent: Control, text: String, fn: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.pressed.connect(fn)
	parent.add_child(b)
	return b

func update_from_state(gs: Node, tm: Node) -> void:
	if tm != null:
		_time_label.text = tm.clock.time_string() + (" (night)" if tm.clock.is_night() else "")
	_coins_label.text = "%d coins" % gs.economy.coins
	_region_label.text = gs.current_region
	_health_bar.value = gs.survival.health
	_hunger_bar.value = gs.survival.hunger
	_hydration_bar.value = gs.survival.hydration
	_weight_label.text = "%.1f/%.1f kg" % [gs.inventory.total_weight_kg(), gs.inventory.max_weight_kg(gs.stats)]
	if gs.survival.dead:
		_death_panel.visible = true
	# New-world prompt mirrors GameState: shown while pending, hidden
	# as soon as the player answers it (or the streak breaks). The
	# confirm panel stays up over the prompt until answered.
	if not gs.new_world_prompt_pending:
		_new_world_panel.visible = false
		_confirm_new_world_panel.visible = false
	elif not _confirm_new_world_panel.visible:
		_new_world_label.text = "You have died %d times in a row here to %s. Create a new world?" % [gs.death_streak_count, gs.last_death_cause]
		_new_world_panel.visible = true

func log_message(text: String) -> void:
	_log_lines.append(text)
	if _log_lines.size() > 5:
		_log_lines.pop_front()
	_log.text = "\n".join(_log_lines)

func toggle_inventory(gs: Node) -> void:
	_inventory_panel.visible = not _inventory_panel.visible
	if _inventory_panel.visible:
		_rebuild_inventory(gs)

func _rebuild_inventory(gs: Node) -> void:
	for child in _inventory_list.get_children():
		if child is Button:
			child.queue_free()
	for key in gs.inventory.entries:
		var base_id: String = key.split("#")[0]
		var def: Dictionary = ItemDatabase.get_item(base_id)
		var label_text: String = "%s x%d (%.1f kg)" % [def.get("name", base_id), int(gs.inventory.entries[key]), float(def.get("weight_kg", 0.0))]
		var b := Button.new()
		b.text = "Use: " + label_text
		b.pressed.connect(func() -> void: _use_item(gs, base_id))
		_inventory_list.add_child(b)
	if gs.inventory.has_scp686:
		var scp_btn := Button.new()
		scp_btn.text = "Drink: SCP-686 (bound — cannot be removed)"
		scp_btn.pressed.connect(func() -> void: _use_item(gs, "scp686"))
		_inventory_list.add_child(scp_btn)

func _use_item(gs: Node, item_id: String) -> void:
	var result: Dictionary = gs.use_item(item_id)
	if bool(result.get("ok", false)):
		log_message("Used %s." % item_id)
	elif bool(result.get("choked", false)):
		log_message("You choked while eating!")
		if bool(result.get("died", false)):
			log_message("You died choking.")
	else:
		log_message("Could not use %s: %s" % [item_id, String(result.get("reason", "?"))])
	_rebuild_inventory(gs)

func show_shop(gs: Node, shop_kind: String) -> void:
	_shop_panel.visible = true
	for child in _shop_list.get_children():
		if child is Button:
			child.queue_free()
	var stock: Array = []
	if shop_kind == "potions":
		stock = ["potion_healing", "potion_growth_timer", "potion_growth_instant",
			"potion_growth_region", "potion_strength", "potion_speed",
			"potion_cure", "potion_mysterious"]
	else:
		stock = ["bread", "stew", "apple", "water_bottle", "bag_small",
			"bag_large", "concealed_pouch", "stick", "iron_sword"]
	for item_id in stock:
		var def: Dictionary = ItemDatabase.get_item(item_id)
		var price: int = gs.economy.price_for(int(def.get("price", 0)))
		var b := Button.new()
		b.text = "%s — %d coins" % [def.get("name", item_id), price]
		b.pressed.connect(func() -> void: _buy(gs, item_id))
		_shop_list.add_child(b)

func _buy(gs: Node, item_id: String) -> void:
	var result: Dictionary = gs.buy_item(item_id)
	if bool(result.get("ok", false)):
		log_message("Bought %s for %d coins." % [item_id, int(result.get("price", 0))])
	else:
		log_message("Could not buy: %s" % String(result.get("reason", "?")))

func hide_shop() -> void:
	_shop_panel.visible = false

func toggle_cheat() -> void:
	_cheat_panel.visible = not _cheat_panel.visible
	if not _cheat_panel.visible:
		for section in _cheat_sections.values():
			(section as PanelContainer).visible = false

## Status menu (C): renders GameState.status_report() lines verbatim.
func toggle_status(gs: Node) -> void:
	if _status_panel.visible:
		_status_panel.visible = false
		return
	var report: Dictionary = gs.status_report()
	_status_label.text = "\n".join(report.get("lines", []))
	_status_panel.visible = true

func _show_cheat_section(section_name: String) -> void:
	for key in _cheat_sections:
		(_cheat_sections[key] as PanelContainer).visible = key == section_name

func _cheat_section(section_name: String, pos: Vector2) -> VBoxContainer:
	var panel := _make_panel("Cheat: %s (F1 to close)" % section_name, pos)
	_cheat_sections[section_name] = panel
	return panel.get_child(0)

## One button per cheat action. Buttons call the GameState cheat_*
## methods; the methods themselves log "CHEAT: ..." to the log panel.
func _build_cheat_sections() -> void:
	var items_box := _cheat_section("Items", Vector2(560, 8))
	for item_id in ItemDatabase.ITEMS:
		var def: Dictionary = ItemDatabase.ITEMS[item_id]
		_add_button(items_box, "Spawn: %s" % String(def.get("name", item_id)),
			Callable(self, "_cheat_spawn_item").bind(item_id))
	_add_button(items_box, "+100 coins", Callable(self, "_cheat_add_coins").bind(100))
	_add_button(items_box, "+1000 coins", Callable(self, "_cheat_add_coins").bind(1000))
	_add_button(items_box, "Set coins 999", Callable(self, "_cheat_set_coins").bind(999))
	var cond_box := _cheat_section("Conditions", Vector2(560, 8))
	for effect_id in StatusEffects.EFFECTS:
		_add_button(cond_box, "Apply status: %s" % effect_id,
			Callable(self, "_cheat_apply_status").bind(effect_id))
		_add_button(cond_box, "Remove status: %s" % effect_id,
			Callable(self, "_cheat_remove_status").bind(effect_id))
	_add_button(cond_box, "Clear all statuses", Callable(self, "_cheat_clear_statuses"))
	_add_button(cond_box, "Add injury: broken_leg sev 2",
		Callable(self, "_cheat_add_condition").bind("broken_leg", 2))
	_add_button(cond_box, "Add injury: broken_leg sev 3",
		Callable(self, "_cheat_add_condition").bind("broken_leg", 3))
	_add_button(cond_box, "Add sickness: fever sev 2",
		Callable(self, "_cheat_add_condition").bind("fever", 2))
	_add_button(cond_box, "Remove condition: broken_leg",
		Callable(self, "_cheat_remove_condition").bind("broken_leg"))
	_add_button(cond_box, "Remove condition: fever",
		Callable(self, "_cheat_remove_condition").bind("fever"))
	_add_button(cond_box, "Clear all conditions", Callable(self, "_cheat_clear_conditions"))
	_add_button(cond_box, "Bleeding: severity 1", Callable(self, "_cheat_set_bleeding").bind(1))
	_add_button(cond_box, "Bleeding: severity 2", Callable(self, "_cheat_set_bleeding").bind(2))
	_add_button(cond_box, "Bleeding: severity 3", Callable(self, "_cheat_set_bleeding").bind(3))
	_add_button(cond_box, "Stop bleeding", Callable(self, "_cheat_set_bleeding").bind(0))
	var scp_box := _cheat_section("SCP-686", Vector2(560, 8))
	_add_button(scp_box, "Acquire bottle", Callable(self, "_cheat_scp686_acquire"))
	_add_button(scp_box, "Consume SCP-686", Callable(self, "_cheat_scp686_consume"))
	for level in range(0, 6):
		_add_button(scp_box, "Set deterioration %d" % level,
			Callable(self, "_cheat_scp686_set_deterioration").bind(level))
	_add_button(scp_box, "Add symptom: lactation",
		Callable(self, "_cheat_scp686_add_symptom").bind("lactation"))
	_add_button(scp_box, "Add symptom: periodic_growth",
		Callable(self, "_cheat_scp686_add_symptom").bind("periodic_growth"))
	_add_button(scp_box, "Add symptom: arousal_episodes",
		Callable(self, "_cheat_scp686_add_symptom").bind("arousal_episodes"))
	_add_button(scp_box, "Remove symptom: lactation",
		Callable(self, "_cheat_scp686_remove_symptom").bind("lactation"))
	_add_button(scp_box, "FULL RESET SCP-686 (cheat-only)",
		Callable(self, "_cheat_scp686_reset"))
	var ev_box := _cheat_section("Events", Vector2(560, 8))
	_add_button(ev_box, "Trigger growth event", Callable(self, "_cheat_growth_event"))
	for region in GrowthSystem.REGIONS:
		_add_button(ev_box, "Grow: %s" % region,
			Callable(self, "_cheat_growth_region").bind(region))
	_add_button(ev_box, "Advance growth timer 20 days",
		Callable(self, "_cheat_advance_growth_timer").bind(20))
	_add_button(ev_box, "Add unwanted growth: chest",
		Callable(self, "_cheat_add_unwanted_growth").bind("chest"))
	_add_button(ev_box, "Cure unwanted growth: chest",
		Callable(self, "_cheat_cure_unwanted").bind("chest"))
	_add_button(ev_box, "Trigger thug attack", Callable(self, "_cheat_trigger_thug"))
	_add_button(ev_box, "Trigger sleep event", Callable(self, "_cheat_trigger_sleep"))
	_add_button(ev_box, "Kill player (test rewind)", Callable(self, "_cheat_die"))
	_add_button(ev_box, "Advance 1 day", Callable(self, "_cheat_advance_day"))
	_add_button(ev_box, "Set time: day 1, 06:00", Callable(self, "_cheat_set_time_day1"))
	var vit_box := _cheat_section("Vitals", Vector2(560, 8))
	_add_button(vit_box, "Instant heal", Callable(self, "_cheat_instant_heal"))
	for stat_name in ["strength", "speed", "agility", "reaction"]:
		_add_button(vit_box, "Set %s to 20" % stat_name,
			Callable(self, "_cheat_set_attribute").bind(stat_name, 20.0))
	_add_button(vit_box, "Set jump multiplier to 1.5",
		Callable(self, "_cheat_set_attribute").bind("jump_mult", 1.5))
	var tp_box := _cheat_section("Teleport", Vector2(560, 8))
	for region in ["town", "forest", "field", "hot_region", "cold_region", "mine", "tunnel"]:
		_add_button(tp_box, "Teleport: %s" % region,
			Callable(self, "_cheat_teleport").bind(region))

func _gs() -> Node:
	return get_node_or_null("/root/GameState")

func _cheat_spawn_item(item_id: String) -> void:
	var gs: Node = _gs()
	if gs != null:
		gs.cheat_spawn_item(item_id)

func _cheat_add_coins(amount: int) -> void:
	var gs: Node = _gs()
	if gs != null:
		gs.cheat_add_coins(amount)

func _cheat_set_coins(amount: int) -> void:
	var gs: Node = _gs()
	if gs != null:
		gs.cheat_set_coins(amount)

func _cheat_apply_status(effect_id: String) -> void:
	var gs: Node = _gs()
	if gs != null:
		gs.cheat_apply_status(effect_id, 3.0, 1)

func _cheat_remove_status(effect_id: String) -> void:
	var gs: Node = _gs()
	if gs != null:
		gs.cheat_remove_status(effect_id)

func _cheat_clear_statuses() -> void:
	var gs: Node = _gs()
	if gs != null:
		gs.cheat_clear_statuses()

func _cheat_add_condition(cond_name: String, severity: int) -> void:
	var gs: Node = _gs()
	if gs != null:
		gs.cheat_add_condition(cond_name, severity)

func _cheat_remove_condition(cond_name: String) -> void:
	var gs: Node = _gs()
	if gs != null:
		gs.cheat_remove_condition(cond_name)

func _cheat_clear_conditions() -> void:
	var gs: Node = _gs()
	if gs != null:
		gs.cheat_clear_conditions()

func _cheat_set_bleeding(severity: int) -> void:
	var gs: Node = _gs()
	if gs != null:
		gs.cheat_set_bleeding(severity)

func _cheat_scp686_acquire() -> void:
	var gs: Node = _gs()
	if gs != null:
		gs.cheat_scp686_acquire()

func _cheat_scp686_consume() -> void:
	var gs: Node = _gs()
	if gs != null:
		gs.cheat_scp686_consume()

func _cheat_scp686_set_deterioration(level: int) -> void:
	var gs: Node = _gs()
	if gs != null:
		gs.cheat_scp686_set_deterioration(level)

func _cheat_scp686_add_symptom(symptom: String) -> void:
	var gs: Node = _gs()
	if gs != null:
		gs.cheat_scp686_add_symptom(symptom)

func _cheat_scp686_remove_symptom(symptom: String) -> void:
	var gs: Node = _gs()
	if gs != null:
		gs.cheat_scp686_remove_symptom(symptom)

func _cheat_scp686_reset() -> void:
	var gs: Node = _gs()
	if gs != null:
		gs.cheat_scp686_reset()

func _cheat_growth_event() -> void:
	var gs: Node = _gs()
	if gs != null:
		gs.cheat_growth_event()

func _cheat_growth_region(region: String) -> void:
	var gs: Node = _gs()
	if gs != null:
		gs.cheat_growth_region(region)

func _cheat_advance_growth_timer(days: int) -> void:
	var gs: Node = _gs()
	if gs != null:
		gs.cheat_advance_growth_timer(days)

func _cheat_add_unwanted_growth(region: String) -> void:
	var gs: Node = _gs()
	if gs != null:
		gs.cheat_add_unwanted_growth(region)

func _cheat_cure_unwanted(region: String) -> void:
	var gs: Node = _gs()
	if gs != null:
		gs.cheat_cure_unwanted(region)

func _cheat_trigger_thug() -> void:
	var gs: Node = _gs()
	if gs != null:
		gs.cheat_trigger_thug()

func _cheat_trigger_sleep() -> void:
	var gs: Node = _gs()
	if gs != null:
		gs.cheat_trigger_sleep()

func _cheat_die() -> void:
	var gs: Node = _gs()
	if gs != null:
		gs.cheat_die()

func _cheat_advance_day() -> void:
	var gs: Node = _gs()
	if gs != null:
		gs.cheat_advance_day()

func _cheat_set_time_day1() -> void:
	var gs: Node = _gs()
	if gs != null:
		gs.cheat_set_time(1, 6.0)

func _cheat_instant_heal() -> void:
	var gs: Node = _gs()
	if gs != null:
		gs.cheat_instant_heal()

func _cheat_set_attribute(stat_name: String, value: float) -> void:
	var gs: Node = _gs()
	if gs != null:
		gs.cheat_set_attribute(stat_name, value)

func _cheat_teleport(region: String) -> void:
	var gs: Node = _gs()
	if gs != null:
		gs.cheat_teleport(region)

func _on_cheat_pause() -> void:
	var tm: Node = get_node_or_null("/root/TimeManager")
	if tm != null:
		tm.set_paused(not tm.cheat_paused)
		log_message("Time paused: %s" % str(tm.cheat_paused))

func _set_time_scale(scale: float) -> void:
	var tm: Node = get_node_or_null("/root/TimeManager")
	if tm != null:
		tm.set_time_scale(scale)
		log_message("Time speed: %sx" % str(scale))

func _save_slot(slot: int) -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	if gs != null:
		var r: Dictionary = gs.save_game(slot)
		log_message("Save slot %d: %s" % [slot, "OK" if bool(r.get("ok", false)) else String(r.get("reason", "?"))])

func _load_slot(slot: int) -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	if gs != null:
		var r: Dictionary = gs.load_game(slot)
		log_message("Load slot %d: %s" % [slot, "OK" if bool(r.get("ok", false)) else String(r.get("reason", "?"))])

func _on_rewind() -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	if gs != null:
		gs.rewind_after_death()
		_death_panel.visible = false

func _on_new_world_create() -> void:
	# First tap only asks for confirmation — never destroys the old
	# world on a single tap.
	_confirm_new_world_panel.visible = true

func _on_new_world_confirm() -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	if gs != null:
		var r: Dictionary = gs.start_new_world()
		if bool(r.get("ok", false)):
			log_message("New world started (seed %d). The old world is abandoned." % int(r.get("new_seed", 0)))
	_new_world_panel.visible = false
	_confirm_new_world_panel.visible = false

func _on_new_world_cancel() -> void:
	# Back to the prompt: the player has not answered it yet.
	_confirm_new_world_panel.visible = false

func _on_new_world_continue() -> void:
	# Ignore the prompt and keep playing: streak resets to 0, a fresh
	# streak of 10 is needed to prompt again. State is the rewound one.
	var gs: Node = get_node_or_null("/root/GameState")
	if gs != null:
		gs.dismiss_new_world_prompt()
		log_message("You continue in this world.")
	_new_world_panel.visible = false
	_confirm_new_world_panel.visible = false

func set_paused_label(visible: bool) -> void:
	_pause_label.visible = visible
