extends Node2D
## The evolution on the top screen: the shrine from close by, at night. evolve.gd says what happens when.

const PEN := preload("res://game/pen.gd")
const SHEET := preload("res://game/sheet.gd")
const RAND := preload("res://game/rand.gd")
const WALKER := preload("res://game/walker.gd")
const MODELS := preload("res://game/models.gd")
const ART := preload("res://game/item_art.gd")
const FIG := preload("res://game/figures.gd")
const FACTS := preload("res://game/facts.gd")
const EVOLVE := preload("res://game/evolve.gd")
const COLORS := preload("res://game/dungeon_view.gd").COLORS
const WHITE := preload("res://game/white.gdshader")
const BOLD := preload("res://fonts/grenze-latin-700-normal.woff2")

const FOOT := Vector2(320, 268) # where it stands
const SHRINE := 2.5 # times as big as in the hollow
const HALO := Vector2(320, 268 - 50 * SHRINE) # the middle of the arch
const PIXEL := 4.0
const MOON := Color("bfe6ff")

var evolve: EVOLVE
var now := 0.0

var _behind: Node2D
var _body := WALKER.new()
var _light := ShaderMaterial.new()
var _name := Label.new()
var _flash := ColorRect.new()
var _color := MOON # of the type it will have
var _bit := [] # where each memory comes from: [angle, how far, when, size]


func _ready() -> void:
	add_child(SHEET.make(_land))
	_behind = SHEET.make(_glow, true, true)
	add_child(_behind)
	var arch := SHEET.make(func(c: PEN) -> void: MODELS.shrine(c))
	arch.position = FOOT - Vector2(0, 8)
	arch.scale = Vector2.ONE * SHRINE
	add_child(arch)
	add_child(SHEET.make(_rings, true, true))
	_light.shader = WHITE
	_body.material = _light
	_body.scale = Vector2.ONE * PIXEL
	add_child(_body)
	add_child(SHEET.make(_sparks, true))
	_flash.size = Vector2(640, 360)
	_flash.color = Color(1, 1, 1, 0)
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_flash)
	_name.add_theme_font_override("font", BOLD)
	_name.add_theme_font_size_override("font_size", 40)
	_name.add_theme_color_override("font_color", Color("efe3cc"))
	_name.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.5))
	_name.add_theme_constant_override("outline_size", 7)
	_name.position = Vector2(0, 6)
	_name.size = Vector2(640, 50)
	_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_name)
	var r := RAND.new(77)
	for i in 64:
		_bit.append([r.next() * TAU, 190 + r.next() * 190, r.next(), 1.6 + r.next() * 2.6])


func show_moment(one: EVOLVE, clock: float, delta: float) -> void:
	if evolve != one: # both forms are ready before it gets light
		WALKER.prepare(one.was)
		WALKER.prepare(one.becomes)
		_color = COLORS[FACTS.POKEMON[one.becomes].types[0]].lerp(Color.WHITE, 0.2)
		_name.text = one.new_name
	evolve = one
	now = clock
	var id := one.becomes if one.shows_new() else one.was
	if _body.id != id:
		_body.become(id)
	_body.play("Idle", Vector2.DOWN, delta if one.t < EVOLVE.STREAMS or one.t > EVOLVE.BURST + 0.4 else 0.0)
	var lifted := one.part(EVOLVE.STREAMS, EVOLVE.CHANGES) * (1 - FIG.ease_io(clampf((one.t - EVOLVE.BURST - 0.25) / 0.5, 0, 1)))
	var busy := lifted * (1 if one.t < EVOLVE.BURST else 0)
	_body.position = FOOT - Vector2(0, lifted * 16 + sin(now * 3) * 2 * lifted)
	var hop := sin(clampf((one.t - EVOLVE.BURST - 1.2) / 0.45, 0, 1) * PI) * 16
	_body.position.y -= hop
	_body.scale = Vector2.ONE * PIXEL * (1 + 0.05 * busy * sin(now * 11) + 0.18 * one.flash())
	_light.set_shader_parameter("amount", one.white())
	var tint := Color.WHITE.lerp(_color, 0.18)
	_light.set_shader_parameter("light", Vector3(tint.r, tint.g, tint.b))
	_flash.color.a = one.flash() * one.flash() * 0.9
	var out := FIG.ease_io(clampf((one.t - EVOLVE.BURST - 0.5) / 0.6, 0, 1))
	_name.modulate.a = out
	_name.position.y = 6 + (1 - out) * 14


# --- The place ---

func _land(c: PEN) -> void:
	c.bands(0, 640, [[0, Color("060d14")], [120, Color("0d1f2a")], [214, Color("16323a")], [215, Color("11261f")], [360, Color("08120f")]])
	var r := RAND.new(12)
	for i in 40:
		c.ellipse(r.next() * 640, r.next() * 120, 0.7 + r.next(), 0.7 + r.next(), Color(0.85, 0.93, 1, 0.25 + r.next() * 0.4))
	for row in 3: # the forest, lighter further away
		var color: Color = [Color("142c33"), Color("0f2329"), Color("0a191d")][row]
		for i in 17:
			var x := i * 42 - 20 + r.next() * 24
			if row > 0 and absf(x - 320) < 90 + row * 62:
				continue
			var y := 214 + row * 15.0
			var h := 92 + r.next() * 54 + row * 34
			for tier in 4:
				var wide := (25 - tier * 5) * (1 + row * 0.3)
				c.poly([[x - wide, y - h * tier * 0.2], [x, y - h * (tier * 0.2 + 0.42)], [x + wide, y - h * tier * 0.2]], color)
			c.rect(x - 3, y - 4, 6, 8, color)
	for i in 90: # the grass of the glade
		var p := Vector2(r.next() * 640, 222 + r.next() * 138)
		var s := 10 + r.next() * 34
		c.ellipse(p.x, p.y, s, s * 0.28, Color("17352a") if i % 2 else Color("10261f"))
	for i in 150:
		var p := Vector2(r.next() * 640, 226 + r.next() * 134)
		if absf(p.x - 320) > 120 or p.y > 300:
			c.line([p, p + Vector2(r.next() * 6 - 3, -5 - r.next() * 8)], 1.6, Color("2c5a40") if i % 2 else Color("1f4534"))


