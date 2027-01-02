extends RefCounted
## Pictures of the things you can own, about 32 units across, and the berries that also hang on bushes.

const PEN := preload("res://game/pen.gd")
const FACTS := preload("res://game/facts.gd")
const TYPES := {"": Color("efe3cc"), "grass": Color("7fdc6a"), "fire": Color("ff8f45"), "water": Color("6fc4ee"), "normal": Color("d8cdb6"), "flying": Color("b5d3e4"),
	"electric": Color("f7d451"), "ice": Color("a5e6ea"), "fighting": Color("d0603f"), "poison": Color("b778d4"), "ground": Color("d3ab62"), "psychic": Color("f27fa6"),
	"bug": Color("b4cc46"), "rock": Color("b8a46c"), "ghost": Color("8a78c4"), "dragon": Color("7d83ee"), "dark": Color("7b6a62"), "steel": Color("a9b8c0"), "fairy": Color("f2a9d2")}
const INK := Color("17110f")
const BERRY := {
	"oran": [Color("5aa9e6"), Color("a9dcff"), Color("2f6fae")],
	"cheri": [Color("d63a35"), Color("ff9d86"), Color("8f1f27")],
	"lum": [Color("67b84a"), Color("c3ec8e"), Color("3a7a35")],
}


static var _pictures := {}


## The same as draw, but made only once.
static func stamp(c: PEN, id: String, x: float, y: float) -> void:
	if not _pictures.has(id):
		var pen := PEN.new()
		draw(pen, id, 0, 0)
		_pictures[id] = pen.mesh() if pen.vertex_count() > 0 else null
	if _pictures[id] != null:
		c.save()
		c.translate(x, y)
		c.stamp(_pictures[id])
		c.restore()


static func berry(c: PEN, id: String, x: float, y: float, r: float) -> void:
	if id == "wheat": # a heap of grain
		for g: Array in [[-0.4, 0.2, 0.5], [0.45, 0.1, -0.5], [0, -0.35, 0.1]]:
			_grain(c, x + g[0] * r, y + g[1] * r, g[2], r * 0.11)
		return
	var tone: Array = BERRY[id]
	c.ellipse(x, y, r + 0.7, r * 0.95 + 0.7, INK)
	c.ellipse(x, y, r, r * 0.95, tone[2])
	c.ellipse(x - r * 0.12, y - r * 0.14, r * 0.82, r * 0.76, tone[0])
	c.ellipse(x - r * 0.35, y - r * 0.4, r * 0.28, r * 0.22, tone[1])


static func _grain(c: PEN, x: float, y: float, turn: float, s: float) -> void:
	c.save()
	c.translate(x, y)
	c.rotate(turn)
	c.ellipse(0, 0, 3.7 * s, 6.3 * s, INK)
	c.ellipse(0, 0, 2.9 * s, 5.5 * s, Color("e2b750"))
	c.line([[0, -4 * s], [0, 4 * s]], 0.8 * s, Color("a97b2c"))
	c.restore()


static func heart(c: PEN, x: float, y: float, s: float, color: Color) -> void:
	c.ellipse(x - s * 0.46, y - s * 0.3, s * 0.56, s * 0.54, color)
	c.ellipse(x + s * 0.46, y - s * 0.3, s * 0.56, s * 0.54, color)
	c.poly([[x - s * 0.96, y - s * 0.06], [x, y - s * 0.4], [x + s * 0.96, y - s * 0.06], [x, y + s * 0.95]], color)


## One stalk of ripe wheat, with its foot at x, y.
static func ear(c: PEN, x: float, y: float, h: float, lean: float) -> void:
	var tip := Vector2(x + lean, y - h)
	c.line([[x, y], [x + lean * 0.3, y - h * 0.6], tip], 1.3, Color("b98f3a"))
	var way := Vector2(lean * 0.7, -h * 0.4).normalized()
	for k in 4:
		var at := tip - way * (k * h * 0.11)
		for side: float in [-1.0, 1.0]:
			var out := way.orthogonal() * side * h * 0.07
			c.ellipse(at.x + out.x, at.y + out.y, h * 0.075, h * 0.1, Color("8a6420"))
			c.ellipse(at.x + out.x, at.y + out.y - 0.3, h * 0.055, h * 0.08, Color("f0cc68") if side < 0 else Color("dba93c"))


static func leaf(c: PEN, x: float, y: float, dx: float, dy: float, color: Color) -> void:
	var tip := Vector2(x + dx, y + dy)
	var side := Vector2(-dy, dx) * 0.32
	c.poly([Vector2(x, y), Vector2(x + dx * 0.45, y + dy * 0.45) + side, tip, Vector2(x + dx * 0.45, y + dy * 0.45) - side], color)


static func _other_chest(c: PEN, x: float, y: float, which: String) -> void:
	var tones: Array = CHESTS[which]
	c.save()
	c.translate(x, y)
	c.rect(-16, -16, 32, 17, INK)
	c.rect(-14.6, -14.6, 29.2, 14, tones[0])
	c.rect(-14.6, -7.6, 29.2, 1.8, tones[2])
	c.rect(-14.6, -3, 29.2, 2.4, tones[2])
	c.round_rect(Rect2(-17, -27, 34, 13), 5.6, INK)
	c.round_rect(Rect2(-15.6, -25.6, 31.2, 10), 4.6, tones[1])
	c.round_rect(Rect2(-13, -24.8, 26, 2.6), 1.3, tones[1].lightened(0.3))
	for side: float in [-11.0, 8.0]:
		c.rect(side, -25, 3, 24.4, tones[3])
		c.ellipse(side + 1.5, -21, 1, 1, tones[3].lightened(0.5))
		c.ellipse(side + 1.5, -4, 1, 1, tones[3].lightened(0.5))
	match which:
		"sandy": # half sunk in the sand, with signs on the lid
			for k in 3:
				c.convex([[-5 + k * 5, -19], [-2.6 + k * 5, -22.4], [-0.2 + k * 5, -19]], tones[2])
			c.ellipse(0, 1.4, 21, 3.6, Color("8a6a3a"))
			c.ellipse(-10, -0.4, 10, 3.6, Color("c9a262"))
			c.ellipse(11, 0.2, 8, 2.8, Color("d8b473"))
		"rusty":
			for p: Array in [[-5, -22, 4.0], [12, -11, 3.4], [-13, -4, 3.0], [3, -4, 3.4]]:
				c.ellipse(p[0], p[1], p[2], p[2] * 0.6, Color(Color("b5623a"), 0.75))
			for k in 4:
				c.convex([[-7.6 + k * 4.4, -12], [-5.4 + k * 4.4, -14.4], [-3.2 + k * 4.4, -14.4], [-5.4 + k * 4.4, -12]], Color("e0b030"))
		"crystal":
			for s: Array in [[-9, -27, 4, 9], [-3, -28, 4.6, 13], [9, -27, 3.6, 8]]:
				c.convex([[s[0] - s[2], s[1] + 2], [s[0], s[1] - s[3]], [s[0] + s[2], s[1] + 2]], INK)
				c.convex([[s[0] - s[2] + 1.2, s[1] + 1], [s[0], s[1] - s[3] + 2], [s[0] + s[2] - 1.2, s[1] + 1]], tones[4])
				c.convex([[s[0] - s[2] + 1.2, s[1] + 1], [s[0], s[1] - s[3] + 2], [s[0], s[1] + 1]], Color("f2e6ff"))
		"cinder": # scales, and a glow through the cracks
			for k in 9:
				var at := Vector2(-6.4 + k % 3 * 5.2 + k / 3 % 2 * 1.6, -23 + k / 3 * 2.6)
				c.convex([at + Vector2(-2.6, -1), at + Vector2(2.6, -1), at + Vector2(0, 2.4)], tones[2] if k % 2 else tones[3].darkened(0.3))
			c.line([[-6, -12], [-4, -9], [-6.4, -5], [-4, -1.4]], 1.7, tones[4])
			c.line([[6, -13], [5, -8.4], [7, -5]], 1.5, tones[4])
			for side: float in [-1.0, 1.0]: # horns
				c.convex([[side * 12, -25], [side * 17, -25], [side * 20, -34]], INK)
				c.convex([[side * 13, -25.4], [side * 16, -25.4], [side * 18.8, -31.6]], Color("e6dabb"))
	c.rect(-4, -18, 8, 9, INK)
	c.rect(-2.8, -16.8, 5.6, 6.6, tones[4])
	c.ellipse(0, -14.4, 1.3, 1.3, INK)
	c.line([[0, -14.4], [0, -11.6]], 1.2, INK)
	c.restore()


