extends RefCounted
## Pictures of the mountain, the rock face with its cave, and what you build for yourself. Each is drawn with its foot
## at 0, 0, except the mountain, which is drawn in place.

const PEN := preload("res://game/pen.gd")
const MOUTHS := preload("res://game/mouths.gd")
const RAND := preload("res://game/rand.gd")
const KINDLE := preload("res://game/kindle.gd")
const ART := preload("res://game/item_art.gd")
const INK := ART.INK
const SHADE := Color(0.01, 0.04, 0.04, 0.45)


static func rock(c: PEN, x: float, y: float, s: float) -> void:
	c.ellipse(x + 1.5, y + s * 0.35, s * 1.25, s * 0.55, SHADE)
	c.poly([[x - s * 1.1, y + s * 0.35], [x - s * 0.9, y - s * 0.5], [x - s * 0.2, y - s], [x + s * 0.7, y - s * 0.7], [x + s * 1.1, y + s * 0.3], [x + s * 0.2, y + s * 0.6]], INK)
	c.poly([[x - s * 0.96, y + s * 0.28], [x - s * 0.78, y - s * 0.42], [x - s * 0.16, y - s * 0.86], [x + s * 0.6, y - s * 0.58], [x + s * 0.95, y + s * 0.24], [x + s * 0.18, y + s * 0.48]], Color("5d6b67"))
	c.poly([[x - s * 0.7, y - s * 0.38], [x - s * 0.14, y - s * 0.78], [x + s * 0.5, y - s * 0.54], [x - s * 0.05, y - s * 0.2]], Color("8b9b93"))


## The place where the apes mine. `look` as in mine.gd: 0 is whole, 4 has the crack, 5 is the cave.
static func face(c: PEN, look: int) -> void:
	if look >= 5:
		MOUTHS.draw(c)
		return
	for i in 5: # bare, struck rock
		var x: float = [-46, 46, -78, 78, -110][i]
		c.poly([[x - 13, -6], [x - 9, -30], [x + 5, -36], [x + 14, -18], [x + 11, -3]], Color("5b6d56"))
		c.poly([[x - 9, -30], [x + 5, -36], [x + 2, -20], [x - 7, -14]], Color("92a581"))
		c.line([[x - 4, -26], [x + 1, -18], [x - 3, -10]], 1.3, Color("1f2b25"))
		rock(c, x + 9, 2, 3)
	if look == 0:
		return
	var line := [Vector2(1, 0), Vector2(-5, -16), Vector2(4, -30), Vector2(-3, -46), Vector2(7, -61), Vector2(1, -78), Vector2(9, -94)]
	var far := line.slice(0, 2 + look + int(look == 4))
	c.line(far, 3.0 + look * 0.8, Color("131b1b"))
	for i in range(1, far.size() - 1):
		var side := 1 if i % 2 else -1
		c.line([far[i], far[i] + Vector2(side * (7 + look * 3), -6), far[i] + Vector2(side * (11 + look * 4), -2)], 1.8, Color("18211f"))
	if look == 4: # wide enough for a hand, with a cold light in it
		c.poly([[-7, 1], [-13, -16], [-4, -31], [-11, -46], [0, -62], [-3, -76], [7, -94], [10, -76], [14, -61], [5, -46], [12, -30], [4, -16], [9, 1]], Color("0a1011"))
		c.line([[0, -4], [-4, -16], [4, -30], [-3, -46], [7, -61], [3, -74]], 2.4, Color("6fb2b0"))


# --- Your own house ---

static func tent(c: PEN) -> void:
	c.ellipse(3, -2, 52, 13, SHADE)
	c.poly([[-49, 1], [-4, -72], [4, -72], [49, 1]], INK)
	c.poly([[-46.5, -0.4], [0, -70], [46.5, -0.4]], Color("6b4d33"))
	var r := RAND.new(5)
	for i in 21: # twigs from the ridge down
		var k := i / 20.0 * 2 - 1
		var foot := Vector2(k * 45, -1 - r.next() * 2)
		var top := Vector2(k * 3 + (r.next() - 0.5) * 3, -70 - r.next() * 9)
		c.line([foot, top], 3.8, Color("3f2d1f"))
		c.line([foot, top], 2.5, [Color("8a6a48"), Color("a08158"), Color("765637")][i % 3])
	for i in 60: # leaves stuck between them
		var y := -6 - r.next() * 50
		var x := (r.next() * 2 - 1) * (46 + y * 0.62)
		if absf(x) < 14 + y * 0.12:
			continue
		ART.leaf(c, x, y, (r.next() - 0.5) * 9, 4 + r.next() * 3, [Color("4f8f4a"), Color("6b7f3c"), Color("7c5b34")][i % 3])
	c.poly([[-14, 1], [-1, -45], [2, -45], [15, 1]], INK)
	c.poly([[-11.6, 0.4], [0.4, -42], [12.6, 0.4]], Color("20160f"))
	c.poly([[-11.6, 0.4], [0.4, -42], [-3.6, 0.4]], Color("8f6b47"))
	c.ellipse(4, -4, 6, 2.2, Color("b04a37")) # a corner of your blanket


