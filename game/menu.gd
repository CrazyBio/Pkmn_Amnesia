extends RefCounted
## The overlays on the bottom screen: what is in them, where it is and how the D-pad moves. Wherever you choose a Pokémon
## you can filter and sort (owner, 0.19.0). No drawing.

const FORMS := preload("res://game/forms.gd")
const BOOK := preload("res://game/book.gd")
const CAMP := preload("res://game/camp.gd")
const LURE := preload("res://game/lure.gd")
const FARM := preload("res://game/farm.gd")
const MINE := preload("res://game/mine.gd")
const DEX := preload("res://game/dex.gd")
const TOWN := preload("res://game/town.gd")
const LOOM := preload("res://game/loom.gd")
const FACTS := preload("res://game/facts.gd")
const MOVES := preload("res://game/moves.gd")
const CAVES := preload("res://game/caves.gd")

const GENERATIONS := [151, 251, 386, 493, 649] # the last number of each
const TYPES := ["normal", "fire", "water", "grass", "electric", "ice", "fighting", "poison", "ground", "flying", "psychic", "bug", "rock", "ghost", "dragon", "dark", "steel", "fairy"]
const SORTS := ["", "level", "dex", "hearts"] # "" is the order in which they came to you
const CHIPS := ["gen", "type", "sort"]

const PANEL := Rect2(22, 22, 368, 278)
const CROSS := Rect2(354, 28, 30, 30)
const USE := Rect2(294, 254, 84, 36)
const HABITATS := 4 # of them at once, each on a line of its own
const COLUMNS := 4
const ROWS := 2
const DEX_COLUMNS := 7 # the Pokédex has smaller pictures
const DEX_ROWS := 3

var open := "" # "", "bag", "craft", "party" (your Pokémon), "build" (what to make in the hollow), "skills", "house", "crate", "mine", "chest", "board", "pot", "station", "market", "nursery", "loom", "spinda", "shrine", "birdhouse", "honey" (Combee's shop), "dojo", "lab", "caves" (which dungeon), "team" (who goes into the dungeon), "keys" (attacks on buttons), "dex" or "book", which is on the top screen
var plot := -1 # the bed or tree hole you are choosing a seed for
var bowl := -1 # the bowl you are choosing food for
var tab := 0
var cursor := 0
var on_tabs := false
var first_row := 0
var note := ""
var who := 0 # the Pokémon you chose at Meowth's or Spinda's
var learns := "" # the attack you chose at Spinda's, or the button that changes places, or "new:" and an attack
var came_from := "" # where the attacks on buttons were opened: "party" or "market"
var chip := -1 # which filter the D-pad is on, or -1
var gen := 0 # 0 for all
var type := "" # "" for all
var sort := "" # one of SORTS; this one stays as long as you play


func show(what: String) -> void:
	open = what
	gen = 0
	type = ""
	plot = -1
	bowl = -1
	who = 0
	learns = ""
	_turn_to(0)


## On to the next choice in the same shop.
func go_on(dex: int, move := "") -> void:
	who = dex
	learns = move
	_turn_to(0)


## The attacks of one Pokémon and their buttons.
func show_keys(dex: int) -> void:
	came_from = open
	open = "keys"
	go_on(dex)


## B goes back one choice. Returns false when there is nothing to go back to.
func back() -> bool:
	if open == "keys":
		if learns != "":
			learns = ""
			note = ""
			return true
		open = came_from
		go_on(who if came_from == "market" else 0)
		return true
	if open == "team":
		show("caves")
		return true
	if open not in ["market", "spinda", "shrine", "lab"] or who == 0:
		return false
	go_on(who if learns != "" else 0)
	return true


## Whether you choose one of your Pokémon here.
func picks() -> bool:
	return open in ["party", "mine", "team", "loom", "birdhouse", "house"] or choosing_who() or (open == "station" and tab == 3) or (open == "nursery" and tab > 0) or open in ["honey", "dojo"] and tab == 0


## At Meowth's, Spinda's, the shrine and the lab you say first which Pokémon it is for.
func choosing_who() -> bool:
	return open in ["market", "spinda", "shrine", "lab"] and who == 0


static func generation(dex: int) -> int:
	for i in GENERATIONS.size():
		if dex <= GENERATIONS[i]:
			return i + 1
	return GENERATIONS.size() + 1


