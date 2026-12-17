class_name WorldGen
extends RefCounted
## Procedural regions with a seeded RNG. Once a region is generated its
## layout is permanently saved for that world (never regenerated on
## revisit — locked). Resource deposits are finite (~200 in-game days of
## continuous harvesting to deplete) and regenerate only on land with no
## building; demolishing resumes regeneration.

const TILE := 32
const REGION_SIZE_TILES := 48
const DEPOSIT_MAX_UNITS := 200
const REGEN_PER_DAY := 5

const REGION_DEFS := {
	"forest": {"name": "Whisperwood Forest", "ground": "grass_field",
		"tree_density": 0.16, "rock_density": 0.04, "resources": ["wood"],
		"hot": false, "cold": false},
	"field": {"name": "Open Fields", "ground": "grass_field",
		"tree_density": 0.03, "rock_density": 0.03, "resources": ["wood", "stone"],
		"hot": false, "cold": false},
	"hot_region": {"name": "Ember Flats", "ground": "sand_field",
		"tree_density": 0.01, "rock_density": 0.08, "resources": ["stone", "coal"],
		"hot": true, "cold": false},
	"cold_region": {"name": "Frostbite Ridge", "ground": "snow_field",
		"tree_density": 0.05, "rock_density": 0.06, "resources": ["stone", "iron_ore"],
		"hot": false, "cold": true},
	"mine": {"name": "Old Mine", "ground": "stone_floor",
		"tree_density": 0.0, "rock_density": 0.10, "resources": ["coal", "iron_ore"],
		"hot": false, "cold": false},
}

var world_seed: int = 0
# region_id -> generated layout dict (persisted in the save file).
var regions: Dictionary = {}

func _init(seed: int = 12345) -> void:
	world_seed = seed

func _region_rng(region_id: String) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(str(world_seed) + ":" + region_id) & 0x7FFFFFFF
	return rng

## Generate (or return the saved) layout for a region. Deterministic:
## same seed + region id always yields the same layout, and once stored
## the stored layout is returned, never regenerated.
func get_region(region_id: String) -> Dictionary:
	if regions.has(region_id):
		return regions[region_id]
	if not REGION_DEFS.has(region_id):
		return {}
	var defn: Dictionary = REGION_DEFS[region_id]
	var rng: RandomNumberGenerator = _region_rng(region_id)
	var layout := {
		"id": region_id, "name": defn["name"], "ground": defn["ground"],
		"hot": defn["hot"], "cold": defn["cold"],
		"trees": [], "rocks": [], "deposits": [], "built_tiles": [],
	}
	var size: int = REGION_SIZE_TILES
	for x in range(size):
		for y in range(size):
			var r: float = rng.randf()
			if r < float(defn["tree_density"]):
				layout["trees"].append([x, y])
			elif r < float(defn["tree_density"]) + float(defn["rock_density"]):
				layout["rocks"].append([x, y])
	# Resource deposits: 6 per region, finite.
	for i in range(6):
		var res: String = (defn["resources"] as Array)[rng.randi_range(0, (defn["resources"] as Array).size() - 1)]
		layout["deposits"].append({
			"id": "%s_deposit_%d" % [region_id, i],
			"resource": res,
			"tile": [rng.randi_range(2, size - 3), rng.randi_range(2, size - 3)],
			"units": DEPOSIT_MAX_UNITS,
		})
	regions[region_id] = layout
	return layout

## Harvest `amount` units from a deposit. Returns the resource id gained,
## or "" if the deposit is empty / unknown.
func harvest(region_id: String, deposit_id: String, amount: int = 1) -> String:
	var layout: Dictionary = regions.get(region_id, {})
	if layout.is_empty():
		return ""
	for dep in layout["deposits"]:
		if dep["id"] == deposit_id:
			var units: int = int(dep["units"])
			if units <= 0:
				return ""
			dep["units"] = maxi(0, units - amount)
			return String(dep["resource"])
	return ""

## Daily regeneration: +REGEN_PER_DAY per deposit, unless its tile is
## built on. Called once per in-game day.
func on_new_day() -> void:
	for region_id in regions:
		var layout: Dictionary = regions[region_id]
		var built: Array = layout.get("built_tiles", [])
		for dep in layout["deposits"]:
			var tile: Array = dep["tile"]
			var is_built := false
			for b in built:
				if b[0] == tile[0] and b[1] == tile[1]:
					is_built = true
					break
			if not is_built:
				dep["units"] = mini(DEPOSIT_MAX_UNITS, int(dep["units"]) + REGEN_PER_DAY)

func mark_built(region_id: String, tile: Array) -> void:
	var layout: Dictionary = regions.get(region_id, {})
	if layout.is_empty():
		return
	if not layout["built_tiles"].has(tile):
		layout["built_tiles"].append(tile)

func mark_demolished(region_id: String, tile: Array) -> void:
	var layout: Dictionary = regions.get(region_id, {})
	if layout.is_empty():
		return
	layout["built_tiles"].erase(tile)

func to_dict() -> Dictionary:
	return {"world_seed": world_seed, "regions": regions}

func from_dict(d: Dictionary) -> void:
	world_seed = int(d.get("world_seed", 12345))
	regions = d.get("regions", {})