func _glow(c: PEN) -> void:
	if evolve == null:
		return
	var up := evolve.part(EVOLVE.RISES, EVOLVE.CHANGES)
	c.glow(HALO.x, HALO.y, 190, MOON, 0.22 + 0.3 * up)
	var shown := clampf((evolve.t - EVOLVE.BURST) / 0.9, 0, 1)
	if shown > 0: # rays behind what it has become
		for i in 14:
			var a := i / 14.0 * TAU + now * 0.12
			var wide := 0.085 if i % 2 else 0.05
			var far := 330 * FIG.ease_io(shown)
			c.convex([HALO, HALO + Vector2.from_angle(a - wide) * far, HALO + Vector2.from_angle(a + wide) * far], Color(_color, 0.13))
		c.glow(HALO.x, HALO.y, 220, _color, 0.4)


## Light on the ground and in the arch.
func _rings(c: PEN) -> void:
	if evolve == null:
		return
	var up := evolve.part(EVOLVE.RISES, EVOLVE.CHANGES) * (1 - 0.6 * evolve.part(EVOLVE.BURST, EVOLVE.BURST + 2))
	c.glow(HALO.x, HALO.y, 84, MOON, 0.3 + 0.5 * up)
	c.glow(FOOT.x, FOOT.y, 120, _color, 0.5 * up)
	for k in 2: # signs that turn round it, flat on the stone
		var many := 10 + k * 6
		for i in many:
			var a := i / float(many) * TAU + evolve.t * (0.5 + evolve.part(EVOLVE.CHANGES, EVOLVE.BURST) * 1.6) * (1 if k else -1)
			var p := FOOT + Vector2(cos(a) * (74 + k * 30), sin(a) * (19 + k * 8) + 4)
			c.line([p - Vector2(3, 2), p + Vector2(3, -2)] if i % 2 else [p - Vector2(0, 3), p + Vector2(0, 2)], 2, Color(MOON, 0.85 * up))


func _sparks(c: PEN) -> void:
	if evolve == null:
		return
	var t := evolve.t
	var heart := FOOT - Vector2(0, 46)
	if t < EVOLVE.CHANGES: # the stone: from the top of the arch to just over its head, where it melts into light
		var down := evolve.part(EVOLVE.RISES, EVOLVE.STREAMS + 0.3)
		var gone := evolve.part(EVOLVE.CHANGES - 0.8, EVOLVE.CHANGES)
		var at := (HALO - Vector2(0, 92)).lerp(FOOT - Vector2(0, 124), down) + Vector2(sin(now * 2.2) * 3 * down, sin(now * 3.1) * 3)
		c.glow(at.x, at.y, 46 + 30 * gone, MOON, 0.7)
		c.save()
		c.translate(at.x, at.y)
		c.rotate(sin(now * 1.7) * 0.12 * down)
		c.scale((1.15 + down * 0.5) * (1 - gone), (1.15 + down * 0.5) * (1 - gone))
		ART.stamp(c, "memory_stone", 0, 0)
		c.restore()
	if t > EVOLVE.STREAMS - 0.4 and t < EVOLVE.BURST: # memories, from all sides
		var strong := evolve.part(EVOLVE.STREAMS - 0.4, EVOLVE.CHANGES)
		for one: Array in _bit:
			var k: float = fposmod(one[2] + t * (0.42 + 0.3 * strong), 1.0)
			var a: float = one[0] + k * 2.2
			var p: Vector2 = heart + Vector2.from_angle(a) * one[1] * pow(1 - k, 1.5) * Vector2(1, 0.72)
			var was: Vector2 = heart + Vector2.from_angle(a - 0.12) * one[1] * pow(1 - maxf(k - 0.05, 0), 1.5) * Vector2(1, 0.72)
			var shade := Color(_color if int(one[3] * 10) % 2 else MOON, sin(k * PI) * strong)
			c.line([was, p], one[3] * 0.8, Color(shade, shade.a * 0.5))
			c.ellipse(p.x, p.y, one[3], one[3], shade)
	var after := t - EVOLVE.BURST
	if after < 0:
		return
	for i in 3:
		var k: float = clampf((after - i * 0.16) / 0.9, 0, 1)
		if k > 0 and k < 1:
			c.ring(heart.x, heart.y, 330 * FIG.ease_io(k), 12 * (1 - k) + 0.5, Color(_color if i % 2 else Color.WHITE, 1 - k))
	for i in _bit.size(): # what is left of the light falls down slowly
		var one: Array = _bit[i]
		var k: float = after / (2.2 + one[2] * 3)
		if k < 1:
			var far: float = one[1] * 0.95 * (1 - pow(1 - minf(k * 2.4, 1), 3))
			var p: Vector2 = heart + Vector2.from_angle(one[0]) * far * Vector2(1, 0.7) + Vector2(sin(after * 2 + i) * 6, 60 * k * k)
			var s: float = one[3] * (1.4 - k)
			c.convex([p - Vector2(0, s * 2), p + Vector2(s, 0), p + Vector2(0, s * 2), p - Vector2(s, 0)], Color(_color if i % 3 else Color.WHITE, 1 - k))