## With as many berries in it as there are, up to five.
static func bowl(c: PEN, x: float, y: float, s: float, food: String, amount := 5, honey := 0) -> void:
	c.save()
	c.translate(x, y)
	c.scale(s, s)
	c.move(-14, -4)
	c.quad(-12, 10, 0, 10)
	c.quad(12, 10, 14, -4)
	c.fill(INK)
	c.ellipse(0, -4, 14, 5, INK)
	c.move(-12.8, -4)
	c.quad(-11, 8.8, 0, 8.8)
	c.quad(11, 8.8, 12.8, -4)
	c.fill(Color("8d6a47"))
	c.line([[-9, 3], [-5, 6.6], [2, 7]], 1.4, Color("6b4d33"))
	c.ellipse(0, -4, 12.8, 4, Color("b58c60"))
	c.ellipse(0, -3.4, 10.6, 2.9, Color("4c3423"))
	if honey > 0 and food == "": # a little pool, fuller with each one
		var full := honey / 5.0
		c.ellipse(0, -3.6 - full, 5.4 + full * 5, 1.5 + full * 1.5, Color("c9822a"))
		c.ellipse(-0.6, -4 - full, 4.6 + full * 4.6, 1 + full * 1.3, Color("f2b93c"))
		c.line([[-3 - full * 2, -4.2 - full], [0, -4.8 - full]], 1.3, Color("fff0b8"))
	filling(c, food, amount)
	if honey > 0 and food != "": # it runs over it
		c.move(-7, -7)
		c.quad(0, -12, 7, -7)
		c.quad(8, -1, 5.4, 2)
		c.quad(4, -4, 1.6, -3)
		c.quad(0, 3, -2, -2)
		c.quad(-5, -4, -7, -7)
		c.fill(Color("f2b93c"))
		c.line([[-4, -7.4], [2, -8.4]], 1.6, Color("fff0b8"))
	c.restore()


## What lies in a bowl whose rim is at 0, -4 and 21 wide. Each one that is added makes the heap higher; stew rises.
static func filling(c: PEN, food: String, amount: int) -> void:
	if food == "stew":
		var full := amount / 5.0
		c.ellipse(0, -3.2 - full * 0.8, 6.8 + full * 4, 1.7 + full * 1.6, Color("7a4a2a"))
		c.ellipse(-1, -3.6 - full * 1.2, 5 + full * 3.6, 1 + full * 1.2, Color("a5683a"))
		for i in amount:
			var b: Array = [[0, -3.8, Color("5aa9e6")], [-5, -4.2, Color("d63a35")], [4, -4.8, Color("67b84a")], [7, -4, Color("e2b750")], [-1, -5.6, Color("d63a35")]][i]
			c.ellipse(b[0], b[1], 1.9, 1.3, b[2])
	elif food != "":
		var places := [[[0, -4.4]], [[-4, -4.6], [4, -4.6]], [[-6, -4.8], [6, -4.8], [0, -4]], [[-6, -5], [6, -5], [0, -4], [0, -8.6]], [[-6, -5], [6, -5], [0, -4], [-3.4, -8.6], [3.6, -8.8]]]
		for b: Array in places[clampi(amount, 1, 5) - 1]:
			berry(c, food, b[0], b[1], 3.6)


## An egg that stands at x, y. Tones: the shell, its spots and the light on it.
static func egg(c: PEN, x: float, y: float, s: float, tones: Array) -> void:
	c.save()
	c.translate(x, y)
	c.scale(s, s)
	for edge: Array in [[1.2, INK], [0.0, tones[0]]]:
		c.move(0, edge[0])
		c.cubic(Vector2(-13 - edge[0], edge[0]), Vector2(-11 - edge[0], -24 - edge[0]), Vector2(0, -26 - edge[0]), 14)
		c.cubic(Vector2(11 + edge[0], -24 - edge[0]), Vector2(13 + edge[0], edge[0]), Vector2(0, edge[0]), 14)
		c.fill(edge[1])
	for spot: Array in [[-4.6, -6, 2.6], [4.4, -10, 3.1], [-2.6, -16, 2.2], [2, -3.4, 1.7], [3, -19, 1.5]]:
		c.ellipse(spot[0], spot[1], spot[2], spot[2] * 1.06, tones[1])
	c.ellipse(-4, -18.5, 1.9, 3, tones[2])
	c.restore()


## A locked chest with moss on it.
## Beside what gets better.
static func _plus(c: PEN) -> void:
	c.ellipse(12, -11, 7, 7, INK)
	c.ellipse(12, -11, 5.8, 5.8, Color("4f9a3f"))
	c.line([[12, -14.2], [12, -7.8]], 2.2, Color.WHITE)
	c.line([[8.8, -11], [15.2, -11]], 2.2, Color.WHITE)


static func padlock(c: PEN, x: float, y: float) -> void:
	c.ring(x, y - 5, 6, 5, INK)
	c.ring(x, y - 5, 6, 2.8, Color("c3cec3"))
	c.round_rect(Rect2(x - 9.4, y - 4, 18.8, 15), 3.4, INK)
	c.round_rect(Rect2(x - 8, y - 2.6, 16, 12.2), 2.4, Color("e0b455"))
	c.ellipse(x, y + 2, 2, 2, INK)
	c.line([[x, y + 2], [x, y + 6]], 1.8, INK)


## The chests of the other caves: wood or metal, the bands, the lock and what sits on them.
const CHESTS := {
	"sandy": [Color("c69c5c"), Color("e0bd7c"), Color("8a6434"), Color("7d5f38"), Color("5aa9a0")],
	"rusty": [Color("6b7a82"), Color("8b9ba3"), Color("48545a"), Color("b5623a"), Color("ffe066")],
	"crystal": [Color("5f8fc4"), Color("93c4e8"), Color("3f6796"), Color("e4f6ff"), Color("b79cf0")],
	"cinder": [Color("43302f"), Color("5f4543"), Color("271a19"), Color("8a7472"), Color("ff7a24")],
}


static func chest(c: PEN, x: float, y: float, which := "mossy") -> void:
	if which != "mossy":
		_other_chest(c, x, y, which)
		return
	c.save()
	c.translate(x, y)
	c.rect(-16, -16, 32, 17, INK)
	c.rect(-14.6, -14.6, 29.2, 14, Color("8a5f38"))
	c.rect(-14.6, -7.6, 29.2, 1.8, Color("5f3f24"))
	c.round_rect(Rect2(-17, -27, 34, 13), 5.6, INK)
	c.round_rect(Rect2(-15.6, -25.6, 31.2, 10), 4.6, Color("a5744a"))
	for side: float in [-11.0, 8.0]:
		c.rect(side, -25, 3, 24.4, Color("93a39a"))
	for m: Array in [[-9, -26, 7.0], [7, -25.6, 5.4], [-14, -2, 4.4], [13, -1, 3.6]]:
		c.ellipse(m[0], m[1], m[2], m[2] * 0.42, Color("3b6b3f"))
		c.ellipse(m[0] - 0.6, m[1] - 0.6, m[2] * 0.72, m[2] * 0.26, Color("6fa655"))
	c.rect(-4, -18, 8, 9, INK)
	c.rect(-2.8, -16.8, 5.6, 6.6, Color("e0b455"))
	c.ellipse(0, -14, 1.2, 1.4, INK)
	c.restore()


