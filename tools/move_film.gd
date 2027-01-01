extends SceneTree
## Saves the animations of the attacks as pictures, 30 for each second: six attacks on a page, each with its three
## versions beside each other, first as it attacks by itself and then from a button.
## godot --path . -s tools/move_film.gd -- DIR PAGE, or six names of attacks with commas in place of PAGE

const PEN := preload("res://game/pen.gd")
const SHEET := preload("res://game/sheet.gd")
const WALKER := preload("res://game/walker.gd")
const FACTS := preload("res://game/facts.gd")
const ART := preload("res://game/move_art.gd")
const BOLD := preload("res://fonts/grenze-latin-700-normal.woff2")
const CELL := Vector2(216, 236)
const SMALL := 1.0 # seconds for what it does by itself
const BIG := 1.25
const ROUNDS := 2
const ON_PAGE := 6

var _t := 0.0


class Name extends Node2D:
	var words := ""

	func _draw() -> void:
		draw_string(BOLD, Vector2(8, 20), words, HORIZONTAL_ALIGNMENT_LEFT, 204, 17, Color("ffdf8f"))


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var moves: Array = ART.FLYING.keys() + ART.BODY.keys() + ART.MORE.keys()
	moves = moves.slice(int(args[1]) * ON_PAGE, (int(args[1]) + 1) * ON_PAGE) if args[1].is_valid_int() else Array(args[1].split(","))
	DirAccess.make_dir_recursive_absolute(args[0])
	var view := SubViewport.new()
	view.size = Vector2i(1296, 708)
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var sheets := []
	for i in moves.size() * 3:
		var frame := Control.new()
		frame.clip_contents = true
		frame.position = Vector2(i % 6, i / 6) * CELL
		frame.size = CELL - Vector2(4 if i % 3 == 2 else 1, 4)
		view.add_child(frame)
		var ground := ColorRect.new()
		ground.color = Color("22372f")
		ground.size = CELL
		frame.add_child(ground)
		for who: Array in [[4, Vector2(76, 142), Vector2.RIGHT], [13, Vector2(164, 142), Vector2.LEFT]]:
			var body := WALKER.new()
			body.become(who[0])
			body.scale = Vector2.ONE * 5 / 3.0
			body.position = who[1]
			frame.add_child(body)
			body.play("Idle", who[2], 0.0, 0.0)
		var art: Node2D = SHEET.make(func(c: PEN) -> void: _draw(c, moves[i / 3], i % 3), true)
		frame.add_child(art)
		sheets.append(art)
		var name := Name.new()
		name.words = "%s  %d" % [FACTS.MOVES[moves[i / 3]][0], i % 3 + 1]
		frame.add_child(name)
	for n in int((SMALL + BIG) * ROUNDS * 30):
		_t = n / 30.0
		for art: Node2D in sheets:
			art.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		view.get_texture().get_image().save_jpg("%s/%04d.jpg" % [args[0], n + 1], 0.92)
	quit()


func _draw(c: PEN, move: String, look: int) -> void:
	var t := fposmod(_t, SMALL + BIG)
	var big := t >= SMALL
	if big:
		t -= SMALL
	t -= 0.1
	if t < 0:
		return
	var from := Vector2(76, 130)
	var to := Vector2(164, 130)
	if not ART.flies(move):
		var k := t / (0.7 if big else 0.5)
		if k < 1 and big:
			ART.around(c, move, look, Vector2(108, 130), Vector2.RIGHT, k)
		elif k < 1:
			ART.close(c, move, look, from + Vector2(30, 0), Vector2.RIGHT, k)
		return
	var way := t / 0.28
	if way < 1:
		ART.flight(c, move, look, from, from.lerp(to, way), Vector2.RIGHT, _t, 1.5 if big else 1.0)
		return
	var k := (t - 0.28) / (0.75 if big else 0.5)
	if k < 1:
		ART.land(c, move, look, to, Vector2.RIGHT, k, 1.5 if big else 0.85)
