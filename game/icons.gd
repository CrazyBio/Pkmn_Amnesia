extends RefCounted
## The icons on the bottom screen: the five menus and the parts of the day (owner, 0.19.0). Each has its middle at 0, 0
## and is about 32 units across.

const PEN := preload("res://game/pen.gd")
const INK := Color("17110f")
const BONE := Color("efe3cc")

static var _pictures := {}


## Draws one that is made only once.
static func stamp(c: PEN, id: String, x: float, y: float, size := 1.0) -> void:
	if not _pictures.has(id):
		var pen := PEN.new()
		draw(pen, id)
		_pictures[id] = pen.mesh()
	c.save()
	c.translate(x, y)
	c.scale(size, size)
	c.stamp(_pictures[id])
	c.restore()


static func draw(c: PEN, id: String) -> void:
	match id:
		"dex": # open, with its screen on the left and a list on the right
			c.round_rect(Rect2(-16, -13, 32, 27), 4, INK)
			c.round_rect(Rect2(-14.6, -11.6, 14.2, 24.2), 3, Color("d9443a"))
			c.round_rect(Rect2(0.6, -11.6, 14, 24.2), 3, Color("b5322b"))
			c.rect(-1, -12, 2, 25, INK)
			c.ellipse(-10.6, -7.6, 3, 3, BONE)
			c.ellipse(-10.6, -7.6, 2.2, 2.2, Color("5ab7ee"))
			c.ellipse(-11.2, -8.3, 0.8, 0.8, Color.WHITE)
			for i in 2:
				c.ellipse(-5.8 + i * 2.8, -8.6, 0.9, 0.9, [Color("ffdf8f"), Color("7fdc6a")][i])
			c.round_rect(Rect2(-13, -2.6, 11, 8.6), 1.4, INK)
			c.round_rect(Rect2(-12, -1.6, 9, 6.6), 0.8, Color("a5ecd0"))
			c.line([[-10.4, 3.2], [-8.4, 0.4], [-6.8, 2.2], [-4.6, -0.4]], 1, Color("2f6b57"))
			c.round_rect(Rect2(-12.6, 8, 4.6, 2.2), 1, INK)
			c.ellipse(-4.6, 9.2, 1.7, 1.7, INK)
			for i in 4:
				c.round_rect(Rect2(3, -8 + i * 4.8, 9.4 - i % 2 * 2.6, 2), 0.9, Color("ffd0c4"))
		"pokemon": # a Poké Ball
			c.ellipse(0, 0, 15.4, 15.4, INK)
			c.ellipse(0, 0, 13.8, 13.8, Color("f4efe2"))
			var top := []
			for i in 17:
				top.append(Vector2.from_angle(PI + i / 16.0 * PI) * 13.8)
			c.poly(top, Color("dc4238"))
			var shade := []
			for i in 9:
				shade.append(Vector2.from_angle(i / 8.0 * PI) * 13.8)
			for i in 9:
				shade.append(Vector2(0, -2.6) + Vector2.from_angle(PI - i / 8.0 * PI) * Vector2(13.6, 13.4))
			c.poly(shade, Color("cfc6b2"))
			c.ellipse(-6, -7.6, 3.6, 2.2, Color("f79183"))
			c.rect(-14, -1.6, 28, 3.2, INK)
			c.ellipse(0, 0, 5.4, 5.4, INK)
			c.ellipse(0, 0, 3.7, 3.7, BONE)
			c.ellipse(0, 0, 2, 2, Color("b9ad95"))
		"skills": # a star that goes up
			for s: Array in [[15.6, INK, 0.0], [12.6, Color("f2b53a"), 0.0], [7.6, Color("ffe39a"), -0.8]]:
				var star := []
				for i in 10:
					star.append(Vector2.from_angle(-PI / 2 + i * PI / 5) * s[0] * (1.0 if i % 2 == 0 else 0.5) + Vector2(-2, s[2]))
				c.poly(star, s[1])
			c.poly([[9, -3], [16.4, 6], [12.2, 6], [12.2, 14], [5.8, 14], [5.8, 6], [1.6, 6]], INK)
			c.poly([[9, -0.6], [13.4, 4.8], [10.8, 4.8], [10.8, 12.6], [7.2, 12.6], [7.2, 4.8], [4.6, 4.8]], Color("7fdc6a"))
		"bag": # a rucksack
			c.move(-5, -10)
			c.cubic(Vector2(-5, -17.5), Vector2(5, -17.5), Vector2(5, -10))
			c.stroke(3.2, INK)
			for side: float in [-1.0, 1.0]:
				c.round_rect(Rect2(side * 12.6 - 3.6, 0, 7.2, 11), 2.6, INK)
				c.round_rect(Rect2(side * 12.6 - 2.3, 1.3, 4.6, 8.4), 1.8, Color("9c6a3c"))
			c.round_rect(Rect2(-11.6, -11.6, 23.2, 26.4), 6.5, INK)
			c.round_rect(Rect2(-10.2, -10.2, 20.4, 23.6), 5.4, Color("c98a4b"))
			c.round_rect(Rect2(-10.2, -10.2, 6, 23.6), 4, Color("dba463"))
			c.round_rect(Rect2(-11, -10.6, 22, 12.4), 5.4, INK)
			c.round_rect(Rect2(-9.8, -9.6, 19.6, 10), 4.6, Color("b5502f"))
			c.round_rect(Rect2(-8.6, -8.6, 17, 2.4), 1.2, Color("dd7a50"))
			c.round_rect(Rect2(-3, -1.6, 6, 6.2), 1.4, INK)
			c.round_rect(Rect2(-1.8, -0.4, 3.6, 3.8), 0.8, Color("ffdf8f"))
			c.round_rect(Rect2(-7, 6, 14, 5.6), 1.8, Color("8f5a30"))
		"build": # a hammer over a board
			c.line([[-12, 13], [8, -7]], 7, INK)
			c.line([[-12, 13], [8, -7]], 4.4, Color("b07a48"))
			c.line([[-12.6, 12], [6, -6.6]], 1.4, Color("d9a870"))
			c.poly([[-5, -10.6], [4, -16], [16.4, -3.6], [11, 5.4]], INK)
			c.poly([[-2.8, -10], [4, -14], [14.4, -3.6], [10.6, 3]], Color("9fb0b0"))
			c.poly([[-2.8, -10], [4, -14], [6.6, -11.4], [0, -7.2]], Color("dfe8e4"))
			c.line([[3, -10.6], [11, -2.6]], 1.4, Color("c9d6d2"))
		"morning": # the sun comes over the land
			_rays(c, Vector2(0, 5), 9.4, 15.6, 7, PI, TAU, Color("ffb95c"))
			_half(c, Vector2(0, 5), 8.4, Color("ff9a4d"))
			_half(c, Vector2(0, 5), 5.6, Color("ffd07a"))
			c.round_rect(Rect2(-15, 5, 30, 2.8), 1.4, Color("8fc48a"))
			c.round_rect(Rect2(-9, 9.6, 18, 2.4), 1.2, Color("5d9a72"))
		"day":
			_rays(c, Vector2.ZERO, 9.6, 15.4, 8, 0, TAU * 7 / 8, Color("ffc84a"))
			c.ellipse(0, 0, 8, 8, Color("ffb52e"))
			c.ellipse(0, 0, 6.8, 6.8, Color("ffdf6e"))
			c.ellipse(-2, -2.2, 2.6, 2.2, Color("fff3c0"))
		"evening": # half a red sun in the water
			_half(c, Vector2(0, 3), 10.4, Color("c9473f"))
			_half(c, Vector2(0, 3), 7.8, Color("f0764a"))
			_half(c, Vector2(0, 3), 4.8, Color("ffb070"))
			for i in 3:
				c.round_rect(Rect2(-14 + i * 3.4, 4.4 + i * 3.8, 28 - i * 6.8, 2.2), 1.1, [Color("e8795a"), Color("a9558a"), Color("6c4d93")][i])
		"night": # the moon and two stars
			c.ellipse(-1, 0, 11.6, 11.6, Color("dfe6ff"))
			c.ellipse(4, -3.4, 9.4, 9.4, Color("13201e"))
			for one: Array in [[7.0, -6.0, 3.6], [11.6, 4.0, 2.4]]:
				var star := []
				for i in 8:
					star.append(Vector2(one[0], one[1]) + Vector2.from_angle(i * PI / 4 - PI / 2) * one[2] * (1.0 if i % 2 == 0 else 0.36))
				c.poly(star, Color("ffe9a8"))


static func _half(c: PEN, at: Vector2, r: float, color: Color) -> void:
	var out := []
	for i in 17:
		out.append(at + Vector2.from_angle(PI + i / 16.0 * PI) * r)
	c.poly(out, color)


static func _rays(c: PEN, at: Vector2, from: float, to: float, many: int, a: float, b: float, color: Color) -> void:
	for i in many:
		var way := Vector2.from_angle(lerpf(a, b, i / float(many - 1)))
		c.line([at + way * (from + 1.4), at + way * to], 2.6, color)
