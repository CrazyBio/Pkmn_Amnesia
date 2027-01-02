extends Node2D
## Bottom screen in Kindle Hollow (owner's layout, 0.19.0): four menus and the time in a band at the top, below it the
## map with one button in the middle for what you can do here and Build in the corner, and the overlays.

const FORMS := preload("res://game/forms.gd")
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
const DEX := preload("res://game/dex.gd")
const DUNGEON := preload("res://game/dungeon.gd")
const MARKET := preload("res://game/market.gd")
const NURSERY := preload("res://game/nursery.gd")
const LOOM := preload("res://game/loom.gd")
const HONEY := preload("res://game/honey.gd")
const CAVES := preload("res://game/caves.gd")
const DOJO := preload("res://game/dojo.gd")
const GROWTH := preload("res://game/growth.gd")
const MOVES := preload("res://game/moves.gd")
const KEYS := preload("res://game/keys.gd")
const ICONS := preload("res://game/icons.gd")
const TYPES := "res://types/%s.png" # the type icons from the owner's PokeWalkGotchi, and a fairy one in their style
const TYPE := 15.0 # their size: exactly one pixel for each of the Thor's
const PORTRAITS := "res://portraits/%d.png" # Normal.png of everyone in PMD SpriteCollab
const NOBODY := "res://sprites/0.png" # the question mark
const PORTRAIT := 40.0 # its size in the Pokédex: each of its pixels is then exactly three of the Thor's
const FONT := preload("res://fonts/grenze-latin-400-normal.woff2")
const BOLD := preload("res://fonts/grenze-latin-700-normal.woff2")
const BONE := Color("efe3cc")
const MOSS := Color("8fa58a")
const EMBER := Color("ff8f45")
const INK := Color("1c0f08")
const BUTTON := Color("22332f")

const MAP_SCALE := 412.0 / 1800
const MAP_BOTTOM := 251.0 # how high the map is
const MAP_TOP := 109.0 # where it begins
const BAND := Color("13201e")
const ACTION := Rect2(106, 261, 200, 46)
const SECOND := Rect2(106, 313, 200, 38)
const DEX_BUTTON := Rect2(8, 7, 96, 45)
const POKEMON := Rect2(8, 57, 96, 45)
const SKILL := Rect2(308, 7, 96, 45)
const BAG := Rect2(308, 57, 96, 45)
const BUILD := Rect2(314, 306, 90, 46)
const SPRITE_SCALE := 5 / 3.0

var game: Node

var _pen := PEN.new()
var _wait := 0.0
var _map: Node2D # the land, and on it the trees and the torches, apart because they change on their own
var _woods: Node2D
var _lights: Node2D
var _tree_order := []
var _farm_was := []
var _land := [] # what the map shows of what you made, looked up again when farm.version goes up
var _land_version := -1
var _tool_was := ""
var _open_was := ""
var _alpha_was := -1.0
var _crowns: Array[ArrayMesh] = []
var _spot: ArrayMesh # a torch on the map
var _back: ArrayMesh # the empty panel of the overlays
var _warmed := false
var _faces: Array[Sprite2D] = []
var _pictures := {} # number -> [texture, the part of it that is the picture]
var _types := {} # type -> its icon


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
	for sheet: Node2D in [_map, _woods, _lights]:
		sheet.position.y = MAP_TOP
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
	if game.farm.version != _land_version or _farm_was.is_empty() or _farm_was[1][0] != game.farm.get_instance_id():
		_land_version = game.farm.version
		_land = [game.farm.lines.hash(), game.farm.surface.hash(), game.farm.ditches.hash(), game.farm.fences.hash(), KINDLE.spots.hash(), game.farm.plots.map(func(p: Dictionary) -> Vector2: return p.at).hash()]
	var farm_is := [[game.farm.get_instance_id(), _land, game.home.stage, game.mine.look() / 4, KINDLE.ring],
		[game.farm.get_instance_id(), game.farm.woods], [game.farm.get_instance_id(), game.farm.torches.hash()]]
	if farm_is != _farm_was:
		for i in 3:
			if _farm_was.is_empty() or farm_is[i] != _farm_was[i]:
				[_map, _woods, _lights][i].queue_redraw()
		_farm_was = farm_is
		_wait = 0.0
	var menu: MENU = game.menu_box
	var party := []
	if _shows_party(menu):
		party = game.menu_entries().map(func(dex: int) -> int: return FORMS.of(dex))
	elif menu.open == "shrine": # what it can become
		party = game.menu_entries().map(func(id: String) -> int: return int(id.trim_prefix("into:")))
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
	if _wait <= 0 or menu.open != _open_was or game.tool != _tool_was or Input.is_anything_pressed() and menu.open != "":
		_wait = 0.05
		_open_was = menu.open
		_tool_was = game.tool
		queue_redraw()
		game.request_redraw(game.Screen.BOTTOM)
	elif fading or not party.is_empty():
		game.request_redraw(game.Screen.BOTTOM)


## The five menus: [[box, key, icon, what it does], ...].
func _bar() -> Array:
	return [[DEX_BUTTON, KEYS.label("prev_tab"), "dex", game.open_dex], [POKEMON, KEYS.label("party"), "pokemon", game.open_party], [SKILL, KEYS.label("next_tab"), "skills", game.open_skills], [BAG, KEYS.label("bag"), "bag", game.open_bag], [BUILD, KEYS.label("back"), "build", game.open_build]]


func tap(at: Vector2) -> void:
	_wait = 0.0
	if game.asleep >= 0:
		return
	if game.tool != "":
		var buttons: Array = game.tool_buttons()
		for i in buttons.size():
			if _tool_box(i, buttons.size()).has_point(at):
				buttons[i].call.call()
				return
		if at.y > MAP_TOP:
			game.look_at_map(on_land(at))
		return
	if game.menu_box.open != "":
		game.tap_menu(at)
		return
	for one: Array in _bar():
		if one[0].has_point(at):
			one[3].call()
			return
	if ACTION.has_point(at) and game.doings().size() > 0:
		game.act()
	elif SECOND.has_point(at) and not game.second().is_empty():
		game.cut()
	elif at.y > MAP_TOP:
		game.hollow.goal = on_land(at)


## Which place in the hollow is under a finger on the map.
static func on_land(at: Vector2) -> Vector2:
	return (at - Vector2(0, MAP_TOP)) / MAP_SCALE


## Where a place in the hollow is on the map.
static func on_map(at: Vector2) -> Vector2:
	return at * MAP_SCALE + Vector2(0, MAP_TOP)


func _text(text: String, box: Rect2, px: int, color: Color, font: Font = FONT, align := HORIZONTAL_ALIGNMENT_CENTER) -> void:
	var y := box.position.y + (box.size.y + font.get_ascent(px) - font.get_descent(px)) / 2
	draw_string(font, Vector2(box.position.x, y), text, align, box.size.x, px, color)


func _draw() -> void:
	if game == null or game.state != game.Mode.HOLLOW:
		return
	if not _warmed:
		_warm_up()
	_pen.clear()
	_pen.save()
	_pen.translate(0, MAP_TOP)
	_marks()
	_pen.restore()
	_pen.rect(0, 0, 412, MAP_TOP, BAND)
	_pen.rect(0, MAP_TOP - 1.4, 412, 1.4, Color("2f4a41"))
	if game.tool != "":
		_tool()
		return
	var actions: Array = game.doings()
	var action: Dictionary = actions[0] if not actions.is_empty() else {}
	if not action.is_empty():
		_pen.round_rect(ACTION.grow(2.5), 9, Color("0d1a18"))
		_pen.round_rect(ACTION, 7, BUTTON if action.id == "wait" else EMBER)
		if action.id == "wait":
			var k: float = game.camp.progress()
			_pen.round_rect(Rect2(ACTION.position + Vector2(12, 34), Vector2(ACTION.size.x - 24, 5)), 2.5, Color("0d1a18"))
			_pen.round_rect(Rect2(ACTION.position + Vector2(12, 34), Vector2(maxf((ACTION.size.x - 24) * k, 5), 5)), 2.5, EMBER)
	var second: Dictionary = game.second()
	var cutting: bool = not second.is_empty()
	if cutting:
		_pen.round_rect(SECOND.grow(2.5), 8, Color("0d1a18"))
		_pen.round_rect(SECOND, 6, Color("c98a4b"))
	var bar := _bar()
	for one: Array in bar:
		if one[0] == BUILD: # this one lies on the map
			_pen.round_rect(BUILD.grow(2.5), 9, Color("0d1a18"))
		_pen.round_rect(one[0], 7, BUTTON)
		var room := _beside_key(one[0], one[1])
		ICONS.stamp(_pen, one[2], room.get_center().x + 1, room.get_center().y, 1.1)
		if one[2] == "dex" and not game.mine.open: # nobody has found it yet
			_pen.round_rect(one[0], 7, Color(BUTTON, 0.78))
	ICONS.stamp(_pen, game.sky.period(), 249, 62, 1.15)
	var keys := bar.map(func(one: Array) -> Array: return [one[0], one[1]])
	if not action.is_empty() and action.id != "wait":
		keys.append([ACTION, KEYS.label("act")])
	if cutting:
		keys.append([SECOND, KEYS.label("cut")])
	for one: Array in keys:
		_pen.round_rect(_key_box(one[0], one[1]), 9, Color("0d1a18"))
	_pen.flush(get_canvas_item())
	if not action.is_empty():
		var box := ACTION
		if action.id == "wait":
			box.size.y -= 10
		if action.id != "wait":
			box = _beside_key(ACTION, KEYS.label("act"))
		_text(action.label, box, 21 if action.label.length() < 17 else 18, BONE if action.id == "wait" else INK, BOLD)
	if cutting:
		_text(second.label, _beside_key(SECOND, KEYS.label("cut")), 18, INK, BOLD)
	for one: Array in keys:
		_text(one[1], _key_box(one[0], one[1]), 14, BONE, BOLD)
	_text("Day %d" % game.sky.day(), Rect2(112, 15, 188, 22), 18, MOSS, BOLD)
	_text(game.sky.words(), Rect2(150, 42, 76, 40), 32, EMBER if game.sky.is_dark() else Color("f2d25c"), BOLD)
	if game.menu_box.open != "":
		_overlay()


