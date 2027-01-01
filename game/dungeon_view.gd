extends Node2D
## The dungeon on the top screen: a mossy cave floor, your Pokémon and everyone that comes at it. The rules are in
## dungeon.gd; this follows them, and turns what is in `events` into sparks, numbers and sounds.

const PEN := preload("res://game/pen.gd")
const RAND := preload("res://game/rand.gd")
const SHEET := preload("res://game/sheet.gd")
const WALKER := preload("res://game/walker.gd")
const ART := preload("res://game/item_art.gd")
const FIG := preload("res://game/figures.gd")
const DUNGEON := preload("res://game/dungeon.gd")
const MOVE_ART := preload("res://game/move_art.gd")
const BOLD := preload("res://fonts/grenze-latin-700-normal.woff2")

const PIXEL := 5 / 3.0 # five of the Thor's for each pixel of a sprite
const BOSS_SIZE := 2.0 # times as big as others: owner
const MIDDLE := Vector2(320, 190)
const PAST_EDGE := 64.0 # how much of the wall the picture can show
const INK := Color("0a1011")
const MOST_MARKS := 46 # sparks and numbers at once; more than that nobody can see
const SNAP_EVERY := 0.11 # seconds between two sounds of a hit
const COLORS := {"": Color("efe3cc"), "grass": Color("7fdc6a"), "fire": Color("ff8f45"), "water": Color("6fc4ee"), "normal": Color("efe3cc"), "flying": Color("cfe6ee"),
	"bug": Color("b9d24a"), "rock": Color("c9b48a"), "ground": Color("d2a05a"), "dragon": Color("8f86f0"), "fairy": Color("f6a8cf"), "psychic": Color("f08ac0"),
	"fighting": Color("e0694a"), "dark": Color("8a7a96"), "poison": Color("b67ad6"), "electric": Color("ffe066"), "ice": Color("a6ecf2"), "ghost": Color("9a86d0"), "steel": Color("b4c2cc")}
const LASTS := {"spark": 0.28, "swing": 0.2, "blast": 0.3, "big": 0.4, "burst": 0.45, "puff": 0.4, "number": 0.6, "level": 1.1,
	"close": 0.5, "around": 0.7, "land": 0.5, "big_land": 0.75} # the last four are from move_art.gd
const MOST_MOVES := 5 # of those at once

var game: Node
var dungeon: DUNGEON

var _world := Node2D.new()
var _ground: Node2D
var _shine: Node2D
var _goods: Node2D
var _sorted := Node2D.new()
var _over := Words.new()
var _dark: Node2D
var _hud := Hud.new()
var _shadow: ArrayMesh
var _figures := {} # id of someone -> {node, sprite, one, lunge, way, flash, fade, foe, was}
var _marks: Array[Dictionary] = [] # {kind, at, time, ...}
var _was_in: DUNGEON
var _camera := Vector2.ZERO
var _shake := 0.0
var _quiet := 0.0 # seconds until the next sound of a hit
var _now := 0.0


## What flies about over everyone.
class Words extends Node2D:
	var view: Node2D
	var _pen := PEN.new()

	func _process(_delta: float) -> void:
		if is_visible_in_tree():
			queue_redraw()

	func _draw() -> void:
		_pen.clear()
		view._sparks(_pen)
		_pen.flush(get_canvas_item())
		view._numbers(self)


## How many are left, and the health of the boss.
class Hud extends Node2D:
	var view: Node2D
	var _pen := PEN.new()

	func _process(_delta: float) -> void:
		if is_visible_in_tree():
			queue_redraw()

	func _draw() -> void:
		_pen.clear()
		view._bars(_pen)
		_pen.flush(get_canvas_item())
		view._counts(self)


func _ready() -> void:
	var pen := PEN.new()
	pen.ellipse(0, 0, 13, 4.6, Color(0, 0, 0, 0.42))
	_shadow = pen.mesh()
	add_child(_world)
	_ground = SHEET.make(_paint_ground)
	_shine = SHEET.make(_paint_shine, false, true)
	_goods = SHEET.make(_paint_goods, true)
	_sorted.y_sort_enabled = true
	_over.view = self
	_hud.view = self
	for layer: Node2D in [_ground, _shine, _goods, _sorted, _over]:
		_world.add_child(layer)
	_dark = SHEET.make(func(c: PEN) -> void:
		c.radial(0, 0, [[150, Color("05090a00")], [260, Color(0.02, 0.04, 0.035, 0.24)], [390, Color(0.02, 0.04, 0.035, 0.62)], [900, Color(0.02, 0.04, 0.035, 0.7)]], 48))
	add_child(_dark)
	add_child(_hud)


