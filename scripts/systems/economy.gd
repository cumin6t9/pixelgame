class_name Economy
extends RefCounted
## Currency: "coin" (assumption — doc §16 leaves the name undecided).
## Poor reputation raises prices; very poor reputation can mean refusal
## to trade (handled by NPCSystem, which reads reputation from here).

const START_COINS := 25
const REPUTATION_DISCOUNT_PER_LEVEL := 0.02
const MAX_DISCOUNT := 0.20
const MAX_SURCHARGE := 0.50

var coins: int = START_COINS
var reputation: int = 0  # global reputation; negative = poor standing

func price_for(base_price: int) -> int:
	var mult: float = 1.0
	if reputation >= 0:
		mult = 1.0 - minf(MAX_DISCOUNT, REPUTATION_DISCOUNT_PER_LEVEL * reputation)
	else:
		mult = 1.0 + minf(MAX_SURCHARGE, 0.05 * abs(reputation))
	return maxi(1, int(round(base_price * mult)))

func can_afford(amount: int) -> bool:
	return coins >= amount

func spend(amount: int) -> bool:
	if amount > coins:
		return false
	coins -= amount
	return true

func earn(amount: int) -> void:
	coins += amount

func lose_fraction(fraction: float) -> int:
	var lost: int = int(coins * fraction)
	coins -= lost
	return lost

func to_dict() -> Dictionary:
	return {"coins": coins, "reputation": reputation}

func from_dict(d: Dictionary) -> void:
	coins = int(d.get("coins", START_COINS))
	reputation = int(d.get("reputation", 0))
