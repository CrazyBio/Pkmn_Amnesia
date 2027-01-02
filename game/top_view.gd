extends Control
## Top screen: the forest or Kindle Hollow, with the words over it.

const FOREST := preload("res://game/forest.gd")
const KINDLE_VIEW := preload("res://game/kindle_view.gd")
const CAVE_VIEW := preload("res://game/cave_view.gd")
const DUNGEON_VIEW := preload("res://game/dungeon_view.gd")
const EVOLVE_VIEW := preload("res://game/evolve_view.gd")
const BOOK_VIEW := preload("res://game/book_view.gd")
const SHEET := preload("res://game/sheet.gd")
const FONT := preload("res://fonts/grenze-latin-400-normal.woff2")
const BOLD := preload("res://fonts/grenze-latin-700-normal.woff2")
const LOGO := preload("res://game/logo.png")
const BONE := Color("efe3cc")
const EMBER := Color("ff8f45")

var game: Node

var _forest := FOREST.new()
var _hollow := KINDLE_VIEW.new()
var _cave := CAVE_VIEW.new()
var _dungeon := DUNGEON_VIEW.new()
var _evolve := EVOLVE_VIEW.new()
var _book := BOOK_VIEW.new()
var _shade := ColorRect.new()
var _caption := Label.new()
var _logo := TextureRect.new()
var _place := Label.new()
var _version := Label.new()
var _check: Node2D
var _report := Label.new()


func _ready() -> void:
	add_child(_forest)
	add_child(_hollow)
	_hollow.visible = false
	add_child(_cave)
	_cave.visible = false
	_dungeon.visible = false
	add_child(_dungeon)
	_evolve.visible = false
	add_child(_evolve)
	_book.visible = false
	add_child(_book)
	_shade.set_anchors_preset(PRESET_FULL_RECT)
	_shade.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_shade)
	_words(_caption, FONT, 21, BONE, Rect2(38, 300, 564, 48), VERTICAL_ALIGNMENT_BOTTOM)
	_logo.texture = LOGO
	_logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_logo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_logo.mouse_filter = MOUSE_FILTER_IGNORE
	_logo.position = Vector2(150, 8)
	_logo.size = Vector2(340, 146)
	add_child(_logo)
	_words(_place, BOLD, 44, BONE, Rect2(0, 38, 640, 56))
	_place.text = "Kindle Hollow"
	_words(_version, BOLD, 16, BONE, Rect2(500, 332, 130, 22))
	_version.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_version.text = game.version_words() if game != null else ""
	_caption.modulate.a = 0
	_place.modulate.a = 0
	_check = SHEET.make(func(c: RefCounted) -> void:
		c.rect(0, 0, 640, 360, Color("091211"))
		for corner: Vector2 in [Vector2(12, 12), Vector2(628, 12), Vector2(12, 348), Vector2(628, 348)]:
			c.ellipse(corner.x, corner.y, 9, 9, EMBER)
		c.poly([[320, 24], [344, 56], [328, 56], [328, 86], [312, 86], [312, 56], [296, 56]], EMBER))
	add_child(_check)
	_words(_report, FONT, 17, BONE, Rect2(0, 100, 640, 230))


func _words(label: Label, font: Font, px: int, color: Color, box: Rect2, vertical := VERTICAL_ALIGNMENT_CENTER) -> void:
	label.add_theme_font_override("font", font)
	label.add_theme_font_size_override("font_size", px)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.45))
	label.add_theme_constant_override("outline_size", 5)
	label.position = box.position
	label.size = box.size
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = vertical
	label.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(label)


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and event.index == 0:
		if event.pressed:
			game.tap_top(event.position)
		else:
			game.lift_top(event.position)
	elif event is InputEventScreenDrag and event.index == 0:
		game.drag_top(event.position)


func enter_hollow() -> void:
	_hollow.hollow = game.hollow
	_hollow.friend = game.friend
	_hollow.camp = game.camp
	_hollow.lures = game.lures
	_hollow.birds = game.birds
	_hollow.farm = game.farm
	_hollow.sky = game.sky
	_hollow.home = game.home
	_hollow.mine = game.mine
	_hollow.wilds = game.wilds
	_hollow.town = game.town
	_hollow.board = game.board
	_hollow.game = game
	_hollow.enter()
	_place.modulate.a = 0


func to_map(at: Vector2) -> Vector2:
	return _hollow.to_map(at)


## The nearest point that the middle of the picture can show.
func within(at: Vector2) -> Vector2:
	return _hollow.within(at)


## The place on the dungeon floor under a finger.
func to_cave(at: Vector2) -> Vector2:
	return _dungeon.to_cave(at)


func step(delta: float) -> void:
	var m := game.state as int
	var delving_now: bool = m == game.Mode.DUNGEON
	var in_hollow: bool = m == game.Mode.HOLLOW
	var testing: bool = m == game.Mode.CHECK
	var breaking: bool = m == game.Mode.CAVE and game.cave.key() not in ["deep", "dex"] # the wall comes down where you stand
	_hollow.visible = in_hollow or breaking
	_hollow.scene = game.cave if breaking else null
	_cave.visible = m == game.Mode.CAVE and not breaking
	_dungeon.visible = delving_now
	_evolve.visible = m == game.Mode.EVOLVE
	_forest.visible = not _hollow.visible and not _cave.visible and not testing and not delving_now and not _evolve.visible
	_logo.visible = m == game.Mode.TITLE
	_version.visible = _logo.visible
	_version.text = game.version_words()
	_check.visible = testing
	_report.visible = testing
	if in_hollow:
		_book.game = game
		_book.step()
	else:
		_book.visible = false
	if testing:
		_report.text = "TOP SCREEN\n" + "\n".join(game.screen_report())
	elif _hollow.visible:
		_hollow.step(delta, game.now)
	elif delving_now:
		_dungeon.game = game
		_dungeon.step(delta, game.now)
	elif _evolve.visible:
		_evolve.show_moment(game.evolving, game.now, delta)
	elif _cave.visible:
		_cave.show_moment(game.cave.t, game.now, game.cave.key())
	else:
		var moment: Array = game.moment()
		_forest.show_moment(moment[0], moment[1], game.now)
	_shade.color = Color(4 / 255.0, 10 / 255.0, 10 / 255.0, 0.22) if _logo.visible else Color(Color("010303"), game.blackout())
	var line: String = game.caption()
	if line != "":
		_caption.text = line
	if in_hollow and game.menu_box.open == "book": # not over its pages
		_caption.modulate.a = 0
	_caption.modulate.a = move_toward(_caption.modulate.a, 1.0 if line != "" else 0.0, delta * 2)
	var named: bool = in_hollow and _hollow.here_for > 2.4 and _hollow.here_for < 7
	if delving_now:
		var dungeon: RefCounted = game.dungeon
		if dungeon.pause <= 0 and dungeon.time < 1.6: # each wave is announced
			_place.text = "%s, wave %d" % [dungeon.cave.name, dungeon.wave]
		named = dungeon.time < 1.4 and dungeon.boss.is_empty() and not dungeon.resting
	elif named:
		_place.text = "Kindle Hollow"
	_place.modulate.a = move_toward(_place.modulate.a, 1.0 if named else 0.0, delta / 1.2)
