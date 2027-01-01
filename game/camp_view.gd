extends Node2D
## Bottom screen in Kindle Hollow: the map, one button in the middle for what you can do here, Party and Bag at the
## bottom, and their overlays.

const PEN := preload("res://game/pen.gd")
const RAND := preload("res://game/rand.gd")
const FIG := preload("res://game/figures.gd")
const SHEET := preload("res://game/sheet.gd")
const KINDLE := preload("res://game/kindle.gd")
const CAMP := preload("res://game/camp.gd")
const LURE := preload("res://game/lure.gd")
const FARM := preload("res://game/farm.gd")
const MENU := preload("res://game/menu.gd")
const ART := preload("res://game/item_art.gd")
const WALKER := preload("res://game/walker.gd")
const LAND := preload("res://game/land_art.gd")
const SKILLS := preload("res://game/skills.gd")
const HOME := preload("res://game/home.gd")
const MINE := preload("res://game/mine.gd")
const TOWN := preload("res://game/town.gd")
const BOARD := preload("res://game/board.gd")
const FONT := preload("res://fonts/grenze-latin-400-normal.woff2")
const BOLD := preload("res://fonts/grenze-latin-700-normal.woff2")
const BONE := Color("efe3cc")
const MOSS := Color("8fa58a")
const EMBER := Color("ff8f45")
const INK := Color("1c0f08")
const BUTTON := Color("22332f")

const MAP_SCALE := 412.0 / 1800
const MAP_BOTTOM := 251.0
const ACTION := Rect2(106, 157, 200, 46)
const SECOND := Rect2(106, 208, 200, 38)
const PARTY := Rect2(10, 314, 108, 38)
const BAG := Rect2(124, 314, 78, 38)
const SKILL := Rect2(208, 314, 100, 38)
const BUILD := Rect2(314, 314, 88, 38)
const SPRITE_SCALE := 5 / 3.0

var game: Node

var _pen := PEN.new()
var _wait := 0.0
var _map: Node2D # the land, and on it the trees and the torches, apart because they change on their own
var _woods: Node2D
var _lights: Node2D
var _tree_order := []
var _farm_was := []
var _open_was := ""
var _alpha_was := -1.0
var _crowns: Array[ArrayMesh] = []
var _spot: ArrayMesh # a torch on the map
var _back: ArrayMesh # the empty panel of the overlays
var _warmed := false
var _faces: Array[Sprite2D] = []


func _ready() -> void:
	for tones: Array in [["245045", "356a5a"], ["2a5a40", "3d7550"]]:
		var crown := PEN.new()
		crown.ellipse(0, -2, 7, 6.4, Color("10241c"))
		crown.ellipse(0, -3, 6, 5.4, Color(tones[0]))
		crown.ellipse(-1.5, -4.6, 2.8, 2.2, Color(tones[1]))
		_crowns.append(crown.mesh())
	var spot := PEN.new()
	spot.ellipse(0, 0, 1.8, 1.8, Color("ffb95c"))
	_spot = spot.mesh()
	var back := PEN.new()
	back.rect(0, 0, 412, 360, Color(3 / 255.0, 8 / 255.0, 8 / 255.0, 0.62))
	back.round_rect(MENU.PANEL.grow(2), 11, Color("4c6358"))
	back.round_rect(MENU.PANEL, 9, Color("182825"))
	back.round_rect(MENU.CROSS, 7, Color("c8372f"))
	var x := MENU.CROSS.get_center()
	back.line([[x.x - 6, x.y - 6], [x.x + 6, x.y + 6]], 3.4, Color.WHITE)
	back.line([[x.x - 6, x.y + 6], [x.x + 6, x.y - 6]], 3.4, Color.WHITE)
	_back = back.mesh()
	_map = SHEET.make(_draw_map)
	_map.show_behind_parent = true
	add_child(_map)
	_woods = SHEET.make(_draw_trees)
	_lights = SHEET.make(_draw_lights)
	for sheet: Node2D in [_woods, _lights]:
		sheet.show_behind_parent = true
		add_child(sheet)
	_tree_order = KINDLE.all_trees().filter(func(t: Dictionary) -> bool: return t.at.y <= KINDLE.SIZE.y - 20)
	_tree_order.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.at.y < b.at.y)
	for i in MENU.COLUMNS * MENU.ROWS:
		var face := WALKER.new()
		face.scale = Vector2.ONE * SPRITE_SCALE
		face.position = MENU.cell_box(i).get_center() + Vector2(0, 14)
		face.visible = false
		add_child(face)
		_faces.append(face)


