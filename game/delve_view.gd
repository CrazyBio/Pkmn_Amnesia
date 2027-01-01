extends Node2D
## The dungeon on the bottom screen: the whole floor with everyone on it, how your Pokémon is doing, what you found, and
## a button for everything you can do.

const PEN := preload("res://game/pen.gd")
const ART := preload("res://game/item_art.gd")
const WALKER := preload("res://game/walker.gd")
const DUNGEON := preload("res://game/dungeon.gd")
const GROWTH := preload("res://game/growth.gd")
const COLORS := preload("res://game/dungeon_view.gd").COLORS
const FONT := preload("res://fonts/grenze-latin-400-normal.woff2")
const BOLD := preload("res://fonts/grenze-latin-700-normal.woff2")
const BONE := Color("efe3cc")
const MOSS := Color("8fa58a")
const EMBER := Color("ff8f45")
const INK := Color("1c0f08")
const BUTTON := Color("22332f")
const MAP := Rect2(12, 36, 176, 176)
const SIDE := 198.0 # where the right half begins
const WIDE := 204.0

var game: Node
var _pen := PEN.new()
var _wait := 0.0


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	visible = false


func _process(delta: float) -> void:
	visible = game.state == game.Mode.DUNGEON and game.dungeon != null
	_wait -= delta
	if visible and _wait <= 0: # fifteen times a second is plenty for a map
		_wait = 1 / 15.0
		queue_redraw()


## Everything you can do now: [{key, label, call, on, item, amount}]. The first is the big one.
func buttons() -> Array:
	var d: DUNGEON = game.dungeon
	if d.on_stairs():
		if d.beat_boss():
			return [{"key": "A", "label": "Go home", "call": game.delve_down, "on": true}]
		return [{"key": "A", "label": "Go down", "call": game.delve_down, "on": true}, {"key": "B", "label": "Go home", "call": game.delve_home, "on": true}]
	var berry := d.berry(game.camp)
	var hurt: bool = d.you.hp < d.you.most - 1
	var out := [
		{"key": "A", "label": "Burst" if d.burst_in <= 0 else "%d s" % ceili(d.burst_in), "call": game.delve.bind("burst"), "on": d.burst_in <= 0},
		{"key": "Y", "label": "Eat", "call": game.delve.bind("eat"), "on": hurt, "item": berry if berry != "" else "oran"},
		{"key": "Start", "label": "", "call": game.delve.bind("feast"), "on": hurt, "item": "ration"},
		{"key": "B", "label": "Sure?" if game.leaving() else "Home", "call": game.delve_home, "on": true},
	]
	for one: Dictionary in out.slice(1, 3):
		one.amount = d.stock(one.item, game.camp)
		one.on = one.on and one.amount > 0
	return out


static func box(i: int, of: int) -> Rect2:
	var wide := (392.0 - (of - 1) * 6) / of
	return Rect2(10 + i * (wide + 6), 300, wide, 50)


func tap(at: Vector2) -> void:
	var all := buttons()
	for i in all.size():
		if box(i, all.size()).has_point(at):
			all[i].call.call()
			return
	if MAP.has_point(at):
		game.dungeon.goal = (at - MAP.position) / MAP.size * DUNGEON.SIZE


func _text(text: String, where: Rect2, px: int, color: Color, font: Font = FONT, align := HORIZONTAL_ALIGNMENT_CENTER) -> void:
	var y := where.position.y + (where.size.y + font.get_ascent(px) - font.get_descent(px)) / 2
	draw_string(font, Vector2(where.position.x, y), text, align, where.size.x, px, color)


func _bar(at: Rect2, part: float, color: Color) -> void:
	_pen.round_rect(at, at.size.y / 2, Color("0a1110"))
	_pen.round_rect(Rect2(at.position + Vector2.ONE, Vector2(maxf((at.size.x - 2) * part, at.size.y - 2), at.size.y - 2)), at.size.y / 2 - 1, color)


