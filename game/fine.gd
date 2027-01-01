extends RefCounted
## The parts that the detailed models are made of: boards with grain, lit stones, shingles, straw, leaves, windows. The
## light always comes from the upper left.
##
## A wall or a roof is given as a profile: [[height, half its width], ...] from the foot up. A plain wall is
## [[0, 46], [-46, 46]], and [[0, 46], [-46, 46], [-96, 0]] has a gable on it.

const PEN := preload("res://game/pen.gd")
const RAND := preload("res://game/rand.gd")
const ART := preload("res://game/item_art.gd")
const INK := ART.INK
const SHADE := Color(0.01, 0.04, 0.04, 0.45)
const MOSS := [Color("35603a"), Color("4f8a4a"), Color("7cb25c")]
const WOOD := Color("9a744b")
const DARK_WOOD := Color("6b4d33")
const STONE := Color("84918a")
const WARM_STONE := Color("b0a38b")
const IRON := Color("56625f")
## The mountain, from deep shade to light.
const MOUNTAIN := [Color("1f2b25"), Color("35463a"), Color("4c5f4d"), Color("697c62"), Color("92a581")]
const PETALS := [Color("f2d25c"), Color("e88aa8"), Color("f4f1e6"), Color("9aa8f0"), Color("ee8a54")]


## A shape whose colour runs from top to bottom.
static func grade(c: PEN, points: Array, top: Color, bottom: Color) -> void:
	var high := INF
	var low := -INF
	for p: Variant in points:
		high = minf(high, p[1])
		low = maxf(low, p[1])
	var since := c.mark()
	c.poly(points, Color.WHITE)
	c.paint(since, Vector2(0, high), Vector2(0, low), top, bottom)


static func box(c: PEN, x: float, y: float, w: float, h: float, top: Color, bottom: Color) -> void:
	var since := c.mark()
	c.rect(x, y, w, h, Color.WHITE)
	c.paint(since, Vector2(0, y), Vector2(0, y + h), top, bottom)


## Colour that runs from the left to the right, for what is round and stands.
static func round_box(c: PEN, x: float, y: float, w: float, h: float, color: Color) -> void:
	var since := c.mark()
	c.rect(x, y, w * 0.4, h, Color.WHITE)
	c.paint(since, Vector2(x, 0), Vector2(x + w * 0.4, 0), color, color.lightened(0.22))
	since = c.mark()
	c.rect(x + w * 0.4, y, w * 0.6, h, Color.WHITE)
	c.paint(since, Vector2(x + w * 0.4, 0), Vector2(x + w, 0), color.lightened(0.22), color.darkened(0.38))


static func ball(c: PEN, x: float, y: float, rx: float, ry: float, color: Color) -> void:
	c.ellipse(x, y, rx + 1, ry + 1, INK)
	var since := c.mark()
	c.ellipse(x, y, rx, ry, Color.WHITE)
	c.paint(since, Vector2(x - rx * 0.7, y - ry), Vector2(x + rx * 0.7, y + ry), color.lightened(0.25), color.darkened(0.38))
	c.ellipse(x - rx * 0.38, y - ry * 0.42, rx * 0.26, ry * 0.2, color.lightened(0.55))


## A thin stroke that ends in points: straw, grain, a blade of grass.
static func sliver(c: PEN, from: Vector2, to: Vector2, wide: float, color: Color) -> void:
	var middle := (from + to) / 2
	var side := (to - from).orthogonal().normalized() * wide / 2
	c.convex([from, middle + side, to, middle - side], color)


## A round beam or pole between two points.
static func beam(c: PEN, from: Vector2, to: Vector2, wide: float, color: Color, edge := 1.2) -> void:
	c.line([from, to], wide + edge * 2, INK)
	c.line([from, to], wide, color.darkened(0.3))
	var lit := (to - from).orthogonal().normalized() * wide * 0.17
	if lit.y > 0 or lit.y == 0 and lit.x > 0:
		lit = -lit
	c.line([from + lit, to + lit], wide * 0.62, color)
	c.line([from + lit * 1.9, to + lit * 1.9], wide * 0.18, color.lightened(0.32))
	var long := from.distance_to(to)
	for i in int(long / 9):
		var k := (i * 9 + 5) / long
		if k < 0.94:
			sliver(c, from.lerp(to, k) - lit * 0.7, from.lerp(to, minf(k + 4.5 / long, 1)) - lit * 0.5, wide * 0.16, color.darkened(0.45))


## The sawn end of a log.
static func rings(c: PEN, x: float, y: float, r: float, squash := 1.0) -> void:
	c.ellipse(x, y, r + 1, (r + 1) * squash, INK)
	c.ellipse(x, y, r, r * squash, Color("8a6440"))
	c.ellipse(x, y, r * 0.84, r * 0.84 * squash, Color("d3aa76"))
	c.ellipse(x, y, r * 0.58, r * 0.58 * squash, Color("b4895a"))
	c.ellipse(x - r * 0.05, y, r * 0.42, r * 0.42 * squash, Color("d3aa76"))
	c.ellipse(x - r * 0.05, y, r * 0.16, r * 0.16 * squash, Color("8a6440"))


