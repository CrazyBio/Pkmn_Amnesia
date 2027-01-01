extends Node2D
## Draws what farm.gd knows: the roads you made, the farmhouse, beds, channel, trees, flowers and the Pokémon at work.
## This node lies on the ground; things that stand up go into the sorted layer of kindle_view.gd.

const PEN := preload("res://game/pen.gd")
const RAND := preload("res://game/rand.gd")
const SHEET := preload("res://game/sheet.gd")
const FARM := preload("res://game/farm.gd")
const KINDLE := preload("res://game/kindle.gd")
const ART := preload("res://game/item_art.gd")
const FIG := preload("res://game/figures.gd")
const PETALS := [Color("f2d25c"), Color("e88aa8"), Color("f4f1e6"), Color("9aa8f0"), Color("ee8a54")]

var world: Node2D # kindle_view.gd
var farm: FARM

var _roads: Node2D
var _paving := {} # road -> its stones, laid when the game starts and shown when you pave it
var _soil: Node2D
var _house: Node2D
var _crate: Node2D
var _scarecrow: Node2D
var _plants: Array[Node2D] = []
var _flowers: Array[Node2D] = []
var _hands: Array[Dictionary] = []
var _version := -1
var _seeds := false
var _drawn := {} # node -> what it looked like when it was last drawn


func build(view: Node2D) -> void:
	world = view
	_roads = SHEET.make(_draw_roads)
	add_child(_roads)
	for id: String in ["main"] + KINDLE.ROADS.keys():
		var pen := PEN.new()
		_cobbles(pen, id)
		var node := MeshInstance2D.new()
		node.mesh = pen.mesh()
		node.visible = false
		add_child(node)
		_paving[id] = node
	_soil = SHEET.make(_field)
	add_child(_soil)
	_house = world._place(FARM.HOUSE, _farmhouse)
	_crate = world._place(FARM.CRATE, _box)
	_scarecrow = world._place(FARM.SCARECROW, _guard)
	for i in FARM.BEDS.size() + FARM.TREE_SPOTS.size():
		_plants.append(world._place(FARM.place(i), func(c: PEN) -> void: _plant(c, i)))
	for i in FARM.FLOWER_SPOTS.size():
		_flowers.append(world._place(FARM.FLOWER_SPOTS[i].at, func(c: PEN) -> void: _flower(c, i)))


func step(delta: float, has_seeds: bool) -> void:
	if farm.version != _version or has_seeds != _seeds:
		_version = farm.version
		_seeds = has_seeds
		_refresh()
	_house.modulate.a = move_toward(_house.modulate.a, 0.4 if world.is_behind(FARM.HOUSE, 58, 105) and farm.house else 1.0, delta * 4)
	for i in _hands.size():
		var shown: bool = i < farm.hands.size()
		_hands[i].node.visible = shown
		if shown:
			var h := farm.hands[i]
			world._pose(_hands[i], h.at, h.heading, "Walk" if h.moving else "Idle", 1.0, delta)


func _refresh() -> void:
	_soil.visible = farm.made
	_house.visible = farm.made
	_crate.visible = farm.house
	_scarecrow.visible = farm.scarecrow
	_look(_roads, farm.roads.hash())
	for id: String in _paving:
		_paving[id].visible = id in farm.paved
	_look(_house, farm.house)
	_look(_crate, ["oran", "cheri", "lum"].map(func(id: String) -> bool: return farm.crate.get(id, 0) > 0))
	_look(_soil, [farm.usable(0), farm.metres, range(FARM.BEDS.size()).map(func(i: int) -> bool: return farm.plots[i].wet or farm.irrigated(i))])
	for i in _plants.size():
		_plants[i].visible = farm.usable(i)
		_look(_plants[i], [farm.plots[i].what, farm.plots[i].stage, farm.thirsty(i)])
	for i in _flowers.size():
		_flowers[i].visible = i in farm.flowers or (_seeds and farm.flower_open(i))
		_look(_flowers[i], i in farm.flowers)
	while _hands.size() < farm.hands.size():
		_hands.append(world._animal(farm.hands[_hands.size()].dex))
	for i in farm.hands.size():
		if _hands[i].sprite.id != farm.hands[i].dex:
			_hands[i].sprite.become(farm.hands[i].dex)


