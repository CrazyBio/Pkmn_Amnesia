extends RefCounted
## The detailed models: five designs each of the houses, and the one that the owner kept of the shops, the nursery, the
## loom, the cooking station, the minecart, the chest, the torch, the notice board and the fishing net. Each has its foot at 0, 0. What grows is in greens.gd, roads and the
## mountain are in paths.gd, and the parts they share are in fine.gd.

const PEN := preload("res://game/pen.gd")
const RAND := preload("res://game/rand.gd")
const ART := preload("res://game/item_art.gd")
const F := preload("res://game/fine.gd")
const INK := ART.INK
const SHADE := F.SHADE
const CREAM := Color("e6d8ba")


# --- Houses ---

## Walls of a house: `wide` is half its width. With a `gable` that goes up to there.
static func _front(wide: float, eaves: float, gable := 0.0) -> Array:
	return [[0, wide], [-eaves, wide]] if gable == 0 else [[0, wide], [-eaves, wide], [-gable, 0]]


static func _under_eaves(c: PEN, y: float, half: float) -> void:
	var since := c.mark()
	c.rect(-half, y, half * 2, 7, Color.WHITE)
	c.paint(since, Vector2(0, y), Vector2(0, y + 7), Color(0, 0.02, 0.03, 0.5), Color(0, 0.02, 0.03, 0.0))


## Light from the left over everything since `since`.
static func _sunlit(c: PEN, since: int, half: float) -> void:
	c.light(since, Vector2(-half, -60), Vector2(half, 10), Color(1.1, 1.08, 1.02), Color(0.74, 0.78, 0.84))


## Your house of wood.
static func cottage(c: PEN, look: int) -> void:
	c.ellipse(4, -3, 62, 15, SHADE)
	var since := c.mark()
	match look:
		0: # whole logs under green shakes
			F.chimney(c, -27, -106, -70)
			F.wall(c, _front(46, 45), "log", Color("a47c50"), 4)
			_under_eaves(c, -43, 46)
			F.roof(c, [[-40, 59], [-90, 38]], "shake", Color("64834a"), 6)
			_sunlit(c, since, 56)
			F.door(c, 0, 20, 33, Color("3f6a63"))
			F.window(c, -28, -33, 14, 14, "square", "box")
			F.window(c, 28, -33, 14, 14, "square", "box")
			F.moss(c, 33, -48, 8)
			F.lantern(c, 14.6, -24)
			_firewood(c, 52, 2)
		1: # a mushroom of straw and clay
			F.chimney(c, 23, -101, -60, "stone", F.WARM_STONE)
			F.wall(c, [[0, 41], [-22, 45], [-46, 42]], "plaster", Color("d9c79e"), 6)
			F.stones(c, -41.5, -8, 83, 8, F.STONE, 12)
			_under_eaves(c, -42, 42)
			F.roof(c, [[-36, 60], [-50, 57], [-68, 46], [-84, 29], [-95, 9]], "thatch", Color("b98f45"), 9)
			_sunlit(c, since, 56)
			F.door(c, 0, 19, 32, Color("8a5636"))
			F.window(c, -26, -21, 13, 13, "round")
			F.window(c, 26, -21, 13, 13, "round")
			F.window(c, 0, -62, 10, 10, "round")
			F.ivy(c, [[-41, 0], [-43, -16], [-39, -32], [-32, -37]], 5)
		2: # white walls between dark beams, with a steep gable
			F.chimney(c, -33, -103, -60, "brick", Color("a0604a"))
			F.wall(c, _front(46, 46), "timber", CREAM, 3)
			F.stones(c, -46, -8, 92, 8, F.WARM_STONE, 2)
			_under_eaves(c, -43, 46)
			F.roof(c, [[-40, 59], [-92, 41]], "tile", Color("4a7880"), 8)
			_gable(c, 0, 20, -40, -82, "timber", CREAM, "tile", Color("4a7880"))
			_sunlit(c, since, 56)
			F.door(c, 0, 19, 33, Color("2f5c58"))
			F.window(c, -29, -33, 13, 15, "square", "box", F.WOOD, 1)
			F.window(c, 29, -33, 13, 15, "square", "box", F.WOOD, 1)
			F.window(c, 0, -60, 9, 9, "round")
		3: # a tall gable of boards, overgrown
			F.chimney(c, 30, -96, -50)
			F.wall(c, _front(43, 42, 98), "plank", Color("93704a"), 7)
			F.stones(c, -43, -7, 86, 7, F.STONE, 4)
			F.verge(c, _front(43, 42, 98), "shake", Color("8a4f3a"), 13, 10)
			_sunlit(c, since, 52)
			F.door(c, 0, 20, 33, Color("476f45"))
			F.window(c, -26, -30, 12, 14, "arch", "shutters", Color("5b7f58"))
			F.window(c, 26, -30, 12, 14, "arch", "shutters", Color("5b7f58"))
			F.window(c, 0, -66, 14, 15, "arch", "box", F.WOOD, 3)
			F.ivy(c, [[42, 0], [40, -20], [43, -40], [30, -55], [20, -70]], 8)
			_barrel(c, -50, 3, 0.9)
		_: # a low hall with grass and flowers on its roof
			F.chimney(c, 30, -88, -50)
			F.wall(c, _front(49, 38), "log", Color("8f6f4a"), 9)
			_under_eaves(c, -36, 49)
			F.roof(c, [[-33, 61], [-58, 55], [-76, 40]], "turf", Color("5b9150"), 4)
			_gable(c, -17, 21, -36, -70, "plank", Color("a98252"), "shake", Color("75563a"))
			_sunlit(c, since, 58)
			F.door(c, -17, 19, 32, Color("a0482f"))
			F.window(c, 24, -29, 22, 13, "square", "box", F.WOOD, 4)
			F.lantern(c, 1, -24)
			F.window(c, -17, -52, 9, 9, "round")
	F.foot(c, 52, 1.6, look + 3)


## Your house of stone.
static func stonehouse(c: PEN, look: int) -> void:
	c.ellipse(4, -3, 62, 15, SHADE)
	var since := c.mark()
	match look:
		0: # field stones under blue slate
			F.chimney(c, -27, -106, -70)
			F.wall(c, _front(46, 46), "stone", F.STONE, 4)
			_under_eaves(c, -43, 46)
			F.roof(c, [[-40, 59], [-90, 38]], "slate", Color("4f7786"), 6)
			_sunlit(c, since, 56)
			F.door(c, 0, 20, 33, Color("35524e"))
			F.window(c, -28, -33, 14, 15, "arch", "box", F.WARM_STONE)
			F.window(c, 28, -33, 14, 15, "arch", "box", F.WARM_STONE)
			F.lantern(c, 15, -25)
			F.ivy(c, [[46, 0], [44, -18], [46, -38]], 3)
		1: # round, under a cap of moss
			F.chimney(c, 23, -101, -60)
			F.wall(c, [[0, 41], [-22, 45], [-46, 42]], "stone", F.STONE, 8)
			_under_eaves(c, -42, 42)
			F.roof(c, [[-36, 60], [-50, 57], [-68, 46], [-84, 29], [-95, 9]], "turf", Color("4f8a52"), 9)
			_sunlit(c, since, 56)
			F.door(c, 0, 19, 32, Color("8a4332"))
			F.window(c, -26, -21, 13, 13, "round")
			F.window(c, 26, -21, 13, 13, "round")
			_mushroom(c, -38, -62, 3.4)
			_mushroom(c, -31, -66, 2.5)
			_mushroom(c, 45, 1, 3)
		2: # warm stone and red tiles
			F.chimney(c, -33, -103, -60, "stone", F.WARM_STONE)
			F.wall(c, _front(46, 46), "stone", F.WARM_STONE, 3, 0, 7.4)
			_under_eaves(c, -43, 46)
			F.roof(c, [[-40, 59], [-92, 41]], "tile", Color("b5593d"), 8)
			_gable(c, 0, 20, -40, -82, "stone", F.WARM_STONE, "tile", Color("b5593d"))
			_sunlit(c, since, 56)
			F.door(c, 0, 19, 33, Color("5a3a26"))
			F.window(c, -29, -33, 12, 15, "square", "shutters", Color("4d7d82"))
			F.window(c, 29, -33, 12, 15, "square", "shutters", Color("4d7d82"))
			F.window(c, 0, -60, 9, 9, "round")
		3: # a little keep with a tower
			F.wall(c, [[0, 17], [-84, 16]], "stone", F.STONE, 11, 30)
			F.roof(c, [[-82, 22], [-96, 14], [-118, 1]], "scale", Color("5a6fa0"), 5, 30)
			F.wall(c, _front(34, 44), "stone", F.STONE, 5, -14)
			F.roof(c, [[-40, 41], [-80, 24]], "scale", Color("5a6fa0"), 6, -15)
			_sunlit(c, since, 52)
			F.door(c, -14, 20, 33, Color("7a3b2c"))
			F.window(c, -37, -31, 11, 14, "arch", "box", F.WARM_STONE, 3)
			F.window(c, 31, -32, 11, 15, "arch", "", F.WARM_STONE)
			F.window(c, 31, -66, 10, 13, "arch", "", F.WARM_STONE)
			F.lantern(c, 4, -25)
			c.line([[30, -118], [30, -130]], 1.6, INK)
			F.grade(c, [[30.8, -130], [43, -126.5], [30.8, -122.5]], Color("ffb35c"), Color("d0603f"))
			F.ivy(c, [[46, 0], [44, -24], [46, -46], [42, -62]], 9)
		_: # stone below, timber above
			F.chimney(c, 31, -108, -60)
			F.wall(c, _front(45, 62), "timber", CREAM, 3)
			F.wall(c, _front(46, 32), "stone", F.STONE, 6)
			F.beam(c, Vector2(-48, -33), Vector2(48, -33), 4, F.DARK_WOOD)
			_under_eaves(c, -60, 45)
			F.roof(c, [[-57, 57], [-98, 39]], "shake", Color("80604a"), 8)
			_sunlit(c, since, 56)
			F.door(c, -18, 19, 27, Color("35524e"))
			F.window(c, 22, -25, 20, 13, "square", "box", F.WARM_STONE, 1)
			for x: float in [-26.0, 0.0, 26.0]:
				F.window(c, x, -54, 11, 13, "square", "", F.WOOD)
			F.ivy(c, [[-45, 0], [-43, -20], [-46, -40], [-40, -56]], 4)
	F.foot(c, 52, 1.6, look + 9)


