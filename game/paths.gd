extends RefCounted
## The ground you walk on and the mountain behind it, in detail: dirt, wooden and stone roads, the circle round the fire
## in the same three, and the mountainside. Its waterfall is in falls.gd. cover() runs on another thread, so nothing
## here reads what can change meanwhile.

const PEN := preload("res://game/pen.gd")
const RAND := preload("res://game/rand.gd")
const KINDLE := preload("res://game/kindle.gd")
const ART := preload("res://game/item_art.gd")
const LAND := preload("res://game/land_art.gd")
const F := preload("res://game/fine.gd")
const FALLS := preload("res://game/falls.gd")
const DESIGNS := preload("res://game/designs.gd")
const INK := ART.INK
const GRASSY := Color("2f3a29")
## Dirt: its edge, its soil and its trodden middle.
const SOIL := [Color("5b4933"), Color("6d5840"), Color("84694c")]
const WOOD := Color("b08a5c")
const SETTS := Color("b0a38b")
const BRICK := Color("b0694e")


# --- Dirt ---

## The layers of a dirt road, from its edge to its middle: [how much wider, colour].
static func dirt() -> Array:
	return [[7, GRASSY], [0, SOIL[0]], [-6, SOIL[1]], [-15, SOIL[2].lerp(SOIL[1], 0.55)]]


## What lies on a dirt road.
static func grit(c: PEN, line: PackedVector2Array) -> void:
	var spots := DESIGNS.along(line, 3.0)
	if spots.is_empty():
		return
	var r := RAND.new(line.size())
	for i in int(spots.size() * 2.6):
		var at: Array = spots[int(r.next() * spots.size())]
		var off := (r.next() * 2 - 1) * (KINDLE.ROAD_HALF - 2)
		_bit(c, at[0] + at[1].orthogonal() * off, absf(off) / KINDLE.ROAD_HALF, i, r)


## One pebble, stain or blade of grass. `edge` is 0 in the middle of the road and 1 at its side.
static func _bit(c: PEN, p: Vector2, edge: float, i: int, r: RAND) -> void:
	var a := r.next()
	var soil: Array = SOIL
	if edge > 0.8 and i % 2:
		for k in 3:
			F.sliver(c, p + Vector2(k - 1, 0), p + Vector2((k - 1) * 2.4, -3 - a * 3), 1.3, F.MOSS[(i + k) % 3])
		return
	match i % 6:
		0, 1:
			c.ellipse(p.x, p.y, 1.5 + a * 4, 0.7 + a * 1.3, Color(soil[0].darkened(0.1), 0.5))
		2, 3:
			c.ellipse(p.x, p.y, 1 + a * 4, 0.5 + a, Color(soil[2].lightened(0.1), 0.5))
		_:
			var s := 1.1 + a * 1.7
			c.ellipse(p.x + 0.3, p.y + 0.6, s * 1.2, s * 0.86, soil[0].darkened(0.5))
			c.ellipse(p.x, p.y, s, s * 0.7, F.STONE if i % 2 else F.WARM_STONE)
			c.ellipse(p.x - s * 0.25, p.y - s * 0.22, s * 0.5, s * 0.28, F.WARM_STONE.lightened(0.4))


# --- Boards and stones over a road ---

## `older` are the covered roads that go on where this one meets them. It runs on a little way under their edge.
static func cover(c: PEN, kind: String, line: PackedVector2Array, half: float, older: Array) -> void:
	var room := older.map(func(o: PackedVector2Array) -> float: return 5.0 if DESIGNS.goes_on(line, o) else KINDLE.ROAD_HALF - 9)
	var free := func(at: Vector2) -> bool:
		return not KINDLE.in_ring(at, 1) and not range(older.size()).any(func(i: int) -> bool: return KINDLE.gap_to_line(older[i], at) < room[i])
	if kind == "wood":
		_wood(c, line, half - 1, free)
	else:
		_stone(c, line, half - 1, free)


## The dark under a cover, which shows in the joints.
static func _under(c: PEN, line: PackedVector2Array, half: float, free: Callable, color: Color) -> void:
	for at: Array in DESIGNS.along(line, 6.0):
		if free.call(at[0]):
			_slab(c, at[0], at[1], 4.4, half, color)


