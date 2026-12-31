extends RefCounted
## Roads, the farm at the bottom right of the hollow, and everything that grows there. No drawing.

const KINDLE := preload("res://game/kindle.gd")
const CAMP := preload("res://game/camp.gd")
const LURE := preload("res://game/lure.gd")

const BUILDERS := [252, 390] # Treecko and Chimchar
const HOUSE_COST := {"plank": 24}
const DITCH_COST := {"stick": 10, "log": 5} # for one metre
const METRES := 5
const METRE := 46.0
const DITCH_Y := 937.0
const TORCH_COST := {"stick": 5, "log": 1} # for one metre of road, which is one torch
const TORCH_ROADS := ["main", "farm", "lane"]
const TORCH_FROM := 836.0 # the main road starts where the soil round the fire ends
const TORCH_ASIDE := 11.0 # from the edge of the road

const AREA := Rect2(945, 800, 355, 250)
const HOUSE := Vector2(1000, 880)
const CRATE := Vector2(1058, 900)
const SCARECROW := Vector2(1199, 884)
const BEDS := [ # from the river inwards, above and below the channel
	Vector2(1268, 908), Vector2(1268, 966), Vector2(1222, 908), Vector2(1222, 966),
	Vector2(1176, 908), Vector2(1176, 966), Vector2(1130, 908), Vector2(1130, 966),
]
const TREE_SPOTS := [
	{"at": Vector2(910, 675), "road": "farm"}, {"at": Vector2(1005, 640), "road": "farm"},
	{"at": Vector2(960, 745), "road": "farm"}, {"at": Vector2(1060, 718), "road": "farm"},
	{"at": Vector2(1130, 1050), "road": "lane"}, {"at": Vector2(1200, 1050), "road": "lane"},
]
const FLOWER_SPOTS := [
	{"at": Vector2(800, 614), "road": "main"}, {"at": Vector2(845, 545), "road": "main"},
	{"at": Vector2(1115, 578), "road": "main"}, {"at": Vector2(1240, 580), "road": "main"},
	{"at": Vector2(906, 622), "road": "farm"}, {"at": Vector2(978, 610), "road": "farm"}, {"at": Vector2(1116, 800), "road": "farm"},
	{"at": Vector2(1050, 975), "road": "lane"}, {"at": Vector2(1165, 1044), "road": "lane"}, {"at": Vector2(1252, 1044), "road": "lane"},
]

const CYCLE := 60.0 # seconds of growing after each watering
const BED_CYCLES := 2
const TREE_CYCLES := 3 # the first time; after that one per harvest
const BED_YIELD := 4 # of wheat too, and that also gives one seed back
const TREE_YIELD := 8
const EATEN_CHANCE := 0.6
const GUARD_REACH := 70.0
const FLOWER_GROWTH := 0.05
const FLOWER_GUARD := 0.03

const WORKERS := 4
const WORK_TIME := 2.0
const WORK_SPEED := 62.0
const BED_REACH := 27.0

var plan := "" # the road or the area whose trees are pointed out
var felled: Array = [] # KINDLE.key of each tree that was cut down
var roads: Array = []
var made := false
var house := false
var scarecrow := false
var metres := 0
var plots: Array[Dictionary] = [] # the beds, then the tree spots
var flowers: Array = [] # numbers of the spots that have one
var crate := {}
var hands: Array[Dictionary] = [] # Pokémon that work here
var torches := {} # road -> how many metres are lit
var version := 0 # goes up when something looks different
var dice := RandomNumberGenerator.new()

static var _in_way := {} # road or area -> every tree that ever stood in it
static var _torch_spots := {}


func _init() -> void:
	for i in BEDS.size() + TREE_SPOTS.size():
		plots.append(_bare())


func _bare() -> Dictionary:
	return {"what": "", "stage": 0, "wet": false, "time": 0.0}


func load_from(save: Dictionary) -> void:
	var f: Dictionary = save.farm
	felled = f.get("felled", []).map(func(k: float) -> int: return int(k))
	roads = f.get("roads", []).filter(func(id: String) -> bool: return KINDLE.ROADS.has(id))
	made = f.get("made", false)
	house = f.get("house", false)
	scarecrow = f.get("scarecrow", false)
	metres = clampi(int(f.get("metres", 0)), 0, METRES)
	plan = f.get("plan", "")
	torches = {}
	for id: String in f.get("torches", {}):
		if id in TORCH_ROADS:
			torches[id] = clampi(int(f.torches[id]), 0, torch_spots(id).size())
	flowers = f.get("flowers", []).map(func(i: float) -> int: return int(i))
	crate = {}
	for id: String in f.get("crate", {}):
		crate[id] = int(f.crate[id])
	var old: Array = f.get("plots", [])
	for i in mini(old.size(), plots.size()):
		plots[i] = {"what": old[i].what, "stage": int(old[i].stage), "wet": old[i].wet, "time": float(old[i].time)}
	hands = []
	for dex: float in f.get("hands", []):
		_hire(int(dex))
	_tell_land()