## A new run: everyone from the last one is gone.
func _enter() -> void:
	_was_in = dungeon
	for id: int in _figures:
		_figures[id].node.queue_free()
	_figures = {}
	_marks = []
	_shake = 0.0
	_camera = _frame(dungeon.you.at)
	_ground.queue_redraw()
	_shine.queue_redraw()


## Where the middle of the picture is: not far past the walls.
static func _frame(at: Vector2) -> Vector2:
	return at.clamp(Vector2(320, 190) - Vector2.ONE * PAST_EDGE, Vector2.ONE * (DUNGEON.SIZE + PAST_EDGE) - Vector2(320, 170))


func to_cave(at: Vector2) -> Vector2:
	return at - _world.position


func _figure(one: Dictionary) -> Dictionary:
	if _figures.has(one.id):
		return _figures[one.id]
	var node := Node2D.new()
	var size: float = BOSS_SIZE if one.get("boss", false) else 1.0
	var shadow := MeshInstance2D.new()
	shadow.mesh = _shadow
	shadow.scale = Vector2.ONE * size
	node.add_child(shadow)
	var sprite := WALKER.new()
	sprite.become(one.dex)
	sprite.scale = Vector2.ONE * PIXEL * size
	node.add_child(sprite)
	_sorted.add_child(node)
	var out := {"node": node, "sprite": sprite, "one": one, "lunge": 0.0, "way": Vector2.ZERO, "flash": 0.0, "fade": 0.0 if one.has("stage") else 1.0, "foe": one.has("stage"), "was": one.at}
	_figures[one.id] = out
	return out


func step(delta: float, now: float) -> void:
	_now = now
	dungeon = game.dungeon
	if _was_in != dungeon:
		_enter()
	_quiet = maxf(_quiet - delta, 0)
	for event in dungeon.events:
		_show(event)
	dungeon.events.clear()
	var here := {}
	for one: Dictionary in [dungeon.you] + dungeon.foes:
		here[one.id] = true
		_pose(_figure(one), delta)
	for id: int in _figures.keys(): # who fainted fades away
		if here.has(id):
			continue
		var figure: Dictionary = _figures[id]
		figure.fade -= delta / 0.35
		figure.node.modulate = Color(1.5, 1.4, 1.4, maxf(figure.fade, 0))
		if figure.fade <= 0:
			figure.node.queue_free()
			_figures.erase(id)
	for mark in _marks:
		mark.time += delta
	_marks = _marks.filter(func(mark: Dictionary) -> bool: return mark.time < LASTS[mark.kind])
	_shake = move_toward(_shake, 0, delta * 3)
	var to := _frame(dungeon.you.at)
	_camera = to if _camera.distance_to(to) > 200 else _camera.lerp(to, 1 - exp(-delta * 11))
	_world.position = MIDDLE - _camera + Vector2(sin(now * 71), cos(now * 57)) * _shake * 5
	_dark.position = _world.position + dungeon.you.at - Vector2(0, 14)


func _pose(figure: Dictionary, delta: float) -> void:
	var one: Dictionary = figure.one
	var went: float = one.at.distance_to(figure.was)
	figure.was = one.at
	figure.lunge = maxf(figure.lunge - delta / 0.2, 0)
	figure.flash = maxf(figure.flash - delta / 0.16, 0)
	if figure.foe:
		figure.fade = minf(figure.fade + delta / 0.3, 1)
	var thrown: bool = one.get("push", Vector2.ZERO) != Vector2.ZERO
	var at: Vector2 = one.at + figure.way * sin(figure.lunge * PI) * 11
	if one.get("aim", 0.0) > DUNGEON.BOSS_GOES: # it draws back first
		at += Vector2(sin(_now * 60) * 1.6, 0) - one.way * 9
	figure.node.position = at
	figure.node.modulate = Color(1, 1, 1, figure.fade).lerp(Color(2.4, 1.9, 1.8, figure.fade), figure.flash)
	figure.sprite.play("Walk" if went > 0.05 and not thrown else "Idle", one.way, delta, went)


