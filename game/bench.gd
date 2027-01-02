extends Node
## Walks by itself and writes down slow frames, to measure on the Thor without anyone holding it. Uses its own save
## file, never the player's. Runs with --bench after --, or on Android when this file is there at the start:
## adb shell touch /sdcard/Android/data/io.github.crazybio.hollowkin/files/bench
## With the word watch in it, nothing moves by itself: it only writes down what goes wrong while someone plays.
## With the word intro in it, or --bench=intro, it plays the cutscene.
## With the word play in that file, or --bench=play, it does all kinds of things in a finished hollow instead.

const RUNS := [
	[Vector2(660, 600), Vector2(860, 585)], [Vector2(860, 585), Vector2(1300, 560)], [Vector2(1300, 560), Vector2(1000, 566)],
	[Vector2(600, 760), Vector2(330, 900)], [Vector2(330, 900), Vector2(600, 760)], [Vector2(700, 660), Vector2(700, 320)],
]
const STILL := 1.5
const WALK := 2.5

const MARKER := "/sdcard/Android/data/io.github.crazybio.hollowkin/files/bench"

const FARM := preload("res://game/farm.gd")
const KINDLE := preload("res://game/kindle.gd")

var game: Node
var _delta := 0.0
var _clock := 0
var _wrong := [] # frames for which Godot's delta is far from the clock
var _began := 0 # when this frame started, to see how long it is busy without the waiting for the screen
var _busy := 0.0


static func wanted() -> bool:
	return "--bench" in OS.get_cmdline_user_args() or "--bench=play" in OS.get_cmdline_user_args() or "--bench=intro" in OS.get_cmdline_user_args() or (OS.has_feature("android") and FileAccess.file_exists(MARKER))


static func watching() -> bool:
	return OS.has_feature("android") and FileAccess.file_exists(MARKER) and FileAccess.get_file_as_string(MARKER).strip_edges() == "watch"


class Watcher extends Node:
	var game: Node
	var _last := 0
	var _was := Vector2.ZERO
	var _step := Vector2.ZERO

	func _init(whose: Node) -> void:
		game = whose
		print("WATCH on")

	func _process(_delta: float) -> void:
		var clock := Time.get_ticks_usec()
		var took := (clock - _last) / 1000.0
		_last = clock
		if game.state != game.Mode.HOLLOW:
			return
		var at: Vector2 = game.top._hollow._camera
		var step := at - _was
		var jerk := step.distance_to(_step)
		_was = at
		_step = step
		if game.mode_time > 4 and (took > 21 or jerk > 0.6):
			print("WATCH %.1f s: %.0f ms, jerk %.2f, at %s, stick %s, menu '%s', busy '%s'" % [game.mode_time, took, jerk, game.hollow.at.round(),
				Input.get_vector("move_left", "move_right", "move_up", "move_down", 0.3).snappedf(0.01), game.menu_box.open, game.camp.searching])


func _process(delta: float) -> void:
	_delta = delta
	var clock := Time.get_ticks_usec()
	var took := (clock - _clock) / 1000.0
	_clock = clock
	if absf(delta * 1000 - took) > 6:
		_wrong.append("%.1f for %.1f" % [delta * 1000, took])


