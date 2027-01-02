extends Node2D
## Draws what farm.gd knows: the roads and channels you made, beds, trees, flowers and the Pokémon at work.
## This node lies on the ground; things that stand up go into the sorted layer of kindle_view.gd.

const FORMS := preload("res://game/forms.gd")
const PEN := preload("res://game/pen.gd")
const RAND := preload("res://game/rand.gd")
const SHEET := preload("res://game/sheet.gd")
const FARM := preload("res://game/farm.gd")
const KINDLE := preload("res://game/kindle.gd")
const ART := preload("res://game/item_art.gd")
const DESIGNS := preload("res://game/designs.gd")
const GREENS := preload("res://game/greens.gd")
const PATHS := preload("res://game/paths.gd")
const FIG := preload("res://game/figures.gd")
const PLAN := Color(1, 0.75, 0.45, 0.6)
const WATER_PLAN := Color(0.55, 0.85, 0.95, 0.7)
const FENCE_PLAN := Color(0.93, 0.85, 0.66, 0.8)
const PIECE := 24.0 # units of fence that are sorted as one thing

var world: Node2D # kindle_view.gd
var farm: FARM

var _channels: Node2D
var _layers: Array[Node2D] = [] # edges, soil and middle of every road, and then the grit
var _dirt := {} # road -> [its line, a mesh in each layer]
var _tops := Node2D.new()
var _covers := {} # road -> {key, node, pen, task}: its planks or stones
var _cover_order := [] # the covered roads, the oldest first
var _soil: Node2D
var _plants: Array[Node2D] = []
var _flowers: Array[Node2D] = []
var _nets: Array[Node2D] = []
var _fences := {} # line -> what stands there, and its shadows
var _hands: Array[Dictionary] = []
var _version := -1
var _drawn := {} # node -> what it looked like when it was last drawn


func build(view: Node2D) -> void:
	world = view
	_channels = SHEET.make(_draw_channels)
	add_child(_channels)
	for i in PATHS.dirt().size() + 1:
		_layers.append(Node2D.new())
		add_child(_layers[i])
	add_child(_tops)
	_soil = SHEET.make(_field)
	add_child(_soil)
	# Godot forgets where a stamped mesh was moved to when it works out what is on the screen.
	RenderingServer.canvas_item_set_custom_rect(_soil.get_canvas_item(), true, Rect2(Vector2.ZERO, KINDLE.SIZE))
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
	_stand_fences()
	_look(_channels, _shown_ditches().hash())
	var beds := range(farm.plots.size()).filter(func(i: int) -> bool: return farm.plots[i].kind == "bed")
	_look(_soil, beds.map(func(i: int) -> Array: return [farm.plots[i].at, farm.plots[i].wet or farm.irrigated(i)]))
	for i in _plants.size():
		_plants[i].visible = i < farm.plots.size()
		if _plants[i].visible:
			_plants[i].position = farm.plots[i].at
			_look(_plants[i], [farm.plots[i].kind, farm.plots[i].what, farm.plots[i].stage, farm.thirsty(i), farm.plots[i].trap, farm.plots[i].berry])
	var fruit := []
	for i in farm.plots.size():
		if farm.is_tree(i) and farm.plots[i].what != "":
			fruit.append([farm.plots[i].at, [0.35, 0.6, 0.85, 1.0][mini(farm.plots[i].stage, 3)] * 0.62])
	world._shadows.of_fruit(fruit)
	while _flowers.size() < farm.flowers.size(): # as many as you like
		var i := _flowers.size()
		_flowers.append(world._place(Vector2.ZERO, func(c: PEN) -> void: DESIGNS.stamp(c, "flower", i, world.game.look_of("flower:%d" % i) if i < farm.flowers.size() else 0)))
	for i in _flowers.size():
		_flowers[i].visible = i < farm.flowers.size()
		if _flowers[i].visible:
			_flowers[i].position = farm.flowers[i]
			_look(_flowers[i], world.game.look_of("flower:%d" % i))
	while _nets.size() < farm.nets.all.size():
		var i := _nets.size()
		_nets.append(world._place(Vector2.ZERO, func(c: PEN) -> void:
			if i < farm.nets.all.size():
				DESIGNS.stamp(c, "net", [farm.nets.heap(i), farm.nets.worn_out(i)])))
	for i in _nets.size():
		_nets[i].visible = i < farm.nets.all.size()
		if _nets[i].visible:
			_nets[i].position = farm.nets.all[i].at
			_look(_nets[i], [farm.nets.heap(i), farm.nets.worn_out(i)])
	while _hands.size() < farm.hands.size():
		_hands.append(world._animal(farm.hands[_hands.size()].dex))
	for i in farm.hands.size():
		if _hands[i].sprite.id != FORMS.of(farm.hands[i].dex):
			_hands[i].sprite.become(FORMS.of(farm.hands[i].dex))