# --- What happened ---

func _mark(mark: Dictionary) -> void:
	if _marks.size() < MOST_MARKS:
		mark.time = 0.0
		_marks.append(mark)


## The attack's own animation. Returns false if it has none.
func _move(event: Dictionary, kind: String) -> bool:
	if not MOVE_ART.has(event.move):
		return false
	var others := _marks.filter(func(mark: Dictionary) -> bool: return mark.has("move"))
	if others.size() >= MOST_MOVES:
		_marks.erase(others[0])
	_marks.append({"kind": kind, "at": event.get("at", dungeon.you.at), "way": event.way, "move": event.move, "look": MOVE_ART.look_of(event.move, event.turn), "time": 0.0})
	return true


func _show(event: Dictionary) -> void:
	if event.get("words", "") != "":
		game.say(event.words, 3)
	match event.kind:
		"hit":
			_show_hit(event)
		"swing":
			var figure := _figure(dungeon.you)
			figure.lunge = 1.0
			figure.way = event.way
			if not _move(event, "close"):
				_mark({"kind": "swing", "at": dungeon.you.at, "way": event.way.angle(), "color": COLORS[event.type]})
		"shoot":
			var figure := _figure(dungeon.you)
			figure.lunge = 0.6
			figure.way = event.way
		"blast":
			if event.big:
				_shake = 0.6
			if not _move(event, "big_land" if event.big else "land"):
				_mark({"kind": "big" if event.big else "blast", "at": event.at, "color": COLORS[event.type]})
		"burst":
			_shake = 0.8
			if not _move(event, "around"):
				_mark({"kind": "burst", "at": dungeon.you.at, "color": COLORS[event.type]})
		"faint":
			if _figures.has(event.who):
				_mark({"kind": "puff", "at": _figures[event.who].one.at})
		"level":
			game.sound.bell()
			_mark({"kind": "level", "at": dungeon.you.at})
			game.say("%s is level %d now." % [dungeon.you.name, event.level], 2.5)
		"heal":
			_mark({"kind": "number", "at": dungeon.you.at, "words": "+%d" % event.amount, "color": Color("7fdc6a")})
		"boss":
			_shake = 1.4
		"get":
			if event.item != "coin":
				game.say("Found: %s%s" % [game.CAMP.ITEMS[event.item].name, " x%d" % event.amount if event.amount > 1 else ""], 2.5)
				if event.item.ends_with("_egg") or event.item.ends_with("_chest"):
					game.sound.bell()


func _show_hit(event: Dictionary) -> void:
	if not _figures.has(event.on):
		return
	var on: Dictionary = _figures[event.on]
	var at: Vector2 = on.one.at
	var high := 30.0 * (BOSS_SIZE if on.one.get("boss", false) else 1.0)
	if _figures.has(event.by) and _figures[event.by].foe:
		_figures[event.by].lunge = 1.0
		_figures[event.by].way = _figures[event.by].one.at.direction_to(at)
	if event.amount == 0:
		_mark({"kind": "number", "at": at - Vector2(0, high), "words": "miss", "color": Color("b9c4bd")})
		return
	on.flash = 1.0
	_mark({"kind": "spark", "at": at - Vector2(0, high * 0.5), "color": COLORS[event.type], "turn": float(event.amount)})
	_mark({"kind": "number", "at": at - Vector2(0, high), "words": str(event.amount), "color": Color("ff8a78") if not on.foe else Color("ffb95c") if event.get("good", false) else Color("ffdf8f")})
	if not on.foe:
		_shake = maxf(_shake, 0.45)
	if _quiet <= 0:
		_quiet = SNAP_EVERY
		game.sound.snap()


