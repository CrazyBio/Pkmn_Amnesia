extends Node2D
## The end of the cave cutscene: what you see when the dust settles, on the top screen. `hand` is the bottom screen.

const PEN := preload("res://game/pen.gd")
const RAND := preload("res://game/rand.gd")
const SHEET := preload("res://game/sheet.gd")
const FIG := preload("res://game/figures.gd")
const TRAINER := preload("res://game/trainer.gd")
const HANDS := preload("res://game/hands.gd")
const CAVE := preload("res://game/cave.gd")
const LAND := preload("res://game/land_art.gd")
const DEX_ART := preload("res://game/dex_art.gd")
const LYING := Vector2(414, 262) # where the red light blinks
const MIDDLE := Vector2(320, 172) # where it goes down
## From the way in to the depths: how wide, how high, the rock, its lit edge.
const RINGS := [
	[420.0, 262.0, Color("141c1d"), Color("3b4a48")],
	[322.0, 206.0, Color("1a282b"), Color("41585a")],
	[236.0, 152.0, Color("1b3036"), Color("3f6268")],
	[164.0, 106.0, Color("16303a"), Color("356570")],
	[104.0, 68.0, Color("0f2833"), Color("2c5c6a")],
	[58.0, 39.0, Color("081a24"), Color("1f4a58")],
]
const CRYSTALS := [[96, 262, 1.5, 0.3], [548, 240, 1.7, -0.35], [186, 92, 1.0, 2.8], [472, 98, 0.9, 3.5], [232, 232, 0.7, 0.2], [404, 226, 0.75, -0.2], [272, 134, 0.42, 2.9], [372, 196, 0.4, 0.1]]

var t := 0.0
var now := 0.0
var _stage := Node2D.new()
var _find: Node2D # what you picked up, close by


func _ready() -> void:
	add_child(_stage)
	_stage.add_child(SHEET.make(_rock))
	_stage.add_child(SHEET.make(_shine, true, true))
	_stage.add_child(SHEET.make(_you, true))
	_find = SHEET.make(_found, true)
	add_child(_find)


func show_moment(seconds: float, clock: float, key := "deep") -> void:
	t = seconds
	now = clock
	_find.visible = key == "dex"
	var middle := LYING if _find.visible else MIDDLE
	var zoom := 2.6 if _find.visible else 1.0 + FIG.ease_io(t / 14) * 0.16
	_stage.scale = Vector2(zoom, zoom)
	_stage.position = middle * (1 - zoom)
	_stage.modulate = Color(0.34, 0.38, 0.42) if _find.visible else Color.WHITE


## The Pokédex in front of the dark: dusty at first, then it opens and lights up.
func _found(c: PEN) -> void:
	var open := FIG.ease_io((t - CAVE.OPENS_AT) / 1.1)
	c.glow(320, 176, 250, Color("3aa7b4"), 0.5 * open)
	c.glow(320, 176, 190, Color("ff6a4a"), 0.3 * (1 - open) * (0.75 + 0.25 * sin(now * 5)))
	c.save()
	c.translate(320, 184 + sin(now * 1.6) * 3 + (1 - FIG.ease_io(t / 1.2)) * 90)
	c.rotate(-0.06 * (1 - open))
	c.scale(1.5, 1.5)
	DEX_ART.draw(c, open, smoothstep(0.8, 1.0, open), now, 1 - FIG.ease_io((t - 1.2) / 2.2))
	c.restore()


## The ragged edge of one hole after the other.
func _edge(ring: int) -> Array:
	var r := RAND.new(ring * 13 + 7)
	var out := []
	for i in 44:
		var a := i / 44.0 * TAU
		var rough := 1 + (r.next() - 0.5) * 0.16
		var flat := 0.82 if sin(a) > 0.35 else 1.0 # the floor
		out.append(MIDDLE + Vector2(sin(ring * 1.3) * 7, ring * 5) + Vector2(cos(a) * RINGS[ring][0], sin(a) * RINGS[ring][1] * flat) * rough)
	return out