static func table(c: PEN) -> void:
	c.ellipse(2, 0, 25, 7, SHADE)
	for x: float in [-18.0, 18.0]:
		c.line([[x, 2], [x, -16]], 5.4, INK)
		c.line([[x, 2], [x, -16]], 3.8, Color("6b4d33"))
	c.poly([[-24, -13], [24, -13], [21, -27], [-21, -27]], INK)
	c.poly([[-22, -15], [22, -15], [19.6, -25.6], [-19.6, -25.6]], Color("b58c60"))
	c.line([[-21, -18.6], [21, -18.6]], 0.9, Color("8a6440"))
	c.line([[-20, -22], [20, -22]], 0.9, Color("8a6440"))
	c.rect(-23, -14, 46, 4, INK)
	c.rect(-22, -13.4, 44, 2.6, Color("8f6b47"))
	c.line([[-13, -18], [-4, -26]], 3.4, INK) # a hammer
	c.line([[-13, -18], [-4, -26]], 2, Color("8a6a48"))
	c.line([[-8, -29], [-1, -23]], 6, INK)
	c.line([[-8, -29], [-1, -23]], 4.2, Color("87938a"))
	c.poly([[5, -18], [17, -20], [16, -23], [6, -21.6]], Color("c9d2c8")) # and a saw
	c.ellipse(5, -20, 2.8, 2.6, Color("9c553c"))


## A black pot on three legs, over embers of its own.
static func pot(c: PEN) -> void:
	c.ellipse(2, 0, 21, 7, SHADE)
	c.ellipse(0, 0, 13, 5, Color("2b1a14"))
	for e: Array in [[-6, 0, 3.4], [1, 1.4, 3.8], [6, -0.6, 3], [-1, -1.6, 2.8]]:
		c.ellipse(e[0], e[1], e[2], e[2] * 0.6, Color("d9482a"))
		c.ellipse(e[0], e[1] - 0.3, e[2] * 0.55, e[2] * 0.3, Color("ffb95c"))
	for leg: Array in [[-19, 3], [19, 3], [5, -7]]:
		c.line([[leg[0], leg[1]], [0, -50]], 4.4, INK)
		c.line([[leg[0], leg[1]], [0, -50]], 2.8, Color("8a6a48"))
	c.line([[-3.4, -47], [3.4, -45]], 3, Color("c69c6b"))
	c.line([[0, -46], [0, -32]], 1.6, INK)
	c.move(-10, -21)
	c.quad(0, -45, 10, -21)
	c.stroke(1.5, INK)
	c.ellipse(0, -14, 13.4, 11, INK)
	c.ellipse(0, -14, 12, 9.6, Color("3d4645"))
	c.ellipse(-4, -15, 5, 5, Color("566260"))
	c.ellipse(0, -21, 12.6, 4.6, INK)
	c.ellipse(0, -21.4, 11.2, 3.5, Color("6a7674"))
	c.ellipse(0, -21, 9.4, 2.6, Color("7a4a2a"))
	c.ellipse(-3, -21.4, 2.4, 1.1, Color("d08a4a"))
	c.ellipse(4, -20.8, 1.8, 0.9, Color("9fbf5a"))


## A soft cloud of dust.
static func puff(c: PEN, x: float, y: float, size: float, thick: float) -> void:
	var stops := []
	for i in 5:
		var k := i / 4.0
		stops.append([size * k, Color(Color("b4b6a8"), thick * (1 - k) * (1 - k * 0.4))])
	c.save()
	c.translate(x, y)
	c.scale(1.35, 0.85)
	c.radial(0, 0, stops, 20)
	c.restore()


## The wall coming down: rocks and dust over the cave, `k` from 0 to 1 and then on for the dust.
static func crumble(c: PEN, k: float, after: float) -> void:
	var r := RAND.new(19)
	for i in 46:
		var x := (r.next() - 0.5) * 92
		var y := -r.next() * 100
		var s := 5 + r.next() * 10
		var late := r.next() * 0.45
		var side := (r.next() - 0.5) * 60
		var q := clampf((k - late) / 0.55, 0, 1)
		if q >= 1:
			continue
		rock(c, x + side * q, minf(y + (110 + r.next() * 20) * q * q, 12 + r.next() * 14), s)
	var thick := smoothstep(0.1, 0.7, k) * (1 - smoothstep(0.3, 3.0, after))
	for i in 34:
		var x := (r.next() - 0.5) * 170 * (0.5 + k * 0.6 + after * 0.12)
		var y := 10 - r.next() * 80 * (k + after * 0.15)
		puff(c, x, y, 20 + r.next() * 28, 0.2 * thick)
