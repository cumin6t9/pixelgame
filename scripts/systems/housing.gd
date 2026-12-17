class_name HousingSystem
extends RefCounted
## Housing: the player starts homeless (locked). Hotel / rented room
## first; house / land later. The player can own almost any suitable
## land and build custom construction / businesses on it. Construction
## blocks resource regeneration on that land (WorldGen); demolishing
## resumes it.

const HOTEL_NIGHT_PRICE := 5
const ROOM_RENT_PER_DAY := 3
const LAND_BASE_PRICE := 50
const LAND_PRICE_PER_TILE := 10
const HOUSE_BUILD_COST := 100
const DEMOLISH_REFUND_FRACTION := 0.25

var has_hotel_room: bool = false  # tonight only
var rented_room: bool = false
var owned_house: bool = false
var owned_land: Array = []  # [{"region": String, "tile": [x, y], "size": int}]
var buildings: Array = []  # [{"region":, "tile":, "kind": "house"/"shop"/"workshop"}]

func rent_hotel_night(economy: Economy) -> bool:
	if economy.spend(HOTEL_NIGHT_PRICE):
		has_hotel_room = true
		return true
	return false

func rent_room(economy: Economy) -> bool:
	if rented_room:
		return true
	if economy.spend(ROOM_RENT_PER_DAY):
		rented_room = true
		return true
	return false

## Daily rent upkeep; returns false if the player could not pay
## (room is lost — non-payment consequence, assumption).
func pay_daily_rent(economy: Economy) -> bool:
	if not rented_room:
		return true
	if economy.spend(ROOM_RENT_PER_DAY):
		return true
	rented_room = false
	return false

func land_price(size_tiles: int) -> int:
	return LAND_BASE_PRICE + LAND_PRICE_PER_TILE * size_tiles

func buy_land(region_id: String, tile: Array, size_tiles: int, economy: Economy) -> Dictionary:
	for parcel in owned_land:
		if parcel["region"] == region_id and parcel["tile"] == tile:
			return {"ok": false, "reason": "already_owned"}
	var price: int = land_price(size_tiles)
	if not economy.spend(price):
		return {"ok": false, "reason": "cannot_afford"}
	owned_land.append({"region": region_id, "tile": tile, "size": size_tiles})
	return {"ok": true, "price": price}

func owns_land_at(region_id: String, tile: Array) -> bool:
	for parcel in owned_land:
		if parcel["region"] == region_id and parcel["tile"] == tile:
			return true
	return false

func build(region_id: String, tile: Array, kind: String, economy: Economy,
		world: WorldGen) -> Dictionary:
	if not owns_land_at(region_id, tile):
		return {"ok": false, "reason": "land_not_owned"}
	if not economy.spend(HOUSE_BUILD_COST):
		return {"ok": false, "reason": "cannot_afford"}
	buildings.append({"region": region_id, "tile": tile, "kind": kind})
	world.mark_built(region_id, tile)
	if kind == "house":
		owned_house = true
	return {"ok": true}

func demolish(region_id: String, tile: Array, economy: Economy,
		world: WorldGen) -> Dictionary:
	for i in range(buildings.size()):
		var b: Dictionary = buildings[i]
		if b["region"] == region_id and b["tile"] == tile:
			buildings.remove_at(i)
			world.mark_demolished(region_id, tile)
			economy.earn(int(HOUSE_BUILD_COST * DEMOLISH_REFUND_FRACTION))
			if String(b["kind"]) == "house":
				owned_house = false
			return {"ok": true}
	return {"ok": false, "reason": "no_building"}

func has_safe_sleep() -> bool:
	return has_hotel_room or rented_room or owned_house

func end_of_day() -> void:
	has_hotel_room = false  # hotel room is per-night only

func to_dict() -> Dictionary:
	return {"rented_room": rented_room, "owned_house": owned_house,
		"owned_land": owned_land, "buildings": buildings}

func from_dict(d: Dictionary) -> void:
	rented_room = bool(d.get("rented_room", false))
	owned_house = bool(d.get("owned_house", false))
	owned_land = d.get("owned_land", [])
	buildings = d.get("buildings", [])
	has_hotel_room = false