static func _tool_box(i: int, of: int) -> Rect2:
	var wide := (392.0 - (of - 1) * 8) / of
	return Rect2(10 + i * (wide + 8), 58, wide, 42)


## While you place something or draw a road: what to do, and the buttons for it.
func _tool() -> void:
	var buttons: Array = game.tool_buttons()
	for i in buttons.size():
		var box := _tool_box(i, buttons.size())
		_pen.round_rect(box, 6, EMBER if buttons[i].has("main") and (game.tool != "place" or game.ghost.why == "") else BUTTON)
		_pen.round_rect(_key_box(box, buttons[i].key), 9, Color("0d1a18"))
	_pen.flush(get_canvas_item())
	for i in buttons.size():
		var box := _tool_box(i, buttons.size())
		_text(buttons[i].label, _beside_key(box, buttons[i].key), 19 if buttons.size() < 4 else 14, INK if buttons[i].has("main") and (game.tool != "place" or game.ghost.why == "") else BONE, BOLD)
		_text(buttons[i].key, _key_box(box, buttons[i].key), 14, BONE, BOLD)
	var words: Array = game.tool_words()
	_text(words[0], Rect2(12, 5, 388, 26), 20, BONE, BOLD)
	_text(words[1], Rect2(12, 30, 388, 22), 15, EMBER if game.tool == "place" and game.ghost.why != "" else MOSS)


## The little sign on a button that says which key does the same.
func _key_box(button: Rect2, key: String) -> Rect2:
	var size := Vector2([20, 28, 42, 42, 42, 46][clampi(key.length() - 1, 0, 5)], 20)
	return Rect2(button.position + Vector2(7, (button.size.y - size.y) / 2), size)


func _beside_key(button: Rect2, key: String) -> Rect2:
	var from := _key_box(button, key).end.x + 2
	return Rect2(from, button.position.y, button.end.x - from - 6, button.size.y)



## Letters and icons take a moment the first time they are drawn. That happens here, unseen, while the picture is
## still dark, and not when you open something.
func _warm_up() -> void:
	_warmed = true
	var letters := ""
	for code in range(33, 127):
		letters += char(code)
	for one: Array in [[FONT, [13, 14, 15, 16]], [BOLD, [12, 13, 14, 16, 18, 19, 21, 24, 32]]]:
		for px: int in one[1]:
			draw_string(one[0], Vector2(0, 100), letters + "é", HORIZONTAL_ALIGNMENT_LEFT, -1, px, Color(1, 1, 1, 0))
	var pen := PEN.new()
	for id: String in ["dex", "pokemon", "skills", "bag", "build", "morning", "day", "evening", "night"]:
		ICONS.stamp(pen, id, 206, 60)
	for type: String in MENU.TYPES:
		draw_texture_rect(_type(type), Rect2(0, 0, 4, 4), false, Color(1, 1, 1, 0))
	for id: String in ["coin", "keys"] + MARKET.UPGRADES.keys() + CAMP.ITEMS.keys() + ["done"] + CAVES.keys().map(func(key: String) -> String: return "cave_" + key) + (CAMP.RECIPES.keys() + CAMP.MEALS.keys()).map(func(r: String) -> String: return "make_" + r) + PROJECTS.keys() + ["home", "house", "birdhouse"] + TOWN.BUILDINGS.keys() + TOWN.WORKS.keys():
		ART.stamp(pen, id, 206, 60)
	for dex: int in [0] + DEX.all(): # the pictures of the Pokédex
		var one := _picture_of(dex)
		draw_texture_rect_region(one[0], Rect2(0, 0, 4, 4), one[1], Color(1, 1, 1, 0))


func _type(type: String) -> Texture2D:
	if not _types.has(type):
		_types[type] = load(TYPES % type)
	return _types[type]


## The portrait of one Pokémon: [texture, which part]. 0 is the question mark.
func _picture_of(dex: int) -> Array:
	if not _pictures.has(dex):
		var whole: Texture2D = load(PORTRAITS % dex if dex > 0 else NOBODY)
		_pictures[dex] = [whole, Rect2(Vector2.ZERO, whole.get_size()) if dex > 0 else Rect2(whole.get_image().get_used_rect())]
	return _pictures[dex]


# --- Map ---

func _draw_map(c: PEN) -> void:
	c.rect(0, 0, 412, MAP_BOTTOM, Color("1b3a2d"))
	var s := MAP_SCALE
	if game != null:
		for line: PackedVector2Array in game.farm.ditches:
			c.line(_thin(line), 4.5, Color("3a7c82"))
	# All edges first and then all soil, so every road runs into the next.
	var made := KINDLE.made_roads.map(func(id: String) -> Array: return _thin(KINDLE.road_line(id)))
	for line: Array in made:
		c.line(line, 10, Color("2f3a29"))
	c.ellipse(KINDLE.CENTRE.x * s, KINDLE.CENTRE.y * s, KINDLE.SOIL.x * s + 2, KINDLE.SOIL.y * s + 2, Color("2f3a29"))
	for line: Array in made:
		c.line(line, 7, Color("6d5840"))
	for id: String in KINDLE.surface:
		c.line(_thin(KINDLE.road_line(id)), 6, Color("99a39b") if KINDLE.surface[id] == "stone" else Color("b58c60"))
	c.ellipse(KINDLE.CENTRE.x * s, KINDLE.CENTRE.y * s, KINDLE.SOIL.x * s, KINDLE.SOIL.y * s, {"dirt": Color("6d5840"), "wood": Color("b58c60"), "stone": Color("99a39b")}[KINDLE.ring])
	var river := []
	for i in 30:
		var y := i * KINDLE.SIZE.y / 29
		river.append([KINDLE.river_x(y) * s, minf(y * s, MAP_BOTTOM)])
	c.line(river, 24, Color("235055"))
	c.line(river, 18, Color("3a7c82"))
	_map_mountain(c)
	if game == null:
		return
	for p: Dictionary in game.farm.plots:
		var at: Vector2 = p.at * s
		if p.kind == "bed":
			c.round_rect(Rect2(at - Vector2(4.4, 3.2), Vector2(8.8, 6.4)), 1.4, Color("8a6a48"))
		else:
			c.ellipse(at.x, at.y, 3.4, 3, Color("10241c"))
			c.ellipse(at.x, at.y - 0.6, 2.6, 2.3, Color("7fb556"))
	for one: Dictionary in game.farm.fences:
		c.line(_thin(one.line), 2, Color("b98a55"))
	if KINDLE.spots.has("house"):
		_map_house(c, KINDLE.spot("house") * s, Color("98744e"), Color("9c553c"))
	if game.home.stage == 1:
		var tent := KINDLE.spot("home") * s
		c.poly([[tent.x - 9, tent.y], [tent.x, tent.y - 14], [tent.x + 9, tent.y]], Color("a08158"))
		c.poly([[tent.x - 3, tent.y], [tent.x, tent.y - 7], [tent.x + 3, tent.y]], Color("20160f"))
	elif game.home.stage > 1:
		_map_house(c, KINDLE.spot("home") * s, Color("98744e") if game.home.stage == 2 else Color("8b9890"), Color("647f49") if game.home.stage == 2 else Color("4a6d76"))


## A line as the map shows it. A third of the points is enough there.
static func _thin(line: PackedVector2Array) -> Array:
	var out := []
	for i in range(0, line.size(), 3):
		out.append(line[i] * MAP_SCALE)
	out.append(line[-1] * MAP_SCALE)
	return out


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
	var foot := KINDLE.cliff(out / MAP_SCALE) * MAP_SCALE
	c.rect(out - 9, 0, 18, foot, Color("8fc3c4")) # the waterfall
	for x: float in [-5.0, 1.0, 6.0]:
		c.line([[out + x, 0], [out + x, foot]], 1.6, Color("dff2ee"))
	c.ellipse(out, foot, 13, 4, Color("dff2ee"))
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


