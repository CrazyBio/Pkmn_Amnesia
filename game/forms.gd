extends RefCounted
## What your Pokémon have evolved into, and what the next step takes (owner, 0.20.0: only outside dungeons, at a shrine,
## with a stone from a dungeon). Everywhere in the game a Pokémon keeps the number it came with, so its job, its hearts and
## its upgrades stay as they are. Only its form changes: how it looks, its name, its types, stats and attacks. No drawing.

const LURE := preload("res://game/lure.gd")
const EVOLUTIONS := preload("res://game/evolutions.gd")

const STONE := "memory_stone"
const COST := [1, 2] # stones for the first step and for the second
const LEVELS := [20, 36] # where the games ask for something else than a level
const AT_HOME := [133, 52, 327, 440, 415] # these mostly stay at home, so for them hearts count as well as levels
const HEARTS := [3, 5]

static var now := {} # the number it came with -> its form, for who evolved. growth.gd saves it


static func of(dex: int) -> int:
	return now.get(dex, dex)


static func called(number: int) -> String:
	return LURE.NAMES.get(number, EVOLUTIONS.NAMES.get(number, "No. %d" % number))


static func name_of(dex: int) -> String:
	return called(of(dex))


## What it can become now.
static func next(dex: int) -> Array:
	return EVOLUTIONS.INTO.get(of(dex), []).map(func(one: Array) -> int: return one[0])


## From the one it came as to a form, or [] if that is not in its family.
static func line(dex: int, form: int) -> Array:
	if dex == form:
		return [dex]
	for one: Array in EVOLUTIONS.INTO.get(dex, []):
		var rest := line(one[0], form)
		if not rest.is_empty():
			return [dex] + rest
	return []


## 0 for the first step, 1 for the second.
static func step_of(dex: int) -> int:
	return clampi(line(dex, of(dex)).size() - 1, 0, 1)


static func cost(dex: int) -> int:
	return COST[step_of(dex)]


static func level_for(dex: int, to: int) -> int:
	for one: Array in EVOLUTIONS.INTO.get(of(dex), []):
		if one[0] == to and one[1] > 0:
			return one[1]
	return LEVELS[step_of(dex)]


static func by_hearts(dex: int) -> bool:
	return dex in AT_HOME


## Whether it has grown enough.
static func ready(dex: int, to: int, level: int, hearts: int) -> bool:
	return level >= level_for(dex, to) or by_hearts(dex) and hearts >= HEARTS[step_of(dex)]


## "level 16 and 1 Memory Stone"
static func asks(dex: int, to: int) -> String:
	var much := cost(dex)
	return "%s and %d Memory Stone%s" % ["%d hearts or level %d," % [HEARTS[step_of(dex)], level_for(dex, to)] if by_hearts(dex) else "level %d" % level_for(dex, to), much, "" if much == 1 else "s"]


## Who evolves from whom: {form: [from, the one it came as]}.
static func family() -> Dictionary:
	var out := {}
	var todo := LURE.NAMES.keys().map(func(dex: int) -> Array: return [dex, dex])
	while not todo.is_empty():
		var one: Array = todo.pop_front()
		for to: Array in EVOLUTIONS.INTO.get(one[0], []):
			if not out.has(to[0]) and not LURE.NAMES.has(to[0]):
				out[to[0]] = [one[0], one[1]]
				todo.append([to[0], one[1]])
	return out


## Every number that one of these is or has been.
static func seen(owned: Array) -> Array:
	var out := []
	for dex: int in owned:
		out.append_array(line(dex, of(dex)))
	return out