func _process(delta: float) -> void:
	visible = game != null and game.state == game.Mode.HOLLOW
	if not visible:
		return
	modulate.a = 1 - game.blackout()
	var farm_is := [[game.farm.get_instance_id(), game.farm.roads.size() + game.farm.paved.size() * 10, game.farm.made, game.farm.house, game.home.stage, game.mine.look() / 4],
		[game.farm.get_instance_id(), game.farm.woods], [game.farm.get_instance_id(), game.farm.torches.hash()]]
	if farm_is != _farm_was:
		for i in 3:
			if _farm_was.is_empty() or farm_is[i] != _farm_was[i]:
				[_map, _woods, _lights][i].queue_redraw()
		_farm_was = farm_is
		_wait = 0.0
	var menu: MENU = game.menu_box
	var party: Array = game.menu_entries() if _shows_party(menu) else []
	for i in _faces.size():
		var which: int = i + game.menu_box.first_row * MENU.COLUMNS
		_faces[i].visible = which < party.size()
		_faces[i].position = menu.box(i).get_center() + Vector2(0, -24 if menu.open == "board" else 14)
		if _faces[i].visible:
			if _faces[i].id != party[which]:
				_faces[i].become(party[which])
			var chosen: bool = which == game.menu_box.cursor
			_faces[i].play("Walk" if chosen else "Idle", Vector2.DOWN, delta, 32 * delta)
	# Twenty times a second is plenty for a map, except when something was just pressed.
	# In between, the screen isn't drawn at all, which leaves more time for the top one.
	_wait -= delta
	var fading: bool = modulate.a != _alpha_was
	_alpha_was = modulate.a
	if _wait <= 0 or menu.open != _open_was or Input.is_anything_pressed() and menu.open != "":
		_wait = 0.05
		_open_was = menu.open
		queue_redraw()
		game.request_redraw(game.Screen.BOTTOM)
	elif fading or not party.is_empty():
		game.request_redraw(game.Screen.BOTTOM)


func tap(at: Vector2) -> void:
	_wait = 0.0
	if game.asleep >= 0:
		return
	if game.menu_box.open != "":
		game.tap_menu(at)
	elif PARTY.has_point(at):
		game.open_party()
	elif BAG.has_point(at):
		game.open_bag()
	elif SKILL.has_point(at):
		game.open_skills()
	elif BUILD.has_point(at):
		game.open_build()
	elif ACTION.has_point(at) and game.doings().size() > 0:
		game.act()
	elif SECOND.has_point(at) and not game.cutting().is_empty():
		game.cut()
	elif at.y < MAP_BOTTOM:
		game.hollow.goal = at / MAP_SCALE


func _text(text: String, box: Rect2, px: int, color: Color, font: Font = FONT, align := HORIZONTAL_ALIGNMENT_CENTER) -> void:
	var y := box.position.y + (box.size.y + font.get_ascent(px) - font.get_descent(px)) / 2
	draw_string(font, Vector2(box.position.x, y), text, align, box.size.x, px, color)


func _draw() -> void:
	if game == null or game.state != game.Mode.HOLLOW:
		return
	if not _warmed:
		_warm_up()
	_pen.clear()
	_marks()
	var actions: Array = game.doings()
	var action: Dictionary = actions[0] if not actions.is_empty() else {}
	if not action.is_empty():
		_pen.round_rect(ACTION.grow(2.5), 9, Color("0d1a18"))
		_pen.round_rect(ACTION, 7, BUTTON if action.id == "wait" else EMBER)
		if action.id == "wait":
			var k: float = game.camp.progress()
			_pen.round_rect(Rect2(ACTION.position + Vector2(12, 34), Vector2(ACTION.size.x - 24, 5)), 2.5, Color("0d1a18"))
			_pen.round_rect(Rect2(ACTION.position + Vector2(12, 34), Vector2(maxf((ACTION.size.x - 24) * k, 5), 5)), 2.5, EMBER)
	var cutting: bool = not game.cutting().is_empty()
	if cutting:
		_pen.round_rect(SECOND.grow(2.5), 8, Color("0d1a18"))
		_pen.round_rect(SECOND, 6, Color("c98a4b"))
	for button: Rect2 in [PARTY, BAG, SKILL, BUILD]:
		_pen.round_rect(button, 5, BUTTON)
	var keys := [[PARTY, "Start"], [BAG, "Y"], [SKILL, "R1"], [BUILD, "B"]]
	if not action.is_empty() and action.id != "wait":
		keys.append([ACTION, "A"])
	if cutting:
		keys.append([SECOND, "X"])
	for one: Array in keys:
		_pen.round_rect(_key_box(one[0], one[1]), 9, Color("0d1a18"))
	_pen.flush(get_canvas_item())
	if not action.is_empty():
		var box := ACTION
		if action.id == "wait":
			box.size.y -= 10
		if action.id != "wait":
			box = _beside_key(ACTION, "A")
		_text(action.label, box, 21 if action.label.length() < 17 else 18, BONE if action.id == "wait" else INK, BOLD)
	if cutting:
		_text("Cut down", _beside_key(SECOND, "X"), 18, INK, BOLD)
	_text("Party", _beside_key(PARTY, "Start"), 18, BONE, BOLD)
	_text("Bag", _beside_key(BAG, "Y"), 18, BONE, BOLD)
	_text("Skills", _beside_key(SKILL, "R1"), 18, BONE, BOLD)
	_text("Build", _beside_key(BUILD, "B"), 18, BONE, BOLD)
	for one: Array in keys:
		_text(one[1], _key_box(one[0], one[1]), 14, BONE, BOLD)
	_status()
	if game.menu_box.open != "":
		_overlay()