func store_in(save: Dictionary) -> void:
	save.farm = {"felled": felled.duplicate(), "roads": roads.duplicate(), "made": made, "house": house, "scarecrow": scarecrow,
		"metres": metres, "plan": plan, "torches": torches.duplicate(), "flowers": flowers.duplicate(), "crate": crate.duplicate(), "plots": plots.duplicate(true),
		"hands": hands.map(func(h: Dictionary) -> int: return h.dex)}


## The land has to know what is gone and what stands in the way.
func _tell_land() -> void:
	version += 1
	KINDLE.set_felled(felled)
	KINDLE.made_roads = roads
	KINDLE.blocks = []
	if house:
		KINDLE.blocks.append([HOUSE + Vector2(0, -12), 52.0])
		KINDLE.blocks.append([CRATE, 15.0])
	if scarecrow:
		KINDLE.blocks.append([SCARECROW, 8.0])
	for i in TREE_SPOTS.size():
		if plots[BEDS.size() + i].what != "":
			KINDLE.blocks.append([TREE_SPOTS[i].at, 10.0])
	for at in lit():
		KINDLE.blocks.append([at, 5.0])


# --- Who can help ---

static func one_of(party: Array, dexes: Array) -> bool:
	return party.any(func(dex: int) -> bool: return dex in dexes)


static func how_many(party: Array, dexes: Array) -> int:
	return party.reduce(func(sum: int, dex: int) -> int: return sum + int(dex in dexes), 0)


## Those in the party and those at the farm.
func everyone(party: Array) -> Array:
	return party + hands.map(func(h: Dictionary) -> int: return h.dex)


# --- Clearing and roads ---

## What there is to make, in order: "farm" and "lane" are roads, "area" is the farm itself, "torch_" and a road its light.
func projects() -> Array:
	var out := []
	if "farm" not in roads:
		out.append("farm")
	if not made:
		out.append("area")
	else:
		if not house:
			out.append("house")
		if "lane" not in roads:
			out.append("lane")
	for id: String in TORCH_ROADS:
		if (id == "main" or id in roads) and torches.get(id, 0) < torch_spots(id).size():
			out.append("torch_" + id)
	return out


## The trees that must go first.
func in_way(id: String) -> Array:
	if not _in_way.has(id):
		_in_way[id] = KINDLE.all_trees().filter(func(t: Dictionary) -> bool: return _blocks(id, t.at))
	return _in_way[id].filter(func(t: Dictionary) -> bool: return not KINDLE.is_felled(t))


func _blocks(id: String, at: Vector2) -> bool:
	if id == "area":
		return AREA.grow(16).has_point(at)
	if not KINDLE.ROADS.has(id):
		return false
	if KINDLE.gap_to_road(id, at) < 38:
		return true
	return (TREE_SPOTS + FLOWER_SPOTS).any(func(s: Dictionary) -> bool: return s.road == id and s.at.distance_to(at) < 32)


func point_out(id: String) -> void:
	plan = "" if plan == id else id
	version += 1


func fell(tree: Dictionary) -> void:
	felled.append(KINDLE.key(tree))
	_tell_land()


func burn(id: String) -> void:
	roads.append(id)
	if plan == id:
		plan = ""
	_tell_land()


func area_ready() -> bool:
	return not made and "farm" in roads and in_way("area").is_empty()


func confirm_area() -> Array:
	if made:
		return [false, "The farm is there already."]
	if "farm" not in roads:
		return [false, "First make the road to it."]
	if not in_way("area").is_empty():
		return [false, "%d trees are still in the way." % in_way("area").size()]
	made = true
	plan = ""
	_tell_land()
	return [true, "This is your farm now. The pegs show where the farmhouse goes."]


# --- Building ---

static func can_pay(camp: CAMP, cost: Dictionary) -> bool:
	return cost.keys().all(func(id: String) -> bool: return camp.count(id) >= cost[id])


static func pay(camp: CAMP, cost: Dictionary) -> void:
	for id: String in cost:
		camp.add(id, -cost[id])