## Drawing takes time, so only what looks different is drawn again.
func _look(node: Node2D, like: Variant) -> void:
	if not _drawn.has(node) or _drawn[node] != like:
		_drawn[node] = like
		node.queue_redraw()


# --- On the ground ---

## All edges first, then all soil, so roads run into each other. Edges stay off the road that was there already.
func _draw_roads(c: PEN) -> void:
	var half := KINDLE.NEW_ROAD_HALF
	for layer: Array in [[7, 23, Color("2f3a29")], [0, 12, Color("5b4933")], [-6, 0, Color("6d5840")]]:
		for id: String in farm.roads:
			var line := Array(KINDLE.road_line(id)).filter(func(p: Vector2) -> bool: return layer[1] == 0 or not KINDLE.on_first_soil(p, layer[1]))
			c.line(line, (half + layer[0]) * 2, layer[2])
	for id: String in farm.roads:
		_grit(c, id)


## Rows of stones across the road, one row after the other. Where two roads meet, the older one goes on.
func _cobbles(c: PEN, id: String) -> void:
	var line := KINDLE.middle_of(id)
	var half := (KINDLE.ROAD_HALF if id == "main" else KINDLE.NEW_ROAD_HALF) - 1.0
	var older: Array = {"door": ["farm"], "lane": ["farm"]}.get(id, [])
	var r := RAND.new(id.length() * 7 + 3)
	var stones := []
	var far := 0.0
	var next := 0.0
	var row := 0
	for i in line.size() - 1:
		var way := line[i].direction_to(line[i + 1])
		var long := line[i].distance_to(line[i + 1])
		while next < far + long:
			var middle := line[i] + way * (next - far)
			var across := 5 if id == "main" else 4
			var wide := half * 2 / across
			for k in across + row % 2:
				var off := -half + (k + (0.0 if row % 2 else 0.5)) * wide + (r.next() - 0.5) * 2
				var at := middle + way.orthogonal() * clampf(off, -half + 2.5, half - 2.5) + way * (r.next() - 0.5) * 2
				var turn := r.next()
				var tone := r.next()
				if KINDLE.in_ring(at, 1) or (id != "main" and KINDLE.on_first_soil(at, 3)) or older.any(func(o: String) -> bool: return KINDLE.gap_to_road(o, at) < KINDLE.NEW_ROAD_HALF + 2):
					continue
				var size := wide * (0.42 if k > 0 and k < across + row % 2 - 1 or row % 2 == 0 else 0.34)
				var shape := []
				for q in 7:
					shape.append(way.rotated(q / 7.0 * TAU + turn) * size * (0.94 + 0.16 * sin(q * 2.4 + turn * 9)))
				stones.append([at, shape, tone])
			next += 7.4
			row += 1
		far += long
	for s: Array in stones: # what lies between the stones
		c.ellipse(s[0].x, s[0].y, half * 0.42, half * 0.38, Color("39382f"))
	for s: Array in stones:
		c.poly(s[1].map(func(p: Vector2) -> Vector2: return s[0] + p), [Color("6b766f"), Color("77817a"), Color("828b81")][int(s[2] * 3) % 3])
		c.poly(s[1].map(func(p: Vector2) -> Vector2: return s[0] + p * 0.66 + Vector2(-0.5, -0.8)), [Color("87928a"), Color("929c92"), Color("9ea699")][int(s[2] * 3) % 3])


func _grit(c: PEN, id: String) -> void:
	var line := KINDLE.road_line(id)
	var half := KINDLE.NEW_ROAD_HALF
	var r := RAND.new(id.length())
	for i in 150:
		var p: Vector2 = line[int(r.next() * line.size())] + Vector2(r.next() - 0.5, r.next() - 0.5) * 26
		var a := r.next()
		if KINDLE.gap_to_road(id, p) > half - 3:
			continue
		if i % 5 == 0:
			c.ellipse(p.x, p.y, 1.4 + a * 1.6, 1 + a * 0.8, Color("8d8878"))
		else:
			c.ellipse(p.x, p.y, 1 + a * 4, 0.6 + a * 1.2, Color(Color("4c3c2a"), 0.55) if i % 2 else Color(Color("8a7253"), 0.45))


