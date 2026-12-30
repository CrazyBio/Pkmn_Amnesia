extends Control
## Top screen: the Hollow, or the camp between expeditions. Draws only, the rules are in hollow.gd.

const ART := preload("res://game/creature_art.gd")
const SPECIES := preload("res://game/species.gd")
const FONT := preload("res://fonts/gabarito-latin-500-normal.woff2")
const TITLE := preload("res://fonts/gabarito-latin-800-normal.woff2")
const CELL := 40.0

var game: Node # main.gd
var t := 0.0
var camera := Vector2.ZERO
var spots := {} # actor id -> drawn position
var lunges := {} # actor id -> [direction, seconds left]
var flashes := {} # actor id -> seconds left
var floats: Array[Dictionary] = [] # rising numbers and rings
var toast := ""
var toast_left := 0.0


func _process(delta: float) -> void:
	t += delta
	toast_left -= delta
	var h: RefCounted = game.hollow
	if h != null:
		for a in h.actors:
			var target := _world(a.pos)
			var now: Vector2 = spots.get(a.id, target)
			spots[a.id] = target if now.distance_to(target) > CELL * 3 else now.lerp(target, 1.0 - exp(-delta * 18.0))
		camera = camera.lerp(spots[h.keeper.id], 1.0 - exp(-delta * 9.0))
	for id: int in lunges.keys():
		lunges[id][1] -= delta
		if lunges[id][1] <= 0:
			lunges.erase(id)
	for id: int in flashes.keys():
		flashes[id] -= delta
		if flashes[id] <= 0:
			flashes.erase(id)
	for f in floats:
		f.age += delta
	floats = floats.filter(func(f: Dictionary) -> bool: return f.age < 0.9)
	queue_redraw()


func new_floor() -> void:
	spots.clear()
	floats.clear()
	camera = _world(game.hollow.keeper.pos)


func play(events: Array) -> void:
	for e: Dictionary in events:
		match e.t:
			"say":
				toast = e.text
				toast_left = 2.6
			"hit":
				flashes[e.id] = 0.16
				floats.append({"pos": _world(e.pos), "text": str(e.n), "color": Color("ff8a6b"), "age": 0.0})
			"heal":
				floats.append({"pos": _world(e.pos), "text": "+%d" % e.n, "color": Color("9ccb5a"), "age": 0.0})
			"join":
				floats.append({"pos": _world(e.pos), "ring": true, "color": Color("f2b84b"), "age": 0.0})
			"ko":
				floats.append({"pos": _world(e.pos), "ring": true, "color": Color("8a8297"), "age": 0.0})
			"skill":
				floats.append({"pos": spots.get(e.id, camera), "ring": true, "color": Color("b8e6dc"), "age": 0.0})
			"lunge":
				lunges[e.id] = [(_world(e.at) - spots.get(e.id, _world(e.at))).normalized(), 0.14]
			"swing":
				lunges[e.id] = [Vector2(game.hollow.facing), 0.12]


func _world(p: Vector2i) -> Vector2:
	return (Vector2(p) + Vector2(0.5, 0.5)) * CELL


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("0e1319"))
	if game.hollow == null:
		_draw_camp()
	else:
		_draw_hollow()
	if toast_left > 0.0:
		_draw_toast()


