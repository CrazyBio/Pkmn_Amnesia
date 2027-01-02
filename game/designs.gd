extends RefCounted
## How everything you can build looks. Where there is more than one design the player chooses: LAYOUT.LOOKS says how many
## there are. `tools/design_sheet.gd` makes pictures of them. The detailed ones (owner, 0.18.0) are in models.gd,
## greens.gd and paths.gd; here are the small things that were kept.

const PEN := preload("res://game/pen.gd")
const RAND := preload("res://game/rand.gd")
const KINDLE := preload("res://game/kindle.gd")
const ART := preload("res://game/item_art.gd")
const LAND := preload("res://game/land_art.gd")
const BUILD := preload("res://game/build_art.gd")
const MODELS := preload("res://game/models.gd")
const GREENS := preload("res://game/greens.gd")
const INK := ART.INK
const SHADE := Color(0.01, 0.04, 0.04, 0.45)
const MOSS := [Color("3b6b3f"), Color("4f8a4a"), Color("6fa655")]

static var _done := {}


## The same as thing, but each picture is made only once.
static func stamp(c: PEN, id: String, state: Variant = null, look := 0) -> void:
	var key := str([id, state, look])
	if not _done.has(key):
		var pen := PEN.new()
		thing(pen, id, state, look)
		_done[key] = pen.mesh()
	c.stamp(_done[key])


## One thing with its foot at 0, 0. `look` is which of its designs. `state` is what else can differ: the berries in a
## crate, the heap of stones or string (0 to 3), the papers on the board, [food, how many] in a bowl, whether a bed is
## wet, the number of a flower, [how full, worn out] of a net.
static func thing(c: PEN, id: String, state: Variant = null, look := 0) -> void:
	var same: String = {"tent": "home", "cottage": "home", "stonehouse": "home", "station": "pot"}.get(id, id)
	var big: float = KINDLE.BIG.get(same, 1.0)
	c.save()
	c.scale(big, big)
	_thing(c, id, state, look)
	c.restore()


static func _thing(c: PEN, id: String, state: Variant, look: int) -> void:
	match id:
		"tent":
			LAND.tent(c)
		"cottage":
			MODELS.cottage(c, look)
		"stonehouse":
			MODELS.stonehouse(c, look)
		"house":
			MODELS.farmhouse(c, look)
		"bag":
			[BUILD.bag, _pack][look].call(c)
		"table":
			[LAND.table, _stump, _bench][look].call(c)
		"chest":
			MODELS.chest(c)
		"crate":
			[BUILD.crate, _barrel][look].call(c, state if state != null else [])
		"stones":
			MODELS.cart(c, state if state != null else 0)
		"bowl":
			_bowl(c, state if state != null else ["", 0])
		"birdhouse":
			[BUILD.birdhouse, _hollow_trunk][look].call(c)
		"board":
			MODELS.board(c, state if state != null else 0)
		"pot":
			LAND.pot(c)
		"station":
			MODELS.station(c, state == true)
		"market":
			MODELS.market(c)
		"spinda":
			MODELS.spinda(c)
		"shrine":
			MODELS.shrine(c)
		"honey":
			MODELS.honey(c, state if state != null else 0)
		"nursery":
			MODELS.nursery(c, state if state != null else [])
		"loom":
			MODELS.loom(c, state if state != null else 0)
		"net":
			MODELS.net(c, state if state != null else [0, false])
		"torch":
			MODELS.torch(c)
		"bed":
			GREENS.bed(c, state == true)
		"hole":
			GREENS.hole(c)
		"flower":
			GREENS.flower(c, state if state != null else 0, look)
		"book":
			_book(c)


# --- Small parts ---

static func _moss(c: PEN, x: float, y: float, w: float) -> void:
	c.ellipse(x, y, w, w * 0.34, MOSS[0])
	c.ellipse(x - w * 0.2, y - w * 0.08, w * 0.7, w * 0.22, MOSS[1])
	c.ellipse(x - w * 0.35, y - w * 0.14, w * 0.3, w * 0.1, MOSS[2])


static func _mushroom(c: PEN, x: float, y: float, s: float) -> void:
	c.line([[x, y], [x, y - s * 1.4]], s * 0.8, Color("efe3cc"))
	c.ellipse(x, y - s * 1.6, s * 1.35, s * 0.9, INK)
	c.ellipse(x, y - s * 1.65, s * 1.1, s * 0.7, Color("c8472f"))
	c.ellipse(x - s * 0.4, y - s * 1.85, s * 0.25, s * 0.18, Color("f4f1e6"))