## A flat piece: `long` is half its length along `way`, `wide` half its width across it.
static func _slab(c: PEN, at: Vector2, way: Vector2, long: float, wide: float, color: Color) -> void:
	var on := way * long
	var side := way.orthogonal() * wide
	c.convex([at - on - side, at - on + side, at + on + side, at + on - side], color)


## A board with light on one edge, a dark one opposite, grain and sometimes nails.
static func _board(c: PEN, at: Vector2, way: Vector2, long: float, wide: float, color: Color, r: RAND, nails := true) -> void:
	var tone := color.lightened(r.next() * 0.12).darkened(r.next() * 0.16)
	_slab(c, at, way, long, wide, tone)
	var up := way.orthogonal()
	if up.y > 0 or is_zero_approx(up.y) and up.x > 0:
		up = -up
	_slab(c, at + up * (wide - 0.45), way, long, 0.45, tone.lightened(0.26))
	_slab(c, at - up * (wide - 0.5), way, long, 0.5, tone.darkened(0.3))
	for k in 1 + int(long / 9):
		var from := at + way * (r.next() * 1.5 - 1) * long + up * (r.next() - 0.5) * wide
		F.sliver(c, from, from + way * minf(5 + r.next() * 6, long * 0.5), 0.8, tone.darkened(0.26))
	if r.next() < 0.1 and wide > 2:
		c.ellipse(at.x, at.y, 1.2, 1, tone.darkened(0.42))
	if nails:
		for side: float in [-1.0, 1.0]:
			var p := at + way * side * (long - 1.6)
			c.ellipse(p.x, p.y, 0.6, 0.6, tone.darkened(0.6))


static func _wood(c: PEN, line: PackedVector2Array, half: float, free: Callable) -> void:
	var r := RAND.new(2)
	var wood: Color = WOOD
	_under(c, line, half + 0.4, free, Color("2a1d13"))
	# long boards
	var spots := DESIGNS.along(line, 11.0)
	for i in spots.size():
		if free.call(spots[i][0]):
			for k in 7:
				var at: Vector2 = spots[i][0] + spots[i][1].orthogonal() * (-half + 2.6 + (half * 2 - 5.2) / 7 * (k + 0.5))
				_board(c, at, spots[i][1], 5.3 if (i + k) % 3 == 0 else 5.8, half * 0.12, wood.darkened((k * 5 % 3) * 0.05), r, (i + k) % 3 == 0)
	for at: Array in DESIGNS.along(line, 10.0):
		if free.call(at[0]):
			for side: float in [-1.0, 1.0]:
				var p: Vector2 = at[0] + at[1].orthogonal() * side * (half - 1)
				_slab(c, p, at[1], 5.6, 2.1, Color("1f150d"))
				_slab(c, p, at[1], 5.6, 1.3, wood.darkened(0.3))
				_slab(c, p - Vector2(0.3, 0.5), at[1], 5.6, 0.4, wood.lightened(0.16))


## A flat stone with a worn edge: light above, dark below.
static func _flag(c: PEN, at: Vector2, way: Vector2, long: float, wide: float, color: Color, r: RAND) -> void:
	var tone := color.lightened(r.next() * 0.14).darkened(r.next() * 0.18)
	var side := way.orthogonal()
	var cut := minf(long, wide) * (0.24 + r.next() * 0.2)
	var points := []
	for s: Array in [[-1, -1, 1, 0], [1, -1, 0, 1], [1, 1, -1, 0], [-1, 1, 0, -1]]: # four corners, each cut off
		var corner: Vector2 = at + way * long * s[0] + side * wide * s[1]
		points.append(corner - (way * s[0] * absf(s[3]) + side * s[1] * absf(s[2])) * cut)
		points.append(corner - (way * s[0] * absf(s[2]) + side * s[1] * absf(s[3])) * cut)
	c.convex(points.map(func(p: Vector2) -> Vector2: return p + Vector2(0.3, 0.7)), tone.darkened(0.46))
	var since := c.mark()
	c.convex(points, Color.WHITE)
	c.paint(since, at - Vector2(long, wide) * 0.8, at + Vector2(long, wide) * 0.8, tone.lightened(0.18), tone.darkened(0.12))
	if long > 4 and r.next() < 0.4:
		var p := at + Vector2(r.next() - 0.5, r.next() - 0.5) * long
		F.sliver(c, p, p + Vector2(3, 1.4), 0.7, tone.darkened(0.25))