## A smaller gable in front of a roof.
static func _gable(c: PEN, x: float, half: float, low: float, high: float, style: String, color: Color, over: String, tiles: Color) -> void:
	var shape := [[0, half - 4], [low, half - 4], [high, 0]]
	if style != "stone":
		shape[0][0] = low + 2
	F.wall(c, shape, style, color, 5, x)
	F.verge(c, [[low, half - 4], [low, half - 4], [high, 0]], over, tiles, 7, 7, x)


static func _mushroom(c: PEN, x: float, y: float, s: float) -> void:
	F.round_box(c, x - s * 0.4, y - s * 1.5, s * 0.8, s * 1.5, Color("efe3cc"))
	F.ball(c, x, y - s * 1.7, s * 1.15, s * 0.78, Color("d14a31"))
	for d: Array in [[-0.5, -1.9, 0.24], [0.3, -2.1, 0.2], [0.5, -1.6, 0.17]]:
		c.ellipse(x + d[0] * s, y + d[1] * s, d[2] * s, d[2] * s * 0.8, Color("fbf3e0"))


static func _firewood(c: PEN, x: float, y: float) -> void:
	for p: Array in [[-6, 0], [0, 0], [6, 0], [-3, -5], [3, -5], [0, -10]]:
		F.rings(c, x + p[0], y - 3 + p[1], 2.7)


static func _barrel(c: PEN, x: float, y: float, s := 1.0, fruit := Color(0, 0, 0, 0)) -> void:
	c.save()
	c.translate(x, y)
	c.scale(s, s)
	c.ellipse(1, 0, 11, 3.4, SHADE)
	var since := c.mark()
	c.poly([[-7.6, 1], [-9.6, -8], [-7.8, -17], [7.8, -17], [9.6, -8], [7.6, 1]], INK)
	c.poly([[-6.6, 0], [-8.6, -8], [-6.8, -16], [6.8, -16], [8.6, -8], [6.6, 0]], F.WOOD)
	for k in 5:
		c.line([[-4 + k * 2.2, -16], [-5.2 + k * 2.8, -8], [-4 + k * 2.2, 0]], 0.7, F.WOOD.darkened(0.45))
	c.light(since, Vector2(-9, 0), Vector2(9, 0), Color(1.25, 1.22, 1.15), Color(0.6, 0.62, 0.68))
	for y2: float in [-13.0, -3.4]:
		c.line([[-8.3, y2], [0, y2 + 1.2], [8.3, y2]], 2, F.IRON.darkened(0.2))
		c.line([[-7, y2 - 0.1], [-2, y2 + 0.7]], 0.7, F.IRON.lightened(0.4))
	c.ellipse(0, -16.4, 7.8, 2.8, INK)
	c.ellipse(0, -16.8, 6.8, 2.1, Color("3b2a1d"))
	if fruit.a > 0:
		for b: Array in [[-4, -17.6], [0, -17], [4, -17.6], [-2, -19.6], [2.4, -19.8]]:
			F.ball(c, b[0], b[1], 2, 1.9, fruit)
	c.restore()


# --- The farmhouse ---

static func farmhouse(c: PEN, look: int) -> void:
	c.ellipse(4, -4, 62, 15, SHADE)
	var since := c.mark()
	var gambrel := [[0, 45], [-48, 45], [-76, 33], [-97, 0]]
	match look:
		0: # red barn
			F.wall(c, gambrel, "plank", Color("a8412f"), 5)
			F.verge(c, gambrel, "shake", Color("5d6a66"), 9, 9)
			_sunlit(c, since, 54)
			_barn_doors(c, 0, 32, 34, Color("8a3327"), CREAM)
			F.window(c, 0, -74, 13, 14, "arch", "", CREAM.darkened(0.1))
			F.window(c, -32, -32, 11, 12, "square", "box", CREAM.darkened(0.1))
			F.window(c, 32, -32, 11, 12, "square", "box", CREAM.darkened(0.1))
			_weathercock(c, 0, -102)
			_hay(c, 52, 3)
		1: # log barn with a loft full of hay
			F.wall(c, _front(46, 42, 96), "log", Color("a07a50"), 3)
			F.verge(c, _front(46, 42, 96), "thatch", Color("c39a50"), 14, 11)
			_sunlit(c, since, 54)
			_barn_doors(c, 0, 30, 32, Color("6b4d33"), Color("a5805a"))
			_loft(c, 0, -58, 20, 17)
			F.window(c, -32, -29, 11, 12, "square", "shutters", Color("5b7f58"))
			F.window(c, 32, -29, 11, 12, "square", "shutters", Color("5b7f58"))
			_hay(c, -53, 3)
			_barrel(c, 52, 4, 0.85, Color("d14a31"))
		2: # long house under straw
			F.chimney(c, 30, -102, -60, "brick", Color("a0604a"))
			F.wall(c, _front(50, 40), "timber", CREAM, 4)
			F.stones(c, -50, -8, 100, 8, F.WARM_STONE, 6)
			_under_eaves(c, -38, 50)
			F.roof(c, [[-33, 63], [-60, 56], [-82, 44], [-92, 24]], "thatch", Color("bd9347"), 11)
			_sunlit(c, since, 60)
			F.door(c, 0, 20, 32, Color("4f6f43"))
			F.window(c, -31, -30, 15, 13, "square", "box", F.WOOD, 2)
			F.window(c, 31, -30, 15, 13, "square", "box", F.WOOD, 2)
			F.window(c, -18, -62, 9, 9, "round")
			F.window(c, 18, -62, 9, 9, "round")
			_hay(c, 55, 3)
		3: # blue farm with a silo
			F.wall(c, [[0, 15], [-82, 15]], "clap", Color("a9b3a6"), 5, 36)
			F.roof(c, [[-80, 18], [-92, 13], [-100, 2]], "scale", Color("8a5a4a"), 3, 36)
			F.wall(c, _front(38, 40, 90), "clap", Color("5f8a98"), 7, -12)
			F.verge(c, _front(38, 40, 90), "slate", Color("57666c"), 12, 9, -12)
			_sunlit(c, since, 54)
			_barn_doors(c, -12, 28, 32, Color("45707e"), CREAM)
			F.window(c, -12, -66, 12, 13, "arch", "box", CREAM.darkened(0.1), 4)
			F.window(c, -38, -29, 10, 12, "square", "", CREAM.darkened(0.1))
			for k in 6:
				c.line([[39, -12 - k * 11], [47, -12 - k * 11]], 1.4, F.IRON)
			c.line([[39, -4], [39, -76]], 1.3, F.IRON)
			c.line([[47, -4], [47, -76]], 1.3, F.IRON)
			_barrel(c, 20, 5, 0.85, Color("4b93d6"))
		_: # stone farm, grass roof, a wheel against the wall
			F.chimney(c, -30, -96, -60)
			F.wall(c, _front(49, 42), "stone", F.WARM_STONE, 8)
			_under_eaves(c, -39, 49)
			F.roof(c, [[-36, 61], [-62, 54], [-82, 38]], "turf", Color("6a9a50"), 6)
			_gable(c, 16, 24, -38, -78, "plank", Color("a98252"), "shake", Color("75563a"))
			_sunlit(c, since, 58)
			_barn_doors(c, 16, 28, 31, Color("7a5637"), Color("c69c6b"))
			_loft(c, 16, -55, 13, 12)
			F.window(c, -26, -31, 18, 14, "square", "box", F.WOOD, 3)
			_wheel(c, -51, -9, 10)
	F.foot(c, 54, 1.6, look + 6)


static func _barn_doors(c: PEN, x: float, w: float, h: float, color: Color, trim: Color) -> void:
	c.rect(x - w / 2 - 2.6, -h - 2.6, w + 5.2, h + 3, INK)
	F.box(c, x - w / 2 - 1.6, -h - 1.6, w + 3.2, h + 1.6, trim, trim.darkened(0.2))
	c.rect(x - w / 2, -h, w, h, INK)
	for side: float in [-1.0, 1.0]:
		var left := x + (0.5 if side > 0 else -w / 2)
		var wide := w / 2 - 0.5
		F.wall(c, [[0, wide / 2 - 0.4], [-h + 0.4, wide / 2 - 0.4]], "plank", color, 3 + int(side), left + wide / 2)
		var a := Vector2(left + 1.4, -h + 1.6)
		var b := Vector2(left + wide - 1.4, -1.2)
		for l: Array in [[a, Vector2(b.x, a.y)], [Vector2(a.x, b.y), b], [a, Vector2(a.x, b.y)], [Vector2(b.x, a.y), b], [Vector2(a.x, -h / 2), Vector2(b.x, -h / 2)], [Vector2(a.x if side < 0 else b.x, -h / 2), Vector2(b.x if side < 0 else a.x, b.y)]]:
			c.line(l, 2.7, trim.darkened(0.6))
			c.line(l, 1.9, trim)
	c.line([[x - w / 2 - 4, -h - 3], [x + w / 2 + 4, -h - 3]], 2.4, INK)
	c.line([[x - w / 2 - 3.6, -h - 3.2], [x + w / 2 + 3.6, -h - 3.2]], 1.1, F.IRON.lightened(0.2))


