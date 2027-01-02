extends RefCounted
## Fishing nets that stand in the river by the bank. Each gathers what floats by, every minute, also while you are in a
## dungeon, but not in the time that you skip by sleeping (owner, 0.23.0). After ten times it is worn out, and is gone once you have emptied it. No drawing.

const KINDLE := preload("res://game/kindle.gd")
const CAMP := preload("res://game/camp.gd")

const EVERY := 60.0
const LASTS := 10 # times that it gathers something
const MOST := 5 # nets in the river
const REACH := 50.0
const IN_WATER := 27.0 # from the edge of the water
const ROOM := 40.0 # between two nets
const NEAR := 90.0 # so far from the water's edge, what you place still jumps to it
const FINDS := [["stone", 0.7, 5], ["stick", 0.2, 3], ["log", 0.1, 1]] # what, how often, at most. No seeds (owner, 0.22.0)

var all: Array[Dictionary] = [] # {at, look, used: how often it gathered, time, holds: {item: amount}}
var earned := {} # what there is experience for, and how many of it: see skills.gd
var dice := RandomNumberGenerator.new()


func load_from(list: Array) -> void:
	all = []
	for n: Dictionary in list.slice(0, MOST):
		var holds := {}
		for id: String in n.holds:
			if CAMP.ITEMS.has(id) and int(n.holds[id]) > 0:
				holds[id] = int(n.holds[id])
		all.append({"at": bank(float(n.y)), "look": int(n.get("look", 0)), "used": clampi(int(n.used), 0, LASTS), "time": float(n.time), "holds": holds})


func to_save() -> Array:
	return all.map(func(n: Dictionary) -> Dictionary: return {"y": n.at.y, "look": n.look, "used": n.used, "time": snappedf(n.time, 0.1), "holds": n.holds.duplicate()})


## Where a net stands at this height of the river.
static func bank(y: float) -> Vector2:
	y = clampf(roundf(y), 200, KINDLE.SIZE.y - 40)
	return Vector2(roundf(KINDLE.river_x(y) - KINDLE.RIVER_HALF + IN_WATER), y)


static func by_water(at: Vector2) -> bool:
	return absf(at.x - bank(at.y).x) < NEAR


func put(at: Vector2, look := 0) -> void:
	all.append({"at": bank(at.y), "look": look, "used": 0, "time": 0.0, "holds": {}})


func worn_out(i: int) -> bool:
	return all[i].used >= LASTS


## One moment in the water. `egg` is whether there is still an egg to find. Returns whether a net caught something.
func step(delta: float, egg := false) -> bool:
	var caught := false
	for n in all:
		if n.used >= LASTS:
			continue
		n.time += delta
		if n.time < EVERY:
			continue
		n.time -= EVERY
		n.used += 1
		caught = true
		var id := "stone"
		var most := 5
		if egg and dice.randf() < CAMP.EGG_CHANCE.river_egg:
			id = "river_egg"
			most = 1
			egg = false
		else:
			var roll := dice.randf()
			for find: Array in FINDS:
				roll -= find[1]
				if roll < 0:
					id = find[0]
					most = find[2]
					break
		var amount := dice.randi_range(1, most)
		n.holds[id] = n.holds.get(id, 0) + amount
		earned.item = earned.get("item", 0) + amount # for harvesting, stones too
	return caught


## How full it looks, 0 to 3.
func heap(i: int) -> int:
	var many: int = all[i].holds.values().reduce(func(sum: int, n: int) -> int: return sum + n, 0)
	return 0 if many == 0 else 1 if many < 6 else 2 if many < 16 else 3


## The nearest net within reach that holds something, or -1.
func full_at(player: Vector2) -> int:
	var best := -1
	for i in all.size():
		if not all[i].holds.is_empty() and player.distance_to(all[i].at) < REACH and (best < 0 or player.distance_to(all[i].at) < player.distance_to(all[best].at)):
			best = i
	return best


## Everything in it goes into your bag, and a worn net is thrown away.
func empty(i: int, camp: CAMP) -> String:
	var got := []
	for id: String in all[i].holds:
		var many: int = all[i].holds[id]
		camp.add(id, many)
		var name: String = CAMP.ITEMS[id].name.to_lower()
		got.append("%d %s" % [many, name if many > 1 else name.trim_suffix("s")])
	all[i].holds = {}
	var words := "In the net: %s." % ", ".join(got)
	if worn_out(i):
		all.remove_at(i)
		return words + " It tears apart: %d catches is all it can take." % LASTS
	return words + " %d more catches before it breaks." % (LASTS - all[i].used)


func actions(player: Vector2) -> Array:
	var i := full_at(player)
	return [] if i < 0 else [{"id": "net", "label": "Empty the net", "net": i}]