## Why the farmhouse can't be built yet, or "".
func house_needs(camp: CAMP, party: Array) -> String:
	if not one_of(everyone(party), BUILDERS):
		return "You need a Treecko or a Chimchar to help you build."
	if not can_pay(camp, HOUSE_COST):
		return "The farmhouse takes %d planks. You have %d." % [HOUSE_COST.plank, camp.count("plank")]
	return ""


func raise_house(camp: CAMP) -> void:
	pay(camp, HOUSE_COST)
	house = true
	_tell_land()


func dig(camp: CAMP, party: Array) -> Array:
	if metres >= METRES:
		return [false, "The channel reaches every bed."]
	if not one_of(everyone(party), BUILDERS):
		return [false, "You need a Treecko or a Chimchar to help you build."]
	if not can_pay(camp, DITCH_COST):
		return [false, "One metre takes 10 sticks and 5 logs."]
	pay(camp, DITCH_COST)
	metres += 1
	version += 1
	return [true, "Metre %d of %d, from the river inwards." % [metres, METRES]]


# --- Torches ---

## Lights the next metre of a road, from the fire outwards.
func put_torch(id: String, camp: CAMP) -> Array:
	var all := torch_spots(id).size()
	if torches.get(id, 0) >= all:
		return [false, "This road is lit from end to end."]
	if not can_pay(camp, TORCH_COST):
		return [false, "One metre takes 5 sticks and 1 log. You have %d and %d." % [camp.count("stick"), camp.count("log")]]
	pay(camp, TORCH_COST)
	torches[id] = torches.get(id, 0) + 1
	_tell_land()
	if torches[id] == all:
		return [true, "The whole road is lit."]
	return [true, "Metre %d of %d is lit. You have %d sticks and %d logs left." % [torches[id], all, camp.count("stick"), camp.count("log")]]


## Where torches burn.
func lit() -> Array[Vector2]:
	var out: Array[Vector2] = []
	for id: String in TORCH_ROADS:
		out.append_array(torch_spots(id).slice(0, torches.get(id, 0)))
	return out


## The places for torches along a road, one for each metre, on both sides in turn.
static func torch_spots(id: String) -> Array:
	if _torch_spots.is_empty():
		var taken := []
		for road: String in TORCH_ROADS:
			_torch_spots[road] = _spread(road, taken)
	return _torch_spots[id]


static func _middle(id: String) -> PackedVector2Array:
	if id != "main":
		return KINDLE.road_line(id)
	var line := PackedVector2Array()
	for i in 41:
		var x := lerpf(TORCH_FROM, KINDLE.ROAD_END - 8, i / 40.0)
		line.append(Vector2(x, KINDLE.road_y(x)))
	return line


static func _spread(id: String, taken: Array) -> Array:
	var line := _middle(id)
	var length := 0.0
	for i in line.size() - 1:
		length += line[i].distance_to(line[i + 1])
	var count := maxi(1, roundi(length / METRE))
	var aside: float = TORCH_ASIDE + (KINDLE.ROAD_HALF if id == "main" else KINDLE.NEW_ROAD_HALF)
	var out := []
	for i in count:
		var side := 1.0 if i % 2 else -1.0
		var best: Variant = null
		for k in int(length / 6) * 2: # further along the road if something is in the way, first a little
			var along := (i + 0.5) * length / count + (k + 1) / 2 * 6 * (1 if k % 2 else -1)
			for way: float in [side, -side]:
				if best == null and along >= 0 and along <= length:
					var at := _beside(line, along, way * aside)
					if _free(at, taken):
						best = at
		if best != null: # always so with these roads: the tests check it
			out.append(best)
			taken.append(best)
	return out


static func _beside(line: PackedVector2Array, along: float, aside: float) -> Vector2:
	for i in line.size() - 1:
		var piece := line[i].distance_to(line[i + 1])
		if along <= piece or i == line.size() - 2:
			var way := line[i].direction_to(line[i + 1])
			return (line[i] + way * along + way.orthogonal() * aside).round()
		along -= piece
	return line[0]


