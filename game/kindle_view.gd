extends Node2D
## Top screen in Kindle Hollow: the world from above, sorted by depth, under a dark that the fire pushes back.

const FORMS := preload("res://game/forms.gd")
const PEN := preload("res://game/pen.gd")
const RAND := preload("res://game/rand.gd")
const FIG := preload("res://game/figures.gd")
const TRAINER := preload("res://game/trainer.gd")
const SHEET := preload("res://game/sheet.gd")
const KINDLE := preload("res://game/kindle.gd")
const FRIEND := preload("res://game/friend.gd")
const CAMP := preload("res://game/camp.gd")
const LURE := preload("res://game/lure.gd")
const BIRDS := preload("res://game/birds.gd")
const FARM := preload("res://game/farm.gd")
const FARM_VIEW := preload("res://game/farm_view.gd")
const ART := preload("res://game/item_art.gd")
const DESIGNS := preload("res://game/designs.gd")
const GREENS := preload("res://game/greens.gd")
const PATHS := preload("res://game/paths.gd")
const FALLS := preload("res://game/falls.gd")
const LAYOUT := preload("res://game/layout.gd")
const LAND := preload("res://game/land_art.gd")
const SKY := preload("res://game/sky.gd")
const HOME := preload("res://game/home.gd")
const MINE := preload("res://game/mine.gd")
const WILD := preload("res://game/wild.gd")
const CAVE := preload("res://game/cave.gd")
const TOWN := preload("res://game/town.gd")
const BOARD := preload("res://game/board.gd")
const DARK := preload("res://game/dark.gdshader")
const GRASS := preload("res://game/grass.gdshader")
const TREE := preload("res://game/tree.gdshader")
const WATER := preload("res://game/water.gdshader")
const WALKER := preload("res://game/walker.gd")
const SHADOWS := preload("res://game/shadows.gd")

const SCREEN := Vector2(640, 360)
const ZOOM := 1.12
const TORCH := preload("res://game/torch.gdshader")
const TORCH_REACH := 105.0
const LIGHT_CELL := 6.0 # units of land per pixel in the picture of the torchlight
const WATER_ROUND := 28900.0
const BRIGHTNESS := 0.5 # of the glow round the fire; how bright the land is at every hour is in sky.gd
const YOU := 0.95 # your size
const PIXEL := 5 / 3.0 # base pixels per sprite pixel: five of the Thor's, so they stay square
const TUFT := Vector2(9, 8) # room per tuft of grass
const PATCH := 6.0 # grass is cleared in squares of this size
const TALL := {"home": [72.0, 125.0], "house": [72.0, 131.0], "board": [36.0, 79.0], "pot": [38.0, 66.0], "market": [44.0, 84.0], "nursery": [72.0, 108.0], "loom": [66.0, 104.0], "spinda": [46.0, 92.0], "shrine": [54.0, 112.0], "honey": [46.0, 100.0], "lab": [62.0, 124.0], "dojo": [58.0, 88.0]} # see-through while you are behind it: [half the width, height]
const BAND := 12.0 # grass is sorted with the rest in strips this high
const CHUNK := 360.0 # and this wide, so that what is off screen is skipped
const TREE_KINDS := 6
const WEAVING := [Vector2(-30, 2), Vector2(30, 2)] # where the bugs sit at the loom
const TRAINING := [Vector2(-32, 34), Vector2(32, 34), Vector2(-32, 58), Vector2(32, 58)] # and who trains at the dojo
const SWAYS := 4
const FOLLOW := 12.0 # how tightly the camera follows; it lags 2 / FOLLOW seconds behind
const JUMP := 160.0 # further than this it doesn't travel, it is just there

var hollow: KINDLE
var friend: FRIEND
var camp: CAMP
var lures: Array[LURE]
var birds: BIRDS
var farm: FARM
var sky: SKY
var home: HOME
var mine: MINE
var wilds: Array[WILD]
var town: TOWN
var board: BOARD
var game: Node
var scene: CAVE # while the rock face comes down
var here_for := 0.0
var now := 0.0

var _camera := Vector2.ZERO
var _camera_going := Vector2.ZERO
var _glow := 0.0 # follows the number of sticks smoothly, 0 to 1
var _world := Node2D.new()
var _sorted := Node2D.new()
var _player: Node2D
var _friend: Dictionary
var _visitors: Array[Dictionary] = []
var _flock: Array[Dictionary] = []
var _things := {} # name in KINDLE.spots -> what stands there
var _spots_were := -1 # farm.version when they were put in place
var _looked := {} # name -> what it looked like when it was last drawn
var _ghost: Node2D # what you are finding a place for
var _ghost_was := ""
var _ghost_look := 0
var _book: Node2D
var _rock: Node2D
var _rubble: Node2D
var _rock_was := -1
var _miners: Array[Dictionary] = []
var _wild: Array[Dictionary] = []
var _tone := Color.WHITE # the light of the day on everything
var _you_were := Vector2.ZERO
var _trimmed := false # the fire has its cut stones
var _step := 0.0 # your walk cycle, moved on by distance
var _pace := 0.0
var _view := TRAINER.View.SIDE
var _berries: Node2D
var _bushes := {}
var _hearth: Node2D
var _circle: Node2D # the circle round the fire, over every road
var _circle_was := ""
var _falls := FALLS.new()
var _teacher: Dictionary # Spinda behind its counter
var _weavers: Array[Dictionary] = [] # the bugs at the loom
var _trainees: Array[Dictionary] = [] # who trains at the dojo
var _cook: Dictionary # the fire Pokémon at the cooking station
var _keeper: Dictionary # Combee in The Honey Pot
var _seller: Dictionary # Meowth behind its counter
var _nest: Array[Dictionary] = [] # who is in the nursery: Happiny, the fire Pokémon and two that rest
var _added: Node2D # the sticks you put round the fire
var _warm: Node2D
var _sticks_were := -1
var _strips := [] # grass nodes by band and chunk
var _farm := FARM_VIEW.new()
var _shadows := SHADOWS.new()
var _casts := {} # what stands there -> its shadow
var _tufts := {} # square of land -> [[grass, number of the tuft, where it stands]]
var _bare := {} # square of land -> how many things lie on it
var _covered := {} # thing -> the squares it covers
var _cleared := -1
var _falling: Array[Dictionary] = []
var _rising: Array[Dictionary] = [] # trees that come back
var _thin: Array = [] # the trees that a preview hides
var _woods_were := -1
var _steam: Node2D
var _shown := Rect2i() # the bands and chunks that are switched on
var _bushes_drawn := {}
var _trees := {} # KINDLE.key -> {tree, node}
var _faded := {}
var _grass := ShaderMaterial.new()
var _water := ShaderMaterial.new()
var _sways: Array[ShaderMaterial] = []
var _dark := ColorRect.new()
var _flames: Array[ShaderMaterial] = []
var _torches := {} # place -> what stands there
var _lit: Array[Vector2] = [] # what is in the picture of the light: torches, and the windows of houses
var _light_size := Vector2i(ceili(KINDLE.SIZE.x / LIGHT_CELL), ceili(KINDLE.SIZE.y / LIGHT_CELL))
var _light := PackedByteArray()
var _light_picture: ImageTexture
var _posts := {} # design -> the torch without its flame
var _flame: ArrayMesh
var _torch_version := -1


