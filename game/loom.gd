extends RefCounted
## Bug's Loom: a little ranch where your bug Pokémon live and spin. Each of them drops some string every five minutes, which
## goes into a basket until you take it. No drawing.

const FORMS := preload("res://game/forms.gd")
const CAMP := preload("res://game/camp.gd")
const LURE := preload("res://game/lure.gd")
const FACTS := preload("res://game/facts.gd")
const BOARD := preload("res://game/board.gd")
const KINDLE := preload("res://game/kindle.gd")

const TIME := 300.0 # owner, 0.22.0; before that a minute, with four bugs
const LEAST := 1
const MOST := 5 # string from one of them, each time
const ROOM := 2 # bugs (owner, 0.22.0)
const REACH := 62.0

var hands: Array[Dictionary] = [] # {dex, time}
var string := 0 # in the basket
var hearts := {} # from board.gd: these work faster
var earned := {} # what there is experience for, and how many of it: see skills.gd
var dice := RandomNumberGenerator.new()


static func is_bug(dex: int) -> bool:
	return FACTS.POKEMON.has(dex) and "bug" in FACTS.POKEMON[dex].types


func load_from(save: Dictionary) -> void:
	hands = []
	for dex: float in save.loom.get("hands", []):
		if hands.size() < ROOM:
			hands.append({"dex": int(dex), "time": 0.0})
		elif int(dex) not in save.friends: # there was room for more until 0.22
			save.friends.append(int(dex))
	string = maxi(int(save.loom.get("string", 0)), 0)


func store_in(save: Dictionary) -> void:
	save.loom = {"hands": numbers(), "string": string}


func numbers() -> Array:
	return hands.map(func(h: Dictionary) -> int: return h.dex)


static func eligible(party: Array) -> Array:
	return party.filter(is_bug)


## Sends a bug from the party to the loom, or back. `which` counts the ones that spin first.
func assign(which: int, party: Array) -> Array:
	if which < hands.size():
		party.append(hands[which].dex)
		var name: String = FORMS.name_of(hands[which].dex)
		hands.remove_at(which)
		return [true, name + " is back in your party."]
	if hands.size() >= ROOM:
		return [false, "There is room for %d bugs at the loom." % ROOM]
	var dex: int = eligible(party)[which - hands.size()]
	party.erase(dex)
	hands.append({"dex": dex, "time": 0.0})
	return [true, FORMS.name_of(dex) + " spins string for you now."]


## One moment of spinning. Returns how much string fell into the basket.
func step(delta: float) -> int:
	var fell := 0
	for h in hands:
		h.time += delta * BOARD.pace(hearts, h.dex)
		if h.time >= TIME:
			h.time -= TIME
			fell += dice.randi_range(LEAST, MOST)
	string += fell
	if fell > 0:
		earned.item = earned.get("item", 0) + fell
	return fell


## Empties the basket into your bag.
func take(camp: CAMP) -> String:
	var many := string
	camp.add("string", many)
	string = 0
	return "%d string. You have %d." % [many, camp.count("string")]


## How full the basket looks, 0 to 3.
func heap() -> int:
	return 0 if string == 0 else 1 if string < 10 else 2 if string < 40 else 3


func actions(player: Vector2, built: bool) -> Array:
	if string > 0 and built and player.distance_to(KINDLE.spot("loom")) < REACH:
		return [{"id": "string", "label": "Take %d string" % string}]
	return []
