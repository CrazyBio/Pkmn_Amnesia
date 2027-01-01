extends RefCounted
## How everything you can build looks. The owner chose these on 2027-01-01 out of three for each. Where more than one
## was kept, the player chooses: LAYOUT.LOOKS says how many there are. `tools/design_sheet.gd` makes pictures of them.

const PEN := preload("res://game/pen.gd")
const RAND := preload("res://game/rand.gd")
const KINDLE := preload("res://game/kindle.gd")
const ART := preload("res://game/item_art.gd")
const LAND := preload("res://game/land_art.gd")
const BUILD := preload("res://game/build_art.gd")
const INK := ART.INK
const SHADE := Color(0.01, 0.04, 0.04, 0.45)
const PETALS := [Color("f2d25c"), Color("e88aa8"), Color("f4f1e6"), Color("9aa8f0"), Color("ee8a54")]
const MOSS := [Color("3b6b3f"), Color("4f8a4a"), Color("6fa655")]


## One thing with its foot at 0, 0. `look` is which of its designs. `state` is what else can differ: the berries in a
## crate, the heap of stones (0 to 3), the papers on the board, [food, how many] in a bowl, whether a bed is wet, the
## number of a flower.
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
			LAND.home(c, 1)
		"cottage":
			[LAND.home.bind(2), _round_house.bind(false), _timber_house.bind(false)][look].call(c)
		"stonehouse":
			[LAND.home.bind(3), _round_house.bind(true), _timber_house.bind(true)][look].call(c)
		"house":
			[BUILD.farmhouse, _barn, _long_house][look].call(c)
		"bag":
			[BUILD.bag, _pack][look].call(c)
		"table":
			[LAND.table, _stump, _bench][look].call(c)
		"chest":
			LAND.chest(c)
		"crate":
			[BUILD.crate, _barrel][look].call(c, state if state != null else [])
		"stones":
			_cart(c, state if state != null else 0)
		"bowl":
			_bowl(c, state if state != null else ["", 0])
		"birdhouse":
			[BUILD.birdhouse, _hollow_trunk][look].call(c)
		"board":
			_bark_board(c, state if state != null else 0)
		"pot":
			LAND.pot(c)
		"station":
			_station(c, state == true)
		"market":
			_market(c)
		"nursery":
			_nursery(c, state if state != null else [])
		"torch":
			_branch_torch(c)
		"bed":
			[_bed, _box_bed, _ringed_bed][look].call(c, state == true)
		"hole":
			_mound(c)
		"flower":
			[_round_bed, _tulip_box, _woven_bed][look].call(c, state if state != null else 0)
		"book":
			_book(c)


# --- Small parts ---

static func _paper(c: PEN, x: float, y: float, turn: float) -> void:
	c.save()
	c.translate(x, y)
	c.rotate(turn)
	c.rect(-6.2, -1.6, 12.4, 17, INK)
	c.rect(-5.2, -0.6, 10.4, 15, Color("efe3cc"))
	for k in 3:
		c.line([[-3.4, 4.6 + k * 3.4], [3.4 - k % 2 * 2, 4.6 + k * 3.4]], 1, Color("8a7a62"))
	c.ellipse(0, 1, 1.8, 1.8, Color("c8372f"))
	c.restore()


static func _window(c: PEN, x: float, y: float, r: float) -> void:
	c.ellipse(x, y, r + 1.6, r + 1.6, INK)
	c.ellipse(x, y, r, r, Color("ffcf7a"))
	c.ellipse(x, y + r * 0.3, r * 0.8, r * 0.6, Color("ffb95c"))
	c.line([[x, y - r], [x, y + r]], 1.3, Color("4a3524"))
	c.line([[x - r, y], [x + r, y]], 1.3, Color("4a3524"))


static func _pane(c: PEN, x: float, y: float, w: float, h: float) -> void:
	c.rect(x - w / 2 - 1.5, y - 1.5, w + 3, h + 3, INK)
	c.rect(x - w / 2, y, w, h, Color("ffcf7a"))
	c.rect(x - w / 2, y + h / 2, w, h / 2, Color("ffb95c"))
	c.line([[x, y], [x, y + h]], 1.3, Color("4a3524"))
	c.line([[x - w / 2, y + h / 2], [x + w / 2, y + h / 2]], 1.3, Color("4a3524"))


static func _arch_door(c: PEN, x: float, w: float, h: float, color: Color) -> void:
	for edge: Array in [[1.6, INK], [0.0, color]]:
		c.move(x - w / 2 - edge[0], 1)
		c.to(x - w / 2 - edge[0], -h * 0.62)
		c.quad(x - w / 2 - edge[0], -h - edge[0], x, -h - edge[0])
		c.quad(x + w / 2 + edge[0], -h - edge[0], x + w / 2 + edge[0], -h * 0.62)
		c.to(x + w / 2 + edge[0], 1)
		c.fill(edge[1])
	for k in 2:
		c.line([[x - w / 6 + k * w / 3, -h * 0.9], [x - w / 6 + k * w / 3, 0]], 0.9, color.darkened(0.35))
	c.ellipse(x + w * 0.3, -h * 0.42, 1.4, 1.4, Color("e0b455"))


## A roof of straw: strokes from the ridge down, over an outline that is given.
static func _thatch(c: PEN, outline: Array, tones: Array, number: int) -> void:
	var middle := Vector2.ZERO
	for p: Array in outline:
		middle += Vector2(p[0], p[1]) / outline.size()
	c.poly(outline.map(func(p: Array) -> Vector2: return middle + (Vector2(p[0], p[1]) - middle) * 1.035), INK)
	c.poly(outline, tones[1])
	var shape := PackedVector2Array(outline.map(func(p: Array) -> Vector2: return Vector2(p[0], p[1])))
	var box := Rect2(shape[0], Vector2.ZERO)
	for p in shape:
		box = box.expand(p)
	var r := RAND.new(number)
	for i in 260:
		var from := box.position + Vector2(r.next(), r.next()) * box.size
		var to := from + Vector2((from.x - middle.x) * 0.1, 6 + r.next() * 4)
		if Geometry2D.is_point_in_polygon(from, shape) and Geometry2D.is_point_in_polygon(to, shape):
			c.line([from, to], 1.1, tones[0] if i % 3 == 0 else tones[2] if i % 3 == 1 else tones[1].lightened(0.06))


