extends Control
## Bottom touch screen: title buttons, the player's hands, the name keyboard. camp_view.gd is Kindle Hollow.

const PEN := preload("res://game/pen.gd")
const HANDS := preload("res://game/hands.gd")
const CAVE_VIEW := preload("res://game/cave_view.gd")
const SHEET := preload("res://game/sheet.gd")
const CAMP_VIEW := preload("res://game/camp_view.gd")
const DELVE_VIEW := preload("res://game/delve_view.gd")
const MARK := preload("res://game/github.svg")
const FONT := preload("res://fonts/grenze-latin-400-normal.woff2")
const BOLD := preload("res://fonts/grenze-latin-700-normal.woff2")
const BONE := Color("efe3cc")
const MOSS := Color("8fa58a")
const EMBER := Color("ff8f45")
const INK := Color("1c0f08")

var game: Node:
	set(to):
		game = to
		camp.game = to
		delve.game = to
		_stats.game = to
var camp := CAMP_VIEW.new()
var delve := DELVE_VIEW.new()
var touches := {} # finger -> position, for the screen test

var _pen := PEN.new()
var _behind := ColorRect.new()
var _litter: Array[Node2D] = []
var _stats := preload("res://game/evolve_stats.gd").new()
var _dark_was := -1.0
var _shade := ColorRect.new() # the fade over the dungeon


func _ready() -> void:
	_behind.set_anchors_preset(PRESET_FULL_RECT)
	_behind.mouse_filter = MOUSE_FILTER_IGNORE
	_behind.show_behind_parent = true
	_behind.color = Color("0b1614")
	add_child(_behind)
	for count in [110, 60]:
		var sheet := SHEET.make(func(c: PEN) -> void: HANDS.litter(c, count))
		sheet.show_behind_parent = true
		add_child(sheet)
		_litter.append(sheet)
	add_child(camp)
	add_child(delve)
	add_child(_stats)
	_shade.set_anchors_preset(PRESET_FULL_RECT)
	_shade.mouse_filter = MOUSE_FILTER_IGNORE
	_shade.color = Color("010303")
	_shade.visible = false
	add_child(_shade)


func _process(_delta: float) -> void:
	_shade.visible = game.state in [game.Mode.DUNGEON, game.Mode.EVOLVE] and game.blackout() > 0
	_shade.color.a = game.blackout()
	var cutscene: bool = game.state in [game.Mode.PLAY, game.Mode.NAMED]
	var alpha := HANDS.litter_alpha(game.story.key(), game.story.t) if cutscene and game.state == game.Mode.PLAY else 0.0
	_litter[0].visible = alpha > 0 and game.story.key() != "wood"
	_litter[1].visible = alpha > 0 and game.story.key() == "wood"
	for sheet in _litter:
		sheet.modulate.a = alpha
	if game.state != game.Mode.HOLLOW or game.blackout() != _dark_was: # there it only holds the fade
		_dark_was = game.blackout()
		queue_redraw()


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			touches[event.index] = event.position
			tap(event.position)
		else:
			touches.erase(event.index)
	elif event is InputEventScreenDrag:
		touches[event.index] = event.position


func tap(at: Vector2) -> void:
	match game.state:
		game.Mode.TITLE, game.Mode.CHECK:
			var items: Array = game.menu_items()
			for i in items.size():
				if menu_box(i).has_point(at):
					game.menu = i
					items[i].call.call()
					return
		game.Mode.PLAY:
			game.story.next_line()
		game.Mode.CAVE:
			game.cave.next_line()
		game.Mode.NAME:
			var id: String = game.naming.key_at(at)
			if id != "":
				game.press_key(id)
		game.Mode.HOLLOW:
			camp.tap(at)
		game.Mode.DUNGEON:
			delve.tap(at)
		game.Mode.EVOLVE:
			game.evolving.next()


func menu_box(i: int) -> Rect2:
	if game.menu_items()[i].get("small", false):
		return Rect2(312, 322, 92, 30)
	return Rect2(66, (206 if game.state == game.Mode.CHECK else 150) + i * 50, 280, 42)