static func _stone(c: PEN, line: PackedVector2Array, half: float, free: Callable) -> void:
	var r := RAND.new(7)
	var color: Color = SETTS
	_under(c, line, half, free, Color("4b4438"))
	# cut setts in a neat bond
	var rows := DESIGNS.along(line, 6.6)
	for row in rows.size():
		if free.call(rows[row][0]):
			_row(c, rows[row], half - 4.4, 6, row % 2, 2.9, color, r)
	for at: Array in DESIGNS.along(line, 9.6): # a kerb
		if free.call(at[0]):
			for side: float in [-1.0, 1.0]:
				_flag(c, at[0] + at[1].orthogonal() * side * (half - 2), at[1], 4.6, 1.9, F.STONE, r)


static func _row(c: PEN, at: Array, inner: float, across: int, shifted: int, long: float, color: Color, r: RAND) -> void:
	var wide := inner * 2 / across
	for k in across + shifted:
		var from := clampf(-inner + (k - 0.5 * shifted) * wide, -inner, inner)
		var to := clampf(-inner + (k + 1 - 0.5 * shifted) * wide, -inner, inner)
		_flag(c, at[0] + at[1].orthogonal() * (from + to) / 2, at[1], long, (to - from) / 2 - 0.4, color, r)


# --- The circle round the fire ---

## Its middle is at 0, 0. `kind` is "dirt", "wood" or "stone".
static func circle(c: PEN, kind: String) -> void:
	var size := KINDLE.SOIL
	if kind == "dirt":
		for layer: Array in dirt():
			_soil(c, size + Vector2.ONE * layer[0], layer[1])
		var middle := c.mark()
		c.ellipse(0, 4, 84, 54, Color.WHITE)
		c.paint(middle, Vector2(0, -50), Vector2(0, 58), SOIL[2], SOIL[1])
		var r := RAND.new(12)
		for i in 620:
			var d := sqrt(r.next())
			var p := Vector2.from_angle(r.next() * TAU) * d * (size - Vector2(3, 3))
			_bit(c, p, d, i, r)
		return
	c.ellipse(0, 3, size.x + 3, size.y + 3, Color(0.01, 0.05, 0.05, 0.5))
	c.ellipse(0, 1.6, size.x + 1, size.y + 1, INK)
	c.ellipse(0, 0, size.x, size.y, Color("2a1d13") if kind == "wood" else Color("4a3026"))
	if kind == "wood":
		_deck(c, size)
	else:
		_plaza(c, size)


static func _soil(c: PEN, size: Vector2, color: Color) -> void:
	var r := RAND.new(4)
	c.poly(range(48).map(func(i: int) -> Vector2: return Vector2.from_angle(i / 48.0 * TAU) * size * (1 + (r.next() - 0.5) * 0.05)), color)


## A piece of a ring between two angles and two distances (1 is the edge of the circle), drawn flat as seen from above.
static func _piece(c: PEN, size: Vector2, from: float, to: float, inner: float, outer: float, color: Color) -> void:
	var points := []
	var parts := maxi(1, ceili((to - from) * outer * 5))
	for k in parts + 1:
		points.append(Vector2.from_angle(lerpf(from, to, k / float(parts))) * outer * size)
	for k in range(parts, -1, -1):
		points.append(Vector2.from_angle(lerpf(from, to, k / float(parts))) * inner * size)
	if parts == 1:
		c.convex(points, color)
	else:
		c.poly(points, color)


static func _ring_of(c: PEN, size: Vector2, inner: float, outer: float, many: int, shift: float, color: Color, r: RAND, grain := 0) -> void:
	var gap := 0.5 / (size.y * outer)
	for k in many:
		var from := (k + shift) / many * TAU + gap * 0.7
		var to := (k + 1 + shift) / many * TAU - gap * 0.7
		var tone := color.lightened(r.next() * 0.13).darkened(r.next() * 0.17)
		var middle := Vector2.from_angle((from + to) / 2)
		_piece(c, size, from, to, inner + gap, outer - gap, tone.darkened(0.34))
		var since := c.mark()
		_piece(c, size, from, to, inner + gap * (2.6 if middle.y < 0 else 1.0), outer - gap * (2.6 if middle.y > 0 else 1.0), Color.WHITE)
		c.paint(since, middle * (inner + outer) / 2 * size - Vector2(8, 8), middle * (inner + outer) / 2 * size + Vector2(8, 8), tone.lightened(0.15), tone.darkened(0.08))
		for g in grain: # along the ring when it is a curved board, outward when it is a spoke
			if outer - inner > 0.12:
				var way := Vector2.from_angle(lerpf(from, to, 0.2 + r.next() * 0.6))
				var at := lerpf(inner, outer, 0.1 + r.next() * 0.6)
				F.sliver(c, way * at * size, way * minf(at + 0.07, outer - 0.01) * size, 0.9, tone.darkened(0.26))
			else:
				var a := lerpf(from, to, 0.1 + r.next() * 0.7)
				var at := lerpf(inner, outer, 0.25 + r.next() * 0.5)
				F.sliver(c, Vector2.from_angle(a) * at * size, Vector2.from_angle(a + 0.06) * at * size, 0.8, tone.darkened(0.26))