# --- Round the fire ---

## Cut stones round the fire, two high in front.
static func trimming(c: PEN) -> void:
	c.ellipse(0, 5, 41, 24, SHADE)
	c.ellipse(0, 4, 37, 21.5, Color("2a302d"))
	c.ellipse(0, 3, 24, 13, Color("241b17"))
	for k in 20:
		var a := -PI / 2 + (1 if k % 2 else -1) * (k / 2 + 0.5) / 10.0 * PI # from the back to the front
		var out := Vector2(cos(a), sin(a))
		var side := Vector2(-sin(a), cos(a) * 0.6) * 4.7
		var near := Vector2(out.x * 26, out.y * 14.6) + Vector2(0, 1.5)
		var far := Vector2(out.x * 36, out.y * 21) + Vector2(0, 1.5)
		var up := Vector2(0, -5)
		var tone: Color = [Color("8b9890"), Color("77837d"), Color("9aa69c"), Color("828f87")][k * 7 % 4]
		if out.y > -0.3: # the side you see
			c.poly([far - side * 1.16 + up, far + side * 1.16 + up, far + side * 1.16 + Vector2(0, 3), far - side * 1.16 + Vector2(0, 3)], INK)
			c.poly([far - side + up, far + side + up, far + side + Vector2(0, 2), far - side + Vector2(0, 2)], tone.darkened(0.34))
		c.poly([near - side * 0.84 + up, far - side * 1.16 + up, far + side * 1.16 + up, near + side * 0.84 + up], INK)
		c.poly([near.lerp(far, 0.08) - side * 0.68 + up, near.lerp(far, 0.93) - side * 0.96 + up, near.lerp(far, 0.93) + side * 0.96 + up, near.lerp(far, 0.08) + side * 0.68 + up], tone)
		c.line([near.lerp(far, 0.8) - side * 0.7 + up, near.lerp(far, 0.8) + side * 0.7 + up], 1, tone.lightened(0.25))


# --- Where things go ---

static func _pack(c: PEN) -> void: # a rucksack with a blanket on top
	c.ellipse(3, 2, 20, 7, SHADE)
	c.round_rect(Rect2(-15, -28, 30, 31), 9, INK)
	c.round_rect(Rect2(-13.8, -27, 27.6, 29), 8, Color("4f6f43"))
	c.round_rect(Rect2(-13.8, -13, 27.6, 15), 6, Color("3e5836"))
	c.round_rect(Rect2(-19, -12, 7, 13), 3, INK)
	c.round_rect(Rect2(-18, -11, 5, 11), 2.4, Color("5f8450"))
	c.round_rect(Rect2(12, -12, 7, 13), 3, INK)
	c.round_rect(Rect2(13, -11, 5, 11), 2.4, Color("5f8450"))
	c.round_rect(Rect2(-9, -11, 18, 11), 3, INK)
	c.round_rect(Rect2(-8, -10, 16, 9), 2.4, Color("6d9459"))
	c.move(-14.6, -26)
	c.quad(0, -33, 14.6, -26)
	c.to(12, -15)
	c.quad(0, -10, -12, -15)
	c.fill(Color("5f8450"))
	for x: float in [-6.0, 6.0]:
		c.line([[x, -27], [x, -9]], 2.2, Color("8a6038"))
		c.ellipse(x, -12, 1.8, 1.8, Color("e0b455"))
	c.line([[-16, -31], [16, -31]], 11, INK)
	c.line([[-16, -31], [16, -31]], 8.8, Color("b04a37"))
	c.line([[-15, -33], [15, -33]], 1.6, Color("d4735a"))
	for x: float in [-9.0, 9.0]:
		c.line([[x, -35], [x, -27]], 2, Color("6b4d33"))


