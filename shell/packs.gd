extends RefCounted
## Bookkeeping for downloaded content packs. This is part of the installed app, so it only changes with a new APK.
## State file: {packs: [{content, shell, file, sha256}], bad: [content...], trying: content}

const DIR := "user://packs"
const STATE := "user://packs/state.json"


static func load_state() -> Dictionary:
	DirAccess.make_dir_recursive_absolute(DIR)
	var data: Variant = null
	if FileAccess.file_exists(STATE):
		data = JSON.parse_string(FileAccess.get_file_as_string(STATE))
	var state := {"packs": [], "bad": [], "trying": 0}
	if data is Dictionary:
		state.merge(data, true)
	# JSON numbers come back as floats
	state.bad = state.bad.map(func(v: Variant) -> int: return int(v))
	return state


static func save_state(state: Dictionary) -> void:
	var file := FileAccess.open(STATE + ".tmp", FileAccess.WRITE)
	if file == null:
		return
	file.store_string(JSON.stringify(state))
	file.close()
	DirAccess.rename_absolute(STATE + ".tmp", STATE)


## "download", "current", "app" (needs a new APK) or "invalid".
static func decide(manifest: Dictionary, my_shell: int, my_content: int, bad: Array, allow_local := false) -> String:
	for key: String in ["content", "shell", "sha256", "url"]:
		if not manifest.has(key):
			return "invalid"
	var local: bool = allow_local and str(manifest.url).begins_with("http://127.0.0.1:")
	if not (local or str(manifest.url).begins_with("https://")) or str(manifest.sha256).length() != 64:
		return "invalid"
	var content := int(manifest.content)
	if content <= my_content or content in bad:
		return "current"
	if int(manifest.shell) != my_shell:
		return "app" if int(manifest.shell) > my_shell else "current"
	return "download"


## Best installed pack that is newer than the content inside the APK, or {}.
static func best(state: Dictionary, my_shell: int, bundled: int) -> Dictionary:
	var found := {}
	for pack: Dictionary in state.packs:
		var version := int(pack.content)
		if int(pack.shell) != my_shell or version <= bundled or version in state.bad:
			continue
		if not FileAccess.file_exists(DIR.path_join(pack.file)):
			continue
		if found.is_empty() or version > int(found.content):
			found = pack
	return found


## Registers a verified download and keeps the previous pack for rollback.
static func add(state: Dictionary, manifest: Dictionary, file: String) -> void:
	state.packs.append({"content": int(manifest.content), "shell": int(manifest.shell), "file": file, "sha256": manifest.sha256})
	state.packs.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a.content) > int(b.content))
	while state.packs.size() > 2:
		var old: Dictionary = state.packs.pop_back()
		DirAccess.remove_absolute(DIR.path_join(old.file))
	save_state(state)


## Called by the game once it is running properly: this pack is safe.
static func confirm() -> void:
	var state := load_state()
	if int(state.trying) != 0:
		state.trying = 0
		save_state(state)
