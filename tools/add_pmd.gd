extends SceneTree
## Copies the overworld sheets the game uses out of a SpriteCollab download, for every Pokémon's normal form.
## godot --headless --path . -s tools/add_pmd.gd -- PATH_TO_SPRITECOLLAB
## Writes pmd/NNNN/ANIM.png, pmd/anims.json and pmd/CREDITS.txt. Import the project again afterwards.

const WANTED := ["Idle", "Walk", "Eat"]
const OUT := "res://pmd"


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty() or not DirAccess.dir_exists_absolute(args[0] + "/sprite"):
		printerr("Give the path to a SpriteCollab download")
		quit(1)
		return
	var names := _names(args[0] + "/credit_names.txt")
	var list := {}
	var credits := PackedStringArray()
	var skipped := PackedStringArray()
	for folder in DirAccess.get_directories_at(args[0] + "/sprite"):
		var dex := folder.to_int()
		if not folder.is_valid_int() or dex < 1:
			continue
		var from := "%s/sprite/%s" % [args[0], folder]
		var anims := _read(from + "/AnimData.xml")
		var used := {}
		for want: String in WANTED:
			var source := want
			while anims.has(source) and anims[source].copy != "":
				source = anims[source].copy
			if not anims.has(source) or not FileAccess.file_exists("%s/%s-Anim.png" % [from, source]):
				continue
			DirAccess.make_dir_recursive_absolute("%s/%s" % [OUT, folder])
			DirAccess.copy_absolute("%s/%s-Anim.png" % [from, source], "%s/%s/%s.png" % [OUT, folder, want])
			used[want] = [anims[source].w, anims[source].h, anims[source].durations]
			var marks := _drift("%s/%s-Shadow.png" % [from, source], anims[source]) if want == "Walk" else []
			if not marks.is_empty():
				used[want].append(marks)
		if not (used.has("Idle") and used.has("Walk")):
			skipped.append(folder)
			continue
		list[str(dex)] = used
		credits.append("%s: %s" % [folder, ", ".join(_artists(from + "/credits.txt", names))])
	_write(OUT + "/anims.json", JSON.stringify(list))
	_write(OUT + "/CREDITS.txt", "Overworld sprites from PMD SpriteCollab, https://sprites.pmdcollab.org\n"
		+ "Non-commercial use with credit only. Terms: https://github.com/PMDCollab/SpriteCollab\n"
		+ "CHUNSOFT means the sprite is from an official Pokemon Mystery Dungeon game.\n\n" + "\n".join(credits) + "\n")
	print("%d Pokemon added. Without an overworld sprite: %s" % [list.size(), ", ".join(skipped)])
	quit()


func _write(path: String, text: String) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(text)
	file.close()


## name -> {w, h, copy, durations}
func _read(path: String) -> Dictionary:
	var out := {}
	var xml := XMLParser.new()
	if not FileAccess.file_exists(path) or xml.open(path) != OK:
		return out
	var tag := ""
	var anim := {}
	while xml.read() == OK:
		match xml.get_node_type():
			XMLParser.NODE_ELEMENT:
				tag = xml.get_node_name()
				if tag == "Anim":
					anim = {"name": "", "w": 0, "h": 0, "copy": "", "durations": []}
			XMLParser.NODE_TEXT:
				var text := xml.get_node_data().strip_edges()
				if text == "" or anim.is_empty():
					continue
				match tag:
					"Name": anim.name = text
					"FrameWidth": anim.w = text.to_int()
					"FrameHeight": anim.h = text.to_int()
					"CopyOf": anim.copy = text
					"Duration": anim.durations.append(text.to_int())
			XMLParser.NODE_ELEMENT_END:
				if xml.get_node_name() == "Anim":
					out[anim.name] = anim
					anim = {}
	return out


## The white pixel in each frame of a shadow sheet is the ground under the body. Returns how far it is from its
## usual spot, frame by frame and row by row, or nothing if it never moves.
func _drift(path: String, anim: Dictionary) -> Array:
	if not FileAccess.file_exists(path):
		return []
	var sheet := Image.load_from_file(path)
	sheet.convert(Image.FORMAT_RGBA8)
	var pixels := sheet.get_data().to_int32_array()
	var columns: int = sheet.get_width() / anim.w
	var out := []
	for i in columns * (sheet.get_height() / anim.h):
		out.append([0, 0])
	var moves := false
	var found := pixels.find(-1) # opaque white
	while found >= 0:
		var x := found % sheet.get_width()
		var y := found / sheet.get_width()
		var mark := [x % anim.w - anim.w / 2, y % anim.h - anim.h / 2 - 4]
		out[y / anim.h * columns + x / anim.w] = mark
		moves = moves or mark != [0, 0]
		found = pixels.find(-1, found + 1)
	return out if moves else []


## Discord id -> name, from "Name<tab>Discord<tab>Contact" lines.
func _names(path: String) -> Dictionary:
	var out := {}
	for row in FileAccess.get_file_as_string(path).split("\n"):
		var cells := row.split("\t")
		if cells.size() >= 2 and cells[0].strip_edges() != "":
			out[cells[1].strip_edges()] = cells[0].strip_edges()
	return out


func _artists(path: String, names: Dictionary) -> PackedStringArray:
	var out := PackedStringArray()
	for row in FileAccess.get_file_as_string(path).split("\n"):
		var cells := row.split("\t")
		if cells.size() < 2:
			continue
		var who: String = names.get(cells[1].strip_edges(), cells[1].strip_edges())
		if who not in out:
			out.append(who)
	return out