static func _free(at: Vector2, taken: Array) -> bool:
	if KINDLE.on_first_soil(at, 6) or KINDLE.river_gap(at) < 8:
		return false
	for id: String in KINDLE.ROADS:
		if KINDLE.gap_to_road(id, at) < KINDLE.NEW_ROAD_HALF + 6:
			return false
	for b: Vector2 in BEDS:
		if Rect2(b - Vector2(27, 24), Vector2(54, 48)).has_point(at):
			return false
	if absf(at.y - DITCH_Y) < 12 and at.x > 1100:
		return false
	for t in KINDLE.all_trees(): # those that go before the road or the farm is made don't count
		if t.at.distance_to(at) < 24 and not AREA.grow(16).has_point(t.at) and not KINDLE.ROADS.keys().any(func(id: String) -> bool: return KINDLE.gap_to_road(id, t.at) < 38):
			return false
	var others := [[HOUSE + Vector2(0, -12), 64.0], [CRATE, 28.0], [SCARECROW, 20.0]]
	others.append_array(KINDLE.BUSHES.map(func(b: Dictionary) -> Array: return [b.at, 40.0]))
	others.append_array(FLOWER_SPOTS.map(func(s: Dictionary) -> Array: return [s.at, 20.0]))
	others.append_array(TREE_SPOTS.map(func(s: Dictionary) -> Array: return [s.at, 26.0]))
	others.append_array(taken.map(func(t: Vector2) -> Array: return [t, 26.0]))
	return others.all(func(o: Array) -> bool: return at.distance_to(o[0]) >= o[1])


func put_scarecrow(camp: CAMP) -> String:
	camp.add("scarecrow", -1)
	scarecrow = true
	_tell_land()
	return "The scarecrow guards the beds. Nobody eats from them now."


# --- Growing ---

static func place(i: int) -> Vector2:
	return BEDS[i] if i < BEDS.size() else TREE_SPOTS[i - BEDS.size()].at


static func is_tree(i: int) -> bool:
	return i >= BEDS.size()


func usable(i: int) -> bool:
	return house and (not is_tree(i) or TREE_SPOTS[i - BEDS.size()].road in roads)


func ripe(i: int) -> bool:
	return plots[i].what != "" and plots[i].stage >= (TREE_CYCLES if is_tree(i) else BED_CYCLES)


func thirsty(i: int) -> bool:
	return plots[i].what != "" and not plots[i].wet and not ripe(i) and not irrigated(i)


## The first metre joins the river to the field; each one after that reaches two beds.
func irrigated(i: int) -> bool:
	return not is_tree(i) and i / 2 < metres - 1


func eaten_chance() -> float:
	return EATEN_CHANCE - FLOWER_GUARD * flowers.size()


func growth() -> float:
	return 1 + FLOWER_GROWTH * flowers.size()


func plant(i: int, berry: String) -> void:
	plots[i] = _bare()
	plots[i].what = berry
	if is_tree(i):
		_tell_land()
	version += 1


func water(i: int) -> void:
	plots[i].wet = true
	version += 1


## What you put in the ground for a crop.
static func sown(crop: String) -> String:
	return "wheat_seed" if crop == "wheat" else crop


## Empties a ripe plot. Returns {id: amount}.
func reap(i: int) -> Dictionary:
	var out := {plots[i].what: TREE_YIELD if is_tree(i) else BED_YIELD}
	if plots[i].what == "wheat":
		out.wheat_seed = 1
	elif dice.randf() < CAMP.SEED_CHANCE:
		out[plots[i].what + "_seed"] = 1
	if is_tree(i): # it stays, and fruits again after one more cycle
		plots[i].stage = TREE_CYCLES - 1
		plots[i].wet = false
	else:
		plots[i] = _bare()
	version += 1
	return out


## One moment on the farm. Returns what to tell the player, if anything.
func step(delta: float, player: Vector2) -> String:
	if not house:
		return ""
	var words := ""
	for i in plots.size():
		var p := plots[i]
		if p.what == "" or ripe(i):
			continue
		if not p.wet and irrigated(i):
			p.wet = true
			version += 1
		if not p.wet:
			continue
		p.time += delta * growth()
		if p.time < CYCLE:
			continue
		p.time = 0.0
		p.wet = false
		p.stage += 1
		version += 1
		# The moment it is ripe, something may be waiting for it.
		if ripe(i) and not is_tree(i) and not scarecrow and player.distance_to(place(i)) > GUARD_REACH and dice.randf() < eaten_chance():
			plots[i] = _bare()
			words = "Something ate the crop on one of your beds."
	for h in hands:
		_work(h, delta)
	return words


# --- Pokémon at work ---

static func can_work(dex: int) -> bool:
	return dex in LURE.COMERS.lum or dex in LURE.COMERS.oran


func _hire(dex: int) -> void:
	hands.append({"dex": dex, "at": HOUSE + Vector2(-36 + hands.size() * 24, 26), "heading": Vector2.DOWN, "moving": false, "job": -1, "time": 0.0})


