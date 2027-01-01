extends RefCounted
## What you own and what you can do with it: berries, searching, crafting, the fire and the bowl. No drawing.

const KINDLE := preload("res://game/kindle.gd")

const ITEMS := {
	"oran": {"name": "Oran Berries", "tab": "Food", "text": "Light blue. Water Pokémon like them."},
	"cheri": {"name": "Cheri Berries", "tab": "Food", "text": "Red and hot. Fire Pokémon like them."},
	"lum": {"name": "Lum Berries", "tab": "Food", "text": "Green. Grass Pokémon like them."},
	"wheat": {"name": "Wheat", "tab": "Food", "text": "From your farm. Birds like it."},
	"stew": {"name": "Forest Stew", "tab": "Food", "text": "Put it in a bowl. Its smell brings rare Pokémon."},
	"bread": {"name": "Berry Bread", "tab": "Food", "text": "Share it: everyone at work is faster for a day."},
	"ration": {"name": "Trail Bundle", "tab": "Food", "text": "Food for the dungeons. It keeps until you can go there."},
	"stick": {"name": "Sticks", "tab": "Crafting", "text": "Put them round the fire. Each one helps a Pokémon trust you."},
	"log": {"name": "Logs", "tab": "Crafting", "text": "For crafting, at your bag or your crafting table."},
	"stone": {"name": "Stones", "tab": "Crafting", "text": "For crafting, and for a house of stone."},
	"torch": {"name": "Torches", "tab": "Crafting", "text": "Stand where you want the light and use one. A picks it up again."},
	"plank": {"name": "Planks", "tab": "Crafting", "text": "For building. Treecko and Chimchar help with that."},
	"scarecrow": {"name": "Scarecrow", "tab": "Crafting", "text": "Put it up on your farm to keep the beds safe."},
	"oran_seed": {"name": "Oran Seeds", "tab": "Crafting", "text": "Grows a berry tree at one of the holes round your farmhouse."},
	"cheri_seed": {"name": "Cheri Seeds", "tab": "Crafting", "text": "Grows a berry tree at one of the holes round your farmhouse."},
	"lum_seed": {"name": "Lum Seeds", "tab": "Crafting", "text": "Grows a berry tree at one of the holes round your farmhouse."},
	"wheat_seed": {"name": "Wheat Seeds", "tab": "Crafting", "text": "From the deep woods. Sow them in the beds of your farm."},
	"flower": {"name": "Flower Seeds", "tab": "Crafting", "text": "Plant them beside the roads. Each one helps the farm."},
	"bowl": {"name": "Bowl", "tab": "Crafting", "text": "Put it by the campfire and fill it with berries or wheat."},
}
const WORDS := {
	"river": "Searching...", "tree": "Searching...", "woods": "Searching...", "cut": "Cutting...", "burn": "Burning...", "build": "Building...", "home": "Building...", "cook": "Cooking...",
}
const SEARCHES := ["river", "tree", "woods"] # these start again by themselves
const QUICKEST := 1.0 # seconds; nothing makes a search shorter
const TIMES := {"river": 10.0, "tree": 10.0, "woods": 10.0, "cut": 5.0, "burn": 5.0, "build": 8.0, "home": 8.0, "cook": 6.0}
const RECIPES := {
	"bowl": {"cost": {"log": 1, "stone": 2}, "makes": 1, "text": "1 log and 2 stones. Two bowls at most."},
	"torch": {"cost": {"stick": 5, "log": 1}, "makes": 1, "text": "5 sticks and 1 log. Put it wherever you like."},
	"plank": {"cost": {"log": 1, "stone": 4}, "makes": 4, "text": "1 log and 4 stones make 4 planks."},
	"scarecrow": {"cost": {"stick": 5, "plank": 2}, "makes": 1, "text": "5 sticks and 2 planks. Keeps the beds safe."},
	"stick": {"cost": {"log": 1}, "makes": 20, "text": "Break 1 log into 20 sticks."},
}
## Cooked in the pot by the fire.
const MEALS := {
	"stew": {"cost": {"oran": 3, "cheri": 3, "lum": 3}, "makes": 1, "text": "Brings rare Pokémon to a bowl. 3 of each berry."},
	"bread": {"cost": {"wheat": 6, "oran": 2}, "makes": 1, "text": "Makes your workers faster. 6 wheat, 2 Oran."},
	"ration": {"cost": {"wheat": 2, "cheri": 2, "lum": 2}, "makes": 1, "text": "For the dungeons. 2 wheat, 2 Cheri, 2 Lum."},
}
const BERRIES := ["oran", "cheri", "lum"]
const FOODS := BERRIES + ["wheat", "stew"] # what can go in a bowl
const SEEDS := ["oran_seed", "cheri_seed", "lum_seed"]

