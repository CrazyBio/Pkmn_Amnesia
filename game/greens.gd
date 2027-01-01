extends RefCounted
## What grows, in detail: the trees of the forest, the crops in each stage, and five designs each of the fields, the berry
## plots and the flower beds. The crop goes with the design of the plot it stands on.

const PEN := preload("res://game/pen.gd")
const RAND := preload("res://game/rand.gd")
const ART := preload("res://game/item_art.gd")
const F := preload("res://game/fine.gd")
const INK := ART.INK
const SHADE := F.SHADE
const EDGE := Color("0a1c17")
const BARK := Color("6a4c34")
## Leaves from the deepest shade to the brightest light.
const OAK := [Color("12301f"), Color("1d4a2e"), Color("2f6b3c"), Color("478a48"), Color("6ea655"), Color("9cc468")]
const BIRCH := [Color("1f4230"), Color("32654a"), Color("4b875a"), Color("71a865"), Color("9cc474"), Color("c6da8a")]
const BEECH := [Color("102c33"), Color("1b474a"), Color("296662"), Color("3e8677"), Color("62a688"), Color("93c49c")]
const WILLOW := [Color("1a3524"), Color("2b5635"), Color("437844"), Color("659754"), Color("8db466"), Color("b6cc7e")]
const PINE := [Color("0b2522"), Color("143b36"), Color("20564a"), Color("32755f"), Color("529274"), Color("82b18c")]
const FRUIT := {
	"oran": [Color("16392f"), Color("225a45"), Color("357d58"), Color("539b67"), Color("7cb87a"), Color("a9d192")],
	"cheri": [Color("23361c"), Color("3a5727"), Color("557b33"), Color("789b41"), Color("9fb955"), Color("c6d376")],
	"lum": [Color("123a24"), Color("1d5f33"), Color("2f8442"), Color("55a550"), Color("85c163"), Color("b6da80")],
}

static var _done := {}


## A crop or berry tree, made only once for each way it can look.
static func stamp(c: PEN, what: String, stage: int, tree: bool) -> void:
	var id := [what, stage, tree]
	if not _done.has(id):
		var pen := PEN.new()
		if tree:
			berry_tree(pen, what, stage)
		else:
			crop(pen, what, stage)
		_done[id] = pen.mesh()
	c.stamp(_done[id])


# --- The forest ---