func _ready() -> void:
	add_child(_world)
	# A speck of river and one of waterfall under the ground at the fire. A phone needs 70 ms to get a shader ready the first time it is
	# drawn: this way that happens behind the fade, and not when the river comes into view.
	_water.shader = WATER
	var speck := Polygon2D.new()
	speck.polygon = PackedVector2Array([Vector2.ZERO, Vector2(3, 0), Vector2(3, 3), Vector2(0, 3)])
	speck.position = KINDLE.CENTRE + Vector2(60, 30)
	speck.material = _water
	_world.add_child(speck)
	var drop := MeshInstance2D.new()
	drop.mesh = FALLS.spray()
	drop.scale = Vector2(0.02, 0.02)
	drop.position = KINDLE.CENTRE + Vector2(50, 30)
	drop.material = _falls.material_of
	_world.add_child(drop)
	_kindle()
	_world.add_child(SHEET.make(_ground))
	_world.add_child(_farm)
	_circle = SHEET.make(func(c: PEN) -> void:
		if _circle_was != "":
			PATHS.circle(c, _circle_was))
	_circle.position = KINDLE.CENTRE
	_world.add_child(_circle)
	_flow()
	_world.add_child(SHEET.make(_banks))
	_world.add_child(SHEET.make(PATHS.mountain))
	_world.add_child(_falls)
	_rock = SHEET.make(func(c: PEN) -> void: LAND.face(c, maxi(_rock_was, 0)))
	_rock.position = Vector2(KINDLE.MINE_X, KINDLE.cliff(KINDLE.MINE_X))
	_world.add_child(_rock)
	_world.add_child(_shadows)
	_sorted.y_sort_enabled = true
	_world.add_child(_sorted)
	_sow()
	_plant()
	_hearth = _place(KINDLE.CENTRE + Vector2(0, 7.9), _stones)
	_place(KINDLE.CENTRE + Vector2(0, 8), _fire, true)
	_added = _place(KINDLE.CENTRE + Vector2(0, 8.1), _sticks)
	for id: String in KINDLE.SPOTS:
		_things[id] = _place(KINDLE.SPOTS[id], func(c: PEN) -> void: _picture(c, id))
		_casts[id] = _shadows.of_thing(func(c: PEN) -> void:
			if id == "dojo": # its paving throws none
				DESIGNS.stamp(c, "dojo_gate", _state(id))
			else:
				_picture(c, id))
		_casts[id].visible = false # until we know that it is there
	_steam = _place(KINDLE.SPOTS.pot, _draw_steam, true)
	_book = _place(KINDLE.BOOK, func(c: PEN) -> void: DESIGNS.thing(c, "book"))
	_ghost = _place(Vector2.ZERO, func(c: PEN) -> void:
		if _ghost_was != "":
			_picture(c, _ghost_was))
	_ghost.modulate.a = 0.8
	for b: Dictionary in KINDLE.BUSHES:
		_bushes[b.id] = _place(b.at, func(c: PEN) -> void: _bush(c, b.id))
		_casts[b.id] = _shadows.of_thing(func(c: PEN) -> void:
			c.ellipse(0, -14, 33, 19, Color.WHITE)
			c.ellipse(2, -25, 23, 13, Color.WHITE))
		_casts[b.id].position = b.at
	_farm.build(self)
	_player = _place(Vector2.ZERO, _draw_player, true)
	_berries = _place(Vector2.ZERO, _draw_berries, true)
	_friend = _animal(FRIEND.EEVEE)
	_cook = _animal(LURE.COMERS.cheri[0])
	_seller = _animal(TOWN.MEOWTH)
	_teacher = _animal(TOWN.SPINDA)
	_keeper = _animal(TOWN.COMBEE)
	for i in WEAVING.size():
		_weavers.append(_animal(10))
	for i in TRAINING.size():
		_trainees.append(_animal(10))
	for i in 4:
		_nest.append(_animal(TOWN.HAPPINY))
	for i in CAMP.MOST_BOWLS:
		_visitors.append(_animal(FRIEND.EEVEE))
	for dex: int in LURE.COMERS.wheat:
		_flock.append(_animal(dex))
	for kind: String in WILD.KINDS:
		_wild.append(_animal(WILD.KINDS[kind][0]))
	_rubble = SHEET.make(_falling_rock, true)
	_rubble.position = Vector2(KINDLE.MINE_X, KINDLE.cliff(KINDLE.MINE_X))
	_rubble.visible = false
	_world.add_child(_rubble)
	_dark.size = SCREEN
	_dark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dark.material = ShaderMaterial.new()
	_dark.material.shader = DARK
	_dark.material.set_shader_parameter("brightness", BRIGHTNESS)
	_dark.material.set_shader_parameter("torches", _light_picture)
	add_child(_dark)
	_warm = SHEET.make(func(c: PEN) -> void: c.glow(0, 0, 100, Color8(255, 120, 46), 0.3 * BRIGHTNESS), false, true)
	add_child(_warm)
	TRAINER.prepare()
	add_child(SHEET.make(_over_the_dark, true))


func _place(at: Vector2, painter: Callable, live := false) -> Node2D:
	var sheet := SHEET.make(painter, live)
	sheet.position = at
	_sorted.add_child(sheet)
	return sheet


## A walking Pokémon with its shadow.
func _animal(dex: int) -> Dictionary:
	var node := Node2D.new()
	var shadow := SHEET.make(func(c: PEN) -> void: c.ellipse(0, 0, 13, 4.5, _shade(0.5)))
	var sprite := WALKER.new()
	sprite.become(dex)
	sprite.scale = Vector2.ONE * PIXEL / ZOOM
	node.add_child(shadow)
	node.add_child(sprite)
	_sorted.add_child(node)
	return {"node": node, "shadow": shadow, "sprite": sprite, "was": Vector2.ZERO}


func _pose(animal: Dictionary, at: Vector2, heading: Vector2, anim: String, alpha: float, delta: float) -> void:
	animal.node.visible = alpha > 0
	animal.node.position = at
	animal.node.modulate.a = alpha
	animal.sprite.position.y = -KINDLE.hop(at) # over a fence, for who may
	animal.sprite.play(anim, heading, delta, at.distance_to(animal.was))
	animal.was = at
	animal.shadow.position = animal.sprite.drift() * animal.sprite.scale


func enter() -> void:
	here_for = 0.0
	_farm.farm = farm
	_farm._version = -1
	_torch_version = -1
	_spots_were = -1
	_cleared = -1
	scene = null
	_falling.clear()
	_rising.clear()
	_thin = []
	_woods_were = farm.woods
	_shadows.count_trees()
	for k: int in _trees:
		_trees[k].node.scale = Vector2.ONE * _trees[k].tree.size
		_trees[k].node.visible = not KINDLE.is_felled(_trees[k].tree)
		_trees[k].node.rotation = 0
		_trees[k].node.modulate.a = 1
	_clear_grass()
	_glow = camp.sticks / float(CAMP.MAX_STICKS)
	_you_were = hollow.at
	_camera = Vector2(-9999, 0)