static func _stones_in(c: PEN, left: float, top: float, w: float, h: float, rows: int, number: int, warm := false) -> void:
	var r := RAND.new(number)
	c.rect(left, top, w, h, Color("4c5753") if not warm else Color("6b5f4e"))
	var tones := [Color("7b8882"), Color("8b9890"), Color("6b7872"), Color("939d92")] if not warm else [Color("a79a84"), Color("b8aa91"), Color("968a75"), Color("c2b59c")]
	var high := h / rows
	for row in rows:
		var x := left - r.next() * 6
		while x < left + w:
			var wide := 8 + r.next() * 7
			var a := maxf(x, left)
			var b := minf(x + wide, left + w)
			if b - a > 2.6:
				c.round_rect(Rect2(a + 0.5, top + row * high + 0.5, b - a - 1, high - 1), 1.7, tones[int(r.next() * 4)])
			x += wide


static func _moss(c: PEN, x: float, y: float, w: float) -> void:
	c.ellipse(x, y, w, w * 0.34, MOSS[0])
	c.ellipse(x - w * 0.2, y - w * 0.08, w * 0.7, w * 0.22, MOSS[1])
	c.ellipse(x - w * 0.35, y - w * 0.14, w * 0.3, w * 0.1, MOSS[2])


static func _mushroom(c: PEN, x: float, y: float, s: float) -> void:
	c.line([[x, y], [x, y - s * 1.4]], s * 0.8, Color("efe3cc"))
	c.ellipse(x, y - s * 1.6, s * 1.35, s * 0.9, INK)
	c.ellipse(x, y - s * 1.65, s * 1.1, s * 0.7, Color("c8472f"))
	c.ellipse(x - s * 0.4, y - s * 1.85, s * 0.25, s * 0.18, Color("f4f1e6"))


# --- Your house ---

## Round, with a roof like the cap of a mushroom.
static func _round_house(c: PEN, stone: bool) -> void:
	c.ellipse(4, -3, 58, 14, SHADE)
	c.rect(17, -98, 13, 34, INK)
	_stones_in(c, 18.4, -96.6, 10.2, 31, 6, 3)
	for edge: Array in [[1.6, INK], [0.0, Color("cbb78f") if not stone else Color("4c5753")]]:
		c.move(-41 - edge[0], -44)
		c.quad(-47 - edge[0], -14, -40 - edge[0], 1 + edge[0] * 0.5)
		c.quad(0, 7 + edge[0], 40 + edge[0], 1 + edge[0] * 0.5)
		c.quad(47 + edge[0], -14, 41 + edge[0], -44)
		c.fill(edge[1])
	var r := RAND.new(6)
	if stone:
		for row in 6:
			var half: float = 42.0 + [0, 1.6, 2.4, 2.4, 1.4, -1][row]
			var x := -half
			while x < half - 3:
				var wide := minf(8 + r.next() * 8, half - x)
				c.round_rect(Rect2(x + 0.6, -44 + row * 7.5, wide - 1.2, 6.6), 2.6, [Color("7b8882"), Color("8b9890"), Color("6b7872"), Color("93a08f")][int(r.next() * 4)])
				x += wide
	else: # clay with a foot of field stones
		for i in 30:
			c.line([[-38 + r.next() * 72, -40 + r.next() * 30], [-34 + r.next() * 72, -38 + r.next() * 30]], 0.9, Color(Color("a08c66"), 0.35))
		for i in 11:
			c.ellipse(-39 + i * 7.8, 0.6 + 2.4 * cos((i - 5) * 0.3), 5, 4, INK)
			c.ellipse(-39 + i * 7.8, 0 + 2.4 * cos((i - 5) * 0.3), 4, 3, Color("87928a") if i % 2 else Color("6f7b74"))
	_arch_door(c, 0, 20, 35, Color("6b4d33") if not stone else Color("7a3b2c"))
	_window(c, -27, -23, 6.4)
	_window(c, 27, -23, 6.4)
	for edge: Array in [[2.0, INK], [0.0, Color("b28a45") if not stone else Color("4a6b45")]]:
		c.move(-58 - edge[0], -38 + edge[0])
		c.cubic(Vector2(-52, -84 - edge[0] * 1.5), Vector2(-18, -96 - edge[0] * 1.5), Vector2(0, -97 - edge[0] * 1.2))
		c.cubic(Vector2(18, -96 - edge[0] * 1.5), Vector2(52, -84 - edge[0] * 1.5), Vector2(58 + edge[0], -38 + edge[0]))
		c.quad(0, -28 + edge[0], -58 - edge[0], -38 + edge[0])
		c.fill(edge[1])
	for i in 240: # straw, or moss
		var k := r.next()
		var side := r.next() * 2 - 1
		var at := Vector2(side * 52 * sqrt(1 - pow(1 - k, 2.4)), -91 + k * 50)
		if stone:
			c.ellipse(at.x, at.y, 2.6 + r.next() * 2.4, 1.3 + r.next(), MOSS[int(r.next() * 3)])
		else:
			c.line([at, at + Vector2(at.x * 0.07, 6)], 1.2, [Color("8f6a2e"), Color("cda75c"), Color("dcbd78")][int(r.next() * 3)])
	if stone:
		_mushroom(c, -34, -66, 3.4)
		_mushroom(c, -27, -70, 2.4)


