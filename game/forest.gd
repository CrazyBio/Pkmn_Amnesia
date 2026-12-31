extends Node2D
## Top screen during the cutscene: the forest from the side. Four still layers slide past each other, with the
## player, the fire and its light drawn live between them.

const PEN := preload("res://game/pen.gd")
const RAND := preload("res://game/rand.gd")
const FIG := preload("res://game/figures.gd")
const SHEET := preload("res://game/sheet.gd")
const TRAINER := preload("res://game/trainer.gd")
const WALKER := preload("res://game/walker.gd")
const EEVEE := 133
const SIZE := 1.12 # of the trainer
const COLD := Color(0.6, 0.74, 0.84) # the light before the fire
const TITLE_ZOOM := 1.3
const TITLE_PIXEL := 7 / 3.0 # base pixels per sprite pixel: seven of the Thor's

const W := 640.0
const H := 360.0
const GROUND := 292.0
const WIDE := 1700.0
const FRONT_WIDE := 1900.0
const FIRE_X := 1130.0
const STICKS := [640.0, 760.0, 890.0]
const PICK_AT := [2.2, 5.0, 7.9]
const STRIKES := [1.4, 3.8, 6.4]
const PIVOT := Vector2(320, 250)

var key := "warm"
var t := 0.0
var now := 0.0

var _cam := 0.0
var _fire := 0.0
var _stage := Node2D.new()
var _layers: Array[Node2D] = []
var _canopy: Node2D
var _figure: Node2D
var _lids: Node2D
var _vignette: Node2D
var _eevee := WALKER.new() # on the title only
var _clock_was := 0.0


func _ready() -> void:
	add_child(_stage)
	for painter: Callable in [_far, _middle, _near]:
		_add_layer(painter)
	_stage.add_child(SHEET.make(_firelight, true, true))
	_stage.add_child(SHEET.make(_actors, true))
	_figure = SHEET.make(_trainer, true)
	_stage.add_child(_figure)
	_eevee.become(EEVEE)
	_eevee.scale = Vector2.ONE * TITLE_PIXEL / TITLE_ZOOM
	_eevee.position = Vector2(320 + 45, GROUND + 19)
	_stage.add_child(_eevee)
	_add_layer(_front)
	_vignette = SHEET.make(func(c: PEN) -> void:
		c.radial(320, 200, [[120, Color("03080800")], [400, Color(3 / 255.0, 8 / 255.0, 8 / 255.0, 0.85)], [900, Color(3 / 255.0, 8 / 255.0, 8 / 255.0, 0.85)]], 64))
	add_child(_vignette)
	_canopy = SHEET.make(_treetops)
	_canopy.scale = Vector2((W + 36) / W, (H + 20) / H)
	add_child(_canopy)
	_lids = SHEET.make(_eyelids, true)
	add_child(_lids)


func _add_layer(painter: Callable) -> void:
	var sheet := SHEET.make(painter)
	_layers.append(sheet)
	_stage.add_child(sheet)


func show_moment(scene_key: String, seconds: float, clock: float) -> void:
	key = scene_key
	t = seconds
	_eevee.visible = key == "title"
	if _eevee.visible:
		_eevee.play("Idle", Vector2.LEFT, clampf(clock - _clock_was, 0, 0.1))
	_clock_was = clock
	now = clock
	var zoom := 1.0
	_fire = 0.0
	_cam = FIRE_X - 320
	match key:
		"rise":
			_cam = 20
			zoom = 1.5 - FIG.ease_io((t - 4) / 5) * 0.2
		"wood":
			_cam = clampf(_wood_walk().x - 300, 0, FIRE_X - 320)
			zoom = 1.3 - FIG.ease_io((t - 10) / 3) * 0.3
		"spark":
			_fire = _lit() * 0.8
			zoom = 1 + FIG.ease_io(t / 9) * 0.25
		"title":
			_fire = 1.05
			zoom = TITLE_ZOOM
		"warm":
			_fire = 0.8 + FIG.ease_io(t / 6) * 0.25
			zoom = 1.25 - FIG.ease_io(t / 10) * 0.2
		"recall":
			_fire = 1.05
			zoom = 1.05 + FIG.ease_io(t / 5) * 0.75
	_figure.modulate = COLD.lerp(Color.WHITE, clampf(_fire * 1.25, 0, 1))
	var waking := key == "wake"
	_stage.visible = not waking
	_vignette.visible = not waking
	_canopy.visible = waking
	_lids.visible = waking
	var sway := sin(t * 1.1) * 5
	_canopy.position = Vector2(-18 + sway, -10 + sway * 0.5)
	_stage.scale = Vector2(zoom, zoom)
	_stage.position = PIVOT * (1 - zoom)
	for i in 4:
		_layers[i].position.x = -_cam * [0.25, 0.55, 1.0, 1.45][i]


