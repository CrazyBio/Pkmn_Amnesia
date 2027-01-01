extends RefCounted
## The floors and the walls of the five dungeons, each drawn once when you go in, and the light that lies over them.
## Everything in here is ours; what the rules know of a cave is in caves.gd.

const PEN := preload("res://game/pen.gd")
const RAND := preload("res://game/rand.gd")
const SIZE := preload("res://game/dungeon.gd").SIZE
const INK := Color("0a1011")
## `map` is the floor on the bottom screen, `sky` and `light` are for the little picture in the menu.
const LOOKS := {
	"mossy": {"map": Color("2c473b"), "rock": Color("3d544d"), "floor": Color("4f8a4a"), "light": Color("a5ecd0")},
	"sandy": {"map": Color("5c4a2e"), "rock": Color("8f6f45"), "floor": Color("c9a262"), "light": Color("ffd98a")},
	"rusty": {"map": Color("3a4247"), "rock": Color("5d676c"), "floor": Color("a8623a"), "light": Color("ffe066")},
	"crystal": {"map": Color("34506b"), "rock": Color("4a6a8c"), "floor": Color("a9dcf0"), "light": Color("d9b3ff")},
	"cinder": {"map": Color("47292a"), "rock": Color("4b3a3c"), "floor": Color("e0582a"), "light": Color("ffb04e")},
}


static func ground(c: PEN, key: String) -> void:
	match key:
		"sandy":
			_sandy(c)
		"rusty":
			_rusty(c)
		"crystal":
			_crystal(c)
		"cinder":
			_cinder(c)
		_:
			_mossy(c)


static func shine(c: PEN, key: String) -> void:
	match key:
		"sandy":
			for p: Array in _spread(11, 15, 9):
				c.glow(p[0].x, p[0].y - 8, 62 * p[1], Color("e0a040"), 0.34)
		"rusty":
			for i in 9:
				c.glow(80 + i * 155, -26, 120, Color("ffd24a"), 0.34)
			for p: Array in _spread(41, 12, 0):
				c.glow(p[0].x, p[0].y - 14, 56, Color("ff5a3a") if p[1] > 1 else Color("ffd24a"), 0.4)
		"crystal":
			for p: Array in _spread(23, 30, 20):
				c.glow(p[0].x, p[0].y - 12, 66 * p[1], Color("7a6cff") if p[2] % 2 else Color("3ab0e0"), 0.42)
		"cinder":
			for p: Array in _pools():
				c.glow(p[0].x, p[0].y, p[1] * 2.1, Color("ff5a1e"), 0.5)
		_:
			for one: Array in _mushrooms():
				c.glow(one[0].x, one[0].y - 10, 58 * one[1], Color("2fa684"), 0.42)


## Places for things: `along` of them by the walls and `inside` all over the floor: [where, how big, which].
static func _spread(number: int, along: int, inside: int) -> Array:
	var r := RAND.new(number)
	var out := []
	for i in along:
		var far := 40 + r.next() * (SIZE - 80)
		out.append([[Vector2(far, 16 + r.next() * 10), Vector2(18 + r.next() * 12, far), Vector2(SIZE - 18 - r.next() * 12, far)][i % 3], 0.85 + r.next() * 0.5, i])
	for i in inside:
		out.append([Vector2(70 + r.next() * (SIZE - 140), 70 + r.next() * (SIZE - 140)), 0.65 + r.next() * 0.35, i])
	out.sort_custom(func(a: Array, b: Array) -> bool: return a[0].y < b[0].y)
	return out


## The dark outside, the floor, and blotches on it.
static func _base(c: PEN, r: RAND, outside: Color, color: Color, blotches: Array, many := 420) -> void:
	c.rect(-420, -320, SIZE + 840, SIZE + 640, outside)
	c.rect(-10, -10, SIZE + 20, SIZE + 20, color)
	for i in many:
		var p := Vector2(r.next(), r.next()) * SIZE
		var s := 22 + r.next() * 60
		c.ellipse(p.x, p.y, s, s * 0.5, blotches[i % blotches.size()])


