extends Control
## First thing that runs. Checks for new content, downloads and verifies it, mounts it, then starts the game.
## Game scripts are not loaded before the pack is mounted, so new content is live without a restart.
## If a pack was started but never reached confirm(), it is marked bad and the previous one is used.

const PACKS := preload("res://shell/packs.gd")
const FONT := preload("res://fonts/grenze-latin-400-normal.woff2")
const TITLE := preload("res://fonts/grenze-latin-700-normal.woff2")
const CHECK_SECONDS := 5.0

var shell := 1
var bundled := 0
var state := {}
var status := "Looking for the light..."
var progress := -1.0
var note := ""
var _http: HTTPRequest
var _skipped := false
var _time := 0.0


func _ready() -> void:
	var info: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://build_info.json"))
	shell = int(info.shell)
	bundled = int(info.content)
	state = PACKS.load_state()
	if int(state.trying) != 0:
		state.bad.append(int(state.trying))
		note = "Update %d didn't start, using the previous version" % int(state.trying)
		state.trying = 0
		PACKS.save_state(state)
	# Screens picks its layout in its own _ready; wait a frame so the first draw is right.
	await get_tree().process_frame
	if not ("--no-update" in OS.get_cmdline_user_args()):
		await _update()
	_launch()


func _process(delta: float) -> void:
	_time += delta
	if Input.is_action_just_pressed("back") and _http != null:
		_skipped = true
		_http.cancel_request()
		_http.request_completed.emit(HTTPRequest.RESULT_REQUEST_FAILED, 0, PackedStringArray(), PackedByteArray())
	if progress >= 0.0 and _http != null and _http.get_body_size() > 0:
		progress = float(_http.get_downloaded_bytes()) / _http.get_body_size()
	queue_redraw()


func _update() -> void:
	status = "Checking for updates"
	var body := await _fetch(_update_url(), CHECK_SECONDS, "")
	if body.is_empty():
		return # offline, or nothing published yet: play what is installed
	var parsed: Variant = JSON.parse_string(body.get_string_from_utf8())
	if not parsed is Dictionary:
		return
	var installed := bundled
	var pack: Dictionary = PACKS.best(state, shell, bundled)
	if not pack.is_empty():
		installed = int(pack.content)
	match PACKS.decide(parsed, shell, installed, state.bad, OS.is_debug_build()):
		"app":
			note = "A new app version is out. Update it with Obtainium."
		"download":
			var file := "content-%d.pck" % int(parsed.content)
			var path := PACKS.DIR.path_join(file)
			status = "Downloading update %d" % int(parsed.content)
			progress = 0.0
			await _fetch(str(parsed.url), 0.0, path + ".part")
			progress = -1.0
			if FileAccess.get_sha256(path + ".part") == str(parsed.sha256).to_lower():
				DirAccess.rename_absolute(path + ".part", path)
				PACKS.add(state, parsed, file)
			else:
				DirAccess.remove_absolute(path + ".part")
				if not _skipped:
					note = "The update didn't download properly. Trying again next time."


func _update_url() -> String:
	for arg: String in OS.get_cmdline_user_args():
		if OS.is_debug_build() and arg.begins_with("--update-url="):
			return arg.trim_prefix("--update-url=")
	return FileAccess.get_file_as_string("res://update_url.txt").strip_edges()


func _fetch(url: String, timeout: float, to_file: String) -> PackedByteArray:
	if _skipped:
		return PackedByteArray()
	_http = HTTPRequest.new()
	_http.timeout = timeout
	_http.download_file = to_file
	add_child(_http)
	var out := PackedByteArray()
	if _http.request(url) == OK:
		var result: Array = await _http.request_completed
		if result[0] == HTTPRequest.RESULT_SUCCESS and result[1] == 200:
			out = result[3]
	_http.queue_free()
	_http = null
	return out


func _launch() -> void:
	var version := bundled
	var pack: Dictionary = PACKS.best(state, shell, bundled)
	if not pack.is_empty() and ProjectSettings.load_resource_pack(PACKS.DIR.path_join(pack.file)):
		version = int(pack.content)
		state.trying = version
		PACKS.save_state(state)
	status = "Ready"
	set_meta("version", version)
	Engine.set_meta("content_version", version)
	Engine.set_meta("shell_version", shell)
	Engine.set_meta("boot_note", note)
	Screens.change_scene("res://game/main.tscn")
	queue_free()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("091211"))
	var c := size / 2.0
	var glow := 0.5 + 0.08 * sin(_time * 3.0)
	for i in 12:
		draw_circle(c - Vector2(0, 50), 130.0 - i * 9.0, Color(1.0, 0.56, 0.27, 0.018 * glow * 2.0))
	draw_string(TITLE, Vector2(0, c.y + 10), "Pokémon Amnesia", HORIZONTAL_ALIGNMENT_CENTER, size.x, 52, Color("ff8f45"))
	draw_string(FONT, Vector2(0, c.y + 44), status, HORIZONTAL_ALIGNMENT_CENTER, size.x, 15, Color("efe3cc"))
	if progress >= 0.0:
		draw_rect(Rect2(c.x - 90, c.y + 58, 180, 6), Color("1b2826"))
		draw_rect(Rect2(c.x - 90, c.y + 58, 180 * clampf(progress, 0, 1), 6), Color("ff8f45"))
	if _http != null:
		draw_string(FONT, Vector2(0, c.y + 92), "Press B to skip", HORIZONTAL_ALIGNMENT_CENTER, size.x, 13, Color("8fa58a"))