static func tree(c: PEN, kind: int) -> void:
	c.ellipse(9, 2, 34, 11, Color(0.01, 0.05, 0.05, 0.42))
	match kind:
		0: # an oak
			F.trunk(c, 60, 6.4, Color("5f4632"), 3)
			for b: Array in [[-22, -60], [20, -62], [3, -70]]:
				F.beam(c, Vector2(0, -36), Vector2(b[0], b[1]), 3, Color("54402e"), 0.8)
			F.crown(c, [[-23, -52, 17, 13], [23, -54, 17, 13], [0, -51, 20, 13], [-15, -71, 19, 15], [16, -73, 18, 15], [1, -87, 18, 13]], OAK, 5)
		1: # a spruce
			F.trunk(c, 34, 4.6, Color("57402f"), 4, 0, 1.3)
			_spruce(c, 6, 36, 14, 7)
		2: # a birch
			F.trunk(c, 64, 4.8, Color("c9cdbf"), 5, 2, 1.1)
			for i in 10:
				var y := -5.0 - i * 5.4
				F.sliver(c, Vector2(-4.4 + i % 3 * 2.6, y), Vector2(0.4 + i % 3 * 1.7, y - 0.5), 1.8, Color("2d302c"))
			for b: Array in [[-16, -62], [17, -66]]:
				F.beam(c, Vector2(1, -42), Vector2(b[0], b[1]), 2, Color("b5baad"), 0.7)
			F.crown(c, [[-18, -55, 13, 12], [19, -57, 13, 12], [0, -62, 17, 13], [-12, -76, 14, 13], [13, -79, 14, 13], [1, -94, 12, 12]], BIRCH, 7, 0.84, 1.1)
		3: # a beech, wide and round
			F.trunk(c, 54, 7, Color("6c675c"), 6)
			F.crown(c, [[-26, -47, 14, 11], [26, -49, 14, 11], [-9, -48, 17, 11], [12, -50, 17, 11], [-20, -65, 18, 14], [21, -67, 18, 14], [0, -69, 20, 15], [-9, -84, 17, 12], [11, -85, 16, 12]], BEECH, 9, 1.05)
		4: # a tall pine with its crown in cushions
			F.trunk(c, 74, 4.6, Color("84583a"), 8, 3, 1.1)
			for b: Array in [[-20, -56], [22, -62], [-14, -74]]:
				F.beam(c, Vector2(1.4, b[1] + 16), Vector2(b[0], b[1]), 2.2, Color("774f35"), 0.7)
			for l: Array in [[-19, -52, 16, 7], [22, -58, 16, 7], [-2, -66, 20, 8], [-14, -76, 15, 7], [16, -79, 15, 7], [2, -90, 15, 8], [3, -101, 9, 6]]:
				_cushion(c, l[0], l[1], l[2], l[3], int(l[0]) + 40)
		_: # an old one, crooked and mossy
			F.trunk(c, 58, 7.6, Color("5d5140"), 9, -4, 1.2)
			c.ellipse(-1, -27, 3.6, 4.8, INK)
			c.ellipse(-0.6, -26.6, 2.5, 3.7, Color("140e0a"))
			for m: Array in [[-6, -8, 4], [4, -18, 3.4], [-6, -36, 3.6], [8, 1, 4.6]]:
				F.moss(c, m[0], m[1], m[2])
			for b: Array in [[-25, -58], [21, -58]]:
				F.beam(c, Vector2(-2, -38), Vector2(b[0], b[1]), 3.2, Color("54493a"), 0.8)
			F.crown(c, [[-25, -57, 16, 12], [22, -58, 16, 12], [-4, -60, 18, 13], [-17, -74, 16, 13], [13, -75, 17, 13], [-3, -87, 15, 11]], WILLOW, 11)
			var r := RAND.new(6)
			for i in 13: # what hangs down: strands of different lengths, thinner towards their end
				var x := -37.0 + i * 6.1 + (r.next() - 0.5) * 4
				var top := -53.0 + absf(x) * 0.1
				var long := 6 + r.next() * r.next() * 20
				var sway := (r.next() - 0.5) * 5
				c.line([[x, top], [x + sway * 0.5, top + long * 0.6], [x + sway, top + long]], 1.1, WILLOW[0])
				for k in int(long / 2.0):
					var t := k * 2.0 / long
					var side := -1.0 if (k + i) % 2 else 1.0
					var at := Vector2(x + sway * t, top + long * t)
					F.sliver(c, at, at + Vector2(side * (3.4 - t * 1.4), 3.4), 2.1 - t * 0.7, WILLOW[1 + int(r.next() * 3.4)])


## Needles in tiers, each hanging over the one below.
static func _spruce(c: PEN, tiers: int, wide: float, step: float, number: int) -> void:
	var r := RAND.new(number)
	for tier in tiers:
		var y := -24 - tier * step
		var w := wide * (1 - tier / (tiers + 0.7))
		var top := y - step * 1.85
		var edge := [Vector2(0, top)]
		var many := 11
		for i in many:
			var x := lerpf(w, -w, i / float(many - 1))
			edge.append(Vector2(x, y + (5.0 if i % 2 else 0.0) + (1 - pow(x / w, 2)) * 5))
		c.poly(edge.map(func(p: Vector2) -> Vector2: return Vector2(p.x * 1.05, p.y + (1.3 if p.y > top else -1.5))), Color("061512"))
		F.grade(c, edge, PINE[1], PINE[0])
		for row in 4: # twigs from the stem outward, the upper ones over the lower ones
			var k := 1 - row * 0.24
			var count := int(7 * k) + 3
			for i in count:
				var side := (i + 0.5) / count * 2 - 1
				var at := Vector2(side * w * k * 0.82, lerpf(top, y, k * 0.86) + (1 - side * side) * 4)
				var lit := clampf(0.56 - side * 0.34 + (r.next() - 0.5) * 0.3 + tier * 0.03, 0, 0.99)
				var tone: Color = PINE[1 + int(lit * 4.9)]
				for n in 3:
					var way := Vector2(side * 4.4 + (n - 1) * 2.1, 5.6 - absf(side) * 1.2)
					F.sliver(c, at - way * 0.4, at + way, 1.7, tone.darkened(0.12 * n))