## The ones that pass the filters, in the order you chose. `levels` and `hearts` go by number.
func arrange(all: Array, levels: Dictionary, hearts: Dictionary) -> Array:
	var out := all.filter(func(dex: int) -> bool: return (gen == 0 or generation(FORMS.of(dex)) == gen) and (type == "" or type in FACTS.POKEMON[FORMS.of(dex)].types))
	var worth := func(dex: int) -> int: return levels.get(dex, 1) if sort == "level" else hearts.get(dex, 0) if sort == "hearts" else 0
	if sort != "":
		out.sort_custom(func(a: int, b: int) -> bool: return worth.call(a) > worth.call(b) if worth.call(a) != worth.call(b) else a < b)
	return out


## The next choice of one filter. Only what you have someone of comes up.
func turn_chip(which: int, owned: Array) -> void:
	match CHIPS[which]:
		"gen":
			var has := [0] + range(1, 6).filter(func(n: int) -> bool: return owned.any(func(dex: int) -> bool: return generation(FORMS.of(dex)) == n))
			gen = has[(has.find(gen) + 1) % has.size()]
		"type":
			var has := [""] + TYPES.filter(func(one: String) -> bool: return owned.any(func(dex: int) -> bool: return one in FACTS.POKEMON[FORMS.of(dex)].types))
			type = has[(has.find(type) + 1) % has.size()]
		"sort":
			sort = SORTS[(SORTS.find(sort) + 1) % SORTS.size()]
	cursor = 0
	first_row = 0
	note = ""


## Under the title, or beside it where there are tabs.
func chip_box(i: int) -> Rect2:
	return Rect2(32 + i * 117, 64, 114, 26) if tabs().is_empty() else Rect2(208 + i * 47, 31, 44, 26)


func close() -> void:
	open = ""


func tabs() -> Array:
	if plot >= 0 or bowl >= 0:
		return [] # only what can go in there
	match open:
		"party", "mine", "board", "pot", "market", "team", "loom", "birdhouse", "house", "spinda", "shrine", "caves", "craft", "lab":
			return []
		"keys":
			return ["Buttons", "New"]
		"honey":
			return ["Treats", "Hive"]
		"dojo":
			return ["Train", "Upgrade"]
		"nursery":
			return ["Eggs", "Beds", "Helpers", "Candy"]
		"station":
			return ["Cook", "Chest", "Bag", "Helper"]
		"build":
			return ["Build", "Roads", "Fences"]
		"dex":
			return ["Pokémon", "Habitats"]
		"book":
			return BOOK.TABS
		"skills":
			return ["Harvesting", "Mining"]
		"crate":
			return ["Crate", "Bag"]
		"chest":
			return ["Chest", "Bag"]
	return CAMP.TABS


## What the open tab holds: item ids, "make_" and an item id, projects, or Pokémon numbers.
func entries(camp: CAMP, party: Array, farm: FARM, chest := {}, mine: MINE = null, town: TOWN = null) -> Array:
	match open:
		"station":
			match tab:
				0:
					return CAMP.MEALS.keys().map(func(id: String) -> String: return "make_" + id) + ["order_less", "order_more", "order_stop" if town.cooking() else "order_start"]
				3:
					return town.cooks() + TOWN.eligible(party)
			var inside: Dictionary = town.pantry if tab == 1 else camp.bag
			return TOWN.PANTRY.filter(func(id: String) -> bool: return inside.get(id, 0) > 0)
		"dex":
			return DEX.all() if tab == 0 else DEX.HABITATS.keys()
		"party", "team":
			return party
		"caves":
			return CAVES.keys().map(func(key: String) -> String: return "cave_" + key)
		"pot":
			return CAMP.MEALS.keys().map(func(id: String) -> String: return "make_" + id)
		"craft":
			return CAMP.RECIPES.keys().map(func(id: String) -> String: return "make_" + id)
		"keys":
			return range(MOVES.SLOTS).map(func(i: int) -> String: return "key:%d" % i)
		"skills":
			return []
		"book":
			return BOOK.entries(tab)
		"mine":
			return mine.numbers() + MINE.eligible(party)
		"chest":
			var held: Dictionary = chest if tab == 0 else camp.bag
			return CAMP.ITEMS.keys().filter(func(id: String) -> bool: return held.get(id, 0) > 0)
		"house":
			return farm.hands.map(func(h: Dictionary) -> int: return h.dex) + FARM.eligible(party)
		"crate":
			var there: Dictionary = farm.crate if tab == 0 else camp.bag
			return (CAMP.BERRIES + CAMP.SEEDS + ["wheat", "wheat_seed"]).filter(func(id: String) -> bool: return there.get(id, 0) > 0)
	if bowl >= 0:
		return camp.fillings().filter(func(id: String) -> bool: return not camp.has_food(bowl) or camp.bowls[bowl].food == id)
	if plot >= 0:
		var things: Array = CAMP.SEEDS if farm.is_tree(plot) else ["wheat_seed"]
		return things.filter(func(id: String) -> bool: return camp.count(id) > 0)
	return CAMP.ITEMS.keys().filter(func(id: String) -> bool: return CAMP.ITEMS[id].tab == tabs()[tab] and camp.count(id) > 0)


