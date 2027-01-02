extends RefCounted
## The book that lies by the fire. It opens on the top screen (owner, 0.22.0): on the left page what you read about, on the
## right page the tabs with everything you can look up, and your buttons. The numbers come from the rules themselves, so
## the book is never wrong. book_view.gd draws it. No drawing here.

const CAMP := preload("res://game/camp.gd")
const FARM := preload("res://game/farm.gd")
const MINE := preload("res://game/mine.gd")
const NETS := preload("res://game/nets.gd")
const BIRDS := preload("res://game/birds.gd")
const LOOM := preload("res://game/loom.gd")
const HONEY := preload("res://game/honey.gd")
const HOME := preload("res://game/home.gd")
const TOWN := preload("res://game/town.gd")
const WILD := preload("res://game/wild.gd")
const LURE := preload("res://game/lure.gd")
const BOARD := preload("res://game/board.gd")
const NURSERY := preload("res://game/nursery.gd")
const CAVES := preload("res://game/caves.gd")
const DUNGEON := preload("res://game/dungeon.gd")
const KINDLE := preload("res://game/kindle.gd")
const KEYS := preload("res://game/keys.gd")
const DOJO := preload("res://game/dojo.gd")
const CHESTS := preload("res://game/chests.gd")
const GROWTH := preload("res://game/growth.gd")

const TABS := ["Gathering", "Farming", "Buildables", "Dungeons", "Settings"]
const SETTINGS := 4
## What there is to read, by tab: id -> [name, icon].
const LISTS := [
	{"river": ["The river", "stone"], "tree": ["Trees", "stick"], "woods": ["Deep woods", "log"], "bush": ["Berry bushes", "oran"], "cut": ["Cutting trees", "log"],
		"mine": ["Mining", "stone"], "nets": ["Fishing nets", "net"], "birds": ["Birds", "birdhouse"], "string": ["String", "string"], "honey": ["Honey", "honey"], "eggs": ["Eggs", "forest_egg"]},
	{"bed": ["Crop fields", "wheat"], "hole": ["Berry plots", "lum"], "seeds": ["Seeds", "oran_seed"], "trap": ["Traps", "trap"], "flower": ["Flower beds", "flower"],
		"workers": ["Workers", "house"], "bowls": ["Food bowls", "bowl"], "sweet": ["Honey in bowls", "honey"], "wild": ["Wild visitors", "oran"], "stew": ["Forest Stew", "stew"], "ration": ["Trail Mix", "ration"]},
	{"home": ["Your house", "home"], "house": ["Farmhouse", "house"], "birdhouse": ["Birdhouse", "birdhouse"], "road": ["Roads", "design_road"], "ditch": ["Channels", "design_ditch"],
		"fence": ["Fences", "design_fence"], "torch": ["Torches", "torch"], "board": ["Notice board", "board"], "pot": ["Cooking pot", "pot"], "station": ["Cooking station", "station"],
		"market": ["Meowth's Market", "market"], "nursery": ["Nursery", "nursery"], "loom": ["Bug's Loom", "loom"], "spinda": ["Spinda's Moves", "spinda"], "honey": ["The Honey Pot", "honey"],
		"shrine": ["Evolution Shrine", "shrine"], "dojo": ["Dojo", "dojo"], "lab": ["Lab", "lab"], "ring": ["Campfire circle", "ring"]},
	{"fight": ["Fighting", "keys"], "waves": ["Waves, bosses", "mossy_chest"], "finds": ["What you find", "coin"], "levels": ["Getting stronger", "up_exp"], "chests": ["Chests", "rusty_chest"],
		"mossy": ["Mossy Cave", "cave_mossy"], "sandy": ["Quicksand Cave", "cave_sandy"], "rusty": ["Factory", "cave_rusty"], "crystal": ["Crystal Cavern", "cave_crystal"], "cinder": ["Cinderscale Cave", "cave_cinder"]},
]