static func _stump(c: PEN) -> void:
	c.ellipse(2, 1, 26, 8, SHADE)
	c.poly([[-20, -18], [-19, -6], [-27, 3], [-14, 1], [-8, 5], [2, 2], [12, 5], [16, 1], [27, 2], [19, -6], [20, -18]], INK)
	c.poly([[-18.6, -18], [-17.6, -6], [-23, 1.4], [-14, -0.6], [-8, 3], [2, 0.4], [11.6, 3], [15.4, -0.6], [23, 0.8], [17.6, -6], [18.6, -18]], Color("5f452d"))
	for x: float in [-13.0, -5.0, 4.0, 12.0]:
		c.line([[x, -12], [x * 1.1, -1]], 1.2, Color("3f2d1f"))
	c.ellipse(0, -19, 20.4, 8.4, INK)
	c.ellipse(0, -19.4, 19, 7.2, Color("c69c6b"))
	for k in 3:
		c.ellipse(-1, -19.4, 15.0 - k * 4.6, 5.6 - k * 1.7, [Color("a87e52"), Color("c69c6b"), Color("a87e52")][k])
	c.line([[3, -22], [13, -35]], 3.6, INK) # an axe
	c.line([[3, -22], [13, -35]], 2.2, Color("8a6a48"))
	c.poly([[-2, -25], [4, -28], [8, -21], [2, -17.4]], INK)
	c.poly([[-0.4, -24], [3.8, -26.2], [6.6, -21.4], [2.2, -18.8]], Color("a9b5ad"))
	_moss(c, -14, -3, 5)
	_mushroom(c, 21, 0, 2.8)


static func _bench(c: PEN) -> void:
	c.ellipse(2, 1, 27, 7, SHADE)
	for x: float in [-17.0, 17.0]: # trestles
		c.line([[x - 5, 3], [x, -18], [x + 5, 3]], 4.6, INK)
		c.line([[x - 5, 3], [x, -18], [x + 5, 3]], 3, Color("7a5c3e"))
	c.line([[-16, -6], [16, -6]], 3.4, INK)
	c.line([[-16, -6], [16, -6]], 2, Color("7a5c3e"))
	c.poly([[-26, -14], [26, -14], [23, -28], [-23, -28]], INK)
	c.poly([[-24, -16], [24, -16], [21.6, -26.6], [-21.6, -26.6]], Color("d0ab77"))
	c.poly([[-8, -27], [10, -27], [12, -15.6], [14, -4], [-9, -4], [-9, -15.6]], INK) # a green cloth
	c.poly([[-7, -26.4], [9, -26.4], [11, -15.6], [12.4, -5.4], [-7.6, -5.4], [-8, -15.6]], Color("4d7d82"))
	c.line([[-7.6, -7.6], [12, -7.6]], 1.4, Color("efe3cc"))
	c.rect(-21.5, -33, 9, 11, INK) # a vice and a jar of brushes
	c.rect(-20.4, -32, 6.8, 9, Color("87938a"))
	c.line([[-17, -27], [-10, -27]], 2, Color("55625e"))
	c.round_rect(Rect2(14, -31, 7, 9), 2, INK)
	c.round_rect(Rect2(15, -30, 5, 7), 1.4, Color("b9634a"))
	c.line([[16.4, -30], [15, -38]], 1.5, Color("8a6a48"))
	c.line([[18.4, -30], [20.6, -37]], 1.5, Color("e0b455"))
	c.ellipse(1, -20, 4, 2.4, Color("efe3cc"))


static func _berries_on(c: PEN, berries: Array, y: float, half: float) -> void:
	var n := 0
	for id: String in berries:
		for k in 3:
			ART.berry(c, id, -half + n * half * 2 / 8.0, y - n % 2 * 2.6, 3)
			n += 1


static func _barrel(c: PEN, berries: Array) -> void:
	c.ellipse(2, 1, 17, 5.4, SHADE)
	c.move(-12.4, 1.6)
	c.quad(-19, -12, -13.6, -25)
	c.to(13.6, -25)
	c.quad(19, -12, 12.4, 1.6)
	c.fill(INK)
	c.move(-11.4, 0.4)
	c.quad(-17.4, -12, -12.4, -24)
	c.to(12.4, -24)
	c.quad(17.4, -12, 11.4, 0.4)
	c.fill(Color("a5805a"))
	for k in 5:
		c.line([[-8 + k * 4, -24], [-9.6 + k * 4.8, -12], [-8 + k * 4, 0]], 0.9, Color("6f5236"))
	for y: float in [-18.6, -5.4]:
		c.line([[-14.4, y], [0, y + 1.6], [14.4, y]], 2.6, Color("55625e"))
	c.ellipse(0, -25, 14, 4.6, INK)
	c.ellipse(0, -25.4, 12.4, 3.5, Color("3b2a1d"))
	_berries_on(c, berries, -25, 9)


