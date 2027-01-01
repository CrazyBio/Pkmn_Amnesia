extends Node2D
## The dungeon on the top screen. The rules in dungeon.gd are done with a turn at once; this plays it: first everyone
## walks, then what is in `events` happens one after the other. `busy` says whether you have to wait for that.

const PEN := preload("res://game/pen.gd")
const RAND := preload("res://game/rand.gd")
const SHEET := preload("res://game/sheet.gd")
const TRAINER := preload("res://game/trainer.gd")
const WALKER := preload("res://game/walker.gd")
const LAND := preload("res://game/land_art.gd")
const ART := preload("res://game/item_art.gd")
const FIG := preload("res://game/figures.gd")
const DUNGEON := preload("res://game/dungeon.gd")
const BOLD := preload("res://fonts/grenze-latin-700-normal.woff2")

const CELL := 40.0 # a PMD tile of 24 pixels, each five of the Thor's wide
const PIXEL := 5 / 3.0
const YOU := 1.06
const STEP := 0.19 # seconds from one cell to the next
const MIDDLE := Vector2(320, 190)
const INK := Color("0a1011")
const LONG := {"hit": 0.42, "faint": 0.4, "heal": 0.35, "wake": 0.7, "get": 0.0}
const STRIKES := 0.16 # seconds into a hit that it lands
const COLORS := {"": Color("efe3cc"), "grass": Color("7fdc6a"), "fire": Color("ff8f45"), "water": Color("6fc4ee"), "normal": Color("efe3cc"), "flying": Color("cfe6ee"),
	"bug": Color("b9d24a"), "rock": Color("c9b48a"), "ground": Color("d2a05a"), "dragon": Color("8f86f0"), "fairy": Color("f6a8cf"), "psychic": Color("f08ac0"),
	"fighting": Color("e0694a"), "dark": Color("8a7a96"), "poison": Color("b67ad6")}

var game: Node
var dungeon: DUNGEON

var _world := Node2D.new()
var _ground: Node2D
var _shine: Node2D
var _goods: Node2D
var _sorted := Node2D.new()
var _fog: Node2D
var _over := Words.new()
var _dark: Node2D
var _figures := {} # id of someone -> {node, sprite, at, way, hp, push, fade, seen}
var _you_step := 0.0
var _you_pace := 0.0
var _you_view := TRAINER.View.FRONT
var _line: Array[Dictionary] = [] # events that still have to be shown
var _act := {}
var _act_time := 0.0
var _struck := false
var _floor_was := [null, 0]
var _version := -1
var _walking := false
var _nearly := false # the last step ends within this frame
var _camera := Vector2.ZERO
var _shake := 0.0
var _now := 0.0


## Numbers and sparks over everyone.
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


func _ready() -> void:
	add_child(_world)
	_ground = SHEET.make(_paint_ground)
	_shine = SHEET.make(_paint_shine, false, true)
	_goods = SHEET.make(_paint_goods)
	_fog = SHEET.make(_paint_fog)
	_sorted.y_sort_enabled = true
	_over.view = self
	for layer: Node2D in [_ground, _shine, _goods, _sorted, _fog, _over]:
		_world.add_child(layer)
	_dark = SHEET.make(func(c: PEN) -> void:
		c.radial(0, 0, [[70, Color("05090a00")], [170, Color(0.02, 0.035, 0.04, 0.28)], [330, Color(0.02, 0.035, 0.04, 0.8)], [900, Color(0.02, 0.035, 0.04, 0.9)]], 48))
	_dark.position = MIDDLE - Vector2(0, 14)
	add_child(_dark)
	TRAINER.prepare()


static func spot(at: Vector2i) -> Vector2:
	return Vector2(at) * CELL + Vector2(CELL / 2, CELL / 2 + 9)


## A new run or a new floor: everyone stands where they are.
func _enter_floor() -> void:
	_floor_was = [dungeon, dungeon.floor_no]
	for id: int in _figures:
		_figures[id].node.queue_free()
	_figures = {}
	_line = []
	_act = {}
	_shake = 0.0
	_version = -1
	for one: Dictionary in dungeon.team + dungeon.foes:
		_figure(one)
	_camera = spot(dungeon.you().at)
	_ground.queue_redraw()
	_shine.queue_redraw()