func _lit() -> float:
	return FIG.ease_io((t - 6.6) / 3)


# --- Live parts ---

func _firelight(c: PEN) -> void:
	if _fire <= 0.0:
		return
	var flick := 1 + sin(now * 11) * 0.025 + sin(now * 17) * 0.02
	var x := FIRE_X - _cam
	c.glow(x, GROUND - 14, 330 * _fire * flick, Color8(255, 122, 48), 0.62)
	c.glow(x, GROUND - 14, 130 * _fire * flick, Color8(255, 190, 100), 0.5)


func _actors(c: PEN) -> void:
	var fx := FIRE_X - _cam
	match key:
		"wood":
			var got: int = _wood_walk().got
			for i: int in range(got, 3):
				for k in 3:
					var from := Vector2(STICKS[i] + 4 - _cam + k * 4, GROUND + 17 - k * 2)
					var to := Vector2(STICKS[i] + 30 - _cam - k * 3, GROUND + 12 + k * 3)
					c.line([from, to], 4.6, TRAINER.INK)
					c.line([from, to], 2.8, [Color("a08158"), Color("7a5c3e"), Color("8d7150")][k])
		"title", "warm":
			for e: Array in [[-205, -62, 1.0, 5.4], [178, -78, 0.8, 6.3], [-150, -96, 0.7, 7.2]]:
				var blinking := fposmod(t + e[0] * 0.01, 4.3) < 0.13
				var open: float = 1.0 if key == "title" else FIG.ease_io((t - e[3]) * 2)
				FIG.eyes(c, fx + e[0], GROUND + e[1], e[2], 0.0 if blinking and open == 1 else open)
	if key in ["spark", "warm", "recall", "title"]:
		FIG.logs(c, fx, GROUND + 17)
		FIG.fire(c, fx, GROUND + 15, _fire * 0.95, t)
	if key == "title":
		c.ellipse(fx + 45, GROUND + 19, 15, 4, Color(0, 0, 0, 0.4))


