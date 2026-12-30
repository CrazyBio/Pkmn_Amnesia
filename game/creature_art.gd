extends RefCounted
## Every creature is drawn in code from simple shapes, centred on `at`, about 28 units tall.
## `c` is any CanvasItem inside its _draw(). `look` is the facing direction. `t` is time for idle motion.

const INK := Color("12181f")
const BONE := Color("f3ead7")


static func draw(c: CanvasItem, species: String, at: Vector2, t: float, look := Vector2.DOWN, scale := 1.0) -> void:
	c.draw_set_transform(at, 0.0, Vector2.ONE * scale)
	_oval(c, Vector2(0, 11), Vector2(10, 3.5), Color(0, 0, 0, 0.35))
	match species:
		"keeper": _keeper(c, t, look)
		"tufflo": _tufflo(c, t, look)
		"skerrit": _skerrit(c, t, look)
		"ummel": _ummel(c, t, look)
		"husk": _husk(c, t, look)
	c.draw_set_transform(Vector2.ZERO)


## The player: a small delver in a long rust coat, carrying a lantern on a crook.
static func _keeper(c: CanvasItem, t: float, look: Vector2) -> void:
	var bob := sin(t * 3.0) * 0.6
	var side := -1.0 if look.x < 0 else 1.0
	_blob(c, [Vector2(-5, -4 + bob), Vector2(5, -4 + bob), Vector2(8, 10), Vector2(3, 11), Vector2(-3, 11), Vector2(-8, 10)], Color("a6482f"))
	c.draw_line(Vector2(0, 0 + bob), Vector2(0, 10), Color("7d3222"), 1.2, true)
	c.draw_circle(Vector2(0, -8 + bob), 6.2, Color("d9a47c"), true, -1, true)
	# wide felt hat with a drooping tip
	_blob(c, [Vector2(10 * side, -9 + bob), Vector2(5 * side, -13 + bob), Vector2(2 * side, -18 + bob), Vector2(-6 * side, -20 + bob), Vector2(-3 * side, -15 + bob), Vector2(-5 * side, -13 + bob), Vector2(-10 * side, -9 + bob)], Color("34495a"))
	c.draw_line(Vector2(-6, -11.5 + bob), Vector2(6, -11.5 + bob), Color("f2b84b"), 1.6, true)
	if look.y >= 0:
		var shift := look.x * 2.0
		c.draw_circle(Vector2(-2.2 + shift, -6.5 + bob), 0.9, INK, true, -1, true)
		c.draw_circle(Vector2(2.2 + shift, -6.5 + bob), 0.9, INK, true, -1, true)
	c.draw_line(Vector2(7 * side, 10), Vector2(9 * side, -9 + bob), Color("8a6a45"), 1.6, true)
	c.draw_line(Vector2(9 * side, -9 + bob), Vector2(12.5 * side, -9 + bob), Color("8a6a45"), 1.6, true)
	var lamp := Vector2(12.5 * side + sin(t * 2.2) * 0.8, -4 + bob)
	c.draw_circle(lamp, 5.5, Color(1.0, 0.78, 0.35, 0.25), true, -1, true)
	c.draw_circle(lamp, 2.8, Color("ffd98a"), true, -1, true)