func _field(c: PEN) -> void:
	if not farm.usable(0):
		return
	# The channel, from the river inwards, with a branch round the beds it reaches.
	var bank := KINDLE.river_x(FARM.DITCH_Y) - KINDLE.RIVER_HALF + 6
	var field: float = FARM.BEDS[0].x + 23
	if farm.metres > 0:
		var ends := [[[bank, FARM.DITCH_Y], [field - (farm.metres - 1) * FARM.METRE, FARM.DITCH_Y]]]
		for i in FARM.BEDS.size():
			if farm.irrigated(i):
				var b: Vector2 = FARM.BEDS[i]
				var far: float = b.y + (-21 if i % 2 == 0 else 21)
				ends.append([[b.x + 23, FARM.DITCH_Y], [b.x + 23, far], [b.x - 23, far], [b.x - 23, FARM.DITCH_Y]])
		for layer: Array in [[9.5, Color("40372a")], [6.0, Color("2b6670")], [2.0, Color("5fa3a8")]]:
			for way: Array in ends:
				c.line(way, layer[0], layer[1])
	for i in FARM.BEDS.size():
		var b: Vector2 = FARM.BEDS[i]
		var wet: bool = farm.plots[i].wet or farm.irrigated(i)
		c.round_rect(Rect2(b.x - 19, b.y - 14, 38, 28), 5, Color("2b2119"))
		c.round_rect(Rect2(b.x - 17.5, b.y - 12.8, 35, 25), 4, Color("4a3524") if wet else Color("70543a"))
		for k in 4:
			var y := b.y - 9 + k * 6
			c.line([[b.x - 14, y + 1.6], [b.x + 14, y + 1.6]], 1.6, Color("33241a") if wet else Color("54402c"))
			c.line([[b.x - 14, y], [b.x + 14, y]], 1.8, Color("5d4430") if wet else Color("886a4a"))


# --- Standing up ---

func _leaves(c: PEN, r: RAND, x: float, y: float, rx: float, ry: float, count: int) -> void:
	c.ellipse(x, y, rx + 1.1, ry + 1.1, Color("0a1c17"))
	c.ellipse(x, y, rx, ry, Color("2b6643"))
	for i in count:
		var p := Vector2.from_angle(r.next() * TAU) * sqrt(r.next())
		ART.leaf(c, x + p.x * rx, y + p.y * ry, (r.next() - 0.5) * 7, -3 - r.next() * 3, Color("5da862") if p.y < 0 else Color("3b7d4e"))


func _drop(c: PEN, y: float) -> void:
	c.ellipse(0, y, 7, 7, Color("17110f"))
	c.ellipse(0, y, 6, 6, Color("efe3cc"))
	c.poly([[0, y - 4.4], [2.8, y + 0.8], [-2.8, y + 0.8]], Color("3f8fd0"))
	c.ellipse(0, y + 1.2, 2.8, 2.5, Color("3f8fd0"))