func _ready() -> void:
	game.save_path = "user://bench.json"
	game.save = game.SAVE.fresh()
	game.naming.text = "Bench"
	game.save.name = "Bench"
	get_tree().process_frame.connect(func() -> void: _began = Time.get_ticks_usec())
	RenderingServer.frame_post_draw.connect(func() -> void: _busy = (Time.get_ticks_usec() - _began) / 1000.0)
	if "--bench=play" in OS.get_cmdline_user_args() or FileAccess.get_file_as_string(MARKER).strip_edges() == "play":
		await play()
		return
	if "--bench=intro" in OS.get_cmdline_user_args() or FileAccess.get_file_as_string(MARKER).strip_edges() == "intro":
		await intro()
		return
	await get_tree().create_timer(3).timeout
	game.enter_hollow()
	game.friend.join(game.hollow.at)
	await get_tree().create_timer(4).timeout
	for view: Viewport in [game.top_viewport, game.bottom_viewport]:
		RenderingServer.viewport_set_measure_render_time(view.get_viewport_rid(), true)
	print("BENCH start, screen at %.0f Hz" % DisplayServer.screen_get_refresh_rate())
	for run: Array in RUNS:
		game.hollow.at = game.KINDLE.keep_off(run[0])
		await _watch("still", STILL)
		game.hollow.goal = run[1]
		await _watch("walk ", WALK)
	# The same with the stick, pushed over a few frames like a thumb does.
	for way: String in ["move_left", "move_right", "move_up", "move_down"]:
		game.hollow.at = game.KINDLE.keep_off(Vector2(860, 585))
		game.hollow.goal = null
		await _watch("still", STILL)
		_push(way)
		await _watch("stick", 1.5)
		Input.action_release(way)
	# Turning over and over, with the stick through the middle.
	game.hollow.at = game.KINDLE.keep_off(Vector2(700, 660))
	_turn()
	await _watch("turns", 6.0)
	# The same with real button and stick events, diagonals too, through the trees.
	for place: Vector2 in [Vector2(700, 660), Vector2(420, 800)]:
		game.hollow.at = game.KINDLE.keep_off(place)
		await get_tree().create_timer(0.5).timeout
		_dpad()
		await _watch("d-pad", 6.0)
		game.hollow.at = game.KINDLE.keep_off(place)
		await get_tree().create_timer(0.5).timeout
		_roll()
		await _watch("stick round", 6.0)
	print("BENCH done")
	get_tree().quit()


func _turn() -> void:
	for way: String in ["move_right", "move_left", "move_up", "move_down", "move_right", "move_up", "move_left", "move_down", "move_up", "move_right", "move_down", "move_left"]:
		Input.action_press(way, 1.0)
		await get_tree().create_timer(0.42).timeout
		Input.action_release(way)
		for i in 3:
			await get_tree().process_frame


func _dpad() -> void:
	var held := []
	for want: Array in [[14], [14, 12], [12], [12, 13], [13], [13, 11], [11], [11, 14], [14, 12], [13, 11], [12, 13], [11, 14], [14, 12], [13]]:
		for button: int in [11, 12, 13, 14]:
			if (button in want) != (button in held):
				var event := InputEventJoypadButton.new()
				event.button_index = button
				event.pressed = button in want
				Input.parse_input_event(event)
				await get_tree().process_frame # two thumbs' worth of buttons never change at once
		held = want
		await get_tree().create_timer(0.36).timeout
	for button: int in held:
		var event := InputEventJoypadButton.new()
		event.button_index = button
		Input.parse_input_event(event)


## A stick sends many events a frame, and is never quite still.
func _roll() -> void:
	for i in 330:
		var way := Vector2.from_angle(i * 0.05 if i < 160 else (i / 40) * PI / 4 * 3 + randf_range(-0.08, 0.08))
		for k in 8:
			for axis in 2:
				var event := InputEventJoypadMotion.new()
				event.axis = axis
				event.axis_value = way[axis] + randf_range(-0.02, 0.02)
				Input.parse_input_event(event)
		await get_tree().process_frame
	for axis in 2:
		var event := InputEventJoypadMotion.new()
		event.axis = axis
		Input.parse_input_event(event)


func _push(way: String) -> void:
	for strength: float in [0.2, 0.45, 0.7, 0.9, 1.0]:
		Input.action_press(way, strength)
		await get_tree().process_frame