func turn(by: int) -> void:
	if open == "keys":
		learns = ""
	if not tabs().is_empty():
		_turn_to(posmod(tab + by, tabs().size()))


func _turn_to(which: int) -> void:
	tab = which
	cursor = 0
	first_row = 0
	on_tabs = open == "book" # first the page about the book
	chip = -1
	note = ""


func move(way: Vector2, total: int) -> void:
	note = ""
	if chip >= 0:
		if way.x != 0:
			chip = posmod(chip + int(way.x), CHIPS.size())
		elif way.y > 0:
			chip = -1
			on_tabs = not tabs().is_empty()
		return
	if on_tabs:
		if way.y < 0 and picks():
			on_tabs = false
			chip = 0
			return
		if way.x != 0:
			turn(int(way.x))
			on_tabs = true
		elif way.y > 0:
			on_tabs = false
		return
	if way.y < 0 and cursor < columns():
		on_tabs = not tabs().is_empty()
		chip = 0 if picks() and not on_tabs else -1
		return
	if way.x != 0:
		cursor += int(way.x)
	elif way.y > 0 and cursor / columns() < (total - 1) / columns():
		cursor += columns()
	elif way.y < 0:
		cursor -= columns()
	keep_in(total)


func columns() -> int:
	return BOOK.columns(tab) if open == "book" else 1 if open == "dex" and tab == 1 else DEX_COLUMNS if open == "dex" else 2 if open == "keys" else COLUMNS


func rows() -> int:
	return BOOK.ROWS if open == "book" else HABITATS if open == "dex" and tab == 1 else DEX_ROWS if open == "dex" else ROWS


## After something is used up there may be fewer things than before.
func keep_in(total: int) -> void:
	cursor = clampi(cursor, 0, maxi(total - 1, 0))
	var row := cursor / columns()
	first_row = clampi(first_row, row - rows() + 1, row)


func tab_box(i: int) -> Rect2:
	if open == "dex": # beside the title
		return Rect2(122 + i * 78, 31, 74, 26)
	if tabs().size() > 4: # narrower, so that all fit
		return Rect2(32 + i * 70.4, 64, 67, 26)
	return Rect2(32 + i * 84, 64, 80, 26)


## `slot` counts from the first one on show.
static func cell_box(slot: int) -> Rect2:
	return Rect2(32 + slot % COLUMNS * 88, 96 + slot / COLUMNS * 76, 84, 72)


## The same for what is open: the notes on the board are bigger.
func box(slot: int) -> Rect2:
	if open == "dex" and tab == 1:
		return Rect2(32, 66 + slot * 46, 347, 43)
	if open == "dex":
		return Rect2(32 + slot % DEX_COLUMNS * 50, 66 + slot / DEX_COLUMNS * 62, 47, 59)
	if open == "keys":
		return Rect2(32 + slot % 2 * 176, 96 + slot / 2 * 76, 172, 72)
	return Rect2(36 + slot * 116, 70, 108, 174) if open == "board" else cell_box(slot)


## What is under a finger: "close", "use", "tab", "chip" or "cell" with its number, "page" on the bar at the side, or "".
func hit(at: Vector2, total: int) -> Array:
	if CROSS.grow(6).has_point(at) or not PANEL.has_point(at):
		return ["close", 0]
	if open == "book": # the rest of it is on the top screen
		return ["", 0]
	if USE.has_point(at) and open != "dex":
		return ["use", 0]
	if picks():
		for i in CHIPS.size():
			if chip_box(i).grow(2).has_point(at):
				return ["chip", i]
	for i in tabs().size():
		if tab_box(i).has_point(at):
			return ["tab", i]
	if at.x > 380 and at.y > 96 and at.y < 244 and total > columns() * rows():
		return ["page", -1 if at.y < 170 else 1]
	for slot in columns() * rows():
		var i := slot + first_row * columns()
		if i < total and box(slot).has_point(at):
			return ["cell", i]
	return ["", 0]
