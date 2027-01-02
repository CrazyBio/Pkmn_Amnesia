extends RefCounted
## The Pokédex you find in the mountain: every Pokémon of generation 1 to 5 that can live with you, and for the ones you
## don't have yet a hint how to get them. The hints come from the same lists as the rules, so they are never wrong. No
## drawing.

const FORMS := preload("res://game/forms.gd")
const LURE := preload("res://game/lure.gd")
const WILD := preload("res://game/wild.gd")
const FRIEND := preload("res://game/friend.gd")
const NURSERY := preload("res://game/nursery.gd")
const CAVES := preload("res://game/caves.gd")

const HINTS := {
	"eevee": "It waits at the edge of the firelight. Put berries down near the fire and keep still.",
	"oran": "A water Pokémon. It comes to a bowl with Oran Berries.",
	"cheri": "A fire Pokémon. It comes to a bowl with Cheri Berries.",
	"lum": "A grass Pokémon. It comes to a bowl with Lum Berries.",
	"wheat": "A bird. It comes to a bowl with wheat.",
	"stew": "A rare one. Only Forest Stew in a bowl brings it here.",
	"bug": "A bug. It visits berry trees that grow on your farm. Walk up to it and feed it.",
	"normal": "It walks between growing crops. Plant wheat, walk up to it and feed it.",
	"rock": "It lives in the mountain and wanders through the hollow now and then. Feed it.",
	"bee": "It hums round flower beds. Each one gives 1% more chance, up to ten.",
	"forest_egg": "It hatches from a Forest Egg. Search deep in the woods to find one.",
	"bird_egg": "It hatches from a Bird Egg. Search deep in the woods to find one.",
	"river_egg": "It hatches from a River Egg. Search by the river to find one.",
}

## Where wild ones come by themselves, and then what you can put in a bowl (owner, 0.22.0: a tab for the habitats).
const HABITATS := {
	"bug": ["Berry trees", "lum"], "normal": ["Crop fields", "wheat"], "bee": ["Flower beds", "flower"], "rock": ["The mountain", "stone"],
	"oran": ["Oran Berries", "oran"], "cheri": ["Cheri Berries", "cheri"], "lum": ["Lum Berries", "lum"], "wheat": ["Wheat", "wheat"], "stew": ["Forest Stew", "stew"],
}
const FITS := {"bug": "for each berry tree", "normal": "for each field with crops", "bee": "for each flower bed, ten at most", "rock": "for each miner, once the cave is open"}

static var _all: Array = []
static var _family := {} # those that something evolves into: see family() in forms.gd


## Every number, in order, with what they can become.
static func all() -> Array:
	if _all.is_empty():
		_family = FORMS.family()
		_all = LURE.NAMES.keys().filter(func(dex: int) -> bool: return dex <= LURE.LAST) + _family.keys()
		_all.sort()
	return _all


static func who_comes(habitat: String) -> Array:
	return WILD.KINDS[habitat] if WILD.KINDS.has(habitat) else LURE.COMERS[habitat]


## The chance that someone comes, each time the clock goes round: [what the list shows, what it is right now, what it
## says below]. `wilds` are the four of main.gd.
static func chances(habitat: String, wilds: Array, farm: RefCounted, camp: RefCounted, miners: int, owned: Array) -> Array:
	var left := who_comes(habitat).filter(func(dex: int) -> bool: return dex not in owned).size()
	if not WILD.KINDS.has(habitat):
		var best := LURE.spawn_chance(5)
		return ["%s to %s" % [_percent(LURE.SPAWN_CHANCE), _percent(best)], best, "In a bowl, one to five of them. It counts every %d seconds. %s" % [LURE.CHECK_EVERY, _each(best, left, "With five: ")]]
	var wild: WILD = wilds.filter(func(one: WILD) -> bool: return one.kind == habitat)[0]
	var now: float = wild.chance(farm, camp, miners)
	var sweet: float = camp.lured(wild.places(farm, miners)) if now > 0 else 0.0
	return [_percent(now), now, "Every %d seconds: %s %s.%s %s" % [WILD.EVERY, _percent(WILD.PER[habitat]), FITS[habitat], " Honey adds %s." % _percent(sweet) if sweet > 0 else "", _each(now, left, "Now ") if now > 0 else "Nobody comes now."]]


static func _each(chance: float, left: int, before: String) -> String:
	return "You have everyone." if left == 0 else "%s%s for each of the %d you still miss." % [before, _percent(chance / left), left] if left > 1 else "%s%s for the one you still miss." % [before, _percent(chance)]


static func _percent(k: float) -> String:
	return ("%.1f" % (k * 100)).trim_suffix(".0") + "%"


## How one comes to you, a key of HINTS.
static func way(dex: int) -> String:
	if dex == FRIEND.EEVEE:
		return "eevee"
	for food: String in LURE.COMERS:
		if dex in LURE.COMERS[food]:
			return food
	for kind: String in WILD.KINDS:
		if dex in WILD.KINDS[kind]:
			return kind
	for egg: String in NURSERY.EGGS:
		if dex in NURSERY.EGGS[egg].brings:
			return egg
	return ""


static func hint(dex: int) -> String:
	if all().has(dex) and _family.has(dex):
		return "%s can evolve into it at the shrine." % FORMS.called(_family[dex][0])
	var how := way(dex)
	for cave: Dictionary in CAVES.ALL:
		if how == cave.key + "_egg":
			return "It hatches from a %s Egg. Those come from the %s, mostly from its bosses." % [cave.key.capitalize(), cave.name]
	return HINTS.get(how, "")


## Who of yours is, or has been, this one: the number it came with, or 0.
static func whose(dex: int, owned: Array) -> int:
	for one: int in owned:
		if dex in FORMS.line(one, FORMS.of(one)):
			return one
	return 0


static func how_many(owned: Array) -> int:
	var seen := FORMS.seen(owned)
	return all().filter(func(dex: int) -> bool: return dex in seen).size()
