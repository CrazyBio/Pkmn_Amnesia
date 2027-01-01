extends RefCounted
## Pictures of the mountain, the rock face with its cave, and what you build for yourself. Each is drawn with its foot
## at 0, 0, except the mountain, which is drawn in place.

const PEN := preload("res://game/pen.gd")
const RAND := preload("res://game/rand.gd")
const KINDLE := preload("res://game/kindle.gd")
const ART := preload("res://game/item_art.gd")
const INK := ART.INK
const SHADE := Color(0.01, 0.04, 0.04, 0.45)


## The side of the mountain along the top of the land, from its foot up.
static func mountain(c: PEN) -> void:
	var r := RAND.new(31)
	var foot := []
	for i in 92:
		var x := -10 + i * 20.0
		foot.append(Vector2(x, KINDLE.cliff(x) + (r.next() - 0.5) * 7))
	c.line(foot.map(func(p: Vector2) -> Vector2: return p + Vector2(0, 5)), 26, Color(0.01, 0.05, 0.05, 0.35))
	c.poly([Vector2(1810, -10), Vector2(-10, -10)] + foot, Color("33413f"))
	# Shelves, one above the other, each lit along its top edge.
	for shelf: Array in [[0.86, Color("3b4a48"), Color("5a6a66")], [0.6, Color("435350"), Color("687974")], [0.34, Color("4b5c58"), Color("758680")], [0.12, Color("54655f"), Color("83948c")]]:
		var edge := []
		for i in 122:
			var x := -10 + i * 15.0
			edge.append(Vector2(x, KINDLE.cliff(x) * shelf[0] + sin(x * 0.021 + shelf[0] * 9) * 7 + (r.next() - 0.5) * 9))
		c.poly([Vector2(1810, -10), Vector2(-10, -10)] + edge, shelf[1])
		c.line(edge.map(func(p: Vector2) -> Vector2: return p + Vector2(0, 2.4)), 4.5, Color("263230"))
		c.line(edge, 2.2, shelf[2])
	# Slabs: a lit side and a dark one.
	for i in 230:
		var x := r.next() * 1800
		var k := r.next()
		var y := KINDLE.cliff(x) * (0.08 + k * 0.84)
		var wide := 7 + r.next() * 15
		var high := 9 + r.next() * 20
		if y + high > KINDLE.cliff(x) - 2:
			continue
		c.poly([[x, y], [x + wide * 0.5, y + 2], [x + wide * 0.36, y + high], [x - wide * 0.3, y + high * 0.8]], Color(Color("7d8e87"), 0.34))
		c.poly([[x + wide * 0.5, y + 2], [x + wide, y + high * 0.4], [x + wide * 0.7, y + high * 0.95], [x + wide * 0.36, y + high]], Color(Color("1f2a29"), 0.45))
	for i in 90: # cracks and moss
		var x := r.next() * 1800
		var y := KINDLE.cliff(x) * (0.1 + r.next() * 0.75)
		if i % 3 == 0:
			c.ellipse(x, y, 8 + r.next() * 16, 2.4 + r.next() * 3, Color(Color("4f7d50"), 0.6))
		else:
			c.line([[x, y], [x + 3, y + 8], [x - 1, y + 15], [x + 4, y + 21]], 1.1, Color("222d2c"))
	# The river comes out from under it.
	var out := KINDLE.river_x(150)
	var at := KINDLE.cliff(out)
	for arch: Array in [[74, 72, Color("222d2c")], [66, 62, Color("0a1213")]]:
		c.move(out - arch[0], at + 4)
		c.cubic(Vector2(out - arch[0] * 0.95, at - arch[1] * 1.1), Vector2(out + arch[0] * 0.95, at - arch[1] * 1.1), Vector2(out + arch[0], at + 4))
		c.fill(arch[2])
	c.poly([[out - 50, at - 12], [out + 50, at - 12], [out + 57, at + 6], [out - 57, at + 6]], Color("25565c"))
	for i in 7:
		c.line([[out - 46 + i * 14, at - 2 + i % 2 * 3], [out - 36 + i * 14, at - 1 + i % 2 * 3]], 1.8, Color("9fd0d0"))
	# Loose rock along the foot.
	for i in 74:
		var x := 14 + i * 24.6 + r.next() * 14
		var s := 4 + r.next() * 9
		var y := KINDLE.cliff(x) + 1 + r.next() * 5
		if absf(x - KINDLE.MINE_X) < 128 or absf(x - out) < 84:
			continue
		rock(c, x, y, s)
		if i % 3 == 0:
			rock(c, x + s * 1.3, y + 3, s * 0.5)


