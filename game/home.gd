extends RefCounted
## Your own house at the end of the road, above it: first a tent of twigs, then wood, then stone. With the first one
## your bag moves from the fire to a crafting table and a chest in front of it. No drawing.

const KINDLE := preload("res://game/kindle.gd")
const CAMP := preload("res://game/camp.gd")
const FARM := preload("res://game/farm.gd")

const STAGES := [
	{"name": "Tent of twigs", "cost": {"stick": 40}},
	{"name": "Wooden house", "cost": {"plank": 60}},
	{"name": "Stone house", "cost": {"stone": 500}},
]
const REACH := 110.0 # how near you have to be to build
const DOOR := KINDLE.HOME + Vector2(0, 14)

var stage := 0 # 0 is nothing yet
var chest := {}


func load_from(save: Dictionary) -> void:
	stage = clampi(int(save.home.get("stage", 0)), 0, STAGES.size())
	chest = {}
	for id: String in save.home.get("chest", {}):
		if CAMP.ITEMS.has(id) and int(save.home.chest[id]) > 0:
			chest[id] = int(save.home.chest[id])
	KINDLE.home = stage


func store_in(save: Dictionary) -> void:
	save.home = {"stage": stage, "chest": chest.duplicate()}


func finished() -> bool:
	return stage >= STAGES.size()


static func price(which: int) -> String:
	var cost: Dictionary = STAGES[which].cost
	return ", ".join(cost.keys().map(func(id: String) -> String: return "%d %s" % [cost[id], CAMP.ITEMS[id].name.to_lower()]))


## Why the next one can't be built now, or "".
func needs(camp: CAMP, player: Vector2) -> String:
	if finished():
		return "Your house can't get any better."
	var cost: Dictionary = STAGES[stage].cost
	if not FARM.can_pay(camp, cost):
		var id: String = cost.keys()[0]
		return "It takes %s. You have %d." % [price(stage), camp.count(id)]
	if player.distance_to(KINDLE.HOME) > REACH:
		return "Go to the place above the road, near the river, and build it there."
	return ""


func build(camp: CAMP) -> void:
	FARM.pay(camp, STAGES[stage].cost)
	stage += 1
	KINDLE.home = stage


## Moves all of one thing into the chest or out of it.
func move(id: String, camp: CAMP, out: bool) -> int:
	var amount: int = chest.get(id, 0) if out else camp.count(id)
	camp.add(id, amount if out else -amount)
	chest[id] = chest.get(id, 0) + (-amount if out else amount)
	if chest[id] <= 0:
		chest.erase(id)
	return amount


func actions(player: Vector2, camp: CAMP) -> Array:
	if stage == 0:
		return [{"id": "home", "label": "Build a tent"}] if player.distance_to(KINDLE.HOME) < 60 else []
	if player.distance_to(DOOR) < 32:
		return [{"id": "sleep", "label": "Sleep"}]
	if player.distance_to(KINDLE.CHEST) < 38:
		return [{"id": "chest", "label": "Open the chest"}]
	return []