func _figure(one: Dictionary) -> Dictionary:
	if _figures.has(one.id):
		return _figures[one.id]
	var node := Node2D.new()
	var guard: bool = one.get("guard", false)
	var wide := 1.5 if guard else 1.0
	node.add_child(SHEET.make(func(c: PEN) -> void: c.ellipse(0, 0, 13 * wide, 4.6 * wide, Color(0, 0, 0, 0.42))))
	var out := {"node": node, "sprite": null, "at": spot(one.at), "way": Vector2(one.way), "hp": one.hp, "most": one.most, "push": Vector2.ZERO, "fade": 1.0, "foe": one.has("awake"), "one": one}
	if one.dex == 0:
		node.add_child(SHEET.make(func(c: PEN) -> void:
			c.scale(YOU, YOU)
			TRAINER.draw(c, _you_view, out.way, _you_step, _you_pace, _now), true))
	else:
		var sprite := WALKER.new()
		sprite.become(one.dex)
		sprite.scale = Vector2.ONE * PIXEL * (1.4 if guard else 1.0)
		node.add_child(sprite)
		out.sprite = sprite
	_sorted.add_child(node)
	_figures[one.id] = out
	return out


func busy() -> bool:
	return not _act.is_empty() or not _line.is_empty() or (_walking and not _nearly) or dungeon == null or _floor_was != [dungeon, dungeon.floor_no]


func step(delta: float, now: float) -> void:
	_now = now
	dungeon = game.dungeon
	if _floor_was != [dungeon, dungeon.floor_no]:
		_enter_floor()
	_line.append_array(dungeon.events)
	dungeon.events.clear()
	if _version != dungeon.version:
		_version = dungeon.version
		_goods.queue_redraw()
		_fog.queue_redraw()
	_move_all(delta)
	if not _walking:
		_play(delta)
	_shake = move_toward(_shake, 0, delta * 3)
	var you: Vector2 = _figures[dungeon.you().id].at
	_camera = you if _camera.distance_to(you) > 200 else _camera.lerp(you, 1 - exp(-delta * 14))
	_world.position = (MIDDLE - _camera + Vector2(sin(now * 71), cos(now * 57)) * _shake * 5).round()


func _move_all(delta: float) -> void:
	_walking = false
	_nearly = true
	var speed := CELL / STEP
	var here := {}
	for one: Dictionary in dungeon.team + dungeon.foes:
		here[one.id] = true
		var figure := _figure(one)
		var to := spot(one.at)
		var was: Vector2 = figure.at
		if was.distance_to(to) > CELL * 2.5:
			figure.at = to
			was = to
		figure.at = was.move_toward(to, speed * delta)
		if figure.at != was:
			figure.way = to - was
		if figure.at != to:
			_walking = true
			if figure.at.distance_to(to) > speed * delta:
				_nearly = false
		elif figure.at == was and _act.is_empty() and _line.is_empty():
			figure.way = Vector2(one.way)
			figure.hp = one.hp
		_pose(one, figure, was, delta)
	for id: int in _figures.keys(): # who fainted stays until that is shown
		if not here.has(id):
			var figure: Dictionary = _figures[id]
			if figure.fade <= 0 or not (_act.get("who", -1) == id or _line.any(func(e: Dictionary) -> bool: return e.get("who", -1) == id)):
				figure.node.queue_free()
				_figures.erase(id)
			else:
				_pose(figure.one, figure, figure.at, delta)


func _pose(one: Dictionary, figure: Dictionary, was: Vector2, delta: float) -> void:
	var went: float = figure.at.distance_to(was)
	figure.node.position = figure.at + figure.push
	figure.node.modulate.a = figure.fade
	figure.node.visible = not figure.foe or not _act.is_empty() or (dungeon.is_seen(one.at) and dungeon.sees_team(one.at))
	if one.dex == 0:
		_you_step += went / TRAINER.stride(figure.way) / YOU
		_you_pace = move_toward(_you_pace, 1.0 if went > 0 else 0.0, delta / 0.1)
		_you_view = TRAINER.view_for(figure.way, _you_view)
	else:
		figure.sprite.play("Walk" if went > 0 else "Idle", figure.way, delta if one.get("awake", true) else 0.0, went)