func step(delta: float, clock: float) -> void:
	now = clock
	here_for += delta
	_glow = lerpf(_glow, camp.sticks / float(CAMP.MAX_STICKS), 1 - exp(-delta * 2))
	var went := hollow.at.distance_to(_you_were)
	_you_were = hollow.at
	_step += went / TRAINER.stride(hollow.heading) / YOU
	_pace = move_toward(_pace, 1.0 if went > 20 * delta else 0.0, delta / 0.1)
	_view = TRAINER.view_for(hollow.heading, _view)
	_player.position = hollow.at
	var doing := "Walk" if friend.moving else ("Eat" if friend.phase == FRIEND.Phase.EATING else "Idle")
	if _friend.sprite.id != FORMS.of(FRIEND.EEVEE):
		_friend.sprite.become(FORMS.of(FRIEND.EEVEE))
	_pose(_friend, friend.at, friend.heading, doing, friend.shown(), delta)
	_berries.visible = friend.berries != null
	if friend.berries != null:
		_berries.position = friend.berries
	for i in lures.size():
		var lure := lures[i]
		if lure.phase != LURE.Phase.NONE and _visitors[i].sprite.id != lure.dex:
			_visitors[i].sprite.become(lure.dex)
			_visitors[i].was = lure.at
		doing = "Walk" if lure.moving else ("Eat" if lure.phase == LURE.Phase.EATING else "Idle")
		_pose(_visitors[i], lure.at, lure.heading, doing, lure.shown(), delta)

	for i in _flock.size():
		_flock[i].node.visible = i < birds.flock.size()
		if not _flock[i].node.visible:
			continue
		var b := birds.flock[i]
		if _flock[i].sprite.id != FORMS.of(b.dex):
			_flock[i].sprite.become(FORMS.of(b.dex))
			_flock[i].was = b.at
		var flying: bool = b.phase in [BIRDS.Phase.LEAVING, BIRDS.Phase.RETURNING]
		_pose(_flock[i], b.at, b.heading, "Walk" if flying else "Idle", BIRDS.shown(b), delta)
		_flock[i].sprite.position.y = -b.height
		_flock[i].node.z_index = 1 if b.height > 30 else 0 # over the treetops
	for i in wilds.size():
		var wild := wilds[i]
		_wild[i].node.visible = wild.here()
		if not wild.here():
			continue
		if _wild[i].sprite.id != wild.dex:
			_wild[i].sprite.become(wild.dex)
			_wild[i].was = wild.at
		doing = "Walk" if wild.moving else ("Eat" if wild.phase == WILD.Phase.EATING else "Idle")
		_pose(_wild[i], wild.at, wild.heading, doing, wild.shown(), delta)
		if wild.kind == "bee":
			_wild[i].sprite.position.y = -13 + sin(now * 3) * 3
	_mining(delta)
	_show_things(delta)
	var rock_is := 5 if scene != null and scene.fallen() > 0.4 else mine.look() if scene == null else 4
	if rock_is != _rock_was:
		_rock_was = rock_is
		_rock.queue_redraw()
	_rubble.visible = scene != null and scene.fallen() > 0
	if camp.sticks != _sticks_were:
		_sticks_were = camp.sticks
		_added.queue_redraw()
	for id: String in _bushes:
		var ripe := not camp.bare.has(id)
		if _bushes_drawn.get(id) != ripe:
			_bushes_drawn[id] = ripe
			_bushes[id].queue_redraw()
		var there := KINDLE.bushes.any(func(b: Dictionary) -> bool: return b.id == id)
		_bushes[id].modulate.a = move_toward(_bushes[id].modulate.a, float(there), delta * 1.5)
		_bushes[id].visible = _bushes[id].modulate.a > 0
		_casts[id].visible = there
	for tree: Dictionary in KINDLE.trees_near(hollow.at + Vector2(0, 60)): # see-through while you are behind it
		if is_behind(tree.at, 40 * tree.size, 118 * tree.size):
			_faded[KINDLE.key(tree)] = true
	for k: int in _faded.keys():
		var tree: Dictionary = _trees[k].tree
		var node: Node2D = _trees[k].node
		var hides := is_behind(tree.at, 40 * tree.size, 118 * tree.size)
		node.modulate.a = move_toward(node.modulate.a, 0.35 if hides else 1.0, delta * 4)
		if node.modulate.a == 1.0:
			_faded.erase(k)
	for one in _falling.duplicate(): # a tree that was cut goes over and fades
		one.time += delta
		one.node.rotation = minf(one.time * one.time * 2.4, 1.45) * one.side
		one.node.modulate.a = clampf(1.7 - one.time, 0, 1)
		if one.time > 1.7:
			one.node.visible = false
			_falling.erase(one)
	if farm.woods != _woods_were:
		_woods_were = farm.woods
		_shadows.count_trees()
		for k: int in _trees:
			var node: Node2D = _trees[k].node
			if not node.visible and not KINDLE.is_felled(_trees[k].tree):
				node.visible = true
				node.rotation = 0
				node.modulate.a = 1
				node.scale = Vector2.ZERO
				_rising.append({"node": node, "size": _trees[k].tree.size, "time": 0.0})
	# In a preview, the trees that stand in the way are as good as gone.
	var thin: Array = farm.in_way(game.tool).map(func(t: Dictionary) -> int: return KINDLE.key(t)) if game.preview != "" and game.tool in farm.plans else []
	if thin != _thin:
		for k: int in _thin + thin:
			if _trees.has(k):
				_trees[k].node.modulate.a = 0.1 if k in thin else 1.0
		_thin = thin
	for one in _rising.duplicate():
		one.time += delta
		one.node.scale = Vector2.ONE * one.size * FIG.ease_io(minf(one.time / 2.5, 1))
		if one.time > 2.5:
			_rising.erase(one)
	_steam.visible = "pot" in town.built and (camp.searching == "cook" or town.cooking())
	_cook.node.visible = town.cook > 0 and KINDLE.spots.has("pot")
	if _cook.node.visible:
		if _cook.sprite.id != FORMS.of(town.cook):
			_cook.sprite.become(FORMS.of(town.cook))
		var hop := absf(sin(now * 5)) * 3 if town.cooking() else 0.0
		_pose(_cook, KINDLE.spots.pot + Vector2(-50, 4), Vector2(1, -0.4) if town.cooking() else Vector2.DOWN, "Idle", 1.0, delta)
		_cook.sprite.position.y = -hop
	_at_market_and_nursery(delta)
	_farm.step(delta)
	_clear_grass()
	if _torch_version != farm.version:
		_torch_version = farm.version
		var windows: Array[Vector2] = []
		for id: String in ["home", "house"]:
			if KINDLE.spots.has(id):
				windows.append(KINDLE.spots[id] + Vector2(0, 14))
		_show_torches(farm.lit(), windows)
	for flame in _flames:
		flame.set_shader_parameter("clock", now)
	_grass.set_shader_parameter("clock", now)
	_grass.set_shader_parameter("player", hollow.at)
	_water.set_shader_parameter("clock", fmod(now, WATER_ROUND))
	_falls.material_of.set_shader_parameter("clock", fmod(now, WATER_ROUND))
	for sway in _sways:
		sway.set_shader_parameter("clock", now)
	_look(delta)


## Everyone who stands in a building: a little in front of it for the sorting, and then lifted to its place.
func _inside(animal: Dictionary, dex: int, at: Vector2, lifted: float, heading: Vector2, delta: float) -> void:
	animal.node.visible = dex > 0
	if dex <= 0:
		return
	if animal.sprite.id != FORMS.of(dex):
		animal.sprite.become(FORMS.of(dex))
	_pose(animal, at, heading, "Idle", 1.0, delta)
	animal.sprite.position.y = -lifted
	animal.shadow.position.y = -lifted