## One board, upright or lying. `r` gives the grain.
static func board(c: PEN, x: float, y: float, w: float, h: float, color: Color, r: RAND) -> void:
	var tone := color.lightened(r.next() * 0.1).darkened(r.next() * 0.14)
	box(c, x, y, w, h, tone.lightened(0.1), tone.darkened(0.14))
	if h > w:
		c.rect(x, y, 0.7, h, tone.lightened(0.28))
		c.rect(x + w - 0.6, y, 0.6, h, tone.darkened(0.4))
		for i in 1 + int(h / 15):
			var at := Vector2(x + w * (0.25 + r.next() * 0.5), y + r.next() * h * 0.8)
			sliver(c, at, at + Vector2(0, minf(5 + r.next() * 7, y + h - at.y)), 0.8, tone.darkened(0.28))
	else:
		c.rect(x, y, w, 0.7, tone.lightened(0.28))
		c.rect(x, y + h - 0.6, w, 0.6, tone.darkened(0.4))
		for i in 1 + int(w / 15):
			var at := Vector2(x + r.next() * w * 0.8, y + h * (0.28 + r.next() * 0.5))
			sliver(c, at, at + Vector2(minf(5 + r.next() * 8, x + w - at.x), 0), 0.8, tone.darkened(0.28))
	if r.next() < 0.14 and minf(w, h) > 3.4:
		c.ellipse(x + w / 2, y + h / 2, 1.3, 1.1, tone.darkened(0.45))
		c.ellipse(x + w / 2, y + h / 2, 0.6, 0.5, tone.darkened(0.1))


## One stone: a rough block with light on its upper left edge.
static func stone(c: PEN, x: float, y: float, w: float, h: float, color: Color, r: RAND) -> void:
	var tone := color.lightened(r.next() * 0.16).darkened(r.next() * 0.2)
	if r.next() < 0.2:
		tone = tone.lerp(Color("7c8f78"), 0.45)
	var a := minf(w, h) * (0.16 + r.next() * 0.16)
	var b := minf(w, h) * (0.16 + r.next() * 0.16)
	var points := [Vector2(x + a, y), Vector2(x + w - b, y), Vector2(x + w, y + b), Vector2(x + w, y + h - a), Vector2(x + w - a, y + h), Vector2(x + b, y + h), Vector2(x, y + h - b), Vector2(x, y + a)]
	var since := c.mark()
	c.convex(points, Color.WHITE)
	c.paint(since, Vector2(x, y), Vector2(x + w * 0.5, y + h), tone.lightened(0.16), tone.darkened(0.2))
	sliver(c, points[7] + Vector2(0.5, 0), points[0] + Vector2(w * 0.1, 0.6), 0.9, tone.lightened(0.42))
	sliver(c, points[0] + Vector2(0, 0.6), points[1] + Vector2(0, 0.6), 0.9, tone.lightened(0.36))
	if w > 7 and r.next() < 0.4:
		c.ellipse(x + w * (0.3 + r.next() * 0.4), y + h * 0.6, 0.8, 0.5, tone.darkened(0.25))


## Stones in rows, filling a box.
static func stones(c: PEN, x: float, y: float, w: float, h: float, color: Color, number: int, high := 6.4) -> void:
	wall(c, [[y + h, w / 2], [y, w / 2]], "stone", color, number, x + w / 2, high)


# --- Walls ---

static func half_at(profile: Array, y: float) -> float:
	for i in profile.size() - 1:
		if y <= profile[i][0] and y >= profile[i + 1][0]:
			return lerpf(profile[i][1], profile[i + 1][1], (profile[i][0] - y) / maxf(profile[i][0] - profile[i + 1][0], 0.001))
	return 0.0 if y < profile[-1][0] else profile[0][1]


static func top_at(profile: Array, x: float) -> float:
	for i in range(profile.size() - 1, 0, -1):
		if absf(x) <= profile[i][1]:
			return profile[i][0]
		if absf(x) <= profile[i - 1][1]:
			return lerpf(profile[i][0], profile[i - 1][0], (absf(x) - profile[i][1]) / maxf(profile[i - 1][1] - profile[i][1], 0.001))
	return profile[0][0]


static func around(profile: Array, more := 0.0, middle := 0.0) -> Array:
	var out := []
	for i in profile.size():
		out.append(Vector2(middle - profile[i][1] - more, profile[i][0] + (more if i == 0 else -more * 1.2 if i == profile.size() - 1 else 0.0)))
	for i in range(profile.size() - 1, -1, -1):
		out.append(Vector2(middle + profile[i][1] + more, profile[i][0] + (more if i == 0 else -more * 1.2 if i == profile.size() - 1 else 0.0)))
	return out