## White walls between dark beams, and a steep roof with a gable.
static func _timber_house(c: PEN, stone: bool) -> void:
	c.ellipse(4, -3, 60, 14, SHADE)
	c.rect(-36, -104, 14, 40, INK)
	_stones_in(c, -34.6, -102.6, 11.2, 37, 6, 5, true)
	c.rect(-47, -47, 94, 48, INK)
	c.rect(-45.6, -45.6, 91.2, 45.6, Color("e2d3b2"))
	var beam := Color("4a3324")
	if stone:
		_stones_in(c, -45.6, -45.6, 91.2, 45.6, 6, 9, true)
		for x: float in [-45.6, 38.6]:
			for k in 5:
				c.round_rect(Rect2(x - (0.0 if k % 2 or x < 0 else 2.5), -45 + k * 9, 7 + (0.0 if k % 2 else 2.5), 8.2), 1, Color("d8ccb2"))
	else:
		_stones_in(c, -45.6, -9, 91.2, 9, 1, 4, true)
		for x: float in [-45.0, -15.0, 15.0, 45.0]:
			c.line([[x, -45], [x, -9]], 3.6, beam)
		c.line([[-45, -44.6], [45, -44.6]], 3.6, beam)
		c.line([[-45, -10], [45, -10]], 3.6, beam)
		c.line([[-43, -12], [-35, -43]], 2.6, beam)
		c.line([[43, -12], [35, -43]], 2.6, beam)
	_arch_door(c, 0, 20, 34, Color("35524e") if not stone else Color("5a3a26"))
	_pane(c, -28, -35, 15, 16)
	_pane(c, 28, -35, 15, 16)
	for x: float in [-28.0, 28.0]: # boxes of flowers
		c.rect(x - 9.5, -17.4, 19, 5, INK)
		c.rect(x - 8.5, -16.6, 17, 3.4, Color("7a5a3c"))
		for k in 5:
			c.ellipse(x - 7 + k * 3.5, -18.4 - k % 2, 2, 2, PETALS[(k + int(stone)) % 4])
	var tones := [Color("3f6a70"), Color("4d7d82"), Color("2b4a50")] if not stone else [Color("a6523a"), Color("b9634a"), Color("74332a")]
	c.poly([[-58, -40], [-40, -92], [40, -92], [58, -40]], INK)
	for row in 6:
		var y := -90 + row * 8.2
		var half := 39.5 + row * 2.9
		c.poly([[-half, y], [half, y], [half + 2.9, y + 8.4], [-half - 2.9, y + 8.4]], tones[row % 2])
		var x := -half + (3.5 if row % 2 else 0.0)
		while x < half:
			c.line([[x, y + 3], [x + 3.5, y + 8], [x + 7, y + 3]], 1, tones[2])
			x += 7
	c.poly([[-21, -40], [0, -84], [21, -40]], INK) # the gable over the door
	c.poly([[-16, -42], [0, -75], [16, -42]], Color("e2d3b2") if not stone else Color("b8aa91"))
	c.line([[0, -72], [0, -44]], 2.4, beam)
	c.line([[-9, -55], [9, -55]], 2.4, beam)
	_window(c, 0, -53, 4.6)
	for side: float in [-1.0, 1.0]:
		c.line([[side * 20, -40], [0, -81]], 4, tones[1])
	c.line([[-39, -91], [-3, -91]], 3, tones[1].lightened(0.2))
	c.line([[3, -91], [39, -91]], 3, tones[1].lightened(0.2))


# --- The farm ---

static func _barn(c: PEN) -> void:
	c.ellipse(4, -4, 60, 14, SHADE)
	c.poly([[-46, 1], [-46, -50], [-33, -78], [0, -96], [33, -78], [46, -50], [46, 1]], INK)
	c.poly([[-44.6, 0], [-44.6, -50], [-32, -77], [0, -94], [32, -77], [44.6, -50], [44.6, 0]], Color("9c3f31"))
	for k in 12:
		var x := -40.0 + k * 7.3
		var top := -50 - (44.6 - absf(x)) * 2.1 if absf(x) > 32 else -77 - (32 - absf(x)) * 0.53
		c.line([[x, 0], [x, top + 3]], 0.9, Color("742c25"))
	for side: float in [-1.0, 1.0]: # white along the edges
		c.line([[side * 43.4, 0], [side * 43.4, -49]], 2.6, Color("efe3cc"))
	c.rect(-17, -36, 34, 37, INK)
	c.rect(-15.6, -34.6, 31.2, 35, Color("7a2f27"))
	for side: float in [-1.0, 1.0]:
		c.line([[side * 14.6, -33.4], [side * 1, -33.4], [side * 1, 0], [side * 14.6, 0], [side * 14.6, -33.4]], 2, Color("efe3cc"))
		c.line([[side * 14, -33], [side * 1.6, -1]], 2, Color("efe3cc"))
	_window(c, 0, -64, 7)
	_pane(c, -31, -32, 11, 12)
	_pane(c, 31, -32, 11, 12)
	c.line([[-53, -46], [-37, -81], [0, -101], [37, -81], [53, -46]], 9.4, INK)
	c.line([[-53, -46], [-37, -81], [0, -101], [37, -81], [53, -46]], 6.8, Color("55625e"))
	c.line([[-52, -48], [-36.6, -82.4], [0, -102.4], [36.6, -82.4], [52, -48]], 2, Color("87938a"))
	c.line([[0, -102], [0, -116]], 2, INK) # a weathercock
	c.poly([[-7, -117], [0, -113], [6, -119], [5, -112], [-4, -110]], Color("e0b455"))


static func _long_house(c: PEN) -> void:
	c.ellipse(4, -4, 62, 14, SHADE)
	c.rect(-50, -38, 100, 39, INK)
	c.rect(-48.6, -36.6, 97.2, 36.6, Color("dccba5"))
	_stones_in(c, -48.6, -8, 97.2, 8, 1, 6, true)
	for x: float in [-47.0, -18.0, 18.0, 47.0]:
		c.line([[x, -36], [x, 0]], 3.4, Color("5f452d"))
	_arch_door(c, 0, 19, 32, Color("4f6f43"))
	_pane(c, -32, -29, 14, 13)
	_pane(c, 32, -29, 14, 13)
	_thatch(c, [[-62, -32], [-48, -84], [-20, -92], [20, -92], [48, -84], [62, -32], [30, -35], [-30, -35]], [Color("8f6a2e"), Color("b99046"), Color("d9b969")], 11)
	c.line([[-47, -84], [-20, -91.4], [20, -91.4], [47, -84]], 5.4, INK)
	c.line([[-47, -84], [-20, -91.4], [20, -91.4], [47, -84]], 3.4, Color("8f6a2e"))
	for k in 7:
		c.line([[-36 + k * 12, -92], [-30 + k * 12, -86]], 1.3, Color("dcbd78"))
	for e: Array in [[-40, 2, 17, -3], [-37, 2, 19, 2], [-43, 3, 15, -5]]: # a sheaf by the wall
		ART.ear(c, e[0], e[1], e[2] + 6, e[3])


static func _bed(c: PEN, wet: bool) -> void:
	c.round_rect(Rect2(-19, -14, 38, 28), 5, Color("2b2119"))
	c.round_rect(Rect2(-17.5, -12.8, 35, 25), 4, Color("4a3524") if wet else Color("70543a"))
	_furrows(c, wet, 14)


static func _furrows(c: PEN, wet: bool, half: float) -> void:
	for k in 4:
		var y := -9 + k * 6
		var w := half * (1.0 if half < 14.5 else 0.82 if k in [0, 3] else 1.0)
		c.line([[-w, y + 1.6], [w, y + 1.6]], 1.6, Color("33241a") if wet else Color("54402c"))
		c.line([[-w, y], [w, y]], 1.8, Color("5d4430") if wet else Color("886a4a"))