func _sparks(c: PEN) -> void:
	if dungeon == null or dungeon.you.is_empty():
		return
	for id: int in _figures: # how everyone is doing, for who was hit
		var figure: Dictionary = _figures[id]
		var one: Dictionary = figure.one
		if one.hp <= 0 or figure.foe and (one.hp >= one.most or one.boss):
			continue
		var wide := 26.0 if figure.foe else 38.0
		var at: Vector2 = figure.node.position + Vector2(-wide / 2, 6)
		var left: float = one.hp / one.most
		c.rect(at.x, at.y, wide, 4.4, INK)
		c.rect(at.x + 1, at.y + 1, maxf((wide - 2) * left, 1.5), 2.4, Color("e0524a") if figure.foe else Color("7fdc6a") if left > 0.5 else Color("ffc14a") if left > 0.25 else Color("ff6a4a"))
	for bolt in dungeon.bolts:
		var color: Color = COLORS[DUNGEON.FACTS.MOVES[bolt.move][1]]
		var at: Vector2 = bolt.at - Vector2(0, 13)
		if MOVE_ART.has(bolt.move):
			MOVE_ART.flight(c, bolt.move, MOVE_ART.look_of(bolt.move, bolt.turn), bolt.from - Vector2(0, 13), at, bolt.way, _now, 1.5 if bolt.big else 1.0)
			continue
		var s := 1.9 if bolt.big else 1.0
		c.line([at - bolt.way * 13 * s, at], 5 * s, Color(color, 0.4))
		c.ellipse(at.x, at.y, 6.4 * s, 6.4 * s, INK)
		c.ellipse(at.x, at.y, 6.4 * s - 1.2, 6.4 * s - 1.2, color)
		c.ellipse(at.x - s, at.y - 1.4 * s, 2.4 * s, 2.2 * s, color.lightened(0.6))
	for mark in _marks:
		var k: float = mark.time / LASTS[mark.kind]
		var at: Vector2 = mark.at
		match mark.kind:
			"close": # with the body: it goes along with you
				MOVE_ART.close(c, mark.move, mark.look, dungeon.you.at - Vector2(0, 12), mark.way, k)
			"around":
				MOVE_ART.around(c, mark.move, mark.look, dungeon.you.at - Vector2(0, 12), mark.way, k)
			"land", "big_land":
				MOVE_ART.land(c, mark.move, mark.look, at - Vector2(0, 12), mark.way, k, 0.85 if mark.kind == "land" else 1.5)
			"spark":
				for i in 6:
					var a: float = i / 6.0 * TAU + mark.turn
					var r := 6 + FIG.ease_io(k) * (16 + i % 3 * 6)
					var s := (1 - k) * (4.2 - i % 3)
					c.ellipse(at.x + cos(a) * r, at.y + sin(a) * r * 0.8, s, s, mark.color)
			"swing": # a sweep in front of you
				var tip := []
				for i in 9:
					tip.append(at - Vector2(0, 12) + Vector2.from_angle(mark.way - 1.15 + i / 8.0 * 2.3) * Vector2(44 + k * 12, 38 + k * 10))
				var inner := []
				for i in 9:
					inner.push_front(at - Vector2(0, 12) + Vector2.from_angle(mark.way - 1.15 + i / 8.0 * 2.3) * Vector2(44 + k * 12, 38 + k * 10) * (1 - sin(i / 8.0 * PI) * 0.3))
				c.poly(tip + inner.slice(1, 8), Color(mark.color, 0.75 * (1 - k)))
			"blast":
				c.glow(at.x, at.y - 8, 30 + k * 16, mark.color, 0.8 * (1 - k))
				c.ring(at.x, at.y - 8, 8 + k * 24, 3 * (1 - k) + 0.6, Color(mark.color, 1 - k))
			"burst", "big":
				var r := (DUNGEON.BURST if mark.kind == "burst" else DUNGEON.BIG_BLAST) * FIG.ease_io(minf(k * 1.4, 1))
				c.glow(at.x, at.y - 8, r + 20, mark.color, 0.5 * (1 - k))
				c.ring(at.x, at.y - 8, r, 7 * (1 - k) + 1, Color(mark.color, 1 - k))
				for i in 12:
					var out := at + Vector2(0, -8) + Vector2.from_angle(i / 12.0 * TAU + 0.2) * r * 0.86
					c.ellipse(out.x, out.y, 5 * (1 - k), 5 * (1 - k), mark.color.lightened(0.3))
			"puff":
				for i in 6:
					var out := at + Vector2(0, -10) + Vector2.from_angle(i / 6.0 * TAU) * (6 + k * 18) * Vector2(1, 0.7)
					c.ellipse(out.x, out.y, 6 * (1 - k), 5 * (1 - k), Color(0.85, 0.9, 0.82, 0.55 * (1 - k)))
			"level":
				var you: Vector2 = dungeon.you.at
				for i in 3:
					c.ring(you.x, you.y - 6 - k * 46 + i * 13, 20, 2.4, Color(1, 0.87, 0.5, (1 - k) * 0.8))