func _at_market_and_nursery(delta: float) -> void:
	var sells: bool = KINDLE.spots.has("market") and TOWN.MEOWTH in game.everyone()
	_seller.node.visible = sells
	if sells: # behind the counter, under the awning
		_inside(_seller, TOWN.MEOWTH, KINDLE.spots.market - Vector2(0, 1), 22.0 + absf(sin(now * 2.2)) * 1.5, Vector2.DOWN, delta)
	var teaches: bool = KINDLE.spots.has("spinda") and TOWN.SPINDA in game.everyone()
	_teacher.node.visible = teaches
	if teaches: # it never stands still
		_inside(_teacher, TOWN.SPINDA, KINDLE.spots.spinda - Vector2(sin(now * 1.7) * 4, 1), 22.0, Vector2(sin(now * 0.9), 1), delta)
	var honeyed: bool = KINDLE.spots.has("honey") and TOWN.COMBEE in game.everyone()
	_keeper.node.visible = honeyed
	if honeyed: # it hangs in the air behind the counter
		_inside(_keeper, TOWN.COMBEE, KINDLE.spots.honey - Vector2(sin(now * 0.8) * 5, 1), 24.0 + sin(now * 2.6) * 2.0, Vector2(sin(now * 0.5) * 0.6, 1), delta)
	for i in _weavers.size():
		var spins: bool = KINDLE.spots.has("loom") and i < game.loom.hands.size()
		_inside(_weavers[i], game.loom.hands[i].dex if spins else 0, KINDLE.spots.get("loom", Vector2.ZERO) + WEAVING[i], 20.0, Vector2(1 if i % 2 == 0 else -1, 0.5), delta)
	for i in _trainees.size(): # they hop on the mat, each in its own time
		var trains: bool = KINDLE.spots.has("dojo") and i < game.dojo.hands.size()
		var hop := maxf(sin(now * 5 + i * 1.9), 0) * (4.0 if fmod(now + i * 1.3, 6.0) < 3.6 else 0.0)
		_inside(_trainees[i], game.dojo.hands[i] if trains else 0, KINDLE.spots.get("dojo", Vector2.ZERO) + TRAINING[i], hop, Vector2(1 if i % 2 == 0 else -1, 0.4), delta * 1.4)
		_trainees[i].shadow.position.y = 0
	var open := KINDLE.spots.has("nursery")
	var who: Array = [game.nursery.carer, game.nursery.warmer, 0, 0]
	for i in game.nursery.resting.size():
		who[2 + i] = game.nursery.resting[i]
	for i in 4:
		var at: Vector2 = KINDLE.spots.get("nursery", Vector2.ZERO) + [Vector2(-25, 1), Vector2(25, 1), Vector2(-39, 1.5), Vector2(39, 1.5)][i]
		_inside(_nest[i], who[i] if open else 0, at, [27.0, 27.0, 6.0, 6.0][i], [Vector2(1, 0.6), Vector2(-1, 0.6), Vector2.DOWN, Vector2.DOWN][i], delta * (1.0 if i < 2 else 0.3))


## What you built: where it stands, and how it looks now. Only what changed is drawn again.
func _show_things(delta: float) -> void:
	if _spots_were != farm.version:
		_spots_were = farm.version
		for id: String in _things:
			_things[id].visible = KINDLE.spots.has(id)
			_casts[id].visible = _things[id].visible
			if KINDLE.spots.has(id):
				_things[id].position = KINDLE.spots[id]
				_casts[id].position = KINDLE.spots[id]
		_steam.position = KINDLE.spot("pot") + Vector2(-17 if town.has_station() else 0, 1)
		if KINDLE.ring != _circle_was:
			_circle_was = KINDLE.ring
			_circle.queue_redraw()
		var trimmed := "trim" in town.works
		if trimmed != _trimmed:
			_trimmed = trimmed
			_hearth.queue_redraw()
			_added.queue_redraw()
	_book.visible = not camp.book
	for id: String in _things:
		if not _things[id].visible:
			continue
		var like := [game.model_of(id), game.look_of(id), _state(id)]
		if not _looked.has(id) or _looked[id] != like:
			_looked[id] = like
			_things[id].queue_redraw()
			_casts[id].queue_redraw()
	var held: String = game.ghost.key if game.tool == "place" else ""
	for id: String in TALL:
		if _things[id].visible:
			_things[id].modulate.a = move_toward(_things[id].modulate.a, 0.4 if game.tool != "design" and is_behind(KINDLE.spots[id], TALL[id][0], TALL[id][1]) else 1.0, delta * 4)
	_ghost.visible = held != ""
	if held != "":
		_ghost.position = LAYOUT.settle(held, game.aim)
		if held != _ghost_was or game.ghost.look != _ghost_look:
			_ghost_was = held
			_ghost_look = game.ghost.look
			_ghost.queue_redraw()


## What the picture of one thing depends on.
func _state(id: String) -> Variant:
	match id:
		"stones":
			return mine.heap()
		"board":
			return board.open_notes()
		"crate":
			return ["oran", "cheri", "lum"].filter(func(berry: String) -> bool: return farm.crate.get(berry, 0) > 0)
		"pot":
			return town.cooking()
		"loom":
			return game.loom.heap()
		"honey":
			return game.honey.heap()
		"dojo":
			return game.dojo.level
		"nursery":
			return game.nursery.eggs.map(func(egg: Dictionary) -> String: return egg.kind)
		"bowl0", "bowl1":
			var i := int(id.right(1))
			return [camp.bowls[i].food if camp.has_food(i) else "", camp.bowls[i].meal, camp.sweet(i)] if i < camp.bowls.size() else ["", 0, 0]
	return null


func _picture(c: PEN, key: String) -> void:
	var kind := LAYOUT.kind(key)
	match kind:
		"flower":
			DESIGNS.stamp(c, kind, LAYOUT.number(key) if ":" in key else farm.flowers.size(), game.look_of(key))
		"bed":
			DESIGNS.stamp(c, kind, false, game.look_of(key))
		"net":
			DESIGNS.stamp(c, kind, [0, false], game.look_of(key))
		_:
			DESIGNS.stamp(c, game.model_of(key), _state(key), game.look_of(key))


func _look(delta: float) -> void:
	var intro := 1 - FIG.ease_io(here_for / 3.2)
	var zoom := ZOOM + intro * 0.9 + (0.5 if scene != null else 0.0)
	var half := SCREEN / zoom / 2
	# A spring that never overshoots. When you turn or bump into something, the land under you doesn't jerk along.
	var target := hollow.at - Vector2(0, 20)
	if scene != null:
		target = Vector2(KINDLE.MINE_X, 128)
	elif game.tool != "":
		target = game.look
	target = target.clamp(half, KINDLE.SIZE - half)
	if _camera.distance_to(target) > JUMP:
		_camera = target
		_camera_going = Vector2.ZERO
	var next := follow(_camera, _camera_going, target, delta)
	_camera = next[0]
	_camera_going = next[1]

	var camera := _camera.lerp(KINDLE.CENTRE, intro).clamp(half, KINDLE.SIZE - half)
	_world.scale = Vector2(zoom, zoom)
	_world.position = SCREEN / 2 - camera * zoom
	if scene != null:
		_world.position += Vector2(sin(now * 61), sin(now * 47 + 1)) * scene.shaking() * 5
	_switch_grass(Rect2(camera - half, half * 2))
	var shaded := _shadows.step(sky.hour(), here_for, hollow.at, [_friend, _cook] + _visitors + _flock + _wild + _miners + _weavers + _trainees, _world.transform)
	_grass.set_shader_parameter("shaded", shaded)
	var flick := 1 + sin(now * 9) * 0.012 + sin(now * 15) * 0.01
	var fire := to_screen(KINDLE.CENTRE)
	_warm.position = to_screen(KINDLE.CENTRE - Vector2(0, 8))
	_warm.scale = Vector2.ONE * lerpf(2.1, 3.4, _glow) * zoom
	var light := SKY.light(sky.hour()) # how dark, how bright, the colour, the glow
	var tone: Color = light[2]
	if absf(tone.r - _tone.r) + absf(tone.g - _tone.g) + absf(tone.b - _tone.b) > 0.004 or light[0] in [0.0, 1.0]:
		if tone != _tone:
			_tone = tone
			_world.modulate = tone
	_warm.modulate.a = lerpf(0.45, 1.0, light[0])
	_dark.material.set_shader_parameter("brightness", light[1] if game.preview == "" else maxf(light[1], 0.85)) # you want to see it
	_dark.material.set_shader_parameter("sky", light[3])
	_dark.material.set_shader_parameter("night", light[0])
	var you := to_screen(hollow.at - Vector2(0, 16))
	_dark.material.set_shader_parameter("strength", lerpf(0.66, 0.5, _glow) * light[0] * (0.6 if scene != null else 0.45 if game.tool != "" else 1.0)) # you see more while you look for a place
	_dark.material.set_shader_parameter("fire", Vector3(fire.x, fire.y, lerpf(300, 480, _glow) * flick * zoom))
	_dark.material.set_shader_parameter("origin", _world.position)
	_dark.material.set_shader_parameter("land", Vector2(_light_size) * LIGHT_CELL * zoom)
	_dark.material.set_shader_parameter("flicker", 0.96 + sin(now * 8) * 0.025 + sin(now * 13.7) * 0.02)
	_dark.material.set_shader_parameter("player", Vector3(you.x, you.y, 210 * zoom))