static func _loft(c: PEN, x: float, y: float, w: float, h: float) -> void:
	c.rect(x - w / 2 - 1.6, y - h / 2 - 1.6, w + 3.2, h + 3.2, INK)
	c.rect(x - w / 2, y - h / 2, w, h, Color("2a1c12"))
	var r := RAND.new(4)
	for i in int(w * 5):
		var at := Vector2(x + (r.next() - 0.5) * w * 0.9, y + h / 2 - r.next() * h * 0.5)
		F.sliver(c, at, at + Vector2((r.next() - 0.5) * 6, -2 - r.next() * 3), 1.1, [Color("e2b750"), Color("f4d98a"), Color("b98f3a")][i % 3])
	F.beam(c, Vector2(x, y - h / 2 - 2), Vector2(x, y - h / 2 - 9), 2.4, F.DARK_WOOD)
	c.line([[x - w / 2 - 1, y + h / 2 + 1.4], [x + w / 2 + 1, y + h / 2 + 1.4]], 2.4, Color("c69c6b"))


static func _hay(c: PEN, x: float, y: float) -> void:
	c.ellipse(x + 1, y, 11, 3.4, SHADE)
	F.ball(c, x, y - 7, 8, 7.4, Color("d2a747"))
	var r := RAND.new(3)
	for i in 46:
		var a := r.next() * TAU
		var d := sqrt(r.next()) * 7
		var at := Vector2(x + cos(a) * d, y - 7 + sin(a) * d * 0.92)
		F.sliver(c, at, at + Vector2(-sin(a), cos(a)) * 3.6, 0.9, [Color("f4d98a"), Color("a97b2c"), Color("e2b750")][i % 3])
	c.ring(x - 0.6, y - 7, 3.6, 0.8, Color("8a6420"))


static func _weathercock(c: PEN, x: float, y: float) -> void:
	c.line([[x, y], [x, y - 13]], 1.8, INK)
	c.line([[x - 6, y - 5], [x + 6, y - 5]], 1.3, INK)
	F.grade(c, [[x - 8, y - 15], [x - 5, y - 20], [x - 3, y - 15.6], [x + 2, y - 15], [x + 4, y - 20], [x + 6, y - 19], [x + 8, y - 17.6], [x + 5.4, y - 16.6], [x + 3, y - 11.4], [x - 3, y - 11.4]], Color("ffe08a"), Color("c08a2e"))


static func _wheel(c: PEN, x: float, y: float, r: float) -> void:
	c.ring(x, y, r - 0.6, 3.8, INK)
	for k in 4:
		var way := Vector2.from_angle(k * PI / 4 + 0.2) * (r - 1)
		c.line([Vector2(x, y) - way, Vector2(x, y) + way], 2.2, INK)
		c.line([Vector2(x, y) - way, Vector2(x, y) + way], 1.2, F.WOOD.lightened(0.1))
	c.ring(x, y, r - 0.6, 2.2, F.WOOD)
	c.ring(x - 0.3, y - 0.3, r + 0.1, 0.6, F.WOOD.lightened(0.4))
	F.ball(c, x, y, 2, 2, F.IRON)


# --- Shops: whoever sells there stands behind the counter, see kindle_view.gd ---

static func _posts(c: PEN, x: float, high: float, color: Color) -> void:
	for side: float in [-1.0, 1.0]:
		F.beam(c, Vector2(side * x, 1), Vector2(side * x, -high), 4, color)


static func _counter(c: PEN, style: String, color: Color, top: Color, number := 3) -> void:
	F.wall(c, [[1, 32], [-17, 32]], style, color, number)
	var since := c.mark()
	c.rect(-32, -17, 64, 5, Color.WHITE)
	c.paint(since, Vector2(0, -17), Vector2(0, -12), Color(0, 0, 0, 0.5), Color(0, 0, 0, 0))
	c.rect(-36, -23, 72, 7, INK)
	F.board(c, -34.8, -21.8, 69.6, 4.6, top, RAND.new(number))
	c.rect(-34.8, -21.8, 69.6, 0.9, top.lightened(0.4))


static func _jar(c: PEN, x: float, y: float, color: Color, s := 1.0) -> void:
	c.round_rect(Rect2(x - 3.4 * s, y - 9.6 * s, 6.8 * s, 9.9 * s), 2 * s, INK)
	c.round_rect(Rect2(x - 2.5 * s, y - 8.8 * s, 5 * s, 8.3 * s), 1.5 * s, Color("cfe6e4"))
	F.box(c, x - 2.5 * s, y - 6 * s, 5 * s, 5.4 * s, color.lightened(0.2), color.darkened(0.25))
	c.line([[x - 1.4 * s, y - 7.6 * s], [x - 1.4 * s, y - 2 * s]], 0.9 * s, Color(1, 1, 1, 0.75))
	c.rect(x - 2.8 * s, y - 11 * s, 5.6 * s, 2.3 * s, INK)
	c.rect(x - 2.1 * s, y - 10.5 * s, 4.2 * s, 1.4 * s, Color("c98a4b"))


static func _coin(c: PEN, x: float, y: float, r: float) -> void:
	c.ellipse(x, y, r + 1.2, r + 1.2, INK)
	var since := c.mark()
	c.ellipse(x, y, r, r, Color.WHITE)
	c.paint(since, Vector2(x - r, y - r), Vector2(x + r, y + r), Color("ffe995"), Color("b5792a"))
	c.ring(x, y, r * 0.78, r * 0.1, Color("a5742c"))
	c.line([[x - r * 0.62, y], [x + r * 0.62, y]], r * 0.2, Color("a5742c"))
	c.ellipse(x, y, r * 0.32, r * 0.32, Color("a5742c"))
	c.ellipse(x, y, r * 0.17, r * 0.17, Color("fff6d0"))
	c.line([[x - r * 0.5, y - r * 0.56], [x - r * 0.1, y - r * 0.76]], r * 0.12, Color(1, 1, 0.94, 0.9))


static func _coins(c: PEN, x: float, y: float, many: int) -> void:
	for k in many:
		c.ellipse(x + k % 2, y - 1 - k * 2.2, 5.2, 2.4, INK)
		c.ellipse(x + k % 2, y - 1.4 - k * 2.2, 4.4, 1.7, Color("f2cf5c"))
		c.line([[x - 3 + k % 2, y - 1.8 - k * 2.2], [x + k % 2, y - 2.4 - k * 2.2]], 0.6, Color("fff2b8"))


static func _cat_ears(c: PEN, y: float, half: float, color: Color) -> void:
	for side: float in [-1.0, 1.0]:
		c.poly([[side * (half - 17), y + 1], [side * (half - 2), y - 15], [side * (half + 1.6), y + 2]], INK)
		F.grade(c, [[side * (half - 14.6), y + 1], [side * (half - 3), y - 11.6], [side * (half - 0.2), y + 2]], color.lightened(0.2), color.darkened(0.1))
		F.grade(c, [[side * (half - 10), y + 0.6], [side * (half - 3.8), y - 7], [side * (half - 2.6), y + 1]], Color("f2a7b4"), Color("c46f82"))


static func market(c: PEN) -> void:
	c.ellipse(2, 1, 39, 9, SHADE)
	var red := Color("c8372f")
	# the striped awning
	_posts(c, 31, 62, F.WOOD)
	_counter(c, "plank", F.WOOD, Color("c69c6b"))
	F.awning(c, -72, -51, 30, 37, [red, CREAM], 7)
	_cat_ears(c, -72, 28, Color("e9d9ae"))
	_coin(c, 0, -73, 8)
	_jar(c, -27, -22, Color("e0524a"))
	_jar(c, -19, -22, Color("6fc4ee"))
	_coins(c, 25, -22, 4)
	_coin(c, 0, -7, 6.6)
	F.foot(c, 36, 2, 2)


static func _spiral(c: PEN, x: float, y: float, r: float, color: Color) -> void:
	c.move(x, y)
	for i in range(1, 25):
		var a := i * 0.62
		c.to(x + cos(a) * r * i / 24, y + sin(a) * r * i / 24)
	c.stroke(r * 0.24, INK)
	c.stroke(r * 0.13, color)


## Spinda's own spots, over cloth or tiles.
static func _dots(c: PEN, spots: Array, color := Color("d9583f")) -> void:
	for s: Array in spots:
		c.ellipse(s[0], s[1], s[2] + 0.5, s[2] * 0.8 + 0.5, color.darkened(0.35))
		c.ellipse(s[0], s[1], s[2], s[2] * 0.8, color)
		c.ellipse(s[0] - s[2] * 0.25, s[1] - s[2] * 0.25, s[2] * 0.5, s[2] * 0.34, color.lightened(0.18))


static func _books(c: PEN, x: float, y: float) -> void:
	for k in 3:
		var color: Color = [Color("4a7880"), Color("b5593d"), Color("c9973e")][k]
		c.rect(x - 6.4 + k % 2, y - 3.4 - k * 3, 12.6, 3.6, INK)
		c.rect(x - 5.6 + k % 2, y - 2.8 - k * 3, 11, 2.2, color)
		c.rect(x - 5.6 + k % 2, y - 2.8 - k * 3, 11, 0.6, color.lightened(0.35))
		c.rect(x + 3 + k % 2, y - 2.6 - k * 3, 2.2, 1.8, Color("efe3cc"))


static func spinda(c: PEN) -> void:
	c.ellipse(2, 1, 39, 9, SHADE)
	var cloth := Color("f0e0c0")
	var spot := Color("d9583f")
	# dizzy colours on straw
	_posts(c, 30, 56, Color("8a7a55"))
	_counter(c, "log", Color("9a744b"), Color("c69c6b"))
	F.roof(c, [[-48, 42], [-62, 35], [-80, 12]], "thatch", Color("cfae66"), 7)
	c.round_rect(Rect2(-14, -76, 28, 24), 12, INK)
	c.round_rect(Rect2(-12.6, -74.6, 25.2, 21.2), 10.6, cloth)
	_dots(c, [[-7, -68, 3], [6, -70, 2.6], [8, -60, 2.2]])
	_spiral(c, 0, -63.6, 6.4, spot)
	for side: float in [-1.0, 1.0]: # its ears
		F.grade(c, [[side * 9, -74], [side * 13, -84], [side * 16, -70]], cloth, spot)
	for k in 7:
		var x := -25.0 + k * 8.4
		c.line([[x, -46], [x, -41 + k % 2 * 2]], 0.8, INK)
		F.ball(c, x, -38.6 + k % 2 * 2, 2.1, 2.1, [spot, Color("f2cf5c"), Color("5aa9a0")][k % 3])
	_jar(c, -26, -22, Color("f2cf5c"))
	_books(c, 24, -22)
	F.foot(c, 36, 2, 8)