func _numbers(on: Node2D) -> void:
	for mark in _marks:
		if mark.kind != "number":
			continue
		var k: float = mark.time / LASTS.number
		var at: Vector2 = mark.at + Vector2(-30, -4 - 18 * FIG.ease_io(minf(k * 2, 1)))
		var fade := clampf((1 - k) * 2.5, 0, 1)
		on.draw_string_outline(BOLD, at, mark.words, HORIZONTAL_ALIGNMENT_CENTER, 60, 18, 5, Color(INK, fade))
		on.draw_string(BOLD, at, mark.words, HORIZONTAL_ALIGNMENT_CENTER, 60, 18, Color(mark.color, fade))


# --- Over the picture ---

const COUNT := Rect2(232, 8, 176, 26)
const CHOICE := Rect2(160, 52, 320, 64)

func _bars(c: PEN) -> void:
	if dungeon == null or dungeon.you.is_empty():
		return
	var boss_here := dungeon.boss_here()
	if dungeon.resting:
		if dungeon.can_choose():
			c.round_rect(CHOICE, 9, Color(INK, 0.82))
			for i in 1 if dungeon.all_done() else 2:
				var at := _choice(i)
				c.ellipse(at.x, at.y, 11, 11, INK)
				c.ellipse(at.x, at.y, 9.6, 9.6, [Color("7fdc6a"), Color("e0524a")][i])
	elif not boss_here:
		c.round_rect(COUNT, 8, Color(INK, 0.72))
		c.round_rect(Rect2(COUNT.position + Vector2(8, 20), Vector2(160, 3)), 1.5, Color("2b3d38"))
		c.round_rect(Rect2(COUNT.position + Vector2(8, 20), Vector2(maxf(160.0 * dungeon.beaten / DUNGEON.to_beat(dungeon.wave), 3), 3)), 1.5, Color("7fdc6a"))
	if boss_here:
		c.round_rect(Rect2(160, 6, 320, 34), 8, Color(INK, 0.76))
		c.round_rect(Rect2(170, 26, 300, 8), 4, Color("3a2020"))
		c.round_rect(Rect2(170, 26, maxf(300.0 * dungeon.boss.hp / dungeon.boss.most, 8), 8), 4, Color("e0524a"))
	c.round_rect(Rect2(8, 8, 92, 26), 8, Color(INK, 0.72)) # your coins
	ART.stamp(c, "coin", 24, 21)


## Where the button of each choice is, after a boss.
func _choice(i: int) -> Vector2:
	return Vector2(262 if dungeon.all_done() else 192 + i * 160, 96)


func _counts(on: Node2D) -> void:
	if dungeon == null or dungeon.you.is_empty():
		return
	if dungeon.can_choose():
		on.draw_string(BOLD, CHOICE.position + Vector2(0, 24), "You beat every wave!" if dungeon.all_done() else "Wave %d is over. What now?" % dungeon.wave, HORIZONTAL_ALIGNMENT_CENTER, CHOICE.size.x, 19, Color("ffdf8f"))
		for i in 1 if dungeon.all_done() else 2:
			var at := _choice(i)
			on.draw_string(BOLD, at + Vector2(-10, 5), "AB"[i], HORIZONTAL_ALIGNMENT_CENTER, 20, 15, INK)
			on.draw_string(BOLD, at + Vector2(18, 6), "Go home" if i == 1 or dungeon.all_done() else "Go on", HORIZONTAL_ALIGNMENT_LEFT, 120, 18, Color("efe3cc"))
	elif dungeon.boss_here():
		on.draw_string(BOLD, Vector2(170, 22), "%s, level %d" % [dungeon.boss.name, dungeon.boss.level], HORIZONTAL_ALIGNMENT_CENTER, 300, 16, Color("ffdf8f"))
	elif not dungeon.resting:
		on.draw_string(BOLD, COUNT.position + Vector2(0, 15), "Wave %d: %d of %d" % [dungeon.wave, dungeon.beaten, DUNGEON.to_beat(dungeon.wave)], HORIZONTAL_ALIGNMENT_CENTER, COUNT.size.x, 15, Color("efe3cc"))
	on.draw_string(BOLD, Vector2(44, 27), str(dungeon.coins), HORIZONTAL_ALIGNMENT_LEFT, 54, 17, Color("ffdf8f"))