const PAPER := Rect2(22, 12, 596, 336)
const LEFT := Rect2(42, 26, 262, 308)
const RIGHT := Rect2(336, 26, 262, 308)
const CROSS := Rect2(594, 6, 30, 30)
const ROWS := 10
const LINE := 25.5


static func entries(tab: int) -> Array:
	return KEYS.ROWS.keys() + ["reset"] if tab == SETTINGS else LISTS[tab].keys()


static func columns(tab: int) -> int:
	return 1 if tab == SETTINGS else 2


static func name_of(tab: int, id: String) -> String:
	if tab == SETTINGS:
		return "As it was at first" if id == "reset" else KEYS.ROWS[id].text
	return LISTS[tab][id][0]


# --- Where everything is, and what is under a finger ---

static func tab_box(i: int) -> Rect2:
	return Rect2(RIGHT.position.x + i * 52.8, RIGHT.position.y, 51, 24)


static func cell_box(slot: int, tab: int) -> Rect2:
	var many := columns(tab)
	var wide := (RIGHT.size.x - (many - 1) * 6) / many
	return Rect2(RIGHT.position.x + slot % many * (wide + 6), RIGHT.position.y + 48 + slot / many * LINE, wide, LINE - 3)


## "close", "tab" or "cell" with its number, or "".
static func hit(at: Vector2, tab: int) -> Array:
	if CROSS.grow(6).has_point(at) or not PAPER.grow(10).has_point(at):
		return ["close", 0]
	for i in TABS.size():
		if tab_box(i).grow(3).has_point(at):
			return ["tab", i]
	for i in entries(tab).size():
		if cell_box(i, tab).has_point(at):
			return ["cell", i]
	return ["", 0]


# --- What is on the left page ---

## Why you can't do anything with this yet, as a hint, or "" (owner, 0.22.0: grey until then). `known` comes from main.gd.
static func locked(tab: int, id: String, known: Dictionary) -> String:
	var lives := func(all: Array) -> bool: return all.any(func(dex: int) -> bool: return dex in known.owned)
	var built := func(what: String) -> bool: return what in known.built
	if tab == 0 and id == "cut" and not lives.call(LURE.GRASS):
		return "A grass Pokémon can cut trees. They like Lum Berries in a bowl."
	if tab == 0 and id == "mine" and not lives.call(MINE.MINERS):
		return "Three monkeys know how to dig in the rock. They like the berries of their own type, in a bowl."
	if (tab == 0 and id in ["nets", "string"] or tab == 1 and id == "trap") and not built.call("loom"):
		return "You need string for it. Bug Pokémon can spin some. They come where berry trees grow."
	if tab == 0 and id == "birds" and not known.birds:
		return "Birds need a house of their own. Look under Buildables."
	if id in ["honey", "sweet"] and not lives.call([FARM.COMBEE]):
		return "Something hums. It comes for flower beds, and the more there are the sooner."
	if (tab == 0 and id == "eggs" or id == "nursery") and not lives.call([TOWN.HAPPINY]):
		return "Someone small and pink knows all about eggs. It likes to walk between your crops."
	if tab == 1 and id == "workers" and not known.house:
		return "Pokémon can work for you once you have a farmhouse."
	if (tab == 1 and id in ["stew", "ration"] or id == "station") and not built.call("pot"):
		return "You need something to cook in first. Look under Buildables."
	if tab == 2:
		if id in ["house", "birdhouse", "ditch"] and not lives.call(FARM.BUILDERS) and not (id == "house" and known.house):
			return "Two Pokémon are good builders. One likes Lum Berries, the other Cheri Berries."
		if id == "road" and not lives.call(LURE.FIRE):
			return "A fire Pokémon can burn the path. They like Cheri Berries in a bowl."
		if id == "market" and not lives.call([TOWN.MEOWTH]):
			return "Someone with a coin on its head would love to sell you things. It walks between your crops."
		if id == "spinda" and not lives.call([TOWN.SPINDA]):
			return "A dizzy one remembers every attack there is. It stumbles between your crops."
		if id == "loom" and not known.owned.any(LOOM.is_bug):
			return "Bug Pokémon can spin string. They come where berry trees grow."
		if id == "dojo" and not lives.call([TOWN.RIOLU]):
			return "A small blue one loves to fight. Only the smell of Forest Stew brings it here."
		if id == "lab" and not known.owned.any(TOWN.is_type.bind("electric")):
			return "It takes a Pokémon with power in its cheeks, its wool or its tail. Some hatch from Forest Eggs."
		if id == "shrine" and known.wins < TOWN.BUILDINGS.shrine.after:
			return "Beat a boss in one of the dungeons first."
	if tab == 3:
		if not known.open:
			return "Something lies behind the rock in the north. Let Pokémon mine there until it cracks."
		if not CAVES.find(id).is_empty() and not CAVES.is_open(id, known.cleared):
			return "Beat the last wave of the %s first." % CAVES.ALL[CAVES.keys().find(id) - 1].name
	return ""