# --- What happens in a turn ---

func _play(delta: float) -> void:
	while _act.is_empty() and not _line.is_empty():
		_act = _line.pop_front()
		_act_time = 0.0
		_struck = false
		if _act.get("words", "") != "":
			game.say(_act.words, 2.2)
		if _act.kind == "get":
			game.say("You find %d %s." % [_act.amount, game.CAMP.ITEMS[_act.item].name.to_lower()], 2.5)
			_act = {}
		elif _act.kind == "hit" and not (_figures.has(_act.by) and _figures.has(_act.on)):
			_act = {}
	if _act.is_empty():
		return
	_act_time += delta
	match _act.kind:
		"hit":
			_play_hit()
		"faint":
			if _figures.has(_act.who):
				_figures[_act.who].fade = 1 - clampf(_act_time / LONG.faint, 0, 1)
		"heal":
			if _figures.has(_act.who):
				_figures[_act.who].hp = mini(_figures[_act.who].hp + _act.amount, _figures[_act.who].most) if not _struck else _figures[_act.who].hp
			_struck = true
		"wake":
			if _act.words != "":
				_shake = 1.0
	if _act_time >= LONG[_act.kind]:
		if _act.kind == "hit":
			_figures[_act.by].push = Vector2.ZERO
			_figures[_act.on].push = Vector2.ZERO
			_figures[_act.on].node.modulate = Color.WHITE
		_act = {}


func _play_hit() -> void:
	var by: Dictionary = _figures[_act.by]
	var on: Dictionary = _figures[_act.on]
	var way: Vector2 = (on.at - by.at).normalized()
	by.way = way
	var k := _act_time / STRIKES
	by.push = way * (sin(clampf(k, 0, 1.8) / 1.8 * PI) * (4.0 if _act.thrown else 15.0))
	if k < 1:
		return
	if not _struck:
		_struck = true
		on.hp = _act.left
		game.sound.snap(2 if _act.amount > 6 else 1)
		_shake = maxf(_shake, 0.9 if on.one.dex == 0 or by.one.get("guard", false) else 0.3)
	var after := clampf((_act_time - STRIKES) / 0.2, 0, 1)
	on.push = way * 6 * (1 - after) * sin(after * 20 + 1)
	on.node.modulate = Color(1, 1, 1).lerp(Color(2.2, 1.7, 1.6), 1 - after)


func _sparks(c: PEN) -> void:
	for id: int in _figures: # how everyone is doing, for who was hit
		var figure: Dictionary = _figures[id]
		if figure.hp >= figure.most or figure.fade < 1 or not figure.node.visible:
			continue
		var at: Vector2 = figure.node.position + Vector2(-15, 6)
		c.round_rect(Rect2(at, Vector2(30, 5)), 2.5, INK)
		var left: float = figure.hp / float(figure.most)
		c.round_rect(Rect2(at + Vector2(1, 1), Vector2(maxf(28 * left, 3), 3)), 1.5, Color("e0524a") if figure.foe else Color("7fdc6a") if left > 0.35 else Color("ffc14a"))
	if dungeon != null:
		for foe in dungeon.foes:
			if not foe.awake and _figures.has(foe.id) and _figures[foe.id].node.visible: # asleep
				for i in 2:
					var k := fposmod(_now * 0.5 + i * 0.5, 1.0)
					var z: Vector2 = _figures[foe.id].at + Vector2(10 + k * 9, -24 - k * 16)
					c.line([z, z + Vector2(6, 0), z + Vector2(0, 6), z + Vector2(6, 6)], 1.5, Color(0.9, 0.95, 1, sin(k * PI) * 0.8))
	if _act.get("kind", "") == "hit":
		var on: Vector2 = _figures[_act.on].at + Vector2(0, -16)
		var by: Vector2 = _figures[_act.by].at + Vector2(0, -18)
		var color: Color = COLORS[_act.type]
		if _act.thrown and _act_time < STRIKES:
			var k := _act_time / STRIKES
			var at := by.lerp(on, k) - Vector2(0, sin(k * PI) * 16)
			c.ellipse(at.x, at.y, 5, 4.4, INK)
			c.ellipse(at.x, at.y, 4, 3.4, Color("93a39a"))
		elif _act_time > STRIKES:
			var k := clampf((_act_time - STRIKES) / 0.26, 0, 1)
			c.glow(on.x, on.y, 34, color, 0.7 * (1 - k))
			for i in 9:
				var a: float = i / 9.0 * TAU + _act.amount
				var r := 8 + FIG.ease_io(k) * (20 + i % 3 * 7)
				var s := (1 - k) * (4.4 - i % 3)
				c.ellipse(on.x + cos(a) * r, on.y + sin(a) * r * 0.8, s + 1, s + 1, Color(INK, 1 - k))
				c.ellipse(on.x + cos(a) * r, on.y + sin(a) * r * 0.8, s, s, color)


