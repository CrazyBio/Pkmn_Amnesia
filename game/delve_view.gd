extends Node2D
## The dungeon on the bottom screen: the map so far, your team, and a button for everything you can do.

const PEN := preload("res://game/pen.gd")
const ART := preload("res://game/item_art.gd")
const CAMP := preload("res://game/camp.gd")
const WALKER := preload("res://game/walker.gd")
const TRAINER := preload("res://game/trainer.gd")
const DUNGEON := preload("res://game/dungeon.gd")
const FONT := preload("res://fonts/grenze-latin-400-normal.woff2")
const BOLD := preload("res://fonts/grenze-latin-700-normal.woff2")
const BONE := Color("efe3cc")
const MOSS := Color("8fa58a")
const EMBER := Color("ff8f45")
const INK := Color("1c0f08")
const BUTTON := Color("22332f")
const MAP := Rect2(10, 34, 276, 184)
const DOT := 9.2 # a cell on the map
const TEAM := Rect2(294, 34, 108, 46)

var game: Node
var _pen := PEN.new()
var _was := []


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	visible = false


func _process(_delta: float) -> void:
	visible = game.state == game.Mode.DUNGEON and game.dungeon != null
	if not visible:
		return
	var d: DUNGEON = game.dungeon
	var is_now := [d.get_instance_id(), d.version, d.found.hash(), d.over, d.floor_no]
	if is_now != _was:
		_was = is_now
		queue_redraw()


## Everything you can do now: [{key, label, call, on, item, amount}]. The first is the big one.
func buttons() -> Array:
	var d: DUNGEON = game.dungeon
	if d.on_stairs():
		return [{"key": "A", "label": "Go down", "call": game.delve_down, "on": true}, {"key": "B", "label": "Go home", "call": game.delve_home, "on": true}]
	var berry := d.berry(game.camp)
	var out := [
		{"key": "A", "label": "Strike" if not d.foe_ahead().is_empty() else "Wait", "call": game.delve.bind("strike"), "on": true},
		{"key": "X", "label": "Throw", "call": game.delve.bind("stone"), "on": not d.in_line().is_empty(), "item": "stone"},
		{"key": "Y", "label": "Eat", "call": game.delve.bind("eat"), "on": d.team.any(func(one: Dictionary) -> bool: return one.hp < one.most), "item": berry if berry != "" else "oran"},
		{"key": "Start", "label": "", "call": game.delve.bind("feast"), "on": true, "item": "ration"},
	]
	for one: Dictionary in out.slice(1):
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


func _text(text: String, where: Rect2, px: int, color: Color, font: Font = FONT, align := HORIZONTAL_ALIGNMENT_CENTER) -> void:
	var y := where.position.y + (where.size.y + font.get_ascent(px) - font.get_descent(px)) / 2
	draw_string(font, Vector2(where.position.x, y), text, align, where.size.x, px, color)