## {title, icon, words, rows: [[icon, what, how often or how much]]}. With no id it is about the book itself. `known` is
## what you have unlocked; without it everything is open.
static func page(tab: int, id := "", known := {}) -> Dictionary:
	if id == "":
		return _about(tab)
	var why := "" if known.is_empty() else locked(tab, id, known)
	if why != "":
		return {"title": name_of(tab, id), "icon": LISTS[tab][id][1], "words": "You haven't unlocked this yet.\n\nHint: %s" % why, "rows": [], "locked": true}
	var out := {"title": name_of(tab, id), "icon": "", "words": "", "rows": []}
	if tab == SETTINGS:
		out.icon = "keys"
		out.words = "Puts every button back where it was when you began." if id == "reset" else "This is on %s now. Press %s, or tap it, and then press the button you want. What was on that button comes here." % [KEYS.label(id), KEYS.label("act")]
		return out
	out.icon = LISTS[tab][id][1]
	out.merge([_gathering, _farming, _building, _dungeons][tab].call(id), true)
	return out


static func _about(tab: int) -> Dictionary:
	var more: String = ["Where to search, and how often you find something.", "What grows, what it needs, and who comes for it.", "What you can build, what it takes and what it does.", "How to fight, and who waits in the caves.", "Choose what each button does."][tab]
	return {"title": "The old book", "icon": "book", "words": "It lay by the fire when you woke up. Someone wrote down everything about Kindle Hollow: what you can find, grow and build, and what lives under the mountain.\n\nChoose a tab and then what you want to read about on the right page. %s and %s turn to another tab, %s closes the book." % [KEYS.label("prev_tab"), KEYS.label("next_tab"), KEYS.label("back")],
		"rows": [[["stone", "wheat", "design_fence", "coin", "keys"][tab], TABS[tab], ""]], "more": more}


