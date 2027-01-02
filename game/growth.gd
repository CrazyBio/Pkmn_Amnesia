extends RefCounted
## The level of each of your Pokémon, and how well it feels. Everyone starts at level 1; fighting in dungeons gives
## experience. What it loses there it gets back slowly at home, and quickly in the nursery. No drawing.

const FORMS := preload("res://game/forms.gd")
const SKY := preload("res://game/sky.gd")
const MOVES := preload("res://game/moves.gd")

const MOST := 100
const SLOW := 24 * SKY.HOUR # seconds from nothing to completely well, at home
const LEAST := 0.2 # it has to feel at least this well to go into a dungeon

var all := {} # Pokémon -> {level, points (since the last level), hp (0 to 1)}, {moves, moves_at} after Spinda's shop. What
# it evolved into is in forms.gd


func load_from(save: Dictionary) -> void:
	all = {}
	FORMS.now = {}
	for dex: String in save.growth:
		var g: Dictionary = save.growth[dex]
		var form := int(g.get("form", 0))
		if form > 0 and FORMS.line(int(dex), form).size() > 1:
			FORMS.now[int(dex)] = form
		all[int(dex)] = {"level": clampi(int(g.get("level", 1)), 1, MOST), "points": maxi(int(g.get("points", 0)), 0), "hp": clampf(float(g.get("hp", 1)), 0, 1)}
		var chosen := MOVES.sound(int(dex), all[int(dex)].level, g.get("moves"))
		if not chosen.is_empty():
			all[int(dex)].merge({"moves": chosen, "moves_at": int(g.get("moves_at", 1))})
		if g.get("keys") is Array: # which button has which attack
			all[int(dex)].keys = g.keys.map(func(move: Variant) -> String: return str(move)).slice(0, MOVES.SLOTS)


func store_in(save: Dictionary) -> void:
	save.growth = {}
	for dex: int in all:
		save.growth[str(dex)] = {"level": all[dex].level, "points": all[dex].points, "hp": snappedf(all[dex].hp, 0.001)}
		if FORMS.now.has(dex):
			save.growth[str(dex)].form = FORMS.now[dex]
		if all[dex].has("moves"):
			save.growth[str(dex)].merge({"moves": all[dex].moves.duplicate(), "moves_at": all[dex].moves_at})
		if all[dex].has("keys"):
			save.growth[str(dex)].keys = all[dex].keys.duplicate()


func of(dex: int) -> Dictionary:
	if not all.has(dex):
		all[dex] = {"level": 1, "points": 0, "hp": 1.0}
	return all[dex]


## What it takes to get to a level from the one before: n x n x n (owner, 0.18.0).
static func needed(target: int) -> int:
	return target * target * target


## Adds experience. Returns how many levels it went up.
func gain(dex: int, amount: int) -> int:
	var g := of(dex)
	var was: int = g.level
	if was >= MOST:
		return 0
	g.points += amount
	while g.level < MOST and g.points >= needed(g.level + 1):
		g.level += 1
		g.points -= needed(g.level)
	if g.level == MOST:
		g.points = 0
	return g.level - was


## A Rare Candy: one level up at once (owner, 0.22.0). What it learned on the way to the next level still counts.
func feed_candy(dex: int, candies: int) -> Array:
	var g := of(dex)
	if candies < 1:
		return [false, "You have no Rare Candy. Wild Pokémon in the dungeons leave one now and then."]
	if g.level >= MOST:
		return [false, "%s can't get any stronger." % FORMS.name_of(dex)]
	g.level += 1
	g.points = 0 if g.level >= MOST else mini(g.points, needed(g.level + 1) - 1)
	return [true, "%s is level %d now." % [FORMS.name_of(dex), g.level]]


## How far it is on the way to the next level, 0 to 1.
func progress(dex: int) -> float:
	var g := of(dex)
	return 1.0 if g.level >= MOST else float(g.points) / needed(g.level + 1)


## One of yours evolves. It keeps its level and how it feels.
func evolve(dex: int, to: int) -> void:
	of(dex)
	FORMS.now[dex] = to


func can_go(dex: int) -> bool:
	return of(dex).hp >= LEAST


## Everyone feels a little better.
func rest(delta: float) -> void:
	for dex: int in all:
		heal(dex, delta / SLOW)


func heal(dex: int, part: float) -> void:
	var g := of(dex)
	g.hp = minf(g.hp + part, 1.0)


## In words, for the menus.
func words(dex: int) -> String:
	var g := of(dex)
	return "Level %d%s, health %d%%." % [g.level, "" if g.level >= MOST else ", %d of %d exp" % [g.points, needed(g.level + 1)], roundi(g.hp * 100)]
