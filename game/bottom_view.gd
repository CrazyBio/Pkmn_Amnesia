extends Control
## Bottom touch screen: map, team and bag in the Hollow. Team picker at camp.

const ART := preload("res://game/creature_art.gd")
const SPECIES := preload("res://game/species.gd")
const FONT := preload("res://fonts/gabarito-latin-500-normal.woff2")
const TITLE := preload("res://fonts/gabarito-latin-800-normal.woff2")
const INK := Color("f3ead7")
const DIM := Color("9fb0ae")
const PANEL := Color("1b2630")
const MAP_CELL := 7.0

var game: Node
var t := 0.0
var buttons: Array[Dictionary] = [] # {box, call}, rebuilt every draw
var map_at := Vector2(66, 12)


func _process(delta: float) -> void:
	t += delta
	queue_redraw()


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and event.pressed:
		tap(event.position)


func tap(at: Vector2) -> void:
	for b in buttons:
		if b.box.has_point(at):
			b.call.call()
			return
	if game.hollow != null:
		var cell := Vector2i(((at - map_at) / MAP_CELL).floor())
		if game.hollow.inside(cell):
			game.travel_to(cell)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("0e1319"))
	buttons = []
	if game.hollow == null:
		_draw_camp()
	else:
		_draw_map()
		_draw_team()
		_draw_bag()


func _draw_map() -> void:
	var h: RefCounted = game.hollow
	draw_rect(Rect2(10, 6, size.x - 20, h.H * MAP_CELL + 12), PANEL)
	var cell := Vector2(MAP_CELL, MAP_CELL)
	for y: int in h.H:
		for x: int in h.W:
			var p := Vector2i(x, y)
			if not h.is_explored(p) or h.tile(p) == 0:
				continue
			var color := Color("66806f") if h.visible.has(p) else Color("3d5054")
			if h.tile(p) == 2:
				color = Color("f2b84b")
			elif h.traps.get(p, false):
				color = Color("c4566b")
			draw_rect(Rect2(map_at + Vector2(p) * MAP_CELL, cell), color)
			if h.items.has(p):
				draw_circle(map_at + (Vector2(p) + Vector2(0.5, 0.5)) * MAP_CELL, 2.2, INK, true, -1, true)
	if game.travel_goal != Vector2i(-1, -1):
		draw_rect(Rect2(map_at + Vector2(game.travel_goal) * MAP_CELL, cell).grow(2), Color("f2b84b"), false, 1.5)
	for a in h.actors:
		if a.alive() and (h.visible.has(a.pos) or a.mood == 2):
			var c := map_at + (Vector2(a.pos) + Vector2(0.5, 0.5)) * MAP_CELL
			var color: Color = [Color("b79be8"), Color("e0604a"), Color("9ccb5a")][a.mood]
			draw_circle(c, 4.4 + (sin(t * 5.0) * 0.7 if a == h.keeper else 0.0), Color("0e1319"), true, -1, true)
			draw_circle(c, 3.2, Color("ffd98a") if a == h.keeper else color, true, -1, true)
	_text(Vector2(18, 24), "Floor", 12, DIM)
	_text(Vector2(18, 46), "%d/%d" % [h.floor_no, h.FLOORS], 20, INK, TITLE)
	_text(Vector2(18, 72), "Amber", 12, DIM)
	_text(Vector2(18, 94), str(h.amber), 20, Color("f2b84b"), TITLE)


func _draw_team() -> void:
	var h: RefCounted = game.hollow
	var team: Array = h.followers()
	for i in 3:
		var box := Rect2(10 + i * 132, 222, 128, 84)
		if i >= team.size():
			draw_rect(box, Color("151d25"))
			_text(box.position + Vector2(0, 47), "Empty spot", 13, Color("5f6f72"), FONT, box.size.x, HORIZONTAL_ALIGNMENT_CENTER)
			continue
		var kin: RefCounted = team[i]
		var data: Dictionary = SPECIES.DATA[kin.species]
		var ready: bool = kin.cooldown == 0
		draw_rect(box, Color("26343f") if ready else PANEL)
		draw_rect(Rect2(box.position, Vector2(box.size.x, 3)), data.color)
		if i == game.selected:
			draw_rect(box.grow(-1), Color("f2b84b"), false, 2.0)
		ART.draw(self, kin.species, box.position + Vector2(24, 30), t + i, Vector2.RIGHT, 1.05)
		_text(box.position + Vector2(48, 24), data.name, 16, INK, TITLE)
		draw_rect(Rect2(box.position + Vector2(48, 32), Vector2(70, 6)), Color("0e1319"))
		draw_rect(Rect2(box.position + Vector2(48, 32), Vector2(70.0 * kin.hp / kin.max_hp, 6)), Color("9ccb5a"))
		_text(box.position + Vector2(10, 60), data.skill, 14, INK if ready else DIM)
		_text(box.position + Vector2(10, 76), data.blurb if ready else "Ready in %d turns" % kin.cooldown, 10, DIM)
		buttons.append({"box": box, "call": game.tap_skill.bind(i)})