static func wall(c: PEN, profile: Array, style: String, color: Color, number: int, middle := 0.0, high := 6.4) -> void:
	var r := RAND.new(number)
	var foot: float = profile[0][0]
	var top: float = profile[-1][0]
	c.poly(around(profile, 1.4, middle), INK)
	c.poly(around(profile, 0, middle), color.darkened(0.55))
	match style:
		"log":
			var rows := roundi((foot - top) / 7.2)
			var step := (foot - top) / rows
			for row in rows:
				var y := foot - (row + 1) * step
				var half := minf(half_at(profile, y + 1), half_at(profile, y + step - 1))
				if half < 3:
					continue
				var tone := color.lightened(r.next() * 0.1).darkened(r.next() * 0.1)
				box(c, middle - half, y + 0.3, half * 2, step * 0.5, tone.lightened(0.12), tone.lightened(0.06))
				box(c, middle - half, y + step * 0.48, half * 2, step * 0.48, tone.lightened(0.06), tone.darkened(0.36))
				c.rect(middle - half, y + 0.9, half * 2, 0.8, tone.lightened(0.32))
				for i in int(half / 5):
					var at := Vector2(middle - half + r.next() * half * 1.8, y + step * (0.35 + r.next() * 0.45))
					sliver(c, at, at + Vector2(4 + r.next() * 8, 0), 0.8, tone.darkened(0.34))
				if half > profile[0][1] - 1:
					for side: float in [-1.0, 1.0]:
						rings(c, middle + side * (half + 0.6), y + step / 2, step * 0.43)
		"stone":
			var y := foot
			while y > top + 1.5:
				var tall := minf(high * (0.84 + r.next() * 0.32), y - top)
				if y - tall - top < 2:
					tall = y - top
				var half := minf(half_at(profile, y - 0.2), half_at(profile, y - tall + 0.2))
				var x := middle - half - r.next() * 5
				while x < middle + half - 1:
					var wide := high * (0.95 + r.next() * 1.15)
					var a := maxf(x, middle - half)
					var b := minf(x + wide, middle + half)
					if middle + half - b < 2.4:
						b = middle + half
						wide += 3
					if b - a > 1.8:
						stone(c, a + 0.35, y - tall + 0.35, b - a - 0.7, tall - 0.7, color, r)
					x += wide
				y -= tall
		"brick":
			var rows := roundi((foot - top) / 3.9)
			for row in rows:
				var y := foot - (row + 1) * 3.9
				var half := minf(half_at(profile, y), half_at(profile, y + 3.9))
				var x := middle - half - (4.0 if row % 2 else 0.0)
				while x < middle + half:
					var a := maxf(x, middle - half)
					var b := minf(x + 8, middle + half)
					if b - a > 1.4:
						var tone := color.lightened(r.next() * 0.14).darkened(r.next() * 0.2)
						box(c, a + 0.3, y + 0.3, b - a - 0.6, 3.3, tone.lightened(0.1), tone.darkened(0.16))
					x += 8
		"plank":
			var half: float = profile[0][1]
			var many := roundi(half * 2 / 6.4)
			for i in many:
				var x := -half + i * half * 2 / many
				var wide := half * 2 / many
				var high_at := maxf(top_at(profile, x + 0.3), top_at(profile, x + wide - 0.3))
				if foot - high_at > 2:
					board(c, middle + x + 0.25, high_at, wide - 0.5, foot - high_at, color, r)
					for at: float in [foot - 4, foot - 30]:
						if at > high_at + 2:
							c.ellipse(middle + x + wide / 2, at, 0.6, 0.6, color.darkened(0.6))
		"clap":
			var rows := roundi((foot - top) / 4.9)
			var step := (foot - top) / rows
			for row in rows:
				var y := foot - (row + 1) * step
				var half := minf(half_at(profile, y + 0.3), half_at(profile, y + step))
				if half < 1.5:
					continue
				var tone := color.lightened(r.next() * 0.06).darkened(r.next() * 0.06)
				box(c, middle - half, y, half * 2, step - 0.5, tone.lightened(0.08), tone.darkened(0.1))
				c.rect(middle - half, y + step - 1, half * 2, 0.9, tone.darkened(0.42))
				c.rect(middle - half, y, half * 2, 0.6, tone.lightened(0.25))
				if half > 8:
					var at := middle - half + r.next() * half * 2
					c.rect(at, y, 0.5, step - 0.6, tone.darkened(0.4))
		_: # plaster, and the same between dark beams
			grade(c, around(profile, 0, middle), color.lightened(0.1), color.darkened(0.16))
			for i in 34:
				var y := lerpf(foot, top, r.next())
				var x := (r.next() * 2 - 1) * half_at(profile, y) * 0.94
				sliver(c, Vector2(middle + x, y), Vector2(middle + x + 3 + r.next() * 5, y + r.next() * 1.4), 1.3, Color(color.darkened(0.2) if i % 2 else color.lightened(0.25), 0.5))
			if style == "timber":
				_timbers(c, profile, middle)


static func _timbers(c: PEN, profile: Array, middle: float) -> void:
	var half: float = profile[0][1]
	var foot: float = profile[0][0]
	var eaves: float = profile[1][0]
	var tone := Color("573d29")
	var put := func(a: Vector2, b: Vector2, wide: float) -> void:
		var way := Vector2(middle, 0)
		c.line([a + way, b + way], wide + 1, tone.darkened(0.5))
		c.line([a + way, b + way], wide, tone)
		c.line([a + way + Vector2(-0.6, -0.6), b + way + Vector2(-0.6, -0.6)], wide * 0.3, tone.lightened(0.24))
	for side: float in [-1.0, 1.0]:
		put.call(Vector2(side * (half - 7), foot - 9), Vector2(side * (half * 0.5), eaves + 2), 2.2)
		put.call(Vector2(side * half * 0.36, foot), Vector2(side * half * 0.36, eaves), 2.8)
		put.call(Vector2(side * (half - 1.6), foot), Vector2(side * (half - 1.6), eaves), 3.2)
	put.call(Vector2(-half + 1, foot - 9), Vector2(half - 1, foot - 9), 2.6)
	put.call(Vector2(-half + 1, eaves + 1.4), Vector2(half - 1, eaves + 1.4), 3)
	if profile.size() > 2:
		put.call(Vector2(0, eaves), Vector2(0, profile[-1][0] + 4), 2.8)
		var up := lerpf(eaves, profile[-1][0], 0.42)
		put.call(Vector2(-half_at(profile, up) + 2, up), Vector2(half_at(profile, up) - 2, up), 2.4)


# --- Roofs ---