static func stick(c: PEN, x: float, y: float, dx: float, dy: float, w := 2.6) -> void:
	c.line([[x - dx, y - dy], [x + dx, y + dy]], w + 1.4, INK)
	c.line([[x - dx, y - dy], [x + dx, y + dy]], w, Color("8a6a48"))
	c.line([[x - dx, y - dy - w * 0.2], [x + dx * 0.7, y + dy * 0.7 - w * 0.2]], w * 0.35, Color("b89468"))


## The old book, lying open.
static func open_book(c: PEN) -> void:
	c.poly([[-16, -5], [0, -2], [16, -5], [17, 5], [0, 8], [-17, 5]], INK)
	c.poly([[-15, -4], [0, -1], [15, -4], [15.8, 4.2], [0, 7], [-15.8, 4.2]], Color("3f6a70"))
	for side: float in [-1.0, 1.0]:
		c.move(0, -2.4)
		c.quad(side * 7, -7.4, side * 13.6, -5)
		c.to(side * 14, 2.6)
		c.quad(side * 7, 0.6, 0, 5)
		c.fill(Color("efe3cc") if side < 0 else Color("ded0b2"))
		for k in 3:
			c.line([[side * 3, -1.8 + k * 1.9 - 0.6], [side * 11, -3.6 + k * 1.9]], 0.8, Color("8a7a62"))
	c.line([[0, -2.4], [0, 5]], 1, Color("8a7a62"))
	c.poly([[3, 5], [6, 4.4], [6.4, 11], [4.8, 9.4], [3.2, 11.4]], Color("c8372f"))


static func _pencil(c: PEN) -> void:
	c.line([[6, 9], [13, -6]], 6.4, INK)
	c.line([[6.6, 7.6], [13, -6]], 4.2, Color("e0b455"))
	c.poly([[4.6, 7], [8.6, 8.8], [4.6, 13]], Color("efe3cc"))


static func _cross(c: PEN) -> void:
	for way: float in [-1.0, 1.0]:
		c.line([[3, 8 - way * 5], [13, 8 + way * 5]], 5.6, INK)
	for way: float in [-1.0, 1.0]:
		c.line([[3, 8 - way * 5], [13, 8 + way * 5]], 3.4, Color("d63a35"))


## An attack: a disc in the colour of its type.
static func disc(c: PEN, color: Color) -> void:
	c.ellipse(0, 0, 14.4, 14.4, INK)
	c.ellipse(0, 0, 13, 13, color.darkened(0.28))
	c.ellipse(-0.8, -0.8, 11.6, 11.6, color)
	c.poly([[0, 0], [-11, -5], [-7, -10]], color.lightened(0.45))
	c.poly([[0, 0], [11, 5], [7, 10]], color.lightened(0.3))
	c.ellipse(0, 0, 5.4, 5.4, color.darkened(0.45))
	c.ellipse(0, 0, 4.2, 4.2, Color("efe3cc"))
	c.ellipse(0, 0, 1.8, 1.8, INK)


## Net of string, as far as an outline goes: crossing lines between two heights.
static func mesh_of(c: PEN, left: float, top: float, w: float, h: float, step: float, wide: float, color: Color) -> void:
	var from := -h
	while from < w:
		var a := maxf(from, 0)
		var b := minf(from + h, w)
		c.line([[left + a, top + a - from], [left + b, top + b - from]], wide, color)
		c.line([[left + a, top + h - a + from], [left + b, top + h - b + from]], wide, color)
		from += step


