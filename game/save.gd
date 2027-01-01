extends RefCounted
## The save lives in user://, apart from game content, so updates never touch it.
## It has its own file name: the old dungeon prototype wrote save.json, and that one is left alone.

const VERSION := 4
const SKY := preload("res://game/sky.gd")
const FILE := "user://amnesia.json"


static func fresh() -> Dictionary:
	return {"version": VERSION, "name": "", "friends": [], "bag": {}, "sticks": 0, "bowls": [], "farm": {}, "birdhouse": false,
		"skills": {}, "home": {}, "mine": {}, "town": {}, "board": {}, "hours": SKY.START}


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
	data.merge(fresh())
	data.version = VERSION
	data.friends = data.friends.map(func(dex: float) -> int: return int(dex)) # JSON only knows floats
	return data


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
