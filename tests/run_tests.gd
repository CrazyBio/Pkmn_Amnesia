extends SceneTree
## godot --headless --path . -s tests/run_tests.gd

const STORY := preload("res://game/story.gd")
const NAMING := preload("res://game/name_entry.gd")
const KINDLE := preload("res://game/kindle.gd")
const FRIEND := preload("res://game/friend.gd")
const CAMP := preload("res://game/camp.gd")
const LURE := preload("res://game/lure.gd")
const FARM := preload("res://game/farm.gd")
const EVEN_TIME := preload("res://game/even_time.gd")
const KINDLE_VIEW := preload("res://game/kindle_view.gd")
const MENU := preload("res://game/menu.gd")
const SOUND := preload("res://game/sound.gd")
const BIRDS := preload("res://game/birds.gd")
const TRAINER := preload("res://game/trainer.gd")
const WALKER := preload("res://game/walker.gd")
const SAVE := preload("res://game/save.gd")
const RAND := preload("res://game/rand.gd")
const PEN := preload("res://game/pen.gd")
const PACKS := preload("res://shell/packs.gd")
const SKILLS := preload("res://game/skills.gd")
const SKY := preload("res://game/sky.gd")
const HOME := preload("res://game/home.gd")
const MINE := preload("res://game/mine.gd")
const WILD := preload("res://game/wild.gd")
const CAVE := preload("res://game/cave.gd")
const TOWN := preload("res://game/town.gd")
const BOARD := preload("res://game/board.gd")
var failed := 0


func check(ok: bool, label: String) -> void:
	if not ok:
		failed += 1
		printerr("FAIL: ", label)


## All of it, or only the parts named after --, so parts can run side by side.
func _init() -> void:
	var parts := ["randomness", "cutscene", "naming", "land", "walking", "befriending", "searching", "crafting", "luring", "scavenging", "overlays", "clearing", "regrowing", "paving", "building", "torches", "growing", "helping",
		"saves", "packs", "drawing", "sprites", "walkers", "planted_feet", "even_time", "learning", "daylight", "own_house", "mining", "wild_ones", "old_farms", "notes", "cooking"]
	var only := OS.get_cmdline_user_args()
	for part: String in only if not only.is_empty() else PackedStringArray(parts):
		if part not in parts:
			check(false, "no such part: " + part)
			continue
		call(part)
	print("ALL TESTS PASSED" if failed == 0 else "%d FAILED" % failed)
	quit(1 if failed else 0)


## Values from the concept's own generator, run in a browser engine.
func randomness() -> void:
	var r := RAND.new(3)
	for want: float in EXPECTED_RANDOM:
		check(absf(r.next() - want) < 1e-9, "random numbers match the concept")


func cutscene() -> void:
	var s := STORY.new()
	var seen: Array[String] = []
	var seconds := 0.0
	while not s.wants_name() and seconds < 120:
		s.step(1 / 60.0)
		seconds += 1 / 60.0
		if s.caption() != "" and (seen.is_empty() or seen[-1] != s.caption()):
			seen.append(s.caption())
	check(seen.size() == 13, "all 13 lines show, got %d" % seen.size())
	check(absf(seconds - 60.6) < 0.5, "about a minute, got %.1f" % seconds)
	s = STORY.new()
	var presses := 0
	while s.caption() != "Your name is..." and presses < 50:
		s.next_line()
		s.step(0.01)
		presses += 1
	check(presses < 20, "skipping line by line reaches the name")
	s = STORY.new()
	s.skip_to_name()
	s.step(1.3)
	check(s.wants_name(), "skip goes to the keyboard")


func naming() -> void:
	var n := NAMING.new()
	check(not n.press("ok"), "an empty name is refused")
	n.press(" ")
	check(n.text == "", "no leading space")
	for c in "ANNA-LOUISE O'NEIL":
		n.press(c)
	check(n.text == "Anna-Louise ", "capitals and 12 letters at most, got '%s'" % n.text)
	check(n.press("ok") and n.text == "Anna-Louise", "trailing space goes")
	n.press("del")
	check(n.text == "Anna-Louis", "delete")
	check(n.key_at(n.keys[27].box.get_center()) == "'", "touch finds its key")
	# Every key can be reached with the d-pad.
	var reached := {}
	var queue := [0]
	while not queue.is_empty():
		var from: int = queue.pop_back()
		if reached.has(from):
			continue
		reached[from] = true
		for dir: Vector2 in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
			n.cursor = from
			n.show_cursor = true
			n.move(dir)
			queue.append(n.cursor)
	check(reached.size() == n.keys.size(), "d-pad reaches %d of %d keys" % [reached.size(), n.keys.size()])
	for key in n.keys:
		check(Rect2(0, 0, 412, 360).encloses(key.box), "key %s is on the screen" % key.label)


func land() -> void:
	var trees := KINDLE.trees()
	print("%d trees" % trees.size())
	check(trees.size() > 180, "a forest grows, %d trees" % trees.size())
	for t in trees:
		check(not KINDLE.on_soil(t.at, 20), "no tree on the road")
	for b: Dictionary in KINDLE.BUSHES:
		check(KINDLE.road_gap(b.at) < 75 and not KINDLE.on_soil(b.at, 8), "the %s bush is beside the road, %.0f" % [b.id, KINDLE.road_gap(b.at)])
	check(KINDLE.depth(KINDLE.START) == 0 and KINDLE.depth(Vector2(1100, KINDLE.road_y(1100))) == 0, "no forest at the fire or on the road")
	check(KINDLE.depth(Vector2(200, 200)) == 1.0, "deep forest in the corner")
	var last := 2.0
	for i in 40: # from the water back to the fire
		var level := SOUND.river_level(Vector2(KINDLE.ROAD_END - i * 15, 560))
		check(level < last or level == 0, "the river gets quieter all the way")
		last = level
	check(SOUND.river_level(Vector2(KINDLE.ROAD_END, 560)) > 0.9 and SOUND.river_level(KINDLE.START) == 0, "loud at the water, silent at the fire")
	var sound := SOUND.new()
	var moving := 0
	for i in 60 * 3600:
		moving += int(sound.leaves_move(1 / 60.0))
	print("leaves move %.1f%% of an hour" % (moving / 2160.0))
	check(absf(moving / 216000.0 - 0.4) < 0.02, "leaves move 40 percent of the time")
	sound.free()


func walking() -> void:
	# Straight along the road to the river and back.
	var k := KINDLE.new()
	k.at = KINDLE.CENTRE + Vector2(60, 0)
	k.dice.seed = 1
	for x in range(780, 1330, 30):
		k.goal = Vector2(x, KINDLE.road_y(x))
		for i in 200:
			k.walk(Vector2.ZERO, 1 / 60.0)
			check(not k.snapped, "no twigs on the road")
			if k.goal == null:
				break
	check(CAMP.new().action(k.at, false).get("where", "") == "river", "the road ends where you can search the river, gap %.0f" % KINDLE.river_gap(k.at))
	# Setting off: a little faster every frame, at full speed within a fifth of a second.
	k.at = KINDLE.CENTRE + Vector2(-60, 50) # all of it on soil
	k.goal = null
	for i in 10:
		k.walk(Vector2.ZERO, 1 / 60.0)
	var last := 0.0
	var top := 0
	for i in 20:
		var from := k.at
		k.walk(Vector2.RIGHT, 1 / 60.0)
		var step := k.at.distance_to(from)
		check(step >= last - 0.001 and step - last < 0.3, "no jerk at step %d, from %.2f to %.2f" % [i, last, step])
		if top == 0 and step > KINDLE.SPEED / 60 * 0.99:
			top = i + 1
		last = step
	check(top > 5 and top < 12, "full speed after %d frames" % top)
	# Changing direction, with the stick passing through the middle: you never stop, and the camera never jerks.
	for turn: Array in [[Vector2.RIGHT, Vector2.LEFT], [Vector2.RIGHT, Vector2.UP], [Vector2.DOWN, Vector2.LEFT], [Vector2(1, 1), Vector2(1, -1)], [Vector2(1, 1), Vector2(-1, -1)], [Vector2.UP, Vector2.DOWN]]:
		for gap in [0, 1, 3]:
			k = KINDLE.new()
			k.at = KINDLE.CENTRE + Vector2(0, 95)
			var camera := [k.at, Vector2.ZERO]
			var was := Vector2.ZERO
			var worst := 0.0
			var slowest := INF
			for i in 70:
				var from := k.at
				k.walk(turn[0] if i < 25 else Vector2.ZERO if i < 25 + gap else turn[1], 1 / 60.0)
				var seen: Vector2 = camera[0]
				camera = KINDLE_VIEW.follow(camera[0], camera[1], k.at, 1 / 60.0)
				worst = maxf(worst, (camera[0] - seen).distance_to(was))
				was = camera[0] - seen
				if i > 20:
					slowest = minf(slowest, k.at.distance_to(from))
			check(worst < 0.35, "from %s to %s with %d frames between: a jerk of %.2f" % [turn[0], turn[1], gap, worst])
			check(slowest > 0.7 * KINDLE.ON_GRASS, "from %s to %s you keep going, slowest %.2f" % [turn[0], turn[1], slowest])
			check(k.heading.dot((turn[1] * Vector2(1, 0.86)).normalized()) > 0.99, "and you look where you go")
	# Brushing past a trunk hardly slows you down; straight at it, you stop.
	var trunk: Dictionary = KINDLE.trees().filter(func(t: Dictionary) -> bool: return KINDLE.trees_near(t.at).all(func(o: Dictionary) -> bool: return o == t or o.at.distance_to(t.at) > 90) and t.at.y > 200 and t.at.y < 900 and KINDLE.river_gap(t.at) > 200)[0]
	for aside: float in [0.0, 7.0]:
		k = KINDLE.new()
		k.at = trunk.at + Vector2(-40, aside)
		var slowest := INF
		for i in 45:
			var from := k.at
			k.walk(Vector2.RIGHT, 1 / 60.0)
			if i > 11:
				slowest = minf(slowest, k.at.distance_to(from))
		check(slowest > 0.9 if aside > 0 else slowest < 0.1, "%.0f beside a trunk the slowest step is %.2f" % [aside, slowest])
	# Letting go: standing within a tenth of a second.
	k.walk(Vector2.ZERO, 1 / 60.0)
	for i in 7:
		k.walk(Vector2.ZERO, 1 / 60.0)
	var stood := k.at
	k.walk(Vector2.ZERO, 1 / 60.0)
	check(k.at == stood, "you stop when you let go")
	# Wander at random: never inside a thing, never in the river, and now and then a twig.
	seed(5)
	var snaps := 0
	var far := 0.0
	for start: Vector2 in [KINDLE.START, Vector2(300, 300), Vector2(1100, 850), Vector2(1000, 200)]:
		var w := KINDLE.new()
		w.dice.seed = 3
		w.at = KINDLE.keep_off(start)
		var way := Vector2.RIGHT
		for step in 9000:
			if step % 50 == 0:
				way = Vector2.from_angle(randf() * TAU)
			var before := w.at
			w.walk(way, 1 / 60.0)
			if not KINDLE.on_soil(w.at):
				far += w.at.distance_to(before)
			snaps += int(w.snapped)
			if KINDLE.river_gap(w.at) <= 0 or w.at.x < 30 or w.at.y < 60 or w.at.y > KINDLE.SIZE.y:
				check(false, "left the world at %s" % w.at)
				return
			for t: Dictionary in KINDLE.trees_near(w.at):
				if ((w.at - t.at) / Vector2(KINDLE.TRUNK, KINDLE.TRUNK * 0.62) / t.size).length() < 0.9:
					check(false, "walked into a tree at %s" % t.at)
					return
	print("%d twigs in %.0f steps' worth of forest, one every %.1f s" % [snaps, far / 28, far / KINDLE.SPEED / maxi(snaps, 1)])
	check(snaps > 5 and far / snaps > 250, "sometimes a twig snaps, not all the time")