static func _deck(c: PEN, size: Vector2) -> void:
	var r := RAND.new(31)
	var wood: Color = WOOD
	# boards like the rays of the sun, in three rings
	_ring_of(c, size, 0.24, 0.49, 30, 0, wood, r, 2)
	_ring_of(c, size, 0.53, 0.72, 46, 0.5, wood.darkened(0.06), r, 2)
	_ring_of(c, size, 0.76, 0.935, 62, 0, wood, r, 2)
	for band: Array in [[0.49, 0.53], [0.72, 0.76]]:
		_ring_of(c, size, band[0], band[1], 16, 0.2, wood.darkened(0.3), r)
	# The frame, held by pegs
	_ring_of(c, size, 0.945, 0.995, 20, 0.1, wood.darkened(0.24), r, 2)
	for k in 20:
		var p := Vector2.from_angle((k + 0.1) / 20 * TAU) * 0.97 * size
		F.ball(c, p.x, p.y, 1.9, 1.6, Color("5f452d"))


static func _plaza(c: PEN, size: Vector2) -> void:
	var r := RAND.new(54)
	var color: Color = BRICK
	# brick with a star of light stone
	for k in 13:
		var inner := 0.2 + k * 0.057
		_ring_of(c, size, inner, inner + 0.057, roundi((size.x + size.y) * (inner + 0.04) * PI / 13.0), k * 0.5, color, r)
	for k in 8:
		var way := Vector2.from_angle(k / 8.0 * TAU)
		var side := Vector2.from_angle(k / 8.0 * TAU + 0.21)
		var back := Vector2.from_angle(k / 8.0 * TAU - 0.21)
		var tip := 0.9 if k % 2 == 0 else 0.7
		c.poly([way * (tip + 0.016) * size, side * 0.45 * size, way * 0.26 * size, back * 0.45 * size], Color("4a3026"))
		c.convex([way * tip * size, side * 0.435 * size, way * 0.27 * size], Color("c9bd9f") if side.y < way.y else Color("a89b80"))
		c.convex([way * tip * size, back * 0.435 * size, way * 0.27 * size], Color("c9bd9f") if back.y < way.y else Color("a89b80"))
	_ring_of(c, size, 0.942, 0.995, 46, 0, F.STONE, r)


# --- The mountain ---

## The side of the mountain along the top of the land, from its foot up.
static func mountain(c: PEN) -> void:
	var r := RAND.new(35)
	var tone: Array = F.MOUNTAIN
	var foot := []
	for i in 92:
		var x := -10 + i * 20.0
		foot.append(Vector2(x, KINDLE.cliff(x) + (r.next() - 0.5) * 7))
	var shade := foot.map(func(p: Vector2) -> Vector2: return p + Vector2(0, 18))
	shade.reverse()
	c.poly(foot + shade, Color(0.01, 0.05, 0.05, 0.35))
	c.poly([Vector2(1810, -10), Vector2(-10, -10)] + foot, tone[0])
	_ledges(c, tone, r)
	for i in 120: # what hangs over the edges
		var x := r.next() * 1800
		var y := KINDLE.cliff(x) * (0.12 + r.next() * 0.72)
		var line := [[x, y], [x + (r.next() - 0.5) * 6, y + 9], [x + (r.next() - 0.5) * 8, y + 17 + r.next() * 8]]
		if line[2][1] < KINDLE.cliff(x) - 4:
			F.ivy(c, line, i + 3, 3.4)
	for i in 26:
		var x := r.next() * 1800
		F.bloom(c, x, KINDLE.cliff(x) * (0.15 + r.next() * 0.7), 2.4, F.PETALS[i % 5])
	FALLS.behind(c, tone)
	var out := KINDLE.river_x(150)
	for i in 74: # loose rock along the foot
		var x := 14 + i * 24.6 + r.next() * 14
		var s := 4 + r.next() * 9
		var y := KINDLE.cliff(x) + 1 + r.next() * 5
		if absf(x - KINDLE.MINE_X) < 128 or absf(x - out) < 84:
			continue
		F.boulder(c, x, y, s, tone)
		if i % 3 == 0:
			F.boulder(c, x + s * 1.3, y + 3, s * 0.5, tone)
		if i % 2 == 0:
			for k in 5:
				F.sliver(c, Vector2(x - s + k * 1.6, y + s * 0.5), Vector2(x - s + k * 2.2 - 2, y + s * 0.5 - 4 - r.next() * 4), 1.5, F.MOSS[k % 3])


