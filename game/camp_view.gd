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
const PARTY := Rect2(16, 314, 122, 38)
const BAG := Rect2(145, 314, 122, 38)
const BUILD := Rect2(274, 314, 122, 38)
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
	var farm_is := [[game.farm.get_instance_id(), game.farm.roads.size(), game.farm.made, game.farm.house],
		[game.farm.get_instance_id(), game.farm.felled.size()], [game.farm.get_instance_id(), game.farm.torches.hash()]]
	if farm_is != _farm_was:
		for i in 3:
			if _farm_was.is_empty() or farm_is[i] != _farm_was[i]:
				[_map, _woods, _lights][i].queue_redraw()
		_farm_was = farm_is
		_wait = 0.0
	var menu: MENU = game.menu_box
	var party: Array = game.menu_entries() if menu.open == "party" or (menu.open == "house" and menu.tab == 0) else []
	for i in _faces.size():
		var which: int = i + game.menu_box.first_row * MENU.COLUMNS
		_faces[i].visible = which < party.size()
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
	if game.menu_box.open != "":
		game.tap_menu(at)
	elif PARTY.has_point(at):
		game.open_party()
	elif BAG.has_point(at):
		game.open_bag()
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
	for button: Rect2 in [PARTY, BAG, BUILD]:
		_pen.round_rect(button, 5, BUTTON)
	var keys := [[PARTY, "Start"], [BAG, "Y"], [BUILD, "B"]]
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
	_text("Party", _beside_key(PARTY, "Start"), 19, BONE, BOLD)
	_text("Bag", _beside_key(BAG, "Y"), 19, BONE, BOLD)
	_text("Build", _beside_key(BUILD, "B"), 19, BONE, BOLD)
	for one: Array in keys:
		_text(one[1], _key_box(one[0], one[1]), 14, BONE, BOLD)
	_status()
	if game.menu_box.open != "":
		_overlay()


## The little sign on a button that says which key does the same.
func _key_box(button: Rect2, key: String) -> Rect2:
	var size := Vector2(20 if key.length() == 1 else 42, 20)
	return Rect2(button.position + Vector2(8, (button.size.y - size.y) / 2), size)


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
	for id: String in CAMP.ITEMS.keys() + CAMP.RECIPES.keys().map(func(r: String) -> String: return "make_" + r) + ["farm", "lane", "area", "house", "ditch", "torch_main", "birdhouse"]:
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
	c.line(road, 10, Color("2f3a29"))
	c.ellipse(KINDLE.CENTRE.x * s, KINDLE.CENTRE.y * s, 29, 20, Color("2f3a29"))
	c.line(road, 7, Color("6d5840"))
	c.ellipse(KINDLE.CENTRE.x * s, KINDLE.CENTRE.y * s, 27, 18, Color("6d5840"))
	var river := []
	for i in 30:
		var y := i * KINDLE.SIZE.y / 29
		river.append([KINDLE.river_x(y) * s, minf(y * s, MAP_BOTTOM)])
	c.line(river, 24, Color("235055"))
	c.line(river, 18, Color("3a7c82"))
	for id: String in KINDLE.made_roads:
		var line := Array(KINDLE.road_line(id)).map(func(p: Vector2) -> Vector2: return p * s)
		c.line(line, 7, Color("2f3a29"))
		c.line(line, 4.6, Color("6d5840"))
	if game != null and game.farm.made:
		c.round_rect(Rect2(FARM.AREA.position * s, FARM.AREA.size * s), 4, Color("35603f"))
		if game.farm.house:
			for b: Vector2 in FARM.BEDS:
				c.round_rect(Rect2(b * s - Vector2(4, 3), Vector2(8, 6)), 1.4, Color("70543a"))
			var home := FARM.HOUSE * s
			c.rect(home.x - 9, home.y - 9, 18, 9, Color("98744e"))
			c.poly([[home.x - 12, home.y - 8], [home.x - 7, home.y - 17], [home.x + 7, home.y - 17], [home.x + 12, home.y - 8]], Color("9c553c"))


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
	var bag := KINDLE.BAG * s
	_pen.round_rect(Rect2(bag.x - 4.5, bag.y - 5, 9, 8), 2, ART.INK)
	_pen.round_rect(Rect2(bag.x - 3.6, bag.y - 4, 7.2, 6), 1.6, Color("b98a55"))
	for i in camp.bowls.size():
		ART.bowl(_pen, KINDLE.BOWLS[i].x * s, KINDLE.BOWLS[i].y * s, 0.36, camp.bowls[i].food if camp.has_food(i) else "")
	if game.birds.built:
		var home := KINDLE.BIRDHOUSE * s
		_pen.poly([[home.x - 5, home.y - 1], [home.x, home.y - 7], [home.x + 5, home.y - 1]], Color("9c553c"))
		_pen.rect(home.x - 3, home.y - 1, 6, 5, Color("b98a55"))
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
	if game.friend.shown() > 0.5:
		_dot(game.friend.at * s, 2.6, Color("e09a52"))
	_dot(hollow.at * s, 3.4, BONE)


