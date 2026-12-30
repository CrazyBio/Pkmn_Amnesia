extends RefCounted
## The save lives in user://, apart from game content, so updates never touch it.

const VERSION := 1

static func fresh() -> Dictionary:
	return {"version": VERSION, "kin": [{"species": "tufflo", "team": true}], "amber": 0, "best_floor": 0, "runs": 0}


static func read(path := "user://save.json") -> Dictionary:
	for candidate: String in [path, path + ".bak"]:
		if not FileAccess.file_exists(candidate):
			continue
		var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(candidate))
		if data is Dictionary and data.has("kin"):
			return migrate(data)
	return fresh()


## Upgrade old saves here, one version at a time, whenever VERSION goes up.
static func migrate(data: Dictionary) -> Dictionary:
	for key: String in fresh():
		if not data.has(key):
			data[key] = fresh()[key]
	data.version = VERSION
	return data


static func write(data: Dictionary, path := "user://save.json") -> void:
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
