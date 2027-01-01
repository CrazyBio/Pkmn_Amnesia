extends RefCounted
## The Bag and Party overlays on the bottom screen: what is in them, where it is and how the D-pad moves. No drawing.

const BOOK := preload("res://game/book.gd")
const CAMP := preload("res://game/camp.gd")
const LURE := preload("res://game/lure.gd")
const FARM := preload("res://game/farm.gd")
const MINE := preload("res://game/mine.gd")
const DEX := preload("res://game/dex.gd")
const TOWN := preload("res://game/town.gd")

const PANEL := Rect2(22, 22, 368, 278)
const CROSS := Rect2(354, 28, 30, 30)
const USE := Rect2(294, 254, 84, 36)
const COLUMNS := 4
const ROWS := 2
const DEX_COLUMNS := 7 # the Pokédex has smaller pictures
const DEX_ROWS := 3

var open := "" # "", "bag", "party", "build" (what to make in the hollow), "skills", "house", "crate", "mine", "chest", "board", "pot", "station", "market", "nursery", "team" (who goes into the dungeon), "dex" or "book"
var plot := -1 # the bed or tree hole you are choosing a seed for
var bowl := -1 # the bowl you are choosing food for
var at_camp := false # opened at the bag by the fire, where you can craft
var tab := 0
var cursor := 0
var on_tabs := false
var first_row := 0
var note := ""


func show_bag(by_fire: bool, first_tab := 0) -> void:
	plot = -1
	bowl = -1
	open = "bag"
	at_camp = by_fire
	_turn_to(first_tab)


func show(what: String) -> void:
	open = what
	plot = -1
	bowl = -1
	_turn_to(0)


func close() -> void:
	open = ""


func tabs() -> Array:
	if plot >= 0 or bowl >= 0:
		return [] # only what can go in there
	match open:
		"party", "mine", "board", "pot", "dex", "market", "team":
			return []
		"nursery":
			return ["Eggs", "Beds", "Helpers"]
		"station":
			return ["Cook", "Chest", "Bag", "Helper"]

		"build":
			return ["Build", "Roads"]
		"book":
			return BOOK.PAGES.map(func(page: Dictionary) -> String: return page.tab)
		"skills":
			return ["Harvesting", "Mining"]
		"house":
			return ["Workers", "Build"]
		"crate":
			return ["Crate", "Bag"]
		"chest":
			return ["Chest", "Bag"]
	return ["Food", "Seeds", "Crafting", "Craft"] if at_camp else ["Food", "Seeds", "Crafting"]


## What the open tab holds: item ids, "make_" and an item id, projects, or Pokémon numbers.
func entries(camp: CAMP, party: Array, farm: FARM, chest := {}, mine: MINE = null, town: TOWN = null) -> Array:
	match open:
		"station":
			match tab:
				0:
					return CAMP.MEALS.keys().map(func(id: String) -> String: return "make_" + id) + ["cook_self", "order_less", "order_more", "order_stop" if town.cooking() else "order_start"]
				3:
					return town.cooks() + TOWN.eligible(party)
			var inside: Dictionary = town.pantry if tab == 1 else camp.bag
			return TOWN.PANTRY.filter(func(id: String) -> bool: return inside.get(id, 0) > 0)
		"dex":
			return DEX.all()
		"party", "team":
			return party
		"pot":
			return CAMP.MEALS.keys().map(func(id: String) -> String: return "make_" + id)
		"skills", "book":
			return []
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
	if tab == 3:
		return CAMP.RECIPES.keys().map(func(id: String) -> String: return "make_" + id)
	return CAMP.ITEMS.keys().filter(func(id: String) -> bool: return CAMP.ITEMS[id].tab == tabs()[tab] and camp.count(id) > 0)


func turn(by: int) -> void:
	if not tabs().is_empty():
		_turn_to(posmod(tab + by, tabs().size()))


func _turn_to(which: int) -> void:
	tab = which
	cursor = 0
	first_row = 0
	on_tabs = false
	note = ""


func move(way: Vector2, total: int) -> void:
	note = ""
	if on_tabs:
		if way.x != 0:
			turn(int(way.x))
			on_tabs = true
		elif way.y > 0:
			on_tabs = false
		return
	if way.y < 0 and cursor < columns():
		on_tabs = not tabs().is_empty()
		return
	if way.x != 0:
		cursor += int(way.x)
	elif way.y > 0 and cursor / columns() < (total - 1) / columns():
		cursor += columns()
	elif way.y < 0:
		cursor -= columns()
	keep_in(total)


func columns() -> int:
	return DEX_COLUMNS if open == "dex" else COLUMNS


func rows() -> int:
	return DEX_ROWS if open == "dex" else ROWS


## After something is used up there may be fewer things than before.
func keep_in(total: int) -> void:
	cursor = clampi(cursor, 0, maxi(total - 1, 0))
	var row := cursor / columns()
	first_row = clampi(first_row, row - rows() + 1, row)


func tab_box(i: int) -> Rect2:
	return Rect2(32 + i * 84, 64, 80, 26)


## `slot` counts from the first one on show.
static func cell_box(slot: int) -> Rect2:
	return Rect2(32 + slot % COLUMNS * 88, 96 + slot / COLUMNS * 76, 84, 72)


## The same for what is open: the notes on the board are bigger.
func box(slot: int) -> Rect2:
	if open == "dex":
		return Rect2(32 + slot % DEX_COLUMNS * 50, 66 + slot / DEX_COLUMNS * 62, 47, 59)
	return Rect2(36 + slot * 116, 70, 108, 174) if open == "board" else cell_box(slot)


## What is under a finger: "close", "use", "tab" or "cell" with its number, or "".
func hit(at: Vector2, total: int) -> Array:
	if CROSS.grow(6).has_point(at) or not PANEL.has_point(at):
		return ["close", 0]
	if USE.has_point(at) and open != "dex":
		return ["use", 0]
	for i in tabs().size():
		if tab_box(i).has_point(at):
			return ["tab", i]
	for slot in columns() * rows():
		var i := slot + first_row * columns()
		if i < total and box(slot).has_point(at):
			return ["cell", i]
	return ["", 0]
