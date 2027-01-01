extends Node2D
## The evolution on the bottom screen: who it was, who it is now, and what that does for its stats.

const PEN := preload("res://game/pen.gd")
const MENU := preload("res://game/menu.gd")
const FACTS := preload("res://game/facts.gd")
const FIG := preload("res://game/figures.gd")
const EVOLVE := preload("res://game/evolve.gd")
const CAMP_VIEW := preload("res://game/camp_view.gd")
const FONT := preload("res://fonts/grenze-latin-400-normal.woff2")
const BOLD := preload("res://fonts/grenze-latin-700-normal.woff2")
const BONE := Color("efe3cc")
const MOSS := Color("8fa58a")
const EMBER := Color("ff8f45")
const STATS := ["HP", "Attack", "Defense", "Special Attack", "Special Defense", "Speed"]

var game: Node
var _pen := PEN.new()
var _pictures := {}
var _types := {}


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	visible = false


func _process(_delta: float) -> void:
	visible = game.state == game.Mode.EVOLVE
	if visible:
		queue_redraw()


func _text(text: String, where: Rect2, px: int, color: Color, font: Font = FONT, align := HORIZONTAL_ALIGNMENT_CENTER) -> void:
	draw_string(font, Vector2(where.position.x, where.position.y + (where.size.y + font.get_ascent(px) - font.get_descent(px)) / 2), text, align, where.size.x, px, color)


func _picture(number: int) -> Texture2D:
	if not _pictures.has(number):
		_pictures[number] = load(CAMP_VIEW.PORTRAITS % number)
	return _pictures[number]


func _draw() -> void:
	var one: EVOLVE = game.evolving
	if one == null:
		return
	var new := one.t >= EVOLVE.BURST
	var grown := FIG.ease_io(clampf((one.t - EVOLVE.BURST - 0.5) / 1.2, 0, 1))
	_pen.clear()
	_pen.rect(0, 0, 412, 360, Color("0d1615"))
	for x: float in [36.0, 276.0]:
		_pen.round_rect(Rect2(x, 16, 100, 100), 10, Color("22332f"))
	for i in 3: # the way from one to the other
		var on := new or int(one.t * 4) % 3 == i
		_pen.poly([[178 + i * 20, 54], [190 + i * 20, 66], [178 + i * 20, 78]], EMBER if on else Color("35504a"))
	var most: float = maxf(one.new_stats.max(), one.old_stats.max())
	for i in 6:
		var y := 164 + i * 27.0
		_pen.round_rect(Rect2(142, y + 0.5, 160, 9), 4.5, Color("1d2c29"))
		if new:
			_pen.round_rect(Rect2(142, y + 0.5, maxf(160 * lerpf(one.old_stats[i], one.new_stats[i], grown) / most, 9), 9), 4.5, Color("7fdc6a") if one.new_stats[i] >= one.old_stats[i] else Color("ffc14a"))
		_pen.round_rect(Rect2(142, y + 0.5, maxf(160 * minf(one.old_stats[i], lerpf(one.old_stats[i], one.new_stats[i], grown)) / most, 9), 9), 4.5, Color("6fc4ee"))
	_pen.flush(get_canvas_item())
	draw_texture_rect(_picture(one.was), Rect2(46, 26, 80, 80), false)
	_text(one.old_name, Rect2(16, 118, 140, 24), 19, BONE, BOLD)
	if new:
		draw_texture_rect(_picture(one.becomes), Rect2(286, 26, 80, 80), false)
		_text(one.new_name, Rect2(256, 118, 140, 24), 19, Color("ffdf8f"), BOLD)
		var types: Array = FACTS.POKEMON[one.becomes].types
		for i in types.size():
			if not _types.has(types[i]):
				_types[types[i]] = load(CAMP_VIEW.TYPES % types[i])
			draw_texture_rect(_types[types[i]], Rect2(206 - types.size() * 11 + i * 22, 92, 20, 20), false)
	else:
		_text("?", Rect2(276, 16, 100, 100), 56, MOSS, BOLD)
	_text("Level %d" % one.level, Rect2(156, 18, 100, 24), 17, EMBER, BOLD)
	for i in 6:
		var y := 156 + i * 27.0
		_text(STATS[i], Rect2(20, y, 116, 24), 16, MOSS, FONT, HORIZONTAL_ALIGNMENT_RIGHT)
		_text(str(roundi(lerpf(one.old_stats[i], one.new_stats[i], grown))), Rect2(308, y, 40, 24), 17, BONE, BOLD, HORIZONTAL_ALIGNMENT_LEFT)
		var more: int = one.new_stats[i] - one.old_stats[i]
		if grown >= 1 and more != 0:
			_text("%+d" % more, Rect2(346, y, 44, 24), 16, Color("7fdc6a") if more > 0 else Color("ffc14a"), BOLD, HORIZONTAL_ALIGNMENT_LEFT)
	_text("A: back to the hollow" if new else "A: skip", Rect2(0, 328, 412, 24), 15, MOSS)