# --- The cave itself ---

func _paint_ground(c: PEN) -> void:
	if dungeon == null:
		return
	var r := RAND.new(38)
	var size := DUNGEON.SIZE
	c.rect(-420, -320, size + 840, size + 640, Color("0b1512"))
	c.rect(-10, -10, size + 20, size + 20, Color("22372f"))
	for i in 500: # earth and stone, light and dark
		var p := Vector2(r.next(), r.next()) * size
		var s := 20 + r.next() * 56
		c.ellipse(p.x, p.y, s, s * 0.5, [Color(Color("2b463a"), 0.55), Color(Color("1a2c27"), 0.5), Color(Color("38503a"), 0.4)][i % 3])
	for i in 230: # flat stones
		var p := Vector2(r.next(), r.next()) * size
		var s := 7 + r.next() * 13
		c.ellipse(p.x, p.y + 1.6, s, s * 0.52, Color("15231f"))
		c.ellipse(p.x, p.y, s, s * 0.5, Color("3f5750"))
		c.ellipse(p.x - s * 0.15, p.y - s * 0.08, s * 0.72, s * 0.32, Color("4d665d"))
	for i in 88: # cushions of moss
		var p := Vector2(r.next(), r.next()) * size
		for k in 7:
			var q := p + Vector2(r.next() * 80 - 40, r.next() * 40 - 20)
			var s := 9 + r.next() * 17
			c.ellipse(q.x, q.y + 1.5, s, s * 0.56, Color("20402a"))
			c.ellipse(q.x, q.y, s, s * 0.53, Color("3b6b3f"))
			c.ellipse(q.x - s * 0.1, q.y - s * 0.12, s * 0.75, s * 0.33, Color("4f8a4a"))
	for i in 1000: # blades, pebbles and leaves
		var p := Vector2(r.next(), r.next()) * size
		if i % 3 == 0:
			c.ellipse(p.x, p.y + 0.8, 2.8, 1.9, Color("14211d"))
			c.ellipse(p.x, p.y, 2.5, 1.6, Color("6b837a"))
		else:
			for k in 3:
				c.line([p + Vector2(k * 2 - 2, 0), p + Vector2(k * 3 - 3, -4 - r.next() * 4)], 1.1, Color("5da862") if i % 2 else Color("478f57"))
	_walls(c, r)
	for one: Array in _mushrooms():
		_mushroom(c, one[0], one[1])


## The rock round the floor: a wall that faces you at the back, lumps of stone with moss on the other sides.
func _walls(c: PEN, r: RAND) -> void:
	var size := DUNGEON.SIZE
	c.rect(-420, -320, size + 840, 322, Color("101d19"))
	c.bands(-10, size + 20, [[-46, Color("4b6158")], [-32, Color("38504a")], [0, Color("1d2e2a")]])
	c.bands(-10, size + 20, [[0, Color(0, 0, 0, 0.4)], [16, Color(0, 0, 0, 0)]])
	for i in 66: # cracks, and moss that hangs down
		var x := i * size / 65
		c.line([[x, -44], [x + r.next() * 8 - 4, -24], [x + r.next() * 10 - 5, -4]], 1.6, Color("14221f"))
		if r.next() < 0.72:
			var wide := 9 + r.next() * 16
			var long := 9 + r.next() * 20
			c.poly([[x - wide, -48], [x - wide * 0.5, -48 + long * 0.7], [x, -48 + long], [x + wide * 0.6, -48 + long * 0.6], [x + wide, -48]], Color("2c5535"))
			c.poly([[x - wide * 0.8, -48], [x - wide * 0.4, -50 + long * 0.55], [x, -50 + long * 0.8], [x + wide * 0.5, -50 + long * 0.45], [x + wide * 0.8, -48]], Color("4f8a4a"))
	for side in 4:
		for i in 61:
			var along := i * (size + 60) / 60 - 30
			var out := 15 + r.next() * 12
			var s := 20 + r.next() * 12
			var p: Vector2 = [Vector2(along, -50 - out), Vector2(along, size + out), Vector2(-out, along), Vector2(size + out, along)][side]
			c.ellipse(p.x, p.y + 3, s, s * 0.74, Color("070d0b"))
			c.ellipse(p.x, p.y, s, s * 0.7, Color("2b3e39"))
			c.ellipse(p.x - 3, p.y - 4, s * 0.72, s * 0.42, Color("3d544d"))
			if r.next() < 0.5:
				c.ellipse(p.x + 2, p.y - s * 0.3, s * 0.66, s * 0.3, Color("3b6b3f"))
				c.ellipse(p.x, p.y - s * 0.36, s * 0.45, s * 0.18, Color("5b9a52"))