func _plant(c: PEN, i: int) -> void:
	var p: Dictionary = farm.plots[i]
	var tree := FARM.is_tree(i)
	var r := RAND.new(i + 3)
	if p.what == "":
		if tree: # a dug hole with a ring of stones
			c.ellipse(0, 0, 15, 8.5, Color("2b2119"))
			c.ellipse(0, 0.6, 12.5, 6.6, Color("5d4430"))
			for k in 9:
				var at := Vector2.from_angle(k / 9.0 * TAU) * Vector2(14.5, 8)
				c.ellipse(at.x, at.y, 2.6, 2, Color("87928a"))
		return
	var ripe := farm.ripe(i)
	if tree:
		var size: float = [0.35, 0.6, 0.85, 1.0][mini(p.stage, 3)]
		c.ellipse(5 * size, 1, 25 * size, 8 * size, Color(0.01, 0.04, 0.04, 0.45))
		c.line([[0, 1], [0, -36 * size]], 7 * size + 1.6, Color("17110f"))
		c.line([[0, 1], [0, -36 * size]], 7 * size, Color("6a4c34"))
		for l: Array in [[-13, -42, 15, 12], [13, -43, 15, 12], [0, -56, 17, 13]]:
			_leaves(c, r, l[0] * size, l[1] * size, l[2] * size, l[3] * size, 16)
		if ripe:
			for b: Array in [[-19, -40], [-8, -46], [-12, -34], [4, -38], [15, -47], [20, -37], [-5, -60], [8, -56]]:
				ART.berry(c, p.what, b[0], b[1], 3.6)
	else:
		for k in 3:
			var x := -11 + k * 11.0
			if p.what == "wheat" and p.stage > 0:
				for n in 3:
					var root := x - 3 + n * 3.0
					if ripe:
						ART.ear(c, root, 5 - n % 2 * 2, 22 + n % 2 * 3, (n - 1) * 3.5)
					else:
						c.line([[root, 5], [root + (n - 1) * 1.5, -6], [root + (n - 1) * 3.4, -11 - n % 2 * 3]], 1.7, Color("7fb556") if n % 2 else Color("5f9a48"))
				continue
			match int(p.stage):
				0:
					ART.leaf(c, x, 3, -4, -6, Color("6fb65a"))
					ART.leaf(c, x, 3, 4, -7, Color("8bcf6d"))
				1:
					_leaves(c, r, x, -3, 5.6, 6.4, 7)
				_:
					_leaves(c, r, x, -5, 6.2, 8.4, 9)
					ART.berry(c, p.what, x - 2.4, -3, 2.8)
					ART.berry(c, p.what, x + 2.6, -7, 2.8)
	if farm.thirsty(i):
		_drop(c, -30 if not tree else -34 - p.stage * 14.0)


func _flower(c: PEN, i: int) -> void:
	if i not in farm.flowers: # a place where one can go
		c.ellipse(0, 0, 10, 5.5, Color("efe3cc"))
		c.ellipse(0, 0, 8.6, 4.4, Color("5d4430"))
		return
	c.ellipse(1, 1, 12, 4.5, Color(0.01, 0.04, 0.04, 0.4))
	var color: Color = PETALS[i % PETALS.size()]
	for b: Array in [[-7, -11], [7, -12], [0, -18], [-3, -6], [5, -5]]:
		c.line([[b[0] * 0.4, 0], [b[0], b[1]]], 1.4, Color("4f8f4a"))
		ART.leaf(c, b[0] * 0.5, b[1] * 0.4, signf(b[0] + 0.1) * 5, -2, Color("5da862"))
		for k in 5:
			var at := Vector2(b[0], b[1]) + Vector2.from_angle(k / 5.0 * TAU - 0.3) * 2.7
			c.ellipse(at.x, at.y, 2, 2, color)
		c.ellipse(b[0], b[1], 1.5, 1.4, Color("8a5a2c") if i % 5 != 4 else Color("ffe9a8"))


func _farmhouse(c: PEN) -> void:
	if not farm.house: # pegs and string where it will stand
		var corners := [Vector2(-46, -34), Vector2(46, -34), Vector2(46, 0), Vector2(-46, 0)]
		for i in 4:
			c.line([corners[i] - Vector2(0, 7), corners[(i + 1) % 4] - Vector2(0, 7)], 1, Color("efe3cc"))
		for p: Vector2 in corners:
			c.line([p, p - Vector2(0, 10)], 4.2, ART.INK)
			c.line([p, p - Vector2(0, 10)], 2.8, Color("a5805a"))
		return
	c.ellipse(4, -4, 60, 14, Color(0.01, 0.04, 0.04, 0.45))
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


func _box(c: PEN) -> void:
	c.ellipse(2, 1, 17, 5, Color(0.01, 0.04, 0.04, 0.45))
	c.rect(-14, -17, 28, 18, ART.INK)
	c.poly([[-14, -17], [-11, -23], [11, -23], [14, -17]], ART.INK)
	c.poly([[-12.4, -17], [-10, -21.8], [10, -21.8], [12.4, -17]], Color("3b2a1d"))
	var n := 0
	for id: String in ["oran", "cheri", "lum"]:
		if farm.crate.get(id, 0) > 0:
			for k in 2:
				ART.berry(c, id, -8 + n * 3.4, -19 - k * 1.4, 2.9)
				n += 1
	for k in 3:
		c.rect(-12.8, -16 + k * 5.4, 25.6, 4.7, Color("a5805a") if k % 2 else Color("957150"))
	c.rect(-12.8, -16, 3, 16, Color("7a5a3c"))
	c.rect(9.8, -16, 3, 16, Color("7a5a3c"))