static func _cushion(c: PEN, x: float, y: float, rx: float, ry: float, number: int) -> void:
	c.ellipse(x, y, rx + 1.2, ry + 1.2, Color("061512"))
	var since := c.mark()
	c.ellipse(x, y, rx, ry, Color.WHITE)
	c.paint(since, Vector2(x, y - ry), Vector2(x, y + ry), PINE[2], PINE[0])
	var r := RAND.new(number)
	for i in int(rx * 5):
		var a := r.next() * TAU
		var d := sqrt(r.next())
		var p := Vector2(cos(a) * d, sin(a) * d)
		var lit := clampf(0.5 - p.y * 0.42 - p.x * 0.2 + (r.next() - 0.5) * 0.3, 0, 0.99)
		var at := Vector2(x + p.x * rx, y + p.y * ry)
		F.sliver(c, at, at + Vector2(p.x * 4.6 + (r.next() - 0.5) * 3, -3.6 - r.next() * 1.6 + p.y * 3), 1.3, PINE[1 + int(lit * 5)])


# --- Berry trees ---

static func berry_tree(c: PEN, what: String, stage: int) -> void:
	var size: float = [0.35, 0.6, 0.85, 1.0][stage]
	var ripe := stage >= 3
	c.ellipse(5 * size, 1, 26 * size, 8 * size, SHADE)
	c.save()
	c.scale(size, size)
	var greens: Array = FRUIT.get(what, FRUIT.oran)
	var spots := []
	# led along a trellis
	for x: float in [-22.0, 22.0]:
		F.beam(c, Vector2(x, 2), Vector2(x, -62), 2.6, Color("a5805a"), 0.9)
	for y: float in [-26.0, -42.0, -58.0]:
		F.beam(c, Vector2(-25, y), Vector2(25, y), 1.8, Color("b58c60"), 0.8)
	F.trunk(c, 58, 3.4, BARK, 8)
	for y: float in [-26.0, -42.0, -58.0]:
		F.crown(c, [[-13, y - 1, 11, 5.4], [13, y - 1, 11, 5.4], [0, y - 2, 8, 5]], greens, int(-y), 0.72, 1.2)
	spots = [[-20, -24], [-9, -28], [9, -24], [19, -28], [-15, -42], [14, -41], [-11, -59], [11, -58]]
	if stage == 2: # blossom first
		for k in spots.size():
			F.bloom(c, spots[k][0], spots[k][1], 2, Color("fbe9ee") if what != "oran" else Color("e4ecff"))
	c.restore()
	if ripe:
		for b: Array in spots:
			ART.leaf(c, b[0], b[1] - 3, 3.4, -2.6, greens[5])
			fruit(c, what, b[0], b[1], 3.9)


## A berry with its shade, its light and its stalk.
static func fruit(c: PEN, what: String, x: float, y: float, r: float) -> void:
	if what == "cheri":
		c.line([[x, y - r * 0.7], [x + r * 0.5, y - r * 1.9]], 0.9, Color("4c6b2c"))
	ART.berry(c, what, x, y, r)
	c.ellipse(x + r * 0.28, y + r * 0.46, r * 0.5, r * 0.28, Color(0, 0, 0.05, 0.2))
	c.ellipse(x - r * 0.4, y - r * 0.44, r * 0.17, r * 0.13, Color(1, 1, 0.96, 0.9))


# --- Crops on a field ---