## A wall that faces you at the back, and lumps of rock on the other sides. `bands` go from the top of the wall to its foot.
static func _rock(c: PEN, r: RAND, outside: Color, bands: Array, tones: Array) -> void:
	c.rect(-420, -320, SIZE + 840, 322, outside)
	c.bands(-10, SIZE + 20, bands)
	c.bands(-10, SIZE + 20, [[0, Color(0, 0, 0, 0.4)], [16, Color(0, 0, 0, 0)]])
	for side in 4:
		for i in 61:
			var along := i * (SIZE + 60) / 60 - 30
			var out := 15 + r.next() * 12
			var s := 20 + r.next() * 12
			var p: Vector2 = [Vector2(along, -50 - out), Vector2(along, SIZE + out), Vector2(-out, along), Vector2(SIZE + out, along)][side]
			c.ellipse(p.x, p.y + 3, s, s * 0.74, tones[0])
			c.ellipse(p.x, p.y, s, s * 0.7, tones[1])
			c.ellipse(p.x - 3, p.y - 4, s * 0.72, s * 0.42, tones[2])


# --- Mossy Cave ---

static func _mossy(c: PEN) -> void:
	var r := RAND.new(38)
	var size := SIZE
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
static func _walls(c: PEN, r: RAND) -> void:
	var size := SIZE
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
static func _mushrooms() -> Array:
	var r := RAND.new(20)
	var out := []
	for i in 31:
		var along := 30 + r.next() * (SIZE - 60)
		out.append([Vector2(along, 14 + r.next() * 8) if i % 3 == 0 else Vector2(16 + r.next() * 10, along) if i % 3 == 1 else Vector2(SIZE - 16 - r.next() * 10, along), 0.8 + r.next() * 0.6])
	for i in 22:
		out.append([Vector2(60 + r.next() * (SIZE - 120), 60 + r.next() * (SIZE - 120)), 0.6 + r.next() * 0.3])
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



# --- Quicksand Cave ---

static func _sandy(c: PEN) -> void:
	var r := RAND.new(52)
	_base(c, r, Color("140f09"), Color("574527"), [Color(Color("66522f"), 0.6), Color(Color("483820"), 0.5), Color(Color("705a33"), 0.4)])
	for i in 330: # ripples that the wind drew
		var p := Vector2(r.next(), r.next()) * SIZE
		var wide := 26 + r.next() * 44
		for k in 3:
			c.move(p.x - wide, p.y + k * 8)
			c.quad(p.x - wide * 0.3, p.y + k * 8 - 8, p.x, p.y + k * 8)
			c.quad(p.x + wide * 0.4, p.y + k * 8 + 7, p.x + wide, p.y + k * 8 - 2)
			c.stroke(1.5, Color("7c6539") if k % 2 else Color("463619"))
	var pits := []
	for i in 15:
		pits.append([Vector2(120 + r.next() * (SIZE - 240), 130 + r.next() * (SIZE - 250)), 44 + r.next() * 40])
	for pit: Array in pits: # quicksand, turning round and round
		var p: Vector2 = pit[0]
		for ring in 6:
			var s: float = pit[1] * (1 - ring * 0.16)
			c.ellipse(p.x, p.y + ring * 1.6, s, s * 0.5, [Color("7d6538"), Color("5f4b28")][ring % 2].darkened(ring * 0.07))
		for arm in 3:
			var line := []
			for k in 12:
				var out: float = pit[1] * (0.92 - k * 0.075)
				line.append(p + Vector2(0, 3) + Vector2.from_angle(arm * TAU / 3 + k * 0.38) * Vector2(out, out * 0.5))
			c.line(line, 2, Color("a88a4e"))
	for i in 170: # stones
		var p := Vector2(r.next(), r.next()) * SIZE
		var s := 5 + r.next() * 11
		c.ellipse(p.x, p.y + 1.8, s, s * 0.6, Color("2b2112"))
		c.ellipse(p.x, p.y, s, s * 0.56, Color("80663c"))
		c.ellipse(p.x - s * 0.2, p.y - s * 0.14, s * 0.62, s * 0.28, Color("a3865a"))
	for i in 900: # grains
		var p := Vector2(r.next(), r.next()) * SIZE
		c.ellipse(p.x, p.y, 1.7, 1.1, Color("97794a") if i % 2 else Color("3c2e18"))
	for i in 17: # bones of those who sank
		var p := Vector2(r.next(), r.next()) * (SIZE - 100) + Vector2(50, 50)
		_bone(c, p, r.next() * PI, 11 + r.next() * 9) if i % 3 else _ribs(c, p, 1 if r.next() < 0.5 else -1)
	_rock(c, r, Color("1c150c"), [[-46, Color("a07c4c")], [-34, Color("7d5f38")], [-30, Color("93703f")], [-18, Color("69502d")], [-14, Color("7a5d34")], [0, Color("3c2d19")]], [Color("0d0905"), Color("4a3a22"), Color("6e5733")])
	for i in 50: # layers and cracks
		var x := i * SIZE / 49
		c.line([[x, -44], [x + r.next() * 10 - 5, -26], [x + r.next() * 8 - 4, -6]], 1.4, Color("35270f"))
	for p: Array in _spread(11, 15, 9):
		c.save()
		c.translate(p[0].x, p[0].y)
		c.scale(p[1], p[1])
		_amber(c)
		c.restore()