static func roof(c: PEN, profile: Array, style: String, color: Color, number: int, middle := 0.0) -> void:
	var r := RAND.new(number)
	var foot: float = profile[0][0]
	var top: float = profile[-1][0]
	c.poly(around(profile, 1.6, middle), INK)
	c.poly(around(profile, 0, middle), color.darkened(0.5))
	match style:
		"thatch":
			_straw(c, profile, color, r, middle)
		"turf":
			_turf(c, profile, color, r, middle)
		_:
			var pitch: float = {"shake": 6.6, "scale": 5.8, "slate": 5.2, "tile": 6.2}.get(style, 6.2)
			var wide: float = {"shake": 6.4, "scale": 6.8, "slate": 8.6, "tile": 5.4}.get(style, 6.4)
			var rows := roundi((foot - top) / pitch)
			pitch = (foot - top) / rows
			for row in rows:
				var low := foot - row * pitch
				var high := low - pitch * 1.3
				var half := half_at(profile, low - pitch * 0.5) + 0.8
				var above := half_at(profile, maxf(high, top))
				var x := -half - (wide / 2 if row % 2 else 0.0)
				while x < half - 0.6:
					var a := maxf(x, -half)
					var b := minf(x + wide, half)
					x += wide
					if b - a < 1.2:
						continue
					var tone := color.lightened(r.next() * 0.14).darkened(r.next() * 0.2)
					var up := func(at: float) -> float: return middle + at * above / maxf(half, 0.1)
					var drop := (r.next() - 0.5) * 1.3 if style == "shake" else 0.0
					var y := low + drop
					var points := [Vector2(up.call(a), high), Vector2(up.call(b), high), Vector2(middle + b - 0.3, y - 0.6), Vector2(middle + a + 0.3, y - 0.6)]
					if style == "scale":
						points = [Vector2(up.call(a), high), Vector2(up.call(b), high), Vector2(middle + b - 0.25, y - 2.6), Vector2(middle + lerpf(a, b, 0.8), y - 0.7), Vector2(middle + (a + b) / 2, y), Vector2(middle + lerpf(a, b, 0.2), y - 0.7), Vector2(middle + a + 0.25, y - 2.6)]
					elif style == "tile": # round ones, with a bright ridge
						points = [Vector2(up.call(a), high), Vector2(up.call(b), high), Vector2(middle + b - 0.2, y - 1.2), Vector2(middle + (a + b) / 2, y), Vector2(middle + a + 0.2, y - 1.2)]
					var since := c.mark()
					c.convex(points, Color.WHITE)
					c.paint(since, Vector2(0, high), Vector2(0, y), tone.darkened(0.42), tone.lightened(0.1))
					if style == "tile":
						sliver(c, Vector2(up.call(lerpf(a, b, 0.35)), high + 1.5), Vector2(middle + lerpf(a, b, 0.35), y - 1.4), 1.2, tone.lightened(0.34))
					elif style == "shake":
						sliver(c, Vector2(middle + lerpf(a, b, 0.3), high + 2), Vector2(middle + lerpf(a, b, 0.34), y - 1), 0.7, tone.darkened(0.34))
						c.line([points[3] + Vector2(0.4, -0.4), points[2] + Vector2(-0.4, -0.4)], 0.7, tone.lightened(0.3))
					else:
						c.line([points[-1] + Vector2(0.5, 0.2), points[-2] + Vector2(0.2, -0.2)] if style == "scale" else [points[3] + Vector2(0.4, -0.3), points[2] + Vector2(-0.4, -0.3)], 0.7, tone.lightened(0.32))
			_ridge(c, profile, color, middle, wide)
	# Light from the left, and the shaded right end
	var side: Array = around(profile, 0, middle)
	c.poly([side[0], side[profile.size() - 1], side[profile.size() - 1] + Vector2(3, 0), side[0] + Vector2(7, -1)], Color(1, 0.95, 0.8, 0.08))


static func _ridge(c: PEN, profile: Array, color: Color, middle: float, wide: float) -> void:
	var half: float = profile[-1][1]
	var y: float = profile[-1][0]
	if half < 4:
		return
	c.line([[middle - half, y - 0.6], [middle + half, y - 0.6]], 6.2, INK)
	var many := roundi(half * 2 / (wide * 1.4))
	for i in many:
		var a := middle - half + i * half * 2 / many
		var b := a + half * 2 / many
		c.line([[a + 0.9, y - 0.6], [b - 0.9, y - 0.6]], 4, color.darkened(0.14 if i % 2 else 0.04))
		c.line([[a + 1, y - 1.7], [b - 1.2, y - 1.7]], 1, color.lightened(0.32))


static func _straw(c: PEN, profile: Array, color: Color, r: RAND, middle: float) -> void:
	var foot: float = profile[0][0]
	var top: float = profile[-1][0]
	grade(c, around(profile, 0, middle), color.lightened(0.05), color.darkened(0.25))
	var tones := [color.darkened(0.36), color.lightened(0.16), color, color.lightened(0.34), color.darkened(0.16)]
	for layer in 5: # combed down in layers, each hanging over the next
		var low := lerpf(foot, top, layer / 5.0)
		var high := lerpf(foot, top, (layer + 1.25) / 5.0)
		var half := half_at(profile, low - 0.1)
		if layer > 0:
			for i in int(half * 0.9):
				var x := lerpf(-half, half, (i + 0.5) / int(half * 0.9))
				sliver(c, Vector2(middle + x, low - 2.4), Vector2(middle + x * 1.015, low + 3), 3, Color(color.darkened(0.55), 0.55))
		for i in int(half * 2.3):
			var x := (r.next() * 2 - 1)
			var from_y := lerpf(low, maxf(high, top), 0.25 + r.next() * 0.75)
			var from := Vector2(middle + x * half_at(profile, from_y) * 0.985, from_y)
			var to := Vector2(middle + x * half * (1.0 if layer == 0 else 0.99), minf(from_y + 8 + r.next() * 5, low + 1.4 + r.next() * 1.6))
			sliver(c, from, to, 1.5, tones[int(r.next() * 5)])
	for i in int(profile[0][1] * 1.1): # a fringe along the lower edge
		var x := lerpf(-profile[0][1], profile[0][1], r.next())
		sliver(c, Vector2(middle + x, foot - 3), Vector2(middle + x * 1.01, foot + 1.6 + r.next() * 1.6), 1.5, tones[i % 5])
	var half: float = profile[-1][1]
	if half > 4: # bound along the ridge
		c.line([[middle - half, top], [middle + half, top]], 7.4, INK)
		c.line([[middle - half, top], [middle + half, top]], 5.4, color.darkened(0.2))
		c.line([[middle - half, top - 1.4], [middle + half, top - 1.4]], 1.6, color.lightened(0.28))
		for i in int(half / 3.4):
			var x := middle - half + 2 + i * 6.8
			c.line([[x, top - 2.4], [x + 3.4, top + 2.4], [x + 6.4, top - 2.4]], 1, Color("5f452d"))