static func _gathering(id: String) -> Dictionary:
	match id:
		"river":
			return {"rows": [["stone", _some("stones"), _percent(CAMP.SEARCH_CHANCE)], ["", "Nothing", _percent(1 - CAMP.SEARCH_CHANCE)], ["river_egg", "A River Egg", _percent(CAMP.EGG_CHANCE.river_egg)]],
				"words": "Stand by the water and search. That takes %d seconds, and starts again by itself. Each water Pokémon in your party saves a second." % CAMP.TIMES.river}
		"tree":
			return {"rows": [["stick", _some("sticks"), _percent(CAMP.TREE_FINDS[0][1])], ["log", "1 log", _percent(CAMP.TREE_FINDS[1][1])], ["", "Nothing", _percent(1 - CAMP.TREE_FINDS[0][1] - CAMP.TREE_FINDS[1][1])]],
				"words": "Stand by a tree at the edge of the forest. A search takes %d seconds and goes on until you walk away." % CAMP.TIMES.tree}
		"woods":
			var rows := []
			var left := 1.0
			for find: Array in CAMP.DEEP_FINDS:
				left -= find[1]
				rows.append([find[0], {"stick": _some("sticks"), "log": "1 log", "flower": "1 flower seed", "wheat_seed": "1 wheat seed"}[find[0]], _percent(find[1])])
			rows.sort_custom(func(a: Array, b: Array) -> bool: return float(a[2]) > float(b[2]))
			return {"rows": rows + [["", "Nothing", _percent(left)], ["bird_egg", "A Bird Egg", _percent(CAMP.EGG_CHANCE.bird_egg)], ["forest_egg", "A Forest Egg", _percent(CAMP.EGG_CHANCE.forest_egg)]],
				"words": "Far from the fire the woods hold more. %d seconds a search, a second less for each grass Pokémon in your party." % CAMP.TIMES.woods}
		"bush":
			return {"rows": [["oran", "Berries each time", str(CAMP.PICKED)], ["cheri", "Grows back after", "%d s" % CAMP.REGROW], ["lum", "Grows back at most", "%d times" % CAMP.BUSH_REGROWS], ["oran_seed", "A seed with them", _percent(CAMP.SEED_CHANCE)]],
				"words": "Three bushes stand east of the fire. The last berries of a bush always bring a seed, so you can go on in a berry plot."}
		"cut":
			return {"rows": [["log", "Logs from a tree", "%d to %d" % [CAMP.LOGS_FROM, CAMP.LOGS_TO]], ["stick", "Sticks for each log", str(CAMP.STICKS_PER_LOG)]],
				"words": "With a grass Pokémon in your party, %s cuts the tree beside you. Where you build nothing it grows again after a day." % KEYS.label("cut")}
		"mine":
			return {"rows": [["stone", _some("stones"), _percent(CAMP.SEARCH_CHANCE)], ["stone", "A try every", "%d s" % MINE.TIME]],
				"words": "Pansage, Pansear and Panpour mine at the rock face in the north. Their stones wait in the minecart. After %d finds the wall cracks." % MINE.CRACKS_AT}
		"nets":
			return {"rows": NETS.FINDS.map(func(f: Array) -> Array: return [f[0], "1 %s" % f[0] if f[2] == 1 else "1 to %d %ss" % [f[2], f[0]], _percent(f[1])]) + [["net", "Nets in the river", str(NETS.MOST)]],
				"words": "A net takes %s. It gathers something every minute, %d times, and is then worn out. Empty it now and then." % [cost(CAMP.RECIPES.net.cost), NETS.LASTS]}
		"birds":
			return {"rows": [["stick", "1 to %d sticks" % BIRDS.MOST_STICKS, _percent(BIRDS.FINDS[0][1])], ["oran_seed", "A seed of any kind", _percent(BIRDS.FINDS[1][1])], ["", "Nothing", _percent(1 - BIRDS.FINDS[0][1] - BIRDS.FINDS[1][1])]],
				"words": "Send %d birds from your party to the birdhouse. They fly to the forest and back, about a minute each time." % BIRDS.ROOM}
		"string":
			return {"rows": [["string", "From each bug", "%d to %d" % [LOOM.LEAST, LOOM.MOST]], ["string", "Every", _time(LOOM.TIME)], ["loom", "Room for bugs", str(LOOM.ROOM)]], "words": "Your bugs spin it at Bug's Loom. You need it for fishing nets and traps."}
		"honey":
			return {"rows": [["honey", "One honey takes", _time(HONEY.TIME)], ["flower", "Faster for each bed", _percent(HONEY.PER_FLOWER)], ["honey", "Room in the hive", str(HONEY.ROOM)], ["bigger_hive", "%d more, for coins" % HONEY.ROOM, str(HONEY.UPGRADE)]],
				"words": "Combee makes it at The Honey Pot. Put it in a food bowl, or trade it for treats: %s honey for the first, second and third heart." % _and(range(HONEY.MOST_HEARTS).map(func(i: int) -> String: return str(HONEY.price(i))))}
	return {"rows": [["river_egg", "At the river, and in nets", _percent(CAMP.EGG_CHANCE.river_egg)], ["bird_egg", "In the deep woods", _percent(CAMP.EGG_CHANCE.bird_egg)], ["forest_egg", "Another one there", _percent(CAMP.EGG_CHANCE.forest_egg)], ["mossy_egg", "From a boss", _percent(DUNGEON.BOSS_EGG)]],
		"words": "Hatch them in the nursery: %d hours, or %d, %d and %d with a fire Pokémon of the first, second and third stage. They go on while you sleep." % NURSERY.WARM}


