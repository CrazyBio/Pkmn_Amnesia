extends RefCounted
## The way into the Mossy Cave: an old mine, held up by beams, with a lantern and rails (owner, 0.19.0, out of
## five). Its foot is at 0, 0; it is about 130 wide and 110 high.

const PEN := preload("res://game/pen.gd")
const RAND := preload("res://game/rand.gd")
const F := preload("res://game/fine.gd")
const INK := Color("17110f")
const DARK := Color("04080a")


## A point of the arch; `k` runs from 0 on the left to 1 on the right.
static func _at(k: float, wide: float, high: float) -> Vector2:
	var a := PI + k * PI
	return Vector2(signf(cos(a)) * pow(absf(cos(a)), 0.8) * wide, 3 - pow(absf(sin(a)), 0.85) * high)


static func _hole(c: PEN, wide: float, high: float, color: Color, rough := 0.0, number := 3) -> void:
	var r := RAND.new(number)
	var out := []
	for i in 23:
		out.append(_at(i / 22.0, wide, high) * (1 + (r.next() - 0.5) * rough))
	c.poly(out, color)


## Darker and darker towards the back, with a floor you can walk on.
static func _deep(c: PEN, wide: float, high: float, number := 3, glow := Color.TRANSPARENT) -> void:
	_hole(c, wide, high, Color("202c2a"), 0.06, number)
	_hole(c, wide * 0.9, high * 0.93, Color("141d1d"), 0.1, number + 1)
	_hole(c, wide * 0.76, high * 0.83, Color("0a1112"), 0.1, number + 2)
	_hole(c, wide * 0.58, high * 0.68, DARK, 0.1, number + 3)
	if glow.a > 0:
		c.glow(0, -high * 0.3, wide * 0.7, glow, 0.5)
	c.ellipse(0, 3, wide * 0.94, 7, Color("2c2a24"))
	c.ellipse(2, 4.4, wide * 0.7, 4, Color("4a4335"))
	for p: Array in [[-0.5, 2, 2.4], [0.3, 5, 2], [0.55, 1.6, 1.8], [-0.1, 3, 1.5]]:
		c.ellipse(p[0] * wide, p[1], p[2], p[2] * 0.55, Color("6f6652"))


## Blocks of rock along the arch.
static func _rim(c: PEN, wide: float, high: float, many: int, size: float, number: int, tone: Array = F.MOUNTAIN) -> void:
	var r := RAND.new(number)
	for pass_no in 2: # the edge of all of them first, so that they grow together
		r = RAND.new(number)
		for i in many:
			var k := i / float(many - 1)
			var at := _at(k, wide, high)
			var s := size * (0.8 + r.next() * 0.5)
			var turn := k * PI - PI / 2 + (r.next() - 0.5) * 0.5
			var light := r.next()
			var pts := []
			for j in 7:
				pts.append(at + Vector2.from_angle(turn + j / 7.0 * TAU) * s * (0.86 + r.next() * 0.24) * Vector2(1, 0.92))
			if pass_no == 0:
				c.poly(pts.map(func(p: Vector2) -> Vector2: return at + (p - at) * (1 + 1.8 / s)), INK)
				continue
			F.grade(c, pts, tone[3] if light > 0.4 else tone[2], tone[1])
			var top := pts.filter(func(p: Vector2) -> bool: return p.y < at.y + 1)
			if top.size() > 2:
				c.poly(top.map(func(p: Vector2) -> Vector2: return p * 1.0) + [at + Vector2(0, -s * 0.1)], Color(tone[4], 0.55))
			c.line([at + Vector2(-s * 0.3, -s * 0.1), at + Vector2(s * 0.05, s * 0.3), at + Vector2(s * 0.3, s * 0.35)], 0.9, tone[0])


static func _rubble(c: PEN, many: Array) -> void:
	for s: Array in many:
		F.boulder(c, s[0], s[1], s[2], F.MOUNTAIN)


## Moss or a root that hangs down from the arch.
static func _hang(c: PEN, x: float, y: float, long: float, color: Color) -> void:
	F.sliver(c, Vector2(x, y), Vector2(x + 1.6, y + long), 3.2, color.darkened(0.45))
	F.sliver(c, Vector2(x, y), Vector2(x + 0.8, y + long * 0.9), 1.9, color)


static func draw(c: PEN) -> void:
	_rim(c, 50, 94, 14, 13, 23)
	_hole(c, 46, 90, Color("18211f"), 0.05)
	_deep(c, 37, 76, 9, Color("ff8f45"))
	for i in 5: # sleepers and rails that run in
		var y := 12.0 - i * 4.6
		var half := 19.0 - i * 2.6
		F.beam(c, Vector2(-half, y), Vector2(half, y), 3.4 - i * 0.4, Color("7a5c3e"))
	for side: float in [-1.0, 1.0]:
		c.line([[side * 14, 15], [side * 5.6, -12]], 3, INK)
		c.line([[side * 14, 15], [side * 5.6, -12]], 1.6, Color("b9c4bd"))
	F.beam(c, Vector2(-24, 1), Vector2(-20, -62), 5, Color("4c3826")) # a second frame deeper in
	F.beam(c, Vector2(24, 1), Vector2(20, -62), 5, Color("4c3826"))
	F.beam(c, Vector2(-26, -62), Vector2(26, -62), 5.4, Color("4c3826"))
	F.beam(c, Vector2(-42, 5), Vector2(-36, -78), 10, Color("8a6a48"))
	F.beam(c, Vector2(42, 5), Vector2(36, -78), 10, Color("8a6a48"))
	F.beam(c, Vector2(-39, -52), Vector2(-20, -76), 5.4, Color("76593b"))
	F.beam(c, Vector2(39, -52), Vector2(20, -76), 5.4, Color("76593b"))
	F.beam(c, Vector2(-54, -80), Vector2(54, -82), 11, Color("98744e"))
	for x: float in [-37.0, 37.0]:
		c.ellipse(x, -80, 2, 2, INK)
		c.ellipse(x - 0.4, -80.5, 1.2, 1.2, Color("c3cec3"))
	c.glow(22, -58, 26, Color("ffb95c"), 0.5)
	c.line([[22, -75], [22, -66]], 1.2, INK)
	F.lantern(c, 22, -56, 1.15)
	F.moss(c, -42, -87, 9)
	F.moss(c, 46, -88, 7)
	_rubble(c, [[-60, 3, 11], [-71, 9, 6], [61, 4, 12], [73, 10, 6]])


