extends RefCounted
## What you own and what you can do with it: berries, searching, crafting, the fire and the bowl. No drawing.

const KINDLE := preload("res://game/kindle.gd")

const TABS := ["Food", "Seeds", "Crafting", "Key items", "Upgrades"] # of the bag (the last: owner, 0.23.0)
const ITEMS := {
	"oran": {"name": "Oran Berries", "tab": "Food", "text": "Light blue. Water Pokémon like them."},
	"cheri": {"name": "Cheri Berries", "tab": "Food", "text": "Red and hot. Fire Pokémon like them."},
	"lum": {"name": "Lum Berries", "tab": "Food", "text": "Green. Grass Pokémon like them."},
	"wheat": {"name": "Wheat", "tab": "Food", "text": "From your farm. Birds like it."},
	"stew": {"name": "Forest Stew", "tab": "Food", "text": "In a bowl it brings rare Pokémon. A wild one that gets it from you trusts you sooner."},
	"ration": {"name": "Forest Trail Mix", "tab": "Food", "text": "For in a dungeon: your Pokémon is completely well again."},
	"stick": {"name": "Sticks", "tab": "Crafting", "text": "Put them round the fire. Each gives light and helps a Pokémon trust you, until it breaks."},
	"log": {"name": "Logs", "tab": "Crafting", "text": "For crafting, at your bag or your crafting table."},
	"stone": {"name": "Stones", "tab": "Crafting", "text": "For crafting, and for a house of stone."},
	"torch": {"name": "Torches", "tab": "Key items", "text": "Choose where each one stands. Beside it you can pick it up again."},
	"plank": {"name": "Planks", "tab": "Crafting", "text": "For building. Treecko and Chimchar help with that."},
	"trap": {"name": "Traps", "tab": "Key items", "text": "For beside a crop field. Fewer crops get eaten there, until it breaks."},
	"oran_seed": {"name": "Oran Seeds", "tab": "Seeds", "text": "Grows a berry tree in a berry plot, which you make from the Build menu."},
	"cheri_seed": {"name": "Cheri Seeds", "tab": "Seeds", "text": "Grows a berry tree in a berry plot, which you make from the Build menu."},
	"lum_seed": {"name": "Lum Seeds", "tab": "Seeds", "text": "Grows a berry tree in a berry plot, which you make from the Build menu."},
	"wheat_seed": {"name": "Wheat Seeds", "tab": "Seeds", "text": "From the deep woods. Sow them in a crop field, which you make from the Build menu."},
	"flower": {"name": "Flower Seeds", "tab": "Seeds", "text": "A flower bed, where you like. The first ten help the farm and attract a bee."},
	"bowl": {"name": "Bowl", "tab": "Crafting", "text": "Put it where you like and fill it with berries or wheat."},
	"book": {"name": "Old book", "tab": "Key items", "text": "Everything about the hollow, and your buttons. It opens on the top screen."},
	"string": {"name": "String", "tab": "Crafting", "text": "Your bugs spin it at Bug's Loom. For fishing nets and traps."},
	"net": {"name": "Fishing Nets", "tab": "Key items", "text": "Stand it in the river by the bank. It gathers things by itself, 10 times."},
	"mossy_egg": {"name": "Mossy Egg", "tab": "Key items", "text": "From the Mossy Cave. Happiny can hatch it in a nursery."},
	"sandy_egg": {"name": "Sandy Egg", "tab": "Key items", "text": "From the Quicksand Cave. Happiny can hatch it in a nursery."},
	"rusty_egg": {"name": "Rusty Egg", "tab": "Key items", "text": "From the Abandoned Factory. Happiny can hatch it in a nursery."},
	"crystal_egg": {"name": "Crystal Egg", "tab": "Key items", "text": "From the Crystal Cavern. Happiny can hatch it in a nursery."},
	"cinder_egg": {"name": "Cinder Egg", "tab": "Key items", "text": "From the Cinderscale Cave. Happiny can hatch it in a nursery."},
	"forest_egg": {"name": "Forest Egg", "tab": "Key items", "text": "From deep in the woods. Happiny can hatch it in a nursery."},
	"bird_egg": {"name": "Bird Egg", "tab": "Key items", "text": "From a nest deep in the woods. Happiny can hatch it in a nursery."},
	"river_egg": {"name": "River Egg", "tab": "Key items", "text": "From the reeds by the river. Happiny can hatch it in a nursery."},
	"rare_candy": {"name": "Rare Candy", "tab": "Upgrades", "text": "From the dungeons. In the nursery it gives a Pokémon a level."},
	"memory_stone": {"name": "Memory Stone", "tab": "Upgrades", "text": "An evolution stone, from the boss of a dungeon. At the shrine it lets a Pokémon evolve."},
	"hp_up": {"name": "HP Up", "tab": "Upgrades", "text": "A vitamin. In the lab it gives a Pokémon 5% more HP potential."},
	"protein": {"name": "Protein", "tab": "Upgrades", "text": "A vitamin. In the lab it gives a Pokémon 5% more attack potential."},
	"iron": {"name": "Iron", "tab": "Upgrades", "text": "A vitamin. In the lab it gives a Pokémon 5% more defense potential."},
	"mossy_dna": {"name": "Mossy DNA", "tab": "Upgrades", "text": "From a Mossy Chest. Nobody knows yet what it is for. Keep it safe."},
	"sandy_dna": {"name": "Sandy DNA", "tab": "Upgrades", "text": "From a Sandy Chest. Nobody knows yet what it is for. Keep it safe."},
	"rusty_dna": {"name": "Rusty DNA", "tab": "Upgrades", "text": "From a Rusty Chest. Nobody knows yet what it is for. Keep it safe."},
	"crystal_dna": {"name": "Crystal DNA", "tab": "Upgrades", "text": "From a Crystal Chest. Nobody knows yet what it is for. Keep it safe."},
	"cinder_dna": {"name": "Cinder DNA", "tab": "Upgrades", "text": "From a Cinder Chest. Nobody knows yet what it is for. Keep it safe."},
	"mossy_chest": {"name": "Mossy Chest", "tab": "Key items", "text": "From a boss of the Mossy Cave. Coins, and perhaps some Mossy DNA."},
	"sandy_chest": {"name": "Sandy Chest", "tab": "Key items", "text": "From a boss of the Quicksand Cave. Coins, and perhaps some Sandy DNA."},
	"rusty_chest": {"name": "Rusty Chest", "tab": "Key items", "text": "From a boss of the Abandoned Factory. Coins, and perhaps vitamins or Rusty DNA."},
	"crystal_chest": {"name": "Crystal Chest", "tab": "Key items", "text": "From a boss of the Crystal Cavern. Coins, and perhaps some Crystal DNA."},
	"cinder_chest": {"name": "Cinder Chest", "tab": "Key items", "text": "From a boss of the Cinderscale Cave. Coins, and perhaps some Cinder DNA."},
	"honey": {"name": "Honey", "tab": "Food", "text": "In a bowl it draws wild Pokémon to the trees, crops and flowers close by. Or trade it for treats at Combee's."},
}
## Of each search, as long as there is someone new to hatch. Birds and the river: owner, 0.23.0. We kept Forest Eggs as
## they were, or nobody could hatch from them any more.
const EGG_CHANCE := {"river_egg": 0.05, "bird_egg": 0.05, "forest_egg": 0.02}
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
	"net": {"cost": {"string": 5}, "makes": 1, "text": "5 string. It gathers things from the river, 10 times."},
	"trap": {"cost": {"string": 5, "stone": 3}, "makes": 1, "text": "5 string and 3 stones. Crops beside it get eaten less."},
}
## Cooked in the pot by the fire.
const MEALS := {
	"stew": {"cost": {"oran": 5, "cheri": 5, "lum": 5}, "makes": 1, "text": "Brings rare Pokémon to a bowl. 5 of every berry."},
	"ration": {"cost": {"wheat": 5}, "makes": 1, "text": "Heals your Pokémon in a dungeon. 5 of every crop: wheat."},
}
const BERRIES := ["oran", "cheri", "lum"]
const FOODS := BERRIES + ["wheat", "stew"] # what can go in a bowl
const SEEDS := ["oran_seed", "cheri_seed", "lum_seed"]
const MOST_BOWLS := 2

