extends Node2D
## Draws what farm.gd knows: the roads and channels you made, beds, trees, flowers and the Pokémon at work.
## This node lies on the ground; things that stand up go into the sorted layer of kindle_view.gd.

const PEN := preload("res://game/pen.gd")
const RAND := preload("res://game/rand.gd")
const SHEET := preload("res://game/sheet.gd")
const FARM := preload("res://game/farm.gd")
const KINDLE := preload("res://game/kindle.gd")
const ART := preload("res://game/item_art.gd")
const DESIGNS := preload("res://game/designs.gd")
const FIG := preload("res://game/figures.gd")
const PLAN := Color(1, 0.75, 0.45, 0.6)
const WATER_PLAN := Color(0.55, 0.85, 0.95, 0.7)

var world: Node2D # kindle_view.gd
var farm: FARM

var _channels: Node2D
var _layers: Array[Node2D] = [] # edges, soil and middle of every road, and then the grit
var _dirt := {} # road -> [its line, a mesh in each layer]
var _tops := Node2D.new()
var _covers := {} # road -> {key, node, pen, task}: its planks or stones
var _soil: Node2D
var _plants: Array[Node2D] = []
var _flowers: Array[Node2D] = []
var _hands: Array[Dictionary] = []
var _version := -1
var _drawn := {} # node -> what it looked like when it was last drawn


func build(view: Node2D) -> void:
	world = view
	_channels = SHEET.make(_draw_channels)
	add_child(_channels)
	for i in DESIGNS.dirt().size() + 1:
		_layers.append(Node2D.new())
		add_child(_layers[i])
	add_child(_tops)
	_soil = SHEET.make(_field)
	add_child(_soil)
	for i in FARM.MOST.bed + FARM.MOST.hole:
		_plants.append(world._place(Vector2.ZERO, func(c: PEN) -> void: _plant(c, i)))



func step(delta: float) -> void:
	if farm.version != _version:
		_version = farm.version
		_refresh()
	_finish_covers()
	for i in _hands.size():
		var shown: bool = i < farm.hands.size()
		_hands[i].node.visible = shown
		if shown:
			var h := farm.hands[i]
			world._pose(_hands[i], h.at, h.heading, "Walk" if h.moving else "Idle", 1.0, delta)


func _refresh() -> void:
	_lay_dirt()
	_cover_roads()
	_look(_channels, _shown_ditches().hash())
	var beds := range(farm.plots.size()).filter(func(i: int) -> bool: return farm.plots[i].kind == "bed")
	_look(_soil, beds.map(func(i: int) -> Array: return [farm.plots[i].at, farm.plots[i].wet or farm.irrigated(i), world.game.look_of("bed:%d" % i)]))
	for i in _plants.size():
		_plants[i].visible = i < farm.plots.size()
		if _plants[i].visible:
			_plants[i].position = farm.plots[i].at
			_look(_plants[i], [farm.plots[i].kind, farm.plots[i].what, farm.plots[i].stage, farm.thirsty(i)])
	var fruit := []
	for i in farm.plots.size():
		if farm.is_tree(i) and farm.plots[i].what != "":
			fruit.append([farm.plots[i].at, [0.35, 0.6, 0.85, 1.0][mini(farm.plots[i].stage, 3)] * 0.62])
	world._shadows.of_fruit(fruit)
	while _flowers.size() < farm.flowers.size(): # as many as you like
		var i := _flowers.size()
		_flowers.append(world._place(Vector2.ZERO, func(c: PEN) -> void: DESIGNS.thing(c, "flower", i, world.game.look_of("flower:%d" % i) if i < farm.flowers.size() else 0)))
	for i in _flowers.size():
		_flowers[i].visible = i < farm.flowers.size()
		if _flowers[i].visible:
			_flowers[i].position = farm.flowers[i]
			_look(_flowers[i], world.game.look_of("flower:%d" % i))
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

## The roads there are, and with the preview on also the ones you planned, as "plan0" and on.
func shown_roads() -> Dictionary:
	if world.game.preview == "" or world.game.tool != "road":
		return farm.lines
	var out := farm.lines.duplicate()
	for i in farm.plans.road.size():
		out["plan%d" % i] = farm.plans.road[i]
	return out


func _shown_ditches() -> Array:
	return farm.ditches + farm.plans.ditch if world.game.preview != "" and world.game.tool == "ditch" else farm.ditches


## Every road has a mesh in each layer, so that all edges are below all soil and roads run into each other. Only a new
## road is drawn.
func _lay_dirt() -> void:
	var shown := shown_roads()
	for id: String in _dirt.keys():
		if not shown.has(id) or shown[id] != _dirt[id][0]:
			for node: Node2D in _dirt[id][1]:
				node.queue_free()
			_dirt.erase(id)
	for id: String in shown:
		if _dirt.has(id):
			continue
		var line: PackedVector2Array = shown[id]
		var nodes := []
		var looks := DESIGNS.dirt()
		for i in _layers.size():
			var pen := PEN.new()
			if i < looks.size():
				for part: Array in off_first_road(line, looks[i][1]):
					pen.line(part, (KINDLE.ROAD_HALF + looks[i][0]) * 2, looks[i][2])
			else:
				DESIGNS.grit(pen, line)
			if pen.vertex_count() == 0:
				continue
			var node := MeshInstance2D.new()
			node.mesh = pen.mesh()
			_layers[i].add_child(node)
			nodes.append(node)
		_dirt[id] = [line, nodes]