static func _turf(c: PEN, profile: Array, color: Color, r: RAND, middle: float) -> void:
	var foot: float = profile[0][0]
	var top: float = profile[-1][0]
	grade(c, around(profile, 0, middle), color.lightened(0.08), color.darkened(0.34))
	var all := []
	for i in 420:
		var y := lerpf(foot, top, r.next())
		all.append(Vector2((r.next() * 2 - 1) * half_at(profile, y) * 0.98, y))
	all.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.y < b.y)
	for i in all.size():
		var p: Vector2 = all[i]
		var lit := clampf(0.5 - p.x / profile[0][1] * 0.35 + (foot - p.y) / (foot - top) * 0.35, 0, 1)
		var tone := color.darkened(0.3).lerp(color.lightened(0.3), clampf(lit + (r.next() - 0.5) * 0.4, 0, 1))
		sliver(c, Vector2(middle + p.x, p.y + 1), Vector2(middle + p.x + (r.next() - 0.5) * 3, p.y - 4 - r.next() * 2.6), 1.9, tone)
		if i % 19 == 0:
			c.ellipse(middle + p.x, p.y - 3.4, 1.5, 1.4, PETALS[i / 19 % 5])
			c.ellipse(middle + p.x, p.y - 3.4, 0.6, 0.6, Color("8a5a2c"))
	for i in int(profile[0][1] * 0.8): # roots hang over the edge
		var x := lerpf(-profile[0][1], profile[0][1], r.next())
		sliver(c, Vector2(middle + x, foot - 2), Vector2(middle + x + (r.next() - 0.5) * 3, foot + 1 + r.next() * 3.4), 1.6, color.darkened(0.2 + r.next() * 0.2))


## The edges of a roof seen from the front, along the slopes of a gable.
static func verge(c: PEN, profile: Array, style: String, color: Color, out := 8.0, thick := 8.0, middle := 0.0) -> void:
	for side: float in [1.0, -1.0]:
		var line := []
		for i in range(1, profile.size()):
			line.append(Vector2(middle + side * profile[i][1], profile[i][0]))
		var way: Vector2 = (line[0] - line[1]).normalized()
		line[0] += way * out
		line[-1] += Vector2(-side * 0.5, 0)
		var lift := Vector2(0, -thick * 0.36)
		line = line.map(func(p: Vector2) -> Vector2: return p + lift)
		c.line(line, thick + 2.8, INK)
		c.line(line, thick, color.darkened(0.3 if side > 0 else 0.1))
		for i in line.size() - 1:
			var a: Vector2 = line[i]
			var b: Vector2 = line[i + 1]
			var along := (b - a).normalized()
			var across := along.orthogonal() * (thick / 2)
			if across.y > 0:
				across = -across
			var many := maxi(int(a.distance_to(b) / (5.0 if style != "thatch" else 2.2)), 1)
			for k in many:
				var p := a.lerp(b, (k + 0.5) / many)
				if style in ["thatch", "turf"]:
					sliver(c, p + across, p - across * 0.9 - along * 2, 1.6, [color.lightened(0.24), color.darkened(0.32), color][k % 3])
				else:
					c.line([p + across * 0.8, p - across * 0.8], 0.8, color.darkened(0.55))
			c.line([a + across * 0.72, b + across * 0.72], 1.2, color.lightened(0.34 if side < 0 else 0.12))


# --- Doors, windows and what hangs on a wall ---

static func door(c: PEN, x: float, w: float, h: float, color: Color, arched := true, foot := 0.0) -> void:
	var r := RAND.new(int(w * 7 + h))
	stone(c, x - w / 2 - 4, foot - 1.6, w + 8, 4.4, WARM_STONE, r) # the step
	for edge: Array in [[3.4, INK], [2.2, Color("7a5c3e")], [0.9, INK]]:
		_opening(c, x, w / 2 + edge[0], h + edge[0], foot, arched)
		c.fill(edge[1])
	_opening(c, x, w / 2, h, foot, arched)
	var since := c.mark()
	c.fill(Color.WHITE)
	c.paint(since, Vector2(x - w / 2, foot - h), Vector2(x + w / 2, foot), color.lightened(0.14), color.darkened(0.24))
	for k in range(1, 4):
		var at := x - w / 2 + k * w / 4
		var top := foot - h + (absf(at - x) / (w / 2)) * (h * 0.2 if arched else 0.0) + 1
		c.line([[at, top], [at, foot - 0.6]], 0.8, color.darkened(0.45))
		c.line([[at + 0.8, top + 1], [at + 0.8, foot - 0.8]], 0.4, color.lightened(0.2))
	for y: float in [foot - h * 0.72, foot - h * 0.2]: # iron straps
		c.line([[x - w / 2 + 0.6, y], [x + w * 0.24, y]], 2.2, INK)
		c.line([[x - w / 2 + 0.6, y - 0.2], [x + w * 0.22, y - 0.2]], 1.2, IRON.lightened(0.1))
	ball(c, x + w * 0.32, foot - h * 0.45, 1.2, 1.2, Color("e0b455"))


static func _opening(c: PEN, x: float, half: float, h: float, foot: float, arched: bool) -> void:
	c.move(x - half, foot)
	if arched:
		c.to(x - half, foot - h * 0.66)
		c.quad(x - half, foot - h, x, foot - h)
		c.quad(x + half, foot - h, x + half, foot - h * 0.66)
	else:
		c.to(x - half, foot - h)
		c.to(x + half, foot - h)
	c.to(x + half, foot)