## The nearest point that the middle of the picture can show.
func within(at: Vector2) -> Vector2:
	var half := SCREEN / _world.scale / 2
	return at.clamp(half, KINDLE.SIZE - half)


## Where the camera is after `delta` seconds, and how fast it goes then.
static func follow(from: Vector2, going: Vector2, target: Vector2, delta: float) -> Array[Vector2]:
	var gap := from - target
	var push := (going + gap * FOLLOW) * delta
	var ease_by := exp(-FOLLOW * delta)
	return [target + (gap + push) * ease_by, (going - push * FOLLOW) * ease_by]


## Only the grass near the screen takes part in the sorting. Switches just the strips that come in or go out.
func _switch_grass(seen: Rect2) -> void:
	var from := Vector2i(int((seen.position.x - 20) / CHUNK), int((seen.position.y - 12) / BAND)).clamp(Vector2i.ZERO, Vector2i(9999, 9999))
	var to := Vector2i(int((seen.end.x + 20) / CHUNK), int((seen.end.y + 34) / BAND))
	var now_shown := Rect2i(from, to - from + Vector2i.ONE)
	if now_shown == _shown:
		return
	var both := now_shown.merge(_shown) if _shown.has_area() else now_shown
	for band in range(both.position.y, mini(both.end.y, _strips.size())):
		for chunk in range(both.position.x, mini(both.end.x, _strips[band].size())):
			var on := now_shown.has_point(Vector2i(chunk, band))
			if on != _shown.has_point(Vector2i(chunk, band)):
				for strip: Node2D in _strips[band][chunk]:
					strip.visible = on
	_shown = now_shown


# --- Torches ---

func _kindle() -> void:
	for i in 3:
		var flame := ShaderMaterial.new()
		flame.shader = TORCH
		flame.set_shader_parameter("phase", i * 2.1)
		_flames.append(flame)
	var pen := PEN.new()
	for look in LAYOUT.looks("torch"):
		pen = PEN.new()
		DESIGNS.thing(pen, "torch", null, look)
		_posts[look] = pen.mesh()
	pen = PEN.new()
	for f: Array in [[5.4, 19.0, Color("d9482a")], [4.0, 14.5, Color("ff8f45")], [2.3, 8.6, Color("ffdf8f")]]:
		pen.move(-f[0] * 0.7, 0)
		pen.quad(-f[0] * 1.25, -f[1] * 0.42, 0, -f[1])
		pen.quad(f[0] * 1.25, -f[1] * 0.42, f[0] * 0.7, 0)
		pen.quad(0, 2, -f[0] * 0.7, 0, 5)
		pen.fill(f[2])
	_flame = pen.mesh()
	var speck := MeshInstance2D.new() # under the ground, to get the shader ready like the river's
	speck.mesh = _flame
	speck.material = _flames[0]
	speck.position = KINDLE.CENTRE + Vector2(64, 34)
	speck.scale = Vector2(0.1, 0.1)
	_world.add_child(speck)
	_light.resize(_light_size.x * _light_size.y * 2)
	_light_picture = ImageTexture.create_from_image(Image.create_from_data(_light_size.x, _light_size.y, false, Image.FORMAT_RG8, _light))


## Puts up the torches that are new and takes away the ones that are gone. Only the light round those is worked out
## again, so either is quick. `windows` give light too, but have no torch.
func _show_torches(places: Array[Vector2], windows: Array[Vector2]) -> void:
	var wanted := places + windows
	for i in places.size():
		if _torches.has(places[i]):
			_torches[places[i]].mesh = _posts[game.look_of("torch:%d" % i)]
	if wanted == _lit:
		return
	for at in _lit:
		if at in wanted:
			continue
		if _torches.has(at):
			_torches[at].queue_free()
			_torches.erase(at)
		var hole := _reach(at)
		for y in range(hole.position.y, hole.end.y):
			for x in range(hole.position.x, hole.end.x):
				_light[(y * _light_size.x + x) * 2] = 0
				_light[(y * _light_size.x + x) * 2 + 1] = 0
		for other in wanted:
			if other in _lit and _reach(other).intersects(hole):
				_shine(other, hole)
	for at in wanted:
		if at in _lit:
			continue
		_shine(at, Rect2i(Vector2i.ZERO, _light_size))
		if at in windows:
			continue
		var post := MeshInstance2D.new()
		post.mesh = _posts[game.look_of("torch:%d" % places.find(at))]
		post.position = at
		var flame := MeshInstance2D.new()
		flame.mesh = _flame
		flame.material = _flames[_torches.size() % _flames.size()]
		flame.position.y = -35
		post.add_child(flame)
		_sorted.add_child(post)
		_torches[at] = post
	_lit = wanted.duplicate()
	_light_picture.update(Image.create_from_data(_light_size.x, _light_size.y, false, Image.FORMAT_RG8, _light))


## The part of the picture of the light that one torch can change.
func _reach(at: Vector2) -> Rect2i:
	var middle := at - Vector2(0, 14)
	var from := Vector2i((middle - Vector2.ONE * TORCH_REACH) / LIGHT_CELL).max(Vector2i.ZERO)
	var to := Vector2i((middle + Vector2.ONE * TORCH_REACH) / LIGHT_CELL).min(_light_size - Vector2i.ONE)
	return Rect2i(from, to - from + Vector2i.ONE)


## Adds the light of one torch, as far as it falls inside `only`.
func _shine(at: Vector2, only: Rect2i) -> void:
	var flame := at - Vector2(0, 42)
	var middle := at - Vector2(0, 14)
	var part := _reach(at).intersection(only)
	var from := part.position
	var to := part.end - Vector2i.ONE
	for y in range(from.y, to.y + 1):
		var off := absf((y + 0.5) * LIGHT_CELL - middle.y)
		var half := sqrt(maxf(TORCH_REACH * TORCH_REACH - off * off, 0)) / LIGHT_CELL
		for x in range(maxi(from.x, int(middle.x / LIGHT_CELL - half)), mini(to.x, int(middle.x / LIGHT_CELL + half)) + 1):
			var p := Vector2(x + 0.5, y + 0.5) * LIGHT_CELL
			var i := (y * _light_size.x + x) * 2
			var glow := 0.88 * pow(maxf(1 - p.distance_to(middle) / TORCH_REACH, 0), 1.3)
			_light[i] = roundi(255 - (255 - _light[i]) * (1 - glow))
			_light[i + 1] = maxi(_light[i + 1], int(255 * (1 - smoothstep(9, 24, p.distance_to(flame)))))


func is_behind(thing: Vector2, half: float, height: float) -> bool:
	var d := thing - hollow.at
	return d.y > 2 and d.y < height and absf(d.x) < half


func fell(tree: Dictionary) -> void:
	_falling.append({"node": _trees[KINDLE.key(tree)].node, "time": 0.0, "side": 1.0 if hollow.at.x <= tree.at.x else -1.0})
	_faded.erase(KINDLE.key(tree))