static func rock(c: PEN, x: float, y: float, s: float) -> void:
	c.ellipse(x + 1.5, y + s * 0.35, s * 1.25, s * 0.55, SHADE)
	c.poly([[x - s * 1.1, y + s * 0.35], [x - s * 0.9, y - s * 0.5], [x - s * 0.2, y - s], [x + s * 0.7, y - s * 0.7], [x + s * 1.1, y + s * 0.3], [x + s * 0.2, y + s * 0.6]], INK)
	c.poly([[x - s * 0.96, y + s * 0.28], [x - s * 0.78, y - s * 0.42], [x - s * 0.16, y - s * 0.86], [x + s * 0.6, y - s * 0.58], [x + s * 0.95, y + s * 0.24], [x + s * 0.18, y + s * 0.48]], Color("5d6b67"))
	c.poly([[x - s * 0.7, y - s * 0.38], [x - s * 0.14, y - s * 0.78], [x + s * 0.5, y - s * 0.54], [x - s * 0.05, y - s * 0.2]], Color("8b9b93"))


## The place where the apes mine. `look` as in mine.gd: 0 is whole, 4 has the crack, 5 is the cave.
static func face(c: PEN, look: int) -> void:
	if look >= 5:
		for arch: Array in [[46, 104, Color("1a2322")], [40, 95, Color("0b1112")], [31, 76, Color("04080a")]]:
			c.move(-arch[0], 4)
			c.cubic(Vector2(-arch[0] * 1.15, -arch[1] * 1.25), Vector2(arch[0] * 0.95, -arch[1] * 1.4), Vector2(arch[0], 4))
			c.fill(arch[2])
		for tooth: Array in [[-24, -66, 13], [-9, -78, 17], [8, -78, 12], [22, -68, 15]]: # hanging from the roof
			c.poly([[tooth[0] - 4, tooth[1]], [tooth[0] + 4, tooth[1]], [tooth[0], tooth[1] + tooth[2]]], Color("2b3837"))
		c.ellipse(0, 3, 38, 6, Color("23211d"))
		for s: Array in [[-52, 4, 11], [-40, 9, 7], [-64, 10, 6], [50, 5, 12], [38, 10, 6], [66, 9, 7], [-30, 12, 4], [27, 13, 4]]:
			rock(c, s[0], s[1], s[2])
		return
	for i in 5: # bare, struck rock
		var x: float = [-46, 46, -78, 78, -110][i]
		c.poly([[x - 13, -6], [x - 9, -30], [x + 5, -36], [x + 14, -18], [x + 11, -3]], Color("56645f"))
		c.poly([[x - 9, -30], [x + 5, -36], [x + 2, -20], [x - 7, -14]], Color("93a39a"))
		c.line([[x - 4, -26], [x + 1, -18], [x - 3, -10]], 1.3, Color("222d2c"))
		rock(c, x + 9, 2, 3)
	if look == 0:
		return
	var line := [Vector2(1, 0), Vector2(-5, -16), Vector2(4, -30), Vector2(-3, -46), Vector2(7, -61), Vector2(1, -78), Vector2(9, -94)]
	var far := line.slice(0, 2 + look + int(look == 4))
	c.line(far, 3.0 + look * 0.8, Color("131b1b"))
	for i in range(1, far.size() - 1):
		var side := 1 if i % 2 else -1
		c.line([far[i], far[i] + Vector2(side * (7 + look * 3), -6), far[i] + Vector2(side * (11 + look * 4), -2)], 1.8, Color("18211f"))
	if look == 4: # wide enough for a hand, with a cold light in it
		c.poly([[-7, 1], [-13, -16], [-4, -31], [-11, -46], [0, -62], [-3, -76], [7, -94], [10, -76], [14, -61], [5, -46], [12, -30], [4, -16], [9, 1]], Color("0a1011"))
		c.line([[0, -4], [-4, -16], [4, -30], [-3, -46], [7, -61], [3, -74]], 2.4, Color("6fb2b0"))


