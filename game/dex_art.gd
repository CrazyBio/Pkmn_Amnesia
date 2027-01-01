extends RefCounted
## The Pokédex in code, with its middle at 0, 0: about 130 wide and 170 high when it is open.

const PEN := preload("res://game/pen.gd")
const INK := Color("17110f")
const RED := Color("c8372f")
const DARK := Color("8f1f27")
const LIGHT := Color("e8655a")


## `open` swings the lid up, `on` lights the screen, `dust` lies on it until you wipe it off. All 0 to 1.
static func draw(c: PEN, open: float, on: float, now: float, dust := 0.0) -> void:
	# The lower half, with the screen
	c.round_rect(Rect2(-58, -52, 116, 142), 12, INK)
	c.round_rect(Rect2(-55, -49, 110, 136), 10, DARK)
	c.round_rect(Rect2(-55, -49, 110, 130), 10, RED)
	c.round_rect(Rect2(-46, -36, 92, 66), 6, INK)
	c.round_rect(Rect2(-43, -33, 86, 60), 4, Color("142a30").lerp(Color("8fe3e0"), on))
	if on > 0:
		_screen(c, on, now)
	c.ellipse(-36, 52, 11, 11, INK)
	c.ellipse(-36, 51, 9, 9, Color("2a302d"))
	c.ellipse(-38, 48, 3, 2, Color("66736f"))
	for i in 2:
		c.round_rect(Rect2(-14 + i * 24, 40, 20, 7), 3, INK)
		c.round_rect(Rect2(-13 + i * 24, 41, 18, 5), 2, [Color("3f8fd0"), Color("7fb556")][i])
	c.rect(36, 46, 7, 22, INK)
	c.rect(29, 53, 21, 8, INK)
	c.rect(37.4, 47.4, 4.2, 19.2, Color("66736f"))
	c.rect(30.4, 54.4, 18.2, 5.2, Color("66736f"))
	c.round_rect(Rect2(-14, 56, 36, 16), 3, INK)
	c.round_rect(Rect2(-12.6, 57.4, 33.2, 13.2), 2, Color("5f9a48"))
	# The lid: closed it covers the screen, open it stands above it
	var high := cos(open * PI) # 1 closed, -1 open
	var hinge := -50.0
	var far := hinge + 132 * high if high > 0 else hinge + 46 * high
	var top := minf(hinge, far)
	var tall := maxf(absf(far - hinge), 5)
	c.round_rect(Rect2(-58, top - 2, 116, tall + 4), minf(12, tall / 2), INK)
	c.round_rect(Rect2(-55, top + 1, 110, maxf(tall - 2, 2)), minf(10, tall / 2), RED if high > 0 else DARK.lerp(RED, 0.5))
	if tall > 30:
		var k := minf(tall / 132, 1)
		if high > 0:
			c.line([[-52, top + tall * 0.34], [-8, top + tall * 0.34], [8, top + tall * 0.24], [52, top + tall * 0.24]], 2.4, DARK)
			c.line([[-50, top + 5], [50, top + 5]], 2.4, LIGHT)
			c.poly([[-10, top + tall * 0.55], [12, top + tall * 0.62], [-10, top + tall * 0.69]], Color("e0b455"))
		var y := top + (22 * k if high > 0 else 21.0)
		c.ellipse(-34, y, 14, 14 * (k if high > 0 else 1.0), INK)
		c.ellipse(-34, y, 12, 12 * (k if high > 0 else 1.0), Color("efe3cc"))
		c.ellipse(-34, y, 9.4, 9.4 * (k if high > 0 else 1.0), Color("2f9ac0").lerp(Color("9be3ff"), 0.5 + 0.5 * sin(now * 4)))
		c.ellipse(-37, y - 3, 3, 2.4, Color.WHITE)
		for i in 3:
			c.ellipse(-10 + i * 12, y - 6, 4, 4 * (k if high > 0 else 1.0), INK)
			c.ellipse(-10 + i * 12, y - 6, 2.8, 2.8 * (k if high > 0 else 1.0), [Color("ff6a4a"), Color("f2d25c"), Color("7fdc6a")][i] if int(now * 3) % 3 == i else [Color("8f1f27"), Color("8a6a2c"), Color("3b6b3f")][i])
	if dust > 0:
		for i in 26:
			var p := Vector2(-50 + i * 37 % 100, -44 + i * 53 % 124)
			c.ellipse(p.x, p.y, 13 + i % 4 * 4, 8 + i % 3 * 3, Color(Color("8a8474"), 0.34 * dust))


## What it shows: a ball of light, and rows of places that are still empty.
static func _screen(c: PEN, on: float, now: float) -> void:
	var line := Color(Color("2a6a74"), on)
	for row in 2:
		for k in 4:
			var at := Vector2(-31 + k * 20.6, -18 + row * 27)
			c.round_rect(Rect2(at.x - 8, at.y - 10, 16, 20), 3, Color(Color("5fb9c0"), on))
			if (k + row * 4) == 1: # the one you know
				c.ellipse(at.x, at.y + 2, 5, 4.6, line)
				c.poly([[at.x - 5, at.y], [at.x - 6, at.y - 8], [at.x - 1, at.y - 2]], line)
				c.poly([[at.x + 5, at.y], [at.x + 6, at.y - 8], [at.x + 1, at.y - 2]], line)
				continue
			c.move(at.x - 3, at.y - 3)
			c.quad(at.x - 2, at.y - 8, at.x + 2, at.y - 6)
			c.quad(at.x + 5, at.y - 2, at.x, at.y + 1)
			c.stroke(2, line)
			c.ellipse(at.x, at.y + 5, 1.4, 1.4, line)
	var scan := fposmod(now * 26, 60)
	c.rect(-43, -33 + scan, 86, 2, Color(1, 1, 1, 0.3 * on))


## The small one on buttons and in lists.
static func icon(c: PEN) -> void:
	c.round_rect(Rect2(-12, -15, 24, 30), 4, INK)
	c.round_rect(Rect2(-10.6, -13.6, 21.2, 27.2), 3, RED)
	c.ellipse(-5, -8, 4, 4, Color("efe3cc"))
	c.ellipse(-5, -8, 2.8, 2.8, Color("3f8fd0"))
	c.rect(-8, -1, 16, 10, INK)
	c.rect(-7, 0, 14, 8, Color("8fe3e0"))
