extends Node2D
## Game root: builds the world, spawns the player, routes interactions.
## Region changes go through CameraTransition (fade, switch, fade back).

const PlayerScene := preload("res://scenes/player.tscn")

var _world_root: Node2D = null
var _player: Player = null
var _hud: HUD = null
var _transition: CameraTransition = null
var _paused: bool = false

func _ready() -> void:
	_transition = CameraTransition.new()
	add_child(_transition)
	_hud = HUD.new()
	add_child(_hud)
	var gs: Node = get_node("/root/GameState")
	gs.message_logged.connect(_hud.log_message)
	gs.hud_changed.connect(_on_hud_changed)
	gs.player_died.connect(_on_player_died)
	gs.time_rewound.connect(_on_time_rewound)
	gs.new_world_started.connect(_on_new_world_started)
	gs.teleport_requested.connect(_on_teleport)
	_player = PlayerScene.instantiate()
	_player.position = Vector2(960, 640)
	add_child(_player)
	_player.interacted.connect(_on_player_interact)
	_build_town()
	_hud.log_message("Welcome to Millbrook. WASD move, Space jump, E interact, B sleep, Tab inventory, C status, F1 cheat menu.")
	_hud.update_from_state(gs, get_node("/root/TimeManager"))

func _on_hud_changed() -> void:
	var gs: Node = get_node("/root/GameState")
	# Keep the snapshot position in sync with the live player, or a
	# death rewind would restore a stale position.
	if _player != null:
		gs.player_position = _player.position
	_hud.update_from_state(gs, get_node("/root/TimeManager"))

func _on_time_rewound() -> void:
	# Rebuild the rewound region and put the player where the snapshot
	# says they were (region builders set a default spawn, so apply the
	# snapshot position after rebuilding).
	_rebuild_current_region()
	var gs: Node = get_node("/root/GameState")
	if _player != null:
		_player.position = gs.player_position
	_hud.log_message("Time rewound 5 minutes.")

func _on_new_world_started(new_seed: int) -> void:
	# Fresh world: rebuild Millbrook from scratch and put the player at
	# the starting position GameState set.
	_build_town()
	var gs: Node = get_node("/root/GameState")
	if _player != null:
		_player.position = gs.player_position
	_hud.log_message("New world started (seed %d). Welcome to Millbrook." % new_seed)

func _on_teleport(region: String) -> void:
	# Cheat teleport: rebuild the destination with a fade, as usual.
	if region == "tunnel":
		_transition.transition(func() -> void: _build_tunnel())
	else:
		_switch_region(region)

func _on_player_died(cause: String) -> void:
	_hud.log_message("You died: %s. Use the death panel to rewind 5 minutes." % cause)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause_game"):
		_paused = not _paused
		get_tree().paused = _paused
		_hud.set_paused_label(_paused)
	elif event.is_action_pressed("cheat_menu"):
		_hud.toggle_cheat()
	elif event.is_action_pressed("status_menu"):
		_hud.toggle_status(get_node("/root/GameState"))
	elif event.is_action_pressed("inventory"):
		_hud.toggle_inventory(get_node("/root/GameState"))
	elif event.is_action_pressed("sleep"):
		var gs: Node = get_node("/root/GameState")
		var summary: Dictionary = gs.sleep_now()
		for note in summary.get("notes", []):
			_hud.log_message(String(note))
		if (summary.get("notes", []) as Array).is_empty():
			_hud.log_message("You slept. Nothing unusual happened.")
	elif event.is_action_pressed("interact") and _hud != null:
		_hud.hide_shop()
	# F5 save / F9 load (also in the cheat menu).
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_F5:
			_hud._save_slot(1)
		elif event.keycode == KEY_F9:
			_hud._load_slot(1)
			_rebuild_current_region()

func _free_world() -> void:
	if _world_root != null:
		_world_root.queue_free()
		_world_root = null

func _build_town() -> void:
	_free_world()
	var gs: Node = get_node("/root/GameState")
	gs.current_region = "town"
	gs.current_region_hot = false
	var container := Node2D.new()
	add_child(container)
	_world_root = container
	var built: Dictionary = TownBuilder.build(container)
	_connect_interactables(built["interactables"])

func _build_region(region_id: String) -> void:
	_free_world()
	var gs: Node = get_node("/root/GameState")
	var layout: Dictionary = gs.world.get_region(region_id)
	gs.current_region = region_id
	gs.current_region_hot = bool(layout.get("hot", false))
	var container := Node2D.new()
	add_child(container)
	_world_root = container
	var built: Dictionary = RegionBuilder.build(container, layout, gs.world)
	_connect_interactables(built["interactables"])
	_player.position = Vector2(768, 1408)