## The Honey Pot: a hive of straw for a roof, honeycombs under it, and a row of pots that fills up. `heap` is how much
## honey is there, 0 to 3.
static func honey(c: PEN, heap: int) -> void:
	c.ellipse(2, 1, 42, 9, SHADE)
	var straw := Color("e0a93c")
	var gold := Color("f2b93c")
	_posts(c, 31, 50, Color("8a6238"))
	_counter(c, "log", Color("a5713e"), Color("d8a868"))
	for cell: Array in [[-20, -7], [-10, -7], [0, -7], [10, -7], [20, -7]]: # combs on the front
		_cell(c, cell[0], cell[1], 5, gold if int(cell[0]) % 20 else Color("d98a2a"))
	for k in 5: # the hive: thick rings of straw, smaller to the top
		var half: float = [42.0, 39.0, 33.0, 24.0, 12.0][k]
		var y := -50.0 - k * 9.4
		c.ellipse(0, y, half + 1.4, 7.6, INK)
		F.ball(c, 0, y, half, 6.4, straw.darkened(0.08 * (k % 2)))
		for i in 9:
			var x := -half * 0.86 + i * half * 0.215
			c.line([[x, y - 3.4], [x + 2.4, y + 3.6]], 0.9, straw.darkened(0.28))
		c.line([[-half * 0.66, y - 3.6], [half * 0.2, y - 4.6]], 1.4, straw.lightened(0.35))
	c.ellipse(0, -95, 4, 3.4, INK)
	c.ellipse(0, -95.4, 3, 2.4, straw)
	c.ellipse(0, -68, 7.4, 6.6, INK) # the way in
	c.ellipse(0, -67.4, 5.6, 5, Color("3a2110"))
	for d: Array in [[-34, 9.0], [-24, 14.0], [-8, 8.0], [12, 12.0], [27, 9.0], [36, 6.0]]: # honey drips off the edge
		c.line([[d[0], -47], [d[0], -47 + d[1]]], 5.6, INK)
		c.ellipse(d[0], -47 + d[1], 3.6, 4, INK)
		c.line([[d[0], -48], [d[0], -47 + d[1]]], 3.8, gold)
		c.ellipse(d[0], -47 + d[1], 2.6, 3, gold)
		c.ellipse(d[0] - 0.8, -48 + d[1], 0.8, 1.1, Color("fff0b8"))
	for side: float in [-1.0, 1.0]:
		F.bloom(c, side * 33, -53, 3.4, Color("f6a8cf") if side < 0 else Color("fff2d8"))
		F.bloom(c, side * 27, -57, 2.6, Color("fff2d8") if side < 0 else Color("f6a8cf"))
	for i in 3: # pots on the counter, full or empty
		_honey_pot(c, [-26.0, -17.0, 26.0][i], -21, i < heap)
	_honey_pot(c, -40, 5, heap > 0, 1.5)
	F.foot(c, 38, 2, 9)


static func _cell(c: PEN, x: float, y: float, s: float, color: Color) -> void:
	for layer: Array in [[1.24, INK], [1.0, color.darkened(0.2)], [0.72, color]]:
		c.convex(range(6).map(func(i: int) -> Vector2: return Vector2(x, y) + Vector2.from_angle(i * PI / 3) * s * layer[0]), layer[1])
	c.ellipse(x - s * 0.2, y - s * 0.24, s * 0.24, s * 0.18, color.lightened(0.5))


static func _honey_pot(c: PEN, x: float, y: float, full: bool, s := 1.0) -> void:
	c.ellipse(x, y - 4 * s, 5 * s + 1.1, 4.4 * s + 1.1, INK)
	F.ball(c, x, y - 4 * s, 5 * s, 4.4 * s, Color("c46f3a"))
	c.ellipse(x, y - 8 * s, 3.9 * s + 1, 1.5 * s + 0.9, INK)
	c.ellipse(x, y - 8 * s, 3.9 * s, 1.5 * s, Color("f2b93c") if full else Color("5a3018"))
	if full:
		c.line([[x - 1.6 * s, y - 7.6 * s], [x - 1.6 * s, y - 4.4 * s]], 2 * s, Color("f2b93c"))
		c.ellipse(x - 1 * s, y - 8.4 * s, 1.4 * s, 0.5 * s, Color("ffe9a8"))


# --- The shrine ---

## Two steps of stone and a round arch with a moon in it. The Memory Stone goes on top. evolve_view.gd shows it close by.
static func shrine(c: PEN) -> void:
	c.ellipse(2, 4, 52, 14, SHADE)
	var r := RAND.new(9)
	var pale := Color("8fa3a6")
	for step: Array in [[48.0, 13.0, 3.0, 7.0, pale.darkened(0.25)], [37.0, 9.6, -5.0, 6.0, pale.darkened(0.08)]]: # [half, deep, y, high, colour]
		c.ellipse(0, step[2] + step[3] * 0.5, step[0] + 1.4, step[1] + 1.4, INK)
		c.rect(-step[0] - 1.4, step[2] - step[3] * 0.5, step[0] * 2 + 2.8, step[3], INK)
		c.ellipse(0, step[2] + step[3] * 0.5, step[0], step[1], step[4].darkened(0.35))
		c.rect(-step[0], step[2] - step[3] * 0.5, step[0] * 2, step[3], step[4].darkened(0.35))
		for i in 11: # joints between the stones
			var a := PI * (i + 0.5) / 11
			var x := cos(a) * float(step[0])
			var y := float(step[2]) + sin(a) * float(step[1])
			c.line([[x, y - step[3] * 0.45], [x, y + step[3] * 0.45]], 0.9, Color(INK, 0.7))
		c.ellipse(0, step[2] - step[3] * 0.5, step[0], step[1], step[4])
		c.ellipse(-2, step[2] - step[3] * 0.5 - 0.6, step[0] * 0.93, step[1] * 0.86, step[4].lightened(0.13))
	var hub := Vector2(0, -50)
	c.ellipse(hub.x, hub.y, 27, 27, Color(0.56, 0.78, 0.9, 0.2)) # moonlight that hangs in the arch
	c.ellipse(hub.x, hub.y, 20, 20, Color(0.7, 0.88, 0.97, 0.2))
	c.ring(hub.x, hub.y, 33, 14.4, INK)
	for i in 18:
		c.save()
		c.translate(hub.x, hub.y)
		c.rotate(i / 18.0 * TAU)
		var tone := pale.darkened(0.16 * r.next()).lightened(0.16 * maxf(-cos(i / 18.0 * TAU - 0.7), 0))
		c.round_rect(Rect2(-5.4, -39.2, 10.8, 12.4), 2.4, tone.darkened(0.3))
		c.round_rect(Rect2(-5.4, -39.2, 10.0, 11.2), 2.2, tone)
		if i % 3 == 0: # signs that were cut long ago
			c.line([[-2, -35.6], [0, -31], [2, -35.6]], 1.1, Color("bfe6ff"))
		c.restore()
	for side: float in [-1.0, 1.0]: # where the arch stands, and a light on each side
		c.round_rect(Rect2(side * 25 - 8, -24, 16, 18), 2.6, INK)
		F.stone(c, side * 25 - 7, -23, 14, 8, pale, r)
		F.stone(c, side * 25 - 7, -15, 14, 8, pale.darkened(0.1), r)
		c.ellipse(side * 41, -9, 5.4, 2.6, INK)
		c.ellipse(side * 41, -9.4, 4.4, 1.8, Color("56625f"))
		c.glow(side * 41, -14, 13, Color("9fd8ff"), 0.6)
		F.sliver(c, Vector2(side * 41, -9), Vector2(side * 41 + 0.6, -20), 5, Color("9fd8ff"))
		F.sliver(c, Vector2(side * 41, -9.6), Vector2(side * 41, -16), 2.4, Color("f2fbff"))
	c.poly([[-9, -87], [-6, -80], [6, -80], [9, -87]], INK) # the bowl for the stone
	c.poly([[-7.4, -86], [-5, -81], [5, -81], [7.4, -86]], pale.lightened(0.1))
	_crystal(c, 0, -91, 6.4)
	F.moss(c, -30, -24, 9)
	F.moss(c, 27, -76, 7)
	F.moss(c, 38, 1, 9)
	F.ivy(c, [[-31, -22], [-37, -42], [-33, -62]], 6, 2.6)
	F.foot(c, 46, 11, 12)


static func _crystal(c: PEN, x: float, y: float, s: float) -> void:
	c.glow(x, y, s * 2.6, Color("9fd8ff"), 0.55)
	c.convex([[x, y - s * 1.3], [x + s, y - s * 0.1], [x, y + s * 1.2], [x - s, y - s * 0.1]], INK)
	c.convex([[x, y - s * 1.05], [x + s * 0.8, y - s * 0.1], [x, y + s * 0.95], [x - s * 0.8, y - s * 0.1]], Color("6fb8ea"))
	c.convex([[x, y - s * 1.05], [x, y + s * 0.95], [x - s * 0.8, y - s * 0.1]], Color("c9ecff"))


# --- Places with room inside: the nursery and the loom ---

static func _inside(c: PEN, style: String, color: Color, floor_of: Color, half := 49.0, high := 61.0, number := 4) -> void:
	c.ellipse(3, 4, half + 11, 15, SHADE)
	F.wall(c, [[-20, half], [-high, half]], style, color, number)
	var since := c.mark()
	c.rect(-half, -high, half * 2, 42, Color.WHITE)
	c.paint(since, Vector2(0, -high), Vector2(0, -20), Color(0, 0.02, 0.03, 0.55), Color(0, 0.02, 0.03, 0.12))
	c.rect(-half - 1.4, -25, half * 2 + 2.8, 32, INK)
	var r := RAND.new(number)
	for row in 5:
		var x := -half - r.next() * 12
		while x < half:
			var wide := 18 + r.next() * 14
			var a := maxf(x, -half)
			var b := minf(x + wide, half)
			if b - a > 1:
				F.board(c, a, -23.6 + row * 5.9, b - a - 0.4, 5.6, floor_of, r)
			x += wide
	since = c.mark()
	c.rect(-half, -23.6, half * 2, 9, Color.WHITE)
	c.paint(since, Vector2(0, -23.6), Vector2(0, -14.6), Color(0, 0.02, 0.03, 0.45), Color(0, 0.02, 0.03, 0))