# --- Your own house ---

static func home(c: PEN, stage: int) -> void:
	match stage:
		0:
			for p: Vector2 in [Vector2(-42, -30), Vector2(42, -30), Vector2(42, 0), Vector2(-42, 0)]:
				c.line([p, p - Vector2(0, 9)], 4, INK)
				c.line([p, p - Vector2(0, 9)], 2.6, Color("a5805a"))
			c.line([[-42, -7], [42, -7]], 0.9, Color("efe3cc"))
			c.line([[-42, -37], [42, -37]], 0.9, Color("efe3cc"))
		1:
			_tent(c)
		2:
			_cottage(c, false)
		3:
			_cottage(c, true)


static func _tent(c: PEN) -> void:
	c.ellipse(3, -2, 52, 13, SHADE)
	c.poly([[-49, 1], [-4, -72], [4, -72], [49, 1]], INK)
	c.poly([[-46.5, -0.4], [0, -70], [46.5, -0.4]], Color("6b4d33"))
	var r := RAND.new(5)
	for i in 21: # twigs from the ridge down
		var k := i / 20.0 * 2 - 1
		var foot := Vector2(k * 45, -1 - r.next() * 2)
		var top := Vector2(k * 3 + (r.next() - 0.5) * 3, -70 - r.next() * 9)
		c.line([foot, top], 3.8, Color("3f2d1f"))
		c.line([foot, top], 2.5, [Color("8a6a48"), Color("a08158"), Color("765637")][i % 3])
	for i in 60: # leaves stuck between them
		var y := -6 - r.next() * 50
		var x := (r.next() * 2 - 1) * (46 + y * 0.62)
		if absf(x) < 14 + y * 0.12:
			continue
		ART.leaf(c, x, y, (r.next() - 0.5) * 9, 4 + r.next() * 3, [Color("4f8f4a"), Color("6b7f3c"), Color("7c5b34")][i % 3])
	c.poly([[-14, 1], [-1, -45], [2, -45], [15, 1]], INK)
	c.poly([[-11.6, 0.4], [0.4, -42], [12.6, 0.4]], Color("20160f"))
	c.poly([[-11.6, 0.4], [0.4, -42], [-3.6, 0.4]], Color("8f6b47"))
	c.ellipse(4, -4, 6, 2.2, Color("b04a37")) # a corner of your blanket