## Takes the grass off what you made and puts it back where something went. Only squares that change are touched.
func _clear_grass() -> void:
	if _cleared == farm.version:
		return
	_cleared = farm.version
	var wanted := {}
	var roads := _farm.shown_roads()
	for id: String in roads:
		wanted[roads[id]] = KINDLE.ROAD_HALF + 2
	for line: PackedVector2Array in farm.ditches:
		wanted[line] = 14.0
	for one: Dictionary in farm.fences:
		wanted[one.line] = 4.0
	var all := LAYOUT.everything(farm)
	for key: String in all:
		if LAYOUT.kind(key) != "torch":
			wanted[LAYOUT.box(key, all[key]).grow(3)] = 0.0
	var touched := {}
	for what: Variant in _covered.keys():
		if not wanted.has(what):
			for square: int in _covered[what]:
				_bare[square] -= 1
				touched[square] = true
			_covered.erase(what)
	for what: Variant in wanted:
		if not _covered.has(what):
			_covered[what] = _squares(what, wanted[what])
			for square: int in _covered[what]:
				_bare[square] = _bare.get(square, 0) + 1
				touched[square] = true
	for square: int in touched:
		var gone: bool = _bare[square] > 0
		for one: Array in _tufts.get(square, []):
			one[0].set_instance_transform_2d(one[1], Transform2D(0, Vector2.ZERO, 0, one[2].origin) if gone else one[2])


static func _square(p: Vector2) -> int:
	return int(p.y / PATCH) * 1000 + int(p.x / PATCH)


## The squares under a box, or within `half` of a line.
static func _squares(what: Variant, half: float) -> PackedInt32Array:
	var out := PackedInt32Array()
	if what is Rect2:
		for y in range(int(what.position.y / PATCH), int(what.end.y / PATCH) + 1):
			for x in range(int(what.position.x / PATCH), int(what.end.x / PATCH) + 1):
				out.append(y * 1000 + x)
		return out
	var seen := {}
	for i in what.size() - 1:
		var part := Rect2(what[i], Vector2.ZERO).expand(what[i + 1]).grow(half)
		for y in range(int(part.position.y / PATCH), int(part.end.y / PATCH) + 1):
			for x in range(int(part.position.x / PATCH), int(part.end.x / PATCH) + 1):
				var p := Vector2(x + 0.5, y + 0.5) * PATCH
				if not seen.has(y * 1000 + x) and p.distance_to(Geometry2D.get_closest_point_to_segment(p, what[i], what[i + 1])) < half:
					seen[y * 1000 + x] = true
	return PackedInt32Array(seen.keys())


func to_screen(p: Vector2) -> Vector2:
	return _world.position + p * _world.scale


func to_map(p: Vector2) -> Vector2:
	return (p - _world.position) / _world.scale


func _shade(a: float) -> Color:
	return Color(3 / 255.0, 10 / 255.0, 9 / 255.0, a)


# --- Live parts ---

func _draw_player(c: PEN) -> void:
	c.ellipse(2, 0, 12, 4.5, _shade(0.5))
	c.scale(YOU, YOU)
	TRAINER.draw(c, _view, hollow.heading, _step, _pace, now)


func _draw_berries(c: PEN) -> void:
	c.ellipse(1, 2, 10, 3.5, _shade(0.4))
	for i in friend.berries_left():
		ART.berry(c, "oran", [-5, 1, 6, -2, 3][i], [0, 1, 0, -4, -4][i], 3)


func _draw_steam(c: PEN) -> void:
	for i in 5:
		var k := fposmod(now * 0.55 + i * 0.2, 1.0)
		LAND.puff(c, sin(now * 1.3 + i * 2.1) * 4 + (i - 2) * 2.0, -26 - k * 62, 6 + k * 11, 0.55 * sin(k * PI))


func _stones(c: PEN) -> void:
	c.translate(0, -7.9)
	if _trimmed:
		DESIGNS.trimming(c)
		FIG.logs(c, 0, 5)
		return
	c.ellipse(0, 4, 34, 19, Color("3a2f25"))
	c.ellipse(0, 4, 21, 11, Color("241b17"))
	for i in 13:
		var a := i / 13.0 * TAU
		c.ellipse(cos(a) * 24, sin(a) * 14 + 2, 6.4, 5, Color("2a302d"))
		c.ellipse(cos(a) * 24, sin(a) * 14 + 1.4, 5.8, 4.3, Color("77817a") if i % 2 else Color("5c6862"))
		c.ellipse(cos(a) * 24 - 1, sin(a) * 14, 3.6, 2.2, Color("a3ada1") if i % 2 else Color("87928a"))
	FIG.logs(c, 0, 5)


func _fire(c: PEN) -> void:
	FIG.fire(c, 0, -5, 0.74 + _glow * 0.36, now)


## The sticks you added, leaning in from outside the ring.
func _sticks(c: PEN) -> void:
	c.translate(0, -8.1)
	for i in camp.sticks:
		var side := Vector2.from_angle([2.6, 0.5, 1.6, 3.4, -0.3][i])
		var foot := side * (Vector2(41, 27) if _trimmed else Vector2(35, 22)) + Vector2(0, 4)
		ART.stick(c, foot.x - side.x * 9, foot.y - side.y * 5 - 6, side.x * 10, side.y * 5 + 6, 3)


func _over_the_dark(c: PEN) -> void:
	if scene != null:
		return
	if KINDLE.spots.has("nursery"):
		for i: int in game.nursery.resting.size(): # asleep
			var bed := to_screen(KINDLE.spots.nursery + Vector2(-34 + i * 78, -34))
			for z in 2:
				var k := fposmod(now * 0.4 + z * 0.5 + i * 0.3, 1.0)
				var p := bed + Vector2(k * 9, -k * 17)
				c.line([p, p + Vector2(6, 0), p + Vector2(0, 6), p + Vector2(6, 6)], 1.5, Color(0.9, 0.95, 1, sin(k * PI) * 0.8))
	if friend.phase == FRIEND.Phase.EYES:
		var p := to_screen(friend.at - Vector2(0, 14))
		FIG.eyes(c, p.x, p.y, 0.8, 0.0 if absf(friend.time - 1.6) < 0.08 else 1.0)
	_farm.plan_marks(c, now)
	for i in camp.bowls.size(): # beside a bowl with honey you see what it is good for
		if camp.sweet(i) > 0 and game.tool == "" and hollow.at.distance_to(KINDLE.spot("bowl%d" % i)) < CAMP.BOWL_REACH:
			_honey_ring(c, KINDLE.spot("bowl%d" % i))
	if game.tool != "":
		_pointing(c)
	if camp.searching == "burn":
		_farm.burning(c, camp.target, camp.progress(), now)
	if camp.searching != "":
		var p := to_screen(hollow.at - Vector2(0, 76))
		var k := camp.progress()
		c.round_rect(Rect2(p.x - 27, p.y - 4, 54, 8), 4, Color("17110f"))
		c.round_rect(Rect2(p.x - 25, p.y - 2, 50, 4), 2, Color("3a4a45"))
		if k > 0.05:
			c.round_rect(Rect2(p.x - 25, p.y - 2, 50 * k, 4), 2, Color("ff8f45"))


