extends RefCounted
## Bottom screen during the cutscene: the player's own hands. Cold grey-green first, warm once the fire burns.

const PEN := preload("res://game/pen.gd")
const RAND := preload("res://game/rand.gd")
const FIG := preload("res://game/figures.gd")
const W := 412.0
const H := 360.0
const STRIKES := [1.4, 3.8, 6.4]
const DROPS := [2.7, 5.5, 8.4] # when each armful of branches lands
const TRAINER := preload("res://game/trainer.gd")
const INK := TRAINER.INK
const COLD := Color(0.56, 0.72, 0.86) # the light before the fire
## Index, middle, ring and little finger: root, how far the tip leans, length and width. The thumb is on the left.
const FINGERS := [[-21.0, -14.0, -6.0, 47.0, 14.0], [-7.0, -20.0, -2.0, 55.0, 14.6], [7.6, -18.0, 4.0, 50.0, 14.0], [21.4, -10.0, 9.0, 38.0, 12.0]]


static func draw(c: PEN, key: String, t: float, now: float) -> void:
	match key:
		"wake":
			if t > 2.6:
				c.alpha = FIG.ease_io((t - 2.6) / 2)
				var stir := maxf(0, sin((t - 5.2) * 2.4)) * 0.16 if t > 5.2 else 0.0
				_hand(c, 215, 195, 0.5, 1, 0.82 + stir, 0, true)
				c.alpha = 1.0
		"rise":
			var push := FIG.ease_io((t - 4.6) / 1.4)
			var turn := sin(t * 1.1) * 0.03
			_hand(c, 122, 196 + push * 280, -0.16 + turn, 1, 0.96, 0, true)
			_hand(c, 290, 196 + push * 280, 0.16 - turn, -1, 0.96, 0, true)
			# The shape you leave in the leaves
			c.alpha = FIG.ease_io((t - 6) / 2)
			c.ellipse(206, 262, 60, 17, Color("07100e"))
			c.ellipse(196, 170, 34, 13, Color("07100e"))
			c.alpha = 1.0
		"wood":
			_wood(c, t)
		"spark":
			_spark(c, t)
		_:
			var flick := 1 + sin(now * 10) * 0.02
			c.glow(206, 400, 470 * flick, Color8(255, 122, 48), 0.85)
			FIG.fire(c, 206, 392, 3.5, now)
			var rub := sin(now * 1.4) * 4
			var warmth := FIG.ease_io(t / 5) if key == "warm" else 1.0
			_hand(c, 112, 206 + rub, 0.13, -1, 1 + sin(now * 1.1) * 0.02, warmth, false)
			_hand(c, 300, 206 + rub, -0.13, 1, 1 + sin(now * 1.1 + 1) * 0.02, warmth, false)


## One of your hands with its sleeve, fingers up. `flip` 1 has the thumb on the left. `open` 1 is stretched, less is bent.
## `warmth` 0 is cold moonlight, 1 firelight. You see the palm, or else the back.
static func _hand(c: PEN, x: float, y: float, turn: float, flip: float, open: float, warmth: float, palm: bool, thumbs := true) -> void:
	var lit := COLD.lerp(Color(1.0, 0.97, 0.92), warmth)
	var skin := TRAINER.SKIN * lit
	var shade := TRAINER.SKIN_DARK * lit
	var light := TRAINER.SKIN.lightened(0.35) * lit
	c.save()
	c.translate(x, y)
	c.scale(flip, 1)
	c.rotate(turn)
	_sleeve(c, lit)
	# Everything in ink first and a little wider, then the skin, so fingers stay apart where they touch.
	var wrist := [[-20, 0], [20, 0], [22, 44], [-21, 44]]
	c.poly([[-23, 0], [23, 0], [25, 46], [-24, 46]], INK)
	c.ellipse(0, 4, 33.6, 30.6, INK)
	var thumb := [Vector2(-17, 16), Vector2(-39, 0), Vector2(-47, -10 - 14 * open)]
	if thumbs: # a hand that holds something has it in front, see _grip
		c.line(thumb, 19.6, INK)
	var tips: Array[Vector2] = []
	for f: Array in FINGERS:
		var root := Vector2(f[0], f[1])
		var tip := root + Vector2(f[2], -f[3] * open)
		tips.append(tip)
		c.line([root + Vector2(0, 8), root.lerp(tip, 0.5) + Vector2(-f[2] * 0.12, 0), tip], f[4] + 5, INK)
	c.poly(wrist, skin)
	if thumbs:
		c.line(thumb, 14.8, skin)
	for i in 4:
		var f: Array = FINGERS[i]
		var root := Vector2(f[0], f[1])
		var tip := tips[i]
		var middle := root.lerp(tip, 0.5) + Vector2(-f[2] * 0.12, 0)
		c.line([root + Vector2(0, 8), middle, tip], f[4], skin)
		c.line([root + Vector2(f[4] * 0.3, 2), middle + Vector2(f[4] * 0.3, 0), tip + Vector2(f[4] * 0.26, 2)], f[4] * 0.26, shade)
		c.line([middle + Vector2(-f[4] * 0.24, 2), tip + Vector2(-f[4] * 0.2, 1)], 2.2, light)
	c.ellipse(0, 4, 31, 28, skin)
	if palm:
		c.ellipse(-15, 12, 13, 14, light.lerp(skin, 0.55)) # the ball of the thumb
		c.move(-22, -4)
		c.quad(-2, 2, -6, 29)
		c.stroke(1.8, shade)
		c.move(-20, -7)
		c.quad(4, 6, 24, 2)
		c.stroke(1.6, shade)
		c.move(-8, -12)
		c.quad(12, -4, 27, -9)
		c.stroke(1.6, shade)
		for i in 4:
			var root := Vector2(FINGERS[i][0], FINGERS[i][1])
			for k: float in [0.18, 0.58]:
				var at := root.lerp(tips[i], k)
				c.line([at - Vector2(4, 0), at + Vector2(4, 0.6)], 1.3, shade)
	else:
		for i in 4:
			var root := Vector2(FINGERS[i][0], FINGERS[i][1])
			c.move(root.x - 5, root.y + 5) # knuckles
			c.quad(root.x, root.y, root.x + 5, root.y + 5)
			c.stroke(1.7, shade)
			c.line([root + Vector2(0, 10), Vector2(root.x * 0.5, 24)], 1.2, skin.lerp(shade, 0.55))
			var joint := root.lerp(tips[i], 0.52)
			c.line([joint - Vector2(3.6, 0), joint + Vector2(3.6, 0)], 1.3, shade)
			var nail := tips[i] - Vector2(0, 1.6)
			c.ellipse(nail.x, nail.y, FINGERS[i][4] * 0.31, 5.2, shade)
			c.ellipse(nail.x, nail.y - 0.3, FINGERS[i][4] * 0.25, 4.4, light)
		if not thumbs:
			c.restore()
			return
		var nail: Vector2 = thumb[2] - Vector2(0.6, 1)
		c.ellipse(nail.x, nail.y, 4.6, 5.4, shade)
		c.ellipse(nail.x, nail.y - 0.3, 3.8, 4.5, light)
	c.restore()