static func _bowl(c: PEN, state: Array) -> void:
	c.ellipse(2, 3, 16, 5, SHADE)
	ART.bowl(c, 0, -5, 0.82, state[0], state[1], state.size() > 2 and state[2])


# --- For everyone ---

static func _hollow_trunk(c: PEN) -> void:
	c.ellipse(3, 1, 18, 6, SHADE)
	c.poly([[-12, -74], [-11, -14], [-19, 3], [-7, 0], [1, 4], [9, 0], [19, 2], [11, -14], [13, -66], [7, -78], [2, -70], [-5, -82]], INK)
	c.poly([[-10.6, -73], [-9.6, -13], [-15, 1], [-7, -1.4], [1, 2], [8.6, -1.6], [15, 0.6], [9.6, -13], [11.6, -66], [7, -75], [2, -67.6], [-5, -79]], Color("6b4d33"))
	c.poly([[4, -68], [7, -75], [11.6, -66], [9.6, -13], [12, -2], [5, -3]], Color("50381f"))
	for k in 6:
		c.line([[-7 + k % 3 * 5, -8 - k * 9], [-7.6 + k % 3 * 5, -15 - k * 9]], 1.1, Color("3f2d1f"))
	for hole: Array in [[-1, -58, 6], [1, -36, 5.4]]:
		c.ellipse(hole[0], hole[1], hole[2] + 1.6, hole[2] + 1.8, Color("a5805a"))
		c.ellipse(hole[0], hole[1], hole[2], hole[2], Color("1d130d"))
		c.line([[hole[0] - 1, hole[1] + hole[2] + 3], [hole[0] - 13, hole[1] + hole[2] + 1]], 3, INK)
		c.line([[hole[0] - 1, hole[1] + hole[2] + 3], [hole[0] - 13, hole[1] + hole[2] + 1]], 1.7, Color("8a6a48"))
	c.line([[9, -50], [22, -62]], 4, INK)
	c.line([[9, -50], [22, -62]], 2.6, Color("6b4d33"))
	for l: Array in [[22, -62, 7, -7], [20, -60, 9, 1], [17, -57, -2, -9]]:
		ART.leaf(c, l[0], l[1], l[2], l[3], Color("6fa655"))
	_moss(c, -6, -12, 4)
	_mushroom(c, 11, -22, 2.8)


static func _book(c: PEN) -> void:
	c.ellipse(1, 2, 15, 6, SHADE)
	ART.open_book(c)


# --- Roads and channels: these follow a line ---

## Points at equal distances along a line: [[place, direction], ...].
static func along(line: PackedVector2Array, step: float) -> Array:
	var out := []
	var far := 0.0
	var next := 0.0
	for i in line.size() - 1:
		var way := line[i].direction_to(line[i + 1])
		var long := line[i].distance_to(line[i + 1])
		while next < far + long:
			out.append([line[i] + way * (next - far), way])
			next += step
		far += long
	return out


## Whether two roads meet end to end, more or less straight on. Then the cover of one runs on into the other.
static func goes_on(a: PackedVector2Array, b: PackedVector2Array) -> bool:
	for one: Array in [[a[0], a[mini(3, a.size() - 1)]], [a[-1], a[maxi(a.size() - 4, 0)]]]:
		for two: Array in [[b[0], b[mini(3, b.size() - 1)]], [b[-1], b[maxi(b.size() - 4, 0)]]]:
			if one[0].distance_to(two[0]) < 4 and (one[1] - one[0]).normalized().dot((two[1] - two[0]).normalized()) < -0.75:
				return true
	return false


## Every channel at once, so that the water of one runs into the next: a trough of planks.
static func channel(c: PEN, lines: Array) -> void:
	for layer: Array in [[24.0, INK], [21.6, Color("a5805a")], [16.2, Color("245a70")], [13.0, Color("2f6f86")], [6.0, Color("3d86a0")], [1.8, Color("86c6d6")]]:
		for line: PackedVector2Array in lines:
			c.line(Array(line), layer[0], layer[1])
	for line: PackedVector2Array in lines:
		for at: Array in along(line, 19.0):
			for side: float in [-1.0, 1.0]:
				var p: Vector2 = at[0] + at[1].orthogonal() * side * 9.4
				c.line([p - at[1].orthogonal() * 1.5, p + at[1].orthogonal() * 1.5], 2.6, Color("5f452d"))
		for at: Array in along(line, 31.0): # ripples
			for side: float in [-1.0, 1.0]:
				var p: Vector2 = at[0] + at[1].orthogonal() * side * 4.6 + at[1] * (6 + side * 7)
				c.line([p, p + at[1] * 9], 1.1, Color("6fb3c6"))