## Steps until the phase comes up. Returns the seconds it took, or -1 after a minute.
func wait_for(f: FRIEND, phase: int, player: Vector2, walking := false) -> float:
	for i in 3600:
		if f.phase == phase:
			return i / 60.0
		f.step(1 / 60.0, player, walking)
	return -1.0


func befriending() -> void:
	# The way it is meant to go: wait, put berries down, keep still.
	var f := FRIEND.new()
	check(not f.wants_berries(), "no berries needed before anyone is there")
	check(wait_for(f, FRIEND.Phase.WATCHING, KINDLE.START) > 0, "it comes to the edge of the light")
	check(f.wants_berries(), "it is hungry")
	f.feed(KINDLE.START)
	check(f.berries != null and not f.wants_berries(), "berries are on the ground")
	var took := wait_for(f, FRIEND.Phase.FRIEND, KINDLE.START)
	check(took > 6 and took < 30, "keeping still makes a friend, took %.1f s" % took)
	check(f.line() != "" and f.berries == null, "it has eaten, and there are words for it")
	# It keeps up through the forest.
	var k := KINDLE.new()
	for spot: Vector2 in [Vector2(900, 580), Vector2(1200, 540), Vector2(1100, 800), Vector2(600, 850), Vector2(300, 500), Vector2(500, 250), KINDLE.START]:
		k.goal = spot
		for s in 1500:
			k.walk(Vector2.ZERO, 1 / 60.0)
			f.step(1 / 60.0, k.at, k.walking)
		check(f.at.distance_to(k.at) < 70, "it follows towards %s, %.0f away" % [spot, f.at.distance_to(k.at)])
	# Walking around it scares it off, it returns, and the berries are still there.
	for off: Vector2 in [Vector2(-44, 34), Vector2(0, 80), Vector2(60, -20), Vector2(0, -70), Vector2(-60, -40)]:
		var spot := KINDLE.CENTRE + off
		f = FRIEND.new()
		wait_for(f, FRIEND.Phase.WATCHING, KINDLE.START)
		f.feed(spot)
		check(wait_for(f, FRIEND.Phase.CREEPING, spot) >= 0, "it goes for the berries")
		check(wait_for(f, FRIEND.Phase.FLEEING, spot, true) >= 0, "walking near it scares it")
		check(f.berries != null, "the berries stay")
		check(wait_for(f, FRIEND.Phase.FRIEND, spot) > 0, "it comes back and can still be befriended at %s" % spot)
	f = FRIEND.new()
	f.join(KINDLE.START)
	check(f.phase == FRIEND.Phase.FRIEND and f.shown() == 1.0, "a friend is there from the start")


func searching() -> void:
	var c := CAMP.new()
	c.dice.seed = 11
	c.search("river")
	for i in 594:
		c.step(1 / 60.0, false)
	check(c.searching != "", "still searching after 9.9 seconds")
	for i in 8:
		c.step(1 / 60.0, false)
	check(c.searching == "river" and c.search_time < 0.1, "after 10 seconds the next search begins by itself")
	for n in 7: # each helper saves a second, wherever it helps
		c.helpers = {"river": n, "woods": 0}
		c.search("river")
		var took := 0.0
		var words := ""
		while words == "":
			words = c.step(1 / 60.0, false)
			took += 1 / 60.0
		check(absf(took - (10 - n)) < 0.1, "%d water Pokémon: %.1f seconds" % [n, took])
		check(c.time_for("woods") == 10 and c.time_for("tree") == 10, "but not among the trees")
	c.helpers = {"woods": 40}
	check(c.time_for("woods") == CAMP.QUICKEST, "never less than a second")
	c.helpers = {"woods": 2}
	c.faster = 0.5
	check(c.time_for("woods") == 4.0 and c.time_for("cut") == 5.0, "half the time with skill, but only for a search")
	c.faster = 0.0
	c.search("cut")
	c.step(5.1, false)
	check(c.searching == "" and c.finished == "cut", "other work is done once")
	c.search("tree")
	c.step(1.0, true)
	check(c.searching == "", "walking off stops the search")
	for where: String in ["river", "tree"]:
		var found := 0
		var logs := 0
		var amounts := {}
		for i in 20000:
			c.bag = {}
			var words := c._find(where)
			check(words != "", "it says what happened")
			if c.bag.is_empty():
				continue
			found += 1
			check(c.bag.size() == 1, "one kind of thing at a time")
			if c.count("log") > 0:
				logs += 1
				check(c.count("log") == 1 and where == "tree", "one log, from a tree")
			else:
				amounts[c.count("stone" if where == "river" else "stick")] = true
		print("%s: finds something %.1f%% of the time, a log in %.1f%% of those, amounts %s" % [where, found / 200.0, logs * 100.0 / found, amounts.keys()])
		check(absf(found / 20000.0 - 0.5) < 0.02, "half of the searches work")
		check(absf(logs / float(found) - (0.1 if where == "tree" else 0.0)) < 0.015, "one in ten finds at a tree is a log")
		var sorted := amounts.keys()
		sorted.sort()
		check(sorted == [1, 2, 3, 4, 5], "between 1 and 5")
	var deep := {}
	for i in 20000:
		c.bag = {}
		c._find("woods")
		for id: String in c.bag:
			deep[id] = deep.get(id, 0) + 1
	print("deep woods: %s in 20000" % deep)
	for want: Array in [["log", 0.1], ["stick", 0.4], ["flower", 0.05], ["wheat_seed", 0.05]]:
		check(absf(deep.get(want[0], 0) / 20000.0 - want[1]) < 0.015, "deep woods give a %s" % want[0])
	check(deep.size() == 4, "and nothing else")
	# Where the button shows.
	var tree: Dictionary = KINDLE.trees().filter(func(t: Dictionary) -> bool: return KINDLE.river_gap(t.at) > 200 and t.at.y > 200 and KINDLE.depth(t.at + Vector2(0, 16)) < CAMP.DEEP)[0]
	check(c.action(tree.at + Vector2(0, 16), false).get("where", "") == "tree", "search beside a tree")
	tree = KINDLE.trees().filter(func(t: Dictionary) -> bool: return KINDLE.river_gap(t.at) > 200 and KINDLE.depth(t.at) == 1.0)[0]
	check(c.action(tree.at + Vector2(0, 16), false).get("where", "") == "woods", "the deep woods are deep")
	check(c.action(Vector2(800, KINDLE.road_y(800)), false).is_empty(), "nothing to do on the open road")


func crafting() -> void:
	var c := CAMP.new()
	var fire := KINDLE.START
	for b: Dictionary in KINDLE.BUSHES:
		var what := c.action(b.at + Vector2(0, 30), false)
		check(what.get("bush", "") == b.id, "you can pick " + b.id)
		c.pick(b.id)
		check(c.count(b.id) == 3 and c.action(b.at + Vector2(0, 30), false).get("id", "") != "pick", "a picked bush is bare")
	for i in 61:
		c.step(1.0, false)
	check(c.bare.is_empty(), "the berries grow back")
	var seeds := 0
	var picker := CAMP.new()
	picker.dice.seed = 8
	for i in 20000:
		picker.pick("oran")
	seeds = picker.count("oran_seed")
	for i in 200:
		picker.pick("lum")
		picker.pick("cheri")
	check(picker.count("oran_seed") == seeds and picker.count("lum_seed") > 5 and picker.count("cheri_seed") > 5, "each bush has its own seeds")
	check(absf(seeds / 20000.0 - 0.1) < 0.01, "a seed in %.1f%% of the harvests" % (seeds / 200.0))
	picker.bag = {"log": 1, "stone": 4}
	check(picker.craft("plank")[0] and picker.bag == {"plank": 4} or picker.count("plank") == 4 and picker.count("log") == 0 and picker.count("stone") == 0, "1 log and 4 stones make 4 planks")
	picker.bag = {"log": 2}
	check(picker.craft("stick")[0] and picker.bag == {"log": 1, "stick": 20}, "1 log breaks into 20 sticks")
	check(not c.use("oran", fire)[0], "no berries without a bowl")
	check(not c.craft("bowl")[0], "a bowl isn't free")
	c.add("log", 1)
	c.add("stone", 1)
	check(not c.craft("bowl")[0] and c.count("log") == 1, "one stone is too few, and nothing is lost")
	c.add("stone", 2)
	check(c.craft("bowl")[0] and c.count("log") == 0 and c.count("stone") == 1 and c.count("bowl") == 1, "1 log and 2 stones make a bowl")
	c.add("log", 1)
	c.add("stone", 2)
	check(c.craft("bowl")[0] and c.count("bowl") == 2, "and a second one")
	c.add("log", 1)
	c.add("stone", 2)
	check(not c.craft("bowl")[0] and c.count("log") == 1, "a third bowl doesn't waste the log")
	check(not c.use("bowl", Vector2(1200, 540))[0], "the bowl belongs by the fire")
	check(c.action(KINDLE.BOWLS[0] + Vector2(0, 20), false).get("id", "") == "place", "the button puts the bowl down")
	check(c.use("bowl", fire)[0] and c.bowls[0].food == "empty", "the bowl is down")
	check(c.action(KINDLE.BOWLS[0] + Vector2(0, 20), false).get("id", "") == "fill", "the button fills it")
	check(c.use("cheri", fire)[0] and c.bowls[0].food == "cheri" and c.count("cheri") == 2, "a berry goes in")
	check(not c.use("lum", fire)[0] and c.count("lum") == 3, "one kind of berry at a time")
	c.add("cheri", 5)
	for i in 6:
		c.use("cheri", fire)
	check(c.bowls[0].meal == 5 and c.count("cheri") == 3, "five berries at most, and none wasted")
	check(c.action(KINDLE.BOWLS[1] + Vector2(0, -6), false).get("id", "") == "place" and c.use("bowl", fire)[0] and c.bowls.size() == 2, "the second bowl has its own place")
	check(not c.craft("bowl")[0], "two bowls are enough")
	check(c.use("lum", fire)[0] and c.bowls[1].food == "lum" and c.bowls[0].food == "cheri", "other berries go in the other bowl")
	check(not c.use("oran", fire)[0], "but not a third kind")
	check(c.action(KINDLE.BOWLS[1] + Vector2(0, -6), false).get("bowl", -1) == 1, "the button fills the nearest bowl")
	check(c.trust() == 0.0, "no sticks, no trust")
	c.add("stick", 9)
	for i in 7:
		c.use("stick", fire)
	check(c.sticks == 5 and c.count("stick") == 4 and is_equal_approx(c.trust(), 0.5), "five sticks at most, 50 percent")
	var save := SAVE.fresh()
	c.store_in(save)
	var back := CAMP.new()
	back.load_from(JSON.parse_string(JSON.stringify(save)))
	check(back.bag == c.bag and back.sticks == 5 and back.bowls[0].food == "cheri" and back.bowls[0].meal == 5 and back.bowls[1] == {"food": "lum", "meal": 1}, "all of it survives a save")


