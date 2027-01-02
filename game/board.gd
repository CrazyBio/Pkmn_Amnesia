extends RefCounted
## The notice board by the fire. Every morning two or three of your Pokémon ask for something on it. Each pays in seeds
## or experience, and likes you a little more: a heart, and with every heart it works a bit faster. Every heart asks more
## of you than the one before, and every day brings something easy and something harder (owner, 0.22.0). No drawing.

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
## What they ask for, and how much of it: from, to. The first list is for the first heart, and so on.
const ASKS := [
	{"oran": [4, 8], "cheri": [4, 8], "lum": [4, 8], "wheat": [4, 8], "stick": [8, 15], "stone": [5, 10], "log": [2, 4], "ration": [1, 1]},
	{"oran": [10, 16], "cheri": [10, 16], "lum": [10, 16], "wheat": [10, 16], "stick": [25, 40], "stone": [15, 25], "log": [6, 10], "plank": [6, 10], "ration": [2, 2], "stew": [1, 1]},
	{"oran": [18, 26], "cheri": [18, 26], "lum": [18, 26], "wheat": [18, 26], "stick": [50, 70], "stone": [30, 45], "log": [12, 18], "plank": [14, 20], "ration": [3, 3], "stew": [1, 2], "string": [5, 10], "honey": [3, 5]},
	{"oran": [30, 40], "cheri": [30, 40], "lum": [30, 40], "wheat": [30, 40], "stick": [90, 120], "stone": [60, 80], "log": [22, 30], "plank": [26, 36], "ration": [4, 5], "stew": [2, 3], "string": [14, 22], "honey": [7, 10]},
	{"oran": [45, 60], "cheri": [45, 60], "lum": [45, 60], "wheat": [45, 60], "stick": [150, 200], "stone": [100, 140], "log": [36, 50], "plank": [44, 60], "ration": [6, 8], "stew": [4, 5], "string": [26, 36], "honey": [12, 16]},
]
const HARD := ["Easy", "Fair", "Tough", "Hard", "Very hard"]
const MEALS := ["ration", "stew"]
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
const MEAL_PAYS := 2 # times as much. A harder note pays as many times more as its number

var day := -1 # the morning these notes are from
var notes: Array[Dictionary] = [] # {dex, what, amount, place, pay, much, done, hard: 1 to 5}
var hearts := {} # Pokémon -> how many
var dice := RandomNumberGenerator.new()


func load_from(save: Dictionary) -> void:
	var b: Dictionary = save.board
	day = int(b.get("day", -1))
	notes = []
	for n: Dictionary in b.get("notes", []):
		if (ASKS[-1].has(n.what) or PLACES.has(n.place)) and (n.pay in SEEDS or EXP_PAID.has(n.pay)):
			notes.append({"dex": int(n.dex), "what": n.what, "amount": int(n.amount), "place": n.place, "pay": n.pay, "much": int(n.much), "done": n.done, "hard": clampi(int(n.get("hard", 1)), 1, HEARTS)})
	hearts = {}
	for dex: String in b.get("hearts", {}):
		hearts[int(dex)] = clampi(int(b.hearts[dex]), 0, HEARTS)


func store_in(save: Dictionary) -> void:
	var liked := {}
	for dex: int in hearts:
		liked[str(dex)] = hearts[dex]
	save.board = {"day": day, "notes": notes.duplicate(true), "hearts": liked}


## How fast one works, from its hearts.
static func pace(liked: Dictionary, dex: int) -> float:
	return 1 + FASTER * liked.get(dex, 0)


## The number of the last morning.
static func morning(hours: float) -> int:
	return floori((hours - MORNING) / 24)


func due(hours: float) -> bool:
	return morning(hours) != day


## Puts up new notes, in place of the old ones. `who` lives with you. `has` says what there is in the hollow:
## {wheat, pot, loom, honey, places, torches}. Returns whether anyone had something to ask.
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
	# The first is an easy one, from someone who hardly knows you if there is anyone. The second is a harder one.
	var turns := [_first_of(order, func(dex: int) -> bool: return next_heart(dex) == 1)]
	turns.append(_first_of(order.filter(func(dex: int) -> bool: return dex != turns[0]) + [turns[0]], func(dex: int) -> bool: return next_heart(dex) > 1))
	turns.append_array(order.filter(func(dex: int) -> bool: return dex not in turns))
	for i in dice.randi_range(FEWEST, MOST):
		var dex: int = turns[i % turns.size()] # with few of them, one asks twice
		var hard := 1 if i == 0 else maxi(next_heart(dex), 2) if i == 1 else next_heart(dex)
		var what := _wish(dex, has, asked, hard)
		asked.append(what)
		notes.append(_note(dex, what, has, hard))
	return true


static func _first_of(list: Array, fits: Callable) -> int:
	var found := list.filter(fits)
	return list[0] if found.is_empty() else found[0]


## Which heart a note of this one is for, 1 to 5: that is how hard it is.
func next_heart(dex: int) -> int:
	return mini(hearts.get(dex, 0) + 1, HEARTS)


## Whether you could have this by now.
static func _possible(id: String, has: Dictionary) -> bool:
	match id:
		"wheat":
			return has.wheat
		"ration":
			return has.pot and has.wheat
		"stew":
			return has.pot
		"string", "honey":
			return has.get("loom" if id == "string" else id, false)
	return true


func _wish(dex: int, has: Dictionary, asked: Array, hard: int) -> String:
	var table: Dictionary = ASKS[hard - 1]
	var liked := _likes(dex).filter(func(id: String) -> bool: return id not in asked and _possible(id, has))
	if not liked.is_empty() and dice.randf() < FAVOURITE:
		return liked[dice.randi_range(0, liked.size() - 1)]
	var any := table.keys().filter(func(id: String) -> bool: return id not in asked and _possible(id, has))
	if hard == 1 and "torch" not in asked and not _dark(has).is_empty():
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


func _note(dex: int, what: String, has: Dictionary, hard: int) -> Dictionary:
	var out := {"dex": dex, "what": what, "amount": 1, "place": "", "pay": "", "much": 0, "done": false, "hard": hard}
	if what == "torch":
		var dark := _dark(has)
		out.place = dark[dice.randi_range(0, dark.size() - 1)]
	else:
		var some: Array = ASKS[hard - 1][what]
		out.amount = dice.randi_range(some[0], some[1])
	if dice.randf() < SEED_PAY:
		out.pay = SEEDS[dice.randi_range(0, SEEDS.size() - 1)]
		out.much = SEEDS_PAID
	else:
		out.pay = "mining" if what == "stone" else "harvest"
		out.much = EXP_PAID[out.pay]
	if what in MEALS:
		out.much *= MEAL_PAYS
	out.much *= hard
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