static func _farming(id: String) -> Dictionary:
	match id:
		"bed":
			return {"rows": [["wheat", "Wheat from a harvest", str(FARM.BED_YIELD)], ["wheat_seed", "Grows in", _time(FARM.CYCLE * FARM.BED_CYCLES)], ["bed", "Without a farmhouse", str(FARM.FIRST)], ["house", "With a farmhouse", str(FARM.MOST.bed)], ["", "Eaten if nobody is near", _percent(FARM.EATEN_CHANCE)]],
				"words": "Make one from the Build menu and sow wheat. It needs water %d times: from a water Pokémon, or a channel close by." % FARM.BED_CYCLES}
		"hole":
			return {"rows": [["oran", "Berries from a harvest", str(FARM.TREE_YIELD)], ["lum_seed", "Grows in", _time(FARM.CYCLE * FARM.TREE_CYCLES)], ["cheri", "Fruits again", "%d times" % FARM.TREE_REGROWS], ["hole", "Without a farmhouse", str(FARM.FIRST)], ["house", "With a farmhouse", str(FARM.MOST.hole)]],
				"words": "Plant a berry seed. The last harvest gives one back. With %d seeds, %s keeps the plot for that berry: a grass Pokémon at the farmhouse then plants it again each time." % [FARM.KEEPS, KEYS.label("cut")]}
		"seeds":
			return {"rows": [["oran_seed", "With bush berries", _percent(CAMP.SEED_CHANCE)], ["wheat_seed", "Wheat, deep woods", _percent(CAMP.DEEP_FINDS[3][1])], ["flower", "Flowers, deep woods", _percent(CAMP.DEEP_FINDS[2][1])], ["birdhouse", "Any kind, from a bird", _percent(BIRDS.FINDS[1][1])], ["wheat_seed", "Two back from wheat", _percent(FARM.TWO_SEEDS)]],
				"words": "A wheat harvest always gives one seed back. Notes on the notice board often pay in seeds too."}
		"trap":
			return {"rows": [["trap", "Less often eaten", _percent(FARM.TRAP_GUARD)], ["wheat", "Breaks after saving", "%d crops" % FARM.TRAP_LASTS], ["string", "String", str(CAMP.RECIPES.trap.cost.string)], ["stone", "Stones", str(CAMP.RECIPES.trap.cost.stone)]],
				"words": "Make one at the bag or the crafting table. Stand beside a crop field and press %s. One for each field." % KEYS.label("cut")}
		"flower":
			return {"rows": [["flower", "Faster growth for each", _percent(FARM.FLOWER_GROWTH)], ["wheat", "Less often eaten", _percent(FARM.FLOWER_GUARD)], ["honey", "Combee comes", _percent(WILD.PER.bee)], ["flower", "Beds that count", str(FARM.FLOWERS)]], "words": "Plant flower seeds from your bag anywhere you like."}
		"workers":
			return {"rows": [["house", "Room for workers", str(FARM.WORKERS)], ["lum", "Grass Pokémon", "harvest"], ["oran", "Water Pokémon", "water"]], "words": "Send them at the farmhouse. The harvest goes into the crate. Each heart makes a Pokémon %s faster at work." % _percent(BOARD.FASTER)}
		"bowls":
			return {"rows": [["oran", "A visitor with 1 berry", _percent(LURE.SPAWN_CHANCE)], ["cheri", "For each one more", "+" + _percent(LURE.PER_BERRY)], ["bowl", "It looks every", _time(LURE.CHECK_EVERY)], ["stick", "It stays, for each stick", _percent(CAMP.TRUST_PER_STICK)], ["", "At most", _percent(CAMP.TRUST_PER_STICK * CAMP.MAX_STICKS)]],
				"words": "Oran Berries bring water Pokémon, Cheri fire, Lum grass, wheat birds and Forest Stew rare ones. Sticks on the campfire make them trust you."}
		"sweet":
			return {"rows": [["honey", "More visitors for each", CAMP.percent(CAMP.PER_HONEY)], ["bowl", "Honey in one bowl", "%d at most" % CAMP.MOST_HONEY], ["", "It reaches", "%s metres" % str(CAMP.HONEY_REACH / FARM.METRE)]],
				"words": "It draws wild Pokémon to what is close to the bowl: berry trees, crops, flower beds or the way into the mountain. Whoever comes licks up one honey."}
		"wild":
			return {"rows": [["lum", "Bugs, for each berry tree", CAMP.percent(WILD.PER.bug)], ["wheat", "Normal, for each crop field", CAMP.percent(WILD.PER.normal)], ["stone", "Rock, for each miner", CAMP.percent(WILD.PER.rock)], ["flower", "Combee, for each flower bed", CAMP.percent(WILD.PER.bee)]],
				"words": "Every %d seconds. Walk up to it and feed it berries or wheat: %s chance for each stick on the fire that it stays, %s at most. Forest Stew adds %s." % [WILD.EVERY, _percent(CAMP.TRUST_PER_STICK), _percent(CAMP.TRUST_PER_STICK * CAMP.MAX_STICKS), _percent(CAMP.STEW_TRUST)]}
		"stew":
			return {"rows": _cost_rows(CAMP.MEALS.stew.cost), "words": "Cooked at the pot. In a bowl it brings rare Pokémon. Given to a wild one with %s, it adds %s to the chance that it stays." % [KEYS.label("cut"), _percent(CAMP.STEW_TRUST)]}
	return {"title": "Forest Trail Mix", "rows": _cost_rows(CAMP.MEALS.ration.cost), "words": "Cooked at the pot, from every crop you grow. In a dungeon %s gives it to your Pokémon, which is then completely well again." % KEYS.label("next_tab")}