func luring() -> void:
	for berry: String in LURE.COMERS:
		for dex: int in LURE.COMERS[berry]:
			check(WALKER.has(dex) and LURE.NAMES.has(dex), "%d can walk and has a name" % dex)
	# How often someone comes, with a check every 15 seconds.
	var l := LURE.new()
	l.dice.seed = 4
	var c := CAMP.new()
	for berries in range(2, 6):
		var some := 0
		for i in 8000:
			c.bowls = [{"food": "oran", "meal": berries}] as Array[Dictionary]
			l.phase = LURE.Phase.NONE
			l.step(15.0, c, KINDLE.START)
			some += int(l.phase == LURE.Phase.COMING)
		print("%d berries: %.1f%%" % [berries, some / 80.0])
		check(absf(some / 8000.0 - (0.1 + berries * 0.1)) < 0.02, "%d berries" % berries)
	l = LURE.new()
	l.dice.seed = 4
	var came := 0
	var who := {}
	for i in 12000:
		c.bowls = [{"food": "oran", "meal": 1}] as Array[Dictionary]
		l.phase = LURE.Phase.NONE
		l.step(14.99, c, KINDLE.START)
		check(l.phase == LURE.Phase.NONE, "nobody comes before the 15 seconds are up")
		l.step(0.01, c, KINDLE.START)
		if l.phase == LURE.Phase.COMING:
			came += 1
			who[l.dex] = who.get(l.dex, 0) + 1
	print("someone comes in %.1f%% of the checks: %s" % [came / 120.0, who])
	check(absf(came / 12000.0 - 0.2) < 0.015, "a fifth of the checks bring someone")
	check(who.size() == 6 and who.keys().all(func(dex: int) -> bool: return dex in LURE.COMERS.oran), "all six water Pokémon, and only those")
	# Those you have don't come again.
	who.clear()
	l = LURE.new()
	l.dice.seed = 4
	for i in 4000:
		c.bowls = [{"food": "oran", "meal": 5}] as Array[Dictionary]
		l.phase = LURE.Phase.NONE
		l.step(15.0, c, KINDLE.START, [7, 133, 258, 515, 501])
		if l.phase == LURE.Phase.COMING:
			who[l.dex] = who.get(l.dex, 0) + 1
	check(who.size() == 2 and who.has(158) and who.has(393), "only the two you don't have come, got %s" % who)
	check(absf((who[158] + who[393]) / 4000.0 - 0.6) < 0.03, "and as often as before")
	for i in 400:
		l.phase = LURE.Phase.NONE
		l.step(15.0, c, KINDLE.START, [7, 158, 258, 393, 515, 501])
		check(l.phase == LURE.Phase.NONE, "nobody comes when you have them all")
	c.bowls = [{"food": "empty", "meal": 1}] as Array[Dictionary]
	l = LURE.new()
	for i in 4000:
		l.step(1.0, c, KINDLE.START)
	check(l.phase == LURE.Phase.NONE, "an empty bowl brings nobody")
	# How often one stays, for each number of sticks.
	for sticks in 6:
		c.sticks = sticks
		var stayed := 0
		for i in 6000:
			c.bowls = [{"food": "lum", "meal": 1}] as Array[Dictionary]
			l.phase = LURE.Phase.EATING
			l.time = 0.0
			var meal := l.step(4.0, c, KINDLE.START)
			check(meal != "" and c.bowls[0].food == "empty", "the meal is gone")
			stayed += int(meal == "caught")
		print("%d sticks: %.1f%% stay" % [sticks, stayed / 60.0])
		check(absf(stayed / 6000.0 - sticks * 0.1) < 0.025 and (sticks > 0 or stayed == 0), "%d sticks" % sticks)
	# Each bowl has its own visitors.
	c.bowls = [{"food": "empty", "meal": 0}, {"food": "lum", "meal": 3}] as Array[Dictionary]
	var second := LURE.new()
	second.which = 1
	second._appear(511)
	var ate := ""
	for i in 3000:
		if ate == "":
			ate = second.step(1 / 60.0, c, KINDLE.START)
	check(ate != "" and c.bowls[1].food == "empty" and second.at.distance_to(KINDLE.BOWLS[1]) < 24, "Pansage eats from the second bowl")
	# From every side they reach the bowl, eat, and are gone again.
	for i in 60:
		l = LURE.new()
		l.dice.seed = i
		c.bowls = [{"food": "cheri", "meal": 1}] as Array[Dictionary]
		c.sticks = i % 2 * 5
		l._appear(4)
		var time := 0.0
		var meals := 0
		while l.phase != LURE.Phase.NONE and time < 40:
			meals += int(l.step(1 / 60.0, c, KINDLE.START) != "")
			time += 1 / 60.0
		check(meals == 1 and time < 25, "visitor %d eats once and is done in %.0f s" % [i, time])


func scavenging() -> void:
	var c := CAMP.new()
	var b := BIRDS.new()
	c.bag = {"plank": 8, "stick": 4}
	check(b.needs(c, [133], KINDLE.START) != "", "building takes a Treecko or Chimchar")
	check(b.needs(c, [252], Vector2(1300, 560)) != "", "and you by the campfire")
	check(b.needs(c, [252], KINDLE.START) == "", "then it can be built")
	b.step(500, [16], c)
	check(b.flock.is_empty(), "no birdhouse, no scouting")
	b.build(c)
	check(b.built and c.count("plank") == 0 and c.count("stick") == 0, "it costs 8 planks and 4 sticks")
	check(b.needs(c, [252], KINDLE.START) != "", "without planks it can't")
	KINDLE.birdhouse = true
	for at: Vector2 in KINDLE.BOWLS + [KINDLE.BAG, KINDLE.START]:
		check(KINDLE.keep_off(at + Vector2(0, 22)).distance_to(at + Vector2(0, 22)) < 12, "the birdhouse leaves room at %s" % at)
	KINDLE.birdhouse = false
	b.dice.seed = 3
	c.bag = {}
	var trips := 0
	var empty := 0
	var jump := 0.0
	for i in 60 * 3600 * 2: # two hours, two birds, and one that is no bird
		var was := b.flock.map(func(x: Dictionary) -> Vector2: return x.at)
		var words := b.step(1 / 60.0, [133, 16, 163], c)
		for k in was.size():
			jump = maxf(jump, b.flock[k].at.distance_to(was[k]))
		if words != "":
			trips += 1
			empty += int(words.contains("nothing"))
	print("two birds, two hours: %d trips, %.0f%% empty, %s" % [trips, 100.0 * empty / trips, c.bag])
	check(b.flock.size() == 2, "only the birds fly")
	check(trips > 230 and trips < 300, "about once a minute each, got %d" % trips)
	check(absf(float(empty) / trips - 0.2) < 0.09, "a fifth brings nothing")
	check(c.count("stick") > trips * 0.5 and BIRDS.SEEDS.all(func(id: String) -> bool: return c.count(id) > 0), "sticks and every kind of seed")
	check(jump <= BIRDS.SPEED / 60 + 3.1, "they fly smoothly, worst step %.1f" % jump)
	b.step(0.1, [133, 16], c)
	check(b.flock.size() == 1, "one that leaves the party stops")
	# Wheat brings the birds.
	c.bag = {"wheat": 2}
	check(c.any_food() and c.any_berry() == "", "wheat is food, not a berry")
	c.bowls = [{"food": "empty", "meal": 0}] as Array[Dictionary]
	check(c.fill("wheat", 0)[0] and c.has_food(0) and c.count("wheat") == 1, "it goes in the bowl")
	var l := LURE.new()
	l.dice.seed = 4
	var who := {}
	for i in 3000:
		c.bowls = [{"food": "wheat", "meal": 5}] as Array[Dictionary]
		l.phase = LURE.Phase.NONE
		l.step(15.0, c, KINDLE.START)
		if l.phase == LURE.Phase.COMING:
			who[l.dex] = 1
	var came := who.keys()
	came.sort()
	check(came == [16, 21, 163, 276, 396, 519], "the six birds come for wheat, got %s" % [came])


func overlays() -> void:
	var m := MENU.new()
	var c := CAMP.new()
	for id: String in ["oran", "cheri", "lum", "stick", "stone"]:
		c.add(id, 2)
	m.show_bag(false)
	check(m.tabs() == ["Food", "Crafting"] and m.entries(c, [], FARM.new()) == ["oran", "cheri", "lum"], "berries are in the Food tab")
	m.turn(1)
	check(m.entries(c, [], FARM.new()) == ["stick", "stone"], "sticks and stones are in the Crafting tab")
	m.show_bag(true, 2)
	check(m.entries(c, [], FARM.new()) == ["make_bowl", "make_torch", "make_plank", "make_scarecrow", "make_stick"], "the bag by the fire can craft")
	# The D-pad reaches the tabs and every cell, and the chosen one is always on show.
	m.show("party")
	var party := range(1, 24)
	for i in 30:
		m.move(Vector2.RIGHT, party.size())
		check(m.cursor / 4 - m.first_row in [0, 1], "the chosen one is on show")
	check(m.cursor == 22, "right goes to the last")
	for i in 9:
		m.move(Vector2.UP, party.size())
	check(m.cursor < 4 and m.first_row == 0 and not m.on_tabs, "up goes back to the first row")
	m.show_bag(false)
	m.move(Vector2.UP, 3)
	check(m.on_tabs, "up from the top row goes to the tabs")
	m.move(Vector2.RIGHT, 3)
	check(m.tab == 1 and m.on_tabs, "right goes to the next tab")
	m.move(Vector2.DOWN, 2)
	check(not m.on_tabs, "down goes back to the things")
	check(m.hit(MENU.CROSS.get_center(), 3)[0] == "close" and m.hit(Vector2(5, 340), 3)[0] == "close", "the cross and outside both close")
	check(m.hit(MENU.cell_box(1).get_center(), 3) == ["cell", 1] and m.hit(MENU.cell_box(5).get_center(), 3)[0] == "", "touch finds the things")
	check(Rect2(0, 0, 412, 360).encloses(MENU.PANEL) and MENU.PANEL.encloses(MENU.USE) and MENU.PANEL.encloses(MENU.cell_box(7)), "it all fits")