## The trainer. In a layer of their own, because cold moonlight and firelight colour the whole figure.
func _trainer(c: PEN) -> void:
	var x := FIRE_X - _cam - 50
	var pose: Array = TRAINER.POSES.sit
	var o := {"t": t}
	match key:
		"rise":
			x = 300
			pose = TRAINER.POSES.lie
			if t >= 5.2:
				pose = TRAINER.blend("sit", "stand", FIG.ease_io((t - 5.2) / 1.6))
			elif t >= 2.2:
				pose = TRAINER.blend("lie", "sit", FIG.ease_io((t - 2.2) / 1.5))
			o.shut = t < 1.6
			if t < 6.8: # the hands lie on the ground, then push
				var up := FIG.ease_io((t - 5.2) / 1.6)
				var lying := 1 - FIG.ease_io((t - 2.2) / 1.5)
				o.hands = [Vector2(lerpf(-6, -10, lying), -4).lerp(Vector2(0.6, -18.4), up), Vector2(lerpf(-9, -13, lying), -3).lerp(Vector2(3, -18.4), up)]
			elif t > 8.2: # calls out
				var call_out := FIG.ease_io((t - 8.2) * 3) * FIG.ease_io((10 - t) * 3)
				o.hands = [Vector2(0.6, -18.4).lerp(Vector2(11, -40), call_out), Vector2(3, -18.4).lerp(Vector2(12.6, -42), call_out)]
		"wood":
			var w := _wood_walk()
			x = w.x - _cam
			pose = TRAINER.blend("stand", "stoop", w.bend)
			o.pace = w.pace if w.bend == 0.0 else 0.0
			o.step = w.x / TRAINER.stride(Vector2.RIGHT) / SIZE
			o.wood = w.got * 3
			if w.got > 0 or w.bend > 0:
				var hold := Vector2(9.5, -25 + sin(t * 9) * 0.3 * w.pace)
				var low: Vector2 = Vector2(15, -5) if w.got < 3 else hold
				o.hands = [hold.lerp(low, w.bend) if w.got > 0 else Vector2(0.6, -18.4).lerp(low, w.bend), hold + Vector2(1.6, 0.6) if w.got > 0 else Vector2(3, -18.4).lerp(low + Vector2(2, 0), w.bend)]
		"spark":
			x = FIRE_X - _cam - 32
			pose = TRAINER.POSES.crouch
			var hit := 0.0
			for strike: float in STRIKES: # drawn back, then down on the other stone
				hit = maxf(hit, clampf(1 - absf(t - strike) * (3.0 if t < strike else 6.0), 0, 1))
			var rest := FIG.ease_io((t - 7.4) / 1.2)
			var near := Vector2(9, -24).lerp(Vector2(15.4, -12.6), hit * hit).lerp(Vector2(13.6, -17), rest)
			o.hands = [near, Vector2(17, -10).lerp(Vector2(15.4, -18), rest)]
			if t < 7.4:
				o.held = func(p: PEN, hands: Array) -> void:
					for stone: Array in [[hands[1] + Vector2(2.4, 0.6), Color("5c6963"), Color("87958b")], [hands[0] + Vector2(2, 2), Color("76847d"), Color("a3afa4")]]:
						p.ellipse(stone[0].x, stone[0].y, 4.6, 3.8, TRAINER.INK)
						p.ellipse(stone[0].x, stone[0].y, 3.7, 2.9, stone[1])
						p.ellipse(stone[0].x - 0.8, stone[0].y - 0.9, 1.9, 1.1, stone[2])
		_:
			var rub := sin(t * 1.3) * 0.5
			o.hands = [Vector2(13.4, -13.4 + rub), Vector2(15.6, -15.4 - rub)]
			o.shut = key == "recall" and t < 4.2
	c.save()
	c.translate(x, GROUND + (20.0 if key in ["title", "warm", "recall"] else 18.0))
	c.ellipse(3 if pose[1] > -0.7 else -12, 0, lerpf(12, 24, clampf((20 - pose[0]) / 14, 0, 1)), 4.5, Color(0, 0, 0, 0.4))
	c.scale(SIZE, SIZE)
	TRAINER.act(c, pose, o)
	c.restore()
	if key == "spark":
		_sparks(c, FIRE_X - _cam)

## Where the player is while gathering: {x, pace 0..1, got (piles picked up), bend 0..1}.
func _wood_walk() -> Dictionary:
	var out := {"x": 460.0, "pace": 0.0, "got": 0, "bend": 0.0}
	for s: Array in [[0.0, 2.2, 460.0, STICKS[0]], [3.2, 5.0, STICKS[0], STICKS[1]], [6.0, 7.9, STICKS[1], STICKS[2]], [8.9, 13.0, STICKS[2], FIRE_X - 62]]:
		if t >= s[0]:
			var k := clampf((t - s[0]) / (s[1] - s[0]), 0, 1)
			out.x = lerpf(s[2], s[3], k)
			out.pace = clampf((s[1] - t) / 0.12, 0, 1) * (clampf((t - s[0]) / 0.12, 0, 1) if s[0] > 0 else 1.0)
	for i in 3:
		if t > PICK_AT[i] + 0.5:
			out.got = i + 1
		if t > PICK_AT[i] and t < PICK_AT[i] + 1:
			out.bend = sin((t - PICK_AT[i]) * PI)
	return out