static func _bone(c: PEN, at: Vector2, turn: float, long: float) -> void:
	var way := Vector2.from_angle(turn) * Vector2(1, 0.6)
	for layer: Array in [[1.4, Color("2b2112")], [0.0, Color("e6dabb")]]:
		c.line([at - way * long, at + way * long], 3 + layer[0] * 1.6, layer[1])
		for end: float in [-1.0, 1.0]:
			for side: float in [-1.0, 1.0]:
				var q := at + way * long * end + way.orthogonal() * side * 2.4
				c.ellipse(q.x, q.y, 2.9 + layer[0], 2.5 + layer[0], layer[1])


static func _ribs(c: PEN, at: Vector2, way: int) -> void:
	for layer: Array in [[5.4, Color("2b2112")], [3.0, Color("e6dabb")]]:
		c.line([[at.x - 34 * way, at.y], [at.x + 30 * way, at.y - 3]], layer[0], layer[1])
		for i in 5:
			var x := at.x + (i * 11 - 22) * way
			var high := 26.0 - absf(i - 2) * 4
			c.move(x, at.y)
			c.quad(x + 9 * way, at.y - high, x + 15 * way, at.y - high * 0.55)
			c.stroke(layer[0], layer[1])


static func _amber(c: PEN) -> void:
	c.ellipse(0, 2, 15, 5, Color(0, 0, 0, 0.35))
	for s: Array in [[-7, -13, 4.4], [8, -10, 4], [0, -21, 5.6]]:
		c.convex([[s[0] * 1.3, s[1]], [s[0] + s[2] + 1, s[1] * 0.45], [s[0] * 0.5 + s[2], 2], [s[0] * 0.5 - s[2], 2], [s[0] - s[2] - 1, s[1] * 0.45]], INK)
		c.convex([[s[0] * 1.3, s[1] + 1.8], [s[0] + s[2] - 0.4, s[1] * 0.45], [s[0] * 0.5 + s[2] - 1.2, 1], [s[0] * 0.5 - s[2] + 1.2, 1], [s[0] - s[2] + 0.4, s[1] * 0.45]], Color("d8902e"))
		c.convex([[s[0] * 1.3, s[1] + 1.8], [s[0] * 0.8, 1], [s[0] * 0.5 - s[2] + 1.2, 1], [s[0] - s[2] + 0.4, s[1] * 0.45]], Color("ffd98a"))


# --- Abandoned Factory ---