## Blocks between an upper and a lower edge, each with a lit top, a lit left side and a dark right one.
static func _ledges(c: PEN, tone: Array, r: RAND) -> void:
	var rows := 5
	for row in rows: # from the top down, so that each lower one stands in front
		var x := -20.0 - r.next() * 30
		while x < 1810:
			var wide := 34 + r.next() * 44
			var high := KINDLE.cliff(x + wide / 2)
			var top := high * (row - 0.35) / rows + (r.next() - 0.5) * 13
			var low := minf(high * (row + 1.05) / rows + 3, minf(KINDLE.cliff(x), KINDLE.cliff(x + wide)) + 1)
			_block(c, x, top, wide + 3, low, tone, r)
			x += wide


static func _block(c: PEN, x: float, top: float, wide: float, low: float, tone: Array, r: RAND) -> void:
	var lean := 3 + r.next() * 5
	var split := x + wide * (0.5 + r.next() * 0.24)
	var dip := 2 + r.next() * 4
	var tint: Color = tone[2].lightened(r.next() * 0.08).darkened(r.next() * 0.1)
	c.poly([[x - 1.4, low + 1.4], [x + lean - 1.4, top - 1], [split, top + dip - 1.4], [x + wide + 1.4, top + 0.6], [x + wide + 1.4, low + 1.4]], tone[0])
	F.grade(c, [[x, low], [x + lean, top], [split, top + dip], [split + 2, low]], tint.lightened(0.1), tint.darkened(0.3))
	F.grade(c, [[split, top + dip], [x + wide, top + 1.4], [x + wide, low], [split + 2, low]], tint.darkened(0.2), tint.darkened(0.5))
	# Its worn upper edge
	c.poly([[x + lean, top], [split, top + dip], [x + wide, top + 1.4], [x + wide - 3, top + 4.6], [split, top + dip + 3.4], [x + lean + 1, top + 3.4]], tone[3])
	c.line([[x + lean, top + 0.3], [split, top + dip + 0.3], [x + wide, top + 1.6]], 1.1, tone[4])
	var room := low - top
	for k in int(wide / 11): # facets and cracks
		var at := Vector2(x + 5 + r.next() * (wide - 12), top + 7 + r.next() * maxf(room - 15, 1))
		if k % 3 == 0:
			c.line([at, at + Vector2(2, 4), at + Vector2(-1, 8), at + Vector2(2, 12)], 0.9, Color(tone[0], 0.8))
		else:
			var s := 3.5 + r.next() * 5
			c.convex([at, at + Vector2(s, -s * 0.3), at + Vector2(s * 1.3, s * 0.8), at + Vector2(s * 0.2, s * 1.1)], Color(tone[4] if at.x < split else tone[3], 0.28))
			F.sliver(c, at, at + Vector2(s, -s * 0.3), 0.9, Color(tone[4], 0.7))
	if r.next() < 0.9: # grass along the edge
		for k in int(wide / 2.2):
			var px := x + lean + k * 2.2
			if px > x + wide - 2:
				break
			var py := top + (dip * (px - x - lean) / maxf(split - x - lean, 1) if px < split else dip - (dip - 1.4) * (px - split) / (x + wide - split))
			F.sliver(c, Vector2(px, py + 2.4), Vector2(px + (r.next() - 0.5) * 4, py - 2.6 - r.next() * 3), 1.9, F.MOSS[k % 3])
			if k % 2:
				F.sliver(c, Vector2(px, py), Vector2(px + (r.next() - 0.5) * 2, py + 4 + r.next() * 5), 2, F.MOSS[k % 2])