## A lit window. `kind` is "square", "arch" or "round"; `hangs` is what is on it: "box", "shutters" or "".
static func window(c: PEN, x: float, y: float, w: float, h: float, kind := "square", hangs := "", frame := Color("7a5c3e"), flowers := 0) -> void:
	if kind == "round":
		c.ellipse(x, y, w / 2 + 3, w / 2 + 3, INK)
		c.ellipse(x, y, w / 2 + 2, w / 2 + 2, frame)
		c.ellipse(x - 0.4, y - 0.4, w / 2 + 1.2, w / 2 + 1.2, frame.lightened(0.24))
		c.ellipse(x, y, w / 2 + 0.6, w / 2 + 0.6, INK)
		var since := c.mark()
		c.ellipse(x, y, w / 2, w / 2, Color.WHITE)
		c.paint(since, Vector2(0, y - w / 2), Vector2(0, y + w / 2), Color("ffe6a8"), Color("ffad52"))
		c.line([[x, y - w / 2], [x, y + w / 2]], 1.3, frame.darkened(0.4))
		c.line([[x - w / 2, y], [x + w / 2, y]], 1.3, frame.darkened(0.4))
		c.line([[x - w * 0.3, y - w * 0.1], [x - w * 0.1, y - w * 0.3]], 0.9, Color(1, 1, 0.94, 0.8))
		return
	var foot := y + h
	if hangs == "shutters":
		for side: float in [-1.0, 1.0]:
			var at := x + side * (w / 2 + 4.6)
			c.rect(at - 3.4, y - 1, 6.8, h + 2, INK)
			box(c, at - 2.5, y, 5, h, frame.lightened(0.16), frame.darkened(0.14))
			for k in int(h / 2.6):
				c.line([[at - 1.7, y + 1.6 + k * 2.6], [at + 1.7, y + 1.6 + k * 2.6]], 0.8, frame.darkened(0.42))
	for edge: Array in [[2.8, INK], [1.9, frame.lightened(0.1)], [0.6, INK]]:
		_opening(c, x, w / 2 + edge[0], h + edge[0], foot + edge[0], kind == "arch")
		c.fill(edge[1])
	_opening(c, x, w / 2, h, foot, kind == "arch")
	var since := c.mark()
	c.fill(Color.WHITE)
	c.paint(since, Vector2(0, y), Vector2(0, foot), Color("ffe6a8"), Color("ffad52"))
	c.line([[x, y], [x, foot]], 1.2, frame.darkened(0.4))
	c.line([[x - w / 2, y + h * 0.5], [x + w / 2, y + h * 0.5]], 1.2, frame.darkened(0.4))
	c.line([[x - w * 0.36, y + h * 0.36], [x - w * 0.14, y + h * 0.14]], 0.9, Color(1, 1, 0.94, 0.8))
	c.rect(x - w / 2 - 3.4, foot + 0.8, w + 6.8, 3, INK)
	c.rect(x - w / 2 - 2.6, foot + 1.4, w + 5.2, 1.5, frame.lightened(0.28))
	if hangs == "box":
		var r := RAND.new(int(absf(x) * 3 + y * -1))
		c.rect(x - w / 2 - 3, foot + 1.6, w + 6, 5.6, INK)
		board(c, x - w / 2 - 2, foot + 2.6, w + 4, 3.6, Color("8a6a48"), r)
		for i in int(w * 1.1):
			var at := Vector2(x - w / 2 - 1.6 + r.next() * (w + 3.2), foot + 2.6)
			ART.leaf(c, at.x, at.y, (r.next() - 0.5) * 4, -2 - r.next() * 2.4, MOSS[i % 3])
		for i in int(w / 2.3):
			bloom(c, x - w / 2 - 0.6 + i * 2.4, foot + 0.4 - i % 2 * 1.4, 1.35, PETALS[(flowers + i % 2) % 5])


static func bloom(c: PEN, x: float, y: float, s: float, color: Color) -> void:
	c.ellipse(x, y, s * 1.35, s * 1.3, INK)
	for k in 5:
		var at := Vector2.from_angle(k / 5.0 * TAU - PI / 2) * s * 0.66
		c.ellipse(x + at.x, y + at.y, s * 0.56, s * 0.56, color.lightened(0.14) if at.y < 0 else color.darkened(0.08))
	c.ellipse(x, y, s * 0.36, s * 0.36, Color("fff0b8") if color != PETALS[0] else Color("9a5f28"))


static func chimney(c: PEN, x: float, top: float, foot: float, style := "stone", color := STONE) -> void:
	c.rect(x - 7.6, top - 1, 15.2, foot - top + 1, INK)
	wall(c, [[foot, 6], [top + 4, 6]], style, color, 7, x, 5.0)
	c.rect(x - 9, top - 1.4, 18, 6, INK)
	stone(c, x - 7.8, top - 0.4, 15.6, 4, color, RAND.new(3))
	c.ellipse(x, top - 0.6, 4.4, 1.3, Color("1a1513"))


static func lantern(c: PEN, x: float, y: float, s := 1.0) -> void:
	c.line([[x, y - 7 * s], [x, y - 4 * s]], 1, INK)
	c.poly([[x - 3.6 * s, y - 3.4 * s], [x, y - 6 * s], [x + 3.6 * s, y - 3.4 * s]], INK)
	c.rect(x - 3 * s, y - 3.6 * s, 6 * s, 8 * s, INK)
	var since := c.mark()
	c.rect(x - 2 * s, y - 2.8 * s, 4 * s, 6.2 * s, Color.WHITE)
	c.paint(since, Vector2(0, y - 3 * s), Vector2(0, y + 3.4 * s), Color("fff0b4"), Color("ff9a45"))
	c.line([[x, y - 3 * s], [x, y + 3.4 * s]], 0.7, INK)