func _rock(c: PEN) -> void:
	c.rect(-60, -60, 760, 480, Color("0c1213"))
	for ring in RINGS.size():
		var edge := _edge(ring)
		c.line(edge + [edge[0], edge[1]], 9.0 - ring, RINGS[ring][3])
		c.poly(edge, RINGS[ring][2])
		var r := RAND.new(ring + 40)
		var size := 1 - ring * 0.14
		for i in 9 if ring < 5 else 0: # teeth from the roof
			var a := -PI * (0.16 + 0.68 * (i + r.next() * 0.6) / 9)
			var at: Vector2 = MIDDLE + Vector2(sin(ring * 1.3) * 7, ring * 5) + Vector2(cos(a) * RINGS[ring][0], sin(a) * RINGS[ring][1]) * 0.99
			var long := (16 + r.next() * 34) * size
			c.poly([at + Vector2(-7, -6) * size, at + Vector2(7, -6) * size, at + Vector2(r.next() * 3, long)], RINGS[ring][3].darkened(0.35))
			c.line([at + Vector2(-5, -4) * size, at + Vector2(0, long * 0.9)], 1.4 * size, RINGS[ring][3].lightened(0.12))
		for i in 7 if ring < 4 else 0: # and stones on the floor
			var k := r.next() * 2 - 1
			LAND.rock(c, MIDDLE.x + k * RINGS[ring][0] * 0.62, MIDDLE.y + ring * 5 + RINGS[ring][1] * 0.72, (5 + r.next() * 9) * size)
	c.poly([[214, 400], [426, 400], [352, 208], [326, 190], [306, 190], [292, 208]], Color(Color("3a5458"), 0.4)) # the way down
	for i in 7:
		var k := i / 7.0
		var y := lerpf(346, 200, sqrt(k))
		c.line([[320 - lerpf(84, 16, sqrt(k)), y], [320 + lerpf(84, 16, sqrt(k)), y]], 3 - k * 2, Color(Color("0a1719"), 0.6))
	for one: Array in CRYSTALS:
		c.save()
		c.translate(one[0], one[1])
		c.rotate(one[3])
		c.scale(one[2], one[2])
		for s: Array in [[-9, 18, -0.4], [9, 21, 0.35], [0, 32, 0]]:
			c.poly([[s[0] - 5, 2], [s[0] - 5 + s[2] * 10, -s[1] * 0.7], [s[0] + s[2] * 14, -s[1]], [s[0] + 5 + s[2] * 10, -s[1] * 0.7], [s[0] + 5, 2]], Color("0b2a33"))
			c.poly([[s[0] - 3.6, 1], [s[0] - 3.6 + s[2] * 10, -s[1] * 0.7], [s[0] + s[2] * 14, -s[1] + 2], [s[0] + 3.6 + s[2] * 10, -s[1] * 0.7], [s[0] + 3.6, 1]], Color("4aa3ad"))
			c.poly([[s[0] - 3.6, 1], [s[0] - 3.6 + s[2] * 10, -s[1] * 0.7], [s[0] + s[2] * 14, -s[1] + 2], [s[0], 1]], Color("9be3e0"))
		c.restore()


func _shine(c: PEN) -> void:
	for i in CRYSTALS.size():
		var one: Array = CRYSTALS[i]
		c.glow(one[0], one[1] - 10, 74 * one[2], Color("2f9aa6"), (0.34 + 0.1 * sin(now * 1.3 + i * 2)) * FIG.ease_io((t - i * 0.35) / 2))
	for i in 26: # dust in the air
		var x := fposmod(i * 97.0 + now * (5 + i % 4 * 2), 680) - 20
		var y := 60 + fposmod(i * 53.0 - now * (3 + i % 3), 250)
		c.ellipse(x, y, 1.2 + i % 3 * 0.4, 1.2 + i % 3 * 0.4, Color(0.6, 0.72, 0.7, 0.16 + 0.1 * sin(now + i)))


func _you(c: PEN) -> void:
	if _find.visible:
		return
	if t > CAVE.BLINKS_AT - 1: # half under the stones
		c.save()
		c.translate(LYING.x, LYING.y)
		c.rotate(0.5)
		c.scale(0.1, 0.1)
		DEX_ART.draw(c, 0, 0, now, 0.4)
		c.restore()
		LAND.rock(c, LYING.x + 9, LYING.y + 7, 6)
		LAND.rock(c, LYING.x - 9, LYING.y + 8, 5)
		if t > CAVE.BLINKS_AT and fposmod(t, 1.0) < 0.55:
			c.glow(LYING.x - 3, LYING.y - 5, 46, Color("ff3b2a"), 0.9)
			c.ellipse(LYING.x - 3, LYING.y - 5, 2.4, 2.4, Color("ffd0c0"))
	if t > 8.2: # far below, something looks back
		FIG.eyes(c, MIDDLE.x + 4, MIDDLE.y + 24, 0.5, 0.0 if fposmod(t, 3.7) < 0.14 else FIG.ease_io((t - 8.2) * 1.6))
	c.ellipse(322, 297, 32, 9, Color(0.01, 0.03, 0.04, 0.55))
	c.save()
	c.translate(320, 298)
	c.scale(2.3, 2.3)
	TRAINER.draw(c, TRAINER.View.BACK, Vector2.UP, 0, 0, now)
	c.restore()


# --- The bottom screen ---