static func _box_bed(c: PEN, wet: bool) -> void: # thin logs round it
	c.round_rect(Rect2(-18, -13, 36, 26), 3, Color("4a3524") if wet else Color("70543a"))
	_furrows(c, wet, 13)
	for side: Array in [[[-20, -14], [20, -14]], [[-20, -14], [-20, 14]], [[20, -14], [20, 14]], [[-20, 14], [20, 14]]]:
		c.line(side, 6, INK)
		c.line(side, 4.2, Color("7a5c3e"))
		c.line([Vector2(side[0][0], side[0][1]) - Vector2(0.6, 1), Vector2(side[1][0], side[1][1]) - Vector2(0.6, 1)], 1.1, Color("a5805a"))
	for x: float in [-20.0, 20.0]:
		for y: float in [-14.0, 14.0]:
			c.ellipse(x, y, 3.6, 3.4, INK)
			c.ellipse(x, y, 2.6, 2.4, Color("c69c6b"))
	_moss(c, -11, 13.4, 5)
	_moss(c, 20, -3, 2.8)


static func _ringed_bed(c: PEN, wet: bool) -> void: # a low edge of cut stone
	c.round_rect(Rect2(-22, -17, 44, 34), 8, INK)
	for i in 22:
		var k := i / 22.0 * 4
		var side := int(k)
		var along := lerpf(-1, 1, k - side)
		var at: Vector2 = [Vector2(along * 19.5, -14.6), Vector2(19.5, along * 14.6), Vector2(-along * 19.5, 14.6), Vector2(-19.5, -along * 14.6)][side]
		c.round_rect(Rect2(at.x - 3.4, at.y - 2.3, 6.8, 4.6), 1.5, [Color("b8aa91"), Color("a79a84"), Color("c2b59c")][i % 3])
	c.round_rect(Rect2(-16.6, -12, 33.2, 24), 3, Color("3f2d20") if wet else Color("6a4f37"))
	_furrows(c, wet, 13)


static func _mound(c: PEN) -> void:
	c.ellipse(1, 2, 19, 9, SHADE)
	c.ellipse(0, 0, 17, 9, Color("3a2a1d"))
	c.ellipse(0, -1.6, 15.4, 7.6, Color("6a4c34"))
	c.ellipse(0, -2.6, 9, 4, Color("3a2a1d"))
	var r := RAND.new(4)
	for i in 26:
		var p := Vector2.from_angle(r.next() * TAU) * (0.62 + r.next() * 0.34) * Vector2(17, 8.4)
		ART.leaf(c, p.x, p.y - 0.8, (r.next() - 0.5) * 7, 1 - r.next() * 4, [Color("7c5b34"), Color("4f8a4a"), Color("a5683a")][i % 3])


## One flower of five petals on its stalk, with its root at x, y.
static func _bloom(c: PEN, x: float, y: float, lean: float, high: float, color: Color, size := 1.0) -> void:
	var tip := Vector2(x + lean, y - high)
	c.line([[x, y], [x + lean * 0.3, y - high * 0.5], tip], 1.4, Color("4f8f4a"))
	ART.leaf(c, x + lean * 0.2, y - high * 0.35, 5 if lean >= 0 else -5, -2, Color("5da862"))
	c.ellipse(tip.x, tip.y, 4.9 * size, 4.7 * size, INK)
	for k in 5:
		var at := tip + Vector2.from_angle(k / 5.0 * TAU - 0.3) * 2.5 * size
		c.ellipse(at.x, at.y, 2 * size, 2 * size, color)
	c.ellipse(tip.x, tip.y, 1.5 * size, 1.4 * size, Color("8a5a2c") if color != PETALS[4] else Color("ffe9a8"))


## A round flower bed between field stones.
static func _round_bed(c: PEN, i: int) -> void:
	c.ellipse(1, 2, 19, 10, Color(0.01, 0.04, 0.04, 0.4))
	c.ellipse(0, 0, 16, 8, Color("3a2a1d"))
	c.ellipse(0, -0.8, 14.6, 7, Color("5a402b"))
	for k in 14:
		var a := k / 14.0 * TAU
		if sin(a) < 0.2:
			_pebble(c, a, k)
	var spots := [[-9, -3, -3, 12], [0, -4.6, 0, 18], [9, -3, 3, 13], [-4, 0, -2, 10], [5, 0.4, 2, 11], [-10, 2, -4, 7], [0.6, 3, 1, 7], [10.6, 2, 3, 7]]
	for k in spots.size():
		_bloom(c, spots[k][0], spots[k][1], spots[k][2], spots[k][3], PETALS[(i + k % 3) % PETALS.size()])
	for k in 14:
		var a := k / 14.0 * TAU
		if sin(a) >= 0.2:
			_pebble(c, a, k)


static func _pebble(c: PEN, a: float, k: int) -> void:
	var at := Vector2(cos(a) * 16, sin(a) * 8)
	c.ellipse(at.x, at.y, 4, 3.2, INK)
	c.ellipse(at.x, at.y - 0.3, 3.2, 2.4, Color("7b8882") if k % 2 else Color("939d92"))
	c.ellipse(at.x - 0.8, at.y - 1, 1.5, 0.9, Color("b9c3b9"))


## Two rows of tulips in a wooden box.
static func _tulip_box(c: PEN, i: int) -> void:
	c.ellipse(1, 7, 20, 5, Color(0.01, 0.04, 0.04, 0.4))
	c.rect(-17.4, -9, 34.8, 12, INK)
	c.rect(-16, -7.8, 32, 11, Color("5a402b"))
	for row in 2:
		for k in 5:
			var x := -12.4 + k * 6.2 + row * 0.6
			var y := -5.0 + row * 6
			var high := 15.0 - row * 2 + k % 2 * 2
			var color: Color = PETALS[(i + row * 2) % PETALS.size()]
			c.line([[x, y], [x, y - high]], 1.5, Color("4f8f4a"))
			ART.leaf(c, x, y - 1, 3.4, -6, Color("5da862"))
			ART.leaf(c, x, y - 1, -3, -5, Color("3f7f48"))
			for edge: Array in [[1.1, INK], [0.0, color]]:
				c.poly([[x - 2.6 - edge[0], y - high - 4 - edge[0]], [x - 1.2, y - high - 2.4 - edge[0]], [x, y - high - 5 - edge[0]], [x + 1.2, y - high - 2.4 - edge[0]], [x + 2.6 + edge[0], y - high - 4 - edge[0]], [x + 2.4 + edge[0], y - high + 0.6], [x, y - high + 2 + edge[0]], [x - 2.4 - edge[0], y - high + 0.6]], edge[1])
			c.line([[x - 1, y - high - 1.6], [x - 1, y - high + 0.4]], 0.9, color.lightened(0.35))
	c.rect(-18.6, 1, 37.2, 9, INK)
	for k in 2:
		c.rect(-17.4, 2.2 + k * 3.5, 34.8, 3, Color("a5805a") if k == 0 else Color("8a6a48"))
	for x: float in [-16.0, 16.0]:
		c.rect(x - 2, -1, 4, 12, INK)
		c.rect(x - 1, 0, 2, 10, Color("c69c6b"))