static func _rusty(c: PEN) -> void:
	var r := RAND.new(71)
	c.rect(-420, -320, SIZE + 840, SIZE + 640, Color("0c0f11"))
	c.rect(-10, -10, SIZE + 20, SIZE + 20, Color("1b2124"))
	var plate := SIZE / 14
	for row in 14: # plates of steel
		for col in 14:
			var at := Vector2(col, row) * plate
			var tone := Color("3a4449").lerp(Color("465056"), r.next())
			var kind := r.next()
			c.round_rect(Rect2(at + Vector2(1.5, 1.5), Vector2.ONE * (plate - 3)), 3, tone.darkened(0.3))
			c.round_rect(Rect2(at + Vector2(1.5, 1.5), Vector2(plate - 4.5, plate - 5)), 3, tone)
			if kind < 0.13: # a grate over the dark
				c.round_rect(Rect2(at + Vector2(14, 14), Vector2.ONE * (plate - 28)), 3, Color("0d1214"))
				for k in 8:
					c.rect(at.x + 16 + k * 9, at.y + 15, 4, plate - 30, Color("5b676d"))
			elif kind < 0.5: # steel you don't slip on
				for k in 16:
					var q := at + Vector2(16 + k % 4 * 22, 17 + k / 4 * 22)
					c.line([q + Vector2(-4, -3 if (k + k / 4) % 2 else 3), q + Vector2(4, 3 if (k + k / 4) % 2 else -3)], 2.2, tone.lightened(0.14))
			for corner: Vector2 in [Vector2(8, 8), Vector2(plate - 9, 8), Vector2(8, plate - 9), Vector2(plate - 9, plate - 9)]:
				c.ellipse(at.x + corner.x, at.y + corner.y + 0.8, 2.8, 2.6, Color("1b2124"))
				c.ellipse(at.x + corner.x, at.y + corner.y, 2.4, 2.1, Color("7b888e"))
	for i in 130: # rust and oil
		var p := Vector2(r.next(), r.next()) * SIZE
		var s := 10 + r.next() * 30
		if i % 5 == 0:
			c.ellipse(p.x, p.y, s, s * 0.5, Color("0f1517"))
			c.ellipse(p.x - s * 0.2, p.y - s * 0.1, s * 0.5, s * 0.16, Color("3b4f63"))
			c.ellipse(p.x + s * 0.2, p.y + s * 0.1, s * 0.36, s * 0.1, Color("54406a"))
		else:
			c.ellipse(p.x, p.y, s, s * 0.52, Color(Color("7a4228"), 0.34))
			c.ellipse(p.x + s * 0.2, p.y, s * 0.55, s * 0.3, Color(Color("a8623a"), 0.34))
	for i in 9: # cables that lie about
		var p := Vector2(r.next(), r.next()) * (SIZE - 240) + Vector2(120, 120)
		var line := []
		for k in 22:
			line.append(p + Vector2(k * 9 - 95, sin(k * 0.5 + i) * 20 + k * (i % 3 - 1) * 3))
		c.line(line, 7, INK)
		c.line(line, 4.4, [Color("b5372a"), Color("2f6a8c"), Color("c99a2a")][i % 3])
		c.line(line.slice(0, 21), 1.2, Color(1, 1, 1, 0.22))
	for i in 20: # cogs and bolts
		_cog(c, Vector2(r.next(), r.next()) * (SIZE - 100) + Vector2(50, 50), 10 + r.next() * 15, r.next() * TAU, Color("8a5a3c") if i % 2 else Color("75828a"))
	for side in 3: # yellow and black along the edge
		for i in 47:
			var far := i * 30.0
			var k := [[far, SIZE - 16], [0, far], [SIZE - 16, far]][side] as Array
			var flat: bool = side == 0
			c.rect(k[0], k[1], 30 if flat else 16, 16 if flat else 30, Color("1d1f1f"))
			c.convex([[k[0], k[1] + 16], [k[0] + 9, k[1]], [k[0] + 24, k[1]], [k[0] + 15, k[1] + 16]] if flat else [[k[0], k[1] + 15], [k[0] + 16, k[1]], [k[0] + 16, k[1] + 14], [k[0], k[1] + 29]], Color("b98f22"))
	c.rect(-420, -320, SIZE + 840, 322, Color("14191b"))
	c.bands(-10, SIZE + 20, [[-58, Color("5d676c")], [-50, Color("48535a")], [0, Color("283034")]])
	for i in 24: # panels, pipes and lamps on the wall
		var x := i * 60.0
		c.rect(x, -56, 1.6, 54, Color("1a2022"))
		for y: float in [-50.0, -8.0]:
			c.ellipse(x + 7, y, 2, 2, Color("8b989e"))
			c.ellipse(x + 53, y, 2, 2, Color("8b989e"))
		if r.next() < 0.4:
			c.poly([[x + 14, -52], [x + 24 + r.next() * 18, -52], [x + 20, -18 + r.next() * 12]], Color(Color("94532f"), 0.7))
	for y: Array in [[-40, 8.0, Color("7d4a30")], [-25, 6.0, Color("57717c")]]:
		c.rect(-10, y[0] - y[1] / 2 - 1.2, SIZE + 20, y[1] + 2.4, INK)
		c.rect(-10, y[0] - y[1] / 2, SIZE + 20, y[1], y[2])
		c.rect(-10, y[0] - y[1] / 2 + 1, SIZE + 20, y[1] * 0.25, y[2].lightened(0.3))
		for i in 12:
			c.rect(40 + i * 120, y[0] - y[1] / 2 - 2.6, 9, y[1] + 5.2, INK)
			c.rect(41.2 + i * 120, y[0] - y[1] / 2 - 1.4, 6.6, y[1] + 2.8, y[2].lightened(0.15))
	for i in 9:
		c.round_rect(Rect2(68 + i * 155, -38, 24, 20), 5, INK)
		c.round_rect(Rect2(70 + i * 155, -36, 20, 16), 4, Color("ffe066"))
		c.round_rect(Rect2(73 + i * 155, -34, 10, 6), 3, Color("fffbe0"))
	c.bands(-10, SIZE + 20, [[0, Color(0, 0, 0, 0.5)], [18, Color(0, 0, 0, 0)]])
	for side in 3: # beams on the other sides
		for i in 24:
			var far := i * 61.0 - 20
			var box: Rect2 = [Rect2(far, SIZE + 2, 60, 34), Rect2(-36, far, 34, 60), Rect2(SIZE + 2, far, 34, 60)][side]
			c.rect(box.position.x, box.position.y, box.size.x, box.size.y, INK)
			c.round_rect(box.grow(-1.6), 3, Color("3b464b") if i % 2 else Color("4d3b31"))
			c.line([box.position + Vector2(5, 5), box.end - Vector2(5, 5)], 4, Color(0, 0, 0, 0.3))
			c.line([Vector2(box.end.x - 5, box.position.y + 5), Vector2(box.position.x + 5, box.end.y - 5)], 4, Color(0, 0, 0, 0.3))
	for p: Array in _spread(41, 12, 0): # old machines, with a light that still burns
		c.save()
		c.translate(p[0].x, p[0].y)
		_machine(c, Color("ff5a3a") if p[1] > 1 else Color("ffd24a"))
		c.restore()