static func _cottage(c: PEN, stone: bool) -> void:
	c.ellipse(4, -3, 60, 14, SHADE)
	c.rect(-34, -100, 15, 34, INK)
	c.rect(-32.8, -98.8, 12.6, 32, Color("87928a") if stone else Color("6f756e"))
	c.rect(-47, -47, 94, 48, INK)
	var r := RAND.new(8)
	if stone:
		c.rect(-45.6, -45.6, 91.2, 45.6, Color("4c5753"))
		for row in 6:
			var x := -45.0 - r.next() * 6
			while x < 45:
				var wide := 10 + r.next() * 8
				var left := maxf(x, -45)
				var right := minf(x + wide, 45)
				if right - left > 3:
					var tone: Color = [Color("7b8882"), Color("8b9890"), Color("6b7872"), Color("939d92")][int(r.next() * 4)]
					c.round_rect(Rect2(left + 0.6, -45 + row * 7.5, right - left - 1.2, 6.5), 1.8, tone)
					c.line([[left + 2.4, -44 + row * 7.5], [right - 2.6, -44 + row * 7.5]], 1, tone.lightened(0.25))
				x += wide
	else: # whole logs, with their ends at the corners
		for row in 6:
			var y := -44.5 + row * 7.5
			c.rect(-45.6, y, 91.2, 6.8, Color("8f6b47") if row % 2 else Color("9d7850"))
			c.line([[-45, y + 1.2], [45, y + 1.2]], 1.2, Color("bb9468"))
			c.line([[-45, y + 6.4], [45, y + 6.4]], 1, Color("51392a"))
			for x: float in [-47.0, 47.0]:
				c.ellipse(x, y + 3.4, 4, 3.8, INK)
				c.ellipse(x, y + 3.4, 3, 2.9, Color("c69c6b"))
				c.ellipse(x, y + 3.4, 1.4, 1.3, Color("8f6b47"))
	c.round_rect(Rect2(-12, -36, 24, 38), 5, INK)
	c.round_rect(Rect2(-10.4, -34.4, 20.8, 35), 4, Color("35524e"))
	c.line([[-3.6, -33], [-3.6, 0]], 0.9, Color("213733"))
	c.line([[3.6, -33], [3.6, 0]], 0.9, Color("213733"))
	c.ellipse(6.8, -16, 1.5, 1.5, Color("e0b455"))
	for x: float in [-29.0, 29.0]:
		c.rect(x - 9.5, -36, 19, 18, INK)
		c.rect(x - 8, -34.6, 16, 15, Color("ffcf7a"))
		c.rect(x - 8, -27, 16, 7.4, Color("ffb95c"))
		c.line([[x, -35], [x, -19]], 1.4, Color("4a3524"))
		c.line([[x - 8, -27], [x + 8, -27]], 1.4, Color("4a3524"))
	var tones := [Color("3f5f68"), Color("4a6d76"), Color("2b444b"), Color("7fa3a8")] if stone else [Color("55703f"), Color("647f49"), Color("3b5030"), Color("8fae68")]
	c.poly([[-57, -41], [-38, -87], [38, -87], [57, -41]], INK)
	for row in 5:
		var y := -85 + row * 8.6
		var half := 37.5 + row * 3.5
		c.poly([[-half, y], [half, y], [half + 3.5, y + 8.8], [-half - 3.5, y + 8.8]], tones[row % 2])
		var x := -half + (4 if row % 2 else 0)
		while x < half:
			c.line([[x, y + 1], [x - 0.8, y + 8]], 0.9, tones[2])
			x += 9
		c.line([[-half - 3, y + 8.6], [half + 3, y + 8.6]], 1.1, tones[2])
	c.line([[-37, -86], [37, -86]], 3, tones[3])


static func table(c: PEN) -> void:
	c.ellipse(2, 0, 25, 7, SHADE)
	for x: float in [-18.0, 18.0]:
		c.line([[x, 2], [x, -16]], 5.4, INK)
		c.line([[x, 2], [x, -16]], 3.8, Color("6b4d33"))
	c.poly([[-24, -13], [24, -13], [21, -27], [-21, -27]], INK)
	c.poly([[-22, -15], [22, -15], [19.6, -25.6], [-19.6, -25.6]], Color("b58c60"))
	c.line([[-21, -18.6], [21, -18.6]], 0.9, Color("8a6440"))
	c.line([[-20, -22], [20, -22]], 0.9, Color("8a6440"))
	c.rect(-23, -14, 46, 4, INK)
	c.rect(-22, -13.4, 44, 2.6, Color("8f6b47"))
	c.line([[-13, -18], [-4, -26]], 3.4, INK) # a hammer
	c.line([[-13, -18], [-4, -26]], 2, Color("8a6a48"))
	c.line([[-8, -29], [-1, -23]], 6, INK)
	c.line([[-8, -29], [-1, -23]], 4.2, Color("87938a"))
	c.poly([[5, -18], [17, -20], [16, -23], [6, -21.6]], Color("c9d2c8")) # and a saw
	c.ellipse(5, -20, 2.8, 2.6, Color("9c553c"))


