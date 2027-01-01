extends Node2D
## The dungeon on the bottom screen: the whole floor with everyone on it, how your Pokémon is doing, what you found, the
## attacks on the four face buttons and a button for everything else.

const PEN := preload("res://game/pen.gd")
const ART := preload("res://game/item_art.gd")
const WALKER := preload("res://game/walker.gd")
const DUNGEON := preload("res://game/dungeon.gd")
const GROWTH := preload("res://game/growth.gd")
const MOVES := preload("res://game/moves.gd")
const MENU := preload("res://game/menu.gd")
const TYPES := preload("res://game/camp_view.gd").TYPES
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
var _types := {} # type -> its icon


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	visible = false


func _process(delta: float) -> void:
	visible = game.state == game.Mode.DUNGEON and game.dungeon != null
	_wait -= delta
	if visible and _types.is_empty():
		for type: String in MENU.TYPES:
			_types[type] = load(TYPES % type)
	if visible and _wait <= 0: # fifteen times a second is plenty for a map
		_wait = 1 / 15.0
		queue_redraw()


## Everything you can do now: [{key, label, call, on, item, amount, type, rest}]. First A, B, X and Y, then the others.
## After a boss A goes on and B goes home.
func buttons() -> Array:
	var d: DUNGEON = game.dungeon
	var berry := d.berry(game.camp)
	var hurt: bool = d.you.hp < d.you.most - 1
	var out := []
	for i in MOVES.SLOTS:
		var move: String = d.keys[i]
		var one := {"key": MOVES.BUTTONS[i], "label": "", "call": game.strike.bind(i), "on": false}
		if move != "":
			one.merge({"label": MOVES.name_of(move), "on": d.rests[i] <= 0, "type": DUNGEON.FACTS.MOVES[move][1], "rest": d.rests[i] / d.rest_of(move)}, true)
		out.append(one)
	if d.resting:
		var home := {"label": "Go home", "call": game.delve_down, "on": d.can_choose(), "way": true}
		for i in 4:
			out[i] = {"key": MOVES.BUTTONS[i], "label": "", "call": func() -> void: pass, "on": false}
		if d.all_done():
			out[0].merge(home, true)
		else:
			out[0].merge({"label": "Go on", "call": game.delve_on, "on": d.can_choose(), "way": true}, true)
			out[1].merge(home, true)
	out.append_array([
		{"key": "L1", "label": "Eat", "call": game.delve.bind("eat"), "on": hurt, "item": berry if berry != "" else "oran"},
		{"key": "R1", "label": "Heal", "call": game.delve.bind("feast"), "on": hurt, "item": "ration"},
		{"key": "Select", "label": "Sure?" if game.leaving() and not d.resting else "Home", "call": game.delve_home, "on": true},
	])
	for one: Dictionary in out.slice(4, 6):
		one.amount = d.stock(one.item, game.camp)
		one.on = one.on and one.amount > 0
	return out


## Two rows: the attacks, and the rest.
static func box(i: int) -> Rect2:
	return Rect2(10 + i * 98.5, 250, 96.5, 56) if i < 4 else Rect2(10 + (i - 4) * 131.5, 313, 129, 38)