func _dot(at: Vector2, r: float, color: Color) -> void:
	_pen.ellipse(at.x, at.y, r + 1.6, r + 1.6, Color("0d1a18"))
	_pen.ellipse(at.x, at.y, r, r, color)


# --- Overlays ---

func _overlay() -> void:
	var menu: MENU = game.menu_box
	var party: bool = menu.open == "party" or (menu.open == "house" and menu.tab == 0) # shows Pokémon
	var entries: Array = game.menu_entries()
	var pen := PEN.new()
	pen.stamp(_back)
	var tabs := menu.tabs()
	for i in tabs.size():
		if menu.on_tabs and i == menu.tab:
			pen.round_rect(menu.tab_box(i).grow(2), 6, BONE)
		pen.round_rect(menu.tab_box(i), 5, EMBER if i == menu.tab else BUTTON)
	var first := menu.first_row * MENU.COLUMNS
	for slot in MENU.COLUMNS * MENU.ROWS:
		var i := slot + first
		if i >= entries.size():
			break
		var box := MENU.cell_box(slot)
		var chosen: bool = i == menu.cursor and not menu.on_tabs
		if chosen:
			pen.round_rect(box.grow(2), 8, EMBER)
		pen.round_rect(box, 6, Color("30463f") if chosen else Color("22332f"))
		if not party:
			ART.stamp(pen, entries[i], box.get_center().x, box.position.y + 27)
	var usable: bool = menu.open != "party" and not entries.is_empty()
	if usable:
		pen.round_rect(MENU.USE, 6, EMBER)
	pen.flush(get_canvas_item())
	_text({"party": "Party", "bag": "Bag", "build": "Build", "house": "Farmhouse", "crate": "Crate"}[menu.open] if menu.plot < 0 else "Plant", Rect2(34, 28, 200, 32), 24, BONE, BOLD, HORIZONTAL_ALIGNMENT_LEFT)
	for i in tabs.size():
		_text(tabs[i], menu.tab_box(i), 16, INK if i == menu.tab else BONE, BOLD if i == menu.tab else FONT)
	for slot in MENU.COLUMNS * MENU.ROWS:
		var i := slot + first
		if i >= entries.size():
			break
		var box := MENU.cell_box(slot)
		if party:
			if menu.open == "house" and i < game.farm.hands.size():
				_text("at work", Rect2(box.position.x, box.position.y + 2, box.size.x, 15), 13, EMBER, BOLD)
			elif game.birds.built and game.BIRDS.is_bird(entries[i]):
				_text("scouting", Rect2(box.position.x, box.position.y + 2, box.size.x, 15), 13, EMBER, BOLD)
			_text(LURE.NAMES.get(entries[i], "No. %d" % entries[i]), Rect2(box.position.x, box.position.y + 52, box.size.x, 18), 14, BONE)
			continue
		var id: String = entries[i]
		_text(_name(id), Rect2(box.position.x, box.position.y + 50, box.size.x, 18), 14, BONE)
		if id.begins_with("torch_"):
			var road := id.trim_prefix("torch_")
			_text("%d/%d" % [game.farm.torches.get(road, 0), FARM.torch_spots(road).size()], Rect2(box.position.x, box.position.y + 3, box.size.x - 6, 16), 13, BONE, BOLD, HORIZONTAL_ALIGNMENT_RIGHT)
		if CAMP.ITEMS.has(id):
			var amount: int = game.farm.crate.get(id, 0) if menu.open == "crate" and menu.tab == 0 else game.camp.count(id)
			_text("x%d" % amount, Rect2(box.position.x, box.position.y + 3, box.size.x - 6, 16), 14, BONE, BOLD, HORIZONTAL_ALIGNMENT_RIGHT)
	var words := menu.note
	if words == "":
		words = _about(entries)
	draw_multiline_string(FONT, Vector2(34, 266), words, HORIZONTAL_ALIGNMENT_LEFT, 252 if usable else 344, 15, 2, Color("cfd3c0"))
	if usable:
		_text(_button(entries[menu.cursor]), MENU.USE, 18, INK, BOLD)