func clearing() -> void:
	var f := FARM.new()
	f.load_from(SAVE.fresh())
	check(f.projects() == ["farm", "area", "mine"], "first the road and the farm, got %s" % [f.projects()])
	for id: String in ["farm", "area", "lane"]:
		print("%s: %d trees in the way" % [id, f.in_way(id).size()])
	print("mine: %d trees in the way" % f.in_way("mine").size())
	for i in f.plots.size():
		check((FARM.AREA if FARM.is_tree(i) else FARM.FIELD).has_point(FARM.place(i)), "plot %d is in its own part of the farm" % i)
		check(["farm", "door", "lane"].all(func(id: String) -> bool: return KINDLE.gap_to_road(id, FARM.place(i)) > KINDLE.NEW_ROAD_HALF + 8), "plot %d is not on a road" % i)
	check(FARM.HOUSE.y - 98 < KINDLE.road_y(FARM.HOUSE.x) + 30 and FARM.HOUSE.y - 98 > KINDLE.road_y(FARM.HOUSE.x) + 10, "the roof is just under the main road")
	check(f.in_way("farm").size() + f.in_way("area").size() > 3, "there is something to clear")
	for i in FARM.FLOWER_SPOTS.size():
		var spot: Dictionary = FARM.FLOWER_SPOTS[i]
		check(not KINDLE.on_first_soil(spot.at, 5), "flower %d is beside the road" % i)
		check(spot.road == "main" or not KINDLE.gap_to_road(spot.road, spot.at) < KINDLE.NEW_ROAD_HALF + 5, "flower %d is beside its road" % i)
		for b: Dictionary in KINDLE.BUSHES:
			check(b.at.distance_to(spot.at) > 30, "flower %d is not in a bush" % i)
		if spot.road == "main":
			for t: Dictionary in KINDLE.trees():
				check(t.at.distance_to(spot.at) > 24, "flower %d is not in a tree" % i)
	# Not before the road is there and all trees are gone.
	check(not f.confirm_area()[0], "no farm without a road")
	var before := KINDLE.trees().size()
	var all := {}
	for id: String in ["farm", "area", "lane"]:
		while not f.in_way(id).is_empty():
			var t: Dictionary = f.in_way(id)[0]
			all[KINDLE.key(t)] = true
			f.fell(t)
	check(KINDLE.trees().size() == before - all.size() and f.felled.size() == all.size(), "every tree falls once")
	check(not f.confirm_area()[0], "still no farm without a road")
	var grass_at := KINDLE.road_line("farm")[12]
	check(not KINDLE.on_soil(grass_at), "grass before the fire")
	f.burn("farm")
	check(KINDLE.on_soil(grass_at), "soil after it")
	check(f.confirm_area()[0] and f.made, "now it is a farm")
	f.burn("lane")
	f.house = true
	f.scarecrow = true
	f._tell_land()
	# You can walk from the main road to everything on it.
	var k := KINDLE.new()
	k.at = Vector2(930, KINDLE.road_y(930))
	var way := Array(KINDLE.road_line("farm")) + [Vector2(1125, 780)] + Array(KINDLE.road_line("door")) + [FARM.CRATE + Vector2(6, 18), Vector2(1125, 780), Vector2(950, 712)] + Array(KINDLE.road_line("lane"))
	for spot: Vector2 in way:
		k.goal = spot
		for i in 400:
			k.walk(Vector2.ZERO, 1 / 60.0)
			if k.goal == null:
				break
		check(k.at.distance_to(spot) < 12, "you can reach %s, got to %s" % [spot, k.at])
	for i in f.plots.size():
		check(FARM.place(i).distance_to(KINDLE.keep_off(FARM.place(i) + Vector2(0, 16))) < FARM.BED_REACH, "you can stand at plot %d" % i)
	# All of it is still there after a save, and gone in a new game.
	f.plant(2, "wheat")
	f.water(2)
	f.crate = {"lum": 4}
	f.flowers = [1, 4]
	f._hire(1)
	var save := SAVE.fresh()
	f.store_in(save)
	save = SAVE.migrate(JSON.parse_string(JSON.stringify(save)))
	FARM.new().load_from(SAVE.fresh())
	check(KINDLE.trees().size() == before and not KINDLE.on_soil(grass_at), "a new game has its forest back")
	var back := FARM.new()
	back.load_from(save)
	check(KINDLE.trees().size() == before - all.size() and back.house and back.scarecrow and back.roads == ["farm", "door", "lane"], "the land comes back")
	check(back.plots == f.plots and back.crate == {"lum": 4} and back.flowers == [1, 4] and back.hands[0].dex == 1, "and what grows on it")
	FARM.new().load_from(SAVE.fresh())


func paving() -> void:
	var f := FARM.new()
	f.load_from(SAVE.fresh())
	var c := CAMP.new()
	# How fast you go, a moment after setting off.
	var pace := func(from: Vector2, way: Vector2) -> float:
		var k := KINDLE.new()
		k.at = from
		for i in 20:
			k.walk(way, 1 / 60.0)
		var was := k.at
		k.walk(way, 1 / 60.0)
		return k.at.distance_to(was) * 60 / KINDLE.SPEED
	var road := Vector2(880, KINDLE.road_y(880))
	var grass := Vector2(600, 672)
	check(absf(pace.call(road, Vector2(1, -0.08)) - 1) < 0.02, "1.0 on dirt, got %.2f" % pace.call(road, Vector2(1, -0.08)))
	check(absf(pace.call(grass, Vector2.RIGHT) - 0.75) < 0.02, "0.75 on grass, got %.2f" % pace.call(grass, Vector2.RIGHT))
	check(f.to_pave() == ["pave_main"], "first there is only the main road, got %s" % [f.to_pave()])
	c.bag = {"stone": 10}
	check(not f.pave("main", c)[0] and c.count("stone") == 10, "too few stones, and nothing is lost")
	f.roads = ["farm", "door", "lane", "mine"]
	for id: String in ["main", "farm", "lane", "mine"]:
		print("paving %s: %d stones" % [id, FARM.pave_cost(id)])
		check(FARM.pave_cost(id) >= 20 and FARM.pave_cost(id) <= 120, "a fair price")
		c.bag = {"stone": FARM.pave_cost(id)}
		check(f.pave(id, c)[0] and c.bag.is_empty(), id + " can be paved")
	check(f.to_pave().is_empty() and "door" in f.paved, "then all of them are stone")
	check(absf(pace.call(road, Vector2(1, -0.08)) - 1.25) < 0.03, "1.25 on stone, got %.2f" % pace.call(road, Vector2(1, -0.08)))
	for id: String in KINDLE.ROADS:
		check(KINDLE.ground(KINDLE.road_line(id)[8]) == 1.25, "stone on " + id)
	check(KINDLE.ground(KINDLE.CENTRE + Vector2(0, 50)) == 1 and KINDLE.ground(grass) == 0.75, "the ring stays soil")
	# From stone onto the grass and back, the picture never jerks.
	var k := KINDLE.new()
	k.at = Vector2(860, KINDLE.road_y(860))
	var camera := [k.at, Vector2.ZERO]
	var was := Vector2.ZERO
	var worst := 0.0
	for i in 160:
		k.walk(Vector2(0.7, 1) if i < 80 else Vector2(0.7, -1), 1 / 60.0)
		var seen: Vector2 = camera[0]
		camera = KINDLE_VIEW.follow(camera[0], camera[1], k.at, 1 / 60.0)
		worst = maxf(worst, (camera[0] - seen).distance_to(was))
		was = camera[0] - seen
	check(worst < 0.35, "a jerk of %.2f" % worst)
	var save := SAVE.fresh()
	f.store_in(save)
	save = SAVE.migrate(JSON.parse_string(JSON.stringify(save)))
	FARM.new().load_from(SAVE.fresh())
	check(KINDLE.paved.is_empty(), "a new game has dirt roads")
	var back := FARM.new()
	back.load_from(save)
	check(back.paved == f.paved, "it is saved")
	FARM.new().load_from(SAVE.fresh())


func regrowing() -> void:
	var f := FARM.new()
	f.load_from(SAVE.fresh())
	var far := Vector2(60, 1000)
	var before := KINDLE.trees().size()
	var road: Array = f.in_way("farm")
	var other: Array = KINDLE.trees().filter(func(t: Dictionary) -> bool: return not ["farm", "area", "lane", "mine"].any(func(id: String) -> bool: return t in f.in_way(id)) and t.at.distance_to(far) > 200)
	for t: Dictionary in road:
		f.fell(t)
	f.burn("farm")
	var plain: Dictionary = other[0]
	var under: Dictionary = other[5]
	for t: Dictionary in [plain, under]:
		f.fell(t)
	f.torches.append(under.at + Vector2(6, 4))
	var pass_time := func(on: FARM, seconds: int, you: Vector2) -> void:
		for i in seconds:
			on.step(1.0, you)
	pass_time.call(f, 900, far)
	check(KINDLE.is_felled(plain), "not within a day")
	var save := SAVE.fresh()
	f.store_in(save)
	f = FARM.new()
	f.load_from(SAVE.migrate(JSON.parse_string(JSON.stringify(save))))
	pass_time.call(f, 100, plain.at + Vector2(0, 30))
	check(KINDLE.is_felled(plain), "not while you stand there")
	var seen := f.woods
	pass_time.call(f, 2, far)
	check(not KINDLE.is_felled(plain) and f.woods > seen, "after a day it is back, also when you saved in between")
	pass_time.call(f, 2000, far)
	check(KINDLE.is_felled(under) and road.all(func(t: Dictionary) -> bool: return KINDLE.is_felled(t)), "but not on a road or at a torch")
	f.torches.clear()
	pass_time.call(f, 1000, far)
	check(not KINDLE.is_felled(under) and KINDLE.trees().size() == before - road.size(), "without the torch there is room again")
	var lane: Array = f.in_way("lane")
	for t: Dictionary in lane:
		f.fell(t)
	f.point_out("lane")
	pass_time.call(f, 1100, far)
	check(f.in_way("lane").is_empty(), "a place you are clearing stays clear")
	f.point_out("lane")
	pass_time.call(f, 2, far)
	check(f.in_way("lane").size() == lane.size(), "until you drop the plan")
	FARM.new().load_from(SAVE.fresh())


func building() -> void:
	var f := FARM.new()
	var c := CAMP.new()
	f.made = true
	check(f.house_needs(c, [1, 4]) != "", "no builder, no house")
	c.add("plank", 23)
	check(f.house_needs(c, [252]) != "", "23 planks are too few")
	c.add("plank", 1)
	check(f.house_needs(c, [390]) == "", "24 planks and Chimchar will do")
	f.raise_house(c)
	check(f.house and c.count("plank") == 0, "it stands")
	check(not f.dig(c, [252])[0], "a channel costs something")
	c.add("stick", 60)
	c.add("log", 26)
	check(not f.dig(c, [1])[0], "and needs a builder")
	for i in FARM.METRES:
		check(f.dig(c, [252])[0], "metre %d" % (i + 1))
		check(range(8).filter(f.irrigated).size() == i * 2, "it waters %d beds" % (i * 2))
	check(c.count("stick") == 10 and c.count("log") == 1 and not f.dig(c, [252])[0], "10 sticks and 5 logs a metre, and then it is done")
	FARM.new().load_from(SAVE.fresh())


