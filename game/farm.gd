extends RefCounted
## The roads and channels you draw, the trees in their way, the farm, and everything that grows there. No drawing.

const FORMS := preload("res://game/forms.gd")
const KINDLE := preload("res://game/kindle.gd")
const CAMP := preload("res://game/camp.gd")
const LURE := preload("res://game/lure.gd")
const BOARD := preload("res://game/board.gd")
const LAYOUT := preload("res://game/layout.gd")
const NETS := preload("res://game/nets.gd")

const BUILDERS := [252, 390] # Treecko and Chimchar
const HOUSE_COST := {"plank": 24}
const DITCH_COST := {"stick": 10, "log": 5} # for one metre
const FENCE_COST := {"stick": 25} # the same (owner, 0.22.0)
const METRE := 58.0
const DITCH_REACH := 39.0 # a bed this near to a channel waters itself
## What goes on a dirt road, and for how many units of road one is enough.
const ROAD_COST := {"wood": ["log", 20.0], "stone": ["stone", 10.0]}
const KINDS := ["dirt", "wood", "stone"] # each is better than the one before

const COMBEE := 415
const TORCH_ROOM := 24.0 # between two torches
const ROAD_ROOM := 44.0 # trees this near to a road have to go
const DITCH_ROOM := 26.0 # channels are twice as wide since 0.22.0 (owner)
const FENCE_ROOM := 17.0

const MOST := {"bed": 8, "hole": 6} # places to grow something (6: owner, 0.22.0; older saves keep the ones they have)
const KEEPS := 10 # seeds to keep a berry plot for one berry (owner, 0.22.0)
const FIRST := 1 # of each, as long as you have no farmhouse (owner, 0.22.0)
const FLOWERS := 10 # you can plant more, but these are the ones that count

const CYCLE := 150.0 # seconds of growing after each watering
const BEE_CYCLE := CYCLE * 0.75 # with a Combee
const TREE_REGROWS := 5 # times that a berry tree fruits again; then it is gone, and the last harvest brings a seed
const TWO_SEEDS := 0.1 # the chance that wheat gives two seeds back instead of one
const BED_CYCLES := 2
const TREE_CYCLES := 3 # the first time; after that one per harvest
const BED_YIELD := 4
const TREE_YIELD := 8
const EATEN_CHANCE := 0.4 # owner, 0.23.0
const GUARD_REACH := 70.0
const FLOWER_GROWTH := 0.05
const FLOWER_GUARD := 0.03
const TRAP_GUARD := 0.1 # less chance that a crop with a trap beside it is eaten (owner, 0.22.0)
const TRAP_LASTS := 5 # crops that it saves before it breaks (owner, 0.23.0)

const TREE_BACK := 960.0 # seconds until a tree you cut has grown again: one day
const TREE_ROOM := 70.0 # not while you stand there

const WORKERS := 4
const WORK_TIME := 2.0
const WORK_SPEED := 62.0
const BED_REACH := 27.0

var plans := {"road": [], "ditch": [], "fence": []} # lines you drew and have not built yet
var felled: Array = [] # KINDLE.key of each tree that was cut down
var stumps := {} # KINDLE.key -> how long ago that tree was cut
var woods := 0 # goes up when a tree goes or comes back
var lines := {} # the roads you made: name -> line
var surface := {} # road -> "wood" or "stone"; the others are dirt
var ditches: Array = [] # channels, as lines
var fences: Array[Dictionary] = [] # {line}. Nobody walks through one
var house := false
var plots: Array[Dictionary] = [] # {kind: "bed" or "hole", at, look, what, stage, wet, time, picked: how often a tree was harvested, trap: how many crops it can still save, or 0 for none, berry: what a berry plot is kept for, or ""}
var looks := {} # key of a building, "road:road1", "ring" or "mountain" -> which design you chose, see LAYOUT.LOOKS
var flowers: Array[Vector2] = []
var flower_looks: Array[int] = [] # the design of each
var crate := {}
var hands: Array[Dictionary] = [] # Pokémon that work here
var torches: Array[Vector2] = [] # where you put them
var torch_looks: Array[int] = []
var nets := NETS.new() # the fishing nets in the river
var double_chance := 0.0 # of a double harvest, from skills.gd
var hearts := {} # from board.gd: these work faster
var bees := false # a Combee of yours makes everything grow faster
var earned := {} # what there is experience for, and how many of it: see skills.gd
var version := 0 # goes up when something looks different
var dice := RandomNumberGenerator.new()