func _draw() -> void:
	if game == null or game.dungeon == null:
		return
	var d: DUNGEON = game.dungeon
	var you: Dictionary = d.you
	var g: Dictionary = game.growth.of(you.dex)
	_pen.clear()
	_pen.rect(0, 0, 412, 360, Color("0d1615"))
	_map(d)
	_pen.round_rect(Rect2(SIDE, 33, WIDE, 104), 7, Color("1b2926"))
	var left: float = you.hp / you.most
	_bar(Rect2(SIDE + 62, 64, 132, 12), left, Color("7fdc6a") if left > 0.5 else Color("ffc14a") if left > 0.25 else Color("e0524a"))
	_bar(Rect2(SIDE + 62, 97, 132, 8), game.growth.progress(you.dex), Color("6fc4ee"))
	for i in you.types.size():
		_pen.round_rect(_chip(i), 7, COLORS[you.types[i]])
	var things: Array = d.found.keys()
	ART.stamp(_pen, "coin", SIDE + 14, 173)
	for i in mini(things.size(), 4):
		_pen.save()
		_pen.translate(SIDE + 74 + i * 36, 172)
		_pen.scale(0.72, 0.72)
		ART.stamp(_pen, things[i], 0, 0)
		_pen.restore()
	var all := buttons()
	for i in all.size():
		var where := box(i, all.size())
		_pen.round_rect(where, 7, (EMBER if all[i].on else Color("7a4a2c")) if i == 0 else BUTTON if all[i].on else Color("172220"))
		_pen.round_rect(_key(where, all[i]), 9, Color("0d1a18"))
		if all[i].has("item"):
			_pen.save()
			_pen.translate(where.end.x - 20, where.position.y + 20)
			_pen.scale(0.62, 0.62)
			_pen.alpha = 1.0 if all[i].on else 0.35
			ART.stamp(_pen, all[i].item, 0, 0)
			_pen.alpha = 1.0
			_pen.restore()
	_pen.flush(get_canvas_item())
	_text(DUNGEON.NAME, Rect2(12, 5, 200, 26), 20, BONE, BOLD, HORIZONTAL_ALIGNMENT_LEFT)
	_text("Floor %d of %d" % [d.floor_no, DUNGEON.FLOORS], Rect2(200, 5, 202, 26), 17, EMBER, BOLD, HORIZONTAL_ALIGNMENT_RIGHT)
	var still := WALKER.portrait(you.dex)
	var size: Vector2 = still[1].size * minf(1.7, 52 / maxf(still[1].size.y, still[1].size.x))
	draw_texture_rect_region(still[0], Rect2(Vector2(SIDE + 31, 74) - size / 2, size), still[1])
	_text(you.name, Rect2(SIDE + 62, 37, 90, 24), 17, BONE, BOLD, HORIZONTAL_ALIGNMENT_LEFT)
	_text("Level %d" % g.level, Rect2(SIDE + 128, 37, 68, 24), 16, EMBER, BOLD, HORIZONTAL_ALIGNMENT_RIGHT)
	_text("%d of %d HP" % [ceili(you.hp), roundi(you.most)], Rect2(SIDE + 62, 77, 132, 17), 14, BONE, FONT, HORIZONTAL_ALIGNMENT_RIGHT)
	_text("The highest level" if g.level >= GROWTH.MOST else "%d of %d exp" % [g.points, GROWTH.needed(g.level + 1)], Rect2(SIDE + 62, 106, 132, 17), 14, MOSS, FONT, HORIZONTAL_ALIGNMENT_RIGHT)
	for i in you.types.size():
		_text(you.types[i].capitalize(), _chip(i), 12, INK, BOLD)
	_text("Found", Rect2(SIDE, 141, 100, 18), 15, MOSS, FONT, HORIZONTAL_ALIGNMENT_LEFT)
	_text(str(d.coins), Rect2(SIDE + 28, 162, 40, 22), 17, Color("ffdf8f"), BOLD, HORIZONTAL_ALIGNMENT_LEFT)
	for i in mini(things.size(), 4):
		_text("x%d" % d.found[things[i]], Rect2(SIDE + 56 + i * 36, 184, 36, 16), 13, BONE, BOLD)
	_text("+%d exp%s" % [d.points, "" if d.levels == 0 else ", %d level%s" % [d.levels, "" if d.levels == 1 else "s"]], Rect2(SIDE, 198, WIDE, 18), 14, MOSS, FONT, HORIZONTAL_ALIGNMENT_LEFT)
	_text("Attacks: " + ", ".join(you.moves.map(func(move: String) -> String: return DUNGEON.FACTS.MOVES[move][0])), Rect2(12, 222, 390, 20), 15, BONE, FONT, HORIZONTAL_ALIGNMENT_LEFT)
	_text(_goal(d), Rect2(12, 246, 390, 24), 18, Color("ffcf8f"), BOLD, HORIZONTAL_ALIGNMENT_LEFT)
	_text("Steer with the stick. It attacks whoever is near by itself." if not d.on_stairs() else "You keep everything you found.", Rect2(12, 272, 390, 20), 14, MOSS, FONT, HORIZONTAL_ALIGNMENT_LEFT)
	for i in all.size():
		var where := box(i, all.size())
		var color := INK if i == 0 else BONE if all[i].on else Color("5d6f67")
		var key := _key(where, all[i])
		_text(all[i].key, key, 13, BONE, BOLD)
		if all[i].has("item"):
			_text(all[i].label, Rect2(where.position.x + 6, where.end.y - 21, 44, 18), 15, color, BOLD, HORIZONTAL_ALIGNMENT_LEFT)
			_text("x%d" % all[i].amount, Rect2(where.end.x - 42, where.end.y - 19, 38, 16), 13, color, BOLD, HORIZONTAL_ALIGNMENT_RIGHT)
		else:
			_text(all[i].label, Rect2(key.end.x + 2, where.position.y, where.end.x - key.end.x - 6, where.size.y), 18, color, BOLD)