static func _cog(c: PEN, at: Vector2, size: float, turn: float, color: Color) -> void:
	for layer: Array in [[1.6, INK], [0.0, color]]:
		for i in 8:
			var out := Vector2.from_angle(turn + i * TAU / 8)
			c.line([at, at + out * (size + layer[0]) * Vector2(1, 0.8)], size * 0.4 + layer[0], layer[1])
		c.ellipse(at.x, at.y, size * 0.76 + layer[0], size * 0.62 + layer[0], layer[1])
	c.ellipse(at.x - size * 0.1, at.y - size * 0.1, size * 0.56, size * 0.42, color.lightened(0.15))
	c.ellipse(at.x, at.y, size * 0.28, size * 0.22, INK)


static func _machine(c: PEN, lamp: Color) -> void:
	c.ellipse(0, 3, 22, 6, Color(0, 0, 0, 0.4))
	c.round_rect(Rect2(-17, -26, 34, 30), 4, INK)
	c.round_rect(Rect2(-15.4, -24.4, 30.8, 26.8), 3, Color("56646b"))
	c.round_rect(Rect2(-15.4, -24.4, 30.8, 7), 3, Color("7d8d95"))
	c.round_rect(Rect2(-11, -13, 12, 10), 2, INK)
	for k in 3:
		c.rect(-9.4, -11.4 + k * 3, 8.8, 1.4, Color("7d8d95"))
	c.ellipse(8, -8, 4.6, 4.6, INK)
	c.ellipse(8, -8, 3.4, 3.4, lamp)
	c.ellipse(7, -9, 1.3, 1.3, Color.WHITE)