static func crop(c: PEN, what: String, stage: int) -> void:
	if what != "wheat": # berries on a field, from an old save
		_berry_bush(c, what, stage)
		return
	var r := RAND.new(10)
	var all := []
	for row in 3:
		for k in 7:
			all.append(Vector2(-14.4 + k * 4.8 + (r.next() - 0.5) * 1.8, -5.4 + row * 5.4 + (r.next() - 0.5) * 1.2))
	for i in all.size():
		var p: Vector2 = all[i]
		var lean := (r.next() - 0.5) * 4
		match stage:
			0:
				if i % 2 == 0:
					for way: float in [-1.0, 1.0]:
						F.sliver(c, p, p + Vector2(way * 2.6, -5 - r.next() * 2), 1.9, Color("8bcf6d") if way < 0 else Color("5f9a48"))
			1:
				var high: float = 14.0 + r.next() * 3
				for n in 3:
					var tip := p + Vector2(lean + (n - 1) * 3.4, -high * (1 - absf(n - 1) * 0.2))
					F.sliver(c, p, tip, 2, [Color("4f8a42"), Color("7fb556"), Color("65a04b")][n])
			_:
				_wheat(c, p, lean, i, r)


static func _wheat(c: PEN, p: Vector2, lean: float, i: int, r: RAND) -> void:
	var high: float = 23.0 + r.next() * 4
	var tones := [Color("8f7434"), Color("dcc06a"), Color("f9eab0")]
	var tip := p + Vector2(lean, -high)
	c.line([p, p + Vector2(lean * 0.25, -high * 0.55), tip], 1.9, tones[0].darkened(0.35))
	c.line([p, p + Vector2(lean * 0.25, -high * 0.55), tip], 1.1, tones[1].darkened(0.12))
	if i % 3 == 0:
		F.sliver(c, p + Vector2(0, -high * 0.3), p + Vector2(4.4, -high * 0.5), 1.4, Color("a9a04e"))
	var way := Vector2(lean * 0.6, -8).normalized()
	for k in 5: # long beards
		c.line([tip - way * k * 1.6, tip + way * 5.4 + way.orthogonal() * (k - 2) * 1.7], 0.5, tones[2])
	for k in 5:
		var at := tip - way * (k * 1.9 - 1)
		for side: float in [1.0, -1.0]:
			var out := at + way.orthogonal() * side * 1.3
			var to := out + way * 2.8 + way.orthogonal() * side * 0.9
			F.sliver(c, out - way * 0.9, to + way * 0.5, 3, tones[0])
			F.sliver(c, out - way * 0.4, to, 2, tones[2] if side * way.orthogonal().x < 0 else tones[1])



static func _berry_bush(c: PEN, what: String, stage: int) -> void:
	var greens: Array = FRUIT.get(what, FRUIT.oran)
	for k in 3:
		var x := -11 + k * 11.0
		if stage == 0:
			ART.leaf(c, x, 3, -4, -6, greens[3])
			ART.leaf(c, x, 3, 4, -7, greens[4])
			continue
		F.crown(c, [[x, -3.0 - stage, 5.6, 6.0 + stage]], greens, k + 3, 0.5, 1.3)
		if stage > 1:
			fruit(c, what, x - 2.4, -3, 2.6)
			fruit(c, what, x + 2.6, -7, 2.6)


# --- Places to grow something ---

static func _earth(c: PEN, half: float, deep: float, wet: bool, number: int, rows := 4) -> void:
	var r := RAND.new(number)
	var tone := Color("4b3424") if wet else Color("78583b")
	c.round_rect(Rect2(-half, -deep, half * 2, deep * 2), 3.4, tone.darkened(0.45))
	for k in rows:
		var y := -deep + (k + 0.5) * deep * 2 / rows
		var high := deep * 1.5 / rows
		var w := half - 1.4
		c.ellipse(0, y + high * 0.3, w, high * 0.72, tone.darkened(0.28))
		F.box(c, -w, y - high * 0.5, w * 2, high * 0.8, tone.lightened(0.14), tone.darkened(0.2))
		c.line([[-w + 1, y - high * 0.46], [w - 1, y - high * 0.46]], 0.8, tone.lightened(0.26 if not wet else 0.36))
		for i in 13:
			var at := Vector2((r.next() * 2 - 1) * (w - 1), y + (r.next() - 0.6) * high * 0.7)
			c.ellipse(at.x, at.y, 0.7 + r.next(), 0.5 + r.next() * 0.4, tone.darkened(0.3) if i % 2 else tone.lightened(0.24))