const SEARCH_CHANCE := 0.5
const TREE_FINDS := [["stick", 0.5], ["log", 0.1]] # at a tree at the edge of the forest (owner, 0.23.0)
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
const BUSH_REGROWS := 10 # times that a bush grows back; after that it is gone, and the last berries bring a seed
const MAX_STICKS := 5
const STICK_LASTS := 300.0 # seconds; then one breaks, and the fire loses its part of the light
const TRUST_PER_STICK := 0.1
const STEW_TRUST := 0.3 # this much more chance that a wild one stays when you feed it Forest Stew
const MOST_HONEY := 5 # in one bowl (owner, 0.22.0)
const PER_HONEY := 0.025 # more chance that someone wild comes to what grows near it, for each honey (owner)
const HONEY_REACH := 145.0 # how near: two and a half metres (owner)

const BUSH_REACH := 58.0
const BAG_REACH := 46.0
const BOWL_REACH := 44.0
const BOOK_REACH := 34.0
const FIRE_REACH := 66.0
const CAMP_REACH := 150.0 # for using things out of the bag
const TREE_REACH := 38.0
const RIVER_REACH := 26.0

var bag := {}
var sticks := 0
var stick_time := 0.0 # since the last one broke
var bowls: Array[Dictionary] = [] # {food: "empty" or a berry, meal: how many of them, honey: how much of that}
var pointless: Array = [] # foods that nobody new comes for; main.gd keeps this up to date
var book := false # whether you have picked up the book
var helpers := {} # search -> how many Pokémon help with it, each saves a second
var faster := 0.0 # the part of a search that your skill saves, from skills.gd
var double_chance := 0.0 # of a double harvest, also from there
var double_stones := 0.0 # the same for stones
var eggs := {} # search -> the kinds of egg that can lie there now; main.gd keeps this up to date
var earned := {} # what there is experience for, and how many of it: see skills.gd
var picks := {} # bush -> how often you picked it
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
	stick_time = clampf(float(save.get("stick_time", 0)), 0, STICK_LASTS)
	book = save.book
	picks = {}
	for b: Dictionary in KINDLE.BUSHES:
		picks[b.id] = int(save.get("picks", {}).get(b.id, 0))
	_tell_bushes()
	bowls = []
	for b: Dictionary in save.bowls.slice(0, MOST_BOWLS):
		var full: bool = b.food in FOODS
		bowls.append({"food": b.food if full else "empty", "meal": clampi(int(b.meal), 1, FULL_BOWL) if full else 0, "honey": clampi(int(b.get("honey", 0)), 0, MOST_HONEY)})