func _guard(c: PEN) -> void:
	c.ellipse(1, 0, 11, 4, Color(0.01, 0.04, 0.04, 0.45))
	c.line([[0, 0], [0, -44]], 4.4, ART.INK)
	c.line([[0, 0], [0, -44]], 3, Color("7a5c3e"))
	c.line([[-18, -30], [18, -32]], 4.2, ART.INK)
	c.line([[-18, -30], [18, -32]], 2.8, Color("7a5c3e"))
	c.poly([[-15, -35], [15, -37], [16, -27], [9, -26], [10, -12], [4, -15], [0, -11], [-5, -15], [-10, -12], [-9, -25], [-16, -25]], ART.INK)
	c.poly([[-13.6, -34], [13.8, -35.8], [14.6, -28], [7.8, -27], [8.6, -14.6], [4, -16.8], [0, -13], [-5, -16.8], [-8.6, -14.4], [-7.8, -26], [-14.6, -26.2]], Color("4d6f7a"))
	c.rect(-2, -26, 6, 6, Color("b56a4c"))
	for x: float in [-18.0, 18.0]:
		for k in 3:
			c.line([[x, -31], [x + signf(x) * 5, -34 + k * 3]], 1.2, Color("dcc685"))
	c.ellipse(0, -43, 8, 8, ART.INK)
	c.ellipse(0, -43, 6.8, 6.8, Color("dcc685"))
	c.line([[-3.6, -45], [-1.6, -43]], 1.1, ART.INK)
	c.line([[1.6, -43], [3.6, -45]], 1.1, ART.INK)
	c.line([[-3, -39.6], [3, -39.6]], 1, ART.INK)
	c.poly([[-13, -48], [13, -48], [6, -51], [4, -60], [-5, -59], [-6, -51]], ART.INK)
	c.poly([[-10.6, -49], [10.4, -49], [5, -52], [3, -58.6], [-4, -57.8], [-5, -52]], Color("7c5b34"))


# --- Above the dark ---

## The trees that stand in the way of what you chose, and the line of the road.
func plan_marks(c: PEN, now: float) -> void:
	if farm.plan == "":
		return
	var glow := 0.65 + 0.35 * sin(now * 4)
	if KINDLE.ROADS.has(farm.plan):
		var line := KINDLE.road_line(farm.plan)
		for i in range(0, line.size() - 1, 2):
			c.line([world.to_screen(line[i]), world.to_screen(line[i + 1])], 3, Color(1, 0.75, 0.45, 0.55))
	elif farm.plan == "area":
		var box := FARM.AREA
		var corners := [box.position, Vector2(box.end.x, box.position.y), box.end, Vector2(box.position.x, box.end.y)]
		for i in 4:
			c.line([world.to_screen(corners[i]), world.to_screen(corners[(i + 1) % 4])], 2.4, Color(1, 0.75, 0.45, 0.55))
	for tree: Dictionary in farm.in_way(farm.plan):
		var p: Vector2 = world.to_screen(tree.at)
		if p.x > -40 and p.x < 680 and p.y > -20 and p.y < 480:
			var s: float = world._world.scale.x * tree.size
			c.ring(p.x, p.y - 62 * s, 44 * s, 3, Color(1, 0.56, 0.27, glow))
			c.ring(p.x, p.y, 13 * s, 2.4, Color(1, 0.56, 0.27, glow))


## Flames running down a road while a Pokémon burns the grass away.
func burning(c: PEN, id: String, k: float, now: float) -> void:
	var line := KINDLE.road_line(id)
	for i in line.size():
		var there := float(i) / line.size()
		var heat := 1 - absf(there - k * 1.1) * 5
		if there < k * 1.1 and i % 2 == 0:
			heat = maxf(heat, 0.25)
		if heat <= 0:
			continue
		var p: Vector2 = world.to_screen(line[i])
		FIG.fire(c, p.x, p.y + 4, heat * 0.55, now + i)
