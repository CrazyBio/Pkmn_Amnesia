extends Node2D
## The old book, open on the top screen (owner, 0.22.0): two pages. What is on them comes from book.gd.

const PEN := preload("res://game/pen.gd")
const ART := preload("res://game/item_art.gd")
const BOOK := preload("res://game/book.gd")
const KEYS := preload("res://game/keys.gd")
const MENU := preload("res://game/menu.gd")
const FONT := preload("res://fonts/grenze-latin-400-normal.woff2")
const BOLD := preload("res://fonts/grenze-latin-700-normal.woff2")
const INK := Color("2a1a10")
const FADED := Color("7d6c50")
const RUST := Color("9c3f22")
const LINE := Color("cdbb97")
const GREY := Color("978a70") # what you haven't unlocked yet
const GREY_OUT := Color("e6dcc8")

var game: Node
var _warmed := false
var _paper: ArrayMesh
var _was := []


func _ready() -> void:
	var c := PEN.new()
	c.rect(0, 0, 640, 360, Color(0.01, 0.03, 0.03, 0.66))
	var p := BOOK.PAPER
	c.round_rect(p.grow(9), 10, Color("1c0f08"))
	c.round_rect(p.grow(7.5), 9, Color("7c3020"))
	c.round_rect(Rect2(p.position.x - 7, p.position.y - 7, p.size.x + 14, 5), 3, Color("a04a31"))
	for k in 3: # the edges of the leaves below
		c.round_rect(Rect2(p.position.x - 3 + k, p.position.y + 3 - k, p.size.x + 6 - k * 2, p.size.y), 5, [Color("a58f68"), Color("c4af87"), Color("d9c8a4")][k])
	c.round_rect(p, 4, Color("efe3cc"))
	var middle := p.get_center().x
	for k in 8: # the fold
		c.rect(middle - 20 + k * 2.5, p.position.y, (20 - k * 2.5) * 2, p.size.y, Color(0.4, 0.27, 0.14, 0.035))
	c.line([[middle, p.position.y], [middle, p.end.y]], 1.4, Color("8f7a55"))
	for s: Array in [[70, 320, 15], [590, 300, 20], [290, 40, 11]]: # old stains
		c.ellipse(s[0], s[1], s[2], s[2] * 0.7, Color(0.62, 0.45, 0.24, 0.07))
	c.round_rect(BOOK.CROSS, 7, Color("c8372f"))
	var x := BOOK.CROSS.get_center()
	c.line([x - Vector2(6, 6), x + Vector2(6, 6)], 3.4, Color.WHITE)
	c.line([x + Vector2(-6, 6), x + Vector2(6, -6)], 3.4, Color.WHITE)
	_paper = c.mesh()


## Only drawn again when something on it changed.
func step() -> void:
	var menu: MENU = game.menu_box
	var open: bool = menu.open == "book"
	visible = open or not _warmed
	if not visible:
		_was = []
		return
	var is_now := [open, menu.tab, menu.cursor, menu.on_tabs, menu.note, game.binding, KEYS.pads.hash()]
	if is_now != _was:
		_was = is_now
		queue_redraw()