func _watch(what: String, seconds: float) -> void:
	var times := PackedFloat32Array()
	var parts := {"busy": [], "work": [], "top cpu": [], "top gpu": [], "bottom cpu": [], "bottom gpu": [], "delta off": []}
	var steps := []
	_wrong.clear()
	var step_was := Vector2.ZERO
	var jerk := 0.0 # the biggest change of speed of the camera from one frame to the next
	var camera_was: Vector2 = game.top._hollow._camera
	var was: Vector2 = game.hollow.at
	var slow := []
	var start := Time.get_ticks_usec()
	var last := start
	while Time.get_ticks_usec() - start < seconds * 1000000:
		await get_tree().process_frame
		var now := Time.get_ticks_usec()
		var took := (now - last) / 1000.0
		last = now
		times.append(took)
		var top: RID = game.top_viewport.get_viewport_rid()
		var bottom: RID = game.bottom_viewport.get_viewport_rid()
		parts.busy.append(_busy)
		parts.work.append(Performance.get_monitor(Performance.TIME_PROCESS) * 1000)
		parts["top cpu"].append(RenderingServer.viewport_get_measured_render_time_cpu(top))
		parts["top gpu"].append(RenderingServer.viewport_get_measured_render_time_gpu(top))
		parts["bottom cpu"].append(RenderingServer.viewport_get_measured_render_time_cpu(bottom))
		parts["bottom gpu"].append(RenderingServer.viewport_get_measured_render_time_gpu(bottom))
		parts["delta off"].append(absf(_delta * 1000 - 1000 / DisplayServer.screen_get_refresh_rate()))
		var step: float = game.hollow.at.distance_to(was)
		var camera: Vector2 = game.top._hollow._camera
		if times.size() > 1:
			jerk = maxf(jerk, (camera - camera_was).distance_to(step_was))
		step_was = camera - camera_was
		camera_was = camera
		was = game.hollow.at
		if step > 0:
			steps.append(step)
		if took > 21:
			slow.append("%.0f ms at %.2f s (busy %.1f, top %.1f)" % [took, (now - start) / 1000000.0, _busy, parts["top cpu"][-1]])
	var total := 0.0
	for t in times:
		total += t
	print("BENCH %s %d frames, %.1f ms each, slow: %s" % [what, times.size(), total / times.size(), slow])
	var words := []
	for part: String in parts:
		var sorted: Array = parts[part].duplicate()
		sorted.sort()
		words.append("%s %.1f/%.1f" % [part, sorted[sorted.size() / 2], sorted[-1]])
	if not steps.is_empty(): # how far you move each frame: uneven steps look like stutter even at 60 frames a second
		words.append("first steps %s" % [steps.slice(0, 8).map(func(x: float) -> String: return "%.2f" % x)])
		steps.sort()
		words.append("step %.2f to %.2f, jerk %.2f" % [steps[0], steps[-1], jerk])
	if not _wrong.is_empty():
		words.append("Godot's delta wrong: %s" % [_wrong])
	print("BENCH    middle/worst ms: ", ", ".join(words))


func intro() -> void:
	await get_tree().create_timer(3).timeout
	await _watch("title", 2.0)
	game.story.index = 0
	game.story.t = 0.0
	game._go(game.Mode.PLAY)
	print("BENCH start")
	for scene: Dictionary in game.story.SCENES.slice(0, -1):
		await _watch(scene.key, scene.length)
	print("BENCH done")
	get_tree().quit()


## Everything there is to do, one after the other, in a hollow where all is built.
## The last wave of the Mossy Cave, and every attack that has its own animation, one after another.
func _horde() -> void:
	game.menu_box.close()
	game.enter_dungeon(4)
	await _watch("wave 1   ", 3.0)
	game.dungeon.wave = 14
	_strikes()
	await _watch("wave 14  ", 8.0)
	await _watch("attacks  ", 8.0)
	game.dungeon.over = "home"
	await _watch("home     ", 1.5)


