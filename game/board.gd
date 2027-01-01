extends RefCounted
## The notice board by the fire. Every morning two or three of your Pokémon ask for something on it. Each pays in seeds
## or experience, and likes you a little more: a heart, and with every heart it works a bit faster. No drawing.

const FORMS := preload("res://game/forms.gd")
const KINDLE := preload("res://game/kindle.gd")
const CAMP := preload("res://game/camp.gd")
const LURE := preload("res://game/lure.gd")
const SKILLS := preload("res://game/skills.gd")

const MORNING := 7.0 # when the new notes go up
const FEWEST := 2
const MOST := 3
const HEARTS := 5 # at most, for each Pokémon
const FASTER := 0.05 # at work, for each heart
## What they ask for, and how much of it: from, to.
const ASKS := {
	"oran": [4, 8], "cheri": [4, 8], "lum": [4, 8], "wheat": [4, 8], "stick": [8, 15], "stone": [5, 10], "log": [2, 4], "bread": [1, 1], "ration": [1, 1],
}
const MEALS := ["bread", "ration"]
## Where they may want a torch.
const PLACES := {
	"river": {"text": "by the river"}, "birdhouse": {"text": "by the birdhouse"}, "house": {"text": "by the farmhouse"}, "mountain": {"text": "by the mountain"},
}
const LIT := 90.0 # how near to that place a torch counts
const FAVOURITE := 0.5 # the chance that one asks for what its kind likes best
const SEEDS := ["oran_seed", "cheri_seed", "lum_seed", "wheat_seed", "flower"]
const SEED_PAY := 0.5 # the chance of seeds; otherwise it is experience
const SEEDS_PAID := 2
const EXP_PAID := {"harvest": 60, "mining": 40}
const MEAL_PAYS := 2 # times as much

var day := -1 # the morning these notes are from
var notes: Array[Dictionary] = [] # {dex, what, amount, place, pay, much, done}
var hearts := {} # Pokémon -> how many
var dice := RandomNumberGenerator.new()


func load_from(save: Dictionary) -> void:
	var b: Dictionary = save.board
	day = int(b.get("day", -1))
	notes = []
	for n: Dictionary in b.get("notes", []):
		if (ASKS.has(n.what) or PLACES.has(n.place)) and (n.pay in SEEDS or EXP_PAID.has(n.pay)):
			notes.append({"dex": int(n.dex), "what": n.what, "amount": int(n.amount), "place": n.place, "pay": n.pay, "much": int(n.much), "done": n.done})
	hearts = {}
	for dex: String in b.get("hearts", {}):
		hearts[int(dex)] = clampi(int(b.hearts[dex]), 0, HEARTS)


func store_in(save: Dictionary) -> void:
	var liked := {}
	for dex: int in hearts:
		liked[str(dex)] = hearts[dex]
	save.board = {"day": day, "notes": notes.duplicate(true), "hearts": liked}


## How fast one works, from its hearts and from what it had to eat.
static func pace(liked: Dictionary, dex: int, hurry: float) -> float:
	return hurry * (1 + FASTER * liked.get(dex, 0))


## The number of the last morning.
static func morning(hours: float) -> int:
	return floori((hours - MORNING) / 24)


func due(hours: float) -> bool:
	return morning(hours) != day


## Puts up new notes, in place of the old ones. `who` lives with you. `has` says what there is in the hollow:
## {wheat, pot, places, torches}. Returns whether anyone had something to ask.
func write(hours: float, who: Array, has: Dictionary) -> bool:
	if who.is_empty():
		return false
	day = morning(hours)
	notes = []
	var order := who.duplicate()
	for i in range(order.size() - 1, 0, -1):
		var k := dice.randi_range(0, i)
		var one: int = order[i]
		order[i] = order[k]
		order[k] = one
	var asked := []
	for i in dice.randi_range(FEWEST, MOST):
		var dex: int = order[i % order.size()] # with few of them, one asks twice
		var what := _wish(dex, has, asked)
		asked.append(what)
		notes.append(_note(dex, what, has))
	return true


