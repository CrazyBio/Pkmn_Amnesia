extends RefCounted
## The save lives in user://, apart from game content, so updates never touch it.
## It has its own file name: the old dungeon prototype wrote save.json, and that one is left alone.

const VERSION := 8 # 8 knows the dojo, potential and learned attacks; what older saves lack is filled in where it is read
const SKY := preload("res://game/sky.gd")
const KINDLE := preload("res://game/kindle.gd")
const FARM := preload("res://game/farm.gd")
const MARKET := preload("res://game/market.gd")
const FILE := "user://amnesia.json"


## Where everything lay before version 5, when the places were fixed.
const OLD_ROADS := {
	"farm": [Vector2(945, 574), Vector2(947, 640), Vector2(950, 712), Vector2(978, 762), Vector2(1036, 778), Vector2(1125, 780), Vector2(1215, 779), Vector2(1292, 778)],
	"door": [Vector2(1125, 780), Vector2(1124, 725), Vector2(1125, 672)], # came with the farm road
	"lane": [Vector2(950, 712), Vector2(944, 790), Vector2(945, 880), Vector2(962, 965), Vector2(1015, 1006), Vector2(1110, 1012), Vector2(1220, 1012), Vector2(1322, 1010)],
	"mine": [Vector2(702, 505), Vector2(694, 425), Vector2(716, 340), Vector2(706, 262), Vector2(700, 196)],
}
const OLD_BEDS := [
	Vector2(1262, 870), Vector2(1262, 928), Vector2(1204, 870), Vector2(1204, 928),
	Vector2(1146, 870), Vector2(1146, 928), Vector2(1088, 870), Vector2(1088, 928),
]
const OLD_HOLES := [
	Vector2(1004, 668), Vector2(1059, 676), Vector2(1004, 738), Vector2(1062, 742),
	Vector2(1222, 652), Vector2(1272, 660), Vector2(1196, 740), Vector2(1256, 736),
]
const OLD_FLOWERS := [
	Vector2(800, 614), Vector2(845, 545), Vector2(1000, 594), Vector2(1110, 506), Vector2(919, 640),
	Vector2(921, 700), Vector2(1060, 804), Vector2(917, 830), Vector2(1110, 1040), Vector2(1230, 1040),
]
const OLD_DITCH_Y := 899.0
const BREAD_BACK := {"wheat": 6, "oran": 2}
const SCARECROW_BACK := {"stick": 5, "plank": 2} # what it was made of


static func fresh() -> Dictionary:
	return {"version": VERSION, "name": "", "friends": [], "bag": {}, "sticks": 0, "stick_time": 0.0, "bowls": [], "farm": {}, "birdhouse": false, "birds": [], "book": false,
		"spots": {"bag": _flat(KINDLE.SPOTS.bag), "stones": _flat(KINDLE.SPOTS.stones)},
		"skills": {}, "home": {}, "mine": {}, "town": {}, "board": {}, "growth": {}, "market": {}, "nursery": {}, "loom": {}, "honey": {}, "dojo": {}, "hours": SKY.START}


static func read(path := FILE) -> Dictionary:
	for candidate: String in [path, path + ".bak"]:
		if not FileAccess.file_exists(candidate):
			continue
		var json := JSON.new() # unlike parse_string, this stays quiet about a damaged file
		if json.parse(FileAccess.get_file_as_string(candidate)) != OK:
			continue
		var data: Variant = json.data
		if data is Dictionary and data.get("name") is String:
			return migrate(data)
	return fresh()


## Upgrade old saves here, one version at a time, whenever VERSION goes up.
static func migrate(data: Dictionary) -> Dictionary:
	if data.has("bowl"): # version 1 knew one bowl, and one kind of berry seed
		if data.bowl != "none":
			data.bowls = [{"food": data.bowl, "meal": data.get("meal", 1)}]
		data.erase("bowl")
		data.erase("meal")
	for bag: Dictionary in [data.get("bag", {}), data.get("farm", {}).get("crate", {})]:
		for i in int(bag.get("seed", 0)):
			var id: String = ["oran_seed", "cheri_seed", "lum_seed"][i % 3]
			bag[id] = bag.get(id, 0) + 1
		bag.erase("seed")
	if data.get("version", 1) == 2 and data.get("bag", {}).has("wheat"): # there it meant the seeds
		data.bag.wheat_seed = data.bag.wheat
		data.bag.erase("wheat")
	if data.get("farm", {}).get("torches") is Dictionary: # they stood in fixed places; now you put them down yourself
		var lit := 0
		for road: String in data.farm.torches:
			lit += int(data.farm.torches[road])
		data.farm.torches = []
		if lit > 0:
			data.bag.torch = data.bag.get("torch", 0) + lit
	if data.get("version", 1) < 5:
		_set_free(data)
	if data.get("version", 1) < 6:
		_give_back(data)
	if data.get("version", 1) < 7:
		_no_bread(data)
	data.merge(fresh())
	data.version = VERSION
	data.friends = data.friends.map(func(dex: float) -> int: return int(dex)) # JSON only knows floats
	return data


## Version 6 took the first road away, and made Meowth's upgrades for one Pokémon each. What they cost comes back.
static func _give_back(data: Dictionary) -> void:
	var farm: Dictionary = data.get("farm", {})
	var first: Array = farm.get("roads", []).filter(func(road: Variant) -> bool: return road is Dictionary and road.id == "main")
	if not first.is_empty():
		farm.roads = farm.roads.filter(func(road: Dictionary) -> bool: return road.id != "main")
		var far := 0.0
		for x in range(838, int(KINDLE.ROAD_END) - 11, 12):
			far += Vector2(x, KINDLE.road_y(x)).distance_to(Vector2(x + 12, KINDLE.road_y(x + 12)))
		var bag: Dictionary = data.get("bag", {})
		for kind: String in FARM.KINDS.slice(1, FARM.KINDS.find(first[0].kind) + 1):
			var goes: Array = FARM.ROAD_COST[kind]
			bag[goes[0]] = bag.get(goes[0], 0) + roundi(far / goes[1])
		data.bag = bag
	var market: Dictionary = data.get("market", {})
	for id: String in MARKET.UPGRADES:
		if market.has(id):
			market.coins = market.get("coins", 0) + MARKET.worth(int(market[id]))
			market.erase(id)