## Tall flowers behind a low fence of woven twigs.
static func _woven_bed(c: PEN, i: int) -> void:
	c.ellipse(1, 3, 19, 9, Color(0.01, 0.04, 0.04, 0.4))
	c.ellipse(0, 0, 16, 8, Color("4a3524"))
	for k in 9: # spikes of lavender at the back
		var x := -12.0 + k * 3
		var high := 15.0 + (k * 7 % 5) * 1.6
		c.line([[x, -2], [x * 1.12, -high]], 1.1, Color("5f8450"))
		for n in 4:
			c.ellipse(x * 1.12 + (n % 2 - 0.5) * 1.2, -high + n * 2.2, 1.7, 1.4, Color("9a86d8") if n % 2 else Color("7c68c0"))
	for s: Array in [[-7, 1, -2, 14], [7, 1, 2, 15], [0, 2, 0, 19]]:
		_bloom(c, s[0], s[1], s[2], s[3], PETALS[(i + 2) % PETALS.size()], 1.35)
	for row in 3:
		var y := 1.6 + row * 2.4
		c.move(-17, y - 4)
		c.quad(0, y + 6.4, 17, y - 4)
		c.stroke(3, INK)
		c.stroke(1.7, [Color("a5805a"), Color("7a5c3e"), Color("c69c6b")][row])
	for k in 7:
		var x := -15.0 + k * 5
		var y := 5.4 - x * x * 0.022
		c.line([[x, y + 2.4], [x, y - 6.4]], 2.8, INK)
		c.line([[x, y + 2], [x, y - 6]], 1.6, Color("8a6a48"))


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


## The circle round the fire in stone: ring after ring of setts, and a kerb.
static func paving(c: PEN) -> void:
	var r := RAND.new(21)
	var size := KINDLE.SOIL
	c.ellipse(0, 2, size.x + 1, size.y + 1, Color("2f3a29"))
	c.ellipse(0, 0, size.x - 1, size.y - 1, Color("4b4438"))
	var rings := 11
	for ring in rings:
		var outer := 1.0 - ring * 0.066
		var inner := outer - (0.06 if ring else 0.05)
		var many := roundi((size.x + size.y) * outer * PI / (15.0 if ring else 20.0))
		for k in many:
			var from := (k + 0.05 + ring * 0.5) / many * TAU
			var to := (k + 0.95 + ring * 0.5) / many * TAU
			var corners := [Vector2.from_angle(from) * outer, Vector2.from_angle((from + to) / 2) * outer * 1.002, Vector2.from_angle(to) * outer, Vector2.from_angle(to) * inner, Vector2.from_angle(from) * inner].map(func(p: Vector2) -> Vector2: return p * size)
			var tone: Color = [Color("b3a58c"), Color("a5977f"), Color("bfb199"), Color("9c9180")][int(r.next() * 4)] if ring and ring != 5 else [Color("8b9890"), Color("99a59c")][k % 2]
			c.poly(corners, tone)
			c.line([corners[0].lerp(corners[4], 0.25), corners[2].lerp(corners[3], 0.25)], 0.9, tone.lightened(0.16))
	for k in 16: # a little grass between them
		var at := Vector2.from_angle(r.next() * TAU) * (0.5 + r.next() * 0.46) * size
		ART.leaf(c, at.x, at.y, (r.next() - 0.5) * 4, -2.6, MOSS[k % 3])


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


## The pot with a stove of stone under it, a worktop and a chest built in. `busy` when something is on the fire.
static func _station(c: PEN, busy: bool) -> void:
	c.ellipse(2, 1, 35, 9, SHADE)
	for x: float in [-29.0, 29.0]: # a rack at the back
		c.line([[x, 0], [x, -58]], 4.8, INK)
		c.line([[x, 0], [x, -58]], 3.2, Color("7a5c3e"))
	c.line([[-32, -55], [32, -55]], 5, INK)
	c.line([[-32, -55], [32, -55]], 3.4, Color("a5805a"))
	for hangs: Array in [[10, Color("93a39a")], [17, Color("c9973e")]]:
		c.line([[hangs[0], -54], [hangs[0], -44]], 1.5, INK)
		c.ellipse(hangs[0], -41, 3.6, 4, INK)
		c.ellipse(hangs[0], -41, 2.5, 2.9, hangs[1])
	for k in 3:
		c.ellipse(24 + k % 2 * 2, -50 + k * 3.6, 2, 2, Color("c8472f"))
	c.rect(-32, -22, 64, 24, INK)
	_stones_in(c, -30.8, -20, 33, 20.6, 4, 12)
	# The fire
	for edge: Array in [[1.5, INK], [0.0, Color("2b1a14")]]:
		c.move(-23 - edge[0], 1)
		c.to(-23 - edge[0], -8)
		c.quad(-14.5, -20 - edge[0] * 2, -6 + edge[0], -8)
		c.to(-6 + edge[0], 1)
		c.fill(edge[1])
	var heat := 1.0 if busy else 0.62
	c.ellipse(-14.5, -1, 7, 2.6, Color("d9482a"))
	for f: Array in [[-18, 7.0], [-14.4, 11.0], [-11, 7.6]]:
		c.poly([[f[0] - 2.6, 0], [f[0], -f[1] * heat], [f[0] + 2.6, 0]], Color("ff8f45"))
		c.poly([[f[0] - 1.4, 0], [f[0], -f[1] * heat * 0.6], [f[0] + 1.4, 0]], Color("ffdf8f"))
	# The chest
	c.rect(3.4, -19.6, 27.4, 20.6, Color("8a6a48"))
	for k in 3:
		c.line([[4, -6 + k * 4.4 - 2], [30.4, -6 + k * 4.4 - 2]], 0.9, Color("5f452d"))
	c.rect(3.4, -19.6, 27.4, 8, Color("a5805a"))
	c.line([[3.4, -11.4], [30.8, -11.4]], 1.6, INK)
	for x: float in [7.0, 27.0]:
		c.rect(x - 1.5, -19.6, 3, 20.6, Color("55625e"))
	c.rect(14.4, -13.6, 5.4, 6, INK)
	c.rect(15.4, -12.6, 3.4, 4, Color("e0b455"))
	# The worktop
	c.rect(-34, -25.4, 68, 6.4, INK)
	c.rect(-32.8, -24.4, 65.6, 4.2, Color("c69c6b"))
	c.line([[-31, -23.6], [31, -23.6]], 1, Color("dfbd8b"))
	c.ellipse(20, -26, 7, 2.6, INK)
	c.ellipse(20, -26.6, 6, 2, Color("efe3cc"))
	c.ellipse(18.6, -28, 2.4, 2.2, Color("c8472f"))
	c.ellipse(22, -27.8, 2.2, 2, Color("7fb556"))
	# The pot
	c.ellipse(-14, -33, 14, 11, INK)
	c.ellipse(-14, -33, 12.6, 9.6, Color("3d4645"))
	c.ellipse(-18, -34, 5, 5, Color("566260"))
	c.ellipse(-14, -40, 13.2, 4.6, INK)
	c.ellipse(-14, -40.4, 11.8, 3.5, Color("6a7674"))
	c.ellipse(-14, -40, 10, 2.6, Color("7a4a2a"))
	c.ellipse(-17, -40.4, 2.4, 1.1, Color("d08a4a"))
	c.line([[-9, -40], [-2, -53]], 3, INK)
	c.line([[-9, -40], [-2, -53]], 1.7, Color("c69c6b"))