func _build_tunnel() -> void:
	_free_world()
	var gs: Node = get_node("/root/GameState")
	gs.current_region = "tunnel"
	gs.current_region_hot = false
	var container := Node2D.new()
	add_child(container)
	_world_root = container
	var built: Dictionary = TunnelBuilder.build(container)
	_connect_interactables(built["interactables"])
	_player.position = Vector2(128, 256)

func _rebuild_current_region() -> void:
	var gs: Node = get_node("/root/GameState")
	match gs.current_region:
		"town":
			_build_town()
		"tunnel":
			_build_tunnel()
		_:
			_build_region(gs.current_region)

func _connect_interactables(list: Array) -> void:
	for inter in list:
		inter.activated.connect(_on_interact)

func _switch_region(region_id: String, via_tunnel: bool = false) -> void:
	_transition.transition(func() -> void:
		if via_tunnel:
			_build_tunnel()
		elif region_id == "town":
			_build_town()
			_player.position = Vector2(960, 640)
		else:
			_build_region(region_id)
	)

func _on_player_interact(target: Node) -> void:
	if target is Interactable:
		_on_interact(target)

func _on_interact(inter: Interactable) -> void:
	var gs: Node = get_node("/root/GameState")
	match inter.kind:
		"job":
			var job_id: String = String(inter.data.get("job_id", ""))
			var result: Dictionary = gs.work_job(job_id)
			if bool(result.get("ok", false)):
				_hud.log_message("Worked %s (%s): +%d coins, +%d XP, now %s Lv%d." % [
					job_id, String(result.get("task", "")), int(result.get("pay", 0)),
					int(result.get("xp", 0)), String(result.get("rank", "")), int(result.get("level", 1))])
			else:
				_hud.log_message("Cannot work: %s" % String(result.get("reason", "?")))
		"shop":
			_hud.show_shop(gs, String(inter.data.get("shop", "general")))
		"bed":
			if String(inter.data.get("bed", "")) == "hotel":
				if gs.housing.rent_hotel_night(gs.economy):
					_hud.log_message("Rented a hotel room for the night (5 coins). Press B to sleep.")
				else:
					_hud.log_message("You cannot afford a hotel room (5 coins).")
			elif gs.housing.rented_room or gs.housing.owned_house:
				_hud.log_message("Press B to sleep here.")
			else:
				if gs.housing.rent_room(gs.economy):
					_hud.log_message("Rented this room (3 coins/day). Press B to sleep here.")
				else:
					_hud.log_message("Room rent is 3 coins/day — you cannot afford it.")
		"clinic":
			var r: Dictionary = gs.treat_at_clinic()
			if not bool(r.get("ok", false)) and String(r.get("reason", "")) == "nothing_to_treat":
				_hud.log_message("Clinic: you have no conditions needing treatment.")
			elif not bool(r.get("ok", false)):
				_hud.log_message("Clinic cannot treat: %s" % String(r.get("reason", "?")))
		"npc":
			var npc_id: String = String(inter.data.get("npc_id", ""))
			var npc: Dictionary = gs.npcs.npcs.get(npc_id, {})
			var respect: int = int(npc.get("respect", 0))
			_hud.log_message("%s (%s) — respect %d. Trade: %s." % [
				String(npc.get("name", npc_id)), String(npc.get("role", "")),
				respect, "yes" if gs.npcs.will_trade(gs.economy.reputation) else "refused (poor reputation)"])
		"exit":
			var region: String = String(inter.data.get("region", "town"))
			var tunnel: bool = bool(inter.data.get("tunnel", false))
			_switch_region(region, tunnel)
		"stairs":
			_switch_region(String(inter.data.get("region", "mine")))
		"deposit":
			var region_id: String = String(inter.data.get("region", ""))
			var deposit_id: String = String(inter.data.get("deposit_id", ""))
			var got: String = gs.world.harvest(region_id, deposit_id, 1)
			if got != "":
				var added: Dictionary = gs.inventory.add_item(got, 1, gs.stats)
				if bool(added.get("ok", false)):
					_hud.log_message("Harvested 1 %s." % got)
				else:
					_hud.log_message("Cannot carry more: %s" % String(added.get("reason", "?")))
			else:
				_hud.log_message("This deposit is depleted.")
		"enemy":
			var enemy_id: String = String(inter.data.get("enemy_id", "thug_1"))
			gs.combat.spawn_thug(enemy_id, inter.global_position + Vector2(60, 0))
			_hud.log_message("A thug approaches! Attack with J / left mouse, block with K / right mouse.")
		_:
			_hud.log_message("Nothing to do here yet.")