func _wish(dex: int, has: Dictionary, asked: Array) -> String:
	var liked := _likes(dex).filter(func(id: String) -> bool: return id not in asked and (id != "wheat" or has.wheat))
	if not liked.is_empty() and dice.randf() < FAVOURITE:
		return liked[dice.randi_range(0, liked.size() - 1)]
	var any := ASKS.keys().filter(func(id: String) -> bool: return id not in asked and (id != "wheat" or has.wheat) and (id not in MEALS or has.pot and has.wheat))
	if "torch" not in asked and not _dark(has).is_empty():
		any.append("torch")
	return any[dice.randi_range(0, any.size() - 1)]


static func _likes(dex: int) -> Array:
	for one: Array in [["oran", LURE.WATER], ["cheri", LURE.FIRE], ["lum", LURE.GRASS]]:
		if dex in one[1]:
			return [one[0]]
	return ["wheat", "stick"] if dex in LURE.BIRDS else CAMP.BERRIES


## The places without a torch.
static func _dark(has: Dictionary) -> Array:
	return has.places.filter(func(id: String) -> bool: return not is_lit(id, has.torches))


static func where(place: String) -> Vector2:
	match place:
		"river":
			return Vector2(1290, 552)
		"mountain":
			return Vector2(KINDLE.MINE_X, 230)
		"house":
			return KINDLE.spot("house") + Vector2(0, 32)
	return KINDLE.spot(place)


static func is_lit(place: String, torches: Array) -> bool:
	return torches.any(func(at: Vector2) -> bool: return at.distance_to(where(place)) < LIT)


func _note(dex: int, what: String, has: Dictionary) -> Dictionary:
	var out := {"dex": dex, "what": what, "amount": 1, "place": "", "pay": "", "much": 0, "done": false}
	if what == "torch":
		var dark := _dark(has)
		out.place = dark[dice.randi_range(0, dark.size() - 1)]
	else:
		out.amount = dice.randi_range(ASKS[what][0], ASKS[what][1])
	if dice.randf() < SEED_PAY:
		out.pay = SEEDS[dice.randi_range(0, SEEDS.size() - 1)]
		out.much = SEEDS_PAID
	else:
		out.pay = "mining" if what == "stone" else "harvest"
		out.much = EXP_PAID[out.pay]
	if what in MEALS:
		out.much *= MEAL_PAYS
	return out


## A heart more for each of these.
func like_all(who: Array) -> void:
	for dex: int in who:
		hearts[dex] = mini(hearts.get(dex, 0) + 1, HEARTS)


func open_notes() -> int:
	return notes.filter(func(n: Dictionary) -> bool: return not n.done).size()


## What one asks for, in words.
static func words(n: Dictionary) -> String:
	if n.what == "torch":
		return "A torch %s, please." % PLACES[n.place].text
	return "%s, please." % counted(n.what, n.amount)


static func counted(id: String, amount: int) -> String:
	var thing: String = CAMP.ITEMS[id].name
	if amount == 1:
		thing = "Berry".join(thing.split("Berries")).trim_suffix("s")
	return "%d %s" % [amount, thing]


static func pay_words(n: Dictionary) -> String:
	return "%d %s exp" % [n.much, SKILLS.KINDS[n.pay].name.to_lower()] if EXP_PAID.has(n.pay) else counted(n.pay, n.much)


## Gives one what it asked for. Seeds go into your bag; experience is for main.gd to add. Returns [did it work, what to say].
func hand_in(i: int, camp: CAMP, torches: Array) -> Array:
	var n := notes[i]
	if n.done:
		return [false, "That one is done."]
	if n.what == "torch":
		if not is_lit(n.place, torches):
			return [false, "There is no torch %s yet." % PLACES[n.place].text]
	elif camp.count(n.what) < n.amount:
		return [false, "Not enough. You have %d." % camp.count(n.what)]
	else:
		camp.add(n.what, -n.amount)
	n.done = true
	if n.pay in SEEDS:
		camp.add(n.pay, n.much)
	hearts[n.dex] = mini(hearts.get(n.dex, 0) + 1, HEARTS)
	return [true, "You get %s.\n%s has %d of %d hearts." % [pay_words(n), FORMS.name_of(n.dex), hearts[n.dex], HEARTS]]