## Meowth's stall: a counter under a striped awning. Meowth itself stands behind it, see kindle_view.gd.
static func _market(c: PEN) -> void:
	c.ellipse(2, 1, 38, 8, SHADE)
	for x: float in [-31.0, 31.0]:
		c.line([[x, 0], [x, -60]], 5, INK)
		c.line([[x, 0], [x, -60]], 3.4, Color("7a5c3e"))
	# The counter
	c.rect(-33, -20, 66, 22, INK)
	c.rect(-31.6, -16, 63.2, 16.6, Color("8a6a48"))
	for k in 7:
		c.line([[-27 + k * 9, -15], [-27 + k * 9, 0]], 0.9, Color("5f452d"))
	c.rect(-35.4, -22.4, 70.8, 6.4, INK)
	c.rect(-34.2, -21.4, 68.4, 4.2, Color("c69c6b"))
	c.ellipse(0, -7.4, 8, 8, INK) # the sign: a coin
	c.ellipse(0, -7.4, 6.8, 6.8, Color("c9973e"))
	c.ellipse(-0.4, -7.8, 5.6, 5.6, Color("f2cf5c"))
	c.line([[-5, -7.2], [5, -7.2]], 1.4, Color("a5742c"))
	c.ellipse(0, -7.2, 2.3, 2.3, Color("a5742c"))
	c.ellipse(0, -7.2, 1.2, 1.2, Color("fff2c0"))
	# What is for sale
	for jar: Array in [[-27, Color("e0524a")], [-19.6, Color("6fc4ee")]]:
		c.round_rect(Rect2(jar[0] - 3.4, -31, 6.8, 9.6), 2, INK)
		c.round_rect(Rect2(jar[0] - 2.4, -28.4, 4.8, 6), 1.4, jar[1])
		c.rect(jar[0] - 2.6, -31.6, 5.2, 2, Color("c98a4b"))
	for k in 3:
		c.ellipse(24, -23 - k * 2.6, 5.4, 2.4, INK)
		c.ellipse(24, -23.4 - k * 2.6, 4.5, 1.7, Color("f2cf5c"))
	# The awning
	c.poly([[-37, -50], [-31, -70], [31, -70], [37, -50]], INK)
	for k in 6:
		var a := k / 6.0
		var b := (k + 1) / 6.0
		var color := Color("c8372f") if k % 2 == 0 else Color("efe3cc")
		c.poly([[lerpf(-35.6, 35.6, a), -51], [lerpf(-30, 30, a), -68.8], [lerpf(-30, 30, b), -68.8], [lerpf(-35.6, 35.6, b), -51]], color)
		var x := lerpf(-35.6, 35.6, (a + b) / 2)
		c.ellipse(x, -50, 6.6, 5.4, INK)
		c.ellipse(x, -50.4, 5.6, 4.4, color.darkened(0.12))


## A roof on posts, a desk with the eggs on it and two beds of straw. `eggs` are the kinds that lie there.
static func _nursery(c: PEN, eggs: Array) -> void:
	c.ellipse(3, 4, 60, 14, SHADE)
	c.rect(-50, -62, 100, 62, INK) # the back wall
	c.rect(-48.6, -60, 97.2, 58, Color("7a5c3e"))
	for k in 10:
		c.line([[-43 + k * 9.6, -58], [-43 + k * 9.6, -14]], 1, Color("5f452d"))
	c.rect(-48.6, -24, 97.2, 30, Color("a5805a")) # the floor
	for k in 4:
		c.line([[-48, -18 + k * 7], [48, -18 + k * 7]], 0.9, Color("86643f"))
	_window(c, -30, -46, 6.4)
	_window(c, 30, -46, 6.4)
	# The desk
	c.ellipse(0, -14, 22, 4, SHADE)
	for x: float in [-16.0, 16.0]:
		c.line([[x, -28], [x, -15]], 4.4, INK)
		c.line([[x, -28], [x, -15]], 2.8, Color("8a6a48"))
	c.rect(-21, -33, 42, 7, INK)
	c.rect(-19.8, -31.8, 39.6, 4.6, Color("dfbd8b"))
	for i in 3: # three nests on it
		var x := -12.6 + i * 12.6
		c.ellipse(x, -32.6, 5.8, 2.4, Color("8a6420"))
		if i < eggs.size():
			ART.egg(c, x, -32, 0.44, {"mossy_egg": [Color("8fb870"), Color("4f8a4a"), Color("d5e6a8")], "forest_egg": [Color("e6c9a0"), Color("b5703f"), Color("f8e9cc")], "river_egg": [Color("9fd0e6"), Color("4684b0"), Color("e0f4ff")]}[eggs[i]])
		c.ellipse(x, -31.6, 5.2, 1.5, Color("e2b750"))
	# The beds
	for side: float in [-1.0, 1.0]:
		var x := side * 33
		c.round_rect(Rect2(x - 15.4, -11, 30.8, 16), 4, INK)
		c.round_rect(Rect2(x - 14, -9.6, 28, 13.2), 3, Color("8a6a48"))
		c.ellipse(x, -4, 12.6, 5.6, Color("b98f3a"))
		c.ellipse(x, -4.8, 11.4, 4.4, Color("e2b750"))
		for k in 9:
			var a := k * 2.4
			var p := Vector2(x + cos(a) * 9, -4.6 + sin(a) * 3.2)
			c.line([p, p + Vector2(cos(a * 3) * 5, sin(a * 5) * 2)], 1, Color("f4d98a") if k % 2 else Color("a97b2c"))
	# The posts and the roof
	for x: float in [-50.0, 50.0]:
		c.line([[x, 5], [x, -62]], 6, INK)
		c.line([[x, 5], [x, -62]], 4.2, Color("98744e"))
	_thatch(c, [[-60, -56], [-42, -88], [42, -88], [60, -56]], [Color("f0b9c9"), Color("d97b9a"), Color("a9536f")], 23)
	ART.heart(c, 0, -71, 8.4, INK)
	ART.heart(c, 0, -71, 7, Color("fff2e6"))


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