static func _building(id: String) -> Dictionary:
	match id:
		"home":
			var rows := []
			for one: Dictionary in HOME.STAGES:
				rows.append([one.cost.keys()[0], "%s: %s" % [one.name, cost(one.cost)], "%d h sleep" % one.sleep])
			return {"rows": rows, "words": "Sleep there to skip time. Only eggs go on meanwhile, nothing grows and nobody works. A crafting table and a chest come with it."}
		"house":
			return {"rows": _cost_rows(FARM.HOUSE_COST) + [["bed", "Crop fields", str(FARM.MOST.bed)], ["hole", "Berry plots", str(FARM.MOST.hole)]], "words": "Treecko or Chimchar has to help. Send Pokémon to work there, %d at most. With it you can have more fields and plots." % FARM.WORKERS}
		"birdhouse":
			return {"rows": _cost_rows(BIRDS.COST) + [["birdhouse", "Room for birds", str(BIRDS.ROOM)]], "words": "Treecko or Chimchar has to help. The birds you send there bring sticks and seeds."}
		"road":
			return {"rows": [["lay_wood", "Wood: 1 log for", "%.1f m" % (FARM.ROAD_COST.wood[1] / FARM.METRE)], ["lay_stone", "Stone: 1 stone for", "%.1f m" % (FARM.ROAD_COST.stone[1] / FARM.METRE)], ["", "Walking on grass", "x%s" % KINDLE.ON_GRASS], ["design_road", "On dirt, wood, stone", "x%s, %s, %s" % KINDLE.PACE.values()]],
				"words": "Draw them from the Build menu. Cut the trees in the way; then a fire Pokémon burns the path. Stand on a road to make it better."}
		"ditch":
			return {"rows": [["stick", "Sticks for a metre", str(FARM.DITCH_COST.stick)], ["log", "Logs for a metre", str(FARM.DITCH_COST.log)]], "words": "Draw it from the river. Fields and plots right beside it need no watering."}
		"fence":
			return {"rows": [["stick", "Sticks for a metre", str(FARM.FENCE_COST.stick)], ], "words": "Draw it like a road, in the tab Fences of the Build menu. Nobody walks through it, you neither: leave a gap for yourself."}
		"torch":
			return {"rows": _cost_rows(CAMP.RECIPES.torch.cost), "words": "Light in the dark, wherever you want it. Make it, and place it from your bag."}
		"board":
			return {"rows": _cost_rows(TOWN.BUILDINGS.board.cost) + [["board", "New notes at", "%02d:00" % BOARD.MORNING]], "words": "Two or three Pokémon ask for something every morning, one easy thing and one harder one at least. Every next heart asks for more, and pays more."}
		"station":
			return {"rows": _cost_rows(TOWN.WORKS.station.cost), "words": "Your pot, with a chest and a fire Pokémon that cooks what you ordered: %s seconds a meal instead of %s." % [TOWN.COOK_TIME, CAMP.TIMES.cook]}
		"dojo":
			return {"rows": _cost_rows(TOWN.BUILDINGS.dojo.cost) + DOJO.LEVELS.map(func(l: Dictionary) -> Array: return ["dojo", "%d at once%s" % [l.room, "" if l.price == 0 else ", for %d coins" % l.price], "0 to %d" % l.exp]),
				"words": "Who trains there gets experience every minute, also while you are in a dungeon. Riolu has to live with you."}
		"lab":
			return {"rows": _cost_rows(TOWN.BUILDINGS.lab.cost) + [["hp_up", "HP Up, for HP", "+5%"], ["protein", "Protein, for attack", "+5%"], ["iron", "Iron, for defense", "+5%"]],
				"words": "A stat with 0%% potential is %s of what it could be, with 100%% it is %s. Vitamins come from Rusty Chests. An electric Pokémon has to live with you." % [_percent(GROWTH.times(0)), _percent(GROWTH.times(GROWTH.POT_MOST))]}
		"ring":
			var rows := []
			for work: String in ["trim", "deck", "ring"]:
				rows += [[work, TOWN.WORKS[work].name, cost(TOWN.WORKS[work].cost)]]
			return {"rows": rows, "words": "A stick on the fire lasts %s. The circle round it can be wood and then stone, and you walk as fast on it as on such a road." % _time(CAMP.STICK_LASTS)}
	var one: Dictionary = TOWN.BUILDINGS[id]
	var words: String = one.text
	if one.has("with"):
		words += " " + ("It needs a %s Pokémon that lives with you." % one.with if one.with is String else "%s has to live with you." % LURE.NAMES[one.with])
	if one.has("after"):
		words += " Beat a boss in a dungeon first."
	return {"rows": _cost_rows(one.cost), "words": words}


