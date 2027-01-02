extends RefCounted
## The level of each of your Pokémon, and how well it feels. Everyone starts at level 1; fighting in dungeons gives
## experience. What it loses there it gets back slowly at home, and quickly in the nursery. No drawing.

const FORMS := preload("res://game/forms.gd")
const SKY := preload("res://game/sky.gd")
const MOVES := preload("res://game/moves.gd")

const MOST := 100
const SLOW := 24 * SKY.HOUR # seconds from nothing to completely well, at home
const LEAST := 0.2 # it has to feel at least this well to go into a dungeon

## Potential, as in the owner's PokeWalkGotchi: for HP, attack and defense each 0 to 100%, kept in tenths of a percent.
## Nothing makes a stat 85% of what the games say, 60% makes it just that, and 100% makes it 110%. Only vitamins in the
## lab raise it (owner, 0.23.0).
const POTENTIAL := ["HP", "Attack", "Defense"]
const POT_MOST := 1000
const POT_BASE := 0.85
const POT_ADDS := 0.25
const POT_VITAMIN := 50 # as a tonic there
const POT_FIRST := {133: 250} # your first Pokémon begins with a quarter, as the starters do there

var all := {} # Pokémon -> {level, points (since the last level), hp (0 to 1), pot (see above), fresh (attacks it learned and
# doesn't use yet), moves (what it uses, once it has grown or you chose), keys}. What it evolved into is in forms.gd


func load_from(save: Dictionary) -> void:
	all = {}
	FORMS.now = {}
	for dex: String in save.growth:
		var g: Dictionary = save.growth[dex]
		var form := int(g.get("form", 0))
		if form > 0 and FORMS.line(int(dex), form).size() > 1:
			FORMS.now[int(dex)] = form
		var one := _new(int(dex))
		one.merge({"level": clampi(int(g.get("level", 1)), 1, MOST), "points": maxi(int(g.get("points", 0)), 0), "hp": clampf(float(g.get("hp", 1)), 0, 1)}, true)
		all[int(dex)] = one
		if g.get("pot") is Array and g.pot.size() == POTENTIAL.size():
			one.pot = g.pot.map(func(p: Variant) -> int: return clampi(int(p), 0, POT_MOST))
		var chosen := MOVES.sound(int(dex), one.level, g.get("moves"))
		if not chosen.is_empty():
			one.moves = chosen
		MOVES.settle(int(dex), one)
		if g.get("fresh") is Array:
			one.fresh = MOVES.has_learned(int(dex), one.level).filter(func(move: String) -> bool: return move in g.fresh and move not in one.moves)
		elif g.has("moves_at"): # before 0.23.0: what it grew into since you were at Spinda's
			MOVES.note_new(int(dex), one, MOVES.has_learned(int(dex), int(g.moves_at)))
		if g.get("keys") is Array: # which button has which attack
			all[int(dex)].keys = g.keys.map(func(move: Variant) -> String: return str(move)).slice(0, MOVES.SLOTS)


func store_in(save: Dictionary) -> void:
	save.growth = {}
	for dex: int in all:
		save.growth[str(dex)] = {"level": all[dex].level, "points": all[dex].points, "hp": snappedf(all[dex].hp, 0.001), "pot": all[dex].pot.duplicate(), "fresh": all[dex].fresh.duplicate()}
		if FORMS.now.has(dex):
			save.growth[str(dex)].form = FORMS.now[dex]
		if all[dex].has("moves"):
			save.growth[str(dex)].moves = all[dex].moves.duplicate()
		if all[dex].has("keys"):
			save.growth[str(dex)].keys = all[dex].keys.duplicate()


func of(dex: int) -> Dictionary:
	if not all.has(dex):
		all[dex] = _new(dex)
	return all[dex]


static func _new(dex: int) -> Dictionary:
	var first: int = POT_FIRST.get(dex, 0)
	return {"level": 1, "points": 0, "hp": 1.0, "pot": [first, first, first], "fresh": []}


## What a stat is times, with this much potential.
static func times(pot: int) -> float:
	return POT_BASE + POT_ADDS * pot / POT_MOST


## All three together, as a part of 1.
func potential(dex: int) -> float:
	var pot: Array = of(dex).pot
	return (pot[0] + pot[1] + pot[2]) / 3.0 / POT_MOST


## What it takes to get to a level from the one before: n x n x n (owner, 0.18.0).
static func needed(target: int) -> int:
	return target * target * target


## Adds experience. Returns how many levels it went up.
func gain(dex: int, amount: int) -> int:
	var g := of(dex)
	var was: int = g.level
	if was >= MOST:
		return 0
	MOVES.settle(dex, g)
	g.points += amount
	while g.level < MOST and g.points >= needed(g.level + 1):
		g.level += 1
		g.points -= needed(g.level)
	if g.level == MOST:
		g.points = 0
	if g.level > was:
		MOVES.note_new(dex, g, MOVES.has_learned(dex, was))
	return g.level - was


## A Rare Candy: one level up at once (owner, 0.22.0). What it learned on the way to the next level still counts.
func feed_candy(dex: int, candies: int) -> Array:
	var g := of(dex)
	if candies < 1:
		return [false, "You have no Rare Candy. Wild Pokémon in the dungeons leave one now and then."]
	if g.level >= MOST:
		return [false, "%s can't get any stronger." % FORMS.name_of(dex)]
	MOVES.settle(dex, g)
	g.level += 1
	MOVES.note_new(dex, g, MOVES.has_learned(dex, g.level - 1))
	g.points = 0 if g.level >= MOST else mini(g.points, needed(g.level + 1) - 1)
	return [true, "%s is level %d now." % [FORMS.name_of(dex), g.level]]


## A vitamin in the lab: `which` counts in POTENTIAL.
func vitamin(dex: int, which: int, has: int, name: String) -> Array:
	var pot: Array = of(dex).pot
	if pot[which] >= POT_MOST:
		return [false, "%s's %s can't get any better." % [FORMS.name_of(dex), POTENTIAL[which]]]
	if has < 1:
		return [false, "You have no %s. Rusty Chests from the Abandoned Factory can hold some." % name]
	pot[which] = mini(pot[which] + POT_VITAMIN, POT_MOST)
	return [true, "%s's %s potential is %s now." % [FORMS.name_of(dex), POTENTIAL[which], percent(pot[which])]]


static func percent(pot: float) -> String:
	return ("%.1f" % (pot / 10.0)).trim_suffix(".0") + "%"


## How far it is on the way to the next level, 0 to 1.
func progress(dex: int) -> float:
	var g := of(dex)
	return 1.0 if g.level >= MOST else float(g.points) / needed(g.level + 1)


## One of yours evolves. It keeps its level and how it feels.
func evolve(dex: int, to: int) -> void:
	var g := of(dex)
	MOVES.settle(dex, g)
	var had := MOVES.has_learned(dex, g.level)
	FORMS.now[dex] = to
	MOVES.note_new(dex, g, had)


func can_go(dex: int) -> bool:
	return of(dex).hp >= LEAST


## Everyone feels a little better, but for the one who is in a dungeon.
func rest(delta: float, but := 0) -> void:
	for dex: int in all:
		if dex != but:
			heal(dex, delta / SLOW)


func heal(dex: int, part: float) -> void:
	var g := of(dex)
	g.hp = minf(g.hp + part, 1.0)


## In words, for the menus.
func words(dex: int) -> String:
	var g := of(dex)
	return "Level %d%s, health %d%%." % [g.level, "" if g.level >= MOST else ", %d of %d exp" % [g.points, needed(g.level + 1)], roundi(g.hp * 100)]