static func moss(c: PEN, x: float, y: float, w: float) -> void:
	c.ellipse(x, y, w, w * 0.36, MOSS[0])
	for i in int(w * 1.4) + 3:
		var k := (i + 0.5) / (int(w * 1.4) + 3) * 2 - 1
		var at := Vector2(x + k * w * 0.9, y - sqrt(1 - k * k) * w * 0.16 + (i * 7 % 5 - 2) * w * 0.05)
		sliver(c, at + Vector2(0, 0.9), at + Vector2(0.4 - i % 2 * 0.8, -1.5), 1.5, MOSS[1 + i % 2] if k < 0.5 else MOSS[1])


## Leaves that climb along a line.
static func ivy(c: PEN, line: Array, number: int, thick := 3.0) -> void:
	var r := RAND.new(number)
	c.line(line, 1.2, Color("4a3a26"))
	for i in line.size() - 1:
		var a := Vector2(line[i][0], line[i][1])
		var b := Vector2(line[i + 1][0], line[i + 1][1])
		for k in int(a.distance_to(b) / 1.5):
			var at := a.lerp(b, r.next()) + Vector2(r.next() - 0.5, r.next() - 0.5) * thick * 2
			var way := Vector2.from_angle(r.next() * TAU) * (2.4 + r.next() * 1.8)
			ART.leaf(c, at.x, at.y, way.x, way.y, MOSS[int(r.next() * 2.99)])


## Grass and pebbles where something stands on the ground, so that it doesn't float.
static func foot(c: PEN, half: float, y := 2.0, number := 5, many := 1.0) -> void:
	var r := RAND.new(number)
	for i in int(half * 0.5 * many):
		var x := (r.next() * 2 - 1) * half
		if absf(x) < half * 0.3:
			continue
		var at := Vector2(x, y + r.next() * 2.4)
		for k in 3:
			sliver(c, at + Vector2(k - 1, 0), at + Vector2((k - 1) * 2.2 + (r.next() - 0.5), -3 - r.next() * 3.4), 1.3, MOSS[(i + k) % 3])
		if i % 4 == 0:
			c.ellipse(at.x + 3, at.y + 0.6, 2, 1.3, INK)
			c.ellipse(at.x + 2.8, at.y + 0.3, 1.5, 0.9, Color("9aa69c"))


# --- Leaves ---

## A crown of leaves. Each clump is [x, y, half its width, half its height]; `greens` run from the deepest shade to the
## brightest light.
static func crown(c: PEN, clumps: Array, greens: Array, number: int, size := 1.0, thick := 1.0) -> void:
	var r := RAND.new(number)
	for l: Array in clumps:
		c.ellipse(l[0], l[1], l[2] + 1.3, l[3] + 1.3, Color("0a1c17"))
	for l: Array in clumps: # a ragged edge
		for i in int(l[2] * 1.3 * thick):
			var out := Vector2.from_angle(r.next() * TAU)
			var at := Vector2(l[0], l[1]) + out * Vector2(l[2], l[3]) * 0.95
			ART.leaf(c, at.x, at.y, out.x * 4.4 * size, out.y * 4.4 * size + 1, Color("0a1c17"))
	for l: Array in clumps:
		var since := c.mark()
		c.ellipse(l[0], l[1], l[2], l[3], Color.WHITE)
		c.paint(since, Vector2(l[0] - l[2] * 0.5, l[1] - l[3]), Vector2(l[0] + l[2] * 0.5, l[1] + l[3]), greens[1], greens[0])
	var low := -INF
	var high := INF
	for l: Array in clumps:
		low = maxf(low, l[1] + l[3])
		high = minf(high, l[1] - l[3])
	for l: Array in clumps:
		var many := int(l[2] * l[3] * 0.17 * thick / (size * size))
		for i in many:
			var k := (i + 0.5) / many # from the lower edge to the top, so the lit ones lie over the dark ones
			var p := Vector2((r.next() * 2 - 1), 1 - k * 2)
			p.x *= sqrt(1 - p.y * p.y)
			var lit: float = 0.42 - p.y * 0.3 - p.x * 0.24 + (low - l[1] - p.y * l[3]) / (low - high) * 0.3 - 0.15 + (r.next() - 0.5) * 0.34
			var way := Vector2(p.x * 0.8 + (r.next() - 0.5) * 1.4, 0.5 + r.next() * 0.5).normalized() * (4.4 + r.next() * 2.6) * size
			var tone: Color = greens[clampi(int(lit * greens.size()), 0, greens.size() - 1)]
			ART.leaf(c, l[0] + p.x * l[2], l[1] + p.y * l[3], way.x, way.y, tone)


## A trunk with roots, lit from the left. `bends` moves its top sideways.
static func trunk(c: PEN, high: float, wide: float, bark: Color, number: int, bends := 0.0, roots := 1.0) -> void:
	var r := RAND.new(number)
	var side := func(k: float, half: float) -> Vector2: return Vector2(bends * k * k + half * wide * lerpf(1.0, 0.72, k), -high * k)
	for edge: Array in [[1.2, INK], [0.0, Color.WHITE]]:
		var e: float = edge[0]
		var left := []
		var right := []
		for i in 7:
			var k := i / 6.0
			var flare := pow(1 - minf(k * 3.4, 1), 2) * wide * 1.25 * roots
			left.append(side.call(k, -1.0) + Vector2(-flare - e, 3 * (1 - minf(k * 3, 1))))
			right.push_front(side.call(k, 1.0) + Vector2(flare + e, 3 * (1 - minf(k * 3, 1))))
		var since := c.mark()
		c.poly(left + right + [Vector2(wide * 0.9, 4 + e), Vector2(wide * 0.2, 1.4 + e), Vector2(-wide * 0.5, 4.4 + e)], edge[1])
		if e == 0:
			c.paint(since, Vector2(-wide * 1.1, 0), Vector2(wide * 1.5, 0), bark.lightened(0.2), bark.darkened(0.5))
	for i in int(high / 2.6): # bark
		var k := 0.02 + r.next() * 0.92
		var half := r.next() * 1.7 - 0.85
		var at: Vector2 = side.call(k, half)
		sliver(c, at, side.call(minf(k + 7.0 / high, 1), half * 0.96), 1.1, bark.darkened(0.45) if i % 3 else bark.lightened(0.3 if half < 0.2 else 0.05))


