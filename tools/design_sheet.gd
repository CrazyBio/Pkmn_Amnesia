extends SceneTree
## Saves pictures of the designs: one for each thing, with all of its designs beside each other, as DIR/cottage.png and
## so on. With names after DIR only those.
## godot --path . -s tools/design_sheet.gd -- DIR [cottage market ...]

const PEN := preload("res://game/pen.gd")
const RAND := preload("res://game/rand.gd")
const SHEET := preload("res://game/sheet.gd")
const TRAINER := preload("res://game/trainer.gd")
const DESIGNS := preload("res://game/designs.gd")
const GREENS := preload("res://game/greens.gd")
const PATHS := preload("res://game/paths.gd")
const FALLS := preload("res://game/falls.gd")
const KINDLE := preload("res://game/kindle.gd")
const MOUTHS := preload("res://game/mouths.gd")
const LAYOUT := preload("res://game/layout.gd")
const CELL := Vector2(480, 400)
## How much bigger than in the game's own units, and how far up the middle of the picture is.
const VIEW := {
	"tent": [3.1, 36], "cottage": [2.7, 60], "stonehouse": [2.6, 66], "house": [2.7, 62], "bag": [6, 14], "table": [6, 14], "chest": [8, 13],
	"crate": [6.4, 11], "stones": [5.6, 13], "bowl": [8, 4], "birdhouse": [3.4, 46], "board": [4, 42], "pot": [5, 22], "torch": [6.6, 26], "bed": [8, 0],
	"hole": [9, 1], "flower": [8, 8], "station": [3.5, 50], "book": [9, 1], "market": [3.5, 50], "spinda": [3.3, 56], "shrine": [2.9, 50], "nursery": [2.9, 56],
	"loom": [2.9, 54], "honey": [3.3, 50], "net": [7, 11],
}
const STATES := {"crate": ["oran", "cheri", "lum"], "stones": 2, "bowl": ["oran", 4], "board": 3, "flower": 1, "station": true, "nursery": ["mossy_egg", "forest_egg", "river_egg"], "loom": 3, "honey": 2, "net": [2, false]}
const ROADS := ["dirt", "wood", "stone"]
const CROPS := ["wheat", "oran", "cheri", "lum"]


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	DirAccess.make_dir_recursive_absolute(args[0])
	var all: Array = VIEW.keys() + ROADS + ["ring_dirt", "ring_wood", "ring_stone", "ditch", "fence", "mountain", "trees"] + CROPS
	for id: String in args.slice(1) if args.size() > 1 else all:
		var many := _many(id)
		var cell := Vector2(1440, 250) if id == "mountain" else CELL
		var across := 1 if id == "mountain" else mini(many, 3)
		var view := SubViewport.new()
		view.size = Vector2i(cell * Vector2(across, ceili(many / float(across))))
		view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		root.add_child(view)
		for which in many:
			var frame := Control.new()
			frame.clip_contents = true
			frame.position = Vector2(which % across, which / across) * cell
			frame.size = cell - Vector2(3, 3)
			view.add_child(frame)
			frame.add_child(SHEET.make(func(c: PEN) -> void: _draw(c, id, which)))
			if id == "mountain":
				var falls := FALLS.new()
				falls.material_of.set_shader_parameter("clock", 5.0)
				falls.position = (falls.position - Vector2(600, 0)) * 1.44
				falls.scale = Vector2(1.44, 1.44)
				frame.add_child(falls)
		for i in 3:
			await process_frame
		await RenderingServer.frame_post_draw
		view.get_texture().get_image().save_png("%s/%s.png" % [args[0], id])
		view.queue_free()
	quit()


func _many(id: String) -> int:
	if id == "trees":
		return 6
	if id == "mouths":
		return 1
	if id == "fence":
		return 3
	return LAYOUT.looks(id)