# --- Crystal Cavern ---

static func _crystal(c: PEN) -> void:
	var r := RAND.new(64)
	_base(c, r, Color("0a1020"), Color("2c4763"), [Color(Color("365777"), 0.6), Color(Color("23394f"), 0.5), Color(Color("3f5f8a"), 0.35)], 360)
	for i in 64: # smooth ice that mirrors the light
		var p := Vector2(r.next(), r.next()) * SIZE
		var s := 40 + r.next() * 66
		c.ellipse(p.x, p.y + 2, s, s * 0.46, Color("22384f"))
		c.ellipse(p.x, p.y, s, s * 0.45, Color("41698a"))
		c.ellipse(p.x - s * 0.06, p.y - s * 0.04, s * 0.86, s * 0.36, Color("4a7799"))
		for k in 3:
			c.line([p + Vector2(-s * 0.5 + k * s * 0.3, s * 0.12), p + Vector2(-s * 0.3 + k * s * 0.3, -s * 0.16)], 3.4 - k, Color(Color("a9dcf0"), 0.5))
	for i in 110: # cracks
		var p := Vector2(r.next(), r.next()) * SIZE
		var line := [p]
		var way := Vector2.from_angle(r.next() * TAU)
		for k in 4:
			way = way.rotated(r.next() * 1.3 - 0.65)
			line.append(line[-1] + way * (9 + r.next() * 17) * Vector2(1, 0.7))
		c.line(line, 1.5, Color("7fb4d0") if i % 2 else Color("1d3047"))
	for i in 74: # drifts of snow
		var p := Vector2(r.next(), r.next()) * SIZE
		for k in 5:
			var q := p + Vector2(r.next() * 70 - 35, r.next() * 26 - 13)
			var s := 11 + r.next() * 18
			c.ellipse(q.x, q.y + 2, s, s * 0.5, Color("5b86a6"))
			c.ellipse(q.x, q.y, s, s * 0.46, Color("a6c8de"))
			c.ellipse(q.x - s * 0.1, q.y - s * 0.1, s * 0.72, s * 0.28, Color("c6dfee"))
	for i in 520:
		var p := Vector2(r.next(), r.next()) * SIZE
		c.ellipse(p.x, p.y, 1.6, 1.2, Color("cfe8f5") if i % 3 else Color("b79cf0"))
	_rock(c, r, Color("0d1526"), [[-48, Color("7fa9c9")], [-36, Color("557ba0")], [0, Color("24384f")]], [Color("070b16"), Color("33496a"), Color("56769c")])
	for i in 90: # icicles
		var x := i * SIZE / 89
		var long := 10 + r.next() * 26
		c.convex([[x - 5, -50], [x + 5, -50], [x + 0.6, -50 + long]], Color("1d3047"))
		c.convex([[x - 4, -50], [x + 4, -50], [x + 0.4, -52 + long]], Color("a9dcf0"))
		c.convex([[x - 4, -50], [x - 0.6, -50], [x + 0.2, -54 + long]], Color("e8f8ff"))
	for p: Array in _spread(23, 30, 20):
		c.save()
		c.translate(p[0].x, p[0].y)
		c.scale(p[1], p[1])
		_shards(c, [Color("4f8fd0"), Color("8fd2f2"), Color("e8fbff")] if p[2] % 2 == 0 else [Color("7a5cc8"), Color("b79cf0"), Color("f2e6ff")])
		c.restore()


static func _shards(c: PEN, tones: Array) -> void:
	c.ellipse(0, 3, 22, 6, Color(0, 0, 0, 0.35))
	for s: Array in [[-15, -17, 5, -0.5], [15, -14, 5, 0.5], [-6, -30, 6.4, -0.14], [7, -37, 7.4, 0.12], [0, -14, 5, 0]]:
		var foot := Vector2(s[0] * 0.5, 3)
		var tip := Vector2(s[0], s[1])
		var side: Vector2 = (tip - foot).orthogonal().normalized() * s[2]
		var neck := foot.lerp(tip, 0.7)
		c.convex([tip + (tip - foot).normalized() * 2, neck + side * 1.24, foot + side * 1.1, foot - side * 1.1, neck - side * 1.24], INK)
		c.convex([tip, neck + side, foot + side * 0.86, foot - side * 0.86, neck - side], tones[0])
		c.convex([tip, neck + side * 0.2, foot + side * 0.1, foot - side * 0.86, neck - side], tones[1])
		c.line([tip.lerp(neck - side, 0.3), (neck - side).lerp(foot - side * 0.86, 0.5)], 1.2, tones[2])