static func _cart(c: PEN, heap: int) -> void:
	c.ellipse(2, 2, 27, 7, SHADE)
	for y: float in [1.0, 5.0]: # a piece of track
		c.line([[-29, y], [29, y]], 2.6, INK)
		c.line([[-29, y - 0.4], [29, y - 0.4]], 1.3, Color("a9b5ad"))
	c.poly([[-22, -22], [22, -22], [16, -3], [-16, -3]], INK)
	c.ellipse(0, -22, 21, 4.6, Color("1d1916"))
	LAND.heap_of_stones(c, heap)
	c.poly([[-22, -20], [22, -20], [16, -3], [-16, -3]], INK)
	c.poly([[-20, -18.8], [20, -18.8], [14.8, -4.4], [-14.8, -4.4]], Color("55625e"))
	c.poly([[-20, -18.8], [20, -18.8], [19, -16], [-19, -16]], Color("93a39a"))
	for x: float in [-10.0, 0.0, 10.0]:
		c.ellipse(x, -10, 1.3, 1.3, Color("2a302d"))
	for x: float in [-10.0, 10.0]:
		c.ellipse(x, -0.6, 5.4, 5.4, INK)
		c.ellipse(x, -0.6, 4, 4, Color("77817a"))
		c.ellipse(x, -0.6, 1.5, 1.5, INK)
	c.line([[21, -19], [29, -25]], 3.4, INK)
	c.line([[21, -19], [29, -25]], 2, Color("c9973e"))


static func _bowl(c: PEN, state: Array) -> void:
	c.ellipse(2, 3, 16, 5, SHADE)
	ART.bowl(c, 0, -5, 0.82, state[0], state[1])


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


static func _bark_board(c: PEN, papers: int) -> void:
	c.ellipse(3, 0, 31, 7, SHADE)
	for side: float in [-1.0, 1.0]: # two young trees hold it
		c.line([[side * 23, 2], [side * 22, -40], [side * 26, -62]], 6.4, INK)
		c.line([[side * 23, 2], [side * 22, -40], [side * 26, -62]], 4.4, Color("6b4d33"))
		c.line([[side * 22, -50], [side * 14, -62]], 2.6, Color("6b4d33"))
	c.poly([[-28, -42], [-22, -51], [-6, -48], [10, -52], [27, -47], [29, -24], [22, -14], [4, -16], [-14, -12], [-28, -18]], INK)
	c.poly([[-26.4, -41.4], [-21.4, -49.2], [-6, -46.4], [10, -50.2], [25.6, -45.8], [27.4, -24.4], [21.4, -15.6], [4, -17.8], [-14, -13.8], [-26.4, -19]], Color("a3774a"))
	for k in 4:
		c.line([[-24, -42 + k * 7], [-6, -40 + k * 7], [10, -43 + k * 7], [25, -40 + k * 7]], 1, Color("7f5a36"))
	for i in papers:
		_paper(c, -15 + i * 15, -40 + [1, -2, 1][i], [-0.1, 0.05, 0.09][i])
	for side: float in [-1.0, 1.0]:
		for l: Array in [[26, -62, 8, -8], [26, -62, -6, -9], [26, -62, 10, 1], [14, -62, -7, -6], [14, -62, 3, -9], [24, -56, 9, 5]]:
			ART.leaf(c, side * l[0], l[1], side * l[2], l[3], MOSS[1 + int(l[3]) & 1])
		c.line([[side * 20, -47], [side * 27, -41]], 2, Color("dcc685"))
	_moss(c, 15, -51, 6)


## The flame burns at a height of 35 in every design.
static func _branch_torch(c: PEN) -> void:
	c.ellipse(2, 0, 7, 2.8, SHADE)
	c.line([[1, 1], [-1.6, -12], [0.6, -28]], 5, INK)
	c.line([[1, 1], [-1.6, -12], [0.6, -28]], 3.4, Color("6b4d33"))
	for way: float in [-1.0, 1.0]: # a fork holds a nest of glowing bark
		c.move(0.4, -24)
		c.quad(way * 7, -26, way * 6.4, -37)
		c.stroke(3.8, INK)
		c.stroke(2.3, Color("7a5c3e"))
	c.ellipse(0, -33, 5.4, 3.6, INK)
	c.ellipse(0, -33.4, 4.4, 2.6, Color("5b4933"))
	c.ellipse(0, -35, 4, 1.5, Color("ff8f45"))
	ART.leaf(c, -1.6, -13, -7, -4, MOSS[2])
	ART.leaf(c, 0, -18, 6, -4, MOSS[1])
	_moss(c, 0, 0.4, 5)


static func _book(c: PEN) -> void:
	c.ellipse(1, 2, 15, 6, SHADE)
	ART.open_book(c)


# --- Roads and channels: these follow a line ---

## The layers of a dirt road, from its edge to its middle: [how much wider, how far it stays off the first road, colour].
static func dirt() -> Array:
	return [[7, 23, Color("2f3a29")], [0, 12, Color("5b4933")], [-6, 0, Color("6d5840")]]