func torches() -> void:
	var f := FARM.new()
	f.load_from(SAVE.fresh())
	var c := CAMP.new()
	c.bag = {"stick": 14, "log": 3}
	check(c.craft("torch")[0] and c.craft("torch")[0] and not c.craft("torch")[0] and c.bag == {"torch": 2, "stick": 4, "log": 1}, "5 sticks and 1 log make a torch, got %s" % c.bag)
	var spot := Vector2(860, 566)
	check(f.put_torch(spot, c)[0] and f.lit() == [spot] and c.count("torch") == 1, "it goes where you want")
	check(not f.put_torch(spot + Vector2(8, 0), c)[0] and c.count("torch") == 1, "not two in one place, and none is lost")
	check(not f.put_torch(KINDLE.BUSHES[0].at, c)[0] and not f.put_torch(Vector2(600, 90), c)[0], "nor in a bush or in the mountain")
	check(f.put_torch(Vector2(300, 900), c)[0] or f.no_torch(Vector2(300, 900)) != "", "also deep in the woods")
	var save := SAVE.fresh()
	f.store_in(save)
	var back := FARM.new()
	back.load_from(SAVE.migrate(JSON.parse_string(JSON.stringify(save))))
	check(back.torches == f.torches, "they still burn after a save")
	check(back.torch_action(spot + Vector2(0, 12))[0].id == "take", "and you can take one")
	var had := c.count("torch")
	back.take_torch(0, c)
	check(c.count("torch") == had + 1 and spot not in back.lit(), "back into your bag")
	# Along the middle of a road you still get past.
	back.torches = [Vector2(1000, KINDLE.road_y(1000))]
	back._tell_land()
	var k := KINDLE.new()
	k.at = Vector2(900, KINDLE.road_y(900))
	for i in 200:
		k.walk(Vector2.RIGHT, 1 / 60.0)
	check(k.at.x > 1100, "a torch in the middle of the road doesn't stop you, got to %.0f" % k.at.x)
	FARM.new().load_from(SAVE.fresh())


func learning() -> void:
	var s := SKILLS.make("harvest")
	var m := SKILLS.make("mining")
	check(s.needed(2) == 8 and s.needed(10) == 474 and s.needed(100) == 150000, "1.5 times the level to the power 2.5: %d, %d, %d" % [s.needed(2), s.needed(10), s.needed(100)])
	check(m.needed(2) == 4 and m.needed(10) == 100 and m.needed(100) == 10000, "for mining the level squared")
	check(SKILLS.double_at(9) == 0 and is_equal_approx(SKILLS.double_at(10), 0.05) and is_equal_approx(SKILLS.double_at(100), 0.5), "5% double for every tenth level")
	check(SKILLS.faster_at(1) == 0 and is_equal_approx(SKILLS.faster_at(9), 0.08) and is_equal_approx(SKILLS.faster_at(10), 0.08) and is_equal_approx(SKILLS.faster_at(19), 0.17) and is_equal_approx(SKILLS.faster_at(100), 0.89), "1% faster for every other one")
	check(not m.earn("harvest") and not s.earn("stone") and s.points + m.points == 0, "each skill has its own work")
	check(s.earn("harvest") and s.level == 2 and s.points == 2, "the first harvest is a level")
	m.earn("stone")
	check(m.level == 2 and m.points == 6, "and so is the first stone")
	s.earn("tree")
	check(s.level == 4 and s.points == 102 - s.needed(3) - s.needed(4), "a tree is several levels at once, now %d and %d" % [s.level, s.points])
	var save := SAVE.fresh()
	s.store_in(save)
	m.store_in(save)
	var back := SKILLS.make("harvest")
	back.load_from(SAVE.migrate(JSON.parse_string(JSON.stringify(save))))
	check(back.level == s.level and back.points == s.points, "it is saved")
	for i in 60000:
		m.earn("stone")
	check(m.level == 100 and m.points == 0 and not m.earn("stone") and m.progress() == 1, "100 is the end")
	# What gives experience, and what the boosts do.
	var c := CAMP.new()
	c.dice.seed = 5
	c.double_chance = 0.5
	c.double_stones = 0.5
	var berries := 0
	for i in 4000:
		c.pick("oran")
	berries = c.count("oran")
	check(absf(berries / 12000.0 - 1.5) < 0.05, "half of the harvests are double, %.2f" % (berries / 12000.0))
	check(c.earned.count("harvest") == 4000 and c.earned.count("seed") == c.count("oran_seed"), "each harvest and each seed counts")
	c.earned.clear()
	for i in 2000:
		c._find("river")
		c._find("tree")
	check(absf(c.earned.count("stone") - 1000) < 100 and absf(c.earned.count("item") - 1000) < 100, "stones are for mining, sticks and logs for harvesting")


func daylight() -> void:
	var s := SKY.new()
	check(s.is_dark() and s.day() == 1, "you wake up at night")
	var light := SKY.light(s.hour())
	check(light[0] == 1.0 and light[1] == 0.5 and light[2] == Color.WHITE, "the night looks as it did")
	check(SKY.light(12.0)[0] == 0.0 and SKY.light(12.0)[1] == 1.0, "noon is bright")
	var last := SKY.light(0.0)
	for i in range(1, 24 * 60 + 1): # minute by minute, all round the clock
		var now := SKY.light(i / 60.0)
		check(absf(now[0] - last[0]) < 0.02 and absf(now[1] - last[1]) < 0.01 and absf(now[2].b - last[2].b) < 0.01, "the light changes smoothly at %.2f" % (i / 60.0))
		last = now
	s.step(SKY.HOUR * 24)
	check(is_equal_approx(s.hour(), SKY.START) and s.day() == 2, "a day later")
	for h: float in [22.0, 3.0, 6.5]:
		s.hours = h
		s.hours += s.sleep_for()
		check(is_equal_approx(s.hour(), SKY.MORNING), "from %.1f you sleep until morning" % h)
	s.hours = 12.0
	s.hours += s.sleep_for()
	check(is_equal_approx(s.hour(), SKY.EVENING), "by day until evening")
	s.hours = 31.35
	check(s.words() == "07:20" and s.day() == 2, "it reads 07:20, got " + s.words())


func own_house() -> void:
	var h := HOME.new()
	h.load_from(SAVE.fresh())
	var c := CAMP.new()
	c.bag = {"stick": 39}
	check(h.needs(c, KINDLE.HOME) != "" and h.needs(c, KINDLE.START) != "", "39 sticks are too few")
	check(KINDLE.bench() == KINDLE.BAG, "the bag is by the fire")
	for want: Array in [["stick", 40], ["plank", 60], ["stone", 500]]:
		c.bag = {want[0]: want[1]}
		check(h.needs(c, KINDLE.START) != "", "you have to be there")
		check(h.needs(c, KINDLE.HOME + Vector2(0, 40)) == "", "%d %s will do" % [want[1], want[0]])
		h.build(c)
		check(c.bag.is_empty(), "and are used up")
	check(h.stage == 3 and h.finished() and h.needs(c, KINDLE.HOME) != "", "three houses, one after the other")
	check(KINDLE.bench() == KINDLE.TABLE, "the bag has moved")
	check(c.action(KINDLE.TABLE + Vector2(0, 26), false).get("id", "") == "bag" and c.action(KINDLE.BAG + Vector2(0, 20), false).get("id", "") != "bag", "you craft at the table now")
	check(h.actions(HOME.DOOR + Vector2(0, 14), c)[0].id == "sleep" and h.actions(KINDLE.CHEST + Vector2(0, 22), c)[0].id == "chest", "a door and a chest")
	c.bag = {"oran": 5, "log": 2}
	check(h.move("oran", c, false) == 5 and h.chest == {"oran": 5} and c.bag == {"log": 2}, "into the chest")
	var save := SAVE.fresh()
	h.store_in(save)
	var back := HOME.new()
	back.load_from(SAVE.migrate(JSON.parse_string(JSON.stringify(save))))
	check(back.stage == 3 and back.chest == {"oran": 5}, "it is saved")
	check(back.move("oran", c, true) == 5 and back.chest.is_empty() and c.count("oran") == 5, "and out again")
	# From the road you can walk to the door, the table and the chest, and stand there.
	var k := KINDLE.new()
	k.at = Vector2(1270, KINDLE.road_y(1270))
	for spot: Vector2 in [HOME.DOOR + Vector2(0, 14), KINDLE.TABLE + Vector2(4, 24), KINDLE.CHEST + Vector2(-2, 22)]:
		k.goal = spot
		for i in 300:
			k.walk(Vector2.ZERO, 1 / 60.0)
		check(k.at.distance_to(spot) < 14, "you can reach %s, got to %s" % [spot, k.at])
	for b: Dictionary in KINDLE.BUSHES:
		check(KINDLE.keep_off(b.at + Vector2(0, 30)).distance_to(b.at + Vector2(0, 30)) < 6, "the %s bush can still be picked" % b.id)
	HOME.new().load_from(SAVE.fresh())