## Where the light mushrooms grow, and how big.
func _mushrooms() -> Array:
	var r := RAND.new(20)
	var out := []
	for i in 31:
		var along := 30 + r.next() * (DUNGEON.SIZE - 60)
		out.append([Vector2(along, 14 + r.next() * 8) if i % 3 == 0 else Vector2(16 + r.next() * 10, along) if i % 3 == 1 else Vector2(DUNGEON.SIZE - 16 - r.next() * 10, along), 0.8 + r.next() * 0.6])
	for i in 22:
		out.append([Vector2(60 + r.next() * (DUNGEON.SIZE - 120), 60 + r.next() * (DUNGEON.SIZE - 120)), 0.6 + r.next() * 0.3])
	return out


static func _mushroom(c: PEN, at: Vector2, size: float) -> void:
	c.save()
	c.translate(at.x, at.y)
	c.scale(size, size)
	for s: Array in [[-8, 9, 6.5], [7, 7, 5.5], [0, 15, 9]]:
		c.ellipse(s[0] + 1, 1, s[2] * 0.7, 2, Color(0, 0, 0, 0.35))
		c.line([[s[0], 0], [s[0], -s[1]]], 3.6, INK)
		c.line([[s[0], 0], [s[0], -s[1]]], 2.2, Color("d8e6d0"))
		c.ellipse(s[0], -s[1], s[2] + 1, s[2] * 0.62 + 1, INK)
		c.ellipse(s[0], -s[1], s[2], s[2] * 0.62, Color("4fb59a"))
		c.ellipse(s[0] - s[2] * 0.2, -s[1] - s[2] * 0.16, s[2] * 0.62, s[2] * 0.3, Color("a5ecd0"))
	c.restore()


func _paint_shine(c: PEN) -> void:
	if dungeon != null:
		for one: Array in _mushrooms():
			c.glow(one[0].x, one[0].y - 10, 58 * one[1], Color("2fa684"), 0.42)


func _stairs(c: PEN) -> void:
	c.ellipse(0, 2, 37, 25, Color("16231f"))
	for i in 12:
		var a := i / 12.0 * TAU
		c.ellipse(cos(a) * 33, sin(a) * 21 + 1, 8, 6, INK)
		c.ellipse(cos(a) * 33, sin(a) * 21, 6.8, 4.8, Color("6b837a") if i % 2 else Color("4f8a4a"))
	c.round_rect(Rect2(-22, -16, 44, 34), 5, INK)
	for i in 5:
		var wide := 40 - i * 3.4
		c.rect(-wide / 2, 11 - i * 6.4, wide, 6.4, Color("10191b"))
		c.rect(-wide / 2, 11 - i * 6.4, wide, 3.8, Color("8ba39a").lerp(Color("1b2a2d"), i / 5.0))


func _paint_goods(c: PEN) -> void:
	if dungeon == null:
		return
	for drop in dungeon.drops:
		var at: Vector2 = drop.at
		var hop := absf(sin(minf(drop.time / 0.35, 1) * PI)) * 16 + sin(_now * 4 + at.x) * 1.5
		c.ellipse(at.x, at.y + 2, 7, 2.6, Color(0, 0, 0, 0.35))
		var big := 1.15 if drop.item.ends_with("_chest") or drop.item.ends_with("_egg") else 0.72
		c.save()
		c.translate(at.x, at.y - 7 - hop)
		c.scale(big, big)
		ART.stamp(c, drop.item, 0, 0)
		c.restore()