static func chest(c: PEN) -> void:
	c.ellipse(2, 0, 19, 5.5, SHADE)
	c.rect(-16, -16, 32, 17, INK)
	c.move(-16, -15)
	c.cubic(Vector2(-16, -30), Vector2(16, -30), Vector2(16, -15))
	c.fill(INK)
	c.rect(-14.6, -14, 29.2, 13.6, Color("8f6b47"))
	c.line([[-14, -7.4], [14, -7.4]], 1, Color("5f452d"))
	c.move(-14.4, -16)
	c.cubic(Vector2(-14, -27.6), Vector2(14, -27.6), Vector2(14.4, -16))
	c.fill(Color("a5805a"))
	for x: float in [-10.0, 10.0]:
		c.line([[x, -1], [x, -23]], 3, Color("5c6963"))
	c.round_rect(Rect2(-3.6, -18, 7.2, 8), 1.6, INK)
	c.round_rect(Rect2(-2.5, -17, 5, 6), 1.2, Color("e0b455"))


## The open crate at the mountain, `heap` from 0, empty, to 3, piled high.
static func stone_crate(c: PEN, heap: int) -> void:
	c.ellipse(2, 1, 23, 6, SHADE)
	c.poly([[-19, -17], [-15, -25], [15, -25], [19, -17]], INK)
	c.poly([[-17, -17], [-13.8, -23.6], [13.8, -23.6], [17, -17]], Color("2a2019"))
	var rocks := [[-9, -19, 5.6], [0, -20, 6.2], [9, -19, 5.4], [-5, -24, 5.6], [5, -24.4, 5.8], [-12, -22, 4.6], [12, -22, 4.6], [0, -29, 5.6], [-8, -27, 4.4], [8, -27.4, 4.2]]
	for i: int in [0, 3, 7, 10][heap]:
		var rock: Array = rocks[i]
		var s: float = rock[2]
		var shape := func(k: float) -> Array: return [[-1.0, 0.1], [-0.5, -0.8], [0.45, -0.9], [1.0, -0.1], [0.6, 0.7], [-0.6, 0.75]].map(func(p: Array) -> Array: return [rock[0] + p[0] * s * k, rock[1] + p[1] * s * k])
		c.poly(shape.call(1.22), INK)
		c.poly(shape.call(1.0), Color("76847d") if i % 2 else Color("67756f"))
		c.poly([[rock[0] - s * 0.5, rock[1] - s * 0.7], [rock[0] + s * 0.4, rock[1] - s * 0.8], [rock[0] + s * 0.1, rock[1] - s * 0.1]], Color("a3afa4"))
	c.rect(-19, -18, 38, 19, INK)
	for k in 3:
		c.rect(-17.6, -16.6 + k * 5.7, 35.2, 5, Color("a5805a") if k % 2 else Color("957150"))
	for x: float in [-17.6, 13.8]:
		c.rect(x, -16.6, 3.8, 16.4, Color("7a5a3c"))


## The notice board, with `papers` notes on it.
static func board(c: PEN, papers: int) -> void:
	c.ellipse(3, 0, 30, 7, SHADE)
	for x: float in [-21.0, 21.0]:
		c.line([[x, 2], [x, -50]], 6.4, INK)
		c.line([[x, 2], [x, -50]], 4.4, Color("7a5c3e"))
		c.line([[x - 1, 0], [x - 1, -48]], 1.1, Color("a5805a"))
	c.round_rect(Rect2(-27, -49, 54, 35), 3, INK)
	for k in 4:
		c.rect(-25.4, -47.4 + k * 8, 50.8, 7.4, Color("98744e") if k % 2 else Color("8a6844"))
		c.line([[-24, -46.4 + k * 8], [24, -46.4 + k * 8]], 0.8, Color("b58c60"))
	for i in papers:
		c.save()
		c.translate(-16 + i * 16, -41 + [0, 3, 1][i])
		c.rotate([-0.08, 0.06, -0.04][i])
		c.rect(-6.6, -1.6, 13.2, 19.2, INK)
		c.rect(-5.6, -0.6, 11.2, 17.2, Color("efe3cc"))
		for k in 3:
			c.line([[-3.6, 5 + k * 3.6], [3.6 - k % 2 * 2, 5 + k * 3.6]], 1, Color("8a7a62"))
		c.ellipse(0, 1, 1.9, 1.9, Color("c8372f"))
		c.restore()
	for side: float in [-1.0, 1.0]:
		c.line([[side * 32, -46], [0, -62.6]], 5.8, INK)
	c.line([[-31, -46.6], [0, -62.6]], 3.6, Color("9c553c"))
	c.line([[31, -46.6], [0, -62.6]], 3.6, Color("8e4a35"))