## Tufflo: a woolly six-legged beetle whose horns are unrolling ferns.
static func _tufflo(c: CanvasItem, t: float, look: Vector2) -> void:
	var side := -1.0 if look.x < 0 else 1.0
	var sway := sin(t * 2.4) * 0.8
	for i in 3:
		var x := -7.0 + i * 7.0
		c.draw_line(Vector2(x, 5), Vector2(x + sin(t * 4.0 + i * 2.0), 11.5), Color("274f4c"), 2.4, true)
	for p: Vector3 in [Vector3(-7, 1, 6.5), Vector3(0, -2.5, 8), Vector3(7, 1, 6.5), Vector3(-3, 4, 6), Vector3(4, 4, 6)]:
		c.draw_circle(Vector2(p.x, p.y + sway * 0.4), p.z, Color("4fb3a1"), true, -1, true)
	for p: Vector2 in [Vector2(-6, -1), Vector2(-1, -6), Vector2(3, 0)]:
		c.draw_arc(p, 2.6, 0.4, 4.2, 10, Color("86d3c0"), 1.2, true)
	var face := Vector2(7.5 * side, 3 + sway * 0.4)
	_oval(c, face, Vector2(5, 4.6), Color("2f5d5a"))
	c.draw_circle(face + Vector2(1.4 * side, -0.8), 1.7, BONE, true, -1, true)
	c.draw_circle(face + Vector2(1.9 * side, -0.7), 0.9, INK, true, -1, true)
	# fern horns
	for k: float in [0.0, 1.0]:
		var base := face + Vector2((-2.5 + k * 3.5) * side, -4)
		var tip := base + Vector2((1.0 + k * 1.5) * side + sway, -7)
		c.draw_line(base, tip, Color("9ccb5a"), 1.7, true)
		c.draw_arc(tip + Vector2(1.8 * side, 0), 1.9, 0.0, TAU * 0.85, 12, Color("9ccb5a"), 1.5, true)


## Skerrit: a low newt armoured in overlapping plates of slate, ember showing between them.
static func _skerrit(c: CanvasItem, t: float, look: Vector2) -> void:
	var side := -1.0 if look.x < 0 else 1.0
	var wag := sin(t * 5.0) * 1.6
	_blob(c, [Vector2(-5 * side, 3), Vector2(-14 * side, 1 + wag), Vector2(-15 * side, 4 + wag), Vector2(-5 * side, 9)], Color("e8743b"))
	_oval(c, Vector2(0, 5), Vector2(10, 5), Color("e8743b"))
	for x: float in [-6.0, 5.0]:
		c.draw_line(Vector2(x, 7), Vector2(x + 1.5 * side, 11.5), Color("b9532a"), 2.6, true)
	for i in 4:
		var x := (-8.0 + i * 4.6) * side
		var lift := sin(t * 2.0 + i) * 0.4
		_blob(c, [Vector2(x - 3 * side, 4), Vector2(x - 1.5 * side, -4 - i * 0.8 + lift), Vector2(x + 3.4 * side, -2.5 - i * 0.8 + lift), Vector2(x + 4 * side, 5)], Color("5b6b80").lightened(i * 0.07))
	var head := Vector2(10 * side, 1)
	_blob(c, [head + Vector2(-4 * side, -5), head + Vector2(2 * side, -4), head + Vector2(6 * side, 1), head + Vector2(3 * side, 4), head + Vector2(-4 * side, 4)], Color("f0905a"))
	_blob(c, [head + Vector2(-4 * side, -6), head + Vector2(1 * side, -6.5), head + Vector2(2.5 * side, -3), head + Vector2(-4 * side, -2.5)], Color("76879c"))
	c.draw_circle(head + Vector2(1.6 * side, -1), 1.3, INK, true, -1, true)
	c.draw_circle(head + Vector2(2.0 * side, -1.4), 0.45, BONE, true, -1, true)


## Ummel: a drifting seedpod shaped like a bell, three eyes and one long ribbon root.
static func _ummel(c: CanvasItem, t: float, _look: Vector2) -> void:
	var y := -4.0 + sin(t * 1.8) * 2.0
	var ribbon := PackedVector2Array()
	for i in 12:
		ribbon.append(Vector2(sin(t * 2.0 + i * 0.6) * (0.6 + i * 0.32), y + 6 + i * 1.1))
	c.draw_polyline(ribbon, Color("f2d06b"), 2.0, true)
	_blob(c, [Vector2(-2, y - 11), Vector2(2, y - 11), Vector2(6, y - 5), Vector2(7.5, y + 3), Vector2(10, y + 7), Vector2(3.5, y + 5.5), Vector2(0, y + 8), Vector2(-3.5, y + 5.5), Vector2(-10, y + 7), Vector2(-7.5, y + 3), Vector2(-6, y - 5)], Color("b79be8"))
	c.draw_line(Vector2(-3, y - 9), Vector2(-5.5, y + 2), Color("d6c4f7"), 1.4, true)
	c.draw_line(Vector2(0, y - 11), Vector2(1.5, y - 15), Color("6f9a4a"), 1.8, true)
	_oval(c, Vector2(4, y - 15.5), Vector2(3.2, 1.6), Color("9ccb5a"))
	var blink := 0.15 if fmod(t, 3.4) < 0.12 else 1.0
	for e: Vector2 in [Vector2(-3.4, y), Vector2(3.4, y), Vector2(0, y - 3.6)]:
		_oval(c, e, Vector2(1.3, 1.6 * blink), Color("33264f"))