# --- Cinderscale Cave ---

static func _cinder(c: PEN) -> void:
	var r := RAND.new(87)
	_base(c, r, Color("0d0707"), Color("33211f"), [Color(Color("422a26"), 0.6), Color(Color("271817"), 0.5), Color(Color("4c2c24"), 0.4)])
	for row in 24: # scales of cooled rock, like the back of a dragon
		for col in 20:
			if r.next() < 0.4:
				continue
			var at := Vector2(col * 74 + row % 2 * 37 - 10, row * 60 + 8)
			var tone := Color("3d2a29").lerp(Color("55393a"), r.next())
			c.convex([at + Vector2(-34, -20), at + Vector2(34, -20), at + Vector2(33, 8), at + Vector2(0, 34), at + Vector2(-33, 8)], Color("1b100f"))
			c.convex([at + Vector2(-32, -20), at + Vector2(32, -20), at + Vector2(31, 6), at + Vector2(0, 30), at + Vector2(-31, 6)], tone)
			c.convex([at + Vector2(-27, -17), at + Vector2(22, -17), at + Vector2(0, 14)], tone.lightened(0.08))
	for i in 92: # cracks that glow
		var p := Vector2(r.next(), r.next()) * SIZE
		var line := [p]
		var way := Vector2.from_angle(r.next() * TAU)
		for k in 5:
			way = way.rotated(r.next() * 1.5 - 0.75)
			line.append(line[-1] + way * (12 + r.next() * 20) * Vector2(1, 0.72))
		c.line(line, 6.4, Color("1b0c09"))
		c.line(line, 3.6, Color("c23e14"))
		c.line(line.slice(0, 5), 1.5, Color("ffb04e"))
	for pool: Array in _pools():
		var p: Vector2 = pool[0]
		var s: float = pool[1]
		for i in 15: # a rim of stones
			var q := p + Vector2.from_angle(i * TAU / 15) * Vector2(s, s * 0.56)
			c.ellipse(q.x, q.y + 2, 12, 8, Color("140b0a"))
			c.ellipse(q.x, q.y, 11, 7, Color("553d3c"))
		c.ellipse(p.x, p.y, s, s * 0.54, Color("8f2410"))
		c.ellipse(p.x, p.y + 2, s * 0.92, s * 0.47, Color("d84a18"))
		c.ellipse(p.x - s * 0.1, p.y + 2, s * 0.66, s * 0.3, Color("ff8a2a"))
		c.ellipse(p.x - s * 0.16, p.y + 1, s * 0.34, s * 0.13, Color("ffd06a"))
		for k in 4:
			var q := p + Vector2(r.next() * 1.2 - 0.6, r.next() * 0.5 - 0.25) * s
			c.ellipse(q.x, q.y, 7, 3.4, Color("5b1d10"))
	for i in 420: # ash and embers
		var p := Vector2(r.next(), r.next()) * SIZE
		c.ellipse(p.x, p.y, 2.2, 1.4, [Color("ff8f45"), Color("7a6a68"), Color("1b100f"), Color("59423f")][i % 4])
	for i in 12: # claws and bones
		var p := Vector2(r.next(), r.next()) * (SIZE - 120) + Vector2(60, 60)
		_bone(c, p, r.next() * PI, 15) if i % 2 else _ribs(c, p, 1 if r.next() < 0.5 else -1)
	_rock(c, r, Color("140a0a"), [[-48, Color("6b4a48")], [-32, Color("4a302f")], [-6, Color("2b1a19")], [0, Color("7a2a14")]], [Color("080404"), Color("3a2726"), Color("5b403f")])
	for i in 34: # lava runs down the wall
		var x := 20 + i * SIZE / 34.0 + r.next() * 20
		var long := 16 + r.next() * 32
		var line := [[x, -48], [x + r.next() * 8 - 4, -48 + long * 0.5], [x + r.next() * 8 - 4, -48 + long]]
		if i % 3 == 0:
			c.line(line, 9, Color("8f2410"))
			c.line(line, 5.6, Color("ff7a24"))
			c.line(line, 2, Color("ffd98a"))
		else:
			c.line(line, 1.8, Color("190d0c"))