func _marks() -> void:
	var hollow: KINDLE = game.hollow
	var camp: CAMP = game.camp
	var s := MAP_SCALE
	FIG.fire(_pen, KINDLE.CENTRE.x * s, KINDLE.CENTRE.y * s + 6, 0.32 + camp.sticks * 0.03, game.now)
	var bag := KINDLE.bench() * s
	_pen.round_rect(Rect2(bag.x - 4.5, bag.y - 5, 9, 8), 2, ART.INK)
	_pen.round_rect(Rect2(bag.x - 3.6, bag.y - 4, 7.2, 6), 1.6, Color("b98a55"))
	if not camp.book:
		var book := KINDLE.BOOK * s
		_pen.round_rect(Rect2(book.x - 4, book.y - 3, 8, 6), 1, ART.INK)
		_pen.round_rect(Rect2(book.x - 3, book.y - 2.2, 6, 4.4), 0.8, Color("c8563a"))
	for i in camp.bowls.size():
		var at := KINDLE.spot("bowl%d" % i) * s
		ART.bowl(_pen, at.x, at.y, 0.36, camp.bowls[i].food if camp.has_food(i) else "", maxi(camp.bowls[i].meal, 1), camp.sweet(i))
	if game.birds.built:
		var home := KINDLE.spot("birdhouse") * s
		_pen.poly([[home.x - 5, home.y - 1], [home.x, home.y - 7], [home.x + 5, home.y - 1]], Color("9c553c"))
		_pen.rect(home.x - 3, home.y - 1, 6, 5, Color("b98a55"))
	if "board" in game.town.built:
		var board := KINDLE.spot("board") * s
		_pen.rect(board.x - 5.6, board.y - 7, 11.2, 7.4, ART.INK)
		_pen.rect(board.x - 4.6, board.y - 6, 9.2, 5.4, Color("a5805a"))
		for i: int in game.board.open_notes():
			_pen.rect(board.x - 3.8 + i * 2.8, board.y - 5, 2, 3, BONE)
	if "pot" in game.town.built:
		var pot := KINDLE.spot("pot") * s
		_pen.ellipse(pot.x, pot.y - 2, 4.6, 4, ART.INK)
		_pen.ellipse(pot.x, pot.y - 2, 3.6, 3, Color("66736f"))
		_pen.ellipse(pot.x, pot.y - 3.4, 3, 1.1, Color("a5683a"))
	if "market" in game.town.built:
		var stall := KINDLE.spot("market") * s
		_pen.rect(stall.x - 6.4, stall.y - 5, 12.8, 5.6, ART.INK)
		_pen.rect(stall.x - 5.4, stall.y - 4, 10.8, 3.8, Color("a5805a"))
		for i in 4:
			_pen.rect(stall.x - 6.4 + i * 3.2, stall.y - 9, 3.2, 4.4, Color("c8372f") if i % 2 else BONE)
	if "nursery" in game.town.built:
		var nest := KINDLE.spot("nursery") * s
		_pen.rect(nest.x - 9, nest.y - 8, 18, 8, ART.INK)
		_pen.rect(nest.x - 8, nest.y - 7, 16, 6, Color("d9b870"))
		_pen.poly([[nest.x - 12, nest.y - 7], [nest.x - 7, nest.y - 14], [nest.x + 7, nest.y - 14], [nest.x + 12, nest.y - 7]], Color("e88aa8"))
	if "loom" in game.town.built:
		var weave := KINDLE.spot("loom") * s
		_pen.rect(weave.x - 8, weave.y - 7, 16, 7.6, ART.INK)
		_pen.rect(weave.x - 7, weave.y - 6, 14, 5.6, Color("a5805a"))
		_pen.poly([[weave.x - 11, weave.y - 6], [weave.x - 6, weave.y - 13], [weave.x + 6, weave.y - 13], [weave.x + 11, weave.y - 6]], Color("7fb556"))
		_pen.ellipse(weave.x, weave.y - 9, 2.6, 2.6, BONE)
	if "spinda" in game.town.built:
		var tent := KINDLE.spot("spinda") * s
		_pen.rect(tent.x - 6.4, tent.y - 5, 12.8, 5.6, ART.INK)
		_pen.rect(tent.x - 5.4, tent.y - 4, 10.8, 3.8, Color("a5805a"))
		_pen.poly([[tent.x - 8, tent.y - 5], [tent.x, tent.y - 12], [tent.x + 8, tent.y - 5]], Color("f1e2c6"))
		_pen.ellipse(tent.x - 2, tent.y - 7, 1.5, 1.3, Color("d9583f"))
		_pen.ellipse(tent.x + 2.4, tent.y - 6.4, 1.3, 1.1, Color("d9583f"))
	if "honey" in game.town.built:
		var hive := KINDLE.spot("honey") * s
		_pen.rect(hive.x - 6.4, hive.y - 5, 12.8, 5.6, ART.INK)
		_pen.rect(hive.x - 5.4, hive.y - 4, 10.8, 3.8, Color("a5805a"))
		for k in 3:
			_pen.ellipse(hive.x, hive.y - 6 - k * 2.6, 6.6 - k * 1.5, 2.4, ART.INK)
			_pen.ellipse(hive.x, hive.y - 6 - k * 2.6, 5.6 - k * 1.5, 1.7, Color("f2b93c"))
	if "shrine" in game.town.built:
		var arch := KINDLE.spot("shrine") * s
		_pen.ellipse(arch.x, arch.y, 10, 3.4, ART.INK)
		_pen.ellipse(arch.x, arch.y - 0.6, 9, 2.6, Color("8fa3a6"))
		_pen.ring(arch.x, arch.y - 7.6, 5.4, 4, ART.INK)
		_pen.ring(arch.x, arch.y - 7.6, 5.4, 2.4, Color("bfe6ff"))
	if "dojo" in game.town.built:
		var square := KINDLE.spot("dojo") * s
		_pen.round_rect(Rect2(square.x - 12, square.y, 24, 12), 2, ART.INK)
		_pen.round_rect(Rect2(square.x - 11, square.y + 1, 22, 10), 1.6, Color("8f9a90"))
		_pen.rect(square.x - 7, square.y + 3, 14, 6.4, Color("d8c592"))
		_pen.line([[square.x - 5, square.y + 2], [square.x - 5, square.y - 6]], 1.8, Color("b8432f"))
		_pen.line([[square.x + 5, square.y + 2], [square.x + 5, square.y - 6]], 1.8, Color("b8432f"))
		_pen.line([[square.x - 8, square.y - 6], [square.x + 8, square.y - 6]], 2.4, Color("b8432f"))
	if "lab" in game.town.built:
		var lab := KINDLE.spot("lab") * s
		_pen.ellipse(lab.x, lab.y - 8, 7, 6.6, ART.INK)
		_pen.ellipse(lab.x, lab.y - 8, 6, 5.6, Color("7ff0c8"))
		_pen.rect(lab.x - 9, lab.y - 8, 18, 8.4, ART.INK)
		_pen.rect(lab.x - 8, lab.y - 7, 16, 6.4, Color("b9c6c4"))
	for net: Dictionary in game.farm.nets.all:
		_pen.line([[net.at.x * s - 3.4, net.at.y * s], [net.at.x * s + 3.4, net.at.y * s]], 4.2, ART.INK)
		_pen.line([[net.at.x * s - 3.4, net.at.y * s], [net.at.x * s + 3.4, net.at.y * s]], 2.4, Color("7fdc6a") if not net.holds.is_empty() else Color("e4dec9"))
	for b: Dictionary in KINDLE.bushes:
		var p: Vector2 = b.at * s
		_pen.ellipse(p.x, p.y, 6.5, 5.6, Color("10241c"))
		_pen.ellipse(p.x, p.y, 5.6, 4.7, Color("37704a"))
		if not camp.bare.has(b.id):
			for d: Array in [[-2.2, 0.6], [2.2, 0.8], [0, -1.8]]:
				_pen.ellipse(p.x + d[0], p.y + d[1], 1.6, 1.5, ART.BERRY[b.id][0])
	for kind: String in game.farm.plans:
		for line: PackedVector2Array in game.farm.plans[kind]:
			_pen.line(_thin(line), 2, Color(0.55, 0.85, 0.95, 0.85) if kind == "ditch" else Color(1, 0.75, 0.45, 0.8))
		for t: Dictionary in game.farm.in_way(kind):
			_pen.ring(t.at.x * s, t.at.y * s - 3, 6.4, 2, EMBER)
	if game.tool != "":
		_pen.ring(game.aim.x * s, game.aim.y * s, 6, 2, Color("ffdf8f"))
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
	return menu.picks()