## Version 7 has no Berry Bread: what went into each loaf comes back.
static func _no_bread(data: Dictionary) -> void:
	for bag: Variant in [data.get("bag"), data.get("home", {}).get("chest"), data.get("town", {}).get("pantry")]:
		if bag is Dictionary and bag.has("bread"):
			for id: String in BREAD_BACK:
				bag[id] = bag.get(id, 0) + BREAD_BACK[id] * int(bag.bread)
			bag.erase("bread")


static func _flat(p: Vector2) -> Array:
	return [snappedf(p.x, 0.1), snappedf(p.y, 0.1)]


## Before version 5 a save only said what was built. Now it says where, so that an old town stays as it was.
static func _set_free(data: Dictionary) -> void:
	var f: Dictionary = data.get("farm", {})
	var stands := ["stones"]
	stands.append_array(["home", "table", "chest"] if int(data.get("home", {}).get("stage", 0)) > 0 else ["bag"])
	for i in data.get("bowls", []).size():
		stands.append("bowl%d" % i)
	if data.get("birdhouse", false):
		stands.append("birdhouse")
	stands.append_array(data.get("town", {}).get("built", []))
	if f.get("house", false):
		stands.append_array(["house", "crate"])
	data.spots = {}
	for id: String in stands:
		if KINDLE.SPOTS.has(id):
			data.spots[id] = _flat(KINDLE.SPOTS[id])
	# Nobody needs a scarecrow any more: you get back what it was made of.
	var bag: Dictionary = data.get("bag", {})
	var chest: Dictionary = data.get("home", {}).get("chest", {})
	var straw := int(f.get("scarecrow", false)) + int(bag.get("scarecrow", 0)) + int(chest.get("scarecrow", 0))
	bag.erase("scarecrow")
	chest.erase("scarecrow")
	if straw > 0:
		for id: String in SCARECROW_BACK:
			bag[id] = bag.get(id, 0) + SCARECROW_BACK[id] * straw
		data.bag = bag
	if f.is_empty():
		return
	var had: Array = f.get("roads", []).duplicate()
	if "farm" in had and "door" not in had:
		had.append("door")
	var stone: Array = f.get("paved", [])
	f.roads = [{"id": "main", "kind": "stone" if "main" in stone else "dirt", "line": []}] # _give_back takes it away
	for id: String in had:
		if OLD_ROADS.has(id):
			f.roads.append({"id": id, "kind": "stone" if id in stone else "dirt", "line": Array(KINDLE.bend(OLD_ROADS[id])).map(_flat)})
	# What grew keeps growing. Beds came with the second road, tree holes with the farmhouse.
	var old: Array = f.get("plots", [])
	f.plots = []
	for i in OLD_BEDS.size() + OLD_HOLES.size():
		var tree := i >= OLD_BEDS.size()
		if not f.get("house", false) or not tree and "lane" not in had:
			continue
		var was: Dictionary = old[i] if i < old.size() else {"what": "", "stage": 0, "wet": false, "time": 0.0}
		if not tree and i >= FARM.MOST.bed: # there were eight. What grew on the others goes into your bag
			if was.what != "":
				bag[was.what + "_seed"] = bag.get(was.what + "_seed", 0) + 1
				if was.stage >= FARM.BED_CYCLES:
					bag[was.what] = bag.get(was.what, 0) + FARM.BED_YIELD
				data.bag = bag
			continue
		f.plots.append({"kind": "hole" if tree else "bed", "at": _flat(OLD_HOLES[i - OLD_BEDS.size()] if tree else OLD_BEDS[i]), "what": was.what, "stage": was.stage, "wet": was.wet, "time": was.time})
	f.flowers = f.get("flowers", []).filter(func(i: float) -> bool: return int(i) < OLD_FLOWERS.size()).map(func(i: float) -> Array: return _flat(OLD_FLOWERS[int(i)]))
	var metres := int(f.get("metres", 0))
	if metres > 0:
		var bank := KINDLE.river_x(OLD_DITCH_Y) - KINDLE.RIVER_HALF + 6
		f.ditches = [[_flat(Vector2(bank, OLD_DITCH_Y)), _flat(Vector2(OLD_BEDS[0].x + 23 - (metres - 1) * 58, OLD_DITCH_Y))]]
	# A road that was only pointed out becomes a plan of your own.
	var plan: String = f.get("plan", "")
	if OLD_ROADS.has(plan) and plan not in had:
		f.plans = {"road": [Array(KINDLE.bend(OLD_ROADS[plan])).map(_flat)], "ditch": []}
	for key: String in ["paved", "made", "scarecrow", "metres", "plan"]:
		f.erase(key)


static func write(data: Dictionary, path := FILE) -> void:
	var tmp := path + ".tmp"
	var file := FileAccess.open(tmp, FileAccess.WRITE)
	if file == null:
		push_error("Could not save: %s" % error_string(FileAccess.get_open_error()))
		return
	file.store_string(JSON.stringify(data, "\t"))
	file.close()
	if FileAccess.file_exists(path):
		DirAccess.copy_absolute(path, path + ".bak")
	DirAccess.rename_absolute(tmp, path)
