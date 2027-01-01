extends RefCounted
## Roads, the farm at the bottom right of the hollow, and everything that grows there. No drawing.

const KINDLE := preload("res://game/kindle.gd")
const CAMP := preload("res://game/camp.gd")
const LURE := preload("res://game/lure.gd")
const BOARD := preload("res://game/board.gd")

const BUILDERS := [252, 390] # Treecko and Chimchar
const HOUSE_COST := {"plank": 24}
const DITCH_COST := {"stick": 10, "log": 5} # for one metre
const METRES := 5
const LENGTH_PER_STONE := 10.0 # of a road that you pave
const BEE_CYCLE := 45.0 # with a Combee
const COMBEE := 415
const METRE := 58.0
const DITCH_Y := 899.0
const TORCH_ROOM := 24.0 # between two torches

const AREA := Rect2(968, 596, 325, 166) # the farmhouse and the berry trees, between the two roads
const FIELD := Rect2(985, 806, 322, 182) # the crops, inside the second road
const HOUSE := Vector2(1125, 658)
const CRATE := Vector2(1176, 686)
const SCARECROW := Vector2(1175, 842)
const BEDS := [ # from the river inwards, above and below the channel
	Vector2(1262, 870), Vector2(1262, 928), Vector2(1204, 870), Vector2(1204, 928),
	Vector2(1146, 870), Vector2(1146, 928), Vector2(1088, 870), Vector2(1088, 928),
]
const TREE_SPOTS := [
	Vector2(1004, 668), Vector2(1059, 676), Vector2(1004, 738), Vector2(1062, 742),
	Vector2(1222, 652), Vector2(1272, 660), Vector2(1196, 740), Vector2(1256, 736),
]
const FLOWER_SPOTS := [
	{"at": Vector2(800, 614), "road": "main"}, {"at": Vector2(845, 545), "road": "main"},
	{"at": Vector2(1000, 594), "road": "main"}, {"at": Vector2(1110, 506), "road": "main"},
	{"at": Vector2(919, 640), "road": "farm"}, {"at": Vector2(921, 700), "road": "farm"}, {"at": Vector2(1060, 804), "road": "farm"},
	{"at": Vector2(917, 830), "road": "lane"}, {"at": Vector2(1110, 1040), "road": "lane"}, {"at": Vector2(1230, 1040), "road": "lane"},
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

const TREE_BACK := 960.0 # seconds until a tree you cut has grown again: one day
const TREE_ROOM := 70.0 # not while you stand there

const WORKERS := 4
const WORK_TIME := 2.0
const WORK_SPEED := 62.0
const BED_REACH := 27.0

var plan := "" # the road or the area whose trees are pointed out
var felled: Array = [] # KINDLE.key of each tree that was cut down
var stumps := {} # KINDLE.key -> how long ago that tree was cut
var woods := 0 # goes up when a tree goes or comes back
var roads: Array = []
var paved: Array = [] # roads of stone, "main" included
var made := false
var house := false
var scarecrow := false
var metres := 0
var plots: Array[Dictionary] = [] # the beds, then the tree spots
var flowers: Array = [] # numbers of the spots that have one
var crate := {}
var hands: Array[Dictionary] = [] # Pokémon that work here
var torches: Array[Vector2] = [] # where you put them
var double_chance := 0.0 # of a double harvest, from skills.gd
var hearts := {} # from board.gd: these work faster
var hurry := 1.0 # from town.gd: so does everyone after a meal
var bees := false # a Combee of yours makes everything grow faster
var earned := [] # what there is experience for, see skills.gd
var version := 0 # goes up when something looks different
var dice := RandomNumberGenerator.new()

var _stump_wait := 0.0

static var _in_way := {} # road or area -> every tree that ever stood in it


func _init() -> void:
	for i in BEDS.size() + TREE_SPOTS.size():
		plots.append(_bare())


func _bare() -> Dictionary:
	return {"what": "", "stage": 0, "wet": false, "time": 0.0}


func load_from(save: Dictionary) -> void:
	var f: Dictionary = save.farm
	felled = f.get("felled", []).map(func(k: float) -> int: return int(k))
	var ages: Dictionary = f.get("stumps", {})
	stumps = {}
	for k: int in felled:
		stumps[k] = float(ages.get(str(k), 0))
	roads = f.get("roads", []).filter(func(id: String) -> bool: return KINDLE.ROADS.has(id))
	paved = f.get("paved", []).filter(func(id: String) -> bool: return id == "main" or id in roads)
	made = f.get("made", false)
	house = f.get("house", false)
	scarecrow = f.get("scarecrow", false)
	metres = clampi(int(f.get("metres", 0)), 0, METRES)
	plan = f.get("plan", "")
	torches = []
	for at: Array in f.get("torches", []):
		torches.append(Vector2(at[0], at[1]))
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
	if "farm" in roads and "door" not in roads:
		roads.append("door")
	# The farm lay elsewhere before 0.13.0. What you had made stays made, so trees that are in the way now are gone.
	for id: String in roads + (["area"] if made else []):
		for tree: Dictionary in _all_in_way(id):
			if KINDLE.key(tree) not in felled:
				felled.append(KINDLE.key(tree))
	woods += 1
	_tell_land()


func store_in(save: Dictionary) -> void:
	var ages := {}
	for k: int in stumps:
		ages[str(k)] = snappedf(stumps[k], 0.1)
	save.farm = {"felled": felled.duplicate(), "stumps": ages, "roads": roads.duplicate(), "paved": paved.duplicate(), "made": made, "house": house, "scarecrow": scarecrow,
		"metres": metres, "plan": plan, "torches": torches.map(func(at: Vector2) -> Array: return [at.x, at.y]), "flowers": flowers.duplicate(), "crate": crate.duplicate(), "plots": plots.duplicate(true),
		"hands": hands.map(func(h: Dictionary) -> int: return h.dex)}


## The land has to know what is gone and what stands in the way.
func _tell_land() -> void:
	version += 1
	KINDLE.set_felled(felled)
	KINDLE.made_roads = roads
	KINDLE.paved = paved
	KINDLE.blocks = []
	if house:
		KINDLE.blocks.append([HOUSE + Vector2(0, -12), 52.0])
		KINDLE.blocks.append([CRATE, 15.0])
	if "mine" in roads:
		KINDLE.blocks.append([KINDLE.STONE_CRATE, 15.0])
	if scarecrow:
		KINDLE.blocks.append([SCARECROW, 8.0])
	for i in TREE_SPOTS.size():
		if plots[BEDS.size() + i].what != "":
			KINDLE.blocks.append([TREE_SPOTS[i], 10.0])
	for at in torches:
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

## What there is to make, in order: "farm", "lane" and "mine" are roads, "area" is the place for the farmhouse.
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
	if "mine" not in roads:
		out.append("mine")
	return out


## The roads you can still pave, as "pave_" and the road. The path to the door goes with the farm road.
func to_pave() -> Array:
	return ["main", "farm", "lane", "mine"].filter(func(id: String) -> bool: return (id == "main" or id in roads) and id not in paved).map(func(id: String) -> String: return "pave_" + id)


## Stones for a whole road.
static func pave_cost(id: String) -> int:
	var far := 0.0
	for one: String in ["farm", "door"] if id == "farm" else [id]:
		var line := KINDLE.middle_of(one)
		for i in line.size() - 1:
			far += line[i].distance_to(line[i + 1])
	return roundi(far / LENGTH_PER_STONE / 5) * 5


func pave(id: String, camp: CAMP) -> Array:
	var cost := {"stone": pave_cost(id)}
	if not can_pay(camp, cost):
		return [false, "It takes %d stones. You have %d." % [cost.stone, camp.count("stone")]]
	pay(camp, cost)
	paved.append(id)
	if id == "farm":
		paved.append("door")
	_tell_land()
	return [true, "A road of stone. You walk faster on it."]


## The trees that must go first.
func in_way(id: String) -> Array:
	return _all_in_way(id).filter(func(t: Dictionary) -> bool: return not KINDLE.is_felled(t))


static func _all_in_way(id: String) -> Array:
	if not _in_way.has(id):
		_in_way[id] = KINDLE.all_trees().filter(func(t: Dictionary) -> bool: return _blocks(id, t.at))
	return _in_way[id]


static func _blocks(id: String, at: Vector2) -> bool:
	if id == "area":
		return AREA.grow(16).has_point(at)
	if not KINDLE.ROADS.has(id):
		return false
	if KINDLE.gap_to_road(id, at) < 38:
		return true
	if id == "lane" and FIELD.grow(14).has_point(at):
		return true
	if id == "mine" and absf(at.x - KINDLE.MINE_X) < 145 and at.y < 318:
		return true
	return FLOWER_SPOTS.any(func(s: Dictionary) -> bool: return s.road == id and s.at.distance_to(at) < 32)


func point_out(id: String) -> void:
	plan = "" if plan == id else id
	version += 1


func fell(tree: Dictionary) -> void:
	felled.append(KINDLE.key(tree))
	stumps[KINDLE.key(tree)] = 0.0
	woods += 1
	_tell_land()


## Whether something you made stands where this tree was.
func built_over(at: Vector2) -> bool:
	return roads.any(func(id: String) -> bool: return _blocks(id, at)) or (made and _blocks("area", at)) \
		or torches.any(func(t: Vector2) -> bool: return t.distance_to(at) < TORCH_ROOM)


## Trees come back where nothing was made. Those pointed out for a road or the farm wait, and so do those beside you.
func _regrow(delta: float, player: Vector2) -> void:
	_stump_wait += delta
	if _stump_wait < 1 or felled.is_empty():
		return
	var back := {}
	for k: int in felled:
		stumps[k] = stumps.get(k, 0.0) + _stump_wait
		if stumps[k] < TREE_BACK:
			continue
		var at := Vector2(k / 10000, k % 10000)
		if built_over(at):
			stumps[k] = 0.0
		elif (plan == "" or not _blocks(plan, at)) and at.distance_to(player) > TREE_ROOM:
			back[k] = true
	_stump_wait = 0.0
	if back.is_empty():
		return
	felled = felled.filter(func(k: int) -> bool: return not back.has(k))
	for k: int in back:
		stumps.erase(k)
	woods += 1
	_tell_land()


func burn(id: String) -> void:
	roads.append(id)
	if id == "farm":
		roads.append("door")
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


# --- Torches: you make them and put them where you like ---

## Where torches burn.
func lit() -> Array[Vector2]:
	return torches


## Why there can't be a torch here, or "".
func no_torch(at: Vector2) -> String:
	if KINDLE.keep_off(at).distance_to(at) > 1 or KINDLE.inside(at).distance_to(at) > 1:
		return "Something is in the way here."
	if torches.any(func(t: Vector2) -> bool: return t.distance_to(at) < TORCH_ROOM):
		return "There is a torch here already."
	if range(plots.size()).any(func(i: int) -> bool: return usable(i) and Rect2(place(i) - Vector2(22, 17), Vector2(44, 34)).has_point(at)):
		return "Something is going to grow here."
	return ""


func put_torch(at: Vector2, camp: CAMP) -> Array:
	var why := no_torch(at)
	if why != "":
		return [false, why]
	camp.add("torch", -1)
	torches.append(at.round())
	_tell_land()
	return [true, "It burns. You have %d more." % camp.count("torch")]


## The nearest torch within reach, or -1.
func torch_at(player: Vector2) -> int:
	var best := -1
	for i in torches.size():
		if player.distance_to(torches[i]) < 28 and (best < 0 or player.distance_to(torches[i]) < player.distance_to(torches[best])):
			best = i
	return best


func take_torch(i: int, camp: CAMP) -> String:
	torches.remove_at(i)
	camp.add("torch", 1)
	_tell_land()
	return "The torch is back in your bag."


func put_scarecrow(camp: CAMP) -> String:
	camp.add("scarecrow", -1)
	scarecrow = true
	_tell_land()
	return "The scarecrow guards the beds. Nobody eats from them now."


# --- Growing ---

static func place(i: int) -> Vector2:
	return BEDS[i] if i < BEDS.size() else TREE_SPOTS[i - BEDS.size()]


static func is_tree(i: int) -> bool:
	return i >= BEDS.size()


func usable(i: int) -> bool:
	return house and (is_tree(i) or "lane" in roads)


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


## Empties a ripe plot. Returns {id: amount}.
func reap(i: int) -> Dictionary:
	var out := {plots[i].what: TREE_YIELD if is_tree(i) else BED_YIELD}
	if double_chance > 0 and dice.randf() < double_chance:
		out[plots[i].what] *= 2
	earned.append("harvest")
	if plots[i].what == "wheat": # what you sowed comes back, that is no find
		out.wheat_seed = 1
	elif dice.randf() < CAMP.SEED_CHANCE:
		out[plots[i].what + "_seed"] = 1
		earned.append("seed")
	if is_tree(i): # it stays, and fruits again after one more cycle
		plots[i].stage = TREE_CYCLES - 1
		plots[i].wet = false
	else:
		plots[i] = _bare()
	version += 1
	return out


## One moment on the farm. Returns what to tell the player, if anything.
func step(delta: float, player: Vector2) -> String:
	_regrow(delta, player)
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
		if p.time < (BEE_CYCLE if bees else CYCLE):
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
		_work(h, delta * BOARD.pace(hearts, h.dex, hurry))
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
		if berry == "wheat": # and sows it again
			crate.wheat_seed -= 1
			plant(h.job, berry)
	else:
		water(h.job)
	h.job = -1


# --- What you can do where you stand ---

func actions(player: Vector2, camp: CAMP, party: Array) -> Array:
	var out := []
	for id: String in ["farm", "lane", "mine"]:
		if id not in roads and (id != "lane" or made) and in_way(id).is_empty() and KINDLE.gap_to_road(id, player) < 40:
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
	if not scarecrow and camp.count("scarecrow") > 0 and "lane" in roads and FIELD.has_point(player):
		out.append({"id": "scarecrow", "label": "Put up the scarecrow"})
	var best := -1
	for i in plots.size():
		var gap := player.distance_to(place(i))
		if usable(i) and gap < BED_REACH + (8 if is_tree(i) else 0) and (best < 0 or gap < player.distance_to(place(best))):
			best = i
	if best >= 0:
		if plots[best].what == "":
			out.append({"id": "plant", "label": "Plant a berry tree" if is_tree(best) else "Sow wheat", "plot": best})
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


## Picking up a torch comes after everything else you could do in the same place.
func torch_action(player: Vector2) -> Array:
	var i := torch_at(player)
	return [] if i < 0 else [{"id": "take", "label": "Take the torch", "torch": i}]


func flower_open(i: int) -> bool:
	return house and i not in flowers and (FLOWER_SPOTS[i].road == "main" or FLOWER_SPOTS[i].road in roads)


func put_flower(i: int, camp: CAMP) -> String:
	camp.add("flower", -1)
	flowers.append(i)
	version += 1
	return "%d of %d flowers. Crops grow %d%% faster." % [flowers.size(), FLOWER_SPOTS.size(), roundi((growth() - 1) * 100)]