## Drawing takes time, so only what looks different is drawn again.
func _look(node: Node2D, like: Variant) -> void:
	if not _drawn.has(node) or _drawn[node] != like:
		_drawn[node] = like
		node.queue_redraw()


## The fences there are, and the ones you are drawing. Only a new one is made.
func _stand_fences() -> void:
	var wanted := {}
	for i in farm.fences.size():
		wanted[farm.fences[i].line] = true
	if world.game.tool == "fence" and world.game.preview != "":
		for line: PackedVector2Array in farm.plans.fence:
			wanted[line] = true
	for key: PackedVector2Array in _fences.keys():
		if not wanted.has(key):
			for node: Node in _fences[key]:
				node.queue_free()
			_fences.erase(key)
	for key: PackedVector2Array in wanted:
		if not _fences.has(key):
			_fences[key] = _stand(key)


func _stand(line: PackedVector2Array) -> Array:
	var ends := DESIGNS.along(line, PIECE).map(func(one: Array) -> Vector2: return one[0])
	if ends.size() > 1 and ends[-1].distance_to(line[-1]) < PIECE / 2: # no little stump at the end
		ends[-1] = line[-1]
	else:
		ends.append(line[-1])
	var out := []
	for i in ends.size() - 1:
		var foot: Vector2 = (ends[i] + ends[i + 1]) / 2
		var pen := PEN.new()
		DESIGNS.fence(pen, ends[i] - foot, ends[i + 1] - foot, i)
		var node := MeshInstance2D.new()
		node.mesh = pen.mesh()
		node.position = foot
		world._sorted.add_child(node)
		var cast: MeshInstance2D = world._shadows._still(node.mesh)
		cast.position = foot
		out.append_array([node, cast])
	return out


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
		var layers := PATHS.dirt()
		for i in _layers.size():
			var pen := PEN.new()
			if i < layers.size():
				pen.line(Array(line), (KINDLE.ROAD_HALF + layers[i][0]) * 2, layers[i][1])
			else:
				PATHS.grit(pen, line)
			if pen.vertex_count() == 0:
				continue
			var node := MeshInstance2D.new()
			node.mesh = pen.mesh()
			_layers[i].add_child(node)
			nodes.append(node)
		_dirt[id] = [line, nodes]


## Planks and stones are many small shapes. They are worked out next to the game and shown when they are done.
func _cover_roads() -> void:
	var wanted := {}
	var under := [] # the covered roads before this one: where two meet, the older one goes on
	var shown := shown_roads()
	for id: String in shown.keys():
		var kind: String = world.game.preview if id.begins_with("plan") else farm.surface.get(id, "dirt")
		if kind == "dirt":
			continue
		var line: PackedVector2Array = shown[id]
		wanted[id] = [line, kind, under.duplicate()]
		under.append(line)
	for id: String in _covers.keys():
		if not wanted.has(id) or wanted[id] != _covers[id].key:
			_drop_cover(id)
	_cover_order = wanted.keys()
	for id: String in wanted:
		if _covers.has(id):
			continue
		var pen := PEN.new()
		var work := PATHS.cover.bind(pen, wanted[id][1], wanted[id][0], KINDLE.ROAD_HALF, wanted[id][2])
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
			# An older road lies over a newer one, which ends under it.
			var older := _cover_order.slice(0, _cover_order.find(id))
			var at := _covers.keys().filter(func(other: String) -> bool: return other != id and _covers[other].node != null and other not in older).size()
			_tops.add_child(one.node)
			_tops.move_child(one.node, mini(at, _tops.get_child_count() - 1))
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
		DESIGNS.stamp(c, "bed", farm.plots[i].wet or farm.irrigated(i))
		c.restore()


# --- Standing up ---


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
	if tree and p.stage < 2: # once it is big, its roots have filled the hole
		DESIGNS.stamp(c, "hole")
	if p.what != "":
		GREENS.stamp(c, p.what, mini(p.stage, 3 if tree else 2), tree)
	if p.trap: # at the corner of the field
		c.ellipse(21, 16, 11, 4, Color(0.01, 0.04, 0.04, 0.45))
		ART.stamp(c, "trap", 20, 5)
	if p.berry != "": # a little sign says what the plot is kept for
		c.ellipse(-24, 17, 7, 2.6, Color(0.01, 0.04, 0.04, 0.45))
		c.line([[-25, 17], [-25, 2]], 4.2, ART.INK)
		c.line([[-25, 17], [-25, 2]], 2.4, Color("8a6a48"))
		c.round_rect(Rect2(-35, -9, 20, 16), 3, ART.INK)
		c.round_rect(Rect2(-33.8, -7.8, 17.6, 13.6), 2, Color("d9bd92"))
		c.save()
		c.translate(-25, -1)
		c.scale(0.4, 0.4)
		ART.stamp(c, p.berry, 0, 0)
		c.restore()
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
		c.line([a, a.lerp(world.to_screen(line[i + 1]), 0.55)], 3, {"road": PLAN, "ditch": WATER_PLAN, "fence": FENCE_PLAN}[kind])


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
