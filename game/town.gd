extends RefCounted
## What you build round the fire for everyone: the notice board and the cooking pot. Also what a meal does for the ones
## at work. No drawing.

const KINDLE := preload("res://game/kindle.gd")
const CAMP := preload("res://game/camp.gd")
const FARM := preload("res://game/farm.gd")
const SKY := preload("res://game/sky.gd")

const BUILDINGS := {
	"board": {"name": "Notice board", "at": KINDLE.BOARD, "reach": 40.0, "label": "Read the board", "cost": {"plank": 6, "stick": 4},
		"text": "Every morning your Pokémon ask for something on it.", "stands": "The notice board stands. Every morning there are new notes on it."},
	"pot": {"name": "Cooking pot", "at": KINDLE.POT, "reach": 33.0, "label": "Cook", "cost": {"stone": 15, "stick": 6},
		"text": "For meals from berries and wheat.", "stands": "The pot hangs by the fire. Cook something from berries and wheat."},
}
const BREAD_TIME := 24 * SKY.HOUR # seconds that one loaf lasts
const HURRY := 1.5 # how fast they work on it

var built: Array = []
var bread_left := 0.0


func load_from(save: Dictionary) -> void:
	built = save.town.get("built", []).filter(func(id: String) -> bool: return BUILDINGS.has(id))
	bread_left = clampf(float(save.town.get("bread", 0)), 0, BREAD_TIME)
	KINDLE.town = built


func store_in(save: Dictionary) -> void:
	save.town = {"built": built.duplicate(), "bread": snappedf(bread_left, 0.1)}


func to_build() -> Array:
	return BUILDINGS.keys().filter(func(id: String) -> bool: return id not in built)


static func price(id: String) -> String:
	var cost: Dictionary = BUILDINGS[id].cost
	return " and ".join(cost.keys().map(func(part: String) -> String: return "%d %s" % [cost[part], CAMP.ITEMS[part].name.to_lower()]))


## Why it can't be built now, or "".
func needs(id: String, camp: CAMP, player: Vector2, torches: Array) -> String:
	var cost: Dictionary = BUILDINGS[id].cost
	if not FARM.can_pay(camp, cost):
		return "It takes %s. You have %s." % [price(id), " and ".join(cost.keys().map(func(part: String) -> String: return str(camp.count(part))))]
	if player.distance_to(KINDLE.CENTRE) > CAMP.CAMP_REACH:
		return "It goes by the campfire. Build it there."
	if torches.any(func(at: Vector2) -> bool: return at.distance_to(BUILDINGS[id].at) < 30):
		return "A torch stands in its place. Take that away first."
	return ""


func build(id: String, camp: CAMP) -> void:
	FARM.pay(camp, BUILDINGS[id].cost)
	built.append(id)


func actions(player: Vector2) -> Array:
	for id: String in built:
		var far := player.distance_to(BUILDINGS[id].at)
		if far < BUILDINGS[id].reach and far < player.distance_to(KINDLE.bench()):
			return [{"id": id, "label": BUILDINGS[id].label}]
	return []


## Shares a loaf with everyone at work.
func share_bread(camp: CAMP) -> Array:
	if bread_left > 0:
		return [false, "They still have bread, for %d more hours." % hours_left()]
	camp.add("bread", -1)
	bread_left = BREAD_TIME
	return [true, "Everyone at work is half as fast again, for a whole day."]


func hours_left() -> int:
	return ceili(bread_left / SKY.HOUR)


func hurry() -> float:
	return HURRY if bread_left > 0 else 1.0


## Returns true at the moment the bread is finished.
func step(delta: float) -> bool:
	if bread_left <= 0:
		return false
	bread_left = maxf(bread_left - delta, 0)
	return bread_left == 0