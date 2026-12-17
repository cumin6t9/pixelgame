class_name CombatSystem
extends RefCounted
## Simple real-time melee combat (style chosen by assumption — doc §18
## leaves it undecided). Attack / block / hurt. Thugs can attack the
## sleeping player and take carried loot; sneak thieves can steal without
## waking the player (rolls live in SurvivalState.sleep()).

const ATTACK_RANGE_PX := 48.0
const ATTACK_COOLDOWN_S := 0.4
const BLOCK_DAMAGE_MULT := 0.3

# enemy_id -> {"name":, "hp":, "max_hp":, "damage":, "position": Vector2}
var enemies: Dictionary = {}
var attack_cooldown: float = 0.0

func spawn_thug(enemy_id: String, position: Vector2) -> void:
	enemies[enemy_id] = {"name": "Thug", "hp": 30.0, "max_hp": 30.0,
		"damage": 6.0, "position": position}

func tick(delta: float) -> void:
	attack_cooldown = maxf(0.0, attack_cooldown - delta)

func can_attack() -> bool:
	return attack_cooldown <= 0.0

## Player melee swing. Returns damage dealt (0 if out of range / cooldown).
func player_attack(player_pos: Vector2, facing: Vector2, weapon_damage: float) -> float:
	if not can_attack():
		return 0.0
	attack_cooldown = ATTACK_COOLDOWN_S
	var dealt := 0.0
	for enemy_id in enemies.keys():
		var e: Dictionary = enemies[enemy_id]
		var to_enemy: Vector2 = (e["position"] as Vector2) - player_pos
		if to_enemy.length() <= ATTACK_RANGE_PX and to_enemy.dot(facing) > 0.0:
			e["hp"] = float(e["hp"]) - weapon_damage
			dealt = weapon_damage
			if float(e["hp"]) <= 0.0:
				enemies.erase(enemy_id)
	return dealt

## Enemy hits the player. `blocking` reduces damage by 70%.
## An unblocked hit starts bleeding (severity 1, or +1 if already
## bleeding, max 3) — see ASSUMPTIONS (bleeding). Blocked hits never bleed.
func enemy_attack(enemy_id: String, blocking: bool, survival: SurvivalState) -> float:
	if not enemies.has(enemy_id):
		return 0.0
	var dmg: float = float(enemies[enemy_id]["damage"])
	if blocking:
		dmg *= BLOCK_DAMAGE_MULT
	survival.hurt(dmg, "combat")
	if not blocking and not survival.dead:
		# First unblocked hit starts bleeding (sev 1); further hits raise it.
		survival.start_bleeding(survival.bleeding_severity + 1)
	return dmg

## Simple chase AI: move toward the player at `speed` px/s.
func enemy_chase(enemy_id: String, player_pos: Vector2, speed: float, delta: float) -> void:
	if not enemies.has(enemy_id):
		return
	var e: Dictionary = enemies[enemy_id]
	var pos: Vector2 = e["position"]
	var dir: Vector2 = (player_pos - pos)
	if dir.length() > 4.0:
		e["position"] = pos + dir.normalized() * speed * delta

func enemy_in_range(enemy_id: String, player_pos: Vector2, range_px: float) -> bool:
	if not enemies.has(enemy_id):
		return false
	return ((enemies[enemy_id]["position"] as Vector2) - player_pos).length() <= range_px

## Loot theft while sleeping: thugs take carried coins (not the concealed
## compartment) and one random carried item.
func sleep_theft(economy: Economy, inventory: Inventory, rng: RandomNumberGenerator) -> Dictionary:
	var stolen_coins: int = economy.lose_fraction(0.25)
	var stolen_item := ""
	var candidates: Array = []
	for key in inventory.entries:
		candidates.append(key)
	if not candidates.is_empty():
		var key: String = candidates[rng.randi_range(0, candidates.size() - 1)]
		var base_id: String = key.split("#")[0]
		if base_id != "scp686":
			inventory.remove_item(base_id, 1)
			stolen_item = base_id
	return {"coins": stolen_coins, "item": stolen_item}

func to_dict() -> Dictionary:
	# Enemy positions are transient; only cooldown persists.
	return {"attack_cooldown": attack_cooldown}

func from_dict(d: Dictionary) -> void:
	attack_cooldown = float(d.get("attack_cooldown", 0.0))
	enemies.clear()