func _text(text: String, box: Rect2, px: int, color: Color, font: Font = FONT, align := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	while px > 10 and font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x > box.size.x:
		px -= 1
	draw_string(font, Vector2(box.position.x, box.position.y + (box.size.y + font.get_ascent(px) - font.get_descent(px)) / 2), text, align, box.size.x, px, color)


func _draw() -> void:
	if game == null:
		return
	if game.menu_box.open != "book": # the letters are made ready while the picture is still dark
		_warmed = true
		var letters := ""
		for code in range(33, 127):
			letters += char(code)
		for px in range(10, 17):
			draw_string(FONT, Vector2(0, 100), letters + "é", HORIZONTAL_ALIGNMENT_LEFT, -1, px, Color(1, 1, 1, 0))
			draw_string(BOLD, Vector2(0, 100), letters + "é", HORIZONTAL_ALIGNMENT_LEFT, -1, px, Color(1, 1, 1, 0))
		draw_string(BOLD, Vector2(0, 100), letters + "é", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color(1, 1, 1, 0))
		return
	_warmed = true
	var menu: MENU = game.menu_box
	var list := BOOK.entries(menu.tab)
	var known: Dictionary = game.known()
	var page := BOOK.page(menu.tab, "" if menu.on_tabs else list[menu.cursor], known)
	var pen := PEN.new()
	pen.stamp(_paper)
	_left(pen, page, false)
	for i in BOOK.TABS.size():
		var box := BOOK.tab_box(i)
		if menu.on_tabs and i == menu.tab:
			pen.round_rect(box.grow(2), 6, INK)
		pen.round_rect(box, 5, Color("c8643a") if i == menu.tab else Color("d8c6a0"))
	for i in list.size():
		var box := BOOK.cell_box(i, menu.tab)
		if i == menu.cursor and not menu.on_tabs:
			pen.round_rect(box.grow(1.5), 5, Color("c8643a"))
			pen.round_rect(box, 4, Color("f8eed9"))
		else:
			pen.line([[box.position.x, box.end.y + 1.5], [box.end.x, box.end.y + 1.5]], 0.8, LINE)
		if menu.tab == BOOK.SETTINGS:
			if list[i] != "reset":
				pen.round_rect(Rect2(box.end.x - 50, box.position.y + 3, 46, box.size.y - 6), 9, Color("c8643a") if game.binding == list[i] else INK)
		else:
			_small(pen, BOOK.LISTS[menu.tab][list[i]][1], box.position + Vector2(14, box.size.y / 2), 0.56)
			if BOOK.locked(menu.tab, list[i], known) != "":
				pen.round_rect(Rect2(box.position + Vector2(1, 1), Vector2(27, box.size.y - 2)), 3, Color(GREY_OUT, 0.72))
	pen.flush(get_canvas_item())
	_left(pen, page, true)
	for i in BOOK.TABS.size():
		_text(BOOK.TABS[i], BOOK.tab_box(i).grow_individual(-2, 0, -2, 0), 13, Color("fff6e4") if i == menu.tab else INK, BOLD, HORIZONTAL_ALIGNMENT_CENTER)
	for i in list.size():
		var box := BOOK.cell_box(i, menu.tab)
		if menu.tab == BOOK.SETTINGS:
			_text(BOOK.name_of(menu.tab, list[i]), box.grow_individual(-8, 0, -56, 0), 15, INK, BOLD if list[i] == "reset" else FONT)
			if list[i] != "reset":
				_text("..." if game.binding == list[i] else KEYS.label(list[i]), Rect2(box.end.x - 50, box.position.y, 46, box.size.y), 14, Color("fff6e4"), BOLD, HORIZONTAL_ALIGNMENT_CENTER)
		else:
			_text(BOOK.name_of(menu.tab, list[i]), box.grow_individual(-29, 0, -3, 0), 15, INK if BOOK.locked(menu.tab, list[i], known) == "" else GREY)


static func _small(pen: PEN, id: String, at: Vector2, size: float) -> void:
	pen.save()
	pen.translate(at.x, at.y)
	pen.scale(size, size)
	ART.stamp(pen, id, 0, 0)
	pen.restore()


func _left(pen: PEN, page: Dictionary, letters: bool) -> void:
	var box := BOOK.LEFT
	if not letters:
		_small(pen, page.icon, box.position + Vector2(20, 16), 1.0)
		if page.has("locked"):
			pen.round_rect(Rect2(box.position + Vector2(-4, -6), Vector2(48, 43)), 4, Color(GREY_OUT, 0.72))
		pen.line([[box.position.x, box.position.y + 38], [box.end.x, box.position.y + 38]], 1.6, Color("b9a37c"))
	else:
		_text(page.title, Rect2(box.position.x + 46, box.position.y, box.size.x - 46, 34), 24, INK, BOLD)
	var y := box.position.y + 46
	var words: String = page.words
	var note: String = game.menu_box.note
	if note != "":
		words = note
	elif game.binding != "":
		words = "Press the new button for: %s.\n\nTap a page to leave it as it is." % KEYS.ROWS[game.binding].text
	if letters:
		draw_multiline_string(FONT, Vector2(box.position.x, y + 12), words, HORIZONTAL_ALIGNMENT_LEFT, box.size.x, 15, 10, RUST if game.binding != "" or note != "" else Color("4a3724"))
	y += FONT.get_multiline_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, box.size.x, 15).y + 8
	for row: Array in page.rows:
		if not letters:
			if row[0] != "":
				_small(pen, row[0], Vector2(box.position.x + 13, y + 12), 0.56)
			pen.line([[box.position.x, y + 24.5], [box.end.x, y + 24.5]], 0.8, LINE)
		else:
			var wide := BOLD.get_string_size(row[2], HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x
			_text(row[1], Rect2(box.position.x + 30, y, box.size.x - 36 - wide, 24), 15, INK if row[1] != "Nothing" else FADED)
			_text(row[2], Rect2(box.end.x - wide - 2, y, wide + 2, 24), 15, INK if row[1] != "Nothing" else FADED, BOLD, HORIZONTAL_ALIGNMENT_RIGHT)
		y += 25
	if letters and page.has("more"):
		draw_multiline_string(FONT, Vector2(box.position.x, y + 16), page.more, HORIZONTAL_ALIGNMENT_LEFT, box.size.x, 15, 3, Color("4a3724"))