func tap(at: Vector2) -> void:
	var all := buttons()
	for i in all.size():
		if box(i).has_point(at):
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
	var g: Dictionary = game.growth.of(you.who)
	_pen.clear()
	_pen.rect(0, 0, 412, 360, Color("0d1615"))
	_map(d)
	_pen.round_rect(Rect2(SIDE, 33, WIDE, 104), 7, Color("1b2926"))
	var left: float = you.hp / you.most
	_bar(Rect2(SIDE + 62, 64, 132, 12), left, Color("7fdc6a") if left > 0.5 else Color("ffc14a") if left > 0.25 else Color("e0524a"))
	_bar(Rect2(SIDE + 62, 97, 132, 8), game.growth.progress(you.who), Color("6fc4ee"))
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
		var where := box(i)
		if all[i].has("type"): # in the colour of its type, and filling up again while it rests
			var color: Color = COLORS[all[i].type]
			_pen.round_rect(where, 7, color.darkened(0.05) if all[i].on else color.darkened(0.72))
			if not all[i].on:
				var k: float = 1 - clampf(all[i].rest, 0, 1)
				_pen.round_rect(Rect2(where.position.x + 6, where.end.y - 8, where.size.x - 12, 4), 2, Color("0a1110"))
				_pen.round_rect(Rect2(where.position.x + 6, where.end.y - 8, maxf((where.size.x - 12) * k, 4), 4), 2, color)
		else:
			_pen.round_rect(where, 7, EMBER if all[i].has("way") and all[i].on else BUTTON if all[i].on else Color("172220"))
		_pen.round_rect(_key(where, all[i]), 9, Color("0d1a18"))
		if all[i].has("item"):
			_pen.save()
			_pen.translate(where.end.x - 37, where.get_center().y)
			_pen.scale(0.62, 0.62)
			_pen.alpha = 1.0 if all[i].on else 0.35
			ART.stamp(_pen, all[i].item, 0, 0)
			_pen.alpha = 1.0
			_pen.restore()
	_pen.flush(get_canvas_item())
	_text(DUNGEON.NAME, Rect2(12, 5, 200, 26), 20, BONE, BOLD, HORIZONTAL_ALIGNMENT_LEFT)
	_text("Wave %d of %d" % [d.wave, DUNGEON.WAVES], Rect2(200, 5, 202, 26), 17, EMBER, BOLD, HORIZONTAL_ALIGNMENT_RIGHT)
	var still := WALKER.portrait(you.dex)
	var size: Vector2 = still[1].size * minf(1.7, 52 / maxf(still[1].size.y, still[1].size.x))
	draw_texture_rect_region(still[0], Rect2(Vector2(SIDE + 31, 74) - size / 2, size), still[1])
	_text(you.name, Rect2(SIDE + 62, 37, 90, 24), 17, BONE, BOLD, HORIZONTAL_ALIGNMENT_LEFT)
	_text("Level %d" % g.level, Rect2(SIDE + 128, 37, 68, 24), 16, EMBER, BOLD, HORIZONTAL_ALIGNMENT_RIGHT)
	_text("%d of %d HP" % [ceili(you.hp), roundi(you.most)], Rect2(SIDE + 62, 77, 132, 17), 14, BONE, FONT, HORIZONTAL_ALIGNMENT_RIGHT)
	_text("The highest level" if g.level >= GROWTH.MOST else "%d of %d exp" % [g.points, GROWTH.needed(g.level + 1)], Rect2(SIDE + 62, 106, 132, 17), 14, MOSS, FONT, HORIZONTAL_ALIGNMENT_RIGHT)
	for i in you.types.size():
		draw_texture_rect(_types[you.types[i]], Rect2(SIDE + 32 - you.types.size() * 9 + i * 18, 112, 16, 16), false)
	_text("Found", Rect2(SIDE, 141, 100, 18), 15, MOSS, FONT, HORIZONTAL_ALIGNMENT_LEFT)
	_text(str(d.coins), Rect2(SIDE + 28, 162, 40, 22), 17, Color("ffdf8f"), BOLD, HORIZONTAL_ALIGNMENT_LEFT)
	for i in mini(things.size(), 4):
		_text("x%d" % d.found[things[i]], Rect2(SIDE + 56 + i * 36, 184, 36, 16), 13, BONE, BOLD)
	if things.size() > 4:
		_text("and %d more" % (things.size() - 4), Rect2(SIDE + 104, 141, 100, 18), 14, MOSS, FONT, HORIZONTAL_ALIGNMENT_RIGHT)
	_text("+%d exp%s" % [d.points, "" if d.levels == 0 else ", %d level%s" % [d.levels, "" if d.levels == 1 else "s"]], Rect2(SIDE, 198, WIDE, 18), 14, MOSS, FONT, HORIZONTAL_ALIGNMENT_LEFT)
	_text(_goal(d), Rect2(12, 220, 390, 24), 18, Color("ffcf8f"), BOLD, HORIZONTAL_ALIGNMENT_LEFT)
	for i in all.size():
		var where := box(i)
		var key := _key(where, all[i])
		_text(all[i].key, key, 13, BONE, BOLD)
		if i < 4:
			var color := INK if all[i].on else Color("93a59c")
			if all[i].has("type"):
				draw_texture_rect(_types[all[i].type], Rect2(where.end.x - 24, where.position.y + 6, 18, 18), false, Color.WHITE if all[i].on else Color(1, 1, 1, 0.5))
				if not all[i].on:
					_text("%d s" % ceili(d.rests[i]), Rect2(key.end.x, where.position.y + 5, where.end.x - key.end.x - 24, 20), 14, color, BOLD)
			var long: bool = BOLD.get_string_size(all[i].label, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x > where.size.x - 8
			_text(all[i].label, Rect2(where.position.x + 2, where.position.y + 27, where.size.x - 4, 20), 13 if long else 16, color, BOLD)
			continue
		var color := BONE if all[i].on else Color("5d6f67")
		_text(all[i].label, Rect2(key.end.x + 7, where.position.y, 60, where.size.y), 17, color, BOLD, HORIZONTAL_ALIGNMENT_LEFT)
		if all[i].has("item"):
			_text("x%d" % all[i].amount, Rect2(where.end.x - 32, where.position.y, 26, where.size.y), 14, color, BOLD, HORIZONTAL_ALIGNMENT_RIGHT)


func _goal(d: DUNGEON) -> String:
	if d.all_done():
		return "You beat every wave. Time to go home."
	if d.resting:
		return "Go on to wave %d, with %d Pokémon, or go home?" % [d.wave + 1, DUNGEON.to_beat(d.wave + 1)]
	if d.boss_here():
		return "Step aside when the boss stands still. %d others left." % d.left_to_beat()
	if d.pause > 0:
		return "%s begins in %d s." % ["Wave %d, with a boss," % (d.wave + 1) if DUNGEON.BOSSES.has(d.wave + 1) else "Wave %d, with %d Pokémon," % [d.wave + 1, DUNGEON.to_beat(d.wave + 1)], ceili(d.pause)]
	return "%d more to beat in this wave." % d.left_to_beat()


static func _key(where: Rect2, button: Dictionary) -> Rect2:
	if button.key.length() == 1:
		return Rect2(where.position + Vector2(5, 5), Vector2(20, 20))
	return Rect2(where.position.x + 6, where.get_center().y - 10, 28 if button.key.length() < 3 else 44, 20)


func _map(d: DUNGEON) -> void:
	_pen.round_rect(MAP.grow(3), 7, Color("070c0c"))
	_pen.round_rect(MAP, 5, Color("2c473b"))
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