func mining() -> void:
	var m := MINE.new()
	var c := CAMP.new()
	m.dice.seed = 3
	var party := [133, 190, 390, 511, 7]
	check(MINE.eligible(party) == [190, 390, 511], "only the apes mine")
	for i in 3:
		m.assign(m.hands.size(), party)
	check(m.numbers() == [190, 390, 511] and party == [133, 7], "three at work, got %s" % [m.numbers()])
	m.step(59)
	check(m.stones == 0 and m.strikes == 0, "nothing in less than a minute")
	var tries := 0
	var cracks := 0
	while not m.cracked() and tries < 200:
		var words := ""
		for i in 60:
			words = m.step(1.0)
			cracks += int(words.contains("crack"))
		tries += 1
	print("three apes: the wall cracks after %d minutes, with %d stones" % [tries, m.stones])
	check(m.cracked() and m.strikes >= 100 and cracks == 1, "it cracks once, after 100 that worked")
	check(tries > 50 and tries < 85, "half of the tries work")
	check(absf(m.stones / float(m.strikes) - 3) < 0.6 and m.earned.count("stone") == m.strikes, "1 to 5 stones each")
	var middle := Vector2(KINDLE.MINE_X, KINDLE.cliff(KINDLE.MINE_X) + 30)
	check(m.actions(middle, []).is_empty(), "not without a road")
	check(m.actions(middle, ["mine"])[0].id == "crack" and m.actions(middle + Vector2(70, 0), ["mine"])[0].id == "mine", "the crack is in the middle")
	m.open = true
	check(m.actions(middle, ["mine"])[0].id == "cave" and not m.cracked() and m.look() == 5, "then there is a cave")
	var count := m.strikes
	for i in 1800:
		m.step(1.0)
	check(m.strikes > count + 20, "mining goes on behind the open wall, and is counted: %d" % m.strikes)
	var by_crate := KINDLE.STONE_CRATE + Vector2(0, 16)
	var full := m.stones
	check(m.heap() == 3 and m.actions(by_crate, ["mine"])[0].id == "stones" and m.actions(by_crate, []).is_empty(), "the crate is full of stones")
	m.take(c)
	check(c.count("stone") == full and m.stones == 0 and m.heap() == 0 and m.actions(by_crate, ["mine"])[0].id == "mine", "and all of them go into your bag")
	m.stones = 7
	m.faster = 0.5
	check(m.time() == 30, "skill makes it quicker")
	var save := SAVE.fresh()
	m.store_in(save)
	var back := MINE.new()
	back.load_from(SAVE.migrate(JSON.parse_string(JSON.stringify(save))))
	check(back.open and back.strikes == m.strikes and back.stones == 7 and back.numbers() == m.numbers(), "it is saved")
	back.assign(0, party)
	check(190 in party and back.hands.size() == 2, "and they come back")
	# You can walk up to it.
	var f := FARM.new()
	f.load_from(SAVE.fresh())
	while not f.in_way("mine").is_empty():
		f.fell(f.in_way("mine")[0])
	f.burn("mine")
	var k := KINDLE.new()
	k.at = Vector2(702, 500)
	for spot: Vector2 in Array(KINDLE.road_line("mine")) + [middle + Vector2(-90, 10), middle + Vector2(90, 10), KINDLE.STONE_CRATE + Vector2(-8, 18), middle]:
		k.goal = spot
		for i in 200:
			k.walk(Vector2.ZERO, 1 / 60.0)
		check(k.at.distance_to(spot) < 14, "you can reach %s, got to %s" % [spot, k.at])
	FARM.new().load_from(SAVE.fresh())
	# The cutscene.
	var s := CAVE.new()
	var seen: Array[String] = []
	var seconds := 0.0
	while not s.over() and seconds < 60:
		s.step(1 / 60.0)
		seconds += 1 / 60.0
		if s.caption() != "" and (seen.is_empty() or seen[-1] != s.caption()):
			seen.append(s.caption())
	check(seen.size() == 6 and absf(seconds - 28.5) < 0.5, "all 6 lines in %.1f seconds, got %s" % [seconds, seen])
	s = CAVE.new()
	for i in 30:
		s.next_line()
		s.step(0.01)
	check(s.over(), "it can be skipped line by line")


func wild_ones() -> void:
	var f := FARM.new()
	f.load_from(SAVE.fresh())
	var c := CAMP.new()
	for kind: String in WILD.KINDS:
		for dex: int in WILD.KINDS[kind]:
			check(WALKER.has(dex) and LURE.NAMES.has(dex), "%d can walk and has a name" % dex)
	var here := {}
	for kind: String in WILD.KINDS:
		here[kind] = WILD.make(kind)
		here[kind].dice.seed = 9
		check(not here[kind].draws(f, false), "nothing draws a %s one yet" % kind)
	f.house = true
	f.roads = ["farm", "door", "lane"]
	f.plant(8, "oran")
	check(here.bug.draws(f, false) and not here.normal.draws(f, false), "a berry tree draws bugs")
	f.plant(0, "wheat")
	check(here.normal.draws(f, false) and here.rock.draws(f, true), "wheat the normal ones, the cave the rocks")
	f.flowers = range(10)
	for want: Array in [["bug", 0.05], ["normal", 0.05], ["rock", 0.05], ["bee", 0.01]]:
		var w: RefCounted = here[want[0]]
		var came := 0
		var who := {}
		for i in 20000:
			w.phase = WILD.Phase.NONE
			if w.step(15.0, f, true, c, KINDLE.START, []) == "came":
				came += 1
				who[w.dex] = true
				check(KINDLE.keep_off(w.at).distance_to(w.at) < 6, "it stands free at %s" % w.at)
		print("%s: %.2f%% of the checks, %d kinds" % [want[0], came / 200.0, who.size()])
		check(absf(came / 20000.0 - want[1]) < 0.006 and who.size() == WILD.KINDS[want[0]].size(), "the chance of a %s one" % want[0])
		for i in 2000:
			w.phase = WILD.Phase.NONE
			check(w.step(15.0, f, true, c, KINDLE.START, WILD.KINDS[want[0]]) != "came", "never one you have")
	f.flowers = [3]
	check(is_equal_approx(here.bee.chance(f), 0.001), "0.1% for a single flower")
	# It walks about, eats when you feed it, and stays as often as the fire says.
	var w: RefCounted = here.bug
	w.phase = WILD.Phase.NONE
	w.appear(10)
	var far := 0.0
	for i in 60 * 40:
		var was: Vector2 = w.at
		w.step(1 / 60.0, f, false, c, KINDLE.START, [])
		far += w.at.distance_to(was)
	check(far > 80 and w.phase == WILD.Phase.ROAMING, "it walks about, %.0f units" % far)
	check(w.can_feed(w.at + Vector2(20, 0)) and not w.can_feed(w.at + Vector2(80, 0)), "you can feed it from close by")
	c.sticks = 5
	var stayed := 0
	for i in 2000:
		w.appear(10)
		w.feed(w.at + Vector2(20, 0))
		stayed += int(w.step(3.0, f, false, c, KINDLE.START, []) == "caught")
	check(absf(stayed / 2000.0 - 0.5) < 0.04, "half of them stay with five sticks, %.2f" % (stayed / 2000.0))
	w.appear(10)
	for i in 60 * 90:
		w.step(1 / 60.0, FARM.new(), false, c, KINDLE.START, [])
	check(not w.here(), "and else it is gone after a while")
	FARM.new().load_from(SAVE.fresh())


## A finished farm from 0.12.0, where everything lay elsewhere.
## The notice board: when notes go up, what they ask for and what they pay.
func notes() -> void:
	var c := CAMP.new()
	var t := TOWN.new()
	check(t.to_build() == ["board", "pot"] and t.needs("board", c, KINDLE.START, []) != "", "a board isn't free")
	c.bag = {"plank": 6, "stick": 4}
	check(t.needs("board", c, Vector2(1200, 560), []) != "", "it goes by the fire")
	check(t.needs("board", c, KINDLE.START, [KINDLE.BOARD + Vector2(5, 5)]) != "", "not on top of a torch")
	check(t.needs("board", c, KINDLE.START, []) == "", "6 planks and 4 sticks are enough")
	t.build("board", c)
	check(c.bag.is_empty() and t.to_build() == ["pot"], "and they are used")
	KINDLE.town = t.built
	check(KINDLE.keep_off(KINDLE.BOARD) != KINDLE.BOARD, "you can't walk through it")
	var front := KINDLE.keep_off(KINDLE.BOARD + Vector2(0, 16))
	check(t.actions(front)[0].id == "board" and t.actions(KINDLE.START).is_empty(), "you read it in front of it")
	for thing: Vector2 in [KINDLE.BOARD, KINDLE.POT]:
		for tree in KINDLE.all_trees():
			check(tree.at.distance_to(thing) > 50, "no tree at the board or the pot")
		check(not KINDLE.on_road("main", thing) and KINDLE.gap_to_road("mine", thing) > 30, "and no road")

	var b := BOARD.new()
	b.dice.seed = 3
	var bare := {"wheat": false, "pot": false, "places": ["river"], "torches": []}
	check(b.due(22.0) and not b.write(22.0, [], bare) and b.due(22.0), "without Pokémon there is nobody to ask")
	check(b.write(22.0, [133], bare) and b.notes.size() >= 2, "one Pokémon asks for more than one thing")
	check(not b.due(30.9) and b.due(31.0) and BOARD.morning(31.0) == BOARD.morning(54.9), "new notes at 07:00 and not before")
	var full := {"wheat": true, "pot": true, "places": ["river", "house", "birdhouse", "mountain"], "torches": [BOARD.PLACES.river.at]}
	var seen := {}
	var sizes := {}
	var seeds := 0
	var all := 0
	for i in 3000:
		var rich := i % 2 == 0
		b.write(31.0 + i * 24, [133, 7, 4, 1, 16, 52], full if rich else bare)
		sizes[b.notes.size()] = sizes.get(b.notes.size(), 0) + 1
		var asked := []
		var who := []
		for n in b.notes:
			all += 1
			seeds += int(n.pay in BOARD.SEEDS)
			check(n.what not in asked and n.dex not in who, "nobody asks the same")
			asked.append(n.what)
			who.append(n.dex)
			check(rich or n.what not in ["wheat", "bread", "ration"], "nobody asks for what you can't have yet")
			check(n.what != "torch" or (n.place != "river" if rich else n.place == "river"), "a torch is wanted where it is dark")
			check(BOARD.words(n).length() + 14 < 52 and BOARD.pay_words(n).length() < 26, "it fits: %s %s" % [BOARD.words(n), BOARD.pay_words(n)])
			if rich:
				seen[n.what] = seen.get(n.what, 0) + 1
	check(sizes.size() == 2 and sizes.has(2) and sizes.has(3), "two or three notes, got %s" % sizes)
	check(seen.size() == 10, "everything is asked for sometimes, got %s" % seen)
	check(absf(seeds / float(all) - 0.5) < 0.03, "half of them pay in seeds")
	check(BOARD.counted("oran", 1) == "1 Oran Berry" and BOARD.counted("flower", 1) == "1 Flower Seed" and BOARD.counted("stick", 8) == "8 Sticks", "one berry, more berries")

	b.notes = [{"dex": 7, "what": "oran", "amount": 5, "place": "", "pay": "lum_seed", "much": 2, "done": false}, {"dex": 16, "what": "torch", "amount": 1, "place": "birdhouse", "pay": "harvest", "much": 60, "done": false}] as Array[Dictionary]
	c.bag = {"oran": 4}
	check(not b.hand_in(0, c, [])[0] and c.count("oran") == 4 and b.open_notes() == 2, "four berries are too few, and you keep them")
	c.add("oran", 2)
	check(b.hand_in(0, c, [])[0] and c.bag == {"oran": 1, "lum_seed": 2} and b.hearts == {7: 1}, "five are enough, for seeds and a heart")
	check(not b.hand_in(0, c, [])[0] and c.count("lum_seed") == 2, "a note pays once")
	check(not b.hand_in(1, c, [Vector2(1200, 560)])[0], "a torch somewhere else is no good")
	check(b.hand_in(1, c, [KINDLE.BIRDHOUSE + Vector2(30, 20)])[0] and b.open_notes() == 0, "one by the birdhouse is")
	for i in 9:
		b.notes[0].done = false
		c.add("oran", 5)
		b.hand_in(0, c, [])
	check(b.hearts[7] == 5, "five hearts at most")
	var save := SAVE.fresh()
	b.store_in(save)
	t.store_in(save)
	save = JSON.parse_string(JSON.stringify(save))
	var back := BOARD.new()
	back.load_from(save)
	var there := TOWN.new()
	there.load_from(save)
	check(back.notes == b.notes and back.hearts == b.hearts and back.day == b.day and there.built == ["board"], "all of it survives a save")
	var old_save := SAVE.migrate({"version": 4, "name": "A"})
	back.load_from(old_save)
	there.load_from(old_save)
	check(back.notes.is_empty() and there.built.is_empty() and KINDLE.town.is_empty(), "a save from 0.13.0 has neither")
	var skill := SKILLS.make("harvest")
	check(skill.gain(60) and skill.level > 1, "experience from a note counts")