func _draw() -> void:
	if game == null or game.dungeon == null:
		return
	var d: DUNGEON = game.dungeon
	_pen.clear()
	_pen.rect(0, 0, 412, 360, Color("0d1615"))
	_pen.round_rect(MAP.grow(3), 7, Color("070c0c"))
	_map(d)
	var members := d.team + d.down
	for i in members.size():
		var one: Dictionary = members[i]
		var at := TEAM.position + Vector2(0, i * 47)
		var awake: bool = one.hp > 0
		_pen.round_rect(Rect2(at, Vector2(TEAM.size.x, 43)), 6, Color("22332f") if awake else Color("2a1f1f"))
		_pen.round_rect(Rect2(at + Vector2(38, 28), Vector2(64, 7)), 3, Color("0a1110"))
		if awake:
			var left: float = one.hp / float(one.most)
			_pen.round_rect(Rect2(at + Vector2(39, 29), Vector2(maxf(62 * left, 5), 5)), 2.5, Color("7fdc6a") if left > 0.5 else Color("ffc14a") if left > 0.25 else Color("e0524a"))
		if one.dex == 0: # your face
			var c := at + Vector2(20, 23)
			_pen.ellipse(c.x, c.y - 2, 13, 13, TRAINER.INK)
			_pen.ellipse(c.x, c.y - 2, 12, 12, TRAINER.HAIR)
			_pen.ellipse(c.x, c.y + 2, 8.6, 7.6, TRAINER.SKIN)
			_pen.ellipse(c.x - 3.4, c.y + 2, 1.3, 2, TRAINER.INK)
			_pen.ellipse(c.x + 3.4, c.y + 2, 1.3, 2, TRAINER.INK)
			_pen.rect(c.x - 9, c.y + 9, 18, 5, TRAINER.SCARF)
	var all := buttons()
	for i in all.size():
		var where := box(i, all.size())
		_pen.round_rect(where, 7, EMBER if i == 0 else BUTTON if all[i].on else Color("172220"))
		_pen.round_rect(_key(where, all[i].key), 9, Color("0d1a18"))
		if all[i].has("item"):
			_pen.save()
			_pen.translate(where.end.x - 20, where.position.y + 20)
			_pen.scale(0.62, 0.62)
			_pen.alpha = 1.0 if all[i].on else 0.35
			ART.stamp(_pen, all[i].item, 0, 0)
			_pen.alpha = 1.0
			_pen.restore()
	var things := d.found.keys()
	for i in mini(things.size(), 8):
		_pen.save()
		_pen.translate(96 + i * 40, 252)
		_pen.scale(0.62, 0.62)
		ART.stamp(_pen, things[i], 0, 0)
		_pen.restore()
	_pen.flush(get_canvas_item())
	_text("Test dungeon", Rect2(12, 5, 200, 26), 20, BONE, BOLD, HORIZONTAL_ALIGNMENT_LEFT)
	_text("Floor %d of %d" % [d.floor_no, DUNGEON.FLOORS], Rect2(200, 5, 202, 26), 17, EMBER, BOLD, HORIZONTAL_ALIGNMENT_RIGHT)
	for i in members.size():
		var one: Dictionary = members[i]
		var at := TEAM.position + Vector2(0, i * 47)
		if one.dex > 0:
			var still := WALKER.portrait(one.dex)
			var size: Vector2 = still[1].size * minf(1.0, 40 / still[1].size.y)
			draw_texture_rect_region(still[0], Rect2(at + Vector2(20, 22) - size / 2, size), still[1], Color.WHITE if one.hp > 0 else Color(0.4, 0.4, 0.45))
		_text(game.save.name if one.dex == 0 else one.name, Rect2(at + Vector2(38, 5), Vector2(67, 18)), 13, BONE if one.hp > 0 else MOSS, BOLD, HORIZONTAL_ALIGNMENT_LEFT)
		_text("fainted" if one.hp <= 0 else "", Rect2(at + Vector2(38, 24), Vector2(64, 15)), 12, Color("e0a08a"))
	_text("Found:", Rect2(12, 240, 60, 24), 16, MOSS, FONT, HORIZONTAL_ALIGNMENT_LEFT)
	if things.is_empty():
		_text("nothing yet", Rect2(66, 240, 200, 24), 16, MOSS, FONT, HORIZONTAL_ALIGNMENT_LEFT)
	for i in mini(things.size(), 8):
		_text("x%d" % d.found[things[i]], Rect2(76 + i * 40, 262, 40, 16), 13, BONE, BOLD)
	_text("If you fall, you lose what you found here." if not d.on_stairs() else "Deeper, or home with what you found?", Rect2(10, 279, 392, 18), 14, MOSS)
	for i in all.size():
		var where := box(i, all.size())
		var color := INK if i == 0 else BONE if all[i].on else Color("5d6f67")
		_text(all[i].key, _key(where, all[i].key), 13, BONE, BOLD)
		var key := _key(where, all[i].key)
		if all[i].has("item"):
			_text(all[i].label, Rect2(where.position.x + 6, where.end.y - 21, 44, 18), 15, color, BOLD, HORIZONTAL_ALIGNMENT_LEFT)
			_text("x%d" % all[i].amount, Rect2(where.end.x - 42, where.end.y - 19, 38, 16), 13, color, BOLD, HORIZONTAL_ALIGNMENT_RIGHT)
		else:
			_text(all[i].label, Rect2(key.end.x + 2, where.position.y, where.end.x - key.end.x - 6, where.size.y), 19, color, BOLD)


func _key(where: Rect2, key: String) -> Rect2:
	var middle: bool = not game.dungeon.on_stairs() and key != "A"
	return Rect2(where.position.x + 6, where.position.y + (5 if middle else 15), 20 if key.length() < 2 else 38, 20)


func _map(d: DUNGEON) -> void:
	for y in DUNGEON.HIGH:
		for x in DUNGEON.WIDE:
			var at := Vector2i(x, y)
			if d.is_seen(at) and d.is_open(at):
				_pen.rect(MAP.position.x + x * DOT, MAP.position.y + y * DOT, DOT + 0.3, DOT + 0.3, Color("3f6468"))
	for at: Vector2i in d.things:
		if d.is_seen(at):
			_dot(at, 2, Color("9be3e0"))
	if d.is_seen(d.stairs):
		var p := MAP.position + Vector2(d.stairs) * DOT
		for i in 3:
			_pen.rect(p.x + 1 + i * 1.2, p.y + 6.4 - i * 2.4, 7.2 - i * 2.4, 2, Color("ffcf8f"))
	if d.chest != DUNGEON.NOWHERE and d.is_seen(d.chest):
		_dot(d.chest, 3, Color("ffcf4a"))
	for foe in d.foes:
		if d.is_seen(foe.at) and d.sees_team(foe.at):
			_dot(foe.at, 4.4 if foe.guard else 3, Color("e0524a"))
	for one: Dictionary in d.team.slice(1):
		_dot(one.at, 2.8, Color("7fdc6a"))
	_dot(d.you().at, 3.4, BONE)


func _dot(at: Vector2i, r: float, color: Color) -> void:
	var p := MAP.position + (Vector2(at) + Vector2(0.5, 0.5)) * DOT
	_pen.ellipse(p.x, p.y, r + 1.3, r + 1.3, Color("070c0c"))
	_pen.ellipse(p.x, p.y, r, r, color)