func _numbers(on: Node2D) -> void:
	var what: String = _act.get("kind", "")
	if what not in ["hit", "heal"] or (what == "hit" and _act_time < STRIKES):
		return
	var who: int = _act.on if what == "hit" else _act.who
	if not _figures.has(who):
		return
	var at: Vector2 = _figures[who].at + Vector2(-30, -42 - 16 * clampf((_act_time - STRIKES * int(what == "hit")) / 0.25, 0, 1))
	var words := str(_act.amount) if what == "hit" else "+%d" % _act.amount
	on.draw_string_outline(BOLD, at, words, HORIZONTAL_ALIGNMENT_CENTER, 60, 22, 6, INK)
	on.draw_string(BOLD, at, words, HORIZONTAL_ALIGNMENT_CENTER, 60, 22, Color("7fdc6a") if what == "heal" else Color("ffdf8f") if _figures[who].foe else Color("ff8a78"))


# --- The cave itself ---

func _paint_ground(c: PEN) -> void:
	if dungeon == null:
		return
	var r := RAND.new(dungeon.floor_no * 31 + dungeon.stairs.x * 7 + dungeon.stairs.y)
	c.rect(-400, -300, DUNGEON.WIDE * CELL + 800, DUNGEON.HIGH * CELL + 600, Color("0c1415"))
	var open: Array[Vector2i] = []
	var rock: Array[Vector2i] = []
	for y in DUNGEON.HIGH:
		for x in DUNGEON.WIDE:
			var at := Vector2i(x, y)
			if dungeon.is_open(at):
				open.append(at)
			elif range(9).any(func(i: int) -> bool: return dungeon.is_open(at + Vector2i(i % 3 - 1, i / 3 - 1))):
				rock.append(at)
	for at in rock: # the top of the rock, with lumps
		var p := Vector2(at) * CELL
		c.rect(p.x - 1, p.y - 1, CELL + 2, CELL + 2, Color("18262a"))
	for at in rock:
		var p := Vector2(at) * CELL
		for i in 3:
			var q := p + Vector2(6 + r.next() * 28, 6 + r.next() * 24)
			var s := 5 + r.next() * 7
			c.ellipse(q.x, q.y + 1.5, s, s * 0.7, Color("111c1f"))
			c.ellipse(q.x, q.y, s, s * 0.66, Color("22353a"))
	for at in open:
		var p := Vector2(at) * CELL
		c.rect(p.x - 0.5, p.y - 0.5, CELL + 1, CELL + 1, Color("2c474b") if (at.x + at.y) % 2 else Color("294246"))
	for at in open: # slabs, cracks and pebbles
		var p := Vector2(at) * CELL
		if r.next() < 0.5:
			var q := p + Vector2(8 + r.next() * 22, 10 + r.next() * 20)
			c.ellipse(q.x, q.y, 7 + r.next() * 7, 3 + r.next() * 3, Color("335257"))
		if r.next() < 0.3:
			var q := p + Vector2(8 + r.next() * 20, 8 + r.next() * 22)
			c.line([q, q + Vector2(6, 3 - r.next() * 6), q + Vector2(12, r.next() * 5)], 1.2, Color("1d3135"))
		if r.next() < 0.35:
			var q := p + Vector2(6 + r.next() * 28, 8 + r.next() * 26)
			c.ellipse(q.x, q.y + 0.8, 2.6, 1.8, Color("1a2b2f"))
			c.ellipse(q.x, q.y, 2.3, 1.5, Color("5d7a7a"))
	for at in open: # the edges: a wall that faces you, and a dark line elsewhere
		var p := Vector2(at) * CELL
		if not dungeon.is_open(at + Vector2i.UP):
			c.rect(p.x - 1, p.y - 32, CELL + 2, 33, INK)
			c.bands(p.x - 0.5, CELL + 1, [[p.y - 30, Color("5b7674")], [p.y - 24, Color("41595b")], [p.y - 1, Color("24383c")]])
			for i in 2:
				var q := p + Vector2(4 + r.next() * 30, -25 + r.next() * 6)
				c.line([q, q + Vector2(r.next() * 8 - 4, 8), q + Vector2(r.next() * 10 - 5, 17)], 1.5, Color("1b2c30"))
			c.line([[p.x - 0.5, p.y - 30], [p.x + 12, p.y - 31 + r.next() * 3], [p.x + 27, p.y - 30 + r.next() * 3], [p.x + CELL + 0.5, p.y - 30]], 2, Color("7f9c97"))
			c.bands(p.x, CELL, [[p.y, Color(0, 0, 0, 0.42)], [p.y + 13, Color(0, 0, 0, 0)]])
		if not dungeon.is_open(at + Vector2i.DOWN):
			c.line([[p.x - 1, p.y + CELL], [p.x + 14, p.y + CELL - r.next() * 3], [p.x + 28, p.y + CELL - r.next() * 3], [p.x + CELL + 1, p.y + CELL]], 3.4, INK)
			c.line([[p.x, p.y + CELL + 2.4], [p.x + CELL, p.y + CELL + 2.4]], 1.6, Color("3b5558"))
		for side: int in [-1, 1]:
			if not dungeon.is_open(at + Vector2i(side, 0)):
				var x := p.x + (CELL if side > 0 else 0.0)
				c.line([[x, p.y - 1], [x - side * r.next() * 3, p.y + 14], [x - side * r.next() * 3, p.y + 27], [x, p.y + CELL + 1]], 3.4, INK)
				c.line([[x + side * 2.2, p.y], [x + side * 2.2, p.y + CELL]], 1.4, Color("34494c"))
	for one: Array in _crystals():
		_crystal(c, one[0], one[1])
	if dungeon.stairs != DUNGEON.NOWHERE:
		_stairs(c, Vector2(dungeon.stairs) * CELL)


