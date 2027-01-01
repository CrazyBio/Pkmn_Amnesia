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
	"river_egg": "It hatches from a River Egg. Search by the river to find one.",
}

static var _all: Array = []
static var _family := {} # those that something evolves into: see family() in forms.gd


## Every number, in order, with what they can become.
static func all() -> Array:
	if _all.is_empty():
		_family = FORMS.family()
		_all = LURE.NAMES.keys().filter(func(dex: int) -> bool: return dex <= LURE.LAST) + _family.keys()
		_all.sort()
	return _all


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