func _draw_hollow() -> void:
	var h: RefCounted = game.hollow
	var offset := (size / 2.0 - camera).round()
	var first := Vector2i(((camera - size / 2.0) / CELL).floor())
	var last := Vector2i(((camera + size / 2.0) / CELL).ceil())
	for y in range(first.y, last.y + 1):
		for x in range(first.x, last.x + 1):
			var p := Vector2i(x, y)
			if h.is_explored(p):
				_draw_tile(h, p, Vector2(p) * CELL + offset)
	# Lantern light, on the ground but under the creatures
	var lamp: Vector2 = spots.get(h.keeper.id, camera) + offset
	var strength := 1.0 if h.oil > 40 else 0.35 + 0.2 * sin(t * 7.0)
	for i in 9:
		draw_circle(lamp, 210.0 - i * 20.0 + sin(t * 4.0 + i) * 1.5, Color(1.0, 0.72, 0.32, 0.016 * strength))
	for p: Vector2i in h.items:
		if h.visible.has(p):
			ART.item(self, h.items[p], _world(p) + offset, t)
	var order: Array = h.actors.filter(func(a: RefCounted) -> bool: return h.visible.has(a.pos))
	order.sort_custom(func(a: RefCounted, b: RefCounted) -> bool: return a.pos.y < b.pos.y)
	for a in order:
		_draw_actor(h, a, offset)
	for f in floats:
		var k: float = f.age / 0.9
		var color: Color = f.color
		color.a = 1.0 - k
		if f.has("ring"):
			draw_arc(f.pos + offset, 8 + k * 34, 0, TAU, 40, color, 3.0 * (1.0 - k) + 0.5, true)
		else:
			_text(f.pos + offset + Vector2(-20, -18 - k * 20), f.text, 18, color, 40, HORIZONTAL_ALIGNMENT_CENTER, TITLE)
	_draw_status(h)


func _draw_tile(h: RefCounted, p: Vector2i, at: Vector2) -> void:
	var lit: bool = h.visible.has(p)
	var shade := 1.0 if lit else 0.45
	var noise := ((p.x * 73 + p.y * 151 + p.x * p.y * 7) % 17) / 17.0
	var box := Rect2(at, Vector2(CELL, CELL))
	if h.tile(p) == 0:
		draw_rect(box, Color("1b2630").darkened(1.0 - shade))
		if h.tile(p + Vector2i.DOWN) != 0: # a wall face you can see
			draw_rect(Rect2(at + Vector2(0, CELL * 0.45), Vector2(CELL, CELL * 0.55)), Color("35505a").lerp(Color("2d444f"), noise).darkened(1.0 - shade))
			draw_rect(Rect2(at + Vector2(0, CELL * 0.45), Vector2(CELL, 3)), Color("6f9a4a").darkened(1.0 - shade))
			for i in 3:
				var x := fposmod(noise * 37.0 + i * 13.0, CELL - 4)
				draw_line(at + Vector2(x + 2, CELL * 0.45), at + Vector2(x + 2, CELL * (0.58 + 0.1 * ((i + p.x) % 3))), Color("6f9a4a").darkened(1.0 - shade), 2.0)
		return
	draw_rect(box, Color("4a4238").lerp(Color("544a3c"), noise).darkened(1.0 - shade))
	draw_line(at + Vector2(0, CELL), at + Vector2(CELL, CELL), Color(0, 0, 0, 0.13), 1.0)
	draw_line(at + Vector2(CELL, 0), at + Vector2(CELL, CELL), Color(0, 0, 0, 0.13), 1.0)
	if noise > 0.6:
		draw_circle(at + Vector2(8 + noise * 20, 28 - noise * 14), 2.2, Color("6b5f4c").darkened(1.0 - shade), true, -1, true)
	if h.tile(p + Vector2i.UP) == 0:
		draw_rect(Rect2(at, Vector2(CELL, 6)), Color(0, 0, 0, 0.22))
	if h.tile(p) == 2: # a spiral way down
		var c := at + Vector2(CELL, CELL) / 2.0
		draw_circle(c, 16, Color("0b0f14"), true, -1, true)
		for i in 4:
			draw_arc(c, 15.0 - i * 3.4, t * 0.4 + i * 0.7, t * 0.4 + i * 0.7 + 4.4, 24, Color("f2b84b").darkened(i * 0.18 + 1.0 - shade), 2.0, true)
	if h.traps.get(p, false):
		for i in 5:
			var foot := at + Vector2(8 + i * 6, 29 - (i % 2) * 9)
			draw_line(foot, foot + Vector2(2, -9), Color("c4566b").darkened(1.0 - shade), 2.0, true)