## The pieces of a line that stay off the road that was there already.
static func off_first_road(line: PackedVector2Array, gap: float) -> Array:
	if gap == 0:
		return [Array(line)]
	var out := [[]]
	for p in line:
		if not KINDLE.on_first_soil(p, gap):
			out[-1].append(p)
		elif not out[-1].is_empty():
			out.append([])
	return out.filter(func(part: Array) -> bool: return part.size() > 1)


## Planks and stones are many small shapes. They are worked out next to the game and shown when they are done.
func _cover_roads() -> void:
	var wanted := {}
	var under := [] # the covered roads before this one: where two meet, the older one goes on
	var shown := shown_roads()
	for id: String in ["main"] + shown.keys():
		var kind: String = world.game.preview if id.begins_with("plan") else farm.surface.get(id, "dirt")
		if kind == "dirt":
			continue
		var line: PackedVector2Array = KINDLE.road_line(id) if id == "main" else shown[id]
		wanted[id] = [line, kind, under.duplicate()]
		if id != "main":
			under.append(line)
	for id: String in _covers.keys():
		if not wanted.has(id) or wanted[id] != _covers[id].key:
			_drop_cover(id)
	for id: String in wanted:
		if _covers.has(id):
			continue
		var pen := PEN.new()
		var work := DESIGNS.cover.bind(pen, wanted[id][1], wanted[id][0], KINDLE.ROAD_HALF, wanted[id][2], id != "main")
		_covers[id] = {"key": wanted[id], "node": null, "pen": pen, "task": WorkerThreadPool.add_task(work)}


func _finish_covers() -> void:
	for id: String in _covers:
		var one: Dictionary = _covers[id]
		if one.task < 0 or not WorkerThreadPool.is_task_completed(one.task):
			continue
		WorkerThreadPool.wait_for_task_completion(one.task)
		one.task = -1
		if one.pen.vertex_count() > 0:
			one.node = MeshInstance2D.new()
			one.node.mesh = one.pen.mesh()
			_tops.add_child(one.node)
		one.pen = null


func _drop_cover(id: String) -> void:
	var one: Dictionary = _covers[id]
	if one.task >= 0:
		WorkerThreadPool.wait_for_task_completion(one.task)
	if one.node != null:
		one.node.queue_free()
	_covers.erase(id)


func _exit_tree() -> void:
	for id: String in _covers.keys():
		_drop_cover(id)



func _draw_channels(c: PEN) -> void:
	DESIGNS.channel(c, _shown_ditches())


func _field(c: PEN) -> void:
	for i in farm.plots.size():
		if farm.plots[i].kind != "bed":
			continue
		c.save()
		c.translate(farm.plots[i].at.x, farm.plots[i].at.y)
		DESIGNS.thing(c, "bed", farm.plots[i].wet or farm.irrigated(i), world.game.look_of("bed:%d" % i))
		c.restore()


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
	if i >= farm.plots.size():
		return
	var p: Dictionary = farm.plots[i]
	var tree := farm.is_tree(i)
	var r := RAND.new(i + 3)
	if tree and p.stage < 2: # once it is big, its roots have filled the hole
		DESIGNS.thing(c, "hole")
	if p.what == "":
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


# --- Above the dark ---

## The lines you have planned, and the trees that stand in their way.
func plan_marks(c: PEN, now: float) -> void:
	var glow := 0.65 + 0.35 * sin(now * 4)
	for kind: String in farm.plans:
		if farm.plans[kind].is_empty() or (world.game.preview != "" and world.game.tool == kind): # a preview shows the thing itself
			continue
		for line: PackedVector2Array in farm.plans[kind]:
			plan_line(c, line, kind)
		for tree: Dictionary in farm.in_way(kind):
			var p: Vector2 = world.to_screen(tree.at)
			if p.x > -40 and p.x < 680 and p.y > -20 and p.y < 480:
				var s: float = world._world.scale.x * tree.size
				c.ring(p.x, p.y - 62 * s, 44 * s, 3, Color(1, 0.56, 0.27, glow))
				c.ring(p.x, p.y, 13 * s, 2.4, Color(1, 0.56, 0.27, glow))


## A dashed line over the land. Nothing of it is worked out off the screen.
func plan_line(c: PEN, line: PackedVector2Array, kind: String) -> void:
	for i in line.size() - 1:
		var a: Vector2 = world.to_screen(line[i])
		if a.x < -30 or a.x > 670 or a.y < -30 or a.y > 390:
			continue
		c.line([a, a.lerp(world.to_screen(line[i + 1]), 0.55)], 3, PLAN if kind == "road" else WATER_PLAN)


## Flames running down the new roads while a Pokémon burns the grass away.
func burning(c: PEN, lines: Array, k: float, now: float) -> void:
	for line: PackedVector2Array in lines:
		for i in line.size():
			var there := float(i) / line.size()
			var heat := 1 - absf(there - k * 1.1) * 5
			if there < k * 1.1 and i % 2 == 0:
				heat = maxf(heat, 0.25)
			var p: Vector2 = world.to_screen(line[i])
			if heat <= 0 or p.x < -40 or p.x > 680 or p.y < -20 or p.y > 420:
				continue
			FIG.fire(c, p.x, p.y + 4, heat * 0.55, now + i)