func store_in(save: Dictionary) -> void:
	save.bag = bag.duplicate()
	save.sticks = sticks
	save.stick_time = snappedf(stick_time, 0.1)
	save.book = book
	save.picks = picks.duplicate()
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


## What you have that someone may still come for.
func fillings() -> Array:
	return FOODS.filter(func(id: String) -> bool: return count(id) > 0 and id not in pointless)


func has_food(which := 0) -> bool:
	return which < bowls.size() and bowls[which].food in FOODS


## The chance that a wild Pokémon stays once it has eaten: 10% for each stick round the fire, and more for Forest Stew.
func trust(stew := false) -> float:
	return sticks * TRUST_PER_STICK + (STEW_TRUST if stew else 0.0)


## How much honey there is in a bowl.
func sweet(which: int) -> int:
	return bowls[which].honey


func drip(which: int) -> String:
	add("honey", -1)
	bowls[which].honey += 1
	return "%d of %d honey. Wild ones come %s more often to what grows near it." % [sweet(which), MOST_HONEY, percent(sweet(which) * PER_HONEY)]


static func percent(k: float) -> String:
	return ("%.1f" % (k * 100)).trim_suffix(".0") + "%"


## The bowl that draws wild ones to one of these places, the one with the most honey, or -1.
func sweetest(places: Array) -> int:
	var best := -1
	for i in bowls.size():
		if sweet(i) > 0 and (best < 0 or sweet(i) > sweet(best)) and places.any(func(at: Vector2) -> bool: return at.distance_to(KINDLE.spot("bowl%d" % i)) <= HONEY_REACH):
			best = i
	return best