func _draw_actor(h: RefCounted, a: RefCounted, offset: Vector2) -> void:
	var at: Vector2 = spots.get(a.id, _world(a.pos)) + offset
	if lunges.has(a.id):
		at += lunges[a.id][0] * 10.0 * sin(lunges[a.id][1] / 0.14 * PI)
	if flashes.has(a.id):
		at.x += sin(t * 90.0) * 2.0
	var look := Vector2(h.facing) if a == h.keeper else Vector2(h.keeper.pos - a.pos).sign()
	if a == h.keeper: # shows which tile you would act on
		var front := _world(h.keeper.pos + h.facing) + offset
		draw_arc(front, 13, 0, TAU, 32, Color(0.95, 0.72, 0.3, 0.3), 1.5, true)
	elif a.mood == 2: # your own Kin stand on a green ring
		ART._oval(self, at + Vector2(0, 13), Vector2(17, 6.5), Color(0.61, 0.8, 0.35, 0.55))
	ART.draw(self, a.species, at, t + a.id, look, 1.22)
	if a.guard > 0:
		draw_arc(at, 19, 0, TAU, 36, Color(0.52, 0.83, 0.75, 0.75), 2.0, true)
	if a.stun > 0:
		for i in 3:
			draw_circle(at + Vector2(cos(t * 3 + i * TAU / 3) * 12, -20 + sin(t * 3 + i * TAU / 3) * 3), 2, Color("f2d06b"), true, -1, true)
	if a.mood == 0: # calm: can be befriended
		var pulse := 1.0 + sin(t * 4.0) * 0.12
		for i in 3:
			var full: bool = a.trust > i or SPECIES.DATA[a.species].befriend != "wait"
			if SPECIES.DATA[a.species].befriend == "wait":
				draw_circle(at + Vector2(-7 + i * 7, -28), 2.4 * pulse, Color("f2b84b") if full else Color("5a5562"), true, -1, true)
		if SPECIES.DATA[a.species].befriend == "feed":
			ART.item(self, "berry", at + Vector2(0, -29), t)
	if a.hp < a.max_hp:
		var w := 26.0
		draw_rect(Rect2(at + Vector2(-w / 2, 18), Vector2(w, 4)), Color("0e1319"))
		draw_rect(Rect2(at + Vector2(-w / 2, 18), Vector2(w * a.hp / a.max_hp, 4)), Color("e0604a") if a.mood == 1 else Color("9ccb5a"))


func _draw_status(h: RefCounted) -> void:
	draw_rect(Rect2(12, 12, 178, 46), Color(0.055, 0.075, 0.098, 0.82))
	_text(Vector2(22, 31), "Health", 13, Color("b8c4c2"))
	_text(Vector2(22, 49), "Lantern", 13, Color("b8c4c2"))
	_bar(Rect2(76, 21, 74, 9), float(h.keeper.hp) / h.keeper.max_hp, Color("e0604a"))
	_bar(Rect2(76, 39, 74, 9), float(h.oil) / h.OIL_MAX, Color("f2b84b"))
	_text(Vector2(156, 31), str(h.keeper.hp), 13, Color("f3ead7"))
	_text(Vector2(156, 49), str(h.oil), 13, Color("f3ead7"))
	if game.at_stairs():
		var last: bool = h.floor_no == h.FLOORS
		var box := Rect2(size.x / 2 - 150, size.y - 98, 300, 62)
		draw_rect(box, Color(0.055, 0.075, 0.098, 0.94))
		draw_rect(box, Color("f2b84b"), false, 1.5)
		_text(box.position + Vector2(0, 25), "The bottom of the Hollow" if last else "The way down", 17, Color("f2b84b"), 300, HORIZONTAL_ALIGNMENT_CENTER, TITLE)
		_text(box.position + Vector2(0, 47), "A: head home with your finds" if last else "A: go deeper      Y: head home", 14, Color("f3ead7"), 300, HORIZONTAL_ALIGNMENT_CENTER)


