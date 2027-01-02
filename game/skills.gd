extends RefCounted
## What you get better at, each from level 1 to 100: harvesting and mining. No drawing.

const MOST := 100
const DOUBLE_PER_TEN := 0.05 # at level 10, 20 and so on: more chance of a double harvest
const FASTER := 0.01 # at every other level: it takes this much less time
## The experience for a level is `factor` times the level to the power `power`.
const KINDS := {
	"harvest": {"name": "Harvesting", "factor": 1.5, "power": 2.5, "exp": {"harvest": 10, "seed": 25, "item": 5}}, # for each berry or wheat, each seed, and each stick, log, string or thing in a net (owner, 0.22.0: for each item)
	"mining": {"name": "Mining", "factor": 1.0, "power": 2.0, "exp": {"stone": 10}},
}

var kind := "harvest"
var level := 1
var points := 0 # since the last level


static func make(what: String) -> RefCounted:
	var out: RefCounted = load("res://game/skills.gd").new()
	out.kind = what
	return out


## What it takes to get to a level from the one before.
func needed(target: int) -> int:
	return roundi(KINDS[kind].factor * pow(target, KINDS[kind].power))


static func double_at(lvl: int) -> float:
	return lvl / 10 * DOUBLE_PER_TEN


static func faster_at(lvl: int) -> float:
	return (lvl - 1 - lvl / 10) * FASTER


func double_chance() -> float:
	return double_at(level)


func faster() -> float:
	return faster_at(level)


## Experience for so many of something. Returns whether you went up a level. Things that belong to another skill count for
## nothing here.
func earn(what: String, many := 1) -> bool:
	if level >= MOST or not KINDS[kind].exp.has(what):
		return false
	return gain(KINDS[kind].exp[what] * many)


## Adds experience. Returns whether you went up a level.
func gain(amount: int) -> bool:
	if level >= MOST:
		return false
	var was := level
	points += amount
	while level < MOST and points >= needed(level + 1):
		level += 1
		points -= needed(level)
	if level == MOST:
		points = 0
	return level > was


## How far you are on the way to the next level, 0 to 1.
func progress() -> float:
	return 1.0 if level >= MOST else float(points) / needed(level + 1)


func load_from(save: Dictionary) -> void:
	var mine: Dictionary = save.skills.get(kind, {})
	level = clampi(int(mine.get("level", 1)), 1, MOST)
	points = maxi(int(mine.get("points", 0)), 0)


func store_in(save: Dictionary) -> void:
	save.skills[kind] = {"level": level, "points": points}