## The pot: what goes in, and what each meal does.
func cooking() -> void:
	var c := CAMP.new()
	c.bag = {"oran": 5, "cheri": 3, "lum": 2, "wheat": 6}
	check(not c.can_make("stew") and not c.craft("stew")[0] and c.count("oran") == 5, "two Lum Berries are too few for a stew")
	check(c.craft("bread")[0] and c.count("wheat") == 0 and c.count("oran") == 3 and c.count("bread") == 1, "6 wheat and 2 Oran Berries make a loaf")
	c.add("lum", 1)
	c.search("cook", "stew")
	check(c.step(3.0, false) == "" and c.searching == "cook", "cooking takes a while")
	c.step(0.1, true)
	check(c.searching == "" and c.count("oran") == 3, "walking off costs nothing")
	c.search("cook", "stew")
	c.step(6.1, false)
	check(c.finished == "cook" and c.searching == "" and c.craft(c.target)[0] and c.bag == {"bread": 1, "stew": 1}, "then there is stew, got %s" % c.bag)
	# Stew in a bowl.
	c.bowls = [{"food": "empty", "meal": 0}] as Array[Dictionary]
	check(c.action(KINDLE.BOWLS[0] + Vector2(0, 20), false).get("id", "") == "fill", "stew alone can fill a bowl")
	check(c.use("stew", KINDLE.START)[0] and c.bowls[0] == {"food": "stew", "meal": 1}, "stew goes in a bowl")
	var l := LURE.new()
	l.dice.seed = 5
	var came := {}
	for i in 400:
		for k in 16:
			l.step(1.0, c, KINDLE.START, [])
			if l.phase != LURE.Phase.NONE:
				came[l.dex] = true
				l.phase = LURE.Phase.NONE
				c.bowls[0] = {"food": "stew", "meal": 1}
	check(came.size() == 6 and came.keys().all(func(dex: int) -> bool: return dex in LURE.COMERS.stew and LURE.NAMES.has(dex)), "six rare ones come for it, got %s" % [came.keys()])
	for dex: int in LURE.COMERS.stew:
		for food: String in ["oran", "cheri", "lum", "wheat"]:
			check(dex not in LURE.COMERS[food], "and for nothing else")
	# Bread for the ones at work.
	var t := TOWN.new()
	check(t.hurry() == 1.0 and t.share_bread(c)[0] and c.count("bread") == 0 and t.hurry() == 1.5, "bread makes them faster")
	c.add("bread", 1)
	check(not t.share_bread(c)[0] and c.count("bread") == 1, "one loaf at a time")
	var ended := 0
	for i in 960:
		ended += int(t.step(1.0))
	check(ended == 1 and t.hurry() == 1.0, "for a day")
	check(not c.use("bread", KINDLE.START)[0] and c.count("bread") == 1, "and it is never lost")
	var tries := func(hurry: float, hearts: Dictionary) -> int:
		var m := MINE.new()
		m.assign(0, [190])
		m.hurry = hurry
		m.hearts = hearts
		m.dice.seed = 1
		var done := 0
		for i in 36000:
			var was: float = m.hands[0].time
			m.step(0.1)
			done += int(m.hands[0].time < was)
		return done
	check(tries.call(1.0, {}) == 60 or tries.call(1.0, {}) == 59, "60 tries an hour, got %d" % tries.call(1.0, {}))
	check(absi(tries.call(1.5, {}) - 90) <= 1, "90 on bread, got %d" % tries.call(1.5, {}))
	check(absi(tries.call(1.0, {190: 5}) - 75) <= 1, "75 with five hearts, got %d" % tries.call(1.0, {190: 5}))
	var m := MENU.new()
	m.show("pot")
	check(m.tabs().is_empty() and m.entries(c, [], FARM.new()) == ["make_stew", "make_bread", "make_ration"], "the pot has three meals")
	m.show("board")
	for i in 3:
		check(MENU.PANEL.encloses(m.box(i)) and not m.box(i).intersects(MENU.USE) and m.hit(m.box(i).get_center(), 3) == ["cell", i], "touch finds the notes")


func old_farms() -> void:
	var old := {"version": 3, "name": "Wren", "friends": [133.0, 252.0], "bag": {"oran": 2.0}, "sticks": 5.0, "bowls": [], "birdhouse": true, "farm": {"felled": [], "roads": ["farm", "lane"], "made": true, "house": true,
		"scarecrow": true, "metres": 5.0, "plan": "", "torches": {"main": 11.0, "farm": 3.0}, "flowers": [0.0, 9.0], "crate": {"lum": 4.0}, "plots": [], "hands": [1.0]}}
	for i in 14:
		old.farm.plots.append({"what": "oran", "stage": 1.0, "wet": false, "time": 0.0})
	var save := SAVE.migrate(JSON.parse_string(JSON.stringify(old)))
	var f := FARM.new()
	f.load_from(save)
	var c := CAMP.new()
	c.load_from(save)
	check(c.count("torch") == 14 and f.torches.is_empty(), "14 torches are back in the bag, got %d" % c.count("torch"))
	check(f.roads == ["farm", "lane", "door"] and f.house and f.in_way("farm").is_empty() and f.in_way("lane").is_empty() and f.in_way("area").is_empty(), "the roads and the house stand, with nothing in the way")
	check(f.plots.size() == 16 and f.plots[0].what == "oran" and f.plots[13].what == "oran" and f.plots[15].what == "", "what grew still grows")
	f.water(0)
	f.step(61, FARM.BEDS[0])
	check(f.ripe(0) and f.reap(0).oran == 4, "and can be harvested")
	check(f.flowers.all(func(i: int) -> bool: return i < FARM.FLOWER_SPOTS.size()) or FARM.FLOWER_SPOTS.size() == 10, "flowers have a place")
	for key: String in ["skills", "home", "mine", "hours"]:
		check(save.has(key), "the save has " + key)
	FARM.new().load_from(SAVE.fresh())

## Lets a bed ripen with nobody near. Returns whether the berries are still there.
func ripens(f: FARM, player: Vector2) -> bool:
	f.plant(0, "oran")
	for cycle in FARM.BED_CYCLES:
		f.water(0)
		f.step(FARM.CYCLE, player)
	return f.ripe(0)


func growing() -> void:
	var f := FARM.new()
	f.house = true
	f.dice.seed = 6
	f.plant(0, "oran")
	f.step(500, KINDLE.START)
	check(f.plots[0].stage == 0 and f.thirsty(0), "nothing grows without water")
	f.water(0)
	f.step(59, KINDLE.START)
	check(f.plots[0].stage == 0, "a cycle takes a minute")
	f.step(2, FARM.BEDS[0])
	check(f.plots[0].stage == 1 and f.thirsty(0), "then it is thirsty again")
	f.water(0)
	f.step(61, FARM.BEDS[0])
	check(f.ripe(0) and f.reap(0).oran == 4 and f.plots[0].what == "", "after two it can be harvested")
	for flowers in [0, 10]:
		f.flowers = range(flowers)
		var eaten := 0
		for i in 5000:
			eaten += int(not ripens(f, KINDLE.START))
		print("%d flowers: %.1f%% eaten" % [flowers, eaten / 50.0])
		check(absf(eaten / 5000.0 - (0.6 - flowers * 0.03)) < 0.025, "%d flowers" % flowers)
	f.flowers = []
	for i in 200:
		check(ripens(f, FARM.BEDS[0] + Vector2(20, 20)), "nothing is eaten while you are next to it")
	f.scarecrow = true
	for i in 200:
		check(ripens(f, KINDLE.START), "or with a scarecrow")
	# A Combee makes it 45 seconds.
	f.bees = true
	f.plant(2, "wheat")
	f.water(2)
	f.step(44, KINDLE.START)
	check(f.plots[2].stage == 0, "not in 44 seconds")
	f.step(1.1, KINDLE.START)
	check(f.plots[2].stage == 1, "but in 45")
	f.bees = false
	f.plots[2] = f._bare()
	# Wheat gives wheat and one seed, and workers sow it again.
	f.plant(1, "wheat")
	for i in 2:
		f.water(1)
		f.step(61, FARM.BEDS[1])
	var cut := f.reap(1)
	check(cut.wheat == 4 and cut.wheat_seed == 1 and f.plots[1].what == "", "a bed of wheat, got %s" % cut)
	# A berry tree stays, and fruits again.
	check(f.usable(8) and not f.usable(0), "berry trees come with the first road, beds with the second")
	f.roads = ["farm", "door"]
	f.plant(8, "lum")
	for i in 3:
		check(not f.ripe(8), "not yet")
		f.water(8)
		f.step(61, KINDLE.START)
	check(f.ripe(8) and f.reap(8).lum == 8 and f.plots[8].what == "lum", "the tree stays")
	f.water(8)
	f.step(61, KINDLE.START)
	check(f.ripe(8), "and fruits after one more cycle")
	f.metres = 5
	f.plots[0] = f._bare()
	f.plant(0, "oran")
	for i in 130:
		f.step(1, KINDLE.START)
	check(f.ripe(0), "the channel waters by itself")
	FARM.new().load_from(SAVE.fresh())


func helping() -> void:
	var f := FARM.new()
	f.house = true
	f.roads = ["farm", "door", "lane"]
	f.scarecrow = true
	f.dice.seed = 2
	var party := [133, 4, 7, 1, 152, 158, 258]
	check(FARM.eligible(party) == [7, 1, 152, 158, 258], "grass and water can work")
	check(f.assign(0, party)[0] and f.assign(1, party)[0] and party == [133, 4, 152, 158, 258], "Squirtle and Bulbasaur go to the farm, got %s" % [party])
	f.assign(2, party)
	f.assign(3, party)
	check(f.hands.size() == 4 and not f.assign(4, party)[0], "four at most")
	f.assign(3, party)
	f.assign(2, party)
	check(f.hands.size() == 2 and party.size() == 5, "and they come back")
	for i in range(8, 16):
		f.plant(i, "cheri")
	for i in 60 * 600:
		f.step(1 / 60.0, KINDLE.START)
	print("ten minutes with one of each: %s in the crate" % [f.crate])
	check(f.crate.get("cheri", 0) >= 40, "they keep the farm going by themselves")
	check(range(8, 16).all(func(i: int) -> bool: return f.plots[i].what == "cheri"), "and the trees stay")
	check(f.earned.count("harvest") * 8 == f.crate.cheri, "what they harvest counts")
	for i in range(8, 16):
		f.plots[i] = f._bare()
	f.crate = {}
	for i in 8:
		f.plots[i] = f._bare()
		f.plant(i, "wheat")
	for i in 60 * 600:
		f.step(1 / 60.0, KINDLE.START)
	print("and with wheat: %s" % [f.crate])
	check(f.crate.get("wheat", 0) >= 40 and range(8).all(func(i: int) -> bool: return f.plots[i].what == "wheat"), "wheat too")
	FARM.new().load_from(SAVE.fresh())


