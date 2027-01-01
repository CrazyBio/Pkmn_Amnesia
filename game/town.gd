extends RefCounted
## What you build for everyone: the notice board and the cooking pot, and what you make of the campfire and the pot
## later. Also the cooking station, where a fire Pokémon cooks by itself, and what a meal does for the ones at work.
## No drawing.

const FORMS := preload("res://game/forms.gd")
const KINDLE := preload("res://game/kindle.gd")
const CAMP := preload("res://game/camp.gd")
const FARM := preload("res://game/farm.gd")
const SKY := preload("res://game/sky.gd")
const LURE := preload("res://game/lure.gd")
const BOARD := preload("res://game/board.gd")
const LOOM := preload("res://game/loom.gd")
const CAVES := preload("res://game/caves.gd")

const MEOWTH := 52
const HAPPINY := 440
const SPINDA := 327
const COMBEE := 415
## `with` is who has to live with you before you can build it, or "bug" for any bug Pokémon. `after` is how many bosses you
## have to beat first.
const BUILDINGS := {
	"board": {"name": "Notice board", "reach": 46.0, "label": "Read the board", "cost": {"plank": 6, "stick": 4},
		"text": "Every morning your Pokémon ask for something on it.", "stands": "The notice board stands. Every morning there are new notes on it."},
	"pot": {"name": "Cooking pot", "reach": 46.0, "label": "Cook", "cost": {"stone": 15, "stick": 6},
		"text": "For meals from berries and wheat.", "stands": "The pot hangs over its embers. Cook something from berries and wheat."},
	"market": {"name": "Meowth's Market", "reach": 56.0, "label": "Meowth's Market", "cost": {"plank": 12, "stick": 10}, "with": MEOWTH,
		"text": "Meowth sells upgrades for one Pokémon.", "stands": "Meowth's Market is open. Spend your PokéCoins there."},
	"nursery": {"name": "Nursery", "reach": 62.0, "label": "Nursery", "cost": {"plank": 20, "wheat": 6}, "with": HAPPINY,
		"text": "For eggs and tired Pokémon. Gives everyone a heart.", "stands": "The nursery stands. Each of your Pokémon gets a heart."},
	"loom": {"name": "Bug's Loom", "reach": 62.0, "label": "Bug's Loom", "cost": {"plank": 14, "stick": 12}, "with": "bug",
		"text": "Your bugs live there and spin string.", "stands": "Bug's Loom stands. Send your bugs there, and they spin string."},
	"spinda": {"name": "Spinda's Moves", "reach": 56.0, "label": "Spinda's Moves", "cost": {"plank": 12, "stone": 10}, "with": SPINDA,
		"text": "Spinda helps a Pokémon remember an attack.", "stands": "Spinda's shop is open. It helps a Pokémon remember an attack."},
	"honey": {"name": "The Honey Pot", "reach": 56.0, "label": "The Honey Pot", "cost": {"plank": 12, "log": 4}, "with": COMBEE,
		"text": "Combee makes honey there, and sells treats.", "stands": "The Honey Pot is open. Combee fills the hive with honey."},
	"shrine": {"name": "Evolution Shrine", "reach": 58.0, "label": "Evolution Shrine", "cost": {"stone": 40, "flower": 2}, "after": 1,
		"text": "With a Memory Stone a Pokémon evolves there.", "stands": "The shrine stands. Bring a Memory Stone, and a Pokémon can evolve."},
}
## Better versions of what stands already. They need no place of their own.
const WORKS := {
	"trim": {"name": "Stone trimming", "cost": {"stone": 20},
		"text": "Cut stones round the campfire. After that, boards for the circle.", "stands": "The fire burns between cut stones now. The circle round it can get boards."},
	"deck": {"name": "Circle of wood", "cost": {"log": 12},
		"text": "Boards on the circle round the fire. You walk as fast as on wood.", "stands": "The circle round the fire is a deck of wood now. Stone comes next."},
	"ring": {"name": "Circle of stone", "cost": {"stone": 60},
		"text": "Paves the circle round the fire. You walk as fast as on stone.", "stands": "The whole circle round the fire is stone now."},
	"station": {"name": "Cooking station", "cost": {"stone": 30, "plank": 12},
		"text": "For your pot. Cooks twice as fast, with a chest and a fire Pokémon to help.", "stands": "A cooking station. Send a fire Pokémon there and fill its chest."},
}
const BREAD_TIME := 24 * SKY.HOUR # seconds that one loaf lasts
const HURRY := 1.5 # how fast they work on it
const COOK_TIME := CAMP.TIMES["cook"] / 2 # seconds for one meal at the station: half of what the pot takes (owner, 0.17.0)
const MOST_MEALS := 50 # in one go
const PANTRY := CAMP.BERRIES + ["wheat", "stew", "bread", "ration"] # what goes in the station's chest