## How much more often a wild one comes to these places.
func lured(places: Array) -> float:
	var i := sweetest(places)
	return sweet(i) * PER_HONEY if i >= 0 else 0.0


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
		return {"id": "bag", "label": "Craft" if KINDLE.spots.has("table") else "Open the bag"}
	if not book and player.distance_to(KINDLE.BOOK) < BOOK_REACH:
		return {"id": "book", "label": "Pick up the book"}
	for i: int in _bowls_from(player):
		if player.distance_to(KINDLE.spot("bowl%d" % i)) >= BOWL_REACH:
			break
		if not has_food(i) and not fillings().is_empty():
			return {"id": "fill", "label": "Fill the bowl", "bowl": i}
		if has_food(i) and bowls[i].meal < FULL_BOWL and bowls[i].food in fillings():
			return {"id": "more", "label": "%s (%d of %d)" % [{"wheat": "Add wheat", "stew": "Add stew"}.get(bowls[i].food, "Add a berry"), bowls[i].meal, FULL_BOWL], "bowl": i}
		if sweet(i) < MOST_HONEY and count("honey") > 0:
			return {"id": "drip", "label": "Add honey (%d of %d)" % [sweet(i), MOST_HONEY], "bowl": i}
	if hungry_friend and any_berry() != "" and player.distance_to(KINDLE.CENTRE) < CAMP_REACH:
		return {"id": "feed", "label": "Put berries down"}
	if player.distance_to(KINDLE.CENTRE) < FIRE_REACH and sticks < MAX_STICKS and count("stick") > 0:
		return {"id": "stick", "label": "Add a stick"}
	for b: Dictionary in KINDLE.bushes:
		if not bare.has(b.id) and player.distance_to(b.at) < BUSH_REACH:
			return {"id": "pick", "label": "Pick " + ITEMS[b.id].name, "bush": b.id}
	if KINDLE.river_gap(player) < RIVER_REACH:
		return {"id": "search", "label": "Search", "where": "river"}
	if not tree_at(player).is_empty():
		return {"id": "search", "label": "Search", "where": "woods" if KINDLE.depth(player) > DEEP else "tree"}
	return {}


## The bowls, nearest first.
func _bowls_from(player: Vector2) -> Array:
	var out := range(bowls.size())
	out.sort_custom(func(a: int, b: int) -> bool: return player.distance_to(KINDLE.spot("bowl%d" % a)) < player.distance_to(KINDLE.spot("bowl%d" % b)))
	return out


## The bowl within reach that something is in, or -1.
func full_bowl_at(player: Vector2) -> int:
	for i: int in _bowls_from(player):
		if player.distance_to(KINDLE.spot("bowl%d" % i)) < BOWL_REACH and (has_food(i) or sweet(i) > 0):
			return i
	return -1


## What is in a bowl goes back into your bag.
func take_out(which: int) -> String:
	var back := []
	if has_food(which):
		back.append([bowls[which].meal, bowls[which].food])
	if sweet(which) > 0:
		back.append([sweet(which), "honey"])
	for one: Array in back:
		add(one[1], one[0])
	empty_bowl(which)
	bowls[which].honey = 0
	return "The bowl is empty. %s back in your bag." % " and ".join(back.map(func(one: Array) -> String: return "%d %s" % [one[0], ITEMS[one[1]].name]))


## The nearest tree within reach, or empty.
static func tree_at(player: Vector2) -> Dictionary:
	var best := {}
	for t: Dictionary in KINDLE.trees_near(player):
		var gap := player.distance_to(t.at)
		if gap < TREE_REACH and (best.is_empty() or gap < player.distance_to(best.at)):
			best = t
	return best


func _tell_bushes() -> void:
	KINDLE.set_bushes(picks.keys().filter(func(id: String) -> bool: return picks[id] > BUSH_REGROWS))


func earns(what: String, many: int) -> void:
	earned[what] = earned.get(what, 0) + many


func pick(bush: String) -> String:
	picks[bush] = picks.get(bush, 0) + 1
	var left: int = BUSH_REGROWS + 1 - picks[bush]
	if left > 0:
		bare[bush] = REGROW
	else:
		_tell_bushes()
	var amount := PICKED * (2 if double_chance > 0 and dice.randf() < double_chance else 1)
	add(bush, amount)
	earns("harvest", amount)
	var seed_too := dice.randf() < SEED_CHANCE or left <= 0
	if seed_too:
		add(bush + "_seed", 1)
		earns("seed", 1)
	return "%d %s%s %s" % [amount, ITEMS[bush].name, ", and a seed!" if seed_too else ".",
		"That was the last of this bush." if left <= 0 else "The bush grows back %d more time%s." % [left, "" if left == 1 else "s"]]


## Starts something that takes a while: a search, or work on `on`.
func search(where: String, on: Variant = null) -> void:
	searching = where
	search_time = 0.0
	target = on