## Your hand on the rock, the rock giving way, and then the dark with the crystals in it.
static func hand(c: PEN, cave: CAVE, now: float) -> void:
	c.rect(0, 0, 412, 360, Color("0a1416"))
	if cave.key() == "dex": # it lies in your hand
		var open := FIG.ease_io((cave.t - CAVE.OPENS_AT) / 1.1)
		c.glow(206, 170, 230, Color("3aa7b4"), 0.45 * open)
		HANDS._hand(c, 206, 300, 0.0, 1, 0.9, 0.3, true)
		c.save()
		c.translate(206, 196 - (1 - FIG.ease_io(cave.t / 1.2)) * 60)
		c.rotate(0.05 * sin(now * 1.1))
		DEX_ART.draw(c, open, smoothstep(0.8, 1.0, open), now, 1 - FIG.ease_io((cave.t - 1.2) / 2.2))
		c.restore()
		var wipe := clampf((cave.t - 1.0) / 2.6, 0, 1)
		if wipe > 0 and wipe < 1: # the other hand wipes it clean
			HANDS._hand(c, 250 + sin(wipe * PI * 4) * 62, 196 + (1 - sin(wipe * PI)) * 200, -0.35, 1, 0.9, 0.3, false)
		return
	var fallen := cave.fallen()
	var shake := Vector2(sin(now * 61), sin(now * 47 + 1)) * cave.shaking() * 5
	var r := RAND.new(3)
	if cave.key() == "deep":
		for i in 5:
			var x: float = [70.0, 158.0, 236.0, 318.0, 368.0][i]
			var y: float = [250.0, 150.0, 214.0, 120.0, 268.0][i]
			var on := FIG.ease_io((cave.t - 1 - i * 0.6) / 2)
			c.glow(x, y, 74, Color("2f9aa6"), 0.42 * on * (0.85 + 0.15 * sin(now * 1.4 + i)))
			for k in 5:
				c.ellipse(x - 34 + k * 17, y + 13 + k % 2 * 5, 17, 9, Color(Color("16282d"), on))
				c.ellipse(x - 36 + k * 17, y + 10 + k % 2 * 5, 11, 4, Color(Color("2a474d"), on))
			for s: Array in [[-10, 20], [9, 26], [0, 38]]:
				c.poly([[x + s[0] - 6, y + 8], [x + s[0] * 1.4 - 4, y - s[1] * 0.6], [x + s[0] * 1.5, y - s[1]], [x + s[0] * 1.4 + 5, y - s[1] * 0.6], [x + s[0] + 6, y + 8]], Color(Color("5fb9c0"), on))
				c.poly([[x + s[0] - 6, y + 8], [x + s[0] * 1.4 - 4, y - s[1] * 0.6], [x + s[0] * 1.5, y - s[1]], [x + s[0], y + 8]], Color(Color("a9ece8"), on))
		return
	c.save()
	c.translate(shake.x, shake.y)
	for i in 30: # the wall, slab by slab; each one falls when its time comes
		var spot := Vector2(i % 5 * 92 - 4, i / 5 * 68 - 12) + Vector2(r.next() * 18, r.next() * 12)
		var late := absf(spot.x + 40 - 206) / 420 + r.next() * 0.25
		var q := clampf((fallen * 1.6 - late) / 0.6, 0, 1)
		var tone: Color = [Color("56645f"), Color("4b5955"), Color("616f69")][i % 3]
		if q >= 1:
			continue
		var p := spot + Vector2((spot.x - 170) * 0.2 * q, q * q * 460)
		c.poly([p + Vector2(-6, -4), p + Vector2(62, -12), p + Vector2(102, 10), p + Vector2(96, 66), p + Vector2(38, 82), p + Vector2(-8, 62)], Color("18211f"))
		c.poly([p + Vector2(-3, -1), p + Vector2(61, -8.6), p + Vector2(98.6, 11.6), p + Vector2(93, 63.6), p + Vector2(38, 78.6), p + Vector2(-5, 60)], tone)
		c.poly([p + Vector2(-3, -1), p + Vector2(61, -8.6), p + Vector2(44, 12), p + Vector2(8, 16)], tone.lightened(0.2))
	if fallen < 0.25:
		var wide := 5.0 + 9 * cave.shaking()
		var crack := [Vector2(196, 372), Vector2(214, 300), Vector2(190, 240), Vector2(218, 180), Vector2(200, 120), Vector2(226, 62), Vector2(210, -12)]
		c.line(crack, wide + 6, Color("18211f"))
		c.line(crack, wide, Color("050a0b"))
		c.line(crack, 2.4, Color("6fb2b0"))
		for i in 5:
			var side := 1 if i % 2 else -1
			var from: Vector2 = crack[i + 1]
			c.line([from, from + Vector2(side * 34, -14), from + Vector2(side * 56, 4)], 3 + 4 * cave.shaking(), Color("111918"))
	c.restore()
	var gone := FIG.ease_io((cave.t - 0.6) / 1.1) if cave.key() == "crumble" else 0.0
	var came := FIG.ease_io(cave.t / 1.4) if cave.key() == "touch" else 1.0
	if gone < 1:
		HANDS._hand(c, 262 + shake.x, 236 + (1 - came) * 260 + gone * 330, -0.14, 1, 0.98, 0.25, false)
	if fallen > 0:
		for i in 16:
			LAND.puff(c, r.next() * 412, 340 - r.next() * 260 * fallen, 80 + r.next() * 70, 0.26 * fallen * (1 - smoothstep(5.4, 6.8, cave.t)))