## The little sign on a button that says which key does the same.
func _key_box(button: Rect2, key: String) -> Rect2:
	var size := Vector2([20, 28, 42][clampi(key.length() - 1, 0, 2)], 20)
	return Rect2(button.position + Vector2(7, (button.size.y - size.y) / 2), size)


func _beside_key(button: Rect2, key: String) -> Rect2:
	var from := _key_box(button, key).end.x + 2
	return Rect2(from, button.position.y, button.end.x - from - 6, button.size.y)


func _status() -> void:
	var camp: CAMP = game.camp
	var each := []
	for i in camp.bowls.size():
		var food: String = camp.bowls[i].food
		if not camp.has_food(i):
			each.append("empty")
		elif LURE.coming(food, game.farm.everyone(game.party())).is_empty():
			each.append("%s, you have all of these" % CAMP.ITEMS[food].name)
		else:
			each.append("%d %s, %d%%" % [camp.bowls[i].meal, CAMP.ITEMS[food].name, roundi(LURE.spawn_chance(camp.bowls[i].meal) * 100)])
	if camp.count("bowl") > 0:
		each.append("one in your bag")
	var bowl := "No bowl yet" if each.is_empty() else ("Bowl: " if each.size() == 1 else "Bowls: ") + "  /  ".join(each)
	_text("Sticks round the fire: %d of %d" % [camp.sticks, CAMP.MAX_STICKS], Rect2(18, 257, 376, 24), 16, BONE, FONT, HORIZONTAL_ALIGNMENT_LEFT)
	_text("Day %d, %s" % [game.sky.day(), game.sky.words()], Rect2(238, 257, 156, 24), 16, EMBER if game.sky.is_dark() else Color("f2d25c"), BOLD, HORIZONTAL_ALIGNMENT_RIGHT)
	_text(bowl, Rect2(18, 280, 376, 24), 16 if FONT.get_string_size(bowl, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x < 376 else 13, MOSS, FONT, HORIZONTAL_ALIGNMENT_LEFT)


## Letters and icons take a moment the first time they are drawn. That happens here, unseen, while the picture is
## still dark, and not when you open something.
func _warm_up() -> void:
	_warmed = true
	var letters := ""
	for code in range(33, 127):
		letters += char(code)
	for one: Array in [[FONT, [13, 14, 15, 16]], [BOLD, [13, 14, 16, 18, 19, 21, 24]]]:
		for px: int in one[1]:
			draw_string(one[0], Vector2(0, 100), letters + "é", HORIZONTAL_ALIGNMENT_LEFT, -1, px, Color(1, 1, 1, 0))
	var pen := PEN.new()
	for id: String in CAMP.ITEMS.keys() + (CAMP.RECIPES.keys() + CAMP.MEALS.keys()).map(func(r: String) -> String: return "make_" + r) + ["board", "pot", "farm", "lane", "mine", "home", "area", "house", "ditch", "birdhouse", "pave_main", "pave_farm", "pave_lane", "pave_mine"]:
		ART.stamp(pen, id, 206, 60)


# --- Map ---

func _draw_map(c: PEN) -> void:
	c.rect(0, 0, 412, 360, Color("13201e"))
	c.rect(0, 0, 412, MAP_BOTTOM, Color("1b3a2d"))
	var s := MAP_SCALE
	var road := []
	for i in 32:
		var x := lerpf(KINDLE.CENTRE.x, KINDLE.ROAD_END, i / 31.0)
		road.append([x * s, KINDLE.road_y(x) * s])
	# All edges first and then all soil, so every road runs into the next.
	var made := KINDLE.made_roads.map(func(id: String) -> Array: return Array(KINDLE.road_line(id)).map(func(p: Vector2) -> Vector2: return p * s))
	for line: Array in made:
		c.line(line, 7.6, Color("2f3a29"))
	c.line(road, 10, Color("2f3a29"))
	c.ellipse(KINDLE.CENTRE.x * s, KINDLE.CENTRE.y * s, 29, 20, Color("2f3a29"))
	c.line(road, 7, Color("6d5840"))
	for line: Array in made:
		c.line(line, 4.8, Color("6d5840"))
	for id: String in KINDLE.paved:
		c.line(Array(KINDLE.middle_of(id)).map(func(p: Vector2) -> Vector2: return p * s), 6 if id == "main" else 4.4, Color("99a39b"))
	c.ellipse(KINDLE.CENTRE.x * s, KINDLE.CENTRE.y * s, 27, 18, Color("6d5840"))
	var river := []
	for i in 30:
		var y := i * KINDLE.SIZE.y / 29
		river.append([KINDLE.river_x(y) * s, minf(y * s, MAP_BOTTOM)])
	c.line(river, 24, Color("235055"))
	c.line(river, 18, Color("3a7c82"))
	_map_mountain(c)
	if game == null:
		return
	if game.farm.usable(0):
		for b: Vector2 in FARM.BEDS:
			c.round_rect(Rect2(b * s - Vector2(4.4, 3.2), Vector2(8.8, 6.4)), 1.4, Color("8a6a48"))
	if game.farm.house:
		for t: Vector2 in FARM.TREE_SPOTS:
			c.ellipse(t.x * s, t.y * s, 3.4, 3, Color("10241c"))
			c.ellipse(t.x * s, t.y * s - 0.6, 2.6, 2.3, Color("7fb556"))
		_map_house(c, FARM.HOUSE * s, Color("98744e"), Color("9c553c"))
	if game.home.stage == 1:
		var tent := KINDLE.HOME * s
		c.poly([[tent.x - 9, tent.y], [tent.x, tent.y - 14], [tent.x + 9, tent.y]], Color("a08158"))
		c.poly([[tent.x - 3, tent.y], [tent.x, tent.y - 7], [tent.x + 3, tent.y]], Color("20160f"))
	elif game.home.stage > 1:
		_map_house(c, KINDLE.HOME * s, Color("98744e") if game.home.stage == 2 else Color("8b9890"), Color("647f49") if game.home.stage == 2 else Color("4a6d76"))


func _map_house(c: PEN, at: Vector2, wall: Color, roof: Color) -> void:
	c.rect(at.x - 8, at.y - 8, 16, 8, wall)
	c.rect(at.x - 2, at.y - 5, 4, 5, Color("3b261a"))
	c.poly([[at.x - 11, at.y - 7], [at.x - 6, at.y - 15], [at.x + 6, at.y - 15], [at.x + 11, at.y - 7]], roof)


func _map_mountain(c: PEN) -> void:
	for layer: Array in [[1.0, Color("2f3d3b")], [0.93, Color("46554f")], [0.6, Color("55655f")], [0.28, Color("66776f")]]:
		var edge := []
		for i in 47:
			var x := i * 40.0
			edge.append(Vector2(x, KINDLE.cliff(x) * layer[0] + (sin(i * 2.3 + layer[0] * 7) * 6 if layer[0] < 0.9 else 0.0)) * MAP_SCALE)
		c.poly([Vector2(413, 0), Vector2(0, 0)] + edge, layer[1])
	var out := KINDLE.river_x(150) * MAP_SCALE
	c.ellipse(out, KINDLE.cliff(out / MAP_SCALE) * MAP_SCALE, 13, 9, Color("0a1213"))
	if game == null or game.mine.look() < 4:
		return
	var at := Vector2(KINDLE.MINE_X, KINDLE.cliff(KINDLE.MINE_X)) * MAP_SCALE
	if game.mine.open:
		c.ellipse(at.x, at.y - 5, 8.5, 10, Color("1a2322"))
		c.ellipse(at.x, at.y - 4, 6.4, 8, Color("04080a"))
		c.rect(at.x - 9, at.y + 1, 18, 5, Color("2f3d3b"))
	else:
		c.line([at, at + Vector2(-2, -7), at + Vector2(2, -13), at + Vector2(0, -20)], 2.6, Color("0a1213"))


func _draw_trees(c: PEN) -> void:
	for t: Dictionary in _tree_order:
		if KINDLE.is_felled(t):
			continue
		var p: Vector2 = t.at * MAP_SCALE
		c.save()
		c.translate(p.x, p.y)
		c.stamp(_crowns[t.kind % 2])
		c.restore()


func _draw_lights(c: PEN) -> void:
	if game != null:
		for at: Vector2 in game.farm.lit():
			c.save()
			c.translate(at.x * MAP_SCALE, at.y * MAP_SCALE)
			c.stamp(_spot)
			c.restore()
	c.rect(0, MAP_BOTTOM, 412, 360 - MAP_BOTTOM, Color("13201e"))
	c.rect(0, MAP_BOTTOM, 412, 1.4, Color("2f4a41"))


func _marks() -> void:
	var hollow: KINDLE = game.hollow
	var camp: CAMP = game.camp
	var s := MAP_SCALE
	FIG.fire(_pen, KINDLE.CENTRE.x * s, KINDLE.CENTRE.y * s + 6, 0.32 + camp.sticks * 0.03, game.now)
	var bag := KINDLE.bench() * s
	_pen.round_rect(Rect2(bag.x - 4.5, bag.y - 5, 9, 8), 2, ART.INK)
	_pen.round_rect(Rect2(bag.x - 3.6, bag.y - 4, 7.2, 6), 1.6, Color("b98a55"))
	for i in camp.bowls.size():
		ART.bowl(_pen, KINDLE.BOWLS[i].x * s, KINDLE.BOWLS[i].y * s, 0.36, camp.bowls[i].food if camp.has_food(i) else "")
	if game.birds.built:
		var home := KINDLE.BIRDHOUSE * s
		_pen.poly([[home.x - 5, home.y - 1], [home.x, home.y - 7], [home.x + 5, home.y - 1]], Color("9c553c"))
		_pen.rect(home.x - 3, home.y - 1, 6, 5, Color("b98a55"))
	if "board" in game.town.built:
		var board := KINDLE.BOARD * s
		_pen.rect(board.x - 5.6, board.y - 7, 11.2, 7.4, ART.INK)
		_pen.rect(board.x - 4.6, board.y - 6, 9.2, 5.4, Color("a5805a"))
		for i: int in game.board.open_notes():
			_pen.rect(board.x - 3.8 + i * 2.8, board.y - 5, 2, 3, BONE)
	if "pot" in game.town.built:
		var pot := KINDLE.POT * s
		_pen.ellipse(pot.x, pot.y - 2, 4.6, 4, ART.INK)
		_pen.ellipse(pot.x, pot.y - 2, 3.6, 3, Color("66736f"))
		_pen.ellipse(pot.x, pot.y - 3.4, 3, 1.1, Color("a5683a"))
	for b: Dictionary in KINDLE.BUSHES:
		var p: Vector2 = b.at * s
		_pen.ellipse(p.x, p.y, 6.5, 5.6, Color("10241c"))
		_pen.ellipse(p.x, p.y, 5.6, 4.7, Color("37704a"))
		if not camp.bare.has(b.id):
			for d: Array in [[-2.2, 0.6], [2.2, 0.8], [0, -1.8]]:
				_pen.ellipse(p.x + d[0], p.y + d[1], 1.6, 1.5, ART.BERRY[b.id][0])
	if game.farm.plan != "":
		if KINDLE.ROADS.has(game.farm.plan):
			_pen.line(Array(KINDLE.road_line(game.farm.plan)).map(func(p: Vector2) -> Vector2: return p * s), 2, Color(1, 0.75, 0.45, 0.7))
		for t: Dictionary in game.farm.in_way(game.farm.plan):
			_pen.ring(t.at.x * s, t.at.y * s - 3, 6.4, 2, EMBER)
	if hollow.goal != null:
		_pen.ring(hollow.goal.x * s, hollow.goal.y * s, 5, 1.6, EMBER)
	for wild: RefCounted in game.wilds:
		if wild.here():
			_dot(wild.at * s, 2.8, Color("f2d25c"))
	if game.friend.shown() > 0.5:
		_dot(game.friend.at * s, 2.6, Color("e09a52"))
	_dot(hollow.at * s, 3.4, BONE)


func _dot(at: Vector2, r: float, color: Color) -> void:
	_pen.ellipse(at.x, at.y, r + 1.6, r + 1.6, Color("0d1a18"))
	_pen.ellipse(at.x, at.y, r, r, color)


# --- Overlays ---

## Whether what is open shows Pokémon and not things.
static func _shows_party(menu: MENU) -> bool:
	return menu.open in ["party", "mine", "board"] or (menu.open == "house" and menu.tab == 0)


## One skill: the level, how far to the next, what it does now and what gives experience.
func _skills(pen: PEN, letters: bool) -> void:
	var skill: SKILLS = game.skills[game.menu_box.tab]
	var kind: Dictionary = SKILLS.KINDS[skill.kind]
	var bar := Rect2(34, 134, 344, 12)
	if not letters:
		pen.round_rect(bar.grow(1.5), 7, Color("0d1a18"))
		pen.round_rect(Rect2(bar.position, Vector2(maxf(bar.size.x * skill.progress(), 12), 12)), 6, EMBER)
		pen.round_rect(Rect2(34, 158, 344, 66), 6, Color("22332f"))
		return
	_text("Level %d" % skill.level, Rect2(34, 98, 170, 30), 26, BONE, BOLD, HORIZONTAL_ALIGNMENT_LEFT)
	var next := "The highest level" if skill.level >= SKILLS.MOST else "%d of %d exp" % [skill.points, skill.needed(skill.level + 1)]
	_text(next, Rect2(204, 100, 174, 28), 17, Color("cfd3c0"), FONT, HORIZONTAL_ALIGNMENT_RIGHT)
	var mining: bool = skill.kind == "mining"
	_text("Active boosts", Rect2(46, 162, 200, 18), 15, EMBER, BOLD, HORIZONTAL_ALIGNMENT_LEFT)
	_text("Double stones" if mining else "Double harvest", Rect2(46, 180, 220, 19), 16, BONE, FONT, HORIZONTAL_ALIGNMENT_LEFT)
	_text("%d%% chance" % roundi(skill.double_chance() * 100), Rect2(206, 180, 160, 19), 16, BONE, BOLD, HORIZONTAL_ALIGNMENT_RIGHT)
	_text("Mining time" if mining else "Search time", Rect2(46, 200, 220, 19), 16, BONE, FONT, HORIZONTAL_ALIGNMENT_LEFT)
	_text("-%d%%" % roundi(skill.faster() * 100) if skill.faster() > 0 else "no change yet", Rect2(206, 200, 160, 19), 16, BONE, BOLD, HORIZONTAL_ALIGNMENT_RIGHT)
	var gives := "Every find of stones: %d exp, by you or your Pokémon." % kind.exp.stone if mining else "Harvest %d, seeds %d, a tree cut down %d, other finds %d exp. What your Pokémon do counts too." % [kind.exp.harvest, kind.exp.seed, kind.exp.tree, kind.exp.item]
	draw_multiline_string(FONT, Vector2(34, 246), gives, HORIZONTAL_ALIGNMENT_LEFT, 344, 15, 2, Color("cfd3c0"))
	_text("Next: +5%% double at level %d, 1%% faster at the levels between." % ((skill.level / 10 + 1) * 10) if skill.level < 90 else "", Rect2(34, 274, 344, 18), 14, MOSS, FONT, HORIZONTAL_ALIGNMENT_LEFT)


## The notes on the board: who asks, what for, and how many hearts that one has.
func _notes(pen: PEN, letters: bool) -> void:
	var menu: MENU = game.menu_box
	var notes: Array = game.board.notes
	if not letters and not notes.is_empty():
		pen.round_rect(Rect2(29, 63, 354, 188), 6, Color("5f452d"))
		for k in 5:
			pen.line([[32, 84 + k * 36], [380, 84 + k * 36]], 1.2, Color("4a3524"))
	for i in notes.size():
		var n: Dictionary = notes[i]
		var box := menu.box(i)
		var middle := box.get_center().x
		if letters:
			_text(LURE.NAMES[n.dex], Rect2(box.position.x, box.position.y + 72, box.size.x, 18), 16, INK, BOLD)
			var wants: String = BOARD.PLACES[n.place].text if n.what == "torch" else "x%d" % n.amount
			_text("Done" if n.done else wants, Rect2(box.position.x, box.position.y + 132, box.size.x, 18), 16, Color("2f6b2e") if n.done else INK, BOLD)
			continue
		if i == menu.cursor:
			pen.round_rect(box.grow(2.5), 5, EMBER)
		pen.round_rect(box, 3, Color("b9ad95") if n.done else Color("efe3cc"))
		pen.ellipse(middle, box.position.y + 8, 4, 4, Color("8f1f27"))
		pen.ellipse(middle - 0.8, box.position.y + 7.2, 2.6, 2.6, Color("d63a35"))
		if n.done:
			pen.line([[middle - 11, box.position.y + 110], [middle - 3, box.position.y + 119], [middle + 13, box.position.y + 99]], 5, Color("2f6b2e"))
		else:
			ART.stamp(pen, n.what, middle, box.position.y + 111)
		for k in BOARD.HEARTS:
			ART.heart(pen, middle + (k - 2) * 15, box.position.y + 161, 5.4, Color("d63a35") if k < game.board.hearts.get(n.dex, 0) else Color("a3967d"))


func _overlay() -> void:
	var menu: MENU = game.menu_box
	var party := _shows_party(menu)
	var entries: Array = game.menu_entries()
	var pen := PEN.new()
	pen.stamp(_back)
	var tabs := menu.tabs()
	for i in tabs.size():
		if menu.on_tabs and i == menu.tab:
			pen.round_rect(menu.tab_box(i).grow(2), 6, BONE)
		pen.round_rect(menu.tab_box(i), 5, EMBER if i == menu.tab else BUTTON)
	var first := menu.first_row * MENU.COLUMNS
	var on_board := menu.open == "board"
	if on_board:
		_notes(pen, false)
	for slot in MENU.COLUMNS * MENU.ROWS:
		var i := slot + first
		if i >= entries.size() or on_board:
			break
		var box := MENU.cell_box(slot)
		var chosen: bool = i == menu.cursor and not menu.on_tabs
		if chosen:
			pen.round_rect(box.grow(2), 8, EMBER)
		pen.round_rect(box, 6, Color("30463f") if chosen else Color("22332f"))
		if not party:
			ART.stamp(pen, entries[i], box.get_center().x, box.position.y + 27)
		elif menu.open == "party":
			for k: int in game.board.hearts.get(entries[i], 0):
				ART.heart(pen, box.position.x + 9, box.position.y + 48 - k * 9, 3.6, Color("e0524a"))
	if menu.open == "skills":
		_skills(pen, false)
	var usable: bool = menu.open != "party" and not entries.is_empty() and not (on_board and game.board.notes[menu.cursor].done)
	if usable:
		pen.round_rect(MENU.USE, 6, EMBER)
	pen.flush(get_canvas_item())
	_text({"party": "Party", "bag": "Bag", "build": "Build", "house": "Farmhouse", "crate": "Crate", "skills": "Skills", "mine": "Mining", "chest": "Chest", "board": "Notice board", "pot": "Cooking pot"}[menu.open] if menu.plot < 0 else "Plant", Rect2(34, 28, 200, 32), 24, BONE, BOLD, HORIZONTAL_ALIGNMENT_LEFT)
	for i in tabs.size():
		_text(tabs[i], menu.tab_box(i), 16, INK if i == menu.tab else BONE, BOLD if i == menu.tab else FONT)
	if menu.open == "skills":
		_skills(pen, true)
		return
	if on_board:
		_notes(pen, true)
	for slot in MENU.COLUMNS * MENU.ROWS:
		var i := slot + first
		if i >= entries.size() or on_board:
			break
		var box := MENU.cell_box(slot)
		if party:
			if i < _at_work(menu):
				_text("at work", Rect2(box.position.x, box.position.y + 2, box.size.x, 15), 13, EMBER, BOLD)
			elif menu.open != "mine" and game.birds.built and game.BIRDS.is_bird(entries[i]):
				_text("scouting", Rect2(box.position.x, box.position.y + 2, box.size.x, 15), 13, EMBER, BOLD)
			_text(LURE.NAMES.get(entries[i], "No. %d" % entries[i]), Rect2(box.position.x, box.position.y + 52, box.size.x, 18), 14, BONE)
			continue
		var id: String = entries[i]
		_text(_name(id), Rect2(box.position.x, box.position.y + 50, box.size.x, 18), 14, BONE)
		if CAMP.ITEMS.has(id):
			var amount: int = game.farm.crate.get(id, 0) if menu.open == "crate" and menu.tab == 0 else game.home.chest.get(id, 0) if menu.open == "chest" and menu.tab == 0 else game.camp.count(id)
			_text("x%d" % amount, Rect2(box.position.x, box.position.y + 3, box.size.x - 6, 16), 14, BONE, BOLD, HORIZONTAL_ALIGNMENT_RIGHT)
	var words := menu.note
	if words == "":
		words = _about(entries)
	draw_multiline_string(FONT, Vector2(34, 266), words, HORIZONTAL_ALIGNMENT_LEFT, 252 if usable else 344, 15, 2, Color("cfd3c0"))
	if usable:
		_text(_button(entries[menu.cursor]), MENU.USE, 18, INK, BOLD)


func _at_work(menu: MENU) -> int:
	return {"house": game.farm.hands.size(), "mine": game.mine.hands.size()}.get(menu.open, 0)


func _name(id: String) -> String:
	if id == "home":
		return HOME.STAGES[game.home.stage].name if not game.home.finished() else "Your house"
	if id.begins_with("make_"):
		return CAMP.ITEMS[id.trim_prefix("make_")].name
	if TOWN.BUILDINGS.has(id):
		return TOWN.BUILDINGS[id].name
	return {"birdhouse": "Birdhouse", "farm": "Farm road", "area": "The farm", "house": "Farmhouse", "lane": "Crop road", "mine": "Mountain road", "pave_main": "Main road", "pave_farm": "Farm road", "pave_lane": "Crop road", "pave_mine": "To the mine", "ditch": "Irrigation"}.get(id, CAMP.ITEMS.get(id, {}).get("name", id))


func _button(entry: Variant) -> String:
	var menu: MENU = game.menu_box
	if menu.open == "board":
		return "Done" if game.board.notes[menu.cursor].what == "torch" else "Give"
	if menu.open == "pot":
		return "Cook"
	if entry is int:
		return "Recall" if menu.cursor < _at_work(menu) else "Send"
	if entry.begins_with("make_"):
		return "Craft"
	match menu.open:
		"build":
			if entry.begins_with("pave_"):
				return "Pave"
			if entry in ["birdhouse", "home"] or TOWN.BUILDINGS.has(entry):
				return "Build"
			if entry == "area" and game.farm.area_ready():
				return "Confirm"
			return "Where?" if entry == "house" else "Hide" if game.farm.plan == entry else "Show"
		"house":
			return "Dig"
		"crate", "chest":
			return "Take" if menu.tab == 0 else "Store"
	return "Plant" if menu.plot >= 0 else "Use"


func _project(id: String) -> String:
	var farm: FARM = game.farm
	var left := farm.in_way(id).size()
	var trees := "%d trees in the way. A grass Pokémon can cut them." % left
	match id:
		"home":
			return "%s. You have %d. It stands above the road, near the river.%s" % [HOME.price(game.home.stage), game.camp.count(HOME.STAGES[game.home.stage].cost.keys()[0]), " Sleep there to skip time." if game.home.stage == 0 else ""]
		"farm", "lane", "mine":
			return trees if left > 0 else "The way is clear. Stand on it with a fire Pokémon to burn the path."
		"area":
			if left > 0:
				return trees
			return "All clear. Make your farm here?" if farm.area_ready() else "The place is clear. First make the road to it."
	if id.begins_with("pave_"):
		return "A road of stone, to walk faster. %d stones. You have %d." % [FARM.pave_cost(id.trim_prefix("pave_")), game.camp.count("stone")]
	if TOWN.BUILDINGS.has(id):
		return "%s, by the campfire. %s" % [TOWN.price(id), TOWN.BUILDINGS[id].text]
	if id == "birdhouse":
		return "8 planks and 4 sticks, by the campfire. Birds in your party bring sticks and seeds from it."
	return "%d planks, and a Treecko or Chimchar to help. You have %d." % [FARM.HOUSE_COST.plank, game.camp.count("plank")]


func _about(entries: Array) -> String:
	var menu: MENU = game.menu_box
	match menu.open:
		"build":
			return "Everything is made. The rest you do at the farmhouse." if entries.is_empty() else _project(entries[menu.cursor])
		"house":
			if menu.tab == 0:
				return "Grass Pokémon harvest, water Pokémon water. You have none in your party." if entries.is_empty() else "%d of %d at work. Grass Pokémon harvest, water Pokémon water." % [game.farm.hands.size(), FARM.WORKERS]
			if entries[menu.cursor] == "ditch":
				return "10 sticks and 5 logs a metre. You have %d and %d. Made: %d of %d." % [game.camp.count("stick"), game.camp.count("log"), game.farm.metres, FARM.METRES]
		"crate":
			if entries.is_empty():
				return "The crate is empty." if menu.tab == 0 else "No berries in your bag."
		"board":
			if entries.is_empty():
				return "Nobody lives with you yet. Once a Pokémon does, it writes here every morning."
			var n: Dictionary = game.board.notes[menu.cursor]
			if n.done:
				return "%s is happy. New notes come every morning at 07:00." % LURE.NAMES[n.dex]
			return "%s%s\nFor you: %s, and a heart." % [BOARD.words(n), "" if n.what == "torch" else " You have %d." % game.camp.count(n.what), BOARD.pay_words(n)]
		"mine":
			if entries.is_empty():
				return "Aipom, Pansage, Pansear, Panpour and Chimchar can mine. You have none in your party."
			return "%d at work. Mined %d times so far. There %s %d stone%s in the crate." % [game.mine.hands.size(), game.mine.strikes, "is" if game.mine.stones == 1 else "are", game.mine.stones, "" if game.mine.stones == 1 else "s"]
		"chest":
			if entries.is_empty():
				return "The chest is empty." if menu.tab == 0 else "Your bag is empty."
	if menu.plot >= 0 and entries.is_empty():
		return "No seeds."
	if menu.open == "party":
		if entries.is_empty():
			return "No Pokémon yet."
		var hearts: int = game.board.hearts.get(entries[menu.cursor], 0)
		return "%d Pokémon with you.%s" % [entries.size(), "" if hearts == 0 else " %s has %d of %d hearts: %d%% faster at work." % [LURE.NAMES[entries[menu.cursor]], hearts, BOARD.HEARTS, roundi(hearts * BOARD.FASTER * 100)]]
	if entries.is_empty():
		return "No food yet. Berries grow along the road." if menu.tab == 0 else "Nothing yet. Search by the trees and the river."
	var id: String = entries[menu.cursor]
	if id.begins_with("make_"):
		var recipe := CAMP.recipe_for(id.trim_prefix("make_"))
		return "%s You have %s." % [recipe.text, " and ".join(recipe.cost.keys().map(func(part: String) -> String: return str(game.camp.count(part))))]
	if id == "bread" and game.town.bread_left > 0:
		return "Your workers still have bread, for %d more hours." % game.town.hours_left()
	return CAMP.ITEMS[id].text