## The torn blanket round your arm, with the green shirt under it.
static func _sleeve(c: PEN, lit: Color) -> void:
	c.poly([[-28, 34], [28, 34], [32, 66], [-32, 66]], INK)
	c.poly([[-25.6, 36], [25.6, 36], [30, 66], [-30, 66]], TRAINER.SHIRT * lit)
	c.line([[-25, 41], [25, 41]], 1.6, Color("27403c") * lit)
	var hem := [[-37, 48], [-27, 55], [-20, 49], [-10, 58], [-1, 50], [9, 57], [17, 49], [27, 56], [37, 47]]
	c.poly([[-40, 44], [-27, 51.4], [-20, 45], [-10, 54], [-1, 46], [9, 53], [17, 45], [27, 52], [40, 43], [61, 250], [-61, 250]], INK)
	c.poly(hem + [[58, 250], [-58, 250]], TRAINER.CLOTH * lit)
	c.poly([[27, 56], [37, 47], [58, 250], [34, 250]], TRAINER.CLOTH_DARK * lit)
	c.line([[-31, 58], [-43, 190]], 4, TRAINER.CLOTH_LIGHT * lit)
	for fold: Array in [[-14, 66, -19, 150], [4, 66, 6, 128], [17, 64, 24, 170]]:
		c.line([[fold[0], fold[1]], [fold[2], fold[3]]], 2, TRAINER.CLOTH_DARK * lit)
	# A mended tear
	c.line([[-12, 92], [8, 100]], 1.8, INK)
	for k in 4:
		c.line([[-9 + k * 5, 88 + k * 2], [-11 + k * 5, 98 + k * 2]], 1.6, TRAINER.CLOTH_LIGHT * lit)

## How visible the leaf litter behind the hands is. The litter itself never changes, so it is drawn only once.
static func litter_alpha(key: String, t: float) -> float:
	match key:
		"wake": return FIG.ease_io((t - 2.4) / 2)
		"rise": return 1.0
		"wood": return 0.55
	return 0.0


static func litter(c: PEN, count: int) -> void:
	var r := RAND.new(4)
	for i in count:
		c.save()
		var x := r.next() * W
		c.translate(x, r.next() * 359)
		c.rotate(r.next() * TAU)
		c.ellipse(0, 0, 17, 6, [Color("1a332c"), Color("2a3a2b"), Color("41372a"), Color("152824")][i % 4])
		c.line([[-15, 0], [15, 0]], 1, Color("0b1614"))
		c.restore()