const SEARCH_CHANCE := 0.5
const LOG_CHANCE := 0.1 # of a successful search at a tree
const DEEP := 0.6 # KINDLE.depth from which the woods are deep
const DEEP_FINDS := [["log", 0.1], ["stick", 0.4], ["flower", 0.05], ["wheat_seed", 0.05]] # 60% in all
const LOGS_FROM := 5 # one tree, cut down
const LOGS_TO := 10
const STICKS_PER_LOG := 1.5 # that fall with it, rounded up
const SEED_CHANCE := 0.1
const FULL_BOWL := 5
const MOST := 5
const PICKED := 3 # berries from one bush
const REGROW := 60.0
const MAX_STICKS := 5
const TRUST_PER_STICK := 0.1

const BUSH_REACH := 58.0
const BAG_REACH := 46.0
const BOWL_REACH := 44.0
const FIRE_REACH := 66.0
const CAMP_REACH := 150.0 # for using things out of the bag
const TREE_REACH := 38.0
const RIVER_REACH := 26.0

var bag := {}
var sticks := 0
var bowls: Array[Dictionary] = [] # by the fire: {food: "empty" or a berry, meal: how many of them}
var helpers := {} # search -> how many Pokémon help with it, each saves a second
var faster := 0.0 # the part of a search that your skill saves, from skills.gd
var double_chance := 0.0 # of a double harvest, also from there
var double_stones := 0.0 # the same for stones
var earned := [] # what there is experience for
var bare := {} # bush -> seconds until there are berries again
var searching := "" # what you are busy with, one of TIMES
var finished := "" # work other than searching that was done this moment
var target: Variant = null # the tree or road you are working on
var search_time := 0.0
var dice := RandomNumberGenerator.new()


func load_from(save: Dictionary) -> void:
	bag = {}
	for id: String in ITEMS:
		var count := int(save.bag.get(id, 0))
		if count > 0:
			bag[id] = count
	sticks = clampi(int(save.sticks), 0, MAX_STICKS)
	bowls = []
	for b: Dictionary in save.bowls.slice(0, KINDLE.BOWLS.size()):
		var full: bool = b.food in FOODS
		bowls.append({"food": b.food if full else "empty", "meal": clampi(int(b.meal), 1, FULL_BOWL) if full else 0})


func store_in(save: Dictionary) -> void:
	save.bag = bag.duplicate()
	save.sticks = sticks
	save.bowls = bowls.duplicate(true)


func count(id: String) -> int:
	return bag.get(id, 0)


func add(id: String, amount: int) -> void:
	bag[id] = count(id) + amount
	if bag[id] <= 0:
		bag.erase(id)


func any_berry() -> String:
	for id: String in BERRIES:
		if count(id) > 0:
			return id
	return ""


func any_food() -> bool:
	return any_berry() != "" or count("wheat") > 0


## Anything that can go in a bowl.
func any_filling() -> bool:
	return FOODS.any(func(id: String) -> bool: return count(id) > 0)


func has_food(which := 0) -> bool:
	return which < bowls.size() and bowls[which].food in FOODS


## The chance that a wild Pokémon stays once it has eaten.
func trust() -> float:
	return sticks * TRUST_PER_STICK


