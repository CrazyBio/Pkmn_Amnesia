extends SceneTree
## Makes the overworld sheets of Pokémon that PMD SpriteCollab has none of yet, by giving those of a close relative other
## colours. Without them they couldn't be in the game at all (owner, 0.23.0). Once SpriteCollab has real ones, take the
## line here away and run tools/add_pmd.gd.
## godot --headless --path . -s tools/make_missing.gd      and import the project again afterwards

const OUT := "res://pmd"
## Number -> [whose sheets, how the colours change, what the credits say].
const MADE := {
	514: [512, "fire", "Simisage of SpriteCollab in the colours of Simisear"],
	516: [512, "water", "Simisage of SpriteCollab in the colours of Simipour"],
	520: [397, "dove", "Staravia of SpriteCollab in the colours of Tranquill"],
}


func _init() -> void:
	var list: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(OUT + "/anims.json"))
	var credits := FileAccess.get_file_as_string(OUT + "/CREDITS.txt")
	for dex: int in MADE:
		var from: int = MADE[dex][0]
		var used: Dictionary = list[str(from)].duplicate(true)
		DirAccess.make_dir_recursive_absolute("%s/%04d" % [OUT, dex])
		for anim: String in used:
			var image := Image.load_from_file(ProjectSettings.globalize_path("%s/%04d/%s.png" % [OUT, from, anim]))
			image.convert(Image.FORMAT_RGBA8)
			var as_was: Image = image.duplicate()
			for y in image.get_height():
				for x in image.get_width():
					var was := image.get_pixel(x, y)
					if was.a > 0:
						image.set_pixel(x, y, call("_" + MADE[dex][1], was, _down(as_was, x, y, int(used[anim][0]), int(used[anim][1])) + (0.0 if _by_beak(as_was, x, y) else 0.5)))
			image.save_png("%s/%04d/%s.png" % [OUT, dex, anim])
		for anim: String in used: # whole numbers stay whole
			used[anim] = JSON.parse_string(JSON.stringify(used[anim]))
		list[str(dex)] = used
		if "%04d:" % dex not in credits:
			var all := credits.split("\n")
			var at := 0
			while at < all.size() and (not all[at].substr(0, 4).is_valid_int() or int(all[at].substr(0, 4)) < dex):
				at += 1
			var artists := ""
			for line in all:
				if line.begins_with("%04d: " % from):
					artists = line.substr(6)
			all.insert(at, "%04d: %s (%s, by tools/make_missing.gd)" % [dex, artists, MADE[dex][2]])
			credits = "\n".join(all)
	_write(OUT + "/anims.json", _whole(JSON.stringify(list)))
	_write(OUT + "/CREDITS.txt", credits)
	quit()


## JSON only knows floats; the sheets only whole numbers.
func _whole(text: String) -> String:
	var dot := RegEx.create_from_string("(\\d)\\.0(?=[,\\]])")
	return dot.sub(text, "$1", true)


func _write(path: String, text: String) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(text)
	file.close()


## How far down a point is in the Pokémon of its own frame, 0 at the top of its head and 1 at its feet.
var _tops := {}
func _down(image: Image, x: int, y: int, w: int, h: int) -> float:
	var key := [image.get_instance_id(), x / w, y / h]
	if not _tops.has(key):
		var used := image.get_region(Rect2i(x / w * w, y / h * h, w, h)).get_used_rect()
		_tops[key] = [used.position.y, maxi(used.size.y - 1, 1)]
	return float(y % h - _tops[key][0]) / _tops[key][1]


## Whether something orange is near: so the white tail isn't taken for the face.
static func _by_beak(image: Image, x: int, y: int) -> bool:
	for dy in range(-4, 5):
		for dx in range(-5, 6):
			var p := Vector2i(x + dx, y + dy)
			if Rect2i(Vector2i.ZERO, image.get_size()).has_point(p):
				var c := image.get_pixelv(p)
				if c.a > 0 and c.s > 0.3 and c.h < 0.1:
					return true
	return false


static func _fire(was: Color, _at: float) -> Color:
	return Color.from_hsv(0.99, minf(was.s * 1.02, 0.86), minf(was.v * 1.32, 0.95)) if _green(was) else was


static func _water(was: Color, _at: float) -> Color:
	return Color.from_hsv(0.565, was.s * 0.84, minf(was.v * 1.34, 0.96)) if _green(was) else was


static func _green(c: Color) -> bool:
	return c.s > 0.2 and c.h > 0.22 and c.h < 0.5


## The white of the face is pink, that of the chest grey, and the beak yellow.
static func _dove(was: Color, at: float) -> Color:
	if was.s > 0.3 and was.h < 0.1 and at < 0.6:
		return Color.from_hsv(0.11, 0.7, minf(was.v * 1.1, 1))
	if was.v > 0.7 and was.s < 0.2:
		return Color("e2607a").darkened((1 - was.v) * 0.8) if at < 0.45 else Color("b9bcc6").darkened((1 - was.v) * 0.8)
	return was