static func _straw_bed(c: PEN, x: float) -> void:
	c.ellipse(x + 1, 5, 17, 4, SHADE)
	c.ellipse(x, -2.6, 16.4, 8.4, INK)
	c.ellipse(x, -3, 15.4, 7.6, Color("e8b7c6"))
	for k in 12:
		var a := k / 12.0 * TAU
		c.ellipse(x + cos(a) * 14, -3 + sin(a) * 6.6, 2.6, 2, Color("f6d5df") if sin(a) < 0.3 else Color("cf8ca2"))
	c.ellipse(x, -4, 12.4, 5.4, Color("a97b2c"))
	c.ellipse(x, -4.8, 11.4, 4.4, Color("e2b750"))
	var r := RAND.new(int(absf(x)) + 2)
	for k in 46:
		var a := r.next() * TAU
		var d := sqrt(r.next())
		var p := Vector2(x + cos(a) * 11 * d, -4.8 + sin(a) * 4.2 * d)
		F.sliver(c, p, p + Vector2((r.next() - 0.5) * 9, (r.next() - 0.5) * 3), 1, [Color("f8e2a0"), Color("b98a34"), Color("f0cc68")][k % 3])


static func _egg_desk(c: PEN, eggs: Array, wood: Color) -> void:
	c.ellipse(0, -13, 23, 4, SHADE)
	for x: float in [-16.0, 16.0]:
		F.beam(c, Vector2(x, -14), Vector2(x, -29), 3, wood.darkened(0.2))
	c.rect(-22, -34, 44, 8, INK)
	F.board(c, -20.8, -32.8, 41.6, 5.6, wood, RAND.new(6))
	c.rect(-20.8, -32.8, 41.6, 0.8, wood.lightened(0.4))
	for i in 3:
		var x := -12.6 + i * 12.6
		c.ellipse(x, -32.6, 6.2, 2.7, INK)
		c.ellipse(x, -32.6, 5.5, 2.2, Color("8a6420"))
		if i < eggs.size():
			ART.egg(c, x, -32, 0.44, {"mossy_egg": [Color("8fb870"), Color("4f8a4a"), Color("d5e6a8")], "forest_egg": [Color("e6c9a0"), Color("b5703f"), Color("f8e9cc")], "river_egg": [Color("9fd0e6"), Color("4684b0"), Color("e0f4ff")]}[eggs[i]])
		for k in 9:
			F.sliver(c, Vector2(x - 5.4 + k * 1.2, -32 + k % 2 * 0.8), Vector2(x - 2.4 + k * 1.1, -30.6 - k % 3 * 0.6), 0.9, Color("f4d98a") if k % 2 else Color("c99a3c"))


## `eggs` are the kinds that lie on the desk.
static func nursery(c: PEN, eggs: Array) -> void:
	# half an eggshell
	_inside(c, "clap", Color("b98f6a"), Color("c09a6c"))
	F.window(c, -30, -46, 13, 13, "round")
	F.window(c, 30, -46, 13, 13, "round")
	_egg_desk(c, eggs, Color("dfbd8b"))
	_posts(c, 49, 60, Color("cdb892"))
	c.move(-60, -53)
	c.cubic(Vector2(-54, -112), Vector2(54, -112), Vector2(60, -53))
	for k in 12:
		c.to(60 - (k + 0.5) * 10, -57 if k % 2 else -49.6)
	c.to(-60, -53)
	c.fill(INK)
	c.move(-58, -54)
	c.cubic(Vector2(-52, -109), Vector2(52, -109), Vector2(58, -54))
	for k in 12:
		c.to(58 - (k + 0.5) * 9.66, -58.4 if k % 2 else -51.4)
	c.to(-58, -54)
	var since := c.mark()
	c.fill(Color.WHITE)
	c.paint(since, Vector2(-26, -98), Vector2(40, -54), Color("fff8e8"), Color("cdb692"))
	_dots(c, [[-34, -68, 6], [-12, -84, 6.6], [14, -72, 7.4], [36, -70, 4.6], [-14, -64, 3.4], [30, -84, 3.2]], Color("e88aa8"))
	c.move(-40, -78)
	c.quad(-28, -92, -10, -95)
	c.stroke(2.4, Color(1, 1, 1, 0.6))
	_straw_bed(c, -33)
	_straw_bed(c, 33)
	F.foot(c, 56, 7, 4)


## The frame with the cloth on it.
static func _frame(c: PEN, wood: Color, cloth: Color, line: Color) -> void:
	c.ellipse(0, -8, 20, 4, SHADE)
	for side: float in [-1.0, 1.0]:
		F.beam(c, Vector2(side * 15, -8), Vector2(side * 15, -52), 3.4, wood)
	F.beam(c, Vector2(-18, -49), Vector2(18, -49), 4, wood.lightened(0.08))
	for k in 15:
		c.line([[-11.2 + k * 1.6, -47], [-11.2 + k * 1.6, -16]], 0.6, Color("efe9d8"))
	c.rect(-13, -31, 26, 17, INK)
	F.box(c, -12, -30, 24, 15, cloth.lightened(0.14), cloth.darkened(0.16))
	for row in 3:
		for k in 6:
			var x := -12.0 + k * 4
			var y := -27.0 + row * 5
			c.line([[x, y], [x + 2, y - 2], [x + 4, y]], 0.9, line if row != 1 else line.lerp(cloth, 0.4))
	c.line([[-12, -30.6], [12, -30.6]], 1.4, Color("fffaf0"))
	c.line([[-9, -33], [5, -34.4]], 2.4, INK) # the shuttle
	c.line([[-9, -33], [5, -34.4]], 1.3, Color("c9973e"))
	F.beam(c, Vector2(-18, -13), Vector2(18, -13), 4, wood.lightened(0.08))


static func _web(c: PEN, x: float, y: float, way: float, s: float) -> void:
	var tone := Color(0.94, 0.95, 0.92, 0.75)
	for k in 4:
		var out := Vector2(way, 0).rotated(way * k * PI / 6) * s
		c.line([Vector2(x, y), Vector2(x, y) + out], 0.5, tone)
	for ring in 3:
		var line := []
		for k in 4:
			line.append(Vector2(x, y) + Vector2(way, 0).rotated(way * k * PI / 6) * s * (ring + 1) * 0.3)
		c.line(line, 0.5, tone)


## `heap` is how much string lies in the basket, 0 to 3.
static func loom(c: PEN, heap: int) -> void:
	var cloth: Color = Color("d98a4a")
	# an awning of woven cloth
	_inside(c, "plank", Color("93704a"), Color("b08a5c"), 45, 56)
	_frame(c, F.DARK_WOOD, cloth, Color("fff0cc"))
	_posts(c, 46, 62, F.DARK_WOOD)
	F.awning(c, -80, -54, 38, 56, [cloth, Color("efe3cc"), Color("7a9a5a")], 9)
	for k in 4:
		F.yarn(c, -24 + k * 16, -48, 3.4, [Color("e6e0cf"), cloth, Color("7a9a5a"), Color("e6e0cf")][k])
	_web(c, -43, -50, 1, 15)
	_web(c, 43, -50, -1, 12)
	for side: float in [-1.0, 1.0]: # a shelf for the two at the back
		c.rect(side * 30 - 12, -21.6, 24, 5, INK)
		F.board(c, side * 30 - 11, -20.6, 22, 3, F.WOOD, RAND.new(4))
	F.basket(c, 35, 7, 10, 9)
	var at := [[30, -4, 3.6], [37, -4.6, 4], [42, -3.4, 2.8], [33.6, -8.4, 3.4], [39, -9, 3.2], [36, -12.4, 3.4]]
	for i: int in [0, 2, 4, 6][heap]:
		F.yarn(c, at[i][0], at[i][1], at[i][2])
	F.yarn(c, -37, 3, 4.4, cloth)
	F.yarn(c, -29, 5.4, 3, Color("e6e0cf"))
	F.foot(c, 52, 7, 3)


# --- The cooking station ---

static func _fire_hole(c: PEN, x: float, heat: float, brick: Color) -> void:
	var r := RAND.new(4)
	for k in 9:
		var a := PI + k / 8.0 * PI
		var at := Vector2(x + cos(a) * 10.4, -7.6 + sin(a) * 9)
		F.stone(c, at.x - 2.3, at.y - 2, 4.6, 4, brick, r)
	c.move(x - 8.4, 1)
	c.to(x - 8.4, -7)
	c.quad(x, -17.4, x + 8.4, -7)
	c.to(x + 8.4, 1)
	c.fill(Color("1c100b"))
	c.ellipse(x, -0.6, 7.6, 2.8, Color("b5371f"))
	for k in 6:
		c.ellipse(x - 5.6 + k * 2.2, -0.4 - k % 2, 1.5, 1, Color("ffb04e") if k % 2 else Color("5b2a1c"))
	for f: Array in [[-4, 7.4], [0, 11.6], [3.8, 8]]:
		c.poly([[x + f[0] - 2.8, 0], [x + f[0] - 1.6, -f[1] * heat * 0.5], [x + f[0], -f[1] * heat], [x + f[0] + 1.6, -f[1] * heat * 0.5], [x + f[0] + 2.8, 0]], Color("ff8f45"))
		c.poly([[x + f[0] - 1.5, 0], [x + f[0], -f[1] * heat * 0.62], [x + f[0] + 1.5, 0]], Color("ffe09a"))
	c.glow(x, -4, 15 * heat, Color("ff8f45"), 0.3)