## How far along the work is, 0 to 1.
func progress() -> float:
	return minf(search_time / time_for(searching), 1) if searching != "" else 0.0


## Seconds that some work takes.
func time_for(what: String) -> float:
	return maxf((TIMES[what] - helpers.get(what, 0)) * (1 - faster if what in SEARCHES else 1.0), QUICKEST)


## What A or the button in the middle does here: {id, label}, or empty.
func action(player: Vector2, hungry_friend: bool) -> Dictionary:
	if searching != "":
		return {"id": "wait", "label": WORDS[searching]}
	if player.distance_to(KINDLE.bench()) < BAG_REACH:
		return {"id": "bag", "label": "Craft" if KINDLE.home > 0 else "Open the bag"}
	for i: int in _bowls_from(player):
		if player.distance_to(KINDLE.BOWLS[i]) >= BOWL_REACH:
			break
		if i == bowls.size() and count("bowl") > 0:
			return {"id": "place", "label": "Put the bowl down"}
		if i >= bowls.size():
			continue
		if not has_food(i) and any_filling():
			return {"id": "fill", "label": "Fill the bowl"}
		if has_food(i) and bowls[i].meal < FULL_BOWL and count(bowls[i].food) > 0:
			return {"id": "more", "label": "%s (%d of %d)" % [{"wheat": "Add wheat", "stew": "Add stew"}.get(bowls[i].food, "Add a berry"), bowls[i].meal, FULL_BOWL], "bowl": i}
	if hungry_friend and any_berry() != "" and player.distance_to(KINDLE.CENTRE) < CAMP_REACH:
		return {"id": "feed", "label": "Put berries down"}
	if player.distance_to(KINDLE.CENTRE) < FIRE_REACH and sticks < MAX_STICKS and count("stick") > 0:
		return {"id": "stick", "label": "Add a stick"}
	for b: Dictionary in KINDLE.BUSHES:
		if not bare.has(b.id) and player.distance_to(b.at) < BUSH_REACH:
			return {"id": "pick", "label": "Pick " + ITEMS[b.id].name, "bush": b.id}
	if KINDLE.river_gap(player) < RIVER_REACH:
		return {"id": "search", "label": "Search", "where": "river"}
	if not tree_at(player).is_empty():
		return {"id": "search", "label": "Search", "where": "woods" if KINDLE.depth(player) > DEEP else "tree"}
	return {}


## The places for bowls, nearest first.
static func _bowls_from(player: Vector2) -> Array:
	var out := range(KINDLE.BOWLS.size())
	out.sort_custom(func(a: int, b: int) -> bool: return player.distance_to(KINDLE.BOWLS[a]) < player.distance_to(KINDLE.BOWLS[b]))
	return out


## The nearest tree within reach, or empty.
static func tree_at(player: Vector2) -> Dictionary:
	var best := {}
	for t: Dictionary in KINDLE.trees_near(player):
		var gap := player.distance_to(t.at)
		if gap < TREE_REACH and (best.is_empty() or gap < player.distance_to(best.at)):
			best = t
	return best


func pick(bush: String) -> String:
	bare[bush] = REGROW
	var amount := PICKED * (2 if double_chance > 0 and dice.randf() < double_chance else 1)
	add(bush, amount)
	earned.append("harvest")
	if dice.randf() < SEED_CHANCE:
		add(bush + "_seed", 1)
		earned.append("seed")
		return "%d %s, and a seed!" % [amount, ITEMS[bush].name]
	return "%d %s." % [amount, ITEMS[bush].name]


## Starts something that takes a while: a search, or work on `on`.
func search(where: String, on: Variant = null) -> void:
	searching = where
	search_time = 0.0
	target = on


## Returns what to tell the player, if anything.
func step(delta: float, walking: bool) -> String:
	for id: String in bare.keys():
		bare[id] -= delta
		if bare[id] <= 0:
			bare.erase(id)
	finished = ""
	if searching == "":
		return ""
	if walking:
		searching = ""
		return "You stop."
	search_time += delta
	if search_time < time_for(searching):
		return ""
	var where := searching
	searching = ""
	if where in ["cut", "burn", "build", "home", "cook"]:
		finished = where
		return ""
	search(where) # and on to the next one, until you walk away
	return _find(where)


