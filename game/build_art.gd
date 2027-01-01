extends RefCounted
## The first look of what you can build, with its foot at 0, 0. What is not here is in land_art.gd and item_art.gd.
## The other designs are in designs.gd, which also says which one the game uses.

const PEN := preload("res://game/pen.gd")
const RAND := preload("res://game/rand.gd")
const ART := preload("res://game/item_art.gd")
const SHADE := Color(0.01, 0.04, 0.04, 0.45)

static func bag(c: PEN) -> void:
	c.ellipse(3, 2, 21, 7, SHADE)
	c.move(-14, -20)
	c.quad(0, -42, 15, -20)
	c.stroke(4.4, ART.INK)
	c.stroke(2.8, Color("8a6038"))
	c.round_rect(Rect2(-18, -24, 36, 27), 8, ART.INK)
	c.round_rect(Rect2(-17, -23, 34, 25), 7, Color("7a5a3a"))
	c.round_rect(Rect2(-17, -9, 34, 11), 5, Color("654829"))
	c.round_rect(Rect2(-13, -9, 11, 9), 3, ART.INK)
	c.round_rect(Rect2(-12, -8, 9, 7), 2.4, Color("8f6d47"))
	c.round_rect(Rect2(3, -9, 11, 9), 3, ART.INK)
	c.round_rect(Rect2(4, -8, 9, 7), 2.4, Color("8f6d47"))
	c.move(-18, -23)
	c.quad(0, -29, 18, -23)
	c.to(16, -13)
	c.quad(0, -5, -16, -13)
	c.fill(ART.INK)
	c.move(-16.6, -22.4)
	c.quad(0, -27.6, 16.6, -22.4)
	c.to(14.8, -13.6)
	c.quad(0, -6.4, -14.8, -13.6)
	c.fill(Color("a47a4c"))
	c.line([[-12, -21.4], [0, -23.6], [12, -21.4]], 1.2, Color("c79d6b"))
	c.round_rect(Rect2(-3.4, -13, 6.8, 7), 1.4, ART.INK)
	c.round_rect(Rect2(-2.4, -12, 4.8, 5), 1, Color("e0b455"))


static func birdhouse(c: PEN) -> void:
	c.ellipse(3, 0, 15, 5, SHADE)
	c.line([[0, 1], [0, -44]], 6, ART.INK)
	c.line([[0, 1], [0, -44]], 4.2, Color("7a5c3e"))
	c.line([[-0.9, -2], [-0.9, -40]], 1.1, Color("a5805a"))
	c.line([[-8, 2], [0, -10], [8, 2]], 4.4, ART.INK)
	c.line([[-8, 2], [0, -10], [8, 2]], 2.8, Color("6b4d33"))
	c.rect(-19, -46, 38, 5, ART.INK) # the landing board
	c.rect(-17.8, -45, 35.6, 3, Color("8f6b47"))
	c.rect(-15, -73, 30, 28, ART.INK)
	for k in 4:
		c.rect(-13.8, -72 + k * 6.7, 27.6, 6.1, Color("a5805a") if k % 2 else Color("98744e"))
	for x: float in [-6.4, 6.4]:
		c.ellipse(x, -60, 4.8, 4.8, ART.INK)
		c.ellipse(x, -59.6, 3.7, 3.7, Color("2b1d14"))
		c.line([[x, -53], [x, -50.4]], 1.8, Color("5f452d"))
	c.poly([[-23, -69], [0, -92], [23, -69], [19, -66], [0, -84], [-19, -66]], ART.INK)
	c.poly([[-14, -71], [0, -84.6], [14, -71]], Color("8f6b47"))
	c.line([[-20.4, -68.4], [0, -88.8]], 3.4, Color("9c553c"))
	c.line([[20.4, -68.4], [0, -88.8]], 3.4, Color("8e4a35"))


static func farmhouse(c: PEN) -> void:
	c.ellipse(4, -4, 60, 14, SHADE)
	# Chimney
	c.rect(21, -98, 15, 34, ART.INK)
	c.rect(22.2, -96.8, 12.6, 32, Color("6f756e"))
	for k in 5:
		c.line([[23, -92 + k * 6], [34, -92 + k * 6]], 0.8, Color("4a504b"))
	# Walls of planks
	c.rect(-45, -46, 90, 47, ART.INK)
	for k in 7:
		c.rect(-43.8, -45 + k * 6.45, 87.6, 5.8, [Color("8f6b47"), Color("84613f"), Color("98744e")][k % 3])
		c.line([[-20 + k * 17 % 50, -44 + k * 6.45], [-20 + k * 17 % 50, -40 + k * 6.45]], 0.9, Color("553d28"))
	c.rect(-45, -46, 5, 47, Color("5f452d"))
	c.rect(40, -46, 5, 47, Color("5f452d"))
	# Door and two lit windows
	c.rect(-11, -33, 22, 34, ART.INK)
	c.rect(-9.6, -31.6, 19.2, 32, Color("5a3a26"))
	c.line([[-3, -31], [-3, 0]], 0.9, Color("3b261a"))
	c.line([[3.4, -31], [3.4, 0]], 0.9, Color("3b261a"))
	c.ellipse(6.4, -15, 1.4, 1.4, Color("e0b455"))
	for x: float in [-28.0, 28.0]:
		c.rect(x - 9, -34, 18, 17, ART.INK)
		c.rect(x - 7.6, -32.6, 15.2, 14.2, Color("ffcf7a"))
		c.rect(x - 7.6, -26, 15.2, 7.6, Color("ffb95c"))
		c.line([[x, -33], [x, -18]], 1.4, Color("4a3524"))
		c.line([[x - 8, -25.6], [x + 8, -25.6]], 1.4, Color("4a3524"))
	# Roof, shingle by shingle
	c.poly([[-55, -41], [-37, -84], [37, -84], [55, -41]], ART.INK)
	for row in 5:
		var y := -82 + row * 8.0
		var half := 36.5 + row * 3.45
		c.poly([[-half, y], [half, y], [half + 3.4, y + 8.2], [-half - 3.4, y + 8.2]], Color("8e4a35") if row % 2 else Color("9c553c"))
		var x := -half + (4 if row % 2 else 0)
		while x < half:
			c.line([[x, y + 1], [x - 0.8, y + 7.4]], 0.9, Color("67322a"))
			x += 9
		c.line([[-half - 3, y + 8], [half + 3, y + 8]], 1.1, Color("6d352b"))
	c.line([[-36, -83], [36, -83]], 3, Color("b56a4c"))


## The crate at the farm, with a few of each kind of berry that is in it.
static func crate(c: PEN, berries: Array) -> void:
	c.ellipse(2, 1, 17, 5, SHADE)
	c.rect(-14, -17, 28, 18, ART.INK)
	c.poly([[-14, -17], [-11, -23], [11, -23], [14, -17]], ART.INK)
	c.poly([[-12.4, -17], [-10, -21.8], [10, -21.8], [12.4, -17]], Color("3b2a1d"))
	var n := 0
	for id: String in berries:
		for k in 2:
			ART.berry(c, id, -8 + n * 3.4, -19 - k * 1.4, 2.9)
			n += 1
	for k in 3:
		c.rect(-12.8, -16 + k * 5.4, 25.6, 4.7, Color("a5805a") if k % 2 else Color("957150"))
	c.rect(-12.8, -16, 3, 16, Color("7a5a3c"))
	c.rect(9.8, -16, 3, 16, Color("7a5a3c"))