static func _pools() -> Array:
	var r := RAND.new(19)
	var out := []
	for i in 13:
		out.append([Vector2(110 + i % 4 * 390 + r.next() * 70 - 35, 150 + i / 4 * 340 + r.next() * 130 - 65).clamp(Vector2(90, 90), Vector2.ONE * (SIZE - 90)), 42 + r.next() * 34])
	return out


# --- In the menu ---

## The mouth of a cave, about 40 units across.
static func mouth(c: PEN, key: String) -> void:
	var look: Dictionary = LOOKS[key]
	c.ellipse(0, 14, 24, 5, Color(0, 0, 0, 0.4))
	for layer: Array in [[1.6, INK], [0.0, look.rock]]:
		c.poly([[-22 - layer[0], 15 + layer[0]], [-20 - layer[0], -4], [-11, -17 - layer[0]], [3, -20 - layer[0]], [15 + layer[0], -14], [22 + layer[0], 0], [23 + layer[0], 15 + layer[0]]], layer[1])
	c.poly([[-18, -4], [-10, -15], [3, -18], [11, -14], [-3, -12], [-13, -3]], look.rock.lightened(0.22))
	c.move(-13, 15)
	c.cubic(Vector2(-14, -12), Vector2(14, -12), Vector2(13, 15))
	c.fill(INK)
	c.glow(0, 12, 15, look.light, 0.75)
	c.ellipse(0, 14, 12.6, 3.4, look.floor)
	match key:
		"mossy":
			for m: Array in [[-13, -11, 8], [9, -16, 7], [18, 2, 5]]:
				c.ellipse(m[0], m[1], m[2], m[2] * 0.45, Color("3b6b3f"))
				c.ellipse(m[0], m[1] - 0.8, m[2] * 0.7, m[2] * 0.25, Color("6fa655"))
			c.save()
			c.translate(0, 13)
			c.scale(0.6, 0.6)
			_mushroom(c, Vector2.ZERO, 1)
			c.restore()
		"sandy":
			_bone(c, Vector2(0, 11), 0.3, 6)
			for y: float in [-10.0, -4.0, 4.0]:
				c.line([[14 if y > -9 else 9, y], [21 if y > -9 else 15, y + 1]], 1.4, Color("5c4526"))
		"rusty":
			_cog(c, Vector2(0, 6), 7, 0.2, Color("b9774c"))
			c.round_rect(Rect2(-17, -17, 34, 6), 2, INK)
			for i in 5:
				c.convex([[-14 + i * 6.4, -12.2], [-11 + i * 6.4, -15.8], [-7.6 + i * 6.4, -15.8], [-10.6 + i * 6.4, -12.2]], Color("e0b030"))
		"crystal":
			c.save()
			c.translate(0, 12)
			c.scale(0.5, 0.5)
			_shards(c, [Color("7a5cc8"), Color("b79cf0"), Color("f2e6ff")])
			c.restore()
			for x: float in [-10.0, 0.0, 9.0]:
				c.convex([[x - 2, -7.6], [x + 2, -7.6], [x, -1]], Color("dff6ff"))
		"cinder":
			c.line([[-17, 4], [-15, -6], [-18, -9]], 1.8, Color("ff8a2a"))
			c.line([[17, 12], [16, 0], [19, -4]], 1.8, Color("ff8a2a"))
			c.convex([[-7, 13], [-4, 3], [-2, 8], [1, -3], [4, 8], [6, 4], [7, 13]], Color("ff7a24"))
			c.convex([[-3.6, 13], [-2, 9], [1, 3], [3.6, 13]], Color("ffe09a"))