func _draw_camp() -> void:
	# A clearing at dusk with everyone you've befriended
	draw_rect(Rect2(0, 0, size.x, 200), Color("17252f"))
	for i in 9:
		var x := i * 82.0 - 20.0
		ART._blob(self, [Vector2(x, 210), Vector2(x + 20, 90 + (i % 3) * 22), Vector2(x + 55, 70 + (i % 4) * 18), Vector2(x + 100, 210)], Color("1f3640").lightened((i % 3) * 0.03))
	draw_rect(Rect2(0, 195, size.x, size.y - 195), Color("2b3a33"))
	ART._oval(self, Vector2(size.x / 2, 268), Vector2(250, 60), Color("3b4a38"))
	var fire := Vector2(size.x / 2, 262)
	for i in 10:
		draw_circle(fire, 150.0 - i * 13.0 + sin(t * 5.0 + i) * 2.0, Color(1.0, 0.62, 0.25, 0.022))
	for i in 3:
		var h := 26.0 - i * 7.0 + sin(t * 9.0 + i * 2) * 3.0
		ART._blob(self, [fire + Vector2(-9 + i * 2, 4), fire + Vector2(sin(t * 7 + i) * 3, -h), fire + Vector2(9 - i * 2, 4)], [Color("d9532f"), Color("f2933b"), Color("ffe08a")][i])
	draw_line(fire + Vector2(-14, 7), fire + Vector2(14, 3), Color("6b4a33"), 5, true)
	draw_line(fire + Vector2(-14, 3), fire + Vector2(14, 7), Color("7d583d"), 5, true)
	ART.draw(self, "keeper", Vector2(size.x / 2 - 70, 252), t, Vector2.RIGHT, 1.7)
	var kin: Array = game.save.kin
	for i in mini(kin.size(), 12):
		var angle := PI * 0.92 - i * PI * 0.92 / maxi(1, mini(kin.size(), 12) - 1) if kin.size() > 1 else 0.5
		var at := Vector2(size.x / 2 + 20 + cos(angle) * 190, 262 + sin(angle) * 44)
		ART.draw(self, kin[i].species, at, t + i * 1.7, Vector2(-1 if at.x > size.x / 2 else 1, 0), 1.5)
	_text(Vector2(0, 62), "Hollowkin", 46, Color("f2b84b"), size.x, HORIZONTAL_ALIGNMENT_CENTER, TITLE)
	_text(Vector2(0, 90), game.camp_line, 16, Color("f3ead7"), size.x, HORIZONTAL_ALIGNMENT_CENTER)
	_text(Vector2(0, 345), "Press A to enter the Hollow", 17, Color("f3ead7"), size.x, HORIZONTAL_ALIGNMENT_CENTER, TITLE)


func _draw_toast() -> void:
	var w := FONT.get_string_size(toast, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x + 28
	var alpha := clampf(toast_left * 3.0, 0, 1)
	var y := 108.0 if game.hollow == null else 20.0
	draw_rect(Rect2((size.x - w) / 2, y, w, 28), Color(0.055, 0.075, 0.098, 0.88 * alpha))
	_text(Vector2(0, y + 20), toast, 16, Color(0.95, 0.92, 0.84, alpha), size.x, HORIZONTAL_ALIGNMENT_CENTER)


func _bar(box: Rect2, amount: float, color: Color) -> void:
	draw_rect(box, Color("2a343d"))
	draw_rect(Rect2(box.position, Vector2(box.size.x * clampf(amount, 0, 1), box.size.y)), color)


func _text(at: Vector2, text: String, px: int, color: Color, width := -1.0, align := HORIZONTAL_ALIGNMENT_LEFT, font: Font = FONT) -> void:
	draw_string(font, at, text, align, width, px, color)