## Where crystals grow: on some of the walls that face you.
func _crystals() -> Array:
	var out := []
	for y in DUNGEON.HIGH:
		for x in DUNGEON.WIDE:
			var at := Vector2i(x, y)
			if dungeon.is_open(at) and not dungeon.is_open(at + Vector2i.UP) and (x * 7 + y * 13 + dungeon.floor_no * 5) % 9 == 0:
				out.append([Vector2(at) * CELL + Vector2(12 + x % 3 * 7, -3), 0.55 + (x * 3 + y) % 4 * 0.1])
	return out


func _crystal(c: PEN, at: Vector2, size: float) -> void:
	c.save()
	c.translate(at.x, at.y)
	c.scale(size, size)
	for s: Array in [[-8, 17, -0.35], [8, 20, 0.3], [0, 29, 0]]:
		c.poly([[s[0] - 5, 2], [s[0] - 5 + s[2] * 10, -s[1] * 0.7], [s[0] + s[2] * 14, -s[1]], [s[0] + 5 + s[2] * 10, -s[1] * 0.7], [s[0] + 5, 2]], Color("0b2a33"))
		c.poly([[s[0] - 3.6, 1], [s[0] - 3.6 + s[2] * 10, -s[1] * 0.7], [s[0] + s[2] * 14, -s[1] + 2], [s[0] + 3.6 + s[2] * 10, -s[1] * 0.7], [s[0] + 3.6, 1]], Color("4aa3ad"))
		c.poly([[s[0] - 3.6, 1], [s[0] - 3.6 + s[2] * 10, -s[1] * 0.7], [s[0] + s[2] * 14, -s[1] + 2], [s[0], 1]], Color("9be3e0"))
	c.restore()