static func _dungeons(id: String) -> Dictionary:
	match id:
		"fight":
			var rows := []
			for i in KEYS.ATTACKS.size():
				rows.append(["", "Attack %d" % (i + 1), KEYS.label(KEYS.ATTACKS[i])])
			return {"rows": rows + [["ration", "Forest Trail Mix", KEYS.label("next_tab")], ["", "Go home", KEYS.label("party")]], "words": "Your Pokémon only attacks when you press a button. An attack is ready again after a tenth of its power in seconds, and one more: 6 s for power 50."}
		"waves":
			return {"rows": [["mossy", "In the first wave", str(CAVES.TO_BEAT)], ["mossy", "More in each next one", str(CAVES.MORE)], ["mossy_chest", "A boss, all alone, in every", "%dth" % CAVES.EACH_BOSS], ["", "Strength in the last wave", "+" + _percent(DUNGEON.LAST_WAVE)], ["", "Second and third stage", "+%s, +%s" % [_percent(DUNGEON.BY_STAGE[2]), _percent(DUNGEON.BY_STAGE[3])]]],
				"words": "Beat everyone in a wave and the next one comes. After a boss you may go home. Beating the last wave opens the next dungeon. The town goes on without you."}
		"finds":
			return {"rows": [["coin", "First stage", "0 to %d" % DUNGEON.COINS[1][1]], ["coin", "Second stage", "0 to %d" % DUNGEON.COINS[2][1]], ["coin", "Third stage", "0 to %d" % DUNGEON.COINS[3][1]], ["mossy_egg", "An egg, from a boss", _percent(DUNGEON.BOSS_EGG)], ["mossy_egg", "An egg, from the others", "%.1f%%" % (DUNGEON.EGG * 100)], ["rare_candy", "A Rare Candy, in wave 10", _percent(DUNGEON.CANDY * 10)]],
				"words": "The first boss you beat in a dungeon always leaves an egg. Bosses also leave chests and Memory Stones. A Rare Candy gives one a level, in the nursery."}
		"chests":
			return {"rows": [["rusty_dna", "DNA of its dungeon", _percent(CHESTS.DNA)], ["protein", "Vitamins, in a Rusty Chest", _percent(CHESTS.VITAMINS)], ["protein", "So many at once", "1 to %d" % CHESTS.MOST_VITAMINS]] + CHESTS.COINS.keys().map(func(key: String) -> Array: return [key + "_chest", "Coins", "%d to %d" % CHESTS.COINS[key]]),
				"words": "Every boss leaves one. Open it from your bag."}
		"levels":
			return {"rows": [1, 2, 3, 4].map(func(s: int) -> Array: return ["up_exp", "Exp, %s" % ["first stage", "second stage", "third stage", "legendary"][s - 1], str(DUNGEON.EXP[s])]),
				"words": "Level n takes n x n x n exp. New attacks wait in Pokémon, Attacks, until you put them on a button. Later dungeons give more exp."}
	var cave: Dictionary = CAVES.find(id)
	return {"title": cave.name, "rows": [["", "Waves", str(cave.waves)], ["", "Level", "%d to %d" % cave.levels], ["", "Exp", "x%s" % str(cave.exp).trim_suffix(".0")], [id + "_egg", "%s Egg" % id.capitalize(), "from bosses"]],
		"words": "%s. Its bosses: %s." % [cave.who, _and(cave.bosses.values().map(func(b: Array) -> String: return CAVES.name_of(b[0])))]}


# --- Words ---

static func cost(what: Dictionary) -> String:
	return _and(what.keys().map(func(id: String) -> String: return "%d %s" % [what[id], CAMP.ITEMS[id].name.to_lower()]))


static func _cost_rows(what: Dictionary) -> Array:
	return what.keys().map(func(id: String) -> Array: return [id, CAMP.ITEMS[id].name, str(what[id])])


static func _and(all: Array) -> String:
	return all[0] if all.size() == 1 else "%s and %s" % [", ".join(all.slice(0, -1)), all[-1]]


static func _time(seconds: float) -> String:
	return "%d s" % seconds if seconds < 60 else "%s min" % str(snappedf(seconds / 60, 0.1)).trim_suffix(".0")


static func _some(what: String) -> String:
	return "1 to %d %s" % [CAMP.MOST, what]


static func _percent(k: float) -> String:
	return "%d%%" % roundi(k * 100)
