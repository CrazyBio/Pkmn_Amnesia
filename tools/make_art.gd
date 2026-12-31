extends SceneTree
## Draws the logo and the icons: a ball with a campfire at its heart, falling apart on one side like a memory.
## godot --path . -s tools/make_art.gd

const PEN := preload("res://game/pen.gd")
const RAND := preload("res://game/rand.gd")
const SHEET := preload("res://game/sheet.gd")
const BOLD := preload("res://fonts/grenze-latin-700-normal.woff2")
const INK := Color("120d0c")
const BONE := Color("f7ecd6")
const EMBER := Color("ff8f45")
const RUST := Color("c4472f")
const LOGO := Vector2i(1400, 600)
const WORD := "Pokémon"
const BIG := 330


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	await _save(LOGO, _logo, "res://game/logo.png", 1)
	await _save(Vector2i(1024, 1024), func(root_node: Node) -> void: root_node.add_child(SHEET.make(func(c: PEN) -> void: _icon(c))), "res://icon.png", 2, 0.21)
	await _save(Vector2i(864, 864), func(root_node: Node) -> void: root_node.add_child(SHEET.make(func(c: PEN) -> void: _scene(c, 864))), "res://icon_background.png", 2)
	await _save(Vector2i(864, 864), func(root_node: Node) -> void: root_node.add_child(SHEET.make(func(c: PEN) -> void: _ball(c, 424, 436, 214, true))), "res://icon_foreground.png", 2)
	quit()


func _save(size: Vector2i, build: Callable, path: String, smaller: int, corner := 0.0) -> void:
	var view := SubViewport.new()
	view.size = size
	view.transparent_bg = true
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	build.call(view)
	for i in 4:
		await process_frame
	var picture := view.get_texture().get_image()
	if smaller > 1:
		picture.resize(size.x / smaller, size.y / smaller, Image.INTERPOLATE_LANCZOS)
	if corner > 0: # round corners, as a part of the width
		var half := Vector2(picture.get_size()) / 2
		var r := corner * half.x * 2
		for y in picture.get_height():
			for x in picture.get_width():
				var d := ((Vector2(x + 0.5, y + 0.5) - half).abs() - half + Vector2(r, r)).max(Vector2.ZERO).length() - r
				var color := picture.get_pixel(x, y)
				color.a *= clampf(0.5 - d, 0, 1)
				picture.set_pixel(x, y, color)
	picture.save_png(path)
	view.queue_free()


## The flame at the heart of the ball.
func _flame(c: PEN, x: float, y: float, s: float) -> void:
	c.save()
	c.translate(x, y)
	c.scale(s, s)
	for f: Array in [[1.0, RUST.lerp(EMBER, 0.35), 0.0], [0.72, EMBER, 0.05], [0.42, Color("ffe08f"), 0.1]]:
		var k: float = f[0]
		c.move(-20 * k, 20)
		c.cubic(Vector2(-34 * k, 2), Vector2(-14 * k, -6 * k), Vector2(-13 * k, -24 * k))
		c.cubic(Vector2(-6 * k, -16 * k), Vector2(-4 * k, -12 * k), Vector2(-3 * k, -6 * k))
		c.cubic(Vector2(-2 * k, -24 * k), Vector2(4 * k, -34 * k), Vector2(9 * k, -44 * k))
		c.cubic(Vector2(10 * k, -26 * k), Vector2(34 * k, -10 * k), Vector2(22 * k, 20))
		c.cubic(Vector2(12 * k, 28), Vector2(-10 * k, 28), Vector2(-20 * k, 20))
		c.fill(f[1])
	c.restore()


func _half(c: PEN, x: float, y: float, r: float, from: float, to: float, color: Color) -> void:
	var points := []
	for i in 49:
		points.append(Vector2(x, y) + Vector2.from_angle(lerpf(from, to, i / 48.0)) * r)
	c.poly(points, color)