## The line you are drawing, the ground that a thing would take, or the crosshair.
func _pointing(c: PEN) -> void:
	if game.tool == "design":
		return
	var p := to_screen(game.aim)
	if game.tool == "place":
		var fits: bool = game.ghost.why == ""
		var color := Color("7fdc6a") if fits else Color("ff5a48")
		var key: String = game.ghost.key
		var boxes := [LAYOUT.box(key, LAYOUT.settle(key, game.aim))]
		if not game.ghost.moving:
			for other: String in LAYOUT.WITH.get(key, {}):
				boxes.append(LAYOUT.box(other, game.aim + LAYOUT.WITH[key][other]))
		for box: Rect2 in boxes:
			var from := to_screen(box.position)
			var to := to_screen(box.end)
			c.rect(from.x, from.y, to.x - from.x, to.y - from.y, Color(color, 0.22))
			c.line([from, [to.x, from.y], to, [from.x, to.y], from], 2, color)
		if LAYOUT.kind(key) == "bowl":
			_honey_ring(c, game.aim)
		return
	if game.tool in ["move", "restyle"]:
		var key := LAYOUT.under(game.aim, farm)
		if key == "" and game.tool == "restyle":
			var way := LAYOUT.styled(game.aim, farm)
			if way.begins_with("road:"):
				c.line(Array(farm.lines[way.get_slice(":", 1)]).map(to_screen), 5, Color("ffdf8f", 0.8))
			elif way.begins_with("fence:"):
				c.line(Array(farm.fences[LAYOUT.number(way)].line).map(to_screen), 5, Color("ffdf8f", 0.8))
			elif way == "ring":
				var edge := range(49).map(func(i: int) -> Vector2: return to_screen(KINDLE.CENTRE + Vector2.from_angle(i / 48.0 * TAU) * KINDLE.SOIL))
				c.line(edge, 2.4, Color("ffdf8f"))
		if key != "":
			var box := LAYOUT.box(key, LAYOUT.everything(farm)[key])
			var from := to_screen(box.position)
			var to := to_screen(box.end)
			c.line([from, [to.x, from.y], to, [from.x, to.y], from], 2.4, Color("ffdf8f"))
	elif game.tool == "remove":
		_mark_removable(c)
	else:
		var tint: Color = {"road": Color(1, 0.75, 0.45), "ditch": Color(0.55, 0.85, 0.95), "fence": Color(0.93, 0.85, 0.66)}[game.tool]
		var joins: Vector2 = game.draft.snap_at(game.aim, farm)
		if not game.draft.stroke.is_empty():
			var line: Array = game.draft.stroke.map(to_screen)
			line.append(p)
			c.line(line, game.draft.WIDE[game.tool] * 2 * _world.scale.x, Color(tint, 0.28)) # as wide as it will be
			c.line(line, 4, Color(tint, 0.85))
		if joins != Vector2.INF: # where it will join
			var at := to_screen(joins)
			c.line([p, at], 2.4, Color("7fdc6a"))
			c.ring(at.x, at.y, 12 + sin(now * 6) * 1.5, 3, Color("7fdc6a"))
			c.ellipse(at.x, at.y, 3, 3, Color("7fdc6a"))
	c.ring(p.x, p.y, 9, 2.2, Color("17110f"))
	c.ring(p.x, p.y, 7.4, 2, Color("ffdf8f"))
	c.ellipse(p.x, p.y, 1.8, 1.8, Color("ffdf8f"))


## How far the honey in a bowl reaches.
func _honey_ring(c: PEN, at: Vector2) -> void:
	for k in 36:
		var a := to_screen(at + Vector2.from_angle(k / 36.0 * TAU) * CAMP.HONEY_REACH)
		var b := to_screen(at + Vector2.from_angle((k + 0.55) / 36.0 * TAU) * CAMP.HONEY_REACH)
		c.line([a, b], 2.4, Color(1, 0.8, 0.35, 0.7))


## What the remove tool points at, in red.
func _mark_removable(c: PEN) -> void:
	var key := LAYOUT.removable(game.aim, farm)
	var red := Color("ff5a48")
	if key.begins_with("road:") or key.begins_with("ditch:") or key.begins_with("fence:"):
		var line: PackedVector2Array = farm.ditches[LAYOUT.number(key)] if key.begins_with("ditch:") else farm.fences[LAYOUT.number(key)].line if key.begins_with("fence:") else farm.lines[key.get_slice(":", 1)]
		c.line(Array(line).map(to_screen), 7, Color(red, 0.75))
	elif key != "":
		var box := LAYOUT.box(key, LAYOUT.everything(farm)[key])
		var from := to_screen(box.position)
		var to := to_screen(box.end)
		c.rect(from.x, from.y, to.x - from.x, to.y - from.y, Color(red, 0.25))
		c.line([from, [to.x, from.y], to, [from.x, to.y], from], 2.4, red)


## The apes at the rock face: a short run at the wall, again and again, and stone that flies off.
func _mining(delta: float) -> void:
	while _miners.size() < mine.hands.size():
		_miners.append(_animal(mine.hands[_miners.size()].dex))
	for i in _miners.size():
		_miners[i].node.visible = i < mine.hands.size() and scene == null
		if not _miners[i].node.visible:
			continue
		var h := mine.hands[i]
		if _miners[i].sprite.id != FORMS.of(h.dex):
			_miners[i].sprite.become(FORMS.of(h.dex))
			_miners[i].was = MINE.place(i)
		var beat := fposmod(now * 0.9 + i * 0.37, 1.0)
		var lunge := sin(clampf(beat / 0.35, 0, 1) * PI)
		_pose(_miners[i], MINE.place(i) - Vector2(0, lunge * 7), Vector2.UP, "Walk" if beat < 0.35 else "Idle", 1.0, delta)
		_miners[i].sprite.position.y = -lunge * 3


func _falling_rock(c: PEN) -> void:
	if scene != null:
		LAND.crumble(c, scene.fallen(), maxf(scene.t - CAVE.FALLS_AT - 1.5, 0) if scene.key() == "crumble" else 9.0)


# --- Still things ---

func _bush(c: PEN, id: String) -> void:
	c.scale(1.12, 1.12)
	var r := RAND.new(id.length() * 7 + 3)
	c.ellipse(3, 2, 31, 10, _shade(0.45))
	for l: Array in [[-15, -10, 16, 13], [15, -10, 16, 13], [0, -11, 20, 13], [-7, -23, 15, 11], [9, -22, 14, 11]]:
		c.ellipse(l[0], l[1], l[2] + 1.3, l[3] + 1.3, Color("0a1c17"))
	for l: Array in [[-15, -10, 16, 13], [15, -10, 16, 13], [0, -11, 20, 13], [-7, -23, 15, 11], [9, -22, 14, 11]]:
		c.ellipse(l[0], l[1], l[2], l[3], Color("2b6643"))
	for i in 64:
		var a := r.next() * TAU
		var d := sqrt(r.next())
		var p := Vector2(cos(a) * 28 * d, -15 + sin(a) * 17 * d)
		var tone: Color = [Color("478f57"), Color("5da862"), Color("3b7d4e")][i % 3] if p.y < -9 else Color("245539")
		ART.leaf(c, p.x, p.y, (r.next() - 0.5) * 9, -3 - r.next() * 4, tone.lightened(0.12 if p.y < -22 else 0.0))
	if not camp.bare.has(id):
		for b: Array in [[-22, -9], [-11, -5], [-15, -18], [0, -13], [-4, -27], [9, -21], [12, -7], [22, -13], [3, -3], [14, -29]]:
			ART.berry(c, id, b[0], b[1], 3.7)


# --- Trees ---

func _plant() -> void:
	for i in SWAYS:
		var sway := ShaderMaterial.new()
		sway.shader = TREE
		sway.set_shader_parameter("phase", i * 1.7)
		_sways.append(sway)
	var meshes: Array[ArrayMesh] = []
	for kind in TREE_KINDS:
		var pen := PEN.new()
		GREENS.tree(pen, kind)
		meshes.append(pen.mesh())
	for tree in KINDLE.all_trees():
		var node := MeshInstance2D.new()
		node.mesh = meshes[tree.kind]
		node.material = _sways[int(tree.at.x / 90) % SWAYS]
		node.position = tree.at
		node.scale = Vector2(tree.size, tree.size)
		_sorted.add_child(node)
		_trees[KINDLE.key(tree)] = {"tree": tree, "node": node}
	_shadows.plant(KINDLE.all_trees())


# --- Grass: thousands of tufts, a few draw calls ---