static func _kettle(c: PEN, x: float, y: float, color: Color) -> void:
	F.ball(c, x, y, 12.8, 9.8, color)
	c.ellipse(x, y - 7, 13.4, 4.7, INK)
	c.ellipse(x, y - 7.4, 12, 3.6, color.lightened(0.34))
	c.ellipse(x, y - 7, 10.2, 2.7, Color("6b3f24"))
	c.ellipse(x - 1, y - 7.3, 8.4, 1.9, Color("a5683a"))
	for b: Array in [[-5, -7.6, Color("5aa9e6")], [1, -7, Color("d63a35")], [5, -7.8, Color("7fb556")], [-1, -8.3, Color("f0cc68")]]:
		c.ellipse(x + b[0], y + b[1], 1.5, 1, b[2])
	F.beam(c, Vector2(x + 5, y - 7), Vector2(x + 12, y - 20), 1.8, Color("c69c6b"), 0.9)
	for side: float in [-1.0, 1.0]:
		c.ring(x + side * 13, y - 2, 2, 1.3, INK)


static func _hanging(c: PEN, y: float, from: float) -> void:
	for h: Array in [[0, "pan", Color("93a39a")], [9, "pan", Color("c9973e")], [18, "chili", Color("d14a31")], [25, "herb", Color("5f9a48")]]:
		var x: float = from + h[0]
		c.line([[x, y], [x, y + 7]], 1, INK)
		match h[1]:
			"pan":
				F.ball(c, x, y + 11, 3, 3.3, h[2])
			"chili":
				for k in 5:
					F.sliver(c, Vector2(x + k % 2 * 1.6 - 0.8, y + 5 + k * 1.7), Vector2(x + (k % 2 * 2 - 1) * 3.4, y + 8 + k * 1.8), 2, h[2])
			"herb":
				for k in 7:
					ART.leaf(c, x, y + 5 + k, (k % 2 * 2 - 1) * 3.4, 3, [Color("5f9a48"), Color("8bcf6d")][k % 2])


static func _pantry(c: PEN, x: float, wood: Color) -> void:
	c.rect(x - 14.4, -20.6, 28.8, 22, INK)
	F.wall(c, [[0, 13], [-19, 13]], "clap", wood, 4, x)
	c.rect(x - 13, -12.4, 26, 1.4, INK)
	for side: float in [-1.0, 1.0]:
		c.rect(x + side * 10 - 1.6, -19.4, 3.2, 19.4, INK)
		F.round_box(c, x + side * 10 - 1, -19.4, 2, 19.4, F.IRON)
	c.round_rect(Rect2(x - 3.2, -15, 6.4, 7), 1.4, INK)
	c.round_rect(Rect2(x - 2.2, -14, 4.4, 5), 1, Color("e0b455"))
	c.ellipse(x, -11.6, 0.8, 1, INK)


static func _worktop(c: PEN, top: Color, half := 34.0) -> void:
	c.rect(-half - 1, -26, half * 2 + 2, 7.4, INK)
	F.board(c, -half, -25, half * 2, 5.2, top, RAND.new(4))
	c.rect(-half, -25, half * 2, 1, top.lightened(0.4))
	# A board with bread and a knife
	c.round_rect(Rect2(13, -28.4, 17, 4), 1.4, INK)
	c.round_rect(Rect2(13.8, -27.6, 15.4, 2.2), 0.9, Color("dfbd8b"))
	F.ball(c, 19, -30, 4, 2.6, Color("c98a4b"))
	for k in 3:
		c.line([[16.8 + k * 1.9, -31.6], [17.6 + k * 1.9, -29.6]], 0.6, Color("f4d9a2"))
	F.ball(c, 26, -29.4, 1.9, 1.8, Color("d63a35"))


## With a stove of its own, a worktop and a chest built in. `busy` when something is on the fire.
static func station(c: PEN, busy: bool) -> void:
	c.ellipse(2, 1, 38, 10, SHADE)
	var heat := 1.0 if busy else 0.62
	# field stones and a rack
	_posts(c, 30, 58, F.WOOD)
	F.beam(c, Vector2(-34, -56), Vector2(34, -56), 3.8, F.WOOD)
	_hanging(c, -54, 3)
	F.wall(c, [[1, 33], [-21, 33]], "stone", F.STONE, 12)
	_fire_hole(c, -14.5, heat, F.WARM_STONE)
	_pantry(c, 17, Color("9a744b"))
	_worktop(c, Color("c69c6b"))
	_kettle(c, -14, -33, Color("3d4645"))
	F.foot(c, 36, 2, 2, 0.7)


# --- The minecart for the stones ---

## A box of boards with iron corners. `heap` is how full it is, 0 to 3. It stands on a piece of track, its rim at a height of 22.
static func cart(c: PEN, heap: int) -> void:
	c.ellipse(2, 3, 31, 8, SHADE)
	_track(c)
	_wheels(c, 12, 5.8, F.DARK_WOOD)
	_ore_behind(c, heap)
	c.rect(-22, -22, 44, 18.6, INK)
	var since := c.mark()
	for k in 3:
		F.board(c, -21, -21 + k * 5.7, 42, 5.3, Color("a8794a").darkened(k * 0.05), RAND.new(k + 3))
	c.light(since, Vector2(-21, 0), Vector2(21, 0), Color(1.14, 1.1, 1.04), Color(0.74, 0.76, 0.8))
	c.rect(-21, -21, 42, 0.9, Color("dfb988"))
	for x: float in [-18.6, 18.6]:
		c.rect(x - 3.6, -23, 7.2, 20, INK)
		F.round_box(c, x - 2.6, -22, 5.2, 18, F.IRON)
		for y: float in [-19.0, -12.6, -6.4]:
			_rivet(c, x, y)
	c.rect(-16, -14.6, 32, 3.6, INK)
	F.box(c, -16, -13.9, 32, 2.2, F.IRON.lightened(0.28), F.IRON.darkened(0.15))
	for x: float in [-9.0, 0.0, 9.0]:
		_rivet(c, x, -12.8)
	_handle(c, 22, F.WOOD)
	_ore_before(c, heap)
	F.foot(c, 27, 6, 5, 0.6)


static func _track(c: PEN) -> void:
	for k in 5:
		var x := -24.0 + k * 12
		F.beam(c, Vector2(x + 1.5, -3), Vector2(x - 1.5, 7), 3.6, F.DARK_WOOD if (k + 1) % 2 else F.DARK_WOOD.lightened(0.07), 0.9)
	for y: float in [-0.6, 4.6]:
		c.line([[-30, y], [30, y]], 3, INK)
		c.line([[-29.4, y + 0.2], [29.4, y + 0.2]], 1.7, Color("6b7773"))
		c.line([[-29.4, y - 0.4], [29.4, y - 0.4]], 0.7, Color("c4cfc8"))


static func _wheels(c: PEN, out: float, r: float, color: Color) -> void:
	c.rect(-out - 3, -3.4, out * 2 + 6, 3, INK)
	for side: float in [-1.0, 1.0]:
		var x := side * out
		F.ball(c, x, -1.4, r, r, color)
		c.ellipse(x, -1.4, r * 0.72, r * 0.72, Color("1d1916"))
		for k in 3:
			var way := Vector2.from_angle(k * PI / 3 + 0.3) * r * 0.76
			c.line([Vector2(x, -1.4) - way, Vector2(x, -1.4) + way], 1.5, color.lightened(0.1))
		F.ball(c, x, -1.4, r * 0.24, r * 0.24, color.lightened(0.25))


static func _rivet(c: PEN, x: float, y: float) -> void:
	c.ellipse(x, y, 1.1, 1.1, F.IRON.darkened(0.6))
	c.ellipse(x - 0.2, y - 0.25, 0.65, 0.6, F.IRON.lightened(0.55))


static func _handle(c: PEN, x: float, color: Color) -> void:
	F.beam(c, Vector2(x, -19), Vector2(x + 6, -25), 2, color, 0.9)
	F.beam(c, Vector2(x + 5, -28), Vector2(x + 7.4, -22.6), 2.2, color.lightened(0.12), 0.9)


const ORE := [Color("2c3533"), Color("56625e"), Color("76847d"), Color("98a59c"), Color("c2ccc2")]


## The dark inside and the stones that lie at the back. They come before the cart is drawn, the rest after it.
static func _ore_behind(c: PEN, heap: int) -> void:
	c.ellipse(0, -21.6, 22.4, 5.4, INK)
	c.ellipse(0, -21.6, 21, 4.4, Color("15110f"))
	for s: Array in [[], [[-9, -22, 5.4], [1, -23, 6], [10, -22, 5.2]], [[-13, -23, 5.4], [-5, -26, 6.4], [6, -26, 6.2], [13.4, -23, 5.2]], [[-13, -24, 5.8], [-6, -30, 6.2], [5, -31, 6.6], [13, -25, 5.8], [0, -35, 5]]][heap]:
		F.boulder(c, s[0], s[1], s[2], ORE)


static func _ore_before(c: PEN, heap: int) -> void:
	for s: Array in [[], [], [[-8.5, -23.4, 4.2], [0.6, -23.6, 4.6], [9, -23.4, 4]], [[-10, -24, 4.8], [-1, -25, 5.6], [8.4, -24.4, 5], [25, 3.4, 3.4]]][heap]:
		F.boulder(c, s[0], s[1], s[2], ORE)


# --- Chest, torch and notice board ---