## At Meowth's and Spinda's you say first which Pokémon it is for.
static func _choosing_who(menu: MENU) -> bool:
	return menu.open in ["market", "spinda", "shrine"] and menu.who == 0


## The book itself is on the top screen (owner, 0.22.0). Here is how to read it.
func _reading() -> void:
	var pen := PEN.new()
	pen.stamp(_back)
	pen.save()
	pen.translate(206, 112)
	pen.scale(2.2, 2.2)
	ART.stamp(pen, "book", 0, 0)
	pen.restore()
	var keys := [[KEYS.label("prev_tab"), 100.0], [KEYS.label("next_tab"), 146.0], [KEYS.label("act"), 100.0], [KEYS.label("back"), 100.0]]
	for i in 4:
		pen.round_rect(Rect2(keys[i][1], [172, 172, 202, 232][i], 42, 20), 9, Color("0d1a18"))
	pen.flush(get_canvas_item())
	_text("Old book", Rect2(34, 28, 200, 32), 24, BONE, BOLD, HORIZONTAL_ALIGNMENT_LEFT)
	for i in 4:
		_text(keys[i][0], Rect2(keys[i][1], [172, 172, 202, 232][i], 42, 20), 14, BONE, BOLD)
	for one: Array in [["another tab", 196, 172], ["choose", 150, 202], ["close the book", 150, 232]]:
		_text(one[0], Rect2(one[1], one[2], 180, 20), 16, Color("cfd3c0"), FONT, HORIZONTAL_ALIGNMENT_LEFT)
	_text("It lies open on the top screen. You can tap it there too.", Rect2(34, 266, 344, 20), 15, MOSS)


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
	var gives := "Every stone: %d exp, whether you or your Pokémon find it." % kind.exp.stone if mining else "Each berry or wheat: %d exp. Each seed: %d. Each stick, log, string or thing in a net: %d. What your Pokémon do counts too." % [kind.exp.harvest, kind.exp.seed, kind.exp.item]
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
			_text(FORMS.name_of(n.dex), Rect2(box.position.x, box.position.y + 72, box.size.x, 18), 16, INK, BOLD)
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


## The Pokédex: a picture of everyone you have, a question mark for the others, and below it who it is or a hint.
func _dex() -> void:
	var menu: MENU = game.menu_box
	var all := DEX.all()
	var friends: Array = game.everyone()
	var owned := FORMS.seen(friends)
	var pen := PEN.new()
	pen.stamp(_back)
	for i in 2:
		if menu.on_tabs and i == menu.tab:
			pen.round_rect(menu.tab_box(i).grow(2), 6, BONE)
		pen.round_rect(menu.tab_box(i), 5, EMBER if i == menu.tab else BUTTON)
	if menu.tab == 1:
		_habitats(pen, owned)
		return
	for slot in MENU.DEX_COLUMNS * MENU.DEX_ROWS:
		var i := slot + menu.first_row * MENU.DEX_COLUMNS
		if i >= all.size():
			break
		var box := menu.box(slot)
		if i == menu.cursor:
			pen.round_rect(box.grow(2), 6, EMBER)
		pen.round_rect(box, 5, Color("35504a") if all[i] in owned else Color("1d2c29"))
	pen.round_rect(Rect2(32, 255, 348, 39), 5, Color("22332f"))
	var rows := ceili(all.size() / float(MENU.DEX_COLUMNS))
	pen.round_rect(Rect2(383, 66, 3, 183), 1.5, BUTTON) # how far down you are
	pen.round_rect(Rect2(383, 66 + 183.0 * menu.first_row / rows, 3, 183.0 * MENU.DEX_ROWS / rows), 1.5, EMBER)
	pen.flush(get_canvas_item())
	for slot in MENU.DEX_COLUMNS * MENU.DEX_ROWS:
		var i := slot + menu.first_row * MENU.DEX_COLUMNS
		if i >= all.size():
			break
		var box := menu.box(slot)
		var one := _picture_of(all[i] if all[i] in owned else 0)
		var high := PORTRAIT if all[i] in owned else 32.0
		var size: Vector2 = one[1].size * minf(high / one[1].size.x, high / one[1].size.y)
		draw_texture_rect_region(one[0], Rect2(box.position + Vector2((box.size.x - size.x) / 2, (46 - size.y) / 2), size), one[1], Color.WHITE if all[i] in owned else Color(0.72, 0.8, 0.76))
		_text("%03d" % all[i], Rect2(box.position.x, box.end.y - 15, box.size.x, 14), 13, BONE if all[i] in owned else MOSS)
	_dex_head()
	_text("%d/%d" % [DEX.how_many(friends), all.size()], Rect2(276, 28, 72, 32), 16, EMBER, BOLD, HORIZONTAL_ALIGNMENT_RIGHT)
	var dex: int = all[menu.cursor]
	var whose := DEX.whose(dex, friends)
	var words := DEX.hint(dex)
	if whose > 0:
		words = "%s lives with you. %s" % [FORMS.called(dex), _busy(whose)] if FORMS.of(whose) == dex else "Your %s was one before it evolved. %s" % [FORMS.name_of(whose), _busy(whose)]
	draw_multiline_string(FONT, Vector2(40, 269), words, HORIZONTAL_ALIGNMENT_LEFT, 334, 15, 2, BONE if dex in owned else Color("cfd3c0"))


func _dex_head() -> void:
	var menu: MENU = game.menu_box
	_text("Pokédex", Rect2(34, 28, 88, 32), 24, BONE, BOLD, HORIZONTAL_ALIGNMENT_LEFT)
	for i in 2:
		_text(menu.tabs()[i], menu.tab_box(i), 16, INK if i == menu.tab else BONE, BOLD if i == menu.tab else FONT)


## Every place where wild ones come, with who and how often (owner, 0.22.0).
func _habitats(pen: PEN, owned: Array) -> void:
	var menu: MENU = game.menu_box
	var all := DEX.HABITATS.keys()
	var told := all.map(func(id: String) -> Array: return DEX.chances(id, game.wilds, game.farm, game.camp, game.miners(), game.everyone()))
	for slot in MENU.HABITATS:
		var i := slot + menu.first_row
		var box := menu.box(slot)
		if i == menu.cursor and not menu.on_tabs:
			pen.round_rect(box.grow(1.5), 6, EMBER)
		pen.round_rect(box, 5, Color("22332f") if told[i][1] > 0 else Color("1a2724"))
		pen.save()
		pen.translate(box.position.x + 17, box.position.y + 21)
		pen.scale(0.72, 0.72)
		ART.stamp(pen, DEX.HABITATS[all[i]][1], 0, 0)
		pen.restore()
	pen.round_rect(Rect2(32, 255, 348, 39), 5, Color("22332f"))
	pen.round_rect(Rect2(383, 66, 3, 181), 1.5, BUTTON)
	pen.round_rect(Rect2(383, 66 + 181.0 * menu.first_row / all.size(), 3, 181.0 * MENU.HABITATS / all.size()), 1.5, EMBER)
	pen.flush(get_canvas_item())
	_dex_head()
	for slot in MENU.HABITATS:
		var i := slot + menu.first_row
		var box := menu.box(slot)
		_text(DEX.HABITATS[all[i]][0], Rect2(box.position.x + 36, box.position.y + 3, 92, 20), 15, BONE, BOLD, HORIZONTAL_ALIGNMENT_LEFT)
		_text(told[i][0], Rect2(box.position.x + 36, box.position.y + 21, 92, 18), 14, EMBER if told[i][1] > 0 else MOSS, BOLD, HORIZONTAL_ALIGNMENT_LEFT)
		var who := DEX.who_comes(all[i])
		for k in who.size():
			var one := _picture_of(who[k] if who[k] in owned else 0)
			var high := 34.0 if who[k] in owned else 26.0
			var size: Vector2 = one[1].size * minf(high / one[1].size.x, high / one[1].size.y)
			draw_texture_rect_region(one[0], Rect2(Vector2(box.position.x + 147 + k * 35, box.get_center().y) - size / 2, size), one[1], Color.WHITE if who[k] in owned else Color(0.72, 0.8, 0.76))
	draw_multiline_string(FONT, Vector2(40, 269), told[menu.cursor][2], HORIZONTAL_ALIGNMENT_LEFT, 334, 14, 2, BONE)


## Where one of yours is now.
func _busy(dex: int) -> String:
	if dex == game.FRIEND.EEVEE and dex in game.party():
		return "It walks about in the hollow."
	if dex == game.town.cook:
		return "It cooks at the cooking station."
	if dex in game.nursery.helpers():
		return "It looks after the nursery." if dex == NURSERY.HAPPINY else "It keeps the eggs warm."
	if dex == HONEY.COMBEE and "honey" in game.town.built:
		return "It makes honey at The Honey Pot."
	if dex in game.nursery.resting:
		return "It sleeps in the nursery."
	if dex in game.mine.numbers():
		return "It works at the rock face."
	if dex in game.loom.numbers():
		return "It spins string at Bug's Loom."
	if dex in game.birds.hands:
		return "It lives in the birdhouse."
	return "It is in your party." if dex in game.party() else "It works on the farm."


