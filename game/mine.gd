extends RefCounted
## The rock face at the top of the hollow. Ape Pokémon mine it for stones, each for itself, until it cracks and a cave
## opens behind it. No drawing.

const KINDLE := preload("res://game/kindle.gd")
const CAMP := preload("res://game/camp.gd")
const LURE := preload("res://game/lure.gd")

const MINERS := [190, 511, 513, 515, 390] # Aipom, Pansage, Pansear, Panpour and Chimchar
const TIME := 60.0
const CRACKS_AT := 100 # successful tries, of all of them together
const WIDE := 135.0 # how far from the middle you can still use the rock face
const MIDDLE := 27.0 # the crack, and later the cave
const PLACES := [-46.0, 46.0, -78.0, 78.0, -110.0]

var hands: Array[Dictionary] = [] # {dex, time}
var strikes := 0
var open := false
var faster := 0.0 # both from skills.gd
var double_chance := 0.0
var earned := [] # what there is experience for, see skills.gd
var dice := RandomNumberGenerator.new()


func load_from(save: Dictionary) -> void:
	hands = []
	for dex: float in save.mine.get("hands", []):
		hands.append({"dex": int(dex), "time": 0.0})
	strikes = int(save.mine.get("strikes", 0))
	open = save.mine.get("open", false)


func store_in(save: Dictionary) -> void:
	save.mine = {"hands": numbers(), "strikes": strikes, "open": open}


func numbers() -> Array:
	return hands.map(func(h: Dictionary) -> int: return h.dex)


func cracked() -> bool:
	return strikes >= CRACKS_AT and not open


## How broken the rock looks, 0 to 5: a quarter of the way each, then the crack, then the cave.
func look() -> int:
	return 5 if open else mini(strikes * 4 / CRACKS_AT, 4)


static func place(i: int) -> Vector2:
	var x: float = KINDLE.MINE_X + PLACES[i % PLACES.size()]
	return Vector2(x, KINDLE.cliff(x) + 15)


static func eligible(party: Array) -> Array:
	return party.filter(func(dex: int) -> bool: return dex in MINERS)


## Sends one from the party to the rock face, or back. `which` counts the ones that mine first.
func assign(which: int, party: Array) -> Array:
	if which < hands.size():
		party.append(hands[which].dex)
		var name: String = LURE.NAMES[hands[which].dex]
		hands.remove_at(which)
		return [true, name + " is back in your party."]
	var dex: int = eligible(party)[which - hands.size()]
	party.erase(dex)
	hands.append({"dex": dex, "time": 0.0})
	return [true, LURE.NAMES[dex] + " mines for you now."]


func time() -> float:
	return TIME * (1 - faster)


## One moment of mining. The stones go into your bag. Returns what to tell the player, if anything.
func step(delta: float, camp: CAMP) -> String:
	var words := ""
	for h in hands:
		h.time += delta
		if h.time < time():
			continue
		h.time = 0.0
		if dice.randf() >= CAMP.SEARCH_CHANCE:
			continue
		var amount := dice.randi_range(1, CAMP.MOST)
		if double_chance > 0 and dice.randf() < double_chance:
			amount *= 2
		camp.add("stone", amount)
		earned.append("stone")
		strikes += 1
		words = "%s mines %d stone%s." % [LURE.NAMES[h.dex], amount, "" if amount == 1 else "s"]
		if strikes == CRACKS_AT and not open:
			return "A loud crack rolls down from the mountain."
	return words


func actions(player: Vector2, roads: Array) -> Array:
	var x := player.x - KINDLE.MINE_X
	if "mine" not in roads or absf(x) > WIDE or player.y > KINDLE.cliff(player.x) + 62:
		return []
	if absf(x) < MIDDLE and cracked():
		return [{"id": "crack", "label": "Touch the crack"}]
	if absf(x) < MIDDLE and open:
		return [{"id": "cave", "label": "Look into the cave"}]
	return [{"id": "mine", "label": "Mine here"}]