func _draw() -> void:
	_pen.clear()
	match game.state:
		game.Mode.TITLE:
			HANDS.draw(_pen, "warm", 5, game.now)
			_pen.rect(0, 0, 412, 360, Color(4 / 255.0, 10 / 255.0, 10 / 255.0, 0.6))
			_flush()
			_menu()
			var note: String = Engine.get_meta("boot_note", "")
			if note == "" and game.save.name != "" and game.menu == 1:
				note = "A new game. It replaces %s's save." % game.save.name
			_text(note if note != "" else "A or tap: next line.  Start: skip to the name.", Rect2(12, 327, 294, 20), 14, MOSS, FONT, HORIZONTAL_ALIGNMENT_LEFT)
		game.Mode.CHECK:
			_draw_check()
		game.Mode.PLAY:
			HANDS.draw(_pen, game.story.key(), game.story.t, game.now)
			_flush()
		game.Mode.NAME:
			HANDS.draw(_pen, "recall", game.story.t, game.now)
			_pen.rect(0, 0, 412, 360, Color(6 / 255.0, 14 / 255.0, 13 / 255.0, 0.9))
			_draw_keys()
		game.Mode.CAVE:
			CAVE_VIEW.hand(_pen, game.cave, game.now)
			_flush()
		game.Mode.NAMED:
			HANDS.draw(_pen, "recall", 20, game.now)
			_flush()
	draw_rect(Rect2(0, 0, 412, 360), Color(Color("010303"), game.blackout()))


func _flush() -> void:
	_pen.flush(get_canvas_item())


func _text(text: String, box: Rect2, px: int, color: Color, font: Font = FONT, align := HORIZONTAL_ALIGNMENT_CENTER) -> void:
	var y := box.position.y + (box.size.y + font.get_ascent(px) - font.get_descent(px)) / 2
	draw_string(font, Vector2(box.position.x, y), text, align, box.size.x, px, color)


func _menu() -> void:
	var items: Array = game.menu_items()
	var buttons := PEN.new()
	for i in items.size():
		buttons.round_rect(menu_box(i), 4, EMBER if i == game.menu else Color("22332f"))
	buttons.flush(get_canvas_item())
	for i in items.size():
		var box := menu_box(i)
		var color := INK if i == game.menu else BONE
		if items[i].get("small", false):
			draw_texture_rect(MARK, Rect2(box.position + Vector2(9, 6), Vector2(18, 18)), false, color)
			_text(items[i].label, Rect2(box.position.x + 28, box.position.y, box.size.x - 34, box.size.y), 15, color, BOLD)
			continue
		_text(items[i].label, box, 19, color, BOLD)


func _draw_check() -> void:
	_pen.rect(0, 0, 412, 360, Color("091211"))
	for corner: Vector2 in [Vector2(12, 12), Vector2(400, 12), Vector2(12, 348), Vector2(400, 348)]:
		_pen.ellipse(corner.x, corner.y, 9, 9, EMBER)
	_pen.poly([[206, 16], [230, 48], [214, 48], [214, 72], [198, 72], [198, 48], [182, 48]], EMBER)
	_flush()
	_text("BOTTOM SCREEN", Rect2(0, 84, 412, 26), 20, BONE, BOLD)
	_text("The arrow points up and all four corners show.", Rect2(0, 114, 412, 20), 15, BONE)
	_text("A ring follows each finger.", Rect2(0, 134, 412, 20), 15, BONE)
	_menu()
	var rings := PEN.new()
	for at: Vector2 in touches.values():
		rings.ring(at.x, at.y, 26, 3, Color("6fb2b0"))
	rings.flush(get_canvas_item())
	for at: Vector2 in touches.values():
		_text("%d, %d" % [at.x, at.y], Rect2(at.x - 50, at.y - 50, 100, 18), 13, BONE)


func _draw_keys() -> void:
	var naming: RefCounted = game.naming
	_pen.rect(14, 74, 384, 2, EMBER)
	for i: int in naming.keys.size():
		var key: Dictionary = naming.keys[i]
		var chosen: bool = naming.show_cursor and i == naming.cursor
		var color := Color("1a2a27")
		if key.id == "ok":
			color = Color("ffb07a") if chosen else EMBER
		elif chosen:
			color = Color("38504a")
		if chosen:
			_pen.round_rect(key.box.grow(2), 5, BONE)
		_pen.round_rect(key.box, 4, color)
	var width := BOLD.get_string_size(naming.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 30).x
	if fmod(game.now, 1.0) < 0.5:
		_pen.rect(206 + width / 2 + 3, 32, 2, 28, EMBER)
	_flush()
	_text(naming.text, Rect2(0, 24, 412, 44), 30, BONE, BOLD)
	for key: Dictionary in naming.keys:
		var ok: bool = key.id == "ok"
		_text(key.label, key.box, 21 if key.label.length() == 1 else 18, INK if ok else BONE, BOLD if ok else FONT)