## A black pot on three legs, over embers of its own.
static func pot(c: PEN) -> void:
	c.ellipse(2, 0, 21, 7, SHADE)
	c.ellipse(0, 0, 13, 5, Color("2b1a14"))
	for e: Array in [[-6, 0, 3.4], [1, 1.4, 3.8], [6, -0.6, 3], [-1, -1.6, 2.8]]:
		c.ellipse(e[0], e[1], e[2], e[2] * 0.6, Color("d9482a"))
		c.ellipse(e[0], e[1] - 0.3, e[2] * 0.55, e[2] * 0.3, Color("ffb95c"))
	for leg: Array in [[-19, 3], [19, 3], [5, -7]]:
		c.line([[leg[0], leg[1]], [0, -50]], 4.4, INK)
		c.line([[leg[0], leg[1]], [0, -50]], 2.8, Color("8a6a48"))
	c.line([[-3.4, -47], [3.4, -45]], 3, Color("c69c6b"))
	c.line([[0, -46], [0, -32]], 1.6, INK)
	c.move(-10, -21)
	c.quad(0, -45, 10, -21)
	c.stroke(1.5, INK)
	c.ellipse(0, -14, 13.4, 11, INK)
	c.ellipse(0, -14, 12, 9.6, Color("3d4645"))
	c.ellipse(-4, -15, 5, 5, Color("566260"))
	c.ellipse(0, -21, 12.6, 4.6, INK)
	c.ellipse(0, -21.4, 11.2, 3.5, Color("6a7674"))
	c.ellipse(0, -21, 9.4, 2.6, Color("7a4a2a"))
	c.ellipse(-3, -21.4, 2.4, 1.1, Color("d08a4a"))
	c.ellipse(4, -20.8, 1.8, 0.9, Color("9fbf5a"))


## A soft cloud of dust.
static func puff(c: PEN, x: float, y: float, size: float, thick: float) -> void:
	var stops := []
	for i in 5:
		var k := i / 4.0
		stops.append([size * k, Color(Color("b4b6a8"), thick * (1 - k) * (1 - k * 0.4))])
	c.save()
	c.translate(x, y)
	c.scale(1.35, 0.85)
	c.radial(0, 0, stops, 20)
	c.restore()


## The wall coming down: rocks and dust over the cave, `k` from 0 to 1 and then on for the dust.
static func crumble(c: PEN, k: float, after: float) -> void:
	var r := RAND.new(19)
	for i in 46:
		var x := (r.next() - 0.5) * 92
		var y := -r.next() * 100
		var s := 5 + r.next() * 10
		var late := r.next() * 0.45
		var side := (r.next() - 0.5) * 60
		var q := clampf((k - late) / 0.55, 0, 1)
		if q >= 1:
			continue
		rock(c, x + side * q, minf(y + (110 + r.next() * 20) * q * q, 12 + r.next() * 14), s)
	var thick := smoothstep(0.1, 0.7, k) * (1 - smoothstep(0.3, 3.0, after))
	for i in 34:
		var x := (r.next() - 0.5) * 170 * (0.5 + k * 0.6 + after * 0.12)
		var y := 10 - r.next() * 80 * (k + after * 0.15)
		puff(c, x, y, 20 + r.next() * 28, 0.2 * thick)