# --- Cloth ---

## An awning in stripes that hangs over a counter, with a wavy lower edge.
static func awning(c: PEN, top: float, bottom: float, half_top: float, half: float, colors: Array, stripes: int, pointed := false) -> void:
	c.poly([[-half - 1.4, bottom + 1], [-half_top - 1.4, top - 1.4], [half_top + 1.4, top - 1.4], [half + 1.4, bottom + 1]], INK)
	for i in stripes:
		var a := i / float(stripes) * 2 - 1
		var b := (i + 1) / float(stripes) * 2 - 1
		var color: Color = colors[i % colors.size()]
		grade(c, [[a * half, bottom], [a * half_top, top], [b * half_top, top], [b * half, bottom]], color.lightened(0.16), color.darkened(0.16))
		sliver(c, Vector2(lerpf(a, b, 0.3) * half_top, top + 1), Vector2(lerpf(a, b, 0.26) * half, bottom - 1), 1.1, Color(color.lightened(0.45), 0.7))
		sliver(c, Vector2(b * half_top, top), Vector2(b * half, bottom), 1, Color(color.darkened(0.5), 0.5))
		var x := (a + b) / 2 * half
		var wide := half / stripes
		for edge: Array in [[1.2, INK], [0.0, color.darkened(0.12)]]:
			if pointed:
				c.convex([[x - wide - edge[0] * 0.3, bottom - 0.6], [x + wide + edge[0] * 0.3, bottom - 0.6], [x, bottom + wide * 1.25 + edge[0] * 1.5]], edge[1])
			else:
				c.convex([[x - wide - edge[0] * 0.2, bottom - 0.6], [x + wide + edge[0] * 0.2, bottom - 0.6], [x + wide * 0.86, bottom + 2.8 + edge[0]], [x + wide * 0.4, bottom + 4.6 + edge[0]], [x - wide * 0.4, bottom + 4.6 + edge[0]], [x - wide * 0.86, bottom + 2.8 + edge[0]]], edge[1])
		c.line([[x - wide * 0.8, bottom + 0.6], [x + wide * 0.8, bottom + 0.6]], 0.8, color.lightened(0.3))
	c.line([[-half_top, top], [half_top, top]], 2.6, INK)
	c.line([[-half_top, top - 0.2], [half_top, top - 0.2]], 1.4, colors[0].lightened(0.3))


## A ball of string.
static func yarn(c: PEN, x: float, y: float, r: float, color := Color("e6e0cf")) -> void:
	ball(c, x, y, r, r * 0.92, color)
	for k in 4:
		c.move(x - r * 0.8 + k * r * 0.2, y - r * 0.3 + k * r * 0.26)
		c.quad(x, y - r * 0.9 + k * r * 0.5, x + r * 0.84 - k * r * 0.12, y - r * 0.26 + k * r * 0.24, 5)
		c.stroke(maxf(r * 0.1, 0.5), color.darkened(0.28))


## What is in a barrel or basket: a heap of round things.
static func basket(c: PEN, x: float, y: float, half: float, h: float) -> void:
	c.poly([[x - half - 1, y - h - 1], [x + half + 1, y - h - 1], [x + half * 0.8 + 1, y + 1], [x - half * 0.8 - 1, y + 1]], INK)
	grade(c, [[x - half, y - h], [x + half, y - h], [x + half * 0.8, y], [x - half * 0.8, y]], Color("c69c6b"), Color("7a5637"))
	var rows := int(h / 2.6)
	for row in rows:
		var at := y - h + (row + 0.5) * h / rows
		var wide := lerpf(half, half * 0.8, (row + 0.5) / rows)
		for k in 7:
			var a := x - wide + (k + (0.5 if row % 2 else 0.0)) * wide * 2 / 7
			if a + wide * 0.26 < x + wide:
				c.line([[a + 0.5, at], [a + wide * 0.22, at]], 1.3, Color("dfbd8b") if k < 4 else Color("b58c60"))
	c.line([[x - half, y - h], [x + half, y - h]], 2.6, INK)
	c.line([[x - half, y - h], [x + half, y - h]], 1.4, Color("dfbd8b"))


## A loose rock with a lit, a middle and a dark side.
static func boulder(c: PEN, x: float, y: float, s: float, tone: Array) -> void:
	c.ellipse(x + 1.5, y + s * 0.35, s * 1.25, s * 0.55, SHADE)
	c.poly([[x - s * 1.1, y + s * 0.35], [x - s * 0.9, y - s * 0.5], [x - s * 0.2, y - s], [x + s * 0.7, y - s * 0.7], [x + s * 1.1, y + s * 0.3], [x + s * 0.2, y + s * 0.6]], INK)
	var at := Vector2(x, y)
	var p := [Vector2(-0.96, 0.28), Vector2(-0.78, -0.42), Vector2(-0.16, -0.86), Vector2(0.6, -0.58), Vector2(0.95, 0.24), Vector2(0.18, 0.48), Vector2(-0.05, -0.2)].map(func(q: Vector2) -> Vector2: return at + q * s)
	grade(c, [p[0], p[1], p[6], p[5]], tone[3], tone[1])
	grade(c, [p[1], p[2], p[3], p[6]], tone[4], tone[3])
	grade(c, [p[6], p[3], p[4], p[5]], tone[2], tone[0])
	c.line([p[1], p[2], p[3]], 0.7, tone[4].lightened(0.3))