static func chest(c: PEN) -> void:
	c.ellipse(2, 0.6, 20, 6, SHADE)
	var wood: Color = Color("a0693c")
	var metal: Color = F.IRON
	var since := c.mark()
	F.wall(c, [[0, 16], [-14, 16]], "clap", wood, 3, 0, 4.6)
	# The lid, half round
	var lid: Array = [[-13, 17], [-19, 16.4], [-24, 12.6], [-27, 6]]
	c.poly(F.around(lid, 1.3), INK)
	F.wall(c, lid, "clap", wood.lightened(0.08), 9)
	c.light(since, Vector2(-16, -24), Vector2(16, 0), Color(1.18, 1.14, 1.06), Color(0.68, 0.7, 0.76))
	c.line([[-16.6, -13], [16.6, -13]], 1.8, INK)
	for side: float in [-1.0, 1.0]: # bands with nails
		var x := side * 10.4
		var top := F.top_at(lid, x)
		c.rect(x - 2.4, top, 4.8, -top, INK)
		F.round_box(c, x - 1.6, top + 0.5, 3.2, -top - 0.8, metal)
		for y: float in [-2.6, -9.6, -16.4]:
			c.ellipse(x, y, 0.9, 0.9, metal.darkened(0.55))
			c.ellipse(x - 0.2, y - 0.2, 0.45, 0.45, metal.lightened(0.5))
		c.poly([[side * 17, 1], [side * 17, -6], [side * 11, 1]], INK)
		c.poly([[side * 16, 0], [side * 16, -4], [side * 12.6, 0]], metal.lightened(0.12))
	c.round_rect(Rect2(-4, -18, 8, 9), 1.8, INK)
	F.box(c, -2.9, -17, 5.8, 7, Color("f4d27a"), Color("b07f2c"))
	c.ellipse(0, -13.2, 0.9, 1.1, INK)
	F.foot(c, 19, 1.6, 2)


## The flame burns at a height of 35 in every design.
static func torch(c: PEN) -> void:
	c.ellipse(2, 0, 8, 3, SHADE)
	# a forked branch
	F.beam(c, Vector2(1, 1), Vector2(-1.4, -13), 3.8, Color("7a5a3c"))
	F.beam(c, Vector2(-1.4, -13), Vector2(0.4, -28), 3.4, Color("7a5a3c"))
	for way: float in [-1.0, 1.0]:
		F.beam(c, Vector2(0.3, -25), Vector2(way * 5.6, -31), 2.2, Color("8a6844"), 0.9)
		F.beam(c, Vector2(way * 5.6, -31), Vector2(way * 6.2, -38), 1.9, Color("8a6844"), 0.9)
	F.ball(c, 0, -33, 4.6, 3.2, Color("5b4933"))
	for k in 4:
		c.line([[-4.4, -34.4 + k * 1.1], [4.4, -33.8 + k * 1.1]], 0.6, Color("c8b88e"))
	ART.leaf(c, -1.6, -13, -7, -4, F.MOSS[2])
	ART.leaf(c, 0, -18, 6, -4, F.MOSS[1])
	F.moss(c, 0, 0.6, 5)
	c.glow(0, -35, 9, Color("ff8f45"), 0.35)
	F.foot(c, 7, 1.4, 2, 1.6)


static func _note(c: PEN, x: float, y: float, turn: float, k: int) -> void:
	c.save()
	c.translate(x, y)
	c.rotate(turn)
	c.rect(-6.6, -1.6, 14, 17.4, Color(0, 0, 0, 0.4))
	c.rect(-6.4, -2, 12.8, 17, INK)
	var paper: Color = [Color("f4ead2"), Color("efdcb4"), Color("e6e9d6")][k % 3]
	F.box(c, -5.5, -1.1, 11, 15.2, paper.lightened(0.1), paper.darkened(0.12))
	c.convex([[5.5, 10.4], [5.5, 14.1], [1.8, 14.1]], paper.darkened(0.32))
	c.ellipse(0, 4.6, 2.6, 2.4, [Color("c8372f"), Color("4b93d6"), Color("5f9a48")][k % 3].lightened(0.1))
	for n in 2:
		c.line([[-3.6, 9 + n * 2.4], [2.6 - n * 2, 9 + n * 2.4]], 0.8, Color("8a7a62"))
	F.ball(c, 0, 0.8, 1.4, 1.4, Color("d63a35"))
	c.restore()


## `papers` is how many notes hang on it.
static func board(c: PEN, papers: int) -> void:
	c.ellipse(3, 0, 33, 7, SHADE)
	# a slab of bark between two young trees
	for side: float in [-1.0, 1.0]:
		F.beam(c, Vector2(side * 25, 2), Vector2(side * 24, -40), 4.6, Color("75563a"))
		F.beam(c, Vector2(side * 24, -40), Vector2(side * 27, -62), 4, Color("75563a"))
		F.beam(c, Vector2(side * 24, -50), Vector2(side * 15, -63), 2.4, Color("75563a"))
	var edge := [[-29, -42], [-22, -52], [-6, -49], [10, -53], [28, -48], [30, -24], [22, -13], [4, -16], [-14, -11], [-29, -18]]
	c.poly(edge.map(func(p: Array) -> Vector2: return Vector2(p[0], p[1]) * 1.03 - Vector2(0, -1)), INK)
	F.grade(c, edge, Color("c0905a"), Color("86603c"))
	for k in 6:
		c.line([[-26, -44 + k * 5], [-8, -42.6 + k * 5], [10, -45 + k * 5], [26, -42 + k * 5]], 0.8, Color("75512f"))
	for side: float in [-1.0, 1.0]:
		F.crown(c, [[side * 26, -68, 10, 7], [side * 16, -66, 7, 5.6]], [Color("1f4c36"), Color("2f6844"), Color("478254"), Color("6fa655")], 4 + int(side), 0.7)
		for k in 3:
			c.line([[side * 21, -46 + k], [side * 29, -42 + k]], 0.9, Color("efe3cc"))
	F.moss(c, 14, -52, 6)
	for i in papers:
		_note(c, -15 + i * 15, -40 + [1, -2, 1][i], [-0.1, 0.05, 0.09][i], i)
	F.foot(c, 30, 2, 2)


# --- Fishing nets ---

static func _ripples(c: PEN, x: float, y: float, w: float) -> void:
	c.ellipse(x, y + 0.4, w, w * 0.4, Color(Color("17464e"), 0.6))
	c.move(x - w * 1.2, y + 1)
	c.quad(x, y + w * 0.7, x + w * 1.2, y + 1, 6)
	c.stroke(0.9, Color(Color("bfe6e4"), 0.8))


## Crossing string that hangs between two edges, sagging by `sag`. `torn` leaves holes in it.
static func _hang(c: PEN, left: float, right: float, top: float, bottom: float, sag: float, torn: bool, color := Color("e9e2cc")) -> void:
	var drop := func(x: float) -> float: return sag * (1 - pow((x - left) / (right - left) * 2 - 1, 2))
	var across := 9
	var down := 5
	var at := func(i: int, k: int) -> Vector2:
		var x := lerpf(left, right, i / float(across))
		return Vector2(x, lerpf(top + drop.call(x) * 0.4, bottom + drop.call(x), k / float(down)))
	c.poly([at.call(0, 0), at.call(3, 0), at.call(6, 0), at.call(9, 0), at.call(9, down), at.call(6, down), at.call(3, down), at.call(0, down)], Color(0.05, 0.16, 0.18, 0.35))
	for i in across:
		for k in down:
			if torn and (i + k * 2) % 7 in [2, 3]:
				continue
			c.line([at.call(i, k), at.call(i + 1, k + 1)], 0.75, color)
			c.line([at.call(i + 1, k), at.call(i, k + 1)], 0.75, color.darkened(0.14))
	var rope := []
	for i in across + 1:
		rope.append(at.call(i, 0))
	c.line(rope, 2.2, INK)
	c.line(rope, 1.2, Color("c8b88e"))


static func _caught(c: PEN, heap: int, x: float, y: float, wide: float) -> void:
	var r := RAND.new(6)
	for i: int in [0, 3, 6, 10][heap]:
		var at := Vector2(x + (r.next() - 0.5) * wide, y - r.next() * (2 + heap * 1.6))
		if i % 4 == 1:
			F.beam(c, at - Vector2(4, 1), at + Vector2(4, -1.6), 1.6, F.WOOD, 0.8)
		else:
			F.ball(c, at.x, at.y, 2.2 + r.next(), 1.8 + r.next() * 0.6, F.STONE)


## `state` is [how full, 0 to 3, whether it is worn out]. It stands in the river.
static func net(c: PEN, state: Array) -> void:
	var heap: int = state[0]
	var torn: bool = state[1]
	# between two poles
	for side: float in [-1.0, 1.0]:
		_ripples(c, side * 16, 2, 4)
		F.beam(c, Vector2(side * 16, 2), Vector2(side * 17, -27), 2.8, F.WOOD)
	_hang(c, -16, 16, -22, -3, 4, torn)
	for k in 5:
		F.ball(c, -12 + k * 6, -20.6 + (1 - pow((k - 2) / 2.0, 2)) * 1.6, 1.9, 1.7, Color("d9482a") if k % 2 == 0 else Color("efe3cc"))
	_caught(c, heap, 0, 0, 22)
	if torn:
		for k in 4:
			c.move(-10 + k * 6, -6)
			c.quad(-8 + k * 6, -1, -11 + k * 7, 5, 5)
			c.stroke(0.8, Color("efe9d8"))


# --- The dojo: a square to train on, without walls (owner, 0.23.0) ---

const SQUARE := Rect2(-62, 2, 124, 60) # the paving. 0, 0 is the middle of its back edge, so that you can walk on it