func _goal(d: DUNGEON) -> String:
	if d.stairs != null:
		return "You beat the boss. The stairs lead home." if d.beat_boss() else "The stairs are open. Walk to them."
	if not d.boss.is_empty():
		return "Beat the boss. Step aside when it stands still."
	return "%d more to beat%s." % [d.left_to_beat(), ", then the boss comes" if d.floor_no == DUNGEON.FLOORS else " to open the stairs"]


static func _chip(i: int) -> Rect2:
	return Rect2(SIDE + 6 + i * 52, 120, 49, 14)


static func _key(where: Rect2, button: Dictionary) -> Rect2:
	return Rect2(where.position.x + 6, where.position.y + (5 if button.has("item") else 15), 20 if button.key.length() < 2 else 38, 20)


func _map(d: DUNGEON) -> void:
	_pen.round_rect(MAP.grow(3), 7, Color("070c0c"))
	_pen.round_rect(MAP, 5, Color("2c473b"))
	if d.stairs != null:
		var p: Vector2 = MAP.position + d.stairs / DUNGEON.SIZE * MAP.size
		_pen.ring(p.x, p.y, 9 + sin(game.now * 5) * 1.5, 2, Color("ffcf8f"))
		for i in 3:
			_pen.rect(p.x - 5 + i * 1.6, p.y + 3 - i * 3.4, 10 - i * 3.2, 2.8, Color("ffcf8f"))
	for drop in d.drops:
		_dot(drop.at, 1.6 if drop.item == "coin" else 2.6, Color("ffdf8f") if drop.item == "coin" else Color("9be3e0"))
	for foe in d.foes:
		_dot(foe.at, 6.0 if foe.boss else 2.6, Color("e0524a"))
	if d.goal != null:
		var p: Vector2 = MAP.position + d.goal / DUNGEON.SIZE * MAP.size
		_pen.ring(p.x, p.y, 5, 1.6, EMBER)
	_dot(d.you.at, 4, BONE)


func _dot(at: Vector2, r: float, color: Color) -> void:
	var p := MAP.position + at / DUNGEON.SIZE * MAP.size
	_pen.ellipse(p.x, p.y, r + 1.2, r + 1.2, Color("070c0c"))
	_pen.ellipse(p.x, p.y, r, r, color)
