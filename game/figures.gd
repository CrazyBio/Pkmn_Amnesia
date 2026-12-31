extends RefCounted
## Fire and other shapes that appear in more than one place. No state: everything comes in as arguments.

const PEN := preload("res://game/pen.gd")


static func ease_io(k: float) -> float:
	k = clampf(k, 0.0, 1.0)
	return k * k * (3.0 - 2.0 * k)


static func logs(c: PEN, x: float, y: float) -> void:
	for l: Array in [[-15, 3, 13, -3], [-13, -3, 15, 3], [-9, -5, 4, -15], [9, -4, -3, -15]]:
		c.line([[x + l[0], y + l[1]], [x + l[2], y + l[3]]], 4.6, Color("5a412d") if l[0] < -12 else Color("463222"))


static func fire(c: PEN, x: float, y: float, s: float, t: float) -> void:
	if s <= 0.0:
		return
	for f: Array in [[13.0, 40.0, Color("d9482a"), 0.0], [9.5, 30.0, Color("ff8f45"), 1.7], [5.5, 18.0, Color("ffdf8f"), 3.1]]:
		for j in [-1, 0, 1]:
			var flick := 0.82 + 0.18 * sin(t * 9 + f[3] + j * 2)
			var w: float = f[0] * s * (0.55 if j else 1.0)
			var h: float = f[1] * s * flick * (0.62 if j else 1.0)
			var fx: float = x + j * f[0] * 0.62 * s
			var sway := sin(t * 6 + f[3] + j) * 4 * s
			c.move(fx - w * 0.7, y)
			c.quad(fx - w * 1.15, y - h * 0.42, fx + sway, y - h)
			c.quad(fx + w * 1.15, y - h * 0.42, fx + w * 0.7, y)
			c.quad(fx, y + 4 * s, fx - w * 0.7, y, 5)
			c.fill(f[2])
	for i in 14:
		var k := fmod(t * 0.38 + i * 0.37, 1.0)
		var r := 1.3 * (1 - k) * s + 0.3
		c.ellipse(x + sin(i * 7 + k * 5) * 16 * s * (0.4 + k), y - 12 * s - k * 95 * s, r, r, Color(1, (150 + i * 5) / 255.0, 80 / 255.0, 1 - k))


static func eyes(c: PEN, x: float, y: float, s: float, open: float) -> void:
	if open <= 0.0:
		return
	for q in [-1, 1]:
		c.ellipse(x + q * 4 * s, y, 1.8 * s, 2.5 * s * open, Color("cfe39a"))