static func bed(c: PEN, wet: bool) -> void:
	c.round_rect(Rect2(-22, -15, 46, 33), 7, Color(0.01, 0.04, 0.04, 0.34))
	# between round logs
	_earth(c, 18.6, 13.6, wet, 6)
	for side: Array in [[[-20, -14], [20, -14]], [[-20, -14], [-20, 14]], [[20, -14], [20, 14]], [[-20, 14], [20, 14]]]:
		F.beam(c, Vector2(side[0][0], side[0][1]), Vector2(side[1][0], side[1][1]), 4.4, Color("a47c50"))
	for x: float in [-20.0, 20.0]:
		for y: float in [-14.0, 14.0]:
			F.rings(c, x, y, 3.1, 0.92)
	F.moss(c, -10, 13, 4.4)


static func hole(c: PEN) -> void:
	c.ellipse(1, 2, 19, 9.6, SHADE)
	var since := c.mark()
	c.ellipse(0, 0, 17, 8.8, Color.WHITE)
	c.paint(since, Vector2(0, -8), Vector2(0, 8), Color("8a6444"), Color("3f2c1e"))
	c.ellipse(0, -1.6, 9.4, 4.2, Color("2c1f15"))
	c.ellipse(0, -0.8, 8, 3.2, Color("4a3424"))
	var r := RAND.new(6)
	for i in 30:
		var p := Vector2.from_angle(r.next() * TAU) * (0.6 + r.next() * 0.34) * Vector2(17, 8.6)
		c.ellipse(p.x, p.y, 0.8 + r.next(), 0.6 + r.next() * 0.5, Color("a07a55") if i % 2 else Color("3b2a1d"))
	# woven twigs
	for row in 2:
		var line := range(33).map(func(k: int) -> Vector2: return Vector2(cos(k / 32.0 * TAU) * 17.6, sin(k / 32.0 * TAU) * 9 - row * 2.2))
		c.line(line, 2.8, INK)
		c.line(line, 1.6, Color("c69c6b") if row else Color("8a6a48"))
	for k in 12:
		var a := k / 12.0 * TAU
		F.beam(c, Vector2(cos(a) * 17.6, sin(a) * 9 + 1), Vector2(cos(a) * 17.6, sin(a) * 9 - 5), 1.5, Color("a5805a"), 0.7)


# --- Flowers ---

static func _stem(c: PEN, x: float, y: float, lean: float, high: float) -> Vector2:
	var tip := Vector2(x + lean, y - high)
	c.line([[x, y], [x + lean * 0.3, y - high * 0.5], tip], 2, Color("1f4a2c"))
	c.line([[x, y], [x + lean * 0.3, y - high * 0.5], tip], 1.1, Color("6fae58"))
	for way: float in [-1.0, 1.0]:
		ART.leaf(c, x + lean * 0.2, y - high * (0.3 + way * 0.07), way * 4.6, -2.6, Color("7cb25c") if way < 0 else Color("3f7f48"))
	return tip


static func _petals(c: PEN, at: Vector2, s: float, color: Color, count: int, heart: Color) -> void:
	c.ellipse(at.x, at.y, s * 1.16, s * 1.1, INK)
	for ring in 2:
		for k in count:
			var way := Vector2.from_angle((k + ring * 0.5) / count * TAU - PI / 2)
			var tip := at + way * s * (1.0 - ring * 0.3)
			var tone := color.darkened(0.16) if ring == 0 else color.lightened(0.16 if way.y < 0.2 else 0.0)
			c.ellipse((at.x + tip.x) / 2, (at.y + tip.y) / 2, s * (0.3 + absf(way.x) * 0.16), s * (0.3 + absf(way.y) * 0.16), tone)
	c.ellipse(at.x, at.y, s * 0.3, s * 0.28, heart.darkened(0.4))
	c.ellipse(at.x - s * 0.05, at.y - s * 0.06, s * 0.2, s * 0.18, heart)