static func draw(c: PEN, id: String, x: float, y: float) -> void:
	c.save()
	c.translate(x, y)
	if id.begins_with("move:"):
		disc(c, TYPES[FACTS.MOVES[id.trim_prefix("move:")][1]])
	match id:
		"string":
			c.ellipse(0, 1, 13, 12, INK)
			c.ellipse(0, 1, 11.8, 10.8, Color("d8d3c4"))
			for k in 5:
				c.move(-10 + k * 2.2, -3 + k * 3)
				c.quad(0, -12 + k * 5.4, 10.6 - k * 1.4, -3 + k * 2.8)
				c.stroke(1.1, Color("a59f8e") if k % 2 else Color("f6f2e6"))
			c.move(6, 10)
			c.quad(14, 15, 15, 8)
			c.stroke(2.6, INK)
			c.stroke(1.4, Color("f6f2e6"))
		"net", "make_net":
			for side: float in [-12.0, 12.0]:
				c.line([[side, 14], [side * 1.05, -14]], 4.4, INK)
				c.line([[side, 14], [side * 1.05, -14]], 2.8, Color("a5805a"))
			mesh_of(c, -11, -9, 22, 17, 5.5, 1.3, Color("e4dec9"))
			c.line([[-12, -9], [0, -7.4], [12, -9]], 1.8, Color("c8b88e"))
			for k in 3:
				c.ellipse(-7 + k * 7, -8, 2.6, 2.4, INK)
				c.ellipse(-7 + k * 7, -8, 1.8, 1.6, Color("d9482a"))
		"loom":
			for side: float in [-12.0, 12.0]:
				c.line([[side, 14], [side, -15]], 4.6, INK)
				c.line([[side, 14], [side, -15]], 3, Color("98744e"))
			c.line([[-15, -12], [15, -12]], 5, INK)
			c.line([[-15, -12], [15, -12]], 3.4, Color("b98a55"))
			for k in 7:
				c.line([[-8.4 + k * 2.8, -10], [-8.4 + k * 2.8, 9]], 0.9, Color("efe9d8"))
			c.rect(-10, 1, 20, 8, INK)
			c.rect(-9, 1.8, 18, 6.2, Color("7fb0a0"))
			for k in 4:
				c.line([[-9 + k * 4.6, 8], [-6 + k * 4.6, 2]], 1, Color("efe9d8"))
			c.line([[-15, 11], [15, 11]], 5, INK)
			c.line([[-15, 11], [15, 11]], 3.4, Color("b98a55"))
		"spinda":
			c.round_rect(Rect2(-13, -2, 26, 16), 3, INK)
			c.round_rect(Rect2(-11.8, -0.8, 23.6, 13.6), 2, Color("a5805a"))
			c.poly([[-17, -1], [-12, -15], [12, -15], [17, -1]], INK)
			c.poly([[-15, -2], [-11, -13.8], [11, -13.8], [15, -2]], Color("f1e2c6"))
			for s: Array in [[-8, -6, 2.8], [6, -10, 2.4], [1, -4.6, 2], [10, -4.4, 1.8]]:
				c.ellipse(s[0], s[1], s[2], s[2] * 0.9, Color("d9583f"))
			c.move(-4, 7)
			for i in 15: # a spiral
				var a := i * 0.75
				c.to(cos(a) * i * 0.36, 6 + sin(a) * i * 0.33)
			c.stroke(1.5, INK)
		"deck":
			c.ellipse(0, 1, 17, 12.4, INK)
			c.ellipse(0, 1, 15.6, 11, Color("8a6a48"))
			for k in 7:
				var at := -9.0 + k * 3
				var half := 15.0 * sqrt(1 - pow(at / 11.4, 2))
				c.line([[-half, 1 + at], [half, 1 + at]], 2.4, Color("b98a55") if k % 2 else Color("c69c6b"))
			c.ellipse(0, 1, 5, 3.8, INK)
			c.ellipse(0, 1, 4, 2.9, Color("ff8f45"))
		"oran":
			leaf(c, 0, -9, 9, -6, Color("4f8f4a"))
			berry(c, id, 0, 2, 11)
			c.ellipse(3, 6, 1, 0.8, BERRY.oran[2])
			c.ellipse(-3, 8, 1, 0.8, BERRY.oran[2])
		"cheri":
			c.line([[-6, 2], [0, -13], [7, 4]], 1.6, Color("5d7a3a"))
			leaf(c, 0, -13, 10, -1, Color("4f8f4a"))
			berry(c, id, -6, 5, 7)
			berry(c, id, 7, 6, 7)
		"lum":
			leaf(c, 0, -9, -10, -4, Color("3f7a3c"))
			leaf(c, 0, -9, 8, -6, Color("4f8f4a"))
			berry(c, id, 0, 2, 11)
			c.line([[0, -8], [1.4, 2], [0, 11]], 0.9, BERRY.lum[2])
		"stick", "make_stick":
			stick(c, -2, 2, 11, -9)
			stick(c, 2, 1, 10, 8)
			c.line([[4, -4], [9, -1]], 1.6, Color("8a6a48"))
		"log":
			c.line([[-10, 4], [8, -3]], 15, INK)
			c.line([[-10, 4], [8, -3]], 13, Color("6b4d33"))
			c.line([[-12, 0], [5, -6]], 2, Color("8d6a47"))
			c.line([[-8, 7], [6, 2]], 1.2, Color("4c3423"))
			c.ellipse(10, -3.6, 6, 7.4, INK)
			c.ellipse(10, -3.6, 5.1, 6.5, Color("c69c6b"))
			c.ellipse(10, -3.6, 2.8, 3.8, Color("a87e52"))
			c.ellipse(10, -3.6, 1.2, 1.7, Color("c69c6b"))
		"stone":
			for s: Array in [[-6, 5, 8.5, 6.5], [7, 6, 7, 5.5], [1, -3, 8, 6.4]]:
				c.ellipse(s[0], s[1], s[2] + 0.8, s[3] + 0.8, INK)
				c.ellipse(s[0], s[1], s[2], s[3], Color("77817a"))
				c.ellipse(s[0] - 1.4, s[1] - 1.8, s[2] * 0.65, s[3] * 0.5, Color("a3ada1"))
		"plank", "make_plank":
			for k in 3:
				var row := -8 + k * 7.0
				c.poly([[-15 + k * 2, row + 3], [12 + k * 2, row - 4], [15 + k * 2, row], [-12 + k * 2, row + 7.6]], INK)
				c.poly([[-13.6 + k * 2, row + 3.2], [11.8 + k * 2, row - 3], [13.4 + k * 2, row], [-11.6 + k * 2, row + 6.2]], [Color("b58c60"), Color("a57d53"), Color("c69c6b")][k])

		"oran_seed", "cheri_seed", "lum_seed":
			for s: Array in [[-6, 3], [5, -3], [4, 8]]:
				c.ellipse(s[0], s[1], 4.6, 6, INK)
				c.ellipse(s[0], s[1], 3.8, 5.2, Color("c09a5e"))
				c.ellipse(s[0] - 1, s[1] - 1.6, 1.3, 2, Color("ecd5a0"))
			berry(c, id.trim_suffix("_seed"), 10, -8, 4.6)
		"wheat":
			for e: Array in [[-3, 10, 24, -7], [3, 10, 24, 7], [0, 12, 28, 0]]:
				ear(c, e[0], e[1], e[2], e[3])
			c.line([[-6, 6], [6, 6]], 3, Color("8a4a34"))
		"birdhouse":
			c.line([[0, 15], [0, 4]], 4.4, INK)
			c.line([[0, 15], [0, 4]], 3, Color("7a5c3e"))
			c.rect(-9.5, -7, 19, 13, INK)
			c.rect(-8.4, -6, 16.8, 11, Color("a5805a"))
			c.poly([[-14, -5], [0, -17], [14, -5]], INK)
			c.poly([[-11.6, -6], [0, -15.4], [11.6, -6]], Color("9c553c"))
			c.ellipse(0, -1, 3.4, 3.4, Color("2b2119"))
			c.line([[-3, 5], [3, 5]], 1.4, Color("6b4d33"))
		"wheat_seed":
			for s: Array in [[-8, 6, 0.5], [0, 8, -0.2], [8, 5, 0.3], [-4, -3, -0.4], [5, -4, 0.6]]:
				c.save()
				c.translate(s[0], s[1])
				c.rotate(s[2])
				c.ellipse(0, 0, 3.7, 6.3, INK)
				c.ellipse(0, 0, 2.9, 5.5, Color("e2b750"))
				c.line([[0, -4], [0, 4]], 0.8, Color("a97b2c"))
				c.restore()
		"flower":
			for k in 5:
				var at := Vector2.from_angle(k / 5.0 * TAU - 0.3) * 7
				c.ellipse(at.x, at.y - 1, 6, 6, INK)
			for k in 5:
				var at := Vector2.from_angle(k / 5.0 * TAU - 0.3) * 7
				c.ellipse(at.x, at.y - 1, 5, 5, Color("e88aa8"))
			c.ellipse(0, -1, 4.4, 4.4, Color("f2d25c"))
		"book":
			open_book(c)
		"build_road", "design_road", "cancel_road", "remove_road":
			c.move(-14, 13)
			c.quad(2, 6, -4, -2)
			c.quad(-8, -10, 9, -14)
			if id in ["build_road", "remove_road"]:
				c.stroke(11, INK)
				c.stroke(9, Color("8a7253"))
				c.ellipse(-4, 2, 1.6, 1.1, Color("c3b18c"))
				c.ellipse(-7, 9, 1.4, 1, Color("5b4933"))
			else:
				for i in range(0, c._path.size() - 1, 3):
					c.line([c._path[i], c._path[i + 1]], 4, Color("ffc073"))
			if id == "design_road":
				_pencil(c)
			elif id == "build_road":
				c.ellipse(8, 7, 5.4, 6.4, Color("d9482a"))
				c.poly([[3, 6], [8, -7], [13, 6]], Color("d9482a"))
				c.ellipse(8, 8, 3, 4, Color("ffb95c"))
			else:
				_cross(c)
		"design_ditch", "cancel_ditch", "fill_ditch", "build_ditch":
			c.line([[-14, 2], [14, 2]], 14, INK)
			c.line([[-14, 2], [14, 2]], 12, Color("a5805a"))
			c.line([[-14, 2], [14, 2]], 6.6, Color("2f6f86"))
			c.line([[-10, 1], [-2, 1]], 1.4, Color("86c6d6"))
			c.line([[3, 3], [10, 3]], 1.4, Color("86c6d6"))
			for side: float in [-1.0, 1.0]:
				for joint: float in [-9.0, 7.0]:
					c.line([[joint, 2 + side * 3.8], [joint, 2 + side * 7]], 2, Color("5f452d"))
			if id == "design_ditch":
				_pencil(c)
			elif id != "build_ditch":
				_cross(c)
		"bed":
			c.round_rect(Rect2(-15, -11, 30, 23), 5, INK)
			c.round_rect(Rect2(-13.6, -9.6, 27.2, 20), 4, Color("70543a"))
			for k in 3:
				c.line([[-10, -5 + k * 6], [10, -5 + k * 6]], 2.2, Color("886a4a"))
			for k in 3:
				leaf(c, -8 + k * 8, 2, 3, -7, Color("8bcf6d"))
		"hole":
			c.ellipse(0, 7.6, 15, 8, INK)
			c.ellipse(0, 6.6, 13.8, 7, Color("6a4c34"))
			c.ellipse(0, 6, 8, 3.8, Color("3a2a1d"))
			for l: Array in [[-10, 9], [7, 11], [10, 5], [-5, 12]]:
				leaf(c, l[0], l[1], 3, -2, Color("a5683a") if l[0] > 0 else Color("4f8a4a"))
			c.line([[0, 7], [0, -6]], 2, Color("5d7a3a"))
			leaf(c, 0, -2, -8, -6, Color("4f8f4a"))
			leaf(c, 0, -5, 8, -7, Color("6fb65a"))
		"move":
			for way: Vector2 in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
				var side := way.orthogonal()
				c.line([way * 3, way * 11], 5.4, INK)
				c.poly([way * 17, way * 9 + side * 6.6, way * 9 - side * 6.6], INK)
			for way: Vector2 in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
				var side := way.orthogonal()
				c.line([Vector2.ZERO, way * 11], 3.4, Color("efe3cc"))
				c.poly([way * 15.4, way * 9.8 + side * 4.6, way * 9.8 - side * 4.6], Color("efe3cc"))
		"lay_wood":
			c.save()
			c.rotate(-0.5)
			c.rect(-17, -8, 34, 16, INK)
			for k in 4:
				c.rect(-15.8, -5.6 + k * 2.9, 31.6, 2.5, Color("b08a5c") if k % 2 else Color("a37d51"))
				c.line([[-8 + k * 11 % 20, -5.6 + k * 2.9], [-8 + k * 11 % 20, -3.1 + k * 2.9]], 1, Color("4a3524"))
			for side: float in [-1.0, 1.0]:
				c.line([[-15.4, side * 7], [15.4, side * 7]], 1.8, Color("7a5c3e"))
			c.restore()
		"lay_stone":
			c.save()
			c.rotate(-0.5)
			c.rect(-17, -9, 34, 18, INK)
			for row in 3:
				for k in 6:
					var from := maxf(-15.6 + k * 6 - row % 2 * 3, -15.6)
					var to := minf(-10.2 + k * 6 - row % 2 * 3, 15.6)
					c.rect(from, -5.1 + row * 3.5, to - from, 3, [Color("b3a58c"), Color("bfb199"), Color("a5977f")][(k + row) % 3])
			for side: float in [-1.0, 1.0]:
				c.line([[-15.6, side * 7], [15.6, side * 7]], 2.2, Color("8b9890"))
			c.restore()
		"restyle":
			c.rect(-14, 0, 19, 14, INK)
			c.rect(-12.8, 1, 16.6, 11.8, Color("b98a55"))
			c.poly([[-18, 2], [-10, -11], [1, -11], [9, 2]], INK)
			c.poly([[-15.6, 1], [-9.4, -9.6], [0.4, -9.6], [6.6, 1]], Color("9c553c"))
			c.poly([[-4.5, -9.6], [0.4, -9.6], [6.6, 1], [-4.5, 1]], Color("4a7d86"))
			c.rect(-7, 5, 5, 8, Color("4a3524"))
			c.line([[7, 6], [15, -10]], 5.4, INK)
			c.line([[8.4, 3], [15, -10]], 3.2, Color("e0b455"))
			c.poly([[3.4, 6], [8.6, 8.8], [3, 15]], INK)
			c.poly([[4.4, 7], [7.6, 8.6], [4, 13]], Color("7fb9bb"))
		"remove":
			c.line([[11, -14], [-3, 3]], 5, INK)
			c.line([[11, -14], [-3, 3]], 3, Color("a5805a"))
			c.line([[7, -17], [15, -11]], 5, INK)
			c.line([[7, -17], [15, -11]], 3, Color("8a6a48"))
			c.poly([[-9, -3], [3, 7], [-3, 14], [-13, 15], [-14, 5]], INK)
			c.poly([[-8.6, -0.6], [0.6, 7], [-4, 12.4], [-11.6, 13.2], [-12.4, 5.6]], Color("93a39a"))
			c.line([[-8, 2], [-10, 10]], 1.6, Color("c3cec3"))
			c.ellipse(8, 13, 8, 3.6, Color("5a402b"))
		"order_less", "order_more":
			c.ellipse(0, 0, 14, 14, INK)
			c.ellipse(0, 0, 12.6, 12.6, Color("4c6358"))
			c.line([[-7, 0], [7, 0]], 4, Color("efe3cc"))
			if id == "order_more":
				c.line([[0, -7], [0, 7]], 4, Color("efe3cc"))
		"order_start":
			for f: Array in [[11.0, 27.0, INK], [9.4, 23.0, Color("d9482a")], [6.6, 16.0, Color("ff8f45")], [3.6, 9.0, Color("ffdf8f")]]:
				c.move(-f[0], 9)
				c.quad(-f[0] * 1.2, 9 - f[1] * 0.5, 1, 11 - f[1])
				c.quad(f[0] * 1.3, 9 - f[1] * 0.5, f[0], 9)
				c.quad(0, 15, -f[0], 9, 5)
				c.fill(f[2])
		"order_stop":
			c.round_rect(Rect2(-12, -12, 24, 24), 4, INK)
			c.round_rect(Rect2(-10.6, -10.6, 21.2, 21.2), 3, Color("c8372f"))
		"cook_self":
			c.line([[10, -15], [-3, 4]], 5, INK)
			c.line([[10, -15], [-3, 4]], 3, Color("c69c6b"))
			c.ellipse(-6, 8, 9, 7, INK)
			c.ellipse(-6, 8, 7.6, 5.6, Color("a5805a"))
			c.ellipse(-6, 6.6, 5.6, 3.2, Color("7a4a2a"))
		"enter":
			c.round_rect(Rect2(-15, -16, 30, 32), 12, INK)
			c.round_rect(Rect2(-13, -14, 26, 30), 11, Color("5b7674"))
			c.round_rect(Rect2(-9.6, -10, 19.2, 26), 9, Color("0a1213"))
			for i in 4:
				c.rect(-8 + i * 1.3, 12 - i * 5, 16 - i * 2.6, 3, Color("93a39a").lerp(Color("1b2a2d"), i / 4.0))
		"trim":
			for i in 9:
				var a := i / 9.0 * TAU
				c.ellipse(cos(a) * 12.4, sin(a) * 7 + 7, 5, 4.2, INK)
				c.ellipse(cos(a) * 12.4, sin(a) * 7 + 6.6, 3.9, 3.1, Color("8b9890") if i % 2 else Color("77837d"))
			c.poly([[-6, 8], [0, -14], [6, 8]], Color("d9482a"))
			c.poly([[-4, 8], [0, -6], [4, 8]], Color("ff8f45"))
		"ring":
			c.ellipse(0, 1, 17, 12.4, INK)
			c.ellipse(0, 1, 15.6, 11, Color("8b9890"))
			for ring: float in [12.6, 8.0]:
				for i in 12:
					var a := (i + ring) / 12.0 * TAU
					c.ellipse(cos(a) * ring, sin(a) * ring * 0.7 + 1, 2.6, 1.9, Color("bfb199") if i % 2 else Color("a5977f"))
			c.ellipse(0, 1, 4.4, 3.2, Color("ff8f45"))
		"station":
			c.rect(-16, -1, 32, 15, INK)
			c.rect(-14.8, 0, 16, 13, Color("8b9890"))
			c.rect(1.4, 0, 13.4, 13, Color("a5805a"))
			c.line([[1.4, 5], [14.8, 5]], 1.3, INK)
			c.ellipse(8, 6, 1.6, 1.8, Color("e0b455"))
			c.ellipse(-7, 10, 4.4, 4.6, Color("2b1a14"))
			c.ellipse(-7, 11, 2.8, 2.8, Color("ff8f45"))
			c.rect(-17.4, -3, 34.8, 4, INK)
			c.rect(-16.2, -2, 32.4, 2, Color("dfbd8b"))
			c.ellipse(-6, -8, 9, 6.6, INK)
			c.ellipse(-6, -8, 7.6, 5.2, Color("4c5755"))
			c.ellipse(-6, -11.6, 7.4, 2.4, Color("7a4a2a"))
		"torch", "make_torch":
			for edge: Array in [[5.6, INK], [3.8, Color("7a5c3e")]]:
				c.line([[2, 16], [0, 11], [1, 6]], edge[0], edge[1])
				c.line([[-6, -5], [-6, 2], [1, 7], [8, 2], [8, -5]], edge[0], edge[1])
			leaf(c, 2, 11, 7, -3, Color("6fa655"))
			c.ellipse(1, -1, 5.4, 2.6, Color("5b4933"))
			for f: Array in [[6.4, 15.0, Color("d9482a")], [4.6, 11.0, Color("ff8f45")], [2.6, 6.4, Color("ffdf8f")]]:
				c.move(1 - f[0], -2)
				c.quad(1 - f[0] * 1.3, -2 - f[1] * 0.5, 2, -2 - f[1])
				c.quad(1 + f[0] * 1.3, -2 - f[1] * 0.5, 1 + f[0], -2)
				c.quad(1, 2, 1 - f[0], -2, 5)
				c.fill(f[2])

		"coin":
			c.ellipse(0, 0, 9, 9, INK)
			c.ellipse(0, 0, 7.8, 7.8, Color("c9973e"))
			c.ellipse(-0.6, -0.6, 6.4, 6.4, Color("f2cf5c"))
			c.line([[-6, 0.4], [6, 0.4]], 1.6, Color("a5742c")) # a Poké Ball on it
			c.ellipse(0, 0.4, 2.8, 2.8, Color("a5742c"))
			c.ellipse(0, 0.4, 1.5, 1.5, Color("fff2c0"))
		"dojo": # the gate with a fist on it
			for side: float in [-9.0, 9.0]:
				c.line([[side, 14], [side * 0.94, -8]], 5.4, INK)
				c.line([[side, 13], [side * 0.94, -8]], 3.2, Color("b8432f"))
			c.line([[-12, -4], [12, -4]], 4.6, INK)
			c.line([[-11.4, -4], [11.4, -4]], 2.6, Color("b8432f"))
			c.poly([[-18, -16], [-15, -8], [15, -8], [18, -16], [9, -12.6], [-9, -12.6]], INK)
			c.poly([[-16, -14], [-14, -9.2], [14, -9.2], [16, -14], [9, -11.4], [-9, -11.4]], Color("53666a"))
			c.round_rect(Rect2(-6, -1, 12, 11), 3, INK)
			c.round_rect(Rect2(-4.8, 0.2, 9.6, 8.6), 2.4, Color("efcf9a"))
			for k in 3:
				c.line([[-2.4 + k * 2.4, 0.6], [-2.4 + k * 2.4, 4.6]], 0.9, INK)
		"bigger_dojo":
			draw(c, "dojo", 0, 0)
			_plus(c)
		"bigger_hive":
			draw(c, "honey", 0, 0)
			_plus(c)
		"lab":
			c.ellipse(0, -2, 12.4, 13, INK)
			c.ellipse(0, -2, 11, 11.6, Color("1d5450"))
			for k in 7:
				var high := 4.0 * sin(k * 0.95)
				c.line([[-7.5 + k * 2.5, -6 - high], [-7.5 + k * 2.5, -6 + high]], 0.8, Color("d5fff0"))
				c.ellipse(-7.5 + k * 2.5, -6 - high, 1.3, 1.3, Color("7fd4ff"))
				c.ellipse(-7.5 + k * 2.5, -6 + high, 1.3, 1.3, Color("ffb0d0"))
			c.rect(-15, 0, 30, 15, INK)
			c.rect(-13.8, 1.2, 27.6, 12.6, Color("b9c6c4"))
			c.round_rect(Rect2(-3.6, 4, 7.2, 9.8), 2, Color("4a6a72"))
			c.rect(-11.4, 4, 5, 5, Color("7ff0c8"))
			c.rect(6.4, 4, 5, 5, Color("7ff0c8"))
			c.line([[0, -14], [0, -18]], 1.6, INK)
			c.ellipse(0, -18, 2.4, 2.4, Color("ffe066"))
		"hp_up", "protein", "iron": # a bottle of pills
			var tone: Color = {"hp_up": Color("ff7f96"), "protein": Color("f2a03c"), "iron": Color("8fa9c9")}[id]
			c.round_rect(Rect2(-10, -9, 20, 25), 5, INK)
			c.round_rect(Rect2(-8.8, -7.8, 17.6, 22.6), 4, tone)
			c.rect(-8.8, -0.6, 17.6, 9.6, Color("f6f2e6"))
			c.round_rect(Rect2(-7.4, -6, 3, 19), 1.5, Color(1, 1, 1, 0.45))
			c.round_rect(Rect2(-8, -16, 16, 8.4), 2, INK)
			c.round_rect(Rect2(-6.8, -14.8, 13.6, 6), 1.4, Color("f6f2e6"))
			for k in 4:
				c.line([[-4.5 + k * 3, -14], [-4.5 + k * 3, -10]], 0.9, Color("b9b3a4"))
			if id == "hp_up":
				heart(c, 0.6, 4.2, 4, Color("e0524a"))
			elif id == "protein":
				c.line([[-4, 7], [4.4, 0.6]], 1.8, Color("c8472f"))
				c.line([[-3.6, 0.8], [4.4, 7]], 1.8, Color("c8472f"))
			else:
				c.convex([[-3.6, 1], [4.4, 1], [4.4, 4.6], [0.4, 8.2], [-3.6, 4.6]], Color("4a6fa5"))
		"mossy_dna", "sandy_dna", "rusty_dna", "crystal_dna", "cinder_dna": # a strand in a glass tube
			var tones: Array = {"mossy_dna": [Color("7fdc6a"), Color("3f7f45")], "sandy_dna": [Color("ffd98a"), Color("b07a34")], "rusty_dna": [Color("ffe066"), Color("b5623a")],
				"crystal_dna": [Color("bfe9ff"), Color("9a7ee0")], "cinder_dna": [Color("ff9a4a"), Color("c8372f")]}[id]
			c.save()
			c.rotate(0.35)
			c.round_rect(Rect2(-7.6, -14, 15.2, 30), 7, INK)
			c.round_rect(Rect2(-6.4, -12.8, 12.8, 27.6), 6, Color("17302f"))
			for k in 10:
				var wide := 4.4 * sin(k * 0.8 + 0.5)
				var row := -7.5 + k * 2.1
				c.line([[-wide, row], [wide, row]], 0.9, Color(1, 1, 1, 0.55))
				c.ellipse(-wide, row, 1.5, 1.5, tones[0])
				c.ellipse(wide, row, 1.5, 1.5, tones[1])
			c.round_rect(Rect2(-5, -10, 2, 20), 1, Color(1, 1, 1, 0.3))
			c.round_rect(Rect2(-8.6, -18, 17.2, 7.4), 2, INK)
			c.round_rect(Rect2(-7.4, -16.8, 14.8, 5), 1.4, tones[1])
			c.restore()
		"mossy_egg", "forest_egg", "river_egg", "bird_egg", "sandy_egg", "rusty_egg", "crystal_egg", "cinder_egg":
			var tones: Array = {"mossy_egg": [Color("8fb870"), Color("4f8a4a"), Color("d5e6a8")],
				"sandy_egg": [Color("e2c07a"), Color("a5763a"), Color("fbeabf")], "rusty_egg": [Color("a9b6bd"), Color("b5623a"), Color("e9f0f2")],
				"crystal_egg": [Color("bfe4f5"), Color("9a7ee0"), Color("ffffff")], "cinder_egg": [Color("5a3a3a"), Color("ff7a2e"), Color("a56a5c")], "forest_egg": [Color("e6c9a0"), Color("b5703f"), Color("f8e9cc")], "river_egg": [Color("9fd0e6"), Color("4684b0"), Color("e0f4ff")], "bird_egg": [Color("d6e9dd"), Color("7d6a58"), Color("ffffff")]}[id]
			egg(c, 0, 14, 1.0, tones)
		"mossy_chest", "sandy_chest", "rusty_chest", "crystal_chest", "cinder_chest":
			chest(c, 0, 13, id.trim_suffix("_chest"))
		"cave_mossy", "cave_sandy", "cave_rusty", "cave_crystal", "cave_cinder":
			load("res://game/cave_art.gd").mouth(c, id.trim_prefix("cave_"))
		"done": # a tick
			c.ellipse(0, 0, 8, 8, INK)
			c.ellipse(0, 0, 6.8, 6.8, Color("4f9a3f"))
			c.line([[-3.4, 0], [-0.8, 3], [3.8, -3]], 2.2, Color.WHITE)
		"honey", "up_honey": # a pot with a wooden dipper
			c.line([[4, -6], [12, -17]], 4, INK)
			c.line([[4, -6], [12, -17]], 2.4, Color("b98a55"))
			c.move(-10, -6)
			c.cubic(Vector2(-18, 4), Vector2(-13, 15), Vector2(0, 15))
			c.cubic(Vector2(13, 15), Vector2(18, 4), Vector2(10, -6))
			c.fill(INK)
			c.move(-9, -6)
			c.cubic(Vector2(-16, 4), Vector2(-12, 13.6), Vector2(0, 13.6))
			c.cubic(Vector2(12, 13.6), Vector2(16, 4), Vector2(9, -6))
			c.fill(Color("c46f3a"))
			c.ellipse(-6.4, 3, 2.2, 4.6, Color("e39a62"))
			c.ellipse(0, -7, 12, 4.4, INK)
			c.ellipse(0, -7, 10.8, 3.3, Color("f2b93c"))
			c.ellipse(-2, -7.8, 6, 1.5, Color("ffe08a"))
			for d: Array in [[-7, 7.0], [-1, 11.0], [5, 5.6]]:
				c.line([[d[0], -5], [d[0], -5 + d[1]]], 4.4, Color("f2b93c"))
				c.ellipse(d[0], -5 + d[1], 2.5, 2.8, Color("f2b93c"))
			c.line([[-7.6, -4], [-7.6, 0]], 1, Color("fff0b8"))
		"up_rest": # a clock that runs
			for layer: Array in [[1.3, INK], [0.0, Color("efe3cc")]]:
				c.ellipse(0, 1, 13 + layer[0], 13 + layer[0], layer[1])
			c.ring(0, 1, 11.6, 2.6, Color("ff8f45"))
			c.round_rect(Rect2(-3, -17, 6, 4.6), 1.4, INK)
			c.line([[0, 1], [0, -6.4]], 2.6, INK)
			c.line([[0, 1], [5.6, 4]], 2.6, INK)
			c.convex([[13, -13], [19, -8], [12, -5]], INK)
			c.convex([[13.4, -11.4], [17, -8.2], [12.8, -6.4]], Color("7fdc6a"))
		"rare_candy": # a blue sweet in a twisted wrapper
			for side: float in [-1.0, 1.0]:
				c.poly([[side * 7, 0], [side * 17.5, -8.5], [side * 14.5, -1], [side * 18, 7.5]], INK)
				c.poly([[side * 8, 0], [side * 15.8, -5.8], [side * 13, -0.6], [side * 16, 5]], Color("f2c6d8"))
			c.ellipse(0, 0, 10.6, 10.2, INK)
			c.ellipse(0, 0, 9.3, 8.9, Color("5b9be0"))
			c.move(-7.6, 4)
			c.quad(0, 0.5, 7.6, -4)
			c.stroke(3.4, Color("f6f2e6"))
			c.ellipse(-3.2, -4.2, 2.8, 1.9, Color("cfe6ff"))
		"memory_stone": # a moon in a cut stone
			c.glow(0, 0, 17, Color("9fd8ff"), 0.35)
			for s: Array in [[1.0, INK], [0.87, Color("4a86c4")]]:
				c.convex([[0, -15], [10, -9], [13, 2], [6, 13], [-6, 13], [-13, 2], [-10, -9]].map(func(p: Array) -> Vector2: return Vector2(p[0], p[1]) * s[0]), s[1])
			c.convex([[0, -13], [-8.7, -7.8], [-5, -4], [0, -6]], Color("dff4ff"))
			c.convex([[-8.7, -7.8], [-11.3, 1.7], [-7, 2], [-5, -4]], Color("a8dcf8"))
			c.convex([[-11.3, 1.7], [-5.2, 11.3], [-3.4, 7], [-7, 2]], Color("6fb0e2"))
			c.convex([[5.2, 11.3], [11.3, 1.7], [7, 2], [3.4, 7]], Color("356aa4"))
			c.ellipse(0, 0.6, 5.6, 6.2, Color("8fcaf2"))
			c.ellipse(-0.4, 0.6, 4.2, 4.6, Color("fdf6d8"))
			c.ellipse(1.6, -0.4, 3.4, 3.8, Color("8fcaf2"))
		"shrine":
			c.ellipse(0, 13, 16, 4.4, INK)
			c.ellipse(0, 12.4, 14.6, 3.2, Color("8fa3a6"))
			c.ellipse(0, -1, 8, 8, Color("9fd8ff66"))
			c.ring(0, -1, 10.4, 6.6, INK)
			c.ring(0, -1, 10.4, 4.2, Color("a3b6b8"))
			for i in 8:
				var out := Vector2.from_angle(i * TAU / 8 + 0.2)
				c.line([Vector2(0, -1) + out * 8.6, Vector2(0, -1) + out * 12.2], 0.9, INK)
			c.convex([[0, -18], [4, -13.4], [0, -9], [-4, -13.4]], INK)
			c.convex([[0, -16.4], [2.8, -13.4], [0, -10.4], [-2.8, -13.4]], Color("bfe6ff"))
		"up_hp":
			heart(c, 0, 1, 15, INK)
			heart(c, 0, 1, 13, Color("e0524a"))
			c.line([[0, -6], [0, 8]], 4, Color("fff2e6"))
			c.line([[-7, 1], [7, 1]], 4, Color("fff2e6"))
		"up_damage":
			for side: float in [-1.0, 1.0]:
				c.line([[side * 11, 11], [side * -9, -12]], 6, INK)
				c.line([[side * 11, 11], [side * -9, -12]], 3.6, Color("c3cec3"))
				c.line([[side * 3, 10], [side * 12, 3]], 5, INK)
				c.line([[side * 3, 10], [side * 12, 3]], 2.8, Color("c98a4b"))
		"up_defense":
			for s: Array in [[1.0, INK], [0.86, Color("4a7fa5")], [0.56, Color("9fc6e8")]]:
				var k: float = s[0]
				c.move(-13 * k, -12 * k)
				c.quad(0, -17 * k, 13 * k, -12 * k)
				c.quad(14 * k, 6 * k, 0, 16 * k)
				c.quad(-14 * k, 6 * k, -13 * k, -12 * k)
				c.fill(s[1])
		"up_speed": # a winged boot
			for s: Array in [[1.0, INK], [0.84, Color("e8a13c")]]:
				var k: float = s[0]
				c.poly([[-6 * k, -13 * k], [4 * k, -13 * k], [5 * k, 0], [14 * k, 5 * k], [15 * k, 12 * k], [-8 * k, 12 * k], [-8 * k, 0]], s[1])
			c.rect(-7, 8.4, 20.4, 2.8, Color("7a4a2a"))
			c.rect(-5, -11, 8.4, 3, Color("ffd88a"))
			for i in 3:
				c.poly([[-3, -4 + i * 4], [-16 + i * 2.4, -10 + i * 5], [-14 + i * 2.4, -4 + i * 5], [-4, 1 + i * 3]], INK)
				c.poly([[-4, -3.4 + i * 4], [-14.4 + i * 2.4, -8 + i * 5], [-13 + i * 2.4, -4.8 + i * 5], [-5, 0 + i * 3]], Color("eef4f4"))
		"keys": # the four face buttons
			for at: Array in [[0, -9, Color("6fc4ee")], [-9, 0, Color("7fdc6a")], [9, 0, Color("e0524a")], [0, 9, Color("ffdf8f")]]:
				c.ellipse(at[0], at[1], 6.4, 6.4, INK)
				c.ellipse(at[0], at[1], 5, 5, at[2])
				c.ellipse(at[0] - 1.4, at[1] - 1.6, 1.9, 1.5, at[2].lightened(0.5))
		"up_regen":
			heart(c, -3, 2, 12, INK)
			heart(c, -3, 2, 10, Color("7fdc6a"))
			for at: Array in [[12, 2, 4.6], [6, 12, 3.2]]:
				c.line([[at[0], at[1] - at[2]], [at[0], at[1] + at[2]]], 2.6, Color("d5f6b0"))
				c.line([[at[0] - at[2], at[1]], [at[0] + at[2], at[1]]], 2.6, Color("d5f6b0"))
		"up_exp":
			for s: Array in [[16.0, INK], [13.6, Color("6fc4ee")], [8.0, Color("d5f1ff")]]:
				var star := []
				for i in 10:
					star.append(Vector2.from_angle(-PI / 2 + i * PI / 5) * s[0] * (1.0 if i % 2 == 0 else 0.46) + Vector2(0, 1))
				c.poly(star, s[1])
		"up_coins":
			for at: Array in [[-6, 8], [6, 8], [-6, 3], [6, 3], [0, -6]]:
				c.ellipse(at[0], at[1], 8.6, 5.4, INK)
				c.ellipse(at[0], at[1] - 0.6, 7.4, 4.2, Color("c9973e"))
				c.ellipse(at[0], at[1] - 1.4, 6.6, 3.2, Color("f2cf5c"))
		"up_rare":
			c.poly([[-13, -4], [-7, -12], [7, -12], [13, -4], [0, 14]], INK)
			c.poly([[-11, -4], [-6, -10.4], [6, -10.4], [11, -4], [0, 11.6]], Color("9a86d0"))
			c.poly([[-11, -4], [-6, -10.4], [-3, -4]], Color("c8baf0"))
			c.poly([[-3, -4], [3, -4], [0, 11.6]], Color("c8baf0"))
			c.poly([[-6, -10.4], [6, -10.4], [3, -4], [-3, -4]], Color("e6dcff"))
		"market":
			c.rect(-13, 2, 26, 12, INK)
			c.rect(-11.8, 3.2, 23.6, 9.6, Color("a5805a"))
			for side: float in [-12.0, 12.0]:
				c.line([[side, 3], [side, -8]], 2.6, INK)
			c.rect(-16, -14, 32, 9, INK)
			for k in 5:
				c.rect(-15 + k * 6, -13, 6, 7, Color("c8372f") if k % 2 == 0 else Color("efe3cc"))
			c.ellipse(0, 8, 4.4, 4.4, INK)
			c.ellipse(0, 8, 3.4, 3.4, Color("f2cf5c"))
		"nursery":
			c.poly([[-18, -1], [-10, -15], [10, -15], [18, -1]], INK)
			c.poly([[-16, -2], [-9.4, -13.8], [9.4, -13.8], [16, -2]], Color("d97b9a"))
			c.rect(-13, -2, 26, 15, INK)
			c.rect(-11.8, -2, 23.6, 13.8, Color("6a4d36"))
			c.ellipse(0, 11, 10, 4, Color("e2b750"))
			egg(c, 0, 11, 0.62, [Color("f4e0c0"), Color("e88aa8"), Color.WHITE])
		"house":
			c.rect(-12, -3, 24, 16, INK)
			c.rect(-11, -2, 22, 14, Color("98744e"))
			c.poly([[-17, -1], [-8, -15], [8, -15], [17, -1]], INK)
			c.poly([[-15, -2], [-7.4, -14], [7.4, -14], [15, -2]], Color("9c553c"))
			c.rect(-3, 3, 6, 9, Color("4a3524"))
		"home":
			c.poly([[-17, 13], [-2, -16], [2, -16], [17, 13]], INK)
			c.poly([[-14.6, 12], [0, -14], [14.6, 12]], Color("8a6a48"))
			for k in 5:
				c.line([[-11 + k * 5.5, 12], [(k - 2) * 1.2, -13]], 1.6, Color("b89468"))
			c.poly([[-5, 12.4], [0, -3], [5, 12.4]], Color("20160f"))

		"stew", "make_stew":
			bowl(c, 0, 3, 1.05, "stew")
			for s: float in [-5.0, 1.0, 7.0]:
				c.move(s, -7)
				c.quad(s - 4, -11, s, -14)
				c.quad(s + 3, -17, s, -20)
				c.stroke(1.6, Color(0.94, 0.89, 0.8, 0.55))
		"trap", "make_trap": # a loop of string on a bent stick, held down by stones
			c.move(-11, 10)
			c.quad(-15, -14, 3, -13)
			c.stroke(4.4, INK)
			c.stroke(2.8, Color("a5805a"))
			c.line([[3, -13], [4, -3]], 2.4, INK)
			c.line([[3, -13], [4, -3]], 1.3, Color("f6f2e6"))
			c.ring(4.4, 3.4, 7.2, 3.2, INK)
			c.ring(4.4, 3.4, 7.2, 1.7, Color("f6f2e6"))
			for s: Array in [[-11, 10.4, 5.4], [12, 11, 4.6], [4, 12, 4.2]]:
				c.ellipse(s[0], s[1], s[2], s[2] * 0.76, INK)
				c.ellipse(s[0], s[1], s[2] - 1.1, s[2] * 0.76 - 1, Color("8b9890"))
				c.ellipse(s[0] - 0.8, s[1] - 1, s[2] * 0.45, s[2] * 0.26, Color("b9c3b8"))
		"design_fence", "build_fence", "cancel_fence":
			for rail: float in [-4.0, 6.0]:
				c.line([[-16, rail + 1], [16, rail - 1]], 5, INK)
				c.line([[-16, rail + 1], [16, rail - 1]], 3.2, Color("a5805a"))
			for k in 4:
				var at := -12.0 + k * 8
				c.poly([[at - 3.4, 14], [at - 3.4, -9], [at, -15], [at + 3.4, -9], [at + 3.4, 14]], INK)
				c.poly([[at - 2.2, 12.8], [at - 2.2, -8.4], [at, -12.6], [at + 2.2, -8.4], [at + 2.2, 12.8]], Color("8a6a48") if k % 2 else Color("9a7852"))
			if id == "design_fence":
				_pencil(c)
			elif id == "cancel_fence":
				_cross(c)
		"ration", "make_ration":
			c.ellipse(0, 5, 14, 11, INK)
			c.ellipse(0, 5, 12.6, 9.6, Color("4d6f7a"))
			c.ellipse(-3, 2.4, 7, 5, Color("6d919b"))
			for side: float in [-1.0, 1.0]:
				c.poly([[side * 10, -13], [0, -4], [side * 7, -2]], INK)
				c.poly([[side * 8.4, -10.8], [side * 1.4, -4.4], [side * 6, -3]], Color("6d919b"))
			c.line([[-4.6, -3], [4.6, -3]], 2.6, Color("c98a4b"))
		"board":
			for s: float in [-9.0, 9.0]:
				c.line([[s, 15], [s, -12], [s * 1.3, -17]], 4, INK)
				c.line([[s, 15], [s, -12], [s * 1.3, -17]], 2.6, Color("7a5c3e"))
				leaf(c, s * 1.3, -16, s * 0.6, -3, Color("5da862"))
				leaf(c, s * 1.3, -15, -s * 0.5, -4, Color("4f8a4a"))
			c.poly([[-16, -11], [-4, -12], [5, -10], [16, -12], [14.6, 1], [16, 6], [3, 9], [-14, 7]], INK)
			c.poly([[-14.6, -9.8], [-4, -10.8], [5, -8.8], [14.6, -10.6], [13.4, 1], [14.4, 5], [3, 7.8], [-12.8, 6]], Color("a07a51"))
			for s: float in [-6.5, 6.5]:
				c.rect(s - 4, -8, 8, 11, Color("efe3cc"))
				c.line([[s - 2, -3], [s + 2, -3]], 1, Color("8a7a62"))
				c.ellipse(s, -7, 1.3, 1.3, Color("c8372f"))
		"pot":
			c.move(-10, -3)
			c.quad(0, -22, 10, -3)
			c.stroke(2, Color("8a9693"))
			c.ellipse(0, 4, 14, 11, INK)
			c.ellipse(0, 4, 12.6, 9.6, Color("4c5755"))
			c.ellipse(-4, 3, 5, 5, Color("66736f"))
			c.ellipse(0, -3, 13, 4.6, INK)
			c.ellipse(0, -3.4, 11.4, 3.4, Color("7a4a2a"))
			c.ellipse(-3, -3.8, 2.4, 1.1, Color("d08a4a"))
		"bowl", "make_bowl":
			bowl(c, 0, 0, 1.05, "")
	c.restore()