func _draw_bag() -> void:
	var h: RefCounted = game.hollow
	var stairs: bool = game.at_stairs()
	var last: bool = h.floor_no == h.FLOORS
	if stairs:
		_button(Rect2(10, 312, 194, 40), "Head home", game.go_home)
		if not last:
			_button(Rect2(208, 312, 194, 40), "Go deeper", game.go_deeper, true)
		return
	_button(Rect2(10, 312, 128, 40), "Berry  x%d" % h.berries, game.do_berry)
	_button(Rect2(142, 312, 128, 40), "Wait", game.do_wait)
	_button(Rect2(274, 312, 128, 40), "Attack", game.do_attack)


func _draw_camp() -> void:
	var kin: Array = game.save.kin
	_text(Vector2(14, 28), "Choose your team", 20, INK, TITLE)
	_text(Vector2(14, 46), "Tap up to 3 Kin to bring along", 13, DIM)
	_text(Vector2(size.x - 134, 28), "%d amber" % int(game.save.amber), 18, Color("f2b84b"), TITLE, 120, HORIZONTAL_ALIGNMENT_RIGHT)
	_text(Vector2(size.x - 134, 46), "Deepest floor %d" % int(game.save.best_floor), 12, DIM, FONT, 120, HORIZONTAL_ALIGNMENT_RIGHT)
	var pages := maxi(1, ceili(kin.size() / 9.0))
	game.page = clampi(game.page, 0, pages - 1)
	for slot in 9:
		var i: int = game.page * 9 + slot
		var box := Rect2(10 + (slot % 3) * 132, 58 + (slot / 3) * 80, 128, 76)
		if i >= kin.size():
			draw_rect(box, Color("131a21"))
			continue
		var data: Dictionary = SPECIES.DATA[kin[i].species]
		var chosen: bool = kin[i].team
		draw_rect(box, Color("26343f") if chosen else PANEL)
		draw_rect(Rect2(box.position, Vector2(box.size.x, 3)), data.color if chosen else Color("33424c"))
		if i == game.cursor:
			draw_rect(box.grow(-1), Color("f2b84b"), false, 2.0)
		ART.draw(self, kin[i].species, box.position + Vector2(26, 36), t + i, Vector2.RIGHT, 1.2)
		_text(box.position + Vector2(52, 28), data.name, 15, INK, TITLE)
		_text(box.position + Vector2(52, 45), data.skill, 11, DIM)
		_text(box.position + Vector2(52, 62), "On the team" if chosen else "Resting", 11, Color("f2b84b") if chosen else DIM)
		buttons.append({"box": box, "call": game.toggle_kin.bind(i)})
	if pages > 1:
		_button(Rect2(10, 304, 60, 40), "<", game.turn_page.bind(-1))
		_button(Rect2(74, 304, 60, 40), ">", game.turn_page.bind(1))
	_button(Rect2(142, 304, 260, 40), "Enter the Hollow", game.start_run, true)
	_text(Vector2(14, 357), "App %d, content %d" % [Engine.get_meta("shell_version", 0), Engine.get_meta("content_version", 0)], 9, Color("5f6f72"))


func _button(box: Rect2, label: String, action: Callable, strong := false) -> void:
	draw_rect(box, Color("f2b84b") if strong else Color("26343f"))
	_text(box.position + Vector2(0, box.size.y / 2 + 6), label, 16, Color("1a1d1c") if strong else INK, TITLE, box.size.x, HORIZONTAL_ALIGNMENT_CENTER)
	buttons.append({"box": box, "call": action})


func _text(at: Vector2, text: String, px: int, color: Color, font: Font = FONT, width := -1.0, align := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	draw_string(font, at, text, align, width, px, color)