## What lies on a dirt road.
static func grit(c: PEN, line: PackedVector2Array) -> void:
	var r := RAND.new(line.size())
	for i in line.size() * 4:
		var p: Vector2 = line[int(r.next() * line.size())] + Vector2(r.next() - 0.5, r.next() - 0.5) * 34
		var a := r.next()
		if i % 5 == 0:
			c.ellipse(p.x, p.y, 1.4 + a * 1.6, 1 + a * 0.8, Color("8d8878"))
		else:
			c.ellipse(p.x, p.y, 1 + a * 4, 0.6 + a * 1.2, Color(Color("4c3c2a"), 0.55) if i % 2 else Color(Color("8a7253"), 0.45))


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


## Boards or stones over a whole road. This runs on another thread, so it reads nothing that can change. `older` are
## the covered roads that go on where this one meets them.
static func cover(c: PEN, kind: String, line: PackedVector2Array, half: float, older: Array, off_first: bool) -> void:
	var room := older.map(func(o: PackedVector2Array) -> float: return 5.0 if goes_on(line, o) else KINDLE.ROAD_HALF + 2)
	var free := func(at: Vector2) -> bool:
		return not KINDLE.in_ring(at, 1) and not (off_first and KINDLE.on_first_soil(at, 3)) and not range(older.size()).any(func(i: int) -> bool: return KINDLE.gap_to_line(older[i], at) < room[i])
	if kind == "wood":
		_boardwalk(c, line, half - 1, free)
	else:
		_setts(c, line, half - 1, free)


## Whether two roads meet end to end, more or less straight on. Then the cover of one runs on into the other.
static func goes_on(a: PackedVector2Array, b: PackedVector2Array) -> bool:
	for one: Array in [[a[0], a[mini(3, a.size() - 1)]], [a[-1], a[maxi(a.size() - 4, 0)]]]:
		for two: Array in [[b[0], b[mini(3, b.size() - 1)]], [b[-1], b[maxi(b.size() - 4, 0)]]]:
			if one[0].distance_to(two[0]) < 4 and (one[1] - one[0]).normalized().dot((two[1] - two[0]).normalized()) < -0.75:
				return true
	return false


static func _across(c: PEN, at: Array, half: float, wide: float, color: Color) -> void:
	var side: Vector2 = at[1].orthogonal() * half
	var on: Vector2 = at[1] * wide / 2
	c.poly([at[0] - side - on, at[0] + side - on, at[0] + side + on, at[0] - side + on], color)


## Long boards along the road between two beams.
static func _boardwalk(c: PEN, line: PackedVector2Array, half: float, free: Callable) -> void:
	var r := RAND.new(2)
	var spots := along(line, 11.0)
	for i in spots.size():
		if not free.call(spots[i][0]):
			continue
		_across(c, spots[i], half + 0.4, 13, Color("33261a"))
	for i in spots.size():
		if not free.call(spots[i][0]):
			continue
		for k in 6:
			var at: Vector2 = spots[i][0] + spots[i][1].orthogonal() * (-half + half / 3 * (k + 0.5)) * 0.9
			var on: Vector2 = spots[i][1] * 5.7
			var tone: Color = [Color("b08a5c"), Color("a37d51"), Color("bb9667")][(k + (i + k) / 3) % 3]
			var side: Vector2 = spots[i][1].orthogonal() * half * 0.135
			c.poly([at - on - side, at - on + side, at + on + side, at + on - side], tone)
			if (i + k) % 3 == 0:
				c.line([at + on - side, at + on + side], 1, Color("4a3524"))
				c.ellipse(at.x, at.y, 0.8, 0.8, Color("4a3524"))
			elif r.next() < 0.4:
				c.line([at - on * 0.7, at + on * 0.4], 0.7, tone.darkened(0.2))
		for way: float in [-1.0, 1.0]:
			var edge: Vector2 = spots[i][0] + spots[i][1].orthogonal() * way * (half - 0.6)
			c.line([edge - spots[i][1] * 5.6, edge + spots[i][1] * 5.6], 3.4, Color("241910"))
			c.line([edge - spots[i][1] * 5.6, edge + spots[i][1] * 5.6], 2.1, Color("7a5c3e"))


## Cut stones in a neat bond between two kerbs.
static func _setts(c: PEN, line: PackedVector2Array, half: float, free: Callable) -> void:
	var r := RAND.new(7)
	var rows := along(line, 6.4)
	var across := 6
	for at: Array in rows:
		if free.call(at[0]):
			_across(c, at, half, 7.6, Color("4b4438"))
	for row in rows.size():
		if not free.call(rows[row][0]):
			continue
		var way: Vector2 = rows[row][1]
		var side := way.orthogonal()
		var inner := half - 4.2
		var wide := inner * 2 / across
		for k in across + row % 2:
			var from := clampf(-inner + (k - 0.5 * (row % 2)) * wide, -inner, inner)
			var to := clampf(-inner + (k + 1 - 0.5 * (row % 2)) * wide, -inner, inner)
			if to - from < 1.5:
				continue
			var at: Vector2 = rows[row][0] + side * (from + to) / 2
			var w := (to - from) / 2 - 0.45
			var tone: Color = [Color("b3a58c"), Color("a5977f"), Color("bfb199"), Color("9c9180")][int(r.next() * 4)]
			c.poly([at - side * w - way * 2.7, at + side * w - way * 2.7, at + side * w + way * 2.7, at - side * w + way * 2.7], tone)
			c.line([at - side * (w - 1) - way * 1.7, at + side * (w - 1) - way * 1.7], 0.9, tone.lightened(0.18))
		for edge: float in [-1.0, 1.0]:
			var at: Vector2 = rows[row][0] + side * edge * (half - 2)
			if row % 2 == 0:
				c.poly([at - side * 1.9 - way * 5.8, at + side * 1.9 - way * 5.8, at + side * 1.9 + way * 5.8, at - side * 1.9 + way * 5.8], Color("8b9890"))
				c.line([at - side * 0.8 - way * 5, at - side * 0.8 + way * 5], 0.9, Color("b9c3b9"))


## Every channel at once, so that the water of one runs into the next: a trough of planks.
static func channel(c: PEN, lines: Array) -> void:
	for layer: Array in [[12.0, INK], [9.8, Color("a5805a")], [6.2, Color("2f6f86")], [1.8, Color("86c6d6")]]:
		for line: PackedVector2Array in lines:
			c.line(Array(line), layer[0], layer[1])
	for line: PackedVector2Array in lines:
		for at: Array in along(line, 19.0):
			for side: float in [-1.0, 1.0]:
				var p: Vector2 = at[0] + at[1].orthogonal() * side * 4.3
				c.line([p - at[1].orthogonal() * 1.2, p + at[1].orthogonal() * 1.2], 2.2, Color("5f452d"))