func _name(id: String) -> String:
	if id.begins_with("make_"):
		return CAMP.ITEMS[id.trim_prefix("make_")].name
	return {"birdhouse": "Birdhouse", "farm": "Farm road", "area": "The farm", "house": "Farmhouse", "lane": "River lane", "ditch": "Irrigation", "torch_main": "Road torches", "torch_farm": "Farm torches", "torch_lane": "Lane torches"}.get(id, CAMP.ITEMS.get(id, {}).get("name", id))


func _button(entry: Variant) -> String:
	var menu: MENU = game.menu_box
	if entry is int:
		return "Recall" if menu.cursor < game.farm.hands.size() else "Send"
	if entry.begins_with("make_"):
		return "Craft"
	match menu.open:
		"build":
			if entry == "birdhouse":
				return "Build"
			if entry == "area" and game.farm.area_ready():
				return "Confirm"
			if entry.begins_with("torch_"):
				return "Light 1 m"
			return "Where?" if entry == "house" else "Hide" if game.farm.plan == entry else "Show"
		"house":
			return "Dig"
		"crate":
			return "Take" if menu.tab == 0 else "Store"
	return "Plant" if menu.plot >= 0 else "Use"


func _project(id: String) -> String:
	var farm: FARM = game.farm
	var left := farm.in_way(id).size()
	var trees := "%d trees in the way. A grass Pokémon can cut them." % left
	match id:
		"farm", "lane":
			return trees if left > 0 else "The way is clear. Stand on it with a fire Pokémon to burn the path."
		"area":
			if left > 0:
				return trees
			return "All clear. Make your farm here?" if farm.area_ready() else "The place is clear. First make the road to it."
	if id == "birdhouse":
		return "8 planks and 4 sticks, by the campfire. Birds in your party bring sticks and seeds from it."
	if id.begins_with("torch_"):
		return "5 sticks and 1 log a metre, %d metres in all. You have %d and %d." % [FARM.torch_spots(id.trim_prefix("torch_")).size(), game.camp.count("stick"), game.camp.count("log")]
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
	if menu.open == "party":
		return "No Pokémon yet." if entries.is_empty() else "%d Pokémon with you." % entries.size()
	if entries.is_empty():
		return "No food yet. Berries grow along the road." if menu.tab == 0 else "Nothing yet. Search by the trees and the river."
	var id: String = entries[menu.cursor]
	if id.begins_with("make_"):
		var recipe: Dictionary = CAMP.RECIPES[id.trim_prefix("make_")]
		return "%s You have %s." % [recipe.text, " and ".join(recipe.cost.keys().map(func(part: String) -> String: return str(game.camp.count(part))))]
	return CAMP.ITEMS[id].text