func _sparks(c: PEN, x: float) -> void:
	for strike: float in STRIKES:
		var q := (t - strike) * 2.2
		if q > 0 and q < 1:
			c.glow(x - 14, GROUND + 4, 46 * (1 - q), Color8(255, 190, 110), 0.8)
			for j in 11:
				c.ellipse(x - 14 + cos(j * 1.9) * q * 32, GROUND + 4 - sin(j * 1.3) * q * 20 + q * q * 14, 1.5 * (1 - q), 1.5 * (1 - q), Color("ffcf87"))

func _eyelids(c: PEN) -> void:
	for i in 7:
		var k := fmod(t * 0.09 + i * 0.143, 1.0)
		c.save()
		c.translate(320 + cos(i * 2.4) * (40 + k * 230) + sin(t + i) * 9, 170 + sin(i * 2.4) * (20 + k * 150))
		c.rotate(t * 0.8 + i)
		c.ellipse(0, 0, 2 + k * 9, 1 + k * 4, Color("2d3a26"))
		c.restore()
	var open := 1.0
	if t < 1.4:
		open = FIG.ease_io(t / 1.4) * 0.25
	elif t < 2.3:
		open = 0.25 * (1 - FIG.ease_io((t - 1.4) / 0.9))
	elif t < 4.2:
		open = FIG.ease_io((t - 2.3) / 1.9)
	elif t > 7.4 and t < 7.75:
		open = absf(t - 7.57) * 5.8
	var lid := Color("010303")
	if open < 0.03:
		c.rect(0, 0, W, H, lid)
		return
	var gap := 235 * clampf(open, 0, 1)
	for s in [-1, 1]:
		var edge := -1.0 if s < 0 else H + 1
		c.move(-1, edge)
		c.to(-1, 180)
		c.quad(320, 180 + s * gap * 1.1, W + 1, 180, 24)
		c.to(W + 1, edge)
		c.fill(lid)


# --- Still layers. The order of random calls matters: it decides where things stand. ---

func _trunk(c: PEN, r: RAND, x: float, base: float, w: float, color: Color, edge: Variant, twigs: int) -> void:
	var lean := (r.next() - 0.5) * 34
	var b := (r.next() - 0.5) * 22
	c.move(x - w * 1.5, base + 3)
	c.quad(x - w * 0.55, base - 12, x - w * 0.5 + b * 0.4, base - 120)
	c.quad(x - w * 0.4 + b, base - 220, x - w * 0.36 + lean, -10)
	c.to(x + w * 0.36 + lean, -10)
	c.quad(x + w * 0.4 + b, base - 220, x + w * 0.5 + b * 0.4, base - 120)
	c.quad(x + w * 0.55, base - 12, x + w * 1.6, base + 3)
	c.fill(color)
	if edge != null:
		c.line([[x + w * 0.42 + b * 0.4, base - 22], [x + w * 0.42 + b * 0.5, base - 120], [x + w * 0.33 + b, base - 210]], 1.4, edge)
	for i in twigs:
		var y := base - 105 - r.next() * 150
		var d := -1 if r.next() < 0.5 else 1
		var l := 22 + r.next() * 46
		var y1 := y - 9 - r.next() * 8
		var y2 := y - 6 - r.next() * 24
		c.line([[x + b * 0.6, y], [x + d * l * 0.5, y1], [x + d * l, y2]], maxf(1.3, w * 0.13), color)
		c.line([[x + d * l * 0.5, y - 13], [x + d * l * 0.75, y - 30 - r.next() * 10]], maxf(1, w * 0.08), color)