func saves() -> void:
	var old_save := SAVE.migrate({"version": 1, "name": "Wren", "stage": 1, "friends": [133.0]})
	check(old_save.friends.has(133) and old_save.bag == {} and old_save.bowls == [], "a save from before the bag still loads, with Eevee")
	var one_bowl := SAVE.migrate({"name": "A", "friends": [], "bowl": "oran", "meal": 4.0, "bag": {"seed": 4.0, "log": 2.0}, "farm": {"crate": {"seed": 1.0}}})
	check(one_bowl.bowls == [{"food": "oran", "meal": 4.0}] and one_bowl.bag == {"log": 2.0, "oran_seed": 2, "cheri_seed": 1, "lum_seed": 1} and one_bowl.farm.crate == {"oran_seed": 1}, "the old bowl and seeds are kept, got %s" % one_bowl)
	var grain := SAVE.migrate({"version": 2, "name": "A", "bag": {"wheat": 3.0}})
	check(grain.bag == {"wheat_seed": 3.0} and not grain.birdhouse, "wheat in an old save was seeds, got %s" % grain.bag)
	check(SAVE.migrate({"version": 3, "name": "A", "bag": {"wheat": 3.0}}).bag == {"wheat": 3.0}, "and in a new one it is wheat")
	var path := "user://test_save.json"
	for old: String in [path, path + ".bak"]:
		DirAccess.remove_absolute(old)
	check(SAVE.read(path).name == "", "no save yet")
	SAVE.write({"version": 1, "name": "Wren", "stage": 1}, path)
	SAVE.write({"version": 1, "name": "Wren", "stage": 2}, path)
	check(int(SAVE.read(path).stage) == 2, "save comes back")
	var broken := FileAccess.open(path, FileAccess.WRITE)
	broken.store_string("{oops")
	broken.close()
	check(SAVE.read(path).name == "Wren", "a damaged save falls back to the copy")
	for old: String in [path, path + ".bak"]:
		DirAccess.remove_absolute(old)


func packs() -> void:
	var manifest := {"content": 5, "shell": 2, "sha256": "a".repeat(64), "url": "https://example.com/p.pck"}
	check(PACKS.decide(manifest, 2, 4, []) == "download", "newer content downloads")
	check(PACKS.decide(manifest, 2, 4, [5]) == "current", "a bad pack is not taken again")
	manifest.content = 4
	manifest.shell = 1
	check(PACKS.decide(manifest, 2, 4, []) == "current", "the old prototype's content is ignored")
	manifest.url = "http://example.com/p.pck"
	check(PACKS.decide(manifest, 2, 4, []) == "invalid", "no plain http")


func drawing() -> void:
	var pen := PEN.new()
	pen.poly([[0, 0], [10, 10], [10, 0], [0, 10]], Color.WHITE) # crosses itself
	check(pen.vertex_count() > 0, "a crossed outline still draws")
	pen.clear()
	pen.ellipse(0, 0, 0, 5, Color.WHITE)
	check(pen.vertex_count() == 0, "an empty ellipse draws nothing")


func sprites() -> void:
	for id in 494:
		for file: String in ["%d" % id, "%d_shiny" % id] if id > 0 else ["0"]:
			var picture := load("res://sprites/%s.png" % file) as Texture2D
			check(picture != null and picture.get_size() == Vector2(96, 96), "sprite %s" % file)


func walkers() -> void:
	check(WALKER.has(FRIEND.EEVEE), "Eevee has a PMD sprite")
	for want: Array in [[Vector2.DOWN, 0], [Vector2(1, 1), 1], [Vector2.RIGHT, 2], [Vector2.UP, 4], [Vector2.LEFT, 6], [Vector2(-1, 1), 7]]:
		check(WALKER.row_for(want[0]) == want[1], "walking %s uses row %d" % want)
	for dex: String in WALKER._all:
		for anim: String in WALKER._all[dex]:
			var about: Array = WALKER._all[dex][anim]
			var sheet := load(WALKER.SHEETS % [dex.to_int(), anim]) as Texture2D
			var frames: int = about[2].size()
			var fits: bool = sheet != null and frames > 0 and sheet.get_width() == about[0] * frames and int(sheet.get_height()) % int(about[1]) == 0
			check(fits, "%s of %s fits its sheet" % [anim, dex])
	var eevee := WALKER.new()
	eevee.become(FRIEND.EEVEE)
	var seen := {}
	for i in 60:
		eevee.play("Walk", Vector2.RIGHT, 1 / 60.0, 1.0)
		seen[eevee.region_rect.position.x] = true
		check(eevee.region_rect.position.y == 96, "walks to the right")
	check(seen.size() == 7, "all seven steps show, got %d" % seen.size())
	eevee.become(FRIEND.EEVEE)
	eevee.play("Backflip", Vector2.DOWN, 1 / 60.0)
	check(eevee.region_rect.size == Vector2(24, 32), "an unknown animation becomes Idle")
	eevee.free()


func even_time() -> void:
	# What the Thor reported: every few seconds 24 to 29 ms, while the screen showed every frame for 16.7.
	var e := EVEN_TIME.new()
	for i in 6000:
		var ms: float = [28.9, 23.9, 25.0, 28.4][i / 100 % 4] if i % 100 == 99 else 16.667
		check(absf(e.even(ms / 1000, 60) - 1 / 60.0) < 0.0001, "no hop at frame %d" % i)
	e = EVEN_TIME.new()
	for ms: float in [16.7, 16.6, 25.0, 8.3, 16.7, 23.9, 9.5, 16.7, 18.1, 15.2]:
		check(absf(e.even(ms / 1000, 60) - 1 / 60.0) < 0.0001, "%.1f ms becomes one refresh" % ms)
	check(absf(e.even(0.0334, 60) - 2 / 60.0) < 0.0001, "a frame that really was late counts double")
	for want: Array in [[60.0, 60.0], [120.0, 60.0], [120.0, 120.0], [120.0, 90.0], [60.0, 47.0], [59.94, 60.0]]:
		e = EVEN_TIME.new()
		var out := 0.0
		for i in 6000:
			out += e.even(1 / want[1], want[0])
		check(absf(out - 6000 / want[1]) < 0.03 * out, "the game keeps time at %d Hz with %d frames a second: %.2f of %.2f" % [want[0], want[1], out, 6000 / want[1]])
	check(EVEN_TIME.new().even(0.02, -1) == 0.02, "an unknown screen changes nothing")


func planted_feet() -> void:
	# In the cutscene: a foot on the ground stays where it is, and no foot jumps.
	var worst := 0.0
	var jump := 0.0
	var planted_at := 0.0
	for i in 2000:
		var cycle := i / 500.0
		var foot := TRAINER.foot(cycle, TRAINER.REACH_ACROSS)
		var u := fposmod(cycle, 1.0)
		var world := cycle * TRAINER.stride(Vector2.RIGHT) + foot.x
		if u < 0.002:
			planted_at = world
		if u < TRAINER.STANCE:
			worst = maxf(worst, absf(world - planted_at))
			check(foot.y == 0, "a planted foot is on the ground")
		jump = maxf(jump, foot.distance_to(TRAINER.foot(cycle + 1 / 500.0, TRAINER.REACH_ACROSS)))
	check(worst < 0.3, "your planted foot slides %.2f" % worst)
	check(jump < 0.5, "your feet move smoothly, worst step %.2f" % jump)
	# The trainer, in every direction, through the real walking rules.
	for way: Vector2 in [Vector2.RIGHT, Vector2.LEFT, Vector2.UP, Vector2.DOWN, Vector2(1, 1), Vector2(-0.4, 1)]:
		var k := KINDLE.new()
		k.at = KINDLE.CENTRE + Vector2(0, 95)
		var step := 0.0
		var down_at := Vector2.INF
		var slide := 0.0
		for i in 160:
			var was := k.at
			k.walk(way, 1 / 240.0)
			step += k.at.distance_to(was) / TRAINER.stride(k.heading)
			var foot := TRAINER.foot(step, TRAINER.reach(k.heading))
			var world := k.at + k.heading * foot.x
			if foot.y < 0:
				down_at = Vector2.INF
			elif down_at == Vector2.INF:
				down_at = world
			else:
				slide = maxf(slide, world.distance_to(down_at))
		check(slide < 0.3, "the trainer's planted foot slides %.2f walking %s" % [slide, way])
	var seen := TRAINER.view_for(Vector2.DOWN, TRAINER.View.SIDE)
	check(seen == TRAINER.View.FRONT and TRAINER.view_for(Vector2.UP, seen) == TRAINER.View.BACK, "down shows the face, up the back")
	check(TRAINER.view_for(Vector2(0.72, 0.69), TRAINER.View.FRONT) == TRAINER.View.FRONT, "a diagonal keeps the view it had")
	check(TRAINER.view_for(Vector2(0.69, 0.72), TRAINER.View.BACK) == TRAINER.View.FRONT, "but never shows the back while coming closer")
	# Eevee: how far the ground under it moves from touching down to pushing off, in sprite pixels.
	for speed: float in [54, 62, 82, 128, 170]:
		var eevee := WALKER.new()
		eevee.become(FRIEND.EEVEE)
		eevee.scale = Vector2.ONE * 5 / 3 / 1.12
		var x := 0.0
		var low := INF
		var high := -INF
		var slide := 0.0
		for i in 600:
			var moved := speed / 240.0
			eevee.play("Walk", Vector2.RIGHT, 1 / 240.0, moved)
			x += moved
			if eevee._column in [5, 6, 0]:
				var world := x / eevee.scale.x + eevee.drift().x
				low = minf(low, world)
				high = maxf(high, world)
			else:
				if high > low and i > 60:
					slide = maxf(slide, high - low)
				low = INF
				high = -INF
		print("Eevee at %d: slides %.1f sprite pixels a landing" % [speed, slide])
		check(slide < 6, "Eevee's paws hold at speed %d, %.1f" % [speed, slide])
		# It lands before it stands still.
		while eevee._column != 3:
			eevee.play("Walk", Vector2.RIGHT, 1 / 60.0, 1.0)
		var waited := 0
		while eevee._playing == "Walk" and waited < 60:
			eevee.play("Idle", Vector2.LEFT, 1 / 60.0)
			waited += 1
		check(waited > 3 and waited < 26, "it finishes its bound, %d frames" % waited)
		eevee.free()


const EXPECTED_RANDOM := [0.7202267837710679, 0.03866216051392257, 0.4561921926215291, 0.07492800964973867, 0.7630053898319602, 0.481180417817086]
