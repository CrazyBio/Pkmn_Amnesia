extends SceneTree
## Gets the portraits of the Pokédex: portrait/NNNN/Normal.png of PMD SpriteCollab, for generation 1 to 5.
## godot --headless --path . -s tools/get_portraits.gd
## Writes portraits/NUMBER.png and portraits/CREDITS.txt. What is there already is not asked for again; the credits
## are. Import the project again afterwards.

const FROM := "https://raw.githubusercontent.com/PMDCollab/SpriteCollab/master/"
const OUT := "res://portraits/"
const LAST := 649
const AT_ONCE := 12

var _running := 0
var _credits := {}
var _failed := []


func _initialize() -> void:
	_work()


func _work() -> void:
	await process_frame
	DirAccess.make_dir_recursive_absolute(OUT)
	var names := {}
	var list: PackedByteArray = await _ask("credit_names.txt")
	for row in list.get_string_from_utf8().split("\n"):
		var cells := row.split("\t")
		if cells.size() >= 2 and cells[0].strip_edges() != "":
			names[cells[1].strip_edges()] = cells[0].strip_edges()
	for dex in range(1, LAST + 1):
		while _running >= AT_ONCE:
			await process_frame
		_one(dex, names)
	while _running > 0:
		await process_frame
	var out := "Portraits from PMD SpriteCollab, https://sprites.pmdcollab.org\nNon-commercial use with credit only. Terms: https://github.com/PMDCollab/SpriteCollab\n" \
		+ "CHUNSOFT means the portrait is from an official Pokemon Mystery Dungeon game.\n\n"
	for dex in range(1, LAST + 1):
		if _credits.has(dex):
			out += "%04d: %s\n" % [dex, _credits[dex]]
	FileAccess.open(OUT + "CREDITS.txt", FileAccess.WRITE).store_string(out)
	print("%d portraits. Without one: %s" % [LAST - _failed.size(), _failed])
	quit(0 if _failed.is_empty() else 1)


func _one(dex: int, names: Dictionary) -> void:
	_running += 1
	var file := OUT + "%d.png" % dex
	if not FileAccess.file_exists(file):
		var picture: PackedByteArray = await _ask("portrait/%04d/Normal.png" % dex)
		var image := Image.new()
		if picture.is_empty() or image.load_png_from_buffer(picture) != OK:
			_failed.append(dex)
		else:
			FileAccess.open(file, FileAccess.WRITE).store_buffer(picture)
	var credits: PackedByteArray = await _ask("portrait/%04d/credits.txt" % dex)
	var who := PackedStringArray()
	for row in credits.get_string_from_utf8().split("\n"):
		var cells := row.split("\t")
		if cells.size() > 1:
			var name: String = names.get(cells[1].strip_edges(), cells[1].strip_edges())
			if name not in who:
				who.append(name)
	_credits[dex] = ", ".join(who)
	_running -= 1


func _ask(path: String) -> PackedByteArray:
	var ask := HTTPRequest.new()
	ask.timeout = 20
	root.add_child(ask)
	var out := PackedByteArray()
	for i in 3:
		if ask.request(FROM + path) != OK:
			break
		var answer: Array = await ask.request_completed
		if answer[1] == 200:
			out = answer[3]
			break
		if answer[1] == 404:
			break
	ask.queue_free()
	return out