## Sends one from the party to the farm, or back. `which` counts the ones at the farm first, then the party's.
func assign(which: int, party: Array) -> Array:
	if which < hands.size():
		party.append(hands[which].dex)
		var name: String = LURE.NAMES[hands[which].dex]
		hands.remove_at(which)
		version += 1
		return [true, name + " is back in your party."]
	var dex: int = eligible(party)[which - hands.size()]
	if hands.size() >= WORKERS:
		return [false, "There is room for %d at the farmhouse." % WORKERS]
	party.erase(dex)
	_hire(dex)
	version += 1
	return [true, LURE.NAMES[dex] + (" harvests for you now." if dex in LURE.COMERS.lum else " waters for you now.")]


static func eligible(party: Array) -> Array:
	return party.filter(can_work)


func _work(h: Dictionary, delta: float) -> void:
	h.moving = false
	var harvests: bool = h.dex in LURE.COMERS.lum
	if h.job >= 0 and not (ripe(h.job) if harvests else thirsty(h.job)):
		h.job = -1 # someone else did it
	if h.job < 0:
		h.time = 0.0
		for i in plots.size():
			if usable(i) and (ripe(i) if harvests else thirsty(i)) and not hands.any(func(o: Dictionary) -> bool: return o.job == i):
				h.job = i
				break
	var spot: Vector2 = HOUSE + Vector2(-36 + hands.find(h) * 24, 26) if h.job < 0 else place(h.job) + Vector2(0, 13)
	if h.at.distance_to(spot) > 3:
		h.moving = true
		h.heading = h.at.direction_to(spot)
		h.at = h.at.move_toward(spot, WORK_SPEED * delta)
		return
	h.heading = Vector2.DOWN if h.job < 0 else Vector2.UP
	if h.job < 0:
		return
	h.time += delta
	if h.time < WORK_TIME:
		return
	h.time = 0.0
	if harvests:
		var berry: String = plots[h.job].what
		var got := reap(h.job)
		for id: String in got:
			crate[id] = crate.get(id, 0) + got[id]
		if not is_tree(h.job): # and plants one of them again
			crate[sown(berry)] -= 1
			plant(h.job, berry)
	else:
		water(h.job)
	h.job = -1


# --- What you can do where you stand ---

func actions(player: Vector2, camp: CAMP, party: Array) -> Array:
	var out := []
	for id: String in KINDLE.ROADS:
		if id not in roads and (id == "farm" or made) and in_way(id).is_empty() and KINDLE.gap_to_road(id, player) < 40:
			out.append({"id": "burn", "label": "Burn a path", "road": id})
	if area_ready() and AREA.has_point(player):
		out.append({"id": "confirm", "label": "Make the farm here"})
	if made and not house and player.distance_to(HOUSE) < 74:
		out.append({"id": "raise", "label": "Build the farmhouse"})
	if not house:
		return out
	if player.distance_to(CRATE) < 34:
		out.append({"id": "crate", "label": "Open the crate"})
	elif player.distance_to(HOUSE + Vector2(0, 10)) < 60:
		out.append({"id": "house", "label": "Farmhouse"})
	if not scarecrow and camp.count("scarecrow") > 0 and AREA.has_point(player):
		out.append({"id": "scarecrow", "label": "Put up the scarecrow"})
	var best := -1
	for i in plots.size():
		var gap := player.distance_to(place(i))
		if usable(i) and gap < BED_REACH + (8 if is_tree(i) else 0) and (best < 0 or gap < player.distance_to(place(best))):
			best = i
	if best >= 0:
		if plots[best].what == "":
			out.append({"id": "plant", "label": "Plant a berry tree" if is_tree(best) else "Plant", "plot": best})
		elif ripe(best):
			out.append({"id": "reap", "label": "Harvest", "plot": best})
		elif thirsty(best):
			out.append({"id": "water", "label": "Water", "plot": best})
	if camp.count("flower") > 0:
		for i in FLOWER_SPOTS.size():
			if flower_open(i) and player.distance_to(FLOWER_SPOTS[i].at) < 34:
				out.append({"id": "flower", "label": "Plant a flower", "spot": i})
				break
	return out


func flower_open(i: int) -> bool:
	return house and i not in flowers and (FLOWER_SPOTS[i].road == "main" or FLOWER_SPOTS[i].road in roads)


func put_flower(i: int, camp: CAMP) -> String:
	camp.add("flower", -1)
	flowers.append(i)
	version += 1
	return "%d of %d flowers. Crops grow %d%% faster." % [flowers.size(), FLOWER_SPOTS.size(), roundi((growth() - 1) * 100)]