## `i` shifts the colours, so that two beds beside each other differ.
static func flower(c: PEN, i: int, look: int) -> void:
	c.ellipse(1, 3, 20, 10, Color(0.01, 0.04, 0.04, 0.4))
	var r := RAND.new(i % 5 + 2)
	var tint := func(k: int) -> Color: return F.PETALS[(i + k) % 5]
	match look:
		0: # tulips in a box
			c.rect(-17.6, -9, 35.2, 12, INK)
			c.rect(-16.4, -8, 32.8, 11, Color("4a3424"))
			for row in 2:
				for k in 5:
					var at := _stem(c, -12.6 + k * 6.3, -5.0 + row * 6, (k - 2) * 0.5, 14.0 - row * 2 + k % 2 * 2.4)
					var color: Color = tint.call(row * 2)
					c.poly([[at.x - 3.6, at.y - 5.6], [at.x - 1.5, at.y - 3.6], [at.x, at.y - 6.6], [at.x + 1.5, at.y - 3.6], [at.x + 3.6, at.y - 5.6], [at.x + 3.4, at.y + 0.4], [at.x, at.y + 3], [at.x - 3.4, at.y + 0.4]], INK)
					F.grade(c, [[at.x - 2.6, at.y - 4], [at.x, at.y - 2], [at.x + 2.6, at.y - 4], [at.x + 2.5, at.y], [at.x, at.y + 1.9], [at.x - 2.5, at.y]], color.lightened(0.14), color.darkened(0.24))
					F.grade(c, [[at.x - 1.5, at.y - 2.4], [at.x, at.y - 5.2], [at.x + 1.5, at.y - 2.4], [at.x, at.y + 1.4]], color.lightened(0.3), color)
			c.rect(-19, 0.6, 38, 10, INK)
			for k in 2:
				F.board(c, -17.8, 1.8 + k * 3.9, 35.6, 3.6, F.WOOD.lightened(0.06 - k * 0.08), r)
			for x: float in [-16.4, 16.4]:
				c.rect(x - 2.4, -1.6, 4.8, 13, INK)
				F.round_box(c, x - 1.4, -0.6, 2.8, 11, Color("c69c6b"))
		_: # a wild patch in an old stump
			F.round_box(c, -15, -7, 30, 13, Color("6a4c34"))
			c.poly([[-16, -7], [-15, 3], [-20, 7], [-10, 6.4], [-4, 9], [4, 7], [10, 9], [14, 6], [20, 6], [15, 2], [16, -7]], INK)
			var since := c.mark()
			c.poly([[-15, -7], [-14, 3], [-16.6, 5.6], [-10, 5], [-4, 7.6], [4, 5.8], [10, 7.6], [13, 4.8], [16.6, 5], [14, 1.4], [15, -7]], Color.WHITE)
			c.paint(since, Vector2(-15, 0), Vector2(15, 0), Color("8f6c4a"), Color("46321f"))
			for k in 12:
				F.sliver(c, Vector2(-13 + k * 2.3, -4 + k % 3), Vector2(-13 + k * 2.4, 3 + k % 2 * 2), 1, Color("3a291b") if k % 2 else Color("a5805a"))
			c.ellipse(0, -7.4, 16, 6, INK)
			c.ellipse(0, -7.8, 14.8, 5, Color("c69c6b"))
			c.ellipse(0, -7.6, 12.4, 4, Color("3b2a1d"))
			F.moss(c, 0, -7, 11)
			for s: Array in [[-9, -8, -5, 9], [-4, -9, -2, 15], [3, -9, 1, 18], [9, -8, 5, 11], [-6, -5, -4, 6], [1, -5, 0, 9], [7, -5, 4, 6]]:
				_petals(c, _stem(c, s[0], s[1], s[2], s[3]), 3.3 + int(s[3]) % 3 * 0.5, tint.call(int(s[3]) % 4), 5 + int(s[3]) % 3, Color("ffe9a8"))
			F.moss(c, -12, 3.4, 4)
	F.foot(c, 18, 7, look * 2 + 4, 1.2)