var _stump_wait := 0.0
var _watered := {} # the beds beside a channel
var _in_way := {} # "road" or "ditch" -> every tree that stands or stood in the way of that plan


func load_from(save: Dictionary) -> void:
	var f: Dictionary = save.farm
	felled = f.get("felled", []).map(func(k: float) -> int: return int(k))
	var ages: Dictionary = f.get("stumps", {})
	stumps = {}
	for k: int in felled:
		stumps[k] = float(ages.get(str(k), 0))
	lines = {}
	surface = {}
	for r: Dictionary in f.get("roads", []):
		lines[r.id] = _line(r.line)
		if r.kind in ROAD_COST:
			surface[r.id] = r.kind
	ditches = f.get("ditches", []).map(_line)
	fences = []
	for one: Dictionary in f.get("fences", []):
		fences.append({"line": _line(one.line)})
	plans = {"road": [], "ditch": [], "fence": []}
	for kind: String in plans:
		plans[kind] = f.get("plans", {}).get(kind, []).map(_line)
	_in_way = {}
	house = f.get("house", false)
	torches = []
	torch_looks = []
	for at: Array in f.get("torches", []):
		torches.append(Vector2(at[0], at[1]))
		torch_looks.append(int(at[2]) if at.size() > 2 else 0)
	nets.load_from(f.get("nets", []))
	flowers = []
	flower_looks = []
	for at: Array in f.get("flowers", []):
		flowers.append(Vector2(at[0], at[1]))
		flower_looks.append(int(at[2]) if at.size() > 2 else 0)
	crate = {}
	for id: String in f.get("crate", {}):
		crate[id] = int(f.crate[id])
	plots = []
	for p: Dictionary in f.get("plots", []):
		plots.append({"kind": p.kind, "at": Vector2(p.at[0], p.at[1]), "look": int(p.get("look", 0)), "picked": int(p.get("picked", 0)), "what": p.what, "stage": int(p.stage), "wet": p.wet, "time": float(p.time), "trap": _trap(p.get("trap", 0)), "berry": p.get("berry", "")})
	looks = {}
	for key: String in f.get("looks", {}):
		looks[key] = int(f.looks[key])
	hands = []
	for dex: float in f.get("hands", []):
		_hire(int(dex))
	tell_land()
	# A tree that is where you made something, from an older save, is gone.
	for tree: Dictionary in KINDLE.all_trees():
		if not KINDLE.is_felled(tree) and built_over(tree.at, 12.0, false):
			felled.append(KINDLE.key(tree))
	woods += 1
	tell_land()


## Until 0.23.0 a trap was there or not.
static func _trap(saved: Variant) -> int:
	return (TRAP_LASTS if saved else 0) if saved is bool else clampi(int(saved), 0, TRAP_LASTS)