## `level` is 1 to 4: each upgrade puts more on the square.
static func dojo(c: PEN, level: int) -> void:
	var r := RAND.new(21)
	c.round_rect(Rect2(SQUARE.position + Vector2(-3, 1), SQUARE.size + Vector2(8, 7)), 9, SHADE)
	c.round_rect(SQUARE.grow(2.4), 7, INK)
	c.round_rect(SQUARE.grow(1), 6, Color("4f5b56"))
	for row in 7: # slabs, each row shifted
		var y := SQUARE.position.y + 0.6 + row * 8.5
		var x := SQUARE.position.x + 0.6 - (0.0 if row % 2 else 7.0)
		while x < SQUARE.end.x - 1:
			var wide := 11 + r.next() * 6
			var a := maxf(x, SQUARE.position.x + 0.6)
			var b := minf(x + wide, SQUARE.end.x - 0.6)
			if SQUARE.end.x - b < 4:
				b = SQUARE.end.x - 0.6
				wide += 6
			if b - a > 2:
				F.stone(c, a + 0.3, y, b - a - 0.6, 7.9, Color("8f9a90"), r)
			x += wide
	# the mat in the middle
	c.round_rect(Rect2(-43, 12, 86, 42), 3, INK)
	c.round_rect(Rect2(-41.6, 13.4, 83.2, 39.2), 2.4, Color("7d2f26"))
	c.round_rect(Rect2(-38, 16.4, 76, 33.2), 1.6, Color("c9b27c"))
	for k in 12:
		c.line([[-37 + k * 6.7, 17], [-37 + k * 6.7, 49]], 0.6, Color("a98f5a"))
	for k in 3:
		c.line([[-37.6, 24.6 + k * 8.2], [37.6, 24.6 + k * 8.2]], 0.7, Color("a98f5a"))
	c.ellipse(0, 33, 15, 10.6, Color("7d2f26")) # a Poké Ball woven into it
	c.ellipse(0, 33, 12.8, 8.8, Color("d8c592"))
	c.rect(-13, 32, 26, 2.2, Color("7d2f26"))
	c.ellipse(0, 33, 4.4, 3.2, Color("7d2f26"))
	c.ellipse(0, 33, 2.5, 1.8, Color("efe0b0"))
	for side: float in [-1.0, 1.0]: # low stones on the front corners
		for k in 2:
			F.stone(c, side * (57 - k * 8) - 4, 56 + k, 8, 6, Color("77837d"), r)
	F.moss(c, -58, 60, 7)
	F.moss(c, 55, 8, 6)
	dojo_gate(c, level)
	F.foot(c, 60, 64, 21, 1.3)


## What stands up on its back edge. The shadows take only this.
static func dojo_gate(c: PEN, level: int) -> void:
	var r := RAND.new(4)
	var red := Color("b8432f")
	if level >= 2: # a post to hit, and a heap of stones to lift
		F.beam(c, Vector2(-52, 9), Vector2(-52, -20), 5, F.WOOD)
		F.beam(c, Vector2(-60, -12), Vector2(-44, -12), 3.4, F.DARK_WOOD)
		for y: float in [-16.0, -13.4, -4.0, -1.4]:
			c.line([[-55, y], [-49, y + 0.6]], 1.6, Color("e6d8ba"))
		F.ball(c, 50, 5, 7, 5.6, Color("77837d"))
		F.ball(c, 58, 7, 4.6, 3.8, Color("8f9a90"))
		F.ball(c, 53, -2, 4.6, 3.8, Color("98a59c"))
	for side: float in [-1.0, 1.0]:
		c.ellipse(side * 31, 4, 8, 3.4, INK)
		F.stone(c, side * 31 - 6, -3, 12, 7.4, F.STONE, r)
		F.beam(c, Vector2(side * 31, -2), Vector2(side * 29, -62), 6, red)
	F.beam(c, Vector2(-37, -47), Vector2(37, -47), 4.6, red)
	c.poly([[-49, -69], [-45, -61], [45, -61], [49, -69], [26, -65.4], [-26, -65.4]], INK) # the curved top
	c.poly([[-47, -67.6], [-44, -62.2], [44, -62.2], [47, -67.6], [26, -64.2], [-26, -64.2]], red.lightened(0.1))
	c.poly([[-50, -73.4], [-47, -66.6], [-26, -64], [26, -64], [47, -66.6], [50, -73.4], [26, -69], [-26, -69]], INK)
	c.poly([[-48.4, -71.8], [-46.4, -67.8], [-26, -65.2], [26, -65.2], [46.4, -67.8], [48.4, -71.8], [26, -67.8], [-26, -67.8]], Color("3d4a4c"))
	c.round_rect(Rect2(-8, -60, 16, 13), 1.6, INK) # the sign: a fist
	c.round_rect(Rect2(-6.8, -58.8, 13.6, 10.6), 1, Color("e6d8ba"))
	c.round_rect(Rect2(-3.6, -56.6, 7.6, 6), 2, red)
	for k in 3:
		c.line([[-1.6 + k * 1.9, -56.4], [-1.6 + k * 1.9, -53.6]], 0.6, Color("e6d8ba"))
	c.move(-27, -44) # a thick rope
	c.quad(0, -32, 27, -44)
	c.stroke(4.4, INK)
	c.stroke(2.8, Color("d8c592"))
	for x: float in [-14.0, 0.0, 14.0]:
		var y := -38.0 - absf(x) * 0.13
		c.poly([[x - 2, y], [x + 2, y], [x + 0.4, y + 4], [x + 3, y + 7], [x - 1, y + 12], [x - 2.4, y + 6]], Color("f4f1e6"))
	if level >= 3:
		for side: float in [-1.0, 1.0]:
			F.lantern(c, side * 41, -52)
	if level >= 4:
		for side: float in [-1.0, 1.0]: # long flags
			F.beam(c, Vector2(side * 60, 6), Vector2(side * 60, -66), 2.6, F.DARK_WOOD)
			c.rect(side * 53 - 7, -64, 14, 42, INK)
			F.box(c, side * 53 - 6, -63, 12, 40, Color("3f6fa0"), Color("274a72"))
			c.ellipse(side * 53, -51, 4, 4, Color("f4f1e6"))
			c.ellipse(side * 53, -51, 2, 2, Color("3f6fa0"))
			for k in 2:
				c.rect(side * 53 - 4, -40 + k * 6, 8, 1.8, Color("f4f1e6"))


# --- The lab ---

static func lab(c: PEN) -> void:
	c.ellipse(3, 3, 58, 14, SHADE)
	var pale := Color("b9c6c4")
	var glow := Color("7ff0c8")
	# a dome of glass with a strand of DNA that turns in it
	c.ellipse(0, -52, 33, 30, INK)
	c.ellipse(0, -52, 31.4, 28.4, Color("15403f"))
	c.glow(0, -62, 30, glow, 0.5)
	for k in 13:
		var at := -21.0 + k * 3.5
		var high := 6.4 * sin(k * 0.78)
		c.line([[at, -63 - high], [at, -63 + high]], 1, Color("d5fff0", 0.55))
		c.ellipse(at, -63 - high, 1.9, 1.9, Color("7fd4ff"))
		c.ellipse(at, -63 + high, 1.9, 1.9, Color("ffb0d0"))
	for side: float in [-1.0, 1.0]:
		c.move(0, -80.6)
		c.quad(side * 20, -74, side * 22, -52)
		c.stroke(1.3, Color("9fb2ae"))
	c.move(-25, -61)
	c.quad(-21, -74, -9, -78)
	c.stroke(2, Color(1, 1, 1, 0.6))
	F.wall(c, [[0, 46], [-12, 46]], "stone", F.STONE, 6)
	F.wall(c, [[-12, 44], [-46, 44]], "plank", pale, 8)
	for x: float in [-44.0, -15.0, 15.0, 44.0]: # iron bands with rivets
		c.rect(x - 2.4, -46, 4.8, 46, INK)
		F.round_box(c, x - 1.5, -45.4, 3, 45, F.IRON)
		for y: float in [-42.0, -28.0, -14.0]:
			c.ellipse(x, y, 0.8, 0.8, Color("c8d4d0"))
	c.round_rect(Rect2(-50, -52, 100, 8), 2.4, INK)
	F.box(c, -48.6, -50.6, 97.2, 5.2, Color("7a8b88"), Color("4d5b59"))
	c.rect(-34, -52, 68, 8, INK)
	F.box(c, -33, -51, 66, 6, Color("8fa19d"), Color("56625f"))
	# the mast that catches the lightning
	F.beam(c, Vector2(0, -79), Vector2(0, -96), 2.6, F.IRON)
	for k in 3:
		c.ellipse(0, -84 - k * 4, 5 - k, 1.5, INK)
		c.ellipse(0, -84.4 - k * 4, 4.2 - k, 0.9, Color("c98a4b"))
	c.glow(0, -99, 11, Color("ffe066"), 0.6)
	F.ball(c, 0, -99, 3.6, 3.6, Color("ffe066"))
	# door, windows and what stands outside
	F.door(c, 0, 17, 29, Color("4a6a72"))
	for side: float in [-1.0, 1.0]:
		c.round_rect(Rect2(side * 29.6 - 9, -39, 18, 17), 3, INK)
		F.box(c, side * 29.6 - 7.6, -37.6, 15.2, 14.2, Color("2f8f7d"), Color("14524d"))
		c.glow(side * 29.6, -30, 12, glow, 0.35)
	for f: Array in [[-34, Color("ff8fb0"), 5.0], [-29, Color("7fd4ff"), 7.0], [-24.6, Color("ffe066"), 4.4]]: # bottles in the left one
		c.rect(f[0] - 1, -32, 2, 4, Color("d5fff0"))
		c.poly([[f[0] - 1, -29], [f[0] + 1, -29], [f[0] + 2.4, -23.6], [f[0] - 2.4, -23.6]], f[1])
	c.move(23, -30) # and a line that goes up and down in the right one
	for p: Array in [[26, -30], [28, -35], [30.6, -25], [32.6, -30], [36.4, -30]]:
		c.to(p[0], p[1])
	c.stroke(1.3, Color("d5fff0"))
	c.round_rect(Rect2(40, -24, 15, 26), 6, INK) # a tank
	F.round_box(c, 41.6, -21, 11.8, 20, Color("5f8f9c"))
	c.round_rect(Rect2(44, -18, 6, 13), 2.4, Color("14524d"))
	c.round_rect(Rect2(44.8, -12, 4.4, 6.4), 1.8, glow)
	c.ellipse(46.4, -14.4, 0.8, 0.8, glow)
	c.line([[47.5, -24], [47.5, -30], [44, -30]], 3.4, INK)
	c.line([[47.5, -23], [47.5, -30], [44, -30]], 1.8, Color("c98a4b"))
	F.moss(c, -40, 0, 8)
	F.ivy(c, [[-45, -2], [-47, -20], [-43, -38]], 6, 2.4)
	F.foot(c, 47, 2, 15)