func _overlay() -> void:
	var menu: MENU = game.menu_box
	if menu.open == "dex":
		_dex()
		return
	if menu.open == "book":
		_reading()
		return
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
	if menu.open == "keys":
		_attacks(pen, false)
	elif party and not on_board:
		_chips(pen, false)
	if not on_board and entries.size() > MENU.COLUMNS * MENU.ROWS: # how far down you are; a finger on it goes on
		var lines := ceili(entries.size() / float(MENU.COLUMNS))
		pen.round_rect(Rect2(383, 97, 4, 146), 2, BUTTON)
		pen.round_rect(Rect2(383, 97 + 146.0 * menu.first_row / lines, 4, 146.0 * MENU.ROWS / lines), 2, EMBER)
	for slot in MENU.COLUMNS * MENU.ROWS:
		var i := slot + first
		if i >= entries.size() or on_board or menu.open == "keys":
			break
		var box := MENU.cell_box(slot)
		var chosen: bool = i == menu.cursor and not menu.on_tabs and menu.chip < 0
		if chosen:
			pen.round_rect(box.grow(2), 8, EMBER)
		if menu.open == "station" and menu.tab == 0 and entries[i] is String and entries[i] == "make_" + game.town.recipe: # what will be made
			pen.round_rect(box.grow(1), 7, Color("7fdc6a"))
		pen.round_rect(box, 6, Color("30463f") if chosen else Color("22332f"))
		if not party and entries[i].begins_with("into:"):
			continue
		if menu.open == "caves":
			var key: String = entries[i].trim_prefix("cave_")
			ART.stamp(pen, entries[i], box.get_center().x, box.position.y + 27)
			if not CAVES.is_open(key, game.town.cleared):
				pen.round_rect(box, 6, Color(0.05, 0.09, 0.08, 0.72))
				ART.padlock(pen, box.get_center().x, box.position.y + 30)
			elif key in game.town.cleared:
				ART.stamp(pen, "done", box.end.x - 12, box.position.y + 12)
			continue
		if not party:
			ART.stamp(pen, entries[i], box.get_center().x, box.position.y + 27)
			continue
		var does := _does(entries[i], i)
		if does != "":
			pen.round_rect(Rect2(box.position.x + 2, box.end.y - 18, box.size.x - 4, 16), 4, DOES[does])
		for k: int in game.board.hearts.get(entries[i], 0):
			ART.heart(pen, box.position.x + 9, box.position.y + 49 - k * 7, 3.3, Color("e0524a"))
		if _shows_health(menu):
			var feels: float = game.growth.of(entries[i]).hp
			if feels < 1:
				pen.round_rect(Rect2(box.end.x - 9, box.position.y + 18, 5, 32), 2.5, Color("0a1110"))
				pen.round_rect(Rect2(box.end.x - 8, box.position.y + 19 + 30 * (1 - feels), 3, maxf(30 * feels, 2)), 1.5, Color("7fdc6a") if feels > 0.5 else Color("ffc14a") if feels > 0.25 else Color("e0524a"))
	if menu.open == "skills":
		_skills(pen, false)
	var on_desk: bool = menu.open == "nursery" and menu.tab == 0 and menu.cursor < game.nursery.eggs.size()
	var usable: bool = not on_desk and not entries.is_empty() and not (on_board and game.board.notes[menu.cursor].done)
	if usable:
		pen.round_rect(MENU.USE, 6, EMBER)
	var with_coins: bool = menu.open in ["market", "spinda", "team"] or menu.open in ["honey", "dojo"] and menu.tab == 1 or menu.open == "bag" and menu.plot < 0 and menu.bowl < 0 and game.market.coins > 0
	if with_coins:
		ART.stamp(pen, "coin", 334, 44)
	elif menu.open in ["shrine", "honey"]:
		pen.save()
		pen.translate(334, 44)
		pen.scale(0.8, 0.8)
		ART.stamp(pen, "memory_stone" if menu.open == "shrine" else "honey", 0, 0)
		pen.restore()
	pen.flush(get_canvas_item())
	if with_coins:
		_text(str(game.market.coins), Rect2(240, 28, 80, 32), 18, Color("ffdf8f"), BOLD, HORIZONTAL_ALIGNMENT_RIGHT)
	elif menu.open == "shrine":
		_text(str(game.camp.count(FORMS.STONE)), Rect2(240, 28, 80, 32), 18, Color("bfe6ff"), BOLD, HORIZONTAL_ALIGNMENT_RIGHT)
	elif menu.open == "honey":
		_text(str(game.camp.count("honey")), Rect2(240, 28, 80, 32), 18, Color("ffdf8f"), BOLD, HORIZONTAL_ALIGNMENT_RIGHT)
	_text({"party": "Pokémon", "keys": "%s's attacks" % FORMS.name_of(menu.who), "craft": "Crafting table" if game.home.stage > 0 else "Crafting", "bag": "Bag", "build": "Build", "house": "Farmhouse", "crate": "Crate", "skills": "Skills", "mine": "Mining", "chest": "Chest", "board": "Notice board", "pot": "Cooking pot", "station": "Cooking station", "team": CAVES.find(game.town.cave).name, "caves": "Which dungeon?", "honey": "The Honey Pot", "dojo": "Dojo", "lab": "Lab", "market": "Meowth's Market", "nursery": "Nursery", "loom": "Bug's Loom", "spinda": "Spinda's Moves", "shrine": "Evolution Shrine", "birdhouse": "Birdhouse"}[menu.open] if menu.plot < 0 and menu.bowl < 0 else "Plant" if menu.plot >= 0 else "Fill the bowl", Rect2(34, 28, 200, 32), 24, BONE, BOLD, HORIZONTAL_ALIGNMENT_LEFT)
	for i in tabs.size():
		_text(tabs[i], menu.tab_box(i), 16, INK if i == menu.tab else BONE, BOLD if i == menu.tab else FONT)
	if menu.open == "skills":
		_skills(pen, true)
		return
	if on_board:
		_notes(pen, true)
	elif menu.open == "keys":
		_attacks(pen, true)
	elif party:
		_chips(pen, true)
	for slot in MENU.COLUMNS * MENU.ROWS:
		var i := slot + first
		if i >= entries.size() or on_board or menu.open == "keys":
			break
		var box := MENU.cell_box(slot)
		if party:
			_tile(box, entries[i], _does(entries[i], i) != "")
			continue
		var id: String = entries[i]
		var px := 14
		while px > 10 and FONT.get_string_size(_name(id), HORIZONTAL_ALIGNMENT_LEFT, -1, px).x > box.size.x - 2:
			px -= 1
		_text(_name(id), Rect2(box.position.x, box.position.y + 50, box.size.x, 18), px, BONE)
		if id == "keys":
			pass
		elif menu.open == "lab" and i < GROWTH.POTENTIAL.size(): # how good it is, and below how many you have
			_text(GROWTH.percent(game.growth.of(menu.who).pot[i]), Rect2(box.position.x + 6, box.position.y + 3, box.size.x - 12, 16), 14, Color("7ff0c8"), BOLD, HORIZONTAL_ALIGNMENT_LEFT)
			_text("x%d" % game.camp.count(id), Rect2(box.position.x, box.position.y + 3, box.size.x - 6, 16), 14, BONE, BOLD, HORIZONTAL_ALIGNMENT_RIGHT)
		elif menu.open == "market":
			_text("%d/%d" % [game.market.has(menu.who, id), MARKET.most(id)], Rect2(box.position.x, box.position.y + 3, box.size.x - 6, 16), 14, BONE, BOLD, HORIZONTAL_ALIGNMENT_RIGHT)
		elif menu.open == "nursery" and i < game.nursery.eggs.size():
			_text("%d h" % game.nursery.hours(game.nursery.eggs[i]), Rect2(box.position.x, box.position.y + 3, box.size.x - 6, 16), 14, EMBER, BOLD, HORIZONTAL_ALIGNMENT_RIGHT)
		elif CAMP.ITEMS.has(id):
			var amount: int = game.town.pantry.get(id, 0) if menu.open == "station" and menu.tab == 1 else game.farm.crate.get(id, 0) if menu.open == "crate" and menu.tab == 0 else game.home.chest.get(id, 0) if menu.open == "chest" and menu.tab == 0 else game.camp.count(id)
			_text("x%d" % amount, Rect2(box.position.x, box.position.y + 3, box.size.x - 6, 16), 14, BONE, BOLD, HORIZONTAL_ALIGNMENT_RIGHT)
		elif menu.open == "station" and id == "make_" + game.town.recipe:
			_text("x%d" % (game.town.left if game.town.cooking() else game.town.amount), Rect2(box.position.x, box.position.y + 3, box.size.x - 6, 16), 14, Color("7fdc6a"), BOLD, HORIZONTAL_ALIGNMENT_RIGHT)
	var words := menu.note
	if words == "":
		words = _about(entries)
	draw_multiline_string(FONT, Vector2(34, 266), words, HORIZONTAL_ALIGNMENT_LEFT, 252 if usable else 344, 15, 2, Color("cfd3c0"))
	if usable:
		_text(_button(entries[menu.cursor]), MENU.USE, 18, INK, BOLD)