## The sticks burn up one by one. Returns what to tell the player, if anything.
func _burn_down(delta: float) -> String:
	if sticks == 0:
		stick_time = 0.0
		return ""
	stick_time += delta
	if stick_time < STICK_LASTS:
		return ""
	stick_time -= STICK_LASTS
	sticks -= 1
	return "The last stick breaks. The fire burns low." if sticks == 0 else "A stick in the fire breaks. %d of %d left." % [sticks, MAX_STICKS]


## Seconds until the next stick breaks.
func stick_left() -> float:
	return STICK_LASTS - stick_time


## Returns what to tell the player, if anything.
func step(delta: float, walking: bool) -> String:
	var broke := _burn_down(delta)
	var words := _go_on(delta, walking)
	return broke if words == "" else words


func _go_on(delta: float, walking: bool) -> String:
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
	for egg: String in eggs.get(where, []):
		if dice.randf() < EGG_CHANCE[egg]:
			add(egg, 1)
			earns("item", 1)
			return "You find an egg! It is a %s." % ITEMS[egg].name
	if where != "river":
		var roll := dice.randf()
		for find: Array in TREE_FINDS if where == "tree" else DEEP_FINDS:
			roll -= find[1]
			if roll < 0:
				return _found(find[0], dice.randi_range(1, MOST) if find[0] == "stick" else 1)
		return "You find nothing this time."
	if dice.randf() >= SEARCH_CHANCE:
		return "You find nothing this time."
	return _found("stone", dice.randi_range(1, MOST) * (2 if double_stones > 0 and dice.randf() < double_stones else 1))


func _found(id: String, amount: int) -> String:
	add(id, amount)
	earns({"flower": "seed", "wheat_seed": "seed", "stone": "stone"}.get(id, "item"), amount)
	var thing: String = ITEMS[id].name.to_lower()
	return "You find %d %s." % [amount, thing if amount > 1 else thing.trim_suffix("s")]


func add_stick() -> String:
	if count("stick") < 1 or sticks >= MAX_STICKS:
		return "There are enough sticks round the fire."
	add("stick", -1)
	sticks += 1
	return "%d of %d sticks round the fire." % [sticks, MAX_STICKS]


func place_bowl(at: Vector2) -> String:
	add("bowl", -1)
	KINDLE.spots["bowl%d" % bowls.size()] = at.round()
	bowls.append({"food": "empty", "meal": 0, "honey": 0})
	return "The bowl is down. Fill it with berries or wheat."


func fill(berry: String, which := 0) -> String:
	add(berry, -1)
	bowls[which].food = berry
	bowls[which].meal += 1
	return "%d of %d in the bowl." % [bowls[which].meal, FULL_BOWL]


## The food is gone; the honey stays.
func empty_bowl(which := 0) -> void:
	bowls[which].merge({"food": "empty", "meal": 0}, true)


## Using something out of the bag. Returns [did it work, what to say].
func use(id: String, player: Vector2) -> Array:
	var at_camp := player.distance_to(KINDLE.CENTRE) < CAMP_REACH
	if count(id) < 1:
		return [false, ""]
	if id in FOODS:
		if id in pointless:
			return [false, "Everyone who comes for this lives with you already."]
		if bowls.is_empty():
			return [false, "You need a bowl first. You can craft one."]
		var full := false
		for i: int in _bowls_from(player):
			if player.distance_to(KINDLE.spot("bowl%d" % i)) > CAMP_REACH:
				return [false, "Go to the bowl first."]
			if not has_food(i) or (bowls[i].food == id and bowls[i].meal < FULL_BOWL):
				return [true, fill(id, i)]
			full = full or bowls[i].food == id
		return [false, "The bowl is full." if full else "There is something else in the bowl."]
	if id == "honey":
		for i: int in _bowls_from(player):
			if player.distance_to(KINDLE.spot("bowl%d" % i)) < CAMP_REACH and sweet(i) < MOST_HONEY:
				return [true, drip(i)]
		return [false, "It goes in a bowl, %d at most. Combee also trades it for treats." % MOST_HONEY]
	if id == "stick":
		if not at_camp:
			return [false, "Go to the campfire to use this."]
		return [sticks < MAX_STICKS, add_stick()]
	return [false, ITEMS[id].text]


## As many as there are places for.
func enough_bowls() -> bool:
	return bowls.size() + count("bowl") >= MOST_BOWLS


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