static func _wood(c: PEN, t: float) -> void:
	var weight := sin(t * 5) * 1.5
	_hand(c, 92, 268 + weight, 0.7, 1, 0.92, 0, true)
	_hand(c, 320, 268 + weight, -0.7, -1, 0.92, 0, true)
	for i in 9:
		var landed := clampf((t - DROPS[i / 3] - i % 3 * 0.12) * 4, 0, 1)
		if landed <= 0:
			continue
		var y := 236 - i * 17 - (1 - landed) * 190 + weight
		var a := (-1 if i % 2 else 1) * (4 + i % 3 * 4)
		var tone: Color = [Color("6b5036"), Color("4f3a28"), Color("7d6143")][i % 3] * Color(0.86, 0.94, 0.94)
		var thick := 14 - i % 3 * 2
		var left := Vector2(44 + i % 3 * 12, y + a)
		var right := Vector2(372 - i % 4 * 12, y - a)
		var middle := Vector2(206, y)
		c.alpha = landed
		var twig := [Vector2(110 + i * 23, y + a * 0.4), Vector2(126 + i * 23, y - 17), Vector2(136 + i * 23, y - 22)]
		if i % 3 != 1:
			c.line(twig, 8.6, INK)
		c.line([left, middle, right], thick + 5, INK)
		if i % 3 != 1:
			c.line(twig, 4.4, tone)
		c.line([left, middle, right], thick, tone)
		c.line([left + Vector2(12, -3), middle + Vector2(20, -3), right + Vector2(-34, -2)], 2, Color("a08158"))
		c.line([left + Vector2(30, 3), middle + Vector2(-30, 3)], 1.6, tone.darkened(0.4))
		c.ellipse(left.x, left.y, thick * 0.36, thick * 0.5, Color("c69c6b")) # where it broke off
		c.ellipse(left.x, left.y, thick * 0.16, thick * 0.24, Color("8d6a47"))
	c.alpha = 1.0


static func _stone(c: PEN, points: Array, facet: Array, tone: Color) -> void:
	c.line(points + [points[0], points[1]], 6, INK)
	c.poly(points, tone)
	c.poly(facet, tone.lightened(0.28))
	c.line([facet[-1], points[-1]], 1.6, tone.darkened(0.3))


static func _spark(c: PEN, t: float) -> void:
	var lit := FIG.ease_io((t - 6.6) / 2)
	c.glow(206, 380, 440 * lit, Color8(255, 122, 48), 0.75)
	var hit := 0.0
	for s: float in STRIKES:
		hit = maxf(hit, clampf(1 - absf(t - s) * (3.5 if t < s else 6.0), 0, 1))
	var gap := lerpf(40, 2, hit * hit)
	var away := FIG.ease_io((t - 7.4) / 1.4) * 330
	c.save()
	c.translate(-away * 0.5, away)
	_hand(c, 104 - gap, 190, -0.55, -1, 0.72, lit, false, false)
	_stone(c, [Vector2(206 - gap, 120), Vector2(150 - gap, 98), Vector2(104 - gap, 134), Vector2(118 - gap, 184), Vector2(178 - gap, 188)],
		[Vector2(206 - gap, 120), Vector2(150 - gap, 98), Vector2(156 - gap, 146)], Color("76847d"))
	_grip(c, 104 - gap, 190, -0.55, -1, lit)
	c.restore()
	c.save()
	c.translate(away * 0.5, away)
	_hand(c, 308 + gap, 190, -0.55, 1, 0.72, lit, false, false)
	_stone(c, [Vector2(208 + gap, 112), Vector2(262 + gap, 104), Vector2(304 + gap, 146), Vector2(280 + gap, 188), Vector2(226 + gap, 180)],
		[Vector2(208 + gap, 112), Vector2(262 + gap, 104), Vector2(250 + gap, 150)], Color("5c6963"))
	_grip(c, 308 + gap, 190, -0.55, 1, lit)
	c.restore()
	for s: float in STRIKES:
		var q := (t - s) * 1.8
		if q > 0 and q < 1:
			c.glow(206, 130, 130 * (1 - q), Color8(255, 200, 120), 0.9)
			for j in 18:
				c.ellipse(206 + cos(j * 2.1) * q * 150, 130 + sin(j * 1.7) * q * 90 + q * q * 80, 3 * (1 - q), 3 * (1 - q), Color("ffcf87"))
	if lit > 0.5:
		FIG.fire(c, 206, 372, 3.4 * FIG.ease_io((t - 7.6) / 2), t)


## The thumb that holds a stone from this side, over it.
static func _grip(c: PEN, x: float, y: float, turn: float, flip: float, warmth: float) -> void:
	var lit := COLD.lerp(Color(1.0, 0.97, 0.92), warmth)
	c.save()
	c.translate(x, y)
	c.scale(flip, 1)
	c.rotate(turn)
	var thumb := [Vector2(-20, 14), Vector2(-34, -8), Vector2(-30, -34)]
	c.line(thumb, 19.6, INK)
	c.line(thumb, 14.8, TRAINER.SKIN * lit)
	c.line([thumb[1] + Vector2(4, 0), thumb[2] + Vector2(4, 4)], 3.4, TRAINER.SKIN_DARK * lit)
	c.ellipse(-30.4, -36, 4.6, 5.4, TRAINER.SKIN_DARK * lit)
	c.ellipse(-30.4, -36.4, 3.8, 4.5, TRAINER.SKIN.lightened(0.35) * lit)
	c.restore()