func _strikes() -> void:
	var art: GDScript = load("res://game/move_art.gd")
	var all: Array = art.MORE.keys() + art.FLYING.keys() + art.BODY.keys()
	for move: String in range(0, all.size(), 7).map(func(i: int) -> String: return all[i]): # some of each kind
		var d: RefCounted = game.dungeon
		if d == null or d.over != "":
			return
		d.you.hp = d.you.most
		d.keys[0] = move
		d.rests[0] = 0.0
		d.strike(0)
		await get_tree().create_timer(0.45).timeout


func play() -> void:
	game.save = game.SAVE.migrate({"version": 4, "name": "Bench", "birdhouse": true, "town": {"built": ["board", "pot"]}, "bowls": [{}, {}],
		"farm": {"roads": ["farm", "door", "lane", "mine"], "made": true, "house": true, "metres": 5, "paved": ["farm"], "flowers": range(10)}})
	KINDLE.load_spots(game.save)
	KINDLE.spots.home = KINDLE.SPOTS.home + Vector2(0, -18)
	KINDLE.store_spots(game.save)
	var land := FARM.new()
	land.load_from(game.save)
	land.surface.lane = "wood"
	for i in land.plots.size():
		land.plant(i, ["oran", "cheri", "lum"][i % 3] if land.is_tree(i) else "wheat")
		land.plots[i].stage = i % 3
	land.assign(0, [1])
	land.assign(1, [7])
	land.store_in(game.save)
	game.save.bag = {"oran": 9, "cheri": 9, "lum": 9, "stick": 400, "log": 200, "stone": 400, "oran_seed": 3}
	game.save.sticks = 5
	game.save.bowls = [{"food": "oran", "meal": 3, "honey": 3}, {"food": "lum", "meal": 2, "honey": 0}]
	game.save.friends = [133, 252, 4, 7, 152, 393, 255, 387, 155, 16, 163, 396]
	game.save.birdhouse = true
	game.save.birds = [16, 163]
	game.save.town = {"built": ["board", "pot"]}
	await get_tree().create_timer(3).timeout
	var from := Time.get_ticks_usec()
	game.enter_hollow()
	print("BENCH going in takes %.0f ms" % ((Time.get_ticks_usec() - from) / 1000.0))
	await get_tree().create_timer(4).timeout
	for view: Viewport in [game.top_viewport, game.bottom_viewport]:
		RenderingServer.viewport_set_measure_render_time(view.get_viewport_rid(), true)
	print("BENCH start")
	var tree: Dictionary = KINDLE.trees_near(Vector2(420, 800))[0]
	var some := func(many: int) -> void:
		var left := many
		for x in range(860, 1300, 48):
			for y: int in [545, 700, 755, 850, 990]:
				if left > 0 and game.farm.no_torch(Vector2(x, y)) == "":
					game.farm.put_torch(Vector2(x, y), game.camp)
					left -= 1
	for one: Array in [
		["berries  ", Vector2(900, 562), func() -> void: game.act(), 0.8],
		["bag      ", null, func() -> void: game.open_bag(), 0.6],
		["next tab ", null, func() -> void: game.menu_box.turn(1), 0.6],
		["party    ", null, func() -> void: game.open_party(), 1.2],
		["build    ", null, func() -> void: game.open_build(), 0.6],
		["torch    ", null, func() -> void: some.call(1), 0.6],
		["nine more", null, func() -> void: some.call(9), 0.6],
		["take one ", null, func() -> void: game.farm.take_torch(0, game.camp), 0.6],
		["skills   ", null, func() -> void: game.open_skills(), 0.6],
		["close    ", null, func() -> void: game.menu_box.close(), 0.6],
		["board    ", KINDLE.SPOTS.board + Vector2(0, 22), func() -> void: game.act(), 1.0],
		["a note   ", null, func() -> void: game.use_chosen(), 0.6],
		["cooking  ", KINDLE.SPOTS.pot + Vector2(6, 18), func() -> void: game.menu_box.close(); game._work("cook", "stew"), 7.0],
		["cutting  ", tree.at + Vector2(0, 16), func() -> void: game.cut(), 5.0],
		["it falls ", null, func() -> void: pass, 2.0],
		["visitor  ", Vector2(740, 640), func() -> void: game.lures[0]._appear(258), 3.5],
		["birds fly", null, func() -> void: game.birds.flock.map(func(b: Dictionary) -> void: b.time = 99.0), 4.0],
		["save     ", null, func() -> void: game.keep(), 0.6],
		["main road", Vector2(850, 585), func() -> void: some.call(30); game.hollow.goal = Vector2(1300, 560), 3.6],
		["farm road", KINDLE.road_line("farm")[2], func() -> void: game.hollow.goal = Vector2(1290, 778), 3.2],
		["lane     ", KINDLE.road_line("lane")[7], func() -> void: game.hollow.goal = Vector2(1310, 1010), 2.4],
		["farm     ", Vector2(1190, 960), func() -> void: pass, 2.0],
		["tent     ", Vector2(1270, 480), func() -> void: game.home.stage = 1; game.farm.version += 1, 1.5],
		["draw road", null, func() -> void: game.start_tool("road"), 0.8],
		["a stroke ", null, func() -> void: game.farm.add_plan("road", KINDLE.bend([Vector2(1250, 560), Vector2(1240, 640), Vector2(1180, 700), Vector2(1060, 690)])), 1.0],
		["build it ", null, func() -> void: game.leave_tool(); game.farm.build_roads(), 2.0],
		["lay wood ", null, func() -> void: game.farm.lay("road1", "wood", game.camp), 2.0],
		["lay stone", null, func() -> void: game.farm.lay("road1", "stone", game.camp), 2.0],
		["a fence  ", null, func() -> void: game.farm.plans.fence = [KINDLE.bend([Vector2(1000, 660), Vector2(1100, 670), Vector2(1200, 650)])]; game.farm.build_fence(game.camp), 1.5],
		["the book ", null, func() -> void: game.menu_box.show("book"), 1.0],
		["a page   ", null, func() -> void: game.menu_box.turn(1), 1.0],
		["close it ", null, func() -> void: game.menu_box.close(), 0.6],
		["move it  ", null, func() -> void: game.start_tool("move"); game._grab("house"), 1.0],
		["put down ", null, func() -> void: game.aim += Vector2(0, 2); game.LAYOUT.move("house", game.aim, game.farm); game.tool = "", 1.5],
		["design   ", null, func() -> void: game.start_design("house"), 1.0],
		["next one ", null, func() -> void: game.next_design(), 1.0],
		["choose it", null, func() -> void: game.take_design(); game.tool = "", 1.5],
		["sleep    ", null, func() -> void: game.asleep = 0.0; game._sleep_left = 360.0, 6.0],
		["mountain ", Vector2(700, 230), func() -> void: game.hollow.goal = Vector2(700, 420), 2.0],
		["visitors ", Vector2(1125, 760), func() -> void: game.wilds.map(func(x: RefCounted) -> void: x.appear(x.KINDS[x.kind][0])), 3.0],
		["crack    ", Vector2(700, 190), func() -> void: game.mine.open = true; game.cave = game.CAVE.new(); game._go(game.Mode.CAVE), 13.0],
		["cave     ", null, func() -> void: pass, 14.0],
		["found it ", null, func() -> void: pass, 14.0],
		["pokedex  ", Vector2(700, 300), func() -> void: game.open_dex(), 1.5],
		["page down", null, func() -> void: game.menu_box.cursor = 40; game.menu_box.first_row = 4, 1.0],
	]:
		if one[1] != null:
			game.hollow.at = KINDLE.keep_off(one[1])
			game.hollow.goal = null
			await get_tree().create_timer(0.7).timeout
		one[2].call()
		await _watch(one[0], one[3])
	await _horde()
	print("BENCH done")
	get_tree().quit()