func _stairs(c: PEN, p: Vector2) -> void:
	c.round_rect(Rect2(p.x + 3, p.y + 4, 34, 33), 4, INK)
	for i in 5:
		var y := p.y + 30 - i * 5.6
		var wide := 30 - i * 2.4
		c.rect(p.x + 20 - wide / 2, y, wide, 5.6, Color("10191b"))
		c.rect(p.x + 20 - wide / 2, y, wide, 3.2, Color("7c938f").lerp(Color("1b2a2d"), i / 5.0))


func _paint_shine(c: PEN) -> void:
	if dungeon == null:
		return
	for one: Array in _crystals():
		c.glow(one[0].x, one[0].y - 10, 62, Color("2f9aa6"), 0.42)
	if dungeon.stairs != DUNGEON.NOWHERE:
		var at := spot(dungeon.stairs)
		c.glow(at.x, at.y - 10, 44, Color("ffcf8f"), 0.3)
	if dungeon.chest != DUNGEON.NOWHERE:
		var at := spot(dungeon.chest)
		c.glow(at.x, at.y - 12, 70, Color("ffb35a"), 0.5)


func _paint_goods(c: PEN) -> void:
	if dungeon == null:
		return
	for at: Vector2i in dungeon.things:
		var p := spot(at) + Vector2(0, -8)
		c.ellipse(p.x, p.y + 9, 11, 3.6, Color(0, 0, 0, 0.35))
		c.save()
		c.translate(p.x, p.y)
		c.scale(0.72, 0.72)
		ART.stamp(c, dungeon.things[at][0], 0, 0)
		c.restore()
	if dungeon.chest != DUNGEON.NOWHERE:
		_chest(c, spot(dungeon.chest), dungeon.over == "won")


func _chest(c: PEN, p: Vector2, open: bool) -> void:
	c.ellipse(p.x, p.y, 19, 5, Color(0, 0, 0, 0.42))
	c.rect(p.x - 17, p.y - 17, 34, 18, INK)
	c.rect(p.x - 15.4, p.y - 15.4, 30.8, 14.8, Color("a5683a"))
	c.rect(p.x - 15.4, p.y - 9, 30.8, 2, Color("7c4a28"))
	if open:
		c.round_rect(Rect2(p.x - 17, p.y - 33, 34, 15), 5, INK)
		c.round_rect(Rect2(p.x - 15, p.y - 31, 30, 12), 4, Color("7c4a28"))
		c.rect(p.x - 14, p.y - 20, 28, 5, Color("ffdf8f"))
	else:
		c.round_rect(Rect2(p.x - 18, p.y - 28, 36, 14), 6, INK)
		c.round_rect(Rect2(p.x - 16.4, p.y - 26.4, 32.8, 10.6), 5, Color("bf7f48"))
	for x: float in [-12.0, 9.0]:
		c.rect(p.x + x, p.y - 15, 3, 14.4, Color("e0b455"))
	if not open:
		c.rect(p.x - 4, p.y - 18, 8, 9, INK)
		c.rect(p.x - 2.8, p.y - 16.8, 5.6, 6.6, Color("ffdf8f"))


## What you haven't seen yet is black.
func _paint_fog(c: PEN) -> void:
	if dungeon == null:
		return
	var dark := Color("06090a")
	for y in range(-7, DUNGEON.HIGH + 7):
		var from := -11
		for x in range(-10, DUNGEON.WIDE + 11):
			var hidden := x < DUNGEON.WIDE + 10 and not dungeon.is_seen(Vector2i(x, y))
			if hidden and from < -10:
				from = x
			elif not hidden and from >= -10:
				c.rect(from * CELL - 0.5, y * CELL - 0.5, (x - from) * CELL + 1, CELL + 1, dark)
				from = -11
	for y in DUNGEON.HIGH: # and it begins softly
		for x in DUNGEON.WIDE:
			if not dungeon.is_seen(Vector2i(x, y)):
				continue
			for i in 4:
				if not dungeon.is_seen(Vector2i(x, y) + DUNGEON.WAYS[i]):
					c.save()
					c.translate((x + 0.5) * CELL, (y + 0.5) * CELL)
					c.rotate([0.0, -PI / 2, PI, PI / 2][i])
					c.bands(-CELL / 2, CELL, [[CELL / 2 - 26, Color(dark, 0)], [CELL / 2, dark]])
					c.restore()