func _ball(c: PEN, x: float, y: float, r: float, breaks: bool) -> void:
	c.ellipse(x, y, r, r, INK)
	var inner := r * 0.92
	_half(c, x, y, inner, PI, TAU, RUST)
	_half(c, x, y, inner, 0, PI, BONE)
	c.poly(range(25).map(func(i: int) -> Vector2: return Vector2(x, y) + Vector2.from_angle(lerpf(PI * 1.08, PI * 1.62, i / 24.0)) * r * 0.82) + range(25).map(func(i: int) -> Vector2: return Vector2(x + r * 0.05, y + r * 0.05) + Vector2.from_angle(lerpf(PI * 1.6, PI * 1.1, i / 24.0)) * r * 0.7), Color("e9704c"))
	c.poly(range(25).map(func(i: int) -> Vector2: return Vector2(x, y) + Vector2.from_angle(lerpf(PI * 0.04, PI * 0.9, i / 24.0)) * inner) + range(25).map(func(i: int) -> Vector2: return Vector2(x - r * 0.05, y - r * 0.09) + Vector2.from_angle(lerpf(PI * 0.9, PI * 0.04, i / 24.0)) * inner * 0.97), Color("cbb994"))
	c.rect(x - r * 0.96, y - r * 0.085, r * 1.92, r * 0.17, INK)
	if breaks: # the right side comes loose, piece by piece
		var rand := RAND.new(21)
		for i in 46:
			var a := lerpf(-0.95, 0.75, rand.next())
			var far := rand.next()
			var at := Vector2(x, y) + Vector2.from_angle(a) * r * (0.72 + far * 0.62)
			var s := r * (0.1 - far * 0.07) * (0.7 + rand.next() * 0.6)
			var turn := rand.next() * TAU
			var corners := range(4).map(func(k: int) -> Vector2: return at + Vector2.from_angle(turn + k * TAU / 4) * s)
			if far < 0.42: # gaps
				c.poly(range(4).map(func(k: int) -> Vector2: return at + Vector2.from_angle(turn + k * TAU / 4) * s * 1.1), INK)
			else:
				c.poly(corners, [RUST, Color("e9704c"), EMBER][i % 3] if a < 0 else [BONE, Color("cbb994"), EMBER][i % 3])
	c.ellipse(x, y, r * 0.41, r * 0.41, INK)
	c.ellipse(x, y, r * 0.335, r * 0.335, BONE)
	c.ellipse(x, y, r * 0.275, r * 0.275, Color("12302b"))
	c.glow(x, y + r * 0.05, r * 0.27, EMBER, 0.55)
	_flame(c, x, y + r * 0.03, r * 0.0068)


## Night forest with a fire behind the trees.
func _scene(c: PEN, size: float) -> void:
	c.rect(-4, -4, size + 8, size + 8, Color("0c1e1d"))
	c.radial(size / 2, size * 0.56, [[0, Color("4c5a45")], [size * 0.32, Color("26483f")], [size * 0.75, Color("0c1e1d")]], 64)
	var r := RAND.new(6)
	for layer: Array in [[0.62, Color("1d4038"), 9, 0.15], [0.76, Color("14302b"), 7, 0.2], [0.92, Color("0b1f1d"), 6, 0.26]]:
		for i in layer[2] + 1:
			var x: float = (i + r.next() * 0.5 - 0.25) * size / layer[2]
			var foot: float = size * layer[0]
			var high: float = size * layer[3] * (1.5 + r.next() * 0.8)
			for tier in 4:
				var w: float = size * layer[3] * (0.42 - tier * 0.08)
				var y := foot - high * tier * 0.22
				c.poly([[x - w, y], [x, y - high * 0.42], [x + w, y]], layer[1])
		c.rect(-4, size * layer[0] - 2, size + 8, size, layer[1])


func _icon(c: PEN) -> void:
	_scene(c, 1024)
	_ball(c, 494, 520, 330, true)


# --- The logo ---