func _far(c: PEN) -> void:
	c.bands(0, WIDE, [[0, Color("0b1a1c")], [H * 0.62, Color("1f3c3b")], [H, Color("12211f")]])
	c.ellipse(470, 74, 17, 17, Color("a9c0ad"))
	c.ellipse(463, 69, 15, 15, Color("0f2224"))
	var r := RAND.new(3)
	for i in 70:
		var x := r.next() * WIDE
		_trunk(c, r, x, GROUND - 22, 5 + r.next() * 6, Color("19312f"), null, 1)


func _middle(c: PEN) -> void:
	var r := RAND.new(8)
	for i in 34:
		var x := i * 50 + r.next() * 30
		_trunk(c, r, x, GROUND - 9, 10 + r.next() * 9, Color("10221f"), null, 2)
	var mist := Color8(74, 112, 104)
	c.bands(0, WIDE, [[170, Color(mist, 0)], [GROUND, Color(mist, 0.3)], [310, Color(mist, 0.3)]])


func _near(c: PEN) -> void:
	var r := RAND.new(21)
	for i in 13:
		var x := i * 138 + r.next() * 50
		if absf(x - FIRE_X) > 125:
			_trunk(c, r, x, GROUND + 3, 22 + r.next() * 13, Color("0a1614"), Color("24413a"), 3)
	c.move(0, GROUND + 4)
	for x in range(0, int(WIDE) + 1, 26):
		c.to(x, GROUND - 1 + sin(x * 0.021) * 3 + r.next() * 2)
	c.to(WIDE, H)
	c.to(0, H)
	c.fill(Color("0c1816"))
	var leaf := [Color("17302a"), Color("24342a"), Color("3a3224"), Color("142421")]
	for i in 520:
		c.save()
		var x := r.next() * WIDE
		c.translate(x, GROUND + 4 + r.next() * 60)
		c.rotate(r.next() * TAU)
		c.ellipse(0, 0, 3.4, 1.4, r.pick(leaf))
		c.restore()
	for i in 60:
		var x := r.next() * WIDE
		for k in range(-2, 3):
			c.line([[x, GROUND + 2], [x + k * 4, GROUND - 7 - r.next() * 6]], 1.2, Color("15302a"))


func _front(c: PEN) -> void:
	var r := RAND.new(5)
	var ink := Color("040a09")
	for x: float in [60.0, 590.0, 800.0, 1010.0, 1225.0, 1745.0]:
		_trunk(c, r, x, H + 22, 48 + r.next() * 22, ink, null, 2)
	for i in 52:
		var x := r.next() * FRONT_WIDE
		for k in range(-3, 4):
			c.line([[x, H + 4], [x + k * 7, H - 10 - r.next() * 17]], 2.2, ink)


func _treetops(c: PEN) -> void:
	c.radial(320, 170, [[10, Color("3c5f5b")], [122, Color("1b3534")], [330, Color("060d0d")], [700, Color("060d0d")]], 64)
	var r := RAND.new(12)
	for i in 26:
		var a := i / 26.0 * TAU + r.next() * 0.2
		var q := 48 + r.next() * 70
		var n := a + 1.57
		var w := 9 + r.next() * 14
		var side := Vector2(cos(n), sin(n)) * w
		c.poly([_out(a, q), _out(a, 430) + side, _out(a, 430) - side], Color("07100f") if i % 2 else Color("0c1a18"))
		for k in 5:
			var from := _out(a, q + k * 22)
			var b := a + (r.next() - 0.5) * 1.5
			var dx := cos(b) * (20 + r.next() * 28)
			var dy := sin(b) * (20 + r.next() * 22)
			c.line([[from.x, from.y], [from.x + dx, from.y + dy]], 1.6, Color("0a1615"))
		for k in 26:
			var d := q + 20 + r.next() * 230
			var p := _out(a + (r.next() - 0.5) * 0.3, d)
			var rx := 3 + r.next() * 7
			var ry := 2 + r.next() * 4
			c.ellipse(p.x, p.y, rx, ry, Color("0a1715") if r.next() < 0.5 else Color("10241f"))


func _out(angle: float, distance: float) -> Vector2:
	return Vector2(320 + cos(angle) * distance * 1.35, 170 + sin(angle) * distance)