## One piece of a fence of twigs, from a to b, with its foot at 0, 0 between them (owner, 0.22.0: three models). `last`
## also gets the post at its end.
static func fence(c: PEN, a: Vector2, b: Vector2, look: int, seed_of: int, last := false) -> void:
	var r := RAND.new(seed_of * 13 + 5)
	var bark := [Color("8a6a48"), Color("7a5c3e"), Color("9a7852"), Color("6b4f35")]
	var twig := func(from: Vector2, to: Vector2, wide: float, tone: int) -> void:
		c.line([from, to], wide + 1.8, INK)
		c.line([from, to], wide, bark[tone % 4])
		c.line([from + Vector2(-wide * 0.2, -wide * 0.2), to + Vector2(-wide * 0.2, -wide * 0.2)], wide * 0.3, Color("c2a07a", 0.7))
	var flat := absf(b.x - a.x) / maxf(a.distance_to(b), 0.1) # 1 seen from the front, 0 from the side
	c.ellipse((a.x + b.x) / 2 + 2, (a.y + b.y) / 2 + 1, absf(b.x - a.x) / 2 + 5, absf(b.y - a.y) / 2 + 3, SHADE)
	if b.y < a.y: # what is further off goes first
		var swap := a
		a = b
		b = swap
	match look:
		0: # woven: stakes with twigs bent round them
			for k in 4:
				var p := a.lerp(b, (k + 0.5) / 4)
				twig.call(p + Vector2(0, 2), p + Vector2((r.next() - 0.5) * 2, -23 - r.next() * 4), 2.6, k)
			for row in 6:
				var y := -2.5 - row * 3.3
				var bow := 1.3 if row % 2 else -1.3
				c.line([a + Vector2(0, y), a.lerp(b, 0.25) + Vector2(0, y + bow), a.lerp(b, 0.5) + Vector2(0, y), a.lerp(b, 0.75) + Vector2(0, y - bow), b + Vector2(0, y)], 3.6, INK)
				c.line([a + Vector2(0, y), a.lerp(b, 0.25) + Vector2(0, y + bow), a.lerp(b, 0.5) + Vector2(0, y), a.lerp(b, 0.75) + Vector2(0, y - bow), b + Vector2(0, y)], 2.4, bark[(row + seed_of) % 4])
		1: # posts with crossed branches and a rail, tied with string
			twig.call(a + Vector2(0, -3), b + Vector2(0, -18), 2.4, 1)
			twig.call(a + Vector2(0, -18), b + Vector2(0, -3), 2.4, 2)
			twig.call(a + Vector2(0, -21), b + Vector2(0, -21), 2.8, 0)
			for end: Vector2 in [a, b] if last else [a]:
				twig.call(end + Vector2(0, 2), end + Vector2((r.next() - 0.5) * 2, -28), 3.8, 3)
				c.line([end + Vector2(-2.6, -21), end + Vector2(2.6, -21)], 2.6, Color("e4dec9"))
			var middle := a.lerp(b, 0.5)
			c.ellipse(middle.x, middle.y - 10.5, 2.2, 1.9, Color("e4dec9"))
		_: # sharpened sticks, close together
			var many := 5 if flat > 0.5 else 4
			for k in many:
				var p := a.lerp(b, (k + 0.5) / many)
				var high := 24 + r.next() * 5
				var lean := (r.next() - 0.5) * 1.6
				c.poly([p + Vector2(-2.7, 2), p + Vector2(-2.7 + lean, -high + 5), p + Vector2(lean, -high - 1), p + Vector2(2.7 + lean, -high + 5), p + Vector2(2.7, 2)], INK)
				c.poly([p + Vector2(-1.8, 1.2), p + Vector2(-1.8 + lean, -high + 5), p + Vector2(1.8 + lean, -high + 5), p + Vector2(1.8, 1.2)], bark[(k + seed_of) % 4])
				c.poly([p + Vector2(-1.8 + lean, -high + 5), p + Vector2(lean, -high + 0.6), p + Vector2(1.8 + lean, -high + 5)], Color("d9bd92"))
			for y: float in [-7.0, -17.0]:
				twig.call(a + Vector2(0, y), b + Vector2(0, y + (r.next() - 0.5) * 2), 1.8, 2)