func _draw(c: PEN, id: String, which: int) -> void:
	if id in ROADS or id == "ditch":
		_road(c, id)
	elif id == "fence": # away from you, and then to the right
		_from(c, 2.6, 30)
		var line := [Vector2(-56, -40), Vector2(-60, -18), Vector2(-56, 4), Vector2(-32, 8), Vector2(-8, 6), Vector2(16, 2), Vector2(40, 6)]
		for i in line.size() - 1:
			var foot := Vector2(line[i].lerp(line[i + 1], 0.5))
			c.save()
			c.translate(foot.x, foot.y)
			DESIGNS.fence(c, line[i] - foot, line[i + 1] - foot, which, i, i == line.size() - 2)
			c.restore()
		c.translate(70, 12)
		c.ellipse(2, 0, 12, 4.5, Color(0.01, 0.04, 0.04, 0.45))
		c.scale(0.95, 0.95)
		TRAINER.draw(c, TRAINER.View.FRONT, Vector2.DOWN, 0.0, 0.0, 1.0)
	elif id == "mountain":
		c.scale(1.44, 1.44)
		c.translate(-600, 0)
		_grass(c, 900, Vector2(1100, 170))
		PATHS.mountain(c)
	elif id == "mouths":
		_from(c, 2.45, 50)
		c.save()
		c.translate(-KINDLE.MINE_X, -KINDLE.cliff(KINDLE.MINE_X))
		PATHS.mountain(c)
		c.restore()
		MOUTHS.draw(c)
		c.translate(80, 24)
		c.ellipse(2, 0, 12, 4.5, Color(0.01, 0.04, 0.04, 0.45))
		c.scale(0.95, 0.95)
		TRAINER.draw(c, TRAINER.View.FRONT, Vector2.DOWN, 0.0, 0.0, 1.0)
	elif id.begins_with("ring_"):
		c.translate(CELL.x / 2, CELL.y / 2)
		c.scale(1.5, 1.5)
		_grass(c, 700)
		PATHS.circle(c, id.trim_prefix("ring_"))
		DESIGNS.trimming(c)
	elif id == "trees":
		_from(c, 3.4, 48)
		GREENS.tree(c, which)
	elif id in CROPS:
		_from(c, 3.1, 30)
		c.translate(-50, 0)
		for stage in 3: # just sown, growing and ripe
			if id == "wheat":
				DESIGNS.thing(c, "bed", true)
				GREENS.stamp(c, id, stage, false)
			else:
				if stage == 0:
					DESIGNS.thing(c, "hole")
				GREENS.stamp(c, id, [0, 2, 3][stage], true)
			c.translate(50, 0)
	else:
		_from(c, VIEW[id][0], VIEW[id][1])
		if id == "net":
			c.rect(-60, -60, 120, 120, Color("2b6a72"))
		DESIGNS.thing(c, id, STATES.get(id), which)
		if id == "torch":
			_flame(c)
		if VIEW[id][0] < 4: # you, to see how big it is
			c.translate(64, 12)
			c.ellipse(2, 0, 12, 4.5, Color(0.01, 0.04, 0.04, 0.45))
			c.scale(0.95, 0.95)
			TRAINER.draw(c, TRAINER.View.FRONT, Vector2.DOWN, 0.0, 0.0, 1.0)


func _from(c: PEN, big: float, up: float) -> void:
	c.translate(CELL.x / 2, CELL.y / 2)
	c.scale(big, big)
	c.translate(0, up)
	_grass(c, 500)


func _flame(c: PEN) -> void:
	for f: Array in [[5.4, 19.0, Color("d9482a")], [4.0, 14.5, Color("ff8f45")], [2.3, 8.6, Color("ffdf8f")]]:
		c.move(-f[0] * 0.7, -35)
		c.quad(-f[0] * 1.25, -35 - f[1] * 0.42, 0, -35 - f[1])
		c.quad(f[0] * 1.25, -35 - f[1] * 0.42, f[0] * 0.7, -35)
		c.quad(0, -33, -f[0] * 0.7, -35, 5)
		c.fill(f[2])


func _grass(c: PEN, blades: int, room := Vector2(200, 170)) -> void:
	var r := RAND.new(3)
	c.rect(-400, -400, 2400, 1200, Color("2c5a3f"))
	for i in blades:
		var p := Vector2(r.next() * room.x * 2 - room.x, r.next() * room.y * 2 - room.y)
		if room.x > 200:
			p += Vector2(1100, 170)
		var tone: Color = [Color("3f7a4c"), Color("346b4a"), Color("4d8a50"), Color("2f6250")][i % 4]
		for k in 3:
			c.line([[p.x + k * 1.4, p.y], [p.x + k * 2.4 - 1.4, p.y - 4 - r.next() * 4]], 1, tone)


## A bend with a side road, away from the circle round the fire.
func _road(c: PEN, id: String) -> void:
	var off := Vector2(300, 850)
	c.translate(CELL.x / 2, CELL.y / 2)
	c.scale(3, 3)
	_grass(c, 700)
	c.translate(-off.x, -off.y)
	var line := KINDLE.bend([off + Vector2(-110, 24), off + Vector2(-50, 26), off + Vector2(0, -4), off + Vector2(50, -14), off + Vector2(110, 4)])
	var side := KINDLE.bend([off + Vector2(0, -4), off + Vector2(-8, -40), off + Vector2(6, -90)])
	if id == "ditch":
		DESIGNS.channel(c, [line, side])
		return
	for layer: Array in PATHS.dirt():
		for one: PackedVector2Array in [line, side]:
			c.line(Array(one), (KINDLE.ROAD_HALF + layer[0]) * 2, layer[1])
	if id == "dirt":
		PATHS.grit(c, line)
		PATHS.grit(c, side)
		return
	PATHS.cover(c, id, side, KINDLE.ROAD_HALF, [line])
	PATHS.cover(c, id, line, KINDLE.ROAD_HALF, [])