var built: Array = []
var works: Array = []
var bread_left := 0.0
var pantry := {} # the chest in the station
var cook := 0 # the fire Pokémon at the station, or 0
var recipe := "stew"
var amount := 1 # how many to make
var left := 0 # and how many are still to come
var cook_time := 0.0


func load_from(save: Dictionary) -> void:
	var t: Dictionary = save.town
	built = t.get("built", []).filter(func(id: String) -> bool: return BUILDINGS.has(id))
	works = t.get("works", []).filter(func(id: String) -> bool: return WORKS.has(id))
	if "ring" in works and "deck" not in works: # from before there was one of wood
		works.append("deck")
	bread_left = clampf(float(t.get("bread", 0)), 0, BREAD_TIME)
	pantry = {}
	for id: String in t.get("pantry", {}):
		if id in PANTRY and int(t.pantry[id]) > 0:
			pantry[id] = int(t.pantry[id])
	cook = int(t.get("cook", 0))
	recipe = t.get("recipe", "stew") if CAMP.MEALS.has(t.get("recipe", "stew")) else "stew"
	went = int(t.get("went", 0))
	wins = maxi(int(t.get("wins", 0)), 0)
	cave = t.get("cave", "mossy") if t.get("cave", "mossy") in CAVES.keys() else "mossy"
	cleared = CAVES.keys().filter(func(key: String) -> bool: return key in t.get("cleared", []))
	beat = CAVES.keys().filter(func(key: String) -> bool: return key in t.get("beat", ["mossy"] if wins > 0 else [])) # until 0.20 there was one
	amount = clampi(int(t.get("amount", 1)), 1, MOST_MEALS)
	left = clampi(int(t.get("left", 0)), 0, MOST_MEALS) if cook > 0 else 0
	cook_time = float(t.get("cook_time", 0))
	_tell_ring()


func _tell_ring() -> void:
	KINDLE.ring = "stone" if "ring" in works else "wood" if "deck" in works else "dirt"


func store_in(save: Dictionary) -> void:
	save.town = {"built": built.duplicate(), "works": works.duplicate(), "bread": snappedf(bread_left, 0.1), "pantry": pantry.duplicate(), "went": went, "wins": wins, "cave": cave, "cleared": cleared.duplicate(), "beat": beat.duplicate(),
		"cook": cook, "recipe": recipe, "amount": amount, "left": left, "cook_time": snappedf(cook_time, 0.1)}


func to_build(owned: Array) -> Array:
	return BUILDINGS.keys().filter(func(id: String) -> bool: return id not in built and _have(BUILDINGS[id].get("with", 0), owned) and wins >= BUILDINGS[id].get("after", 0))


static func _have(who: Variant, owned: Array) -> bool:
	return owned.any(LOOM.is_bug) if who is String else who == 0 or who in owned


## What can be made better now. The circle in steps, after the trimming; the station only when there is a pot.
func to_improve() -> Array:
	return WORKS.keys().filter(func(id: String) -> bool: return id not in works and {"deck": "trim" in works, "ring": "deck" in works, "station": "pot" in built}.get(id, true))


static func about(id: String) -> Dictionary:
	return BUILDINGS[id] if BUILDINGS.has(id) else WORKS[id]


static func price(id: String) -> String:
	var cost: Dictionary = about(id).cost
	return " and ".join(cost.keys().map(func(part: String) -> String: return "%d %s" % [cost[part], CAMP.ITEMS[part].name.to_lower()]))


## Why it can't be built now, or "".
func needs(id: String, camp: CAMP) -> String:
	var cost: Dictionary = about(id).cost
	if not FARM.can_pay(camp, cost):
		return "It takes %s. You have %s." % [price(id), " and ".join(cost.keys().map(func(part: String) -> String: return str(camp.count(part))))]
	return ""