static func _line(points: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p: Array in points:
		out.append(Vector2(p[0], p[1]))
	return out


static func _flat(line: PackedVector2Array) -> Array:
	return Array(line).map(func(p: Vector2) -> Array: return [snappedf(p.x, 0.1), snappedf(p.y, 0.1)])


func store_in(save: Dictionary) -> void:
	var ages := {}
	for k: int in stumps:
		ages[str(k)] = snappedf(stumps[k], 0.1)
	var roads := []
	for id: String in lines:
		roads.append({"id": id, "kind": surface.get(id, "dirt"), "line": _flat(lines[id])})

	save.farm = {"felled": felled.duplicate(), "stumps": ages, "roads": roads, "ditches": ditches.map(_flat),
		"fences": fences.map(func(one: Dictionary) -> Dictionary: return {"line": _flat(one.line)}),
		"plans": {"road": plans.road.map(_flat), "ditch": plans.ditch.map(_flat), "fence": plans.fence.map(_flat)}, "house": house,
		"torches": range(torches.size()).map(func(i: int) -> Array: return [torches[i].x, torches[i].y, torch_look(i)]), "nets": nets.to_save(), "flowers": range(flowers.size()).map(func(i: int) -> Array: return [flowers[i].x, flowers[i].y, flower_look(i)]), "crate": crate.duplicate(),
		"looks": looks.duplicate(),
		"plots": plots.map(func(p: Dictionary) -> Dictionary: return {"kind": p.kind, "at": [p.at.x, p.at.y], "look": p.look, "picked": p.picked, "what": p.what, "stage": p.stage, "wet": p.wet, "time": p.time, "trap": p.trap, "berry": p.berry}),
		"hands": hands.map(func(h: Dictionary) -> int: return h.dex)}


## The land has to know what is gone and what stands in the way.
func tell_land() -> void:
	version += 1
	KINDLE.set_felled(felled)
	KINDLE.set_roads(lines, surface)
	KINDLE.blocks = []
	KINDLE.set_walls(fences.map(func(one: Dictionary) -> PackedVector2Array: return one.line))
	_watered = {}
	for i in plots.size():
		if plots[i].kind == "hole" and plots[i].what != "":
			KINDLE.blocks.append([plots[i].at, 10.0])
		if plots[i].kind == "bed" and ditches.any(func(line: PackedVector2Array) -> bool: return KINDLE.gap_to_line(line, plots[i].at) < DITCH_REACH):
			_watered[i] = true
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


# --- Plans: lines you drew. See draft.gd ---

func add_plan(kind: String, line: PackedVector2Array) -> void:
	plans[kind].append(line)
	_in_way.erase(kind)
	version += 1


func undo_plan(kind: String) -> void:
	plans[kind].pop_back()
	_in_way.erase(kind)
	version += 1


func cancel_plan(kind: String) -> void:
	plans[kind] = []
	_in_way.erase(kind)
	version += 1


## The trees that must go first.
func in_way(kind: String) -> Array:
	if not _in_way.has(kind):
		_in_way[kind] = KINDLE.all_trees().filter(func(t: Dictionary) -> bool: return _planned(kind, t.at))
	return _in_way[kind].filter(func(t: Dictionary) -> bool: return not KINDLE.is_felled(t))


func _planned(kind: String, at: Vector2) -> bool:
	return plans[kind].any(func(line: PackedVector2Array) -> bool: return KINDLE.gap_to_line(line, at) < {"road": ROAD_ROOM, "ditch": DITCH_ROOM, "fence": FENCE_ROOM}[kind])


func plan_length(kind: String) -> float:
	return plans[kind].reduce(func(sum: float, line: PackedVector2Array) -> float: return sum + KINDLE.length_of(line), 0.0)


## Why the planned roads can't be made yet, or "".
func road_needs(party: Array) -> String:
	if plans.road.is_empty():
		return "Draw a road first."
	var left := in_way("road").size()
	if left > 0:
		return "%d tree%s in the way. A grass Pokémon can cut them." % [left, " is" if left == 1 else "s are"]
	if not one_of(party, LURE.FIRE):
		return "You need a fire Pokémon in your party to burn a path."
	return ""


func build_roads() -> void:
	for line: PackedVector2Array in plans.road:
		var n := 1
		while lines.has("road%d" % n):
			n += 1
		lines["road%d" % n] = line
	cancel_plan("road")
	tell_land()


## The road you stand on or beside, or "".
func road_at(p: Vector2) -> String:
	var best := ""
	var gap := KINDLE.ROAD_HALF + 10
	for id: String in lines:
		var far := KINDLE.gap_to_road(id, p)
		if far < gap:
			gap = far
			best = id
	return best


## What a whole road of wood or stone takes.
func cost_of(id: String, kind: String) -> Dictionary:
	var goes: Array = ROAD_COST[kind]
	return {goes[0]: maxi(roundi(KINDLE.length_of(KINDLE.road_line(id)) / goes[1]), 1)}


## A road goes up one step at a time: dirt, wood, stone.
func can_lay(id: String, kind: String) -> bool:
	return id != "" and KINDS.find(kind) == KINDS.find(surface.get(id, "dirt")) + 1


func lay(id: String, kind: String, camp: CAMP) -> Array:
	if id == "":
		return [false, "Stand on a road first."]
	if not can_lay(id, kind):
		return [false, "First wood, then stone." if kind == "stone" and not surface.has(id) else "This road is that good already."]
	var cost := cost_of(id, kind)
	if not can_pay(camp, cost):
		var what: String = cost.keys()[0]
		return [false, "It takes %d %s. You have %d." % [cost[what], CAMP.ITEMS[what].name.to_lower(), camp.count(what)]]
	pay(camp, cost)
	surface[id] = kind
	tell_land()
	return [true, "A wooden road. You walk faster on it." if kind == "wood" else "A road of stone. Nothing is faster to walk on."]


## What lies on it goes back into your bag, and the grass grows again.
func remove_road(id: String, camp: CAMP) -> Array:
	if not lines.has(id):
		return [false, "There is no road here."]
	if surface.has(id):
		for kind: String in KINDS.slice(1, KINDS.find(surface[id]) + 1): # the wood lies under the stone
			var back := cost_of(id, kind)
			for what: String in back:
				camp.add(what, back[what])
	lines.erase(id)
	surface.erase(id)
	looks.erase("road:" + id)
	tell_land()
	return [true, "The road is gone. Grass grows here again."]


# --- Trees ---

func fell(tree: Dictionary) -> void:
	felled.append(KINDLE.key(tree))
	stumps[KINDLE.key(tree)] = 0.0
	woods += 1
	tell_land()


## Whether something you made stands where this tree was.
func built_over(at: Vector2, room := 20.0, with_torches := true) -> bool:
	if lines.keys().any(func(id: String) -> bool: return KINDLE.gap_to_road(id, at) < ROAD_ROOM):
		return true
	if ditches.any(func(line: PackedVector2Array) -> bool: return KINDLE.gap_to_line(line, at) < DITCH_ROOM):
		return true
	if fences.any(func(one: Dictionary) -> bool: return KINDLE.gap_to_line(one.line, at) < FENCE_ROOM):
		return true
	var all := LAYOUT.everything(self)
	return all.keys().any(func(key: String) -> bool:
		if LAYOUT.kind(key) == "torch":
			return with_torches and all[key].distance_to(at) < TORCH_ROOM
		return LAYOUT.box(key, all[key]).grow(room).has_point(at))


## Trees come back where nothing was made. Those in the way of a plan wait, and so do those beside you.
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
		elif not plans.keys().any(func(kind: String) -> bool: return _planned(kind, at)) and at.distance_to(player) > TREE_ROOM:
			back[k] = true
	_stump_wait = 0.0
	if back.is_empty():
		return
	felled = felled.filter(func(k: int) -> bool: return not back.has(k))
	for k: int in back:
		stumps.erase(k)
	woods += 1
	tell_land()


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


func raise_house(camp: CAMP, at: Vector2 = KINDLE.SPOTS.house) -> void:
	pay(camp, HOUSE_COST)
	house = true
	LAYOUT.put("house", at, self)


func metres(kind := "ditch") -> int:
	return maxi(ceili(plan_length(kind) / METRE), 1)


func ditch_cost() -> Dictionary:
	var out := {}
	for id: String in DITCH_COST:
		out[id] = DITCH_COST[id] * metres()
	return out


## Every planned piece has to get its water from the river, a channel, or another piece that does.
func _flows() -> bool:
	var dry: Array = plans.ditch.duplicate()
	var wet := ditches.duplicate()
	var found := true
	while found and not dry.is_empty():
		found = false
		for line: PackedVector2Array in dry.duplicate():
			var ends := [line[0], line[-1]]
			var reached: bool = ends.any(func(p: Vector2) -> bool: return KINDLE.river_gap(p) < 8 or wet.any(func(w: PackedVector2Array) -> bool: return KINDLE.gap_to_line(w, p) < 8)) \
				or wet.any(func(w: PackedVector2Array) -> bool: return minf(KINDLE.gap_to_line(line, w[0]), KINDLE.gap_to_line(line, w[-1])) < 8)
			if reached:
				wet.append(line)
				dry.erase(line)
				found = true
	return dry.is_empty()


func dig(camp: CAMP, party: Array) -> Array:
	if plans.ditch.is_empty():
		return [false, "Draw the channel first."]
	if not _flows():
		return [false, "The water has to come from somewhere. Start at the river or at another channel."]
	var left := in_way("ditch").size()
	if left > 0:
		return [false, "%d tree%s in the way." % [left, " is" if left == 1 else "s are"]]
	if not one_of(everyone(party), BUILDERS):
		return [false, "You need a Treecko or a Chimchar to help you build."]
	var cost := ditch_cost()
	if not can_pay(camp, cost):
		return [false, "%d metres take %d sticks and %d logs. You have %d and %d." % [metres(), cost.stick, cost.log, camp.count("stick"), camp.count("log")]]
	pay(camp, cost)
	ditches.append_array(plans.ditch)
	cancel_plan("ditch")
	tell_land()
	return [true, "Water runs into the channel. The fields beside it never get thirsty."]


## The channel you stand beside, or -1.
func ditch_at(p: Vector2) -> int:
	for i in ditches.size():
		if KINDLE.gap_to_line(ditches[i], p) < 28:
			return i
	return -1


## You get back what went into the whole metres of it.
func fill_ditch(i: int, camp: CAMP) -> Array:
	var long := floori(KINDLE.length_of(ditches[i]) / METRE)
	for id: String in DITCH_COST:
		camp.add(id, DITCH_COST[id] * long)
	ditches.remove_at(i)
	tell_land()
	return [true, "The channel is filled in. %d sticks and %d logs back." % [DITCH_COST.stick * long, DITCH_COST.log * long]]


# --- Fences ---

## What a length of fence takes, in whole metres.
static func fence_cost(far: float) -> Dictionary:
	return {"stick": FENCE_COST.stick * maxi(ceili(far / METRE), 1)}


## Why the planned fence can't be built yet, or "".
func fence_needs(camp: CAMP) -> String:
	if plans.fence.is_empty():
		return "Draw the fence first."
	var left := in_way("fence").size()
	if left > 0:
		return "%d tree%s in the way." % [left, " is" if left == 1 else "s are"]
	var cost := fence_cost(plan_length("fence"))
	if not can_pay(camp, cost):
		return "%d metres take %d sticks. You have %d." % [metres("fence"), cost.stick, camp.count("stick")]
	return ""


func build_fence(camp: CAMP) -> Array:
	var why := fence_needs(camp)
	if why != "":
		return [false, why]
	pay(camp, fence_cost(plan_length("fence")))
	for line: PackedVector2Array in plans.fence:
		fences.append({"line": line})
	cancel_plan("fence")
	tell_land()
	return [true, "The fence stands. Nobody walks through it."]


## The fence at a point, or -1. You point at the thing, not only at its foot.
func fence_at(p: Vector2) -> int:
	for i in fences.size():
		if minf(KINDLE.gap_to_line(fences[i].line, p), KINDLE.gap_to_line(fences[i].line, p + Vector2(0, 12))) < 10:
			return i
	return -1


## You get back what went into the whole metres of it.
func remove_fence(i: int, camp: CAMP) -> String:
	var back: int = FENCE_COST.stick * floori(KINDLE.length_of(fences[i].line) / METRE)
	camp.add("stick", back)
	fences.remove_at(i)
	tell_land()
	return "The fence is gone. %d sticks back." % back


# --- Torches and flowers ---

## Where torches burn.
func lit() -> Array[Vector2]:
	return torches


## Why there can't be a torch here, or "".
func no_torch(at: Vector2) -> String:
	if KINDLE.keep_off(at).distance_to(at) > 1 or KINDLE.inside(at).distance_to(at) > 1:
		return "Something is in the way here."
	if torches.any(func(t: Vector2) -> bool: return t.distance_to(at) < TORCH_ROOM):
		return "There is a torch here already."
	if plots.any(func(p: Dictionary) -> bool: return Rect2(p.at - Vector2(22, 17), Vector2(44, 34)).has_point(at)):
		return "Something is going to grow here."
	return ""


func put_torch(at: Vector2, camp: CAMP, look := 0) -> Array:
	var why := no_torch(at)
	if why != "":
		return [false, why]
	camp.add("torch", -1)
	torches.append(at.round())
	torch_looks.resize(torches.size())
	torch_looks[-1] = look
	tell_land()
	return [true, "It burns. You have %d more." % camp.count("torch")]


## The nearest torch within reach, or -1.
func torch_at(player: Vector2) -> int:
	var best := -1
	for i in torches.size():
		if player.distance_to(torches[i]) < 28 and (best < 0 or player.distance_to(torches[i]) < player.distance_to(torches[best])):
			best = i
	return best


func torch_look(i: int) -> int:
	return torch_looks[i] if i < torch_looks.size() else 0


func take_torch(i: int, camp: CAMP) -> String:
	torches.remove_at(i)
	if i < torch_looks.size():
		torch_looks.remove_at(i)
	camp.add("torch", 1)
	tell_land()
	return "The torch is back in your bag."


func put_flower(at: Vector2, camp: CAMP, look := 0) -> String:
	camp.add("flower", -1)
	flowers.append(at.round())
	flower_looks.append(look)
	tell_land()
	if flowers.size() > FLOWERS:
		return "%d flower beds. The first %d help the farm, the rest are for show." % [flowers.size(), FLOWERS]
	return "%d flower bed%s. Crops grow %d%% faster." % [flowers.size(), "" if flowers.size() == 1 else "s", roundi((growth() - 1) * 100)]


func flower_look(i: int) -> int:
	return flower_looks[i] if i < flower_looks.size() else 0


## The flowers that count for the farm and for the bee.
func blooming() -> int:
	return mini(flowers.size(), FLOWERS)


func remove_flower(i: int, camp: CAMP) -> String:
	flowers.remove_at(i)
	if i < flower_looks.size():
		flower_looks.remove_at(i)
	camp.add("flower", 1)
	tell_land()
	return "The flower bed is gone. Its seed is back in your bag."


# --- Designs ---

## Which design something has. `model` is what it is now: your house is a cottage first and then a stone house.
func look_of(key: String, model: String) -> int:
	var chosen: int = looks.get(key, 0)
	if key.begins_with("bed:") or key.begins_with("hole:"):
		chosen = plots[LAYOUT.number(key)].look
	elif key.begins_with("flower:"):
		chosen = flower_look(LAYOUT.number(key))
	elif key.begins_with("torch:"):
		chosen = torch_look(LAYOUT.number(key))
	elif key.begins_with("net:"):
		chosen = nets.all[LAYOUT.number(key)].look
	return clampi(chosen, 0, LAYOUT.looks(model) - 1)


func set_look(key: String, look: int) -> void:
	if key.begins_with("bed:") or key.begins_with("hole:"):
		plots[LAYOUT.number(key)].look = look
	elif key.begins_with("torch:"):
		torch_looks.resize(torches.size())
		torch_looks[LAYOUT.number(key)] = look
	elif key.begins_with("net:"):
		nets.all[LAYOUT.number(key)].look = look
	elif key.begins_with("flower:"):
		flower_looks.resize(flowers.size())
		flower_looks[LAYOUT.number(key)] = look
	else:
		looks[key] = look
	version += 1


## Half of what it took to build, rounded up.
static func half(cost: Dictionary) -> Dictionary:
	var out := {}
	for id: String in cost:
		out[id] = ceili(cost[id] / 2.0)
	return out


# --- Growing ---

func how_many_plots(kind: String) -> int:
	return plots.filter(func(p: Dictionary) -> bool: return p.kind == kind).size()


## How many there can be of a kind: one without a farmhouse.
func most(kind: String) -> int:
	return MOST[kind] if house else FIRST


func add_plot(kind: String, at: Vector2, look := 0) -> void:
	plots.append({"kind": kind, "at": at.round(), "look": look, "picked": 0, "what": "", "stage": 0, "wet": false, "time": 0.0, "trap": 0, "berry": ""})
	tell_land()


## The whole field or berry plot goes. What grew on it comes back as a seed, and a ripe harvest too.
func remove_plot(i: int, camp: CAMP) -> String:
	var name := "berry plot" if is_tree(i) else "crop field"
	var back := ""
	if plots[i].what != "" or plots[i].berry != "":
		var got := {plots[i].berry + "_seed": KEEPS} if plots[i].berry != "" else {plots[i].what + "_seed": 1}
		if ripe(i):
			got[plots[i].what] = TREE_YIELD if is_tree(i) else BED_YIELD
		for id: String in got:
			camp.add(id, got[id])
		back = " What grew there is in your bag."
	if plots[i].trap == TRAP_LASTS: # one that was never needed is as good as new
		camp.add("trap", 1)
	plots.remove_at(i)
	for h in hands: # the numbers of the others changed
		h.job = -1
		h.time = 0.0
	tell_land()
	return "The %s is gone.%s" % [name, back]


## Takes away what grows there.
func clear_plot(i: int) -> void:
	plots[i].merge({"what": "", "stage": 0, "wet": false, "time": 0.0, "picked": 0}, true)


func place(i: int) -> Vector2:
	return plots[i].at


func is_tree(i: int) -> bool:
	return plots[i].kind == "hole"


func ripe(i: int) -> bool:
	return plots[i].what != "" and plots[i].stage >= (TREE_CYCLES if is_tree(i) else BED_CYCLES)


func thirsty(i: int) -> bool:
	return plots[i].what != "" and not plots[i].wet and not ripe(i) and not irrigated(i)


func irrigated(i: int) -> bool:
	return _watered.has(i)


## That a crop is gone when it ripens while you are away. `i` is the field, or -1 for one without a trap.
func eaten_chance(i := -1) -> float:
	return maxf(EATEN_CHANCE - FLOWER_GUARD * blooming() - (TRAP_GUARD if i >= 0 and plots[i].trap > 0 else 0.0), 0)


## The crop field within reach that has no trap yet, or -1.
func untrapped_at(player: Vector2) -> int:
	var i := plot_at(player)
	return i if i >= 0 and not is_tree(i) and plots[i].trap == 0 else -1


func set_trap(i: int, camp: CAMP) -> String:
	camp.add("trap", -1)
	plots[i].trap = TRAP_LASTS
	version += 1
	return "A trap stands beside the field. Crops here get eaten %d%% of the time now." % roundi(eaten_chance(i) * 100)


## What the berry plot within reach can be kept for: {plot, berry}, or {}. It is the tree that grows there, or on an empty
## one the berry that you have most seeds of.
func to_keep(player: Vector2, camp: CAMP) -> Dictionary:
	var i := plot_at(player)
	if i < 0 or not is_tree(i) or plots[i].berry != "":
		return {}
	var berry: String = plots[i].what
	if berry == "":
		for one: String in CAMP.BERRIES:
			if berry == "" or camp.count(one + "_seed") > camp.count(berry + "_seed"):
				berry = one
	return {"plot": i, "berry": berry} if camp.count(berry + "_seed") >= KEEPS else {}


## From now on only this berry grows there, and it can be planted again without a seed: by you, or by a grass Pokémon.
func keep_for(i: int, berry: String, camp: CAMP) -> String:
	camp.add(berry + "_seed", -KEEPS)
	plots[i].berry = berry
	if plots[i].what == "":
		plant(i, berry)
	version += 1
	return "This plot is for %s now. Planting again takes no seed." % CAMP.ITEMS[berry].name


func growth() -> float:
	return 1 + FLOWER_GROWTH * blooming()


func plant(i: int, berry: String) -> void:
	clear_plot(i)
	plots[i].what = berry
	if is_tree(i):
		tell_land()
	version += 1


func water(i: int) -> void:
	plots[i].wet = true
	version += 1


## How often a berry tree will still fruit after this harvest.
func fruits_left(i: int) -> int:
	return TREE_REGROWS - plots[i].picked


## Empties a ripe plot. Returns {id: amount}.
func reap(i: int) -> Dictionary:
	var last := is_tree(i) and fruits_left(i) <= 0
	var out := {plots[i].what: TREE_YIELD if is_tree(i) else BED_YIELD}
	if double_chance > 0 and dice.randf() < double_chance:
		out[plots[i].what] *= 2
	earned.harvest = earned.get("harvest", 0) + out[plots[i].what]
	if plots[i].what == "wheat": # what you sowed comes back, that is no find. A second one is
		out.wheat_seed = 1
		if dice.randf() < TWO_SEEDS:
			out.wheat_seed = 2
			earned.seed = earned.get("seed", 0) + 1
	elif last or dice.randf() < CAMP.SEED_CHANCE:
		out[plots[i].what + "_seed"] = 1
		earned.seed = earned.get("seed", 0) + 1
	if is_tree(i) and not last: # it stays, and fruits again after one more cycle
		plots[i].stage = TREE_CYCLES - 1
		plots[i].wet = false
		plots[i].picked += 1
	else:
		clear_plot(i)
		if last:
			tell_land()
	version += 1
	return out


## One moment on the farm. Returns what to tell the player, if anything.
func step(delta: float, player: Vector2) -> String:
	_regrow(delta, player)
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
		if ripe(i) and not is_tree(i) and player.distance_to(place(i)) > GUARD_REACH:
			var roll := dice.randf()
			if roll < eaten_chance(i):
				clear_plot(i)
				words = "Something ate the crop on one of your fields."
			elif roll < eaten_chance(): # only the trap stopped it
				p.trap -= 1
				words = "A trap saved your crop, and broke. It did that %d times." % TRAP_LASTS if p.trap == 0 else "A trap saved your crop. It can do that %d more time%s." % [p.trap, "" if p.trap == 1 else "s"]
	for h in hands:
		_work(h, delta * BOARD.pace(hearts, h.dex))
	return words


# --- Pokémon at work ---

static func can_work(dex: int) -> bool:
	return dex in LURE.GRASS or dex in LURE.WATER


func _hire(dex: int) -> void:
	hands.append({"dex": dex, "at": KINDLE.spot("house") + Vector2(-36 + hands.size() * 24, 32), "heading": Vector2.DOWN, "moving": false, "job": -1, "time": 0.0})


## Sends one from the party to the farm, or back. `which` counts the ones at the farm first, then the party's.
func assign(which: int, party: Array) -> Array:
	if which < hands.size():
		party.append(hands[which].dex)
		var name: String = FORMS.name_of(hands[which].dex)
		hands.remove_at(which)
		version += 1
		return [true, name + " is back in your party."]
	var dex: int = eligible(party)[which - hands.size()]
	if hands.size() >= WORKERS:
		return [false, "There is room for %d at the farmhouse." % WORKERS]
	party.erase(dex)
	_hire(dex)
	version += 1
	return [true, FORMS.name_of(dex) + (" harvests for you now." if dex in LURE.GRASS else " waters for you now.")]


static func eligible(party: Array) -> Array:
	return party.filter(can_work)


## Whether a grass Pokémon has something to do there: a harvest, or a tree to plant again where you keep the plot for it.
func _calls(i: int) -> bool:
	return ripe(i) or plots[i].what == "" and plots[i].berry != ""


func _work(h: Dictionary, delta: float) -> void:
	h.moving = false
	var harvests: bool = h.dex in LURE.GRASS
	if h.job >= 0 and not (_calls(h.job) if harvests else thirsty(h.job)):
		h.job = -1 # someone else did it
	if h.job < 0:
		h.time = 0.0
		for i in plots.size():
			if (_calls(i) if harvests else thirsty(i)) and not hands.any(func(o: Dictionary) -> bool: return o.job == i):
				h.job = i
				break
	var spot: Vector2 = KINDLE.spot("house") + Vector2(-36 + hands.find(h) * 24, 32) if h.job < 0 else place(h.job) + Vector2(0, 13)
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
	if harvests and not ripe(h.job):
		plant(h.job, plots[h.job].berry)
	elif harvests:
		var got := reap(h.job)
		for id: String in got:
			crate[id] = crate.get(id, 0) + got[id]
		if not is_tree(h.job): # and sows it again
			crate.wheat_seed -= 1
			plant(h.job, "wheat")
	else:
		water(h.job)
	h.job = -1


# --- What you can do where you stand ---

## The field or berry plot within reach, or -1.
func plot_at(player: Vector2) -> int:
	var best := -1
	for i in plots.size():
		var gap := player.distance_to(place(i))
		if gap < BED_REACH + (8 if is_tree(i) else 0) and (best < 0 or gap < player.distance_to(place(best))):
			best = i
	return best


func actions(player: Vector2, _camp: CAMP, _party: Array) -> Array:
	var out := []
	if not plans.road.is_empty() and in_way("road").is_empty() and plans.road.any(func(line: PackedVector2Array) -> bool: return KINDLE.gap_to_line(line, player) < 40):
		out.append({"id": "burn", "label": "Build the road"})
	if house and player.distance_to(KINDLE.spot("crate")) < 38:
		out.append({"id": "crate", "label": "Open the crate"})
	elif house and player.distance_to(KINDLE.spot("house") + Vector2(0, 14)) < 66:
		out.append({"id": "house", "label": "Farmhouse"})
	var best := plot_at(player)
	if best >= 0:
		if plots[best].what == "":
			out.append({"id": "plant", "label": "Plant a berry tree" if is_tree(best) else "Sow wheat", "plot": best})
		elif ripe(best):
			out.append({"id": "reap", "label": "Harvest", "plot": best})
		elif thirsty(best):
			out.append({"id": "water", "label": "Water", "plot": best})
	return out


## Picking up a torch comes after everything else you could do in the same place.
func torch_action(player: Vector2) -> Array:
	var i := torch_at(player)
	return [] if i < 0 else [{"id": "take", "label": "Take the torch", "torch": i}]
