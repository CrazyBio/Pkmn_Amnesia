extends SceneTree
## Saves a picture of every design in game/designs.gd: DIR/cottage_1.png, cottage_2.png and so on.
## godot --path . -s tools/design_sheet.gd -- DIR

const PEN := preload("res://game/pen.gd")
const RAND := preload("res://game/rand.gd")
const SHEET := preload("res://game/sheet.gd")
const TRAINER := preload("res://game/trainer.gd")
const DESIGNS := preload("res://game/designs.gd")
const KINDLE := preload("res://game/kindle.gd")
const LAYOUT := preload("res://game/layout.gd")
const SIZE := Vector2i(480, 400)
const LINES := ["dirt", "wood", "stone", "ditch"]
## How much bigger than in the game's own units, and how far up the middle of the picture is.
const VIEW := {
	"tent": [3.1, 36], "cottage": [3.1, 44], "stonehouse": [3.1, 44], "house": [3.1, 46], "bag": [6, 14], "table": [6, 14], "chest": [6.4, 11],
	"crate": [6.4, 11], "stones": [5.6, 13], "bowl": [8, 4], "birdhouse": [3.4, 46], "board": [4.4, 30], "pot": [5, 22], "torch": [6, 24], "bed": [6, 2],
	"hole": [7, 1], "flower": [8, 8], "station": [4, 1], "book": [9, 1],
}
const STATES := {"crate": ["oran", "cheri", "lum"], "stones": 2, "bowl": ["oran", 4], "board": 3, "flower": 1}


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var dir: String = OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(dir)
	for id: String in VIEW.keys() + LINES:
		var views := []
		for which in LAYOUT.looks(id):
			var view := SubViewport.new()
			view.size = SIZE
			view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
			root.add_child(view)
			var sheet := SHEET.make(func(c: PEN) -> void: _road(c, id) if id in LINES else _one(c, id, which))
			view.add_child(sheet)
			views.append(view)
		for i in 3:
			await process_frame
		await RenderingServer.frame_post_draw
		for which in views.size():
			views[which].get_texture().get_image().save_png("%s/%s_%d.png" % [dir, id, which + 1])
			views[which].queue_free()
	quit()


func _grass(c: PEN, blades: int) -> void:
	var r := RAND.new(3)
	c.rect(-400, -400, 1200, 1200, Color("2c5a3f"))
	for i in blades:
		var p := Vector2(r.next() * 400 - 200, r.next() * 340 - 170)
		var tone: Color = [Color("3f7a4c"), Color("346b4a"), Color("4d8a50"), Color("2f6250")][i % 4]
		for k in 3:
			c.line([[p.x + k * 1.4, p.y], [p.x + k * 2.4 - 1.4, p.y - 4 - r.next() * 4]], 1, tone)


func _one(c: PEN, id: String, which: int) -> void:
	var big: float = VIEW[id][0]
	c.translate(SIZE.x / 2.0, SIZE.y / 2.0)
	c.scale(big, big)
	c.translate(0, VIEW[id][1])
	_grass(c, 500)
	c.ellipse(0, 0, 70, 24, Color(Color("6d5840"), 0.55))
	DESIGNS.thing(c, id, STATES.get(id), which)
	if id == "torch":
		for f: Array in [[5.4, 19.0, Color("d9482a")], [4.0, 14.5, Color("ff8f45")], [2.3, 8.6, Color("ffdf8f")]]:
			c.move(-f[0] * 0.7, -35)
			c.quad(-f[0] * 1.25, -35 - f[1] * 0.42, 0, -35 - f[1])
			c.quad(f[0] * 1.25, -35 - f[1] * 0.42, f[0] * 0.7, -35)
			c.quad(0, -33, -f[0] * 0.7, -35, 5)
			c.fill(f[2])
	if big < 4: # you, to see how big it is
		c.translate(68 if id != "birdhouse" else 48, 8)
		c.ellipse(2, 0, 12, 4.5, Color(0.01, 0.04, 0.04, 0.45))
		c.scale(0.95, 0.95)
		TRAINER.draw(c, TRAINER.View.FRONT, Vector2.DOWN, 0.0, 0.0, 1.0)


## A bend with a side road, away from the roads of the hollow.
func _road(c: PEN, id: String) -> void:
	var off := Vector2(300, 850)
	c.translate(SIZE.x / 2.0, SIZE.y / 2.0)
	c.scale(3.4, 3.4)
	_grass(c, 700)
	c.translate(-off.x, -off.y)
	var line := KINDLE.bend([off + Vector2(-110, 24), off + Vector2(-50, 26), off + Vector2(0, -4), off + Vector2(50, -14), off + Vector2(110, 4)])
	var side := KINDLE.bend([off + Vector2(0, -4), off + Vector2(-8, -40), off + Vector2(6, -90)])
	if id == "ditch":
		DESIGNS.channel(c, [line, side])
		return
	for layer: Array in DESIGNS.dirt():
		for one: PackedVector2Array in [line, side]:
			c.line(Array(one), (KINDLE.ROAD_HALF + layer[0]) * 2, layer[2])
	if id == "dirt":
		DESIGNS.grit(c, line)
		DESIGNS.grit(c, side)
		return
	DESIGNS.cover(c, id, line, KINDLE.ROAD_HALF, [], true)
	DESIGNS.cover(c, id, side, KINDLE.ROAD_HALF, [line], true)