func _logo(view: Node) -> void:
	var letters := Node2D.new()
	view.add_child(letters)
	# Each letter on its own spot, on a gentle arch; the first o is the ball.
	var spots := []
	var x := 78.0
	for i in WORD.length():
		var wide: float = BOLD.get_string_size(WORD[i], HORIZONTAL_ALIGNMENT_LEFT, -1, BIG).x
		if i == 1:
			wide = 186.0
		spots.append([x, wide])
		x += wide + 10
	var shift := (LOGO.x - x - 60) / 2
	var arch := func(at: float) -> float: return 318 + pow((at - LOGO.x / 2.0) / 640.0, 2) * 34
	var word := func(outline: int, color: Color, down: float) -> Callable:
		return func(node: Node2D) -> void:
			for i in WORD.length():
				if i == 1:
					continue
				var left: float = spots[i][0] + shift
				var middle: float = left + spots[i][1] / 2
				node.draw_set_transform(Vector2(middle, arch.call(middle) + down), (middle - LOGO.x / 2.0) / 640.0 * 0.07)
				var from := Vector2(-spots[i][1] / 2, 0)
				if outline > 0:
					node.draw_string_outline(BOLD, from, WORD[i], HORIZONTAL_ALIGNMENT_LEFT, -1, BIG, outline, color)
				else:
					node.draw_string(BOLD, from, WORD[i], HORIZONTAL_ALIGNMENT_LEFT, -1, BIG, color)
	var ball: float = spots[1][0] + shift + spots[1][1] / 2
	for layer: Array in [[62, RUST, 10.0], [44, INK, 6.0], [0, Color("b8562c"), 7.0], [0, Color.WHITE, 0.0]]:
		var node := Node2D.new()
		var paint: Callable = word.call(layer[0], layer[1], layer[2])
		node.draw.connect(func() -> void: paint.call(node))
		if layer[1] == Color.WHITE: # from bone at the top to ember at the foot
			var shade := ShaderMaterial.new()
			shade.shader = Shader.new()
			shade.shader.code = "shader_type canvas_item; void fragment() { float k = smoothstep(0.30, 0.60, SCREEN_UV.y); COLOR.rgb = mix(vec3(1.0, 0.95, 0.85), vec3(1.0, 0.62, 0.30), k); }"
			node.material = shade
		if layer[0] > 0: # the same edge round the ball
			var r: float = 98 + layer[0] / 4.0
			letters.add_child(SHEET.make(func(c: PEN) -> void: c.ellipse(ball, 236 + layer[2], r, r, layer[1])))
		letters.add_child(node)
	letters.add_child(SHEET.make(func(c: PEN) -> void: _ball(c, ball, 236, 98, false)))
	# Amnesia: whole at the start, and gone towards the end.
	var name_node := Node2D.new()
	name_node.draw.connect(func() -> void:
		var at := 372.0
		for i in 7:
			var letter: String = "Amnesia"[i]
			var there: float = [1.0, 1.0, 1.0, 1.0, 0.94, 0.86, 0.74][i]
			var turn: float = [0.0, 0.0, 0.0, 0.02, -0.04, 0.07, 0.13][i]
			name_node.draw_set_transform(Vector2(at, 512 + [0, 0, 0, 0, -3, 3, -7][i]), turn)
			name_node.draw_string_outline(BOLD, Vector2.ZERO, letter, HORIZONTAL_ALIGNMENT_LEFT, -1, 142, 26, Color(INK, minf(there + 0.25, 1)))
			name_node.draw_string(BOLD, Vector2.ZERO, letter, HORIZONTAL_ALIGNMENT_LEFT, -1, 142, Color(Color("a9d3c4").lerp(BONE, 0.25), there))
			at += BOLD.get_string_size(letter, HORIZONTAL_ALIGNMENT_LEFT, -1, 142).x + 22)
	letters.add_child(name_node)
	letters.add_child(SHEET.make(func(c: PEN) -> void:
		var r := RAND.new(12)
		for i in 44:
			var k := r.next()
			var at := Vector2(1000 + k * 260, 474 - k * 60 + (r.next() - 0.5) * (90 + k * 50))
			var s := (9 - k * 6) * (0.6 + r.next() * 0.7)
			var turn := r.next() * TAU
			c.poly(range(4).map(func(q: int) -> Vector2: return at + Vector2.from_angle(turn + q * TAU / 4) * s), Color([Color("a9d3c4"), EMBER, BONE][i % 3], 0.95 - k * 0.6))))