const DOES := {"at work": Color("ff8f45"), "asleep": Color("9fc6e8")}


## What a Pokémon in the open menu is doing: "at work", "asleep" or "". Its name stands on that colour.
func _does(dex: int, place: int) -> String:
	if place < game.at_work():
		return "at work"
	if dex in game.nursery.resting:
		return "asleep"
	return ""


## The words on the tile of one Pokémon: number and types at the top, name and level at the bottom (owner, 0.19.0).
func _tile(box: Rect2, dex: int, busy: bool) -> void:
	_text("%03d" % FORMS.of(dex), Rect2(box.position.x + 5, box.position.y + 3, 30, 14), 13, MOSS, BOLD, HORIZONTAL_ALIGNMENT_LEFT)
	var types: Array = DUNGEON.FACTS.POKEMON[FORMS.of(dex)].types
	for k in types.size():
		draw_texture_rect(_type(types[k]), Rect2(box.end.x - 3 - TYPE - (types.size() - 1 - k) * (TYPE + 1), box.position.y + 3, TYPE, TYPE), false)
	var name: String = FORMS.name_of(dex)
	var level := str(game.growth.of(dex).level)
	var room := box.size.x - 13 - BOLD.get_string_size(level, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x
	var px := 14 if FONT.get_string_size(name, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x <= room else 13
	_text(name, Rect2(box.position.x + 5, box.end.y - 19, room, 18), px, INK if busy else BONE, FONT, HORIZONTAL_ALIGNMENT_LEFT)
	_text(level, Rect2(box.position.x + 5, box.end.y - 19, box.size.x - 10, 18), 13, INK if busy else Color("ffdf8f"), BOLD, HORIZONTAL_ALIGNMENT_RIGHT)


## The filters for generation and type, and how it is sorted.
func _chips(pen: PEN, letters: bool) -> void:
	var menu: MENU = game.menu_box
	var wide := menu.tabs().is_empty()
	for i in MENU.CHIPS.size():
		var box := menu.chip_box(i)
		var on: bool = [menu.gen > 0, menu.type != "", menu.sort != ""][i]
		if not letters:
			if i == menu.chip:
				pen.round_rect(box.grow(2), 7, BONE)
			pen.round_rect(box, 6, Color("8a5430") if on else BUTTON)
			continue
		if i == 1 and on:
			var name := menu.type.capitalize()
			var long := BOLD.get_string_size(name, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x if wide else -4.0
			var x := box.get_center().x - (long + TYPE + 4) / 2
			draw_texture_rect(_type(menu.type), Rect2(x, box.get_center().y - TYPE / 2, TYPE, TYPE), false)
			if wide:
				_text(name, Rect2(x + TYPE + 4, box.position.y, long + 4, box.size.y), 14, BONE, BOLD, HORIZONTAL_ALIGNMENT_LEFT)
			continue
		var words: String
		if wide:
			words = ["Generation %d" % menu.gen if on else "All generations", "All types", {"": "Sort: arrival", "level": "Sort: level", "dex": "Sort: number", "hearts": "Sort: hearts"}[menu.sort]][i]
		else:
			words = ["Gen %d" % menu.gen if on else "Gen", "Type", {"": "Sort", "level": "Level", "dex": "No.", "hearts": "Hearts"}[menu.sort]][i]
		_text(words, box, 14, BONE, BOLD if on else FONT)


## Which attack is on which button in a dungeon.
func _attacks(pen: PEN, letters: bool) -> void:
	var menu: MENU = game.menu_box
	var fresh := menu.tab == 1
	var has: Array = MOVES.fresh(game.growth.of(menu.who)) if fresh else MOVES.keyed(menu.who, game.growth.of(menu.who))
	var first := menu.first_row * 2
	for i in range(first, mini(has.size(), first + 4)):
		var box := menu.box(i - first)
		var at := box.position + Vector2(22, 24)
		if not letters:
			if i == menu.cursor:
				pen.round_rect(box.grow(2), 8, EMBER)
			if menu.learns == str(i):
				pen.round_rect(box.grow(1), 7, Color("7fdc6a"))
			pen.round_rect(box, 6, Color("30463f") if i == menu.cursor else Color("22332f"))
			pen.ellipse(at.x, at.y, 14, 14, Color("0d1a18"))
			pen.ellipse(at.x, at.y, 12, 12, Color("ffdf8f") if fresh else [Color("7fdc6a"), Color("e0524a"), Color("6fc4ee"), Color("ffdf8f")][i])
			continue
		_text("!" if fresh else KEYS.label(KEYS.ATTACKS[i]), Rect2(at - Vector2(14, 14), Vector2(28, 28)), 19, INK, BOLD)
		if has[i] == "":
			_text("No attack", Rect2(box.position.x + 44, box.position.y + 12, 120, 24), 16, MOSS, FONT, HORIZONTAL_ALIGNMENT_LEFT)
			continue
		var m: Array = DUNGEON.FACTS.MOVES[has[i]]
		_text(m[0], Rect2(box.position.x + 44, box.position.y + 12, 124, 24), 17, BONE, BOLD, HORIZONTAL_ALIGNMENT_LEFT)
		draw_texture_rect(_type(m[1]), Rect2(box.position.x + 14, box.position.y + 47, TYPE, TYPE), false)
		_text("Power %d, %s s, %s" % [m[2], DUNGEON.short(DUNGEON.rest_of(has[i])), "flies" if m[4] else "round"], Rect2(box.position.x + 40, box.position.y + 44, 130, 20), 14, Color("cfd3c0"), FONT, HORIZONTAL_ALIGNMENT_LEFT)


## Where you choose by level and health.
static func _shows_health(menu: MENU) -> bool:
	return menu.open in ["party", "team"] or menu.choosing_who() or menu.open == "nursery" and menu.tab in [1, 3]


func _name(id: String) -> String:
	if id.begins_with("into:"):
		return FORMS.called(int(id.trim_prefix("into:")))
	if id == "keys":
		return "Buttons"
	if id == "bigger_hive":
		return "Bigger hive"
	if id == "bigger_dojo":
		return "Better dojo"
	if id.begins_with("cave_"):
		return CAVES.find(id.trim_prefix("cave_")).name
	if id.begins_with("move:"):
		return MOVES.name_of(id.trim_prefix("move:"))
	if MARKET.UPGRADES.has(id):
		return MARKET.UPGRADES[id].name
	if id == "home":
		return HOME.STAGES[game.home.stage].name if not game.home.finished() else "Your house"
	if id.begins_with("make_"):
		return CAMP.ITEMS[id.trim_prefix("make_")].name
	if TOWN.BUILDINGS.has(id) or TOWN.WORKS.has(id):
		return TOWN.about(id).name
	if PROJECTS.has(id):
		return PROJECTS[id][0]
	return {"birdhouse": "Birdhouse", "house": "Farmhouse"}.get(id, CAMP.ITEMS.get(id, {}).get("name", id))


## Work that is not a building: [its name, what the button says].
const PROJECTS := {

	"bed": ["Crop field", "Place"], "hole": ["Berry plot", "Place"], "remove": ["Remove things", "Start"],
	"order_less": ["One less", "Less"], "order_more": ["One more", "More"], "order_start": ["Start", "Start"], "order_stop": ["Stop", "Stop"],
	"move": ["Move things", "Start"], "restyle": ["Change design", "Start"],
	"design_road": ["Design roads", "Draw"], "build_road": ["Build road", "Build"], "cancel_road": ["Cancel roadplan", "Cancel"],
	"lay_wood": ["Wooden road", "Upgrade"], "lay_stone": ["Stone road", "Upgrade"], "remove_road": ["Remove road", "Remove"],
	"design_ditch": ["Design channel", "Draw"], "build_ditch": ["Dig channel", "Dig"], "cancel_ditch": ["Cancel channel", "Cancel"], "fill_ditch": ["Fill in", "Fill in"],
	"design_fence": ["Design fence", "Draw"], "build_fence": ["Build fence", "Build"], "cancel_fence": ["Cancel fence", "Cancel"],
}


func _button(entry: Variant) -> String:
	var menu: MENU = game.menu_box
	if menu.open == "board":
		return "Done" if game.board.notes[menu.cursor].what == "torch" else "Give"
	if menu.open == "pot":
		return "Cook"
	if menu.open == "team":
		return "Go in"
	if menu.open == "caves":
		return "Choose"
	if menu.open in ["honey", "dojo"] and menu.tab == 1:
		return "Buy"
	if menu.open == "honey":
		return "Treat"
	if menu.choosing_who():
		return "Choose"
	if menu.open == "party":
		return "Attacks"
	if menu.open == "keys":
		return "Add" if menu.tab == 1 else "Choose" if menu.learns == "" else "Put here"
	if menu.open == "lab":
		return "Give"
	if menu.open == "market":
		return "Buy" if entry is not String or entry != "keys" else "Open"
	if menu.open == "shrine":
		return "Evolve"
	if menu.open == "spinda":
		return "Learn" if menu.learns == "" else "Forget"
	if menu.open == "nursery" and menu.tab == 3:
		return "Give"
	if menu.open == "nursery" and menu.tab < 2:
		return "To bed" if menu.tab == 1 else "Put down"
	if entry is int:
		return "Recall" if menu.cursor < game.at_work() else "Send"
	if entry.begins_with("make_"):
		return "Choose" if menu.open == "station" else "Craft"
	if PROJECTS.has(entry):
		return PROJECTS[entry][1]
	match menu.open:
		"build":
			return "Build" if entry == "home" and game.home.stage > 0 or TOWN.WORKS.has(entry) else "Place"
		"crate", "chest":
			return "Take" if menu.tab == 0 else "Store"
		"station":
			return "Take" if menu.tab == 1 else "Store"
	if menu.plot >= 0:
		return "Plant"
	return "Add" if menu.bowl >= 0 else "Open" if entry.ends_with("_chest") else "Read" if entry == "book" else "Place" if entry in ["bowl", "flower", "torch", "net"] else "Use"


func _project(id: String) -> String:
	var farm: FARM = game.farm
	var camp: CAMP = game.camp
	var here := farm.road_at(game.hollow.at)
	match id:
		"home":
			return "%s. You have %d.%s" % [HOME.price(game.home.stage), camp.count(HOME.STAGES[game.home.stage].cost.keys()[0]), " Sleep there to skip time. A table and a chest come with it." if game.home.stage == 0 else " It takes the place of the old one, and you choose a design."]
		"bed":
			return "For wheat. It costs nothing. You have %d of %d.%s" % [farm.how_many_plots(id), farm.most(id), "" if farm.house else " More with a farmhouse."]
		"remove":
			return "Take away fields, plots, flower beds, fences, channels and roads that you made."
		"hole":
			return "For a berry tree. It costs nothing. You have %d of %d.%s" % [farm.how_many_plots(id), farm.most(id), "" if farm.house else " More with a farmhouse."]
		"design_fence":
			return "Nobody walks through it. It takes %d sticks a metre." % FARM.FENCE_COST.stick
		"build_fence":
			var needs := farm.fence_needs(camp)
			return needs if needs != "" else "%d metres: %d sticks. You have %d." % [farm.metres("fence"), FARM.fence_cost(farm.plan_length("fence")).stick, camp.count("stick")]
		"cancel_fence":
			return "Throw the plan for the fence away."
		"move":
			return "Pick up anything you built and put it somewhere else, for free."
		"restyle":
			return "Give a building or a flower bed another design, for half of what it took."
		"design_road":
			return "Draw your own roads. They snap together, and %s shows how they will look." % KEYS.label("next_tab")
		"build_road":
			var needs := farm.road_needs(game.party())
			return needs if needs != "" else "The way is free. A fire Pokémon burns the path."
		"cancel_road":
			return "Throw the whole plan away."
		"lay_wood", "lay_stone":
			var kind := id.trim_prefix("lay_")
			var pace := "Walk %s times as fast on it." % KINDLE.PACE[kind]
			if here == "":
				return "%s Stand on a %s road first." % [pace, "dirt" if kind == "wood" else "wooden"]
			var cost := farm.cost_of(here, kind)
			var what: String = cost.keys()[0]
			return "This road: %d %s. You have %d. %s" % [cost[what], CAMP.ITEMS[what].name.to_lower(), camp.count(what), pace]
		"remove_road":
			return "The road you stand on goes. You get its wood or stones back."
		"design_ditch":
			return "Water for the fields beside it. Start at the river. 10 sticks and 5 logs a metre."
		"build_ditch":
			var cost := farm.ditch_cost()
			return "%d metres: %d sticks and %d logs. You have %d and %d." % [farm.metres(), cost.stick, cost.log, camp.count("stick"), camp.count("log")]
		"cancel_ditch":
			return "Throw the plan for the channel away."
		"fill_ditch":
			return "The channel beside you goes. You get its sticks and logs back."
	if TOWN.BUILDINGS.has(id) or TOWN.WORKS.has(id):
		return "%s. %s" % [TOWN.price(id), TOWN.about(id).text]
	if id == "birdhouse":
		return "8 planks and 4 sticks. Two birds live there and bring you sticks and seeds."
	return "%d planks, and a Treecko or Chimchar to help. You have %d." % [FARM.HOUSE_COST.plank, game.camp.count("plank")]


## What the cooking station says.
func _order(entries: Array) -> String:
	var menu: MENU = game.menu_box
	var town: TOWN = game.town
	match menu.tab:
		1:
			return "The chest is empty. Fill it from the tab Bag." if entries.is_empty() else "%s: take all of it out." % CAMP.ITEMS[entries[menu.cursor]].name
		2:
			return "You have no berries, wheat or meals with you." if entries.is_empty() else "%s: put all of it in the chest." % CAMP.ITEMS[entries[menu.cursor]].name
		3:
			return "Fire Pokémon cook. You have none in your party." if entries.is_empty() else "One fire Pokémon cooks here, %d seconds a meal." % TOWN.COOK_TIME
	var name: String = CAMP.ITEMS[town.recipe].name
	if town.cooking():
		return "%s cooks %s: %d still to come." % [FORMS.name_of(town.cook), name, town.left]
	var id: String = entries[menu.cursor]
	if id.begins_with("make_"):
		return "%s The chest has enough for %d." % [CAMP.MEALS[id.trim_prefix("make_")].text, town.enough_for(id.trim_prefix("make_"))]
	return "%d %s. The chest has enough for %d.%s" % [town.amount, name, town.enough_for(town.recipe), "" if town.cook > 0 else " Nobody cooks here yet."]


## What the nursery says.
func _nest(entries: Array) -> String:
	var nursery: NURSERY = game.nursery
	match game.menu_box.tab:
		1:
			return "No Pokémon in your party." if entries.is_empty() else "%s\nBelow half it goes to bed by itself." % game.growth.words(entries[game.menu_box.cursor])
		2:
			return ("%s hatches eggs. A fire Pokémon helps: %d hours instead of %d, %d once it evolved and %d after its last step." % ([FORMS.name_of(NURSERY.HAPPINY), NURSERY.WARM[1], NURSERY.WARM[0], NURSERY.WARM[2], NURSERY.WARM[3]])) + (" You have neither in your party." if entries.is_empty() else "")
		3:
			var candies: int = game.camp.count("rare_candy")
			return "No Pokémon in your party." if entries.is_empty() else "%s\n%s" % [game.growth.words(entries[game.menu_box.cursor]), "You have no Rare Candy. The dungeons hold some." if candies == 0 else "A Rare Candy gives it a level. You have %d." % candies]
	if entries.is_empty():
		return "No eggs yet. They lie deep in the woods, by the river and in the dungeons."
	if game.menu_box.cursor >= nursery.eggs.size():
		return CAMP.ITEMS[entries[game.menu_box.cursor]].text
	if nursery.carer == 0:
		return "Nobody looks after this egg. Send %s, in the tab Helpers." % FORMS.name_of(NURSERY.HAPPINY)
	return "It hatches in %d hours.%s" % [nursery.hours(nursery.eggs[game.menu_box.cursor]), "" if nursery.warmer > 0 else " A fire Pokémon would make that shorter."]


func _about(entries: Array) -> String:
	var menu: MENU = game.menu_box
	if menu.picks() and entries.is_empty() and (menu.gen > 0 or menu.type != ""):
		return "Nobody like that here. Change the filters at the top."
	match menu.open:
		"keys":
			if menu.learns.begins_with("new:"):
				return "Which button is for %s? The attack there is forgotten. Spinda can bring it back." % MOVES.name_of(menu.learns.trim_prefix("new:"))
			if menu.tab == 1:
				return "Nothing new. What it learns by growing waits here until you add it." if entries.is_empty() else "%s\nIt isn't in use until you add it." % MOVES.words(entries[menu.cursor].trim_prefix("move:"))
			var waits: int = MOVES.fresh(game.growth.of(menu.who)).size()
			return ("Choose an attack, then the button it should go to.%s" % ["" if waits == 0 else " %d new in the next tab." % waits]) if menu.learns == "" else "Now choose the button it changes places with."
		"dojo":
			var dojo: DOJO = game.dojo
			var at_most := "%d can train, for 0 to %d exp a minute." % [dojo.now().room, dojo.now().exp]
			if menu.tab == 1:
				return at_most + ("\nIt can't get any better." if dojo.finished() else "\n%d at once and %d exp for %d coins." % [DOJO.LEVELS[dojo.level].room, DOJO.LEVELS[dojo.level].exp, DOJO.LEVELS[dojo.level].price])
			return at_most + ("\nYou have nobody to send." if entries.is_empty() else "\n%s: %s" % [FORMS.name_of(entries[menu.cursor]), game.growth.words(entries[menu.cursor])])
		"lab":
			if entries.is_empty():
				return "Nobody lives with you yet."
			var subject: int = entries[menu.cursor] if menu.who == 0 else menu.who
			var pot: Array = game.growth.of(subject).pot
			if menu.who == 0:
				return "%s's potential: HP %s, attack %s, defense %s." % ([FORMS.name_of(subject)] + pot.map(func(p: int) -> String: return GROWTH.percent(p)))
			return "%s gives %s 5%% more %s potential. It is %s: %d%% of the usual." % [CAMP.ITEMS[entries[menu.cursor]].name, FORMS.name_of(subject), GROWTH.POTENTIAL[menu.cursor] if menu.cursor == 0 else GROWTH.POTENTIAL[menu.cursor].to_lower(), GROWTH.percent(pot[menu.cursor]), roundi(GROWTH.times(pot[menu.cursor]) * 100)]
		"station":
			return _order(entries)
		"caves":
			var cave: Dictionary = CAVES.ALL[menu.cursor]
			if not CAVES.is_open(cave.key, game.town.cleared):
				return game._locked(cave.key)
			return "%s, level %d to %d.\n%d waves, a boss in every %dth.%s" % [cave.who, cave.levels[0], cave.levels[1], cave.waves, CAVES.EACH_BOSS, " You beat it!" if cave.key in game.town.cleared else ""]
		"honey":
			if menu.tab == 1:
				return "The hive has room for %d honey. For %d PokéCoins there is room for %d more." % [game.honey.room(), HONEY.UPGRADE, HONEY.ROOM]
			if entries.is_empty():
				return "Nobody lives with you yet."
			var loves: int = game.board.hearts.get(entries[menu.cursor], 0)
			return "%s: %d of %d hearts.%s\nThe hive has %d of %d honey." % [FORMS.name_of(entries[menu.cursor]), loves, BOARD.HEARTS, "" if loves >= BOARD.HEARTS else " Treats stop at %d." % HONEY.MOST_HEARTS if loves >= HONEY.MOST_HEARTS else " One more: %d honey." % HONEY.price(loves), game.honey.honey, game.honey.room()]
		"team":
			if entries.is_empty():
				return "One Pokémon goes in while you wait outside. You have none in your party yet."
			var dex: int = entries[menu.cursor]
			return "%s\n%s" % [game.growth.words(dex), DUNGEON.about(dex, game.growth.of(dex))]
		"market":
			if entries.is_empty():
				return "%s's upgrades are for one Pokémon at a time. You have none in your party." % FORMS.name_of(TOWN.MEOWTH)
			if menu.who == 0:
				var many: int = game.market.total(entries[menu.cursor])
				return "Who is it for?\n%s has %s." % [FORMS.name_of(entries[menu.cursor]), "no upgrades yet" if many == 0 else "%d upgrade%s" % [many, "" if many == 1 else "s"]]
			var id: String = entries[menu.cursor]
			if id == "keys":
				return "Choose which attack of %s is on which button." % FORMS.name_of(menu.who)
			var has: int = game.market.has(menu.who, id)
			var now_is: String = "%s now: %s" % [FORMS.name_of(menu.who), MARKET.words(id, has)] if has > 0 else "For %s, in a dungeon." % FORMS.name_of(menu.who)
			return "%s\n%s" % [now_is, "That is the most there is." if has >= MARKET.most(id) else "Next: %s It costs %d." % [MARKET.words(id, has + 1), game.market.price(menu.who, id)]]
		"spinda":
			if entries.is_empty():
				return "Spinda helps a Pokémon remember an attack. You have none in your party."
			if menu.who == 0:
				var g: Dictionary = game.growth.of(entries[menu.cursor])
				return "It knows %s." % ", ".join(MOVES.known(entries[menu.cursor], g).map(MOVES.name_of))
			var move: String = entries[menu.cursor].trim_prefix("move:")
			if menu.learns != "":
				return "%s\nForget this for %s?" % [MOVES.words(move), MOVES.name_of(menu.learns)]
			var costs: int = MOVES.price(menu.who, game.growth.of(menu.who), move)
			return "%s\n%s" % [MOVES.words(move), "It costs nothing: it learned this by growing." if costs == 0 else "It costs %d PokéCoins." % costs]
		"shrine":
			if entries.is_empty():
				return "Nobody who lives with you can evolve any further."
			var who: int = entries[menu.cursor] if menu.who == 0 else menu.who
			var into := FORMS.next(who)
			var loved: int = game.board.hearts.get(who, 0)
			var has := ("1 heart" if loved == 1 else "%d hearts" % loved) if FORMS.by_hearts(who) else "level %d" % game.growth.of(who).level
			var what: String = "%s can become one of %d" % [FORMS.name_of(who), into.size()] if menu.who == 0 and into.size() > 1 else FORMS.called(into[0] if menu.who == 0 else int(entries[menu.cursor].trim_prefix("into:")))
			return "%s: %s.\n%s has %s." % [what, FORMS.asks(who, into[0] if menu.who == 0 else int(entries[menu.cursor].trim_prefix("into:"))), FORMS.name_of(who), has]
		"loom":
			if entries.is_empty():
				return "Bug Pokémon spin string here. You have none in your party."
			return "%d of %d spin. Each drops %d to %d string every %d minutes. %d in the basket." % [game.loom.hands.size(), LOOM.ROOM, LOOM.LEAST, LOOM.MOST, LOOM.TIME / 60, game.loom.string]
		"birdhouse":
			if entries.is_empty():
				return "Birds look for sticks and seeds from here. You have none in your party."
			return "%d of %d birds live here. They bring you sticks and seeds from the forest." % [game.birds.hands.size(), game.BIRDS.ROOM]
		"nursery":
			return _nest(entries)
		"build":
			return _project(entries[menu.cursor])
		"house":
			return "Grass Pokémon harvest, water Pokémon water. You have none in your party." if entries.is_empty() else "%d of %d at work. Grass Pokémon harvest, water Pokémon water." % [game.farm.hands.size(), FARM.WORKERS]
		"crate":
			if entries.is_empty():
				return "The crate is empty." if menu.tab == 0 else "No berries in your bag."
		"board":
			if entries.is_empty():
				return "Nobody lives with you yet. Once a Pokémon does, it writes here every morning."
			var n: Dictionary = game.board.notes[menu.cursor]
			if n.done:
				return "%s is happy. New notes come every morning at 07:00." % FORMS.name_of(n.dex)
			return "%s%s\n%s. For you: %s, and a heart." % [BOARD.words(n), "" if n.what == "torch" else " You have %d." % game.camp.count(n.what), BOARD.HARD[n.hard - 1], BOARD.pay_words(n)]
		"mine":
			if entries.is_empty():
				return "Only Pansage, Pansear and Panpour can mine. None of them is with you."
			return "%d at work. Mined %d times so far. There %s %d stone%s in the minecart." % [game.mine.hands.size(), game.mine.strikes, "is" if game.mine.stones == 1 else "are", game.mine.stones, "" if game.mine.stones == 1 else "s"]
		"chest":
			if entries.is_empty():
				return "The chest is empty." if menu.tab == 0 else "Your bag is empty."
	if menu.plot >= 0 and entries.is_empty():
		return "No seeds."
	if menu.bowl >= 0 and entries.is_empty():
		return "You have nothing for the bowl."
	if menu.open == "party":
		if entries.is_empty():
			return "No Pokémon yet."
		var hearts: int = game.board.hearts.get(entries[menu.cursor], 0)
		return "%s: %s\n%s" % [FORMS.name_of(entries[menu.cursor]), game.growth.words(entries[menu.cursor]), "No hearts yet. The notice board helps." if hearts == 0 else "%d of %d hearts: %d%% faster at work." % [hearts, BOARD.HEARTS, roundi(hearts * BOARD.FASTER * 100)]]
	if entries.is_empty():
		return ["No food yet. Berries grow on the bushes east of the fire.", "No seeds yet. Pick berries, or search deep in the woods.", "Nothing yet. Search by the trees and the river.", "Things to keep: the book, eggs, chests, nets.", "Nothing yet. Vitamins, Rare Candies, Memory Stones and DNA come from the dungeons."][menu.tab]
	var id: String = entries[menu.cursor]
	if id.begins_with("make_"):
		var recipe := CAMP.recipe_for(id.trim_prefix("make_"))
		return "%s You have %s." % [recipe.text, " and ".join(recipe.cost.keys().map(func(part: String) -> String: return str(game.camp.count(part))))]
	return CAMP.ITEMS[id].text