func build(id: String, camp: CAMP) -> void:
	FARM.pay(camp, about(id).cost)
	if BUILDINGS.has(id):
		built.append(id)
	else:
		works.append(id)
		_tell_ring()


func has_station() -> bool:
	return "station" in works


func actions(player: Vector2) -> Array:
	for id: String in built:
		var far := player.distance_to(KINDLE.spot(id))
		if far < BUILDINGS[id].reach and far < player.distance_to(KINDLE.bench()):
			return [{"id": id, "label": "Cooking station" if id == "pot" and has_station() else BUILDINGS[id].label}]
	return []


# --- Who comes along into the dungeon ---

var went := 0 # who went in last time
var wins := 0 # how many bosses you beat, all runs together
var cave := "mossy" # the dungeon you chose last
var cleared: Array = [] # those where you beat the last wave, which opens the next
var beat: Array = [] # and where you beat a boss at all


# --- The cooking station ---

func cooking() -> bool:
	return cook > 0 and left > 0


## The one who cooks, in a list.
func cooks() -> Array:
	return [cook] if cook > 0 else []


static func eligible(party: Array) -> Array:
	return party.filter(func(dex: int) -> bool: return dex in LURE.FIRE)


## Sends a fire Pokémon to the station, or back. `which` counts the one that cooks first. There is room for one, so a
## new one takes its place.
func assign(which: int, party: Array) -> Array:
	if which < cooks().size():
		var was := cook
		party.append(was)
		cook = 0
		left = 0
		cook_time = 0.0
		return [true, FORMS.name_of(was) + " is back in your party."]
	var dex: int = eligible(party)[which - cooks().size()]
	party.erase(dex)
	if cook > 0:
		party.append(cook)
	cook = dex
	return [true, FORMS.name_of(dex) + " cooks for you now."]


## How many of a meal the chest has enough for.
func enough_for(meal: String) -> int:
	var cost: Dictionary = CAMP.MEALS[meal].cost
	return cost.keys().map(func(part: String) -> int: return pantry.get(part, 0) / cost[part]).min()


## Moves all of one thing into the chest or out of it.
func move(id: String, camp: CAMP, out: bool) -> int:
	var many: int = pantry.get(id, 0) if out else camp.count(id)
	camp.add(id, many if out else -many)
	_put(id, -many if out else many)
	return many


func _put(id: String, many: int) -> void:
	pantry[id] = pantry.get(id, 0) + many
	if pantry[id] <= 0:
		pantry.erase(id)


func choose(meal: String) -> Array:
	if cooking():
		return [false, "%s is still cooking. Stop it first." % FORMS.name_of(cook)]
	recipe = meal
	return [true, ""]


func change_amount(by: int) -> Array:
	if cooking():
		return [false, "%s is still cooking. Stop it first." % FORMS.name_of(cook)]
	amount = clampi(amount + by, 1, MOST_MEALS)
	return [true, ""]


func start() -> Array:
	if cook == 0:
		return [false, "Nobody cooks here yet. Send a fire Pokémon, in the tab Helper."]
	var most := enough_for(recipe)
	if most < amount:
		return [false, "The chest has enough for %d. %s" % [most, CAMP.MEALS[recipe].text]]
	left = amount
	cook_time = 0.0
	return [true, "%s starts cooking." % FORMS.name_of(cook)]


func stop() -> Array:
	left = 0
	cook_time = 0.0
	return [true, "The cooking stops. What was not used is still in the chest."]


## One moment at the station. Returns what to tell the player, if anything.
func cook_on(delta: float, hearts: Dictionary) -> String:
	if not cooking():
		return ""
	if enough_for(recipe) < 1:
		left = 0
		return "%s stops cooking. The chest at the station is empty." % FORMS.name_of(cook)
	cook_time += delta * BOARD.pace(hearts, cook, hurry())
	if cook_time < COOK_TIME:
		return ""
	cook_time = 0.0
	for part: String in CAMP.MEALS[recipe].cost:
		_put(part, -CAMP.MEALS[recipe].cost[part])
	_put(recipe, CAMP.MEALS[recipe].makes)
	left -= 1
	return "%s is done: %s. It is in the chest at the station." % [FORMS.name_of(cook), BOARD.counted(recipe, amount)] if left == 0 else ""


# --- Bread ---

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