## Husk: an empty, cracked thing that was once a seed. The only creature that can't be befriended.
static func _husk(c: CanvasItem, t: float, look: Vector2) -> void:
	var lean := sin(t * 1.6) * 1.2
	for x: float in [-4.0, 4.0]:
		c.draw_line(Vector2(x, 6), Vector2(x * 1.5, 11.5), Color("3b3544"), 2.2, true)
	_blob(c, [Vector2(-3 + lean, -13), Vector2(5 + lean, -9), Vector2(9, 0), Vector2(6, 8), Vector2(-5, 8), Vector2(-9, 1), Vector2(-7 + lean * 0.5, -7)], Color("6d6478"))
	c.draw_polyline(PackedVector2Array([Vector2(3 + lean, -11), Vector2(0, -6), Vector2(3, -2), Vector2(-1, 3), Vector2(1, 8)]), Color("2a2532"), 1.8, true)
	var eye := Vector2(-3.5 + look.x * 1.5, -2)
	c.draw_circle(eye, 3.0, Color("2a2532"), true, -1, true)
	c.draw_circle(eye, 1.3 + sin(t * 4.0) * 0.2, Color("d7f06b"), true, -1, true)


static func item(c: CanvasItem, kind: String, at: Vector2, t: float) -> void:
	var p := at + Vector2(0, sin(t * 2.5 + at.x) * 1.2)
	match kind:
		"berry":
			c.draw_circle(p, 8, Color(0.95, 0.4, 0.55, 0.14), true, -1, true)
			c.draw_circle(p + Vector2(-2.6, 1.5), 3.4, Color("e2577a"), true, -1, true)
			c.draw_circle(p + Vector2(2.6, 2.2), 3.0, Color("f07c96"), true, -1, true)
			c.draw_line(p + Vector2(-1, -1), p + Vector2(1.5, -6), Color("9ccb5a"), 1.5, true)
		"amber":
			_blob(c, [p + Vector2(0, -6), p + Vector2(5, -1), p + Vector2(3, 5), p + Vector2(-3, 5), p + Vector2(-5, -2)], Color("e79a2c"))
			c.draw_line(p + Vector2(-1.5, -3), p + Vector2(-2.5, 1.5), Color("ffe0a0"), 1.4, true)
		"oil":
			_blob(c, [p + Vector2(-2, -6), p + Vector2(2, -6), p + Vector2(2, -2), p + Vector2(5, 2), p + Vector2(4, 6), p + Vector2(-4, 6), p + Vector2(-5, 2), p + Vector2(-2, -2)], Color("7fb8c9"))
			c.draw_rect(Rect2(p + Vector2(-3.6, 1.5), Vector2(7.2, 3.6)), Color("f2b84b"))


static func _oval(c: CanvasItem, at: Vector2, r: Vector2, color: Color) -> void:
	var points := PackedVector2Array()
	var n := 20 if r.x < 40.0 else 64
	for i in n:
		points.append(at + Vector2(cos(i * TAU / n), sin(i * TAU / n)) * r)
	c.draw_colored_polygon(points, color)


## A polygon with softened corners.
static func _blob(c: CanvasItem, corners: Array, color: Color) -> void:
	var points := PackedVector2Array()
	var n := corners.size()
	for i in n:
		var a: Vector2 = corners[(i - 1 + n) % n]
		var b: Vector2 = corners[i]
		var d: Vector2 = corners[(i + 1) % n]
		for k: float in [0.0, 0.25, 0.5, 0.75, 1.0]:
			var from := b.lerp(a, 0.3)
			var to := b.lerp(d, 0.3)
			points.append(from.lerp(b, k).lerp(b.lerp(to, k), k))
	c.draw_colored_polygon(points, color)