func _sow() -> void:
	_grass.shader = GRASS
	_grass.set_shader_parameter("shade", _shadows.texture())
	var meshes: Array[ArrayMesh] = []
	for kind in 2:
		var pen := PEN.new()
		_tuft(pen, kind)
		meshes.append(pen.mesh())
	var tones := [Color("3f7a4c"), Color("346b4a"), Color("4d8a50"), Color("2f6250"), Color("63924f")]
	var r := RandomNumberGenerator.new()
	r.seed = 9
	var columns := ceili(CHUNK / TUFT.x)
	for band in int(KINDLE.SIZE.y / BAND):
		_strips.append([])
		for chunk in int(KINDLE.SIZE.x / CHUNK):
			_strips[band].append([])
			var standing := [] # [kind, number, square, where it stands]
			var made: Array[PackedFloat32Array] = [PackedFloat32Array(), PackedFloat32Array()]
			for i in roundi(columns * BAND / TUFT.y):
				var p := Vector2((chunk + r.randf()) * CHUNK, band * BAND + r.randf() * BAND)
				var tone := r.randi_range(0, 4)
				var tall := r.randf()
				var kind := 1 if r.randf() < 0.16 else 0
				if p.y < KINDLE.cliff(p.x) + (26 if absf(p.x - KINDLE.MINE_X) < 128 else 3) or KINDLE.in_ring(p, 1 + r.randf() * 5) or absf(p.x - KINDLE.river_x(p.y)) < KINDLE.RIVER_HALF + 5:
					continue
				var deep := KINDLE.depth(p)
				var size := lerpf(0.72, 1.05, deep) + tall * tall * 0.5
				if KINDLE.in_ring(p, 14): # trodden short along the edge
					size *= 0.7
				var color: Color = tones[tone].darkened(deep * 0.18)
				var flip := -1.0 if r.randf() < 0.5 else 1.0
				standing.append([kind, made[kind].size() / 16, _square(p), Transform2D(Vector2(size * flip, 0), Vector2(0, size), Vector2(p.x, p.y - (band + 0.5) * BAND))])
				made[kind].append_array(PackedFloat32Array([size * flip, 0, 0, p.x, 0, size, 0, p.y - (band + 0.5) * BAND,
					color.r, color.g, color.b, 1, p.x, p.y, r.randf(), 0]))
			for kind in 2:
				if made[kind].is_empty():
					continue
				var multi := MultiMesh.new()
				multi.transform_format = MultiMesh.TRANSFORM_2D
				multi.use_colors = true
				multi.use_custom_data = true
				multi.mesh = meshes[kind]
				multi.instance_count = made[kind].size() / 16
				multi.buffer = made[kind]
				multi.custom_aabb = AABB(Vector3(chunk * CHUNK - 20, -40, -1), Vector3(CHUNK + 40, 60, 2))
				var node := MultiMeshInstance2D.new()
				node.multimesh = multi
				node.material = _grass
				node.position.y = (band + 0.5) * BAND
				node.visible = false
				for one: Array in standing:
					if one[0] == kind:
						if not _tufts.has(one[2]):
							_tufts[one[2]] = []
						_tufts[one[2]].append([multi, one[1], one[3]])
				_strips[band][chunk].append(node)
				_sorted.add_child(node)



func _tuft(c: PEN, kind: int) -> void:
	var blades := [[-3.6, -3.2, 7.5, 1.0], [3.4, 3.6, 8, 1.0], [-1.6, -1.4, 11, 1.1], [1.6, 2.2, 12.5, 1.1], [0, 0.2, 9, 1.2]]
	if kind == 1: # a taller one gone to seed
		blades = [[-3, -4.4, 9, 1.0], [2.6, 4.6, 10, 1.0], [0, 1.2, 16, 0.75], [-1, -2.6, 14, 0.7]]
	for b: Array in blades:
		var root: float = b[0]
		var lean: float = b[1]
		var h: float = b[2]
		var w: float = b[3]
		c.poly([[root - w, 0.8], [root + lean * 0.25 - w * 0.85, -h * 0.5], [root + lean, -h], [root + lean * 0.25 + w * 0.85, -h * 0.5], [root + w, 0.8]], Color.WHITE)
	if kind == 1:
		for tip: Array in [[1.2, -16], [-3.6, -14]]:
			c.ellipse(tip[0], tip[1], 1.2, 2.6, Color(1.5, 1.35, 1.0))


# --- Ground and river ---

func _ground(c: PEN) -> void:
	var r := RAND.new(9)
	c.rect(0, 0, KINDLE.SIZE.x, KINDLE.SIZE.y, Color("1d3f30"))
	for i in 620:
		var p := Vector2(r.next() * KINDLE.SIZE.x, r.next() * KINDLE.SIZE.y)
		var rx := 20 + r.next() * 50
		var ry := 9 + r.next() * 22
		c.ellipse(p.x, p.y, rx, ry, [Color(Color("2c5a3f"), 0.35), Color(Color("143026"), 0.4), Color(Color("3c6242"), 0.25)][i % 3])
	# Fallen leaves and twigs, more of them deeper in.
	for i in 2600:
		var p := Vector2(r.next() * KINDLE.SIZE.x, r.next() * KINDLE.SIZE.y)
		var a := r.next()
		if a > 0.25 + KINDLE.depth(p) or KINDLE.in_ring(p, 4):
			continue
		if i % 6 == 0:
			c.line([[p.x, p.y], [p.x + 5 + a * 6, p.y - 3 + a * 6]], 1.3, Color("5b4630"))
		else:
			ART.leaf(c, p.x, p.y, 3 + a * 3, a * 4 - 2, [Color("6b5a36"), Color("7c5b34"), Color("4d5f38")][i % 3])



func _flow() -> void:
	_water.shader = WATER
	# The mud under the edge of the water, then the water itself.
	_world.add_child(SHEET.make(func(c: PEN) -> void:
		for edge: Array in [[17, Color("2f3a29")], [11, Color("57492f")], [5, Color("40372a")]]:
			var left := []
			var right := []
			for i in 62:
				var y := -20.0 + i * 19
				left.append(Vector2(KINDLE.river_x(y) - KINDLE.RIVER_HALF - edge[0] - sin(i * 2.1) * 2, y))
				right.push_front(Vector2(KINDLE.river_x(y) + KINDLE.RIVER_HALF + edge[0] + sin(i * 1.7) * 2, y))
			c.poly(left + right, edge[1])))
	var water := Polygon2D.new()
	water.polygon = PackedVector2Array([Vector2(1280, 0), Vector2(1530, 0), Vector2(1530, KINDLE.SIZE.y), Vector2(1280, KINDLE.SIZE.y)])
	water.material = _water
	_world.add_child(water)


## Stones in and along the river, and reeds.
func _banks(c: PEN) -> void:
	var r := RAND.new(12)
	for i in 95:
		var y := 160 + r.next() * (KINDLE.SIZE.y - 160)
		var side := -1.0 if r.next() < 0.5 else 1.0
		var x: float = KINDLE.river_x(y) + side * (KINDLE.RIVER_HALF - 4 + r.next() * 12)
		if i % 9 == 0:
			x = KINDLE.river_x(y) + side * r.next() * 34
		var s := 2.5 + r.next() * 6.5
		c.ellipse(x + 1, y + s * 0.4, s * 1.25, s * 0.8, Color(Color("0c1f22"), 0.6))
		c.ellipse(x, y, s * 1.1, s * 0.78, Color("56625e"))
		c.ellipse(x - s * 0.15, y - s * 0.2, s * 0.8, s * 0.46, Color("87938a"))
		c.ellipse(x - s * 0.3, y - s * 0.32, s * 0.35, s * 0.18, Color("aeb8ac"))
	for i in 70:
		var y := 170 + r.next() * (KINDLE.SIZE.y - 170)

		var x: float = KINDLE.river_x(y) + (-1.0 if i % 2 else 1.0) * (KINDLE.RIVER_HALF + 1 + r.next() * 7)
		for k in 3:
			var h := 13 + r.next() * 12
			var lean := (r.next() - 0.5) * 7
			c.line([[x + k * 3, y], [x + k * 3 + lean, y - h]], 1.5, Color("5f8a50") if k % 2 else Color("47713f"))
			if k == 1:
				c.ellipse(x + 3 + lean, y - h, 1.7, 4.2, Color("6b4a33"))