func _find(where: String) -> String:
	if where == "woods":
		var roll := dice.randf()
		for find: Array in DEEP_FINDS:
			roll -= find[1]
			if roll < 0:
				return _found(find[0], dice.randi_range(1, MOST) if find[0] == "stick" else 1)
		return "You find nothing this time."
	if dice.randf() >= SEARCH_CHANCE:
		return "You find nothing this time."
	var id := "stone"
	var amount := dice.randi_range(1, MOST)
	if where == "river" and double_stones > 0 and dice.randf() < double_stones:
		amount *= 2
	if where == "tree":
		id = "stick"
		if dice.randf() < LOG_CHANCE:
			id = "log"
			amount = 1
	return _found(id, amount)


func _found(id: String, amount: int) -> String:
	add(id, amount)
	earned.append({"flower": "seed", "wheat_seed": "seed", "stone": "stone"}.get(id, "item"))
	var thing: String = ITEMS[id].name.to_lower()
	return "You find %d %s." % [amount, thing if amount > 1 else thing.trim_suffix("s")]


func add_stick() -> String:
	if count("stick") < 1 or sticks >= MAX_STICKS:
		return "There are enough sticks round the fire."
	add("stick", -1)
	sticks += 1
	return "%d of %d sticks round the fire." % [sticks, MAX_STICKS]


func place_bowl() -> String:
	add("bowl", -1)
	bowls.append({"food": "empty", "meal": 0})
	return "The bowl stands by the fire. Fill it with berries or wheat."


func fill(berry: String, which := 0) -> String:
	add(berry, -1)
	bowls[which].food = berry
	bowls[which].meal += 1
	return "%d of %d in the bowl." % [bowls[which].meal, FULL_BOWL]


func empty_bowl(which := 0) -> void:
	bowls[which] = {"food": "empty", "meal": 0}


## Using something out of the bag. Returns [did it work, what to say].
func use(id: String, player: Vector2) -> Array:
	var at_camp := player.distance_to(KINDLE.CENTRE) < CAMP_REACH
	if count(id) < 1:
		return [false, ""]
	if id in FOODS:
		if bowls.is_empty():
			return [false, "You need a bowl by the campfire first."]
		if not at_camp:
			return [false, "The bowl is by the campfire."]
		var full := false
		for i: int in _bowls_from(player):
			if i >= bowls.size():
				continue
			if not has_food(i) or (bowls[i].food == id and bowls[i].meal < FULL_BOWL):
				return [true, fill(id, i)]
			full = full or bowls[i].food == id
		return [false, "The bowl is full." if full else "There is something else in the bowl."]
	if id in ["stick", "bowl"] and not at_camp:
		return [false, "Go to the campfire to use this."]
	if id == "stick":
		return [sticks < MAX_STICKS, add_stick()]
	if id == "bowl":
		return [true, place_bowl()]
	return [false, ITEMS[id].text]


## As many as there are places for.
func enough_bowls() -> bool:
	return bowls.size() + count("bowl") >= KINDLE.BOWLS.size()


static func recipe_for(id: String) -> Dictionary:
	return RECIPES.get(id, MEALS.get(id))


func can_make(id: String) -> bool:
	var cost: Dictionary = recipe_for(id).cost
	return cost.keys().all(func(part: String) -> bool: return count(part) >= cost[part])


func craft(id: String) -> Array:
	if id == "bowl" and enough_bowls():
		return [false, "Two bowls are enough."]
	var recipe: Dictionary = recipe_for(id)
	if not can_make(id):
		return [false, "Not enough. " + recipe.text]
	for part: String in recipe.cost:
		add(part, -recipe.cost[part])
	add(id, recipe.makes)
	return [true, "Made: %s. You have %d." % [ITEMS[id].name.to_lower(), count(id)]]
