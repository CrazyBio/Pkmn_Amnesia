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
const DEX := preload("res://game/dex.gd")
const DUNGEON := preload("res://game/dungeon.gd")
const GROWTH := preload("res://game/growth.gd")
const MARKET := preload("res://game/market.gd")
const CAVES := preload("res://game/caves.gd")
const MOVE_ART := preload("res://game/move_art.gd")
const HONEY := preload("res://game/honey.gd")
const DOJO := preload("res://game/dojo.gd")
const CHESTS := preload("res://game/chests.gd")
const NURSERY := preload("res://game/nursery.gd")
const TOWN := preload("res://game/town.gd")
const BOARD := preload("res://game/board.gd")
const LAYOUT := preload("res://game/layout.gd")
const DRAFT := preload("res://game/draft.gd")
const BOOK := preload("res://game/book.gd")
const DESIGNS := preload("res://game/designs.gd")
const LOOM := preload("res://game/loom.gd")
const NETS := preload("res://game/nets.gd")
const MOVES := preload("res://game/moves.gd")
const FORMS := preload("res://game/forms.gd")
const EVOLVE := preload("res://game/evolve.gd")
const KEYS := preload("res://game/keys.gd")
const FONT := preload("res://fonts/grenze-latin-400-normal.woff2")
var failed := 0


func check(ok: bool, label: String) -> void:
	if not ok:
		failed += 1
		printerr("FAIL: ", label)


## All of it, or only the parts named after --, so parts can run side by side.
func _init() -> void:
	var parts := ["randomness", "cutscene", "naming", "land", "walking", "befriending", "searching", "crafting", "luring", "scavenging", "overlays", "clearing", "regrowing", "paving", "building", "torches", "growing", "helping",
		"saves", "packs", "drawing", "sprites", "walkers", "planted_feet", "even_time", "learning", "daylight", "own_house", "mining", "wild_ones", "old_farms", "notes", "cooking", "bowls", "placing", "reading", "sweets", "rebinding", "fencing", "habitats", "trapping", "first_field", "designing",
		"burning_down", "stone_circle", "snapping", "removing", "station", "wandering", "pokedex", "many_flowers", "road_steps", "levels", "evolving", "trading", "nesting", "fighting", "horde", "horde_balance", "horde_bird", "horde_deep", "horde_middle", "horde_deepest", "honeying", "unlocking", "weaving", "fishing", "remembering", "giving_back", "over_roads", "training", "vitamins", "opening", "new_attacks"]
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
			if k.goal == null:
				break
	check(CAMP.new().action(k.at, false).get("where", "") == "river", "the open strip ends where you can search the river, gap %.0f" % KINDLE.river_gap(k.at))
	old_town() # with its roads
	k.at = Vector2(1036, 778)
	for x in range(1050, 1290, 30):
		k.goal = Vector2(x, 779)
		for i in 200:
			k.walk(Vector2.ZERO, 1 / 60.0)
			check(not k.snapped, "no twigs on a road")
			if k.goal == null:
				break
	check(k.at.x > 1250, "along the road to its end")
	start_over()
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
		check(absf(found / 20000.0 - (0.6 if where == "tree" else 0.5)) < 0.015, "how many searches work")
		check(absf(logs / 20000.0 - (0.1 if where == "tree" else 0.0)) < 0.01, "a tenth of the searches at a tree gives a log")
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
	start_over()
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
	# A bush grows back ten times. The last berries always bring a seed, and then it is gone for good.
	for harvest in 10:
		check(KINDLE.bushes.size() == 3, "the bush is still there")
		c.bare.clear()
		c.bag.erase("oran_seed")
		c.pick("oran")
	check(c.count("oran_seed") == 1 and c.count("oran") == 33, "the eleventh harvest brings a seed, got %s" % c.bag)
	check(KINDLE.bushes.size() == 2 and not c.bare.has("oran") and c.action(KINDLE.BUSHES[0].at + Vector2(0, 30), false).get("id", "") != "pick", "and the bush is gone")
	var kept := SAVE.fresh()
	c.store_in(kept)
	KINDLE.load_spots(kept)
	check(KINDLE.bushes.size() == 3, "a new hollow has all three")
	c.load_from(JSON.parse_string(JSON.stringify(kept)))
	check(KINDLE.bushes.size() == 2 and c.picks.oran == 11 and c.picks.lum == 1, "a save remembers it")
	start_over()
	var seeds := 0
	var picker := CAMP.new()
	picker.dice.seed = 8
	for i in 20000:
		picker.picks.clear() # as if every one was a new bush
		picker.pick("oran")
	seeds = picker.count("oran_seed")
	for i in 200:
		picker.picks.clear()
		picker.pick("lum")
		picker.pick("cheri")
	check(picker.count("oran_seed") == seeds and picker.count("lum_seed") > 5 and picker.count("cheri_seed") > 5, "each bush has its own seeds")
	check(absf(seeds / 20000.0 - 0.1) < 0.01, "a seed in %.1f%% of the harvests" % (seeds / 200.0))
	picker.bag = {"log": 1, "stone": 4}
	check(picker.craft("plank")[0] and picker.count("plank") == 4 and picker.count("log") == 0 and picker.count("stone") == 0, "1 log and 4 stones make 4 planks")
	check("stick" not in CAMP.RECIPES and "bread" not in CAMP.MEALS, "logs no longer break into sticks, and there is no bread")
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
	var first := Vector2(790, 600)
	var other := Vector2(700, 640)
	c.book = true
	c.place_bowl(first)
	check(c.bowls[0].food == "empty" and KINDLE.spot("bowl0") == first, "the bowl stands where you put it")
	check(c.action(first + Vector2(0, 20), false).get("id", "") == "fill", "the button fills it")
	check(c.use("cheri", fire)[0] and c.bowls[0].food == "cheri" and c.count("cheri") == 2, "a berry goes in")
	check(not c.use("lum", fire)[0] and c.count("lum") == 3, "one kind of berry at a time")
	c.add("cheri", 5)
	for i in 6:
		c.use("cheri", fire)
	check(c.bowls[0].meal == 5 and c.count("cheri") == 3, "five berries at most, and none wasted")
	c.place_bowl(other)
	check(not c.craft("bowl")[0], "two bowls are enough")
	check(c.use("lum", fire)[0] and c.bowls[1].food == "lum" and c.bowls[0].food == "cheri", "other berries go in the other bowl")
	check(not c.use("oran", fire)[0], "but not a third kind")
	check(c.action(other + Vector2(0, -6), false).get("bowl", -1) == 1, "the button fills the nearest bowl")
	check(c.trust() == 0.0, "no sticks, no trust")
	c.add("stick", 9)
	for i in 7:
		c.use("stick", fire)
	check(c.sticks == 5 and c.count("stick") == 4 and is_equal_approx(c.trust(), 0.5), "five sticks at most, 50 percent")
	var save := SAVE.fresh()
	c.store_in(save)
	KINDLE.store_spots(save)
	var back := CAMP.new()
	save = SAVE.migrate(JSON.parse_string(JSON.stringify(save)))
	back.load_from(save)
	KINDLE.load_spots(save)
	check(back.bag == c.bag and back.sticks == 5 and back.bowls[0].food == "cheri" and back.bowls[0].meal == 5 and back.bowls[1] == {"food": "lum", "meal": 1, "honey": 0} and KINDLE.spot("bowl1") == other, "all of it survives a save")
	start_over()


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
		c.bowls = [{"food": "oran", "meal": 1, "honey": 0}] as Array[Dictionary]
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
		c.bowls = [{"food": "oran", "meal": 5, "honey": 0}] as Array[Dictionary]
		l.phase = LURE.Phase.NONE
		l.step(15.0, c, KINDLE.START, [7, 133, 258, 501, 515])
		if l.phase == LURE.Phase.COMING:
			who[l.dex] = who.get(l.dex, 0) + 1
	check(who.size() == 2 and who.has(158) and who.has(393), "only the two you don't have come, got %s" % who)
	check(absf((who[158] + who[393]) / 4000.0 - 0.6) < 0.03, "and as often as before")
	for i in 400:
		l.phase = LURE.Phase.NONE
		l.step(15.0, c, KINDLE.START, LURE.COMERS.oran)
		check(l.phase == LURE.Phase.NONE, "nobody comes when you have them all")
	c.bowls = [{"food": "empty", "meal": 1, "honey": 0}] as Array[Dictionary]
	l = LURE.new()
	for i in 4000:
		l.step(1.0, c, KINDLE.START)
	check(l.phase == LURE.Phase.NONE, "an empty bowl brings nobody")
	# How often one stays, for each number of sticks.
	for sticks in 6:
		c.sticks = sticks
		var stayed := 0
		for i in 6000:
			c.bowls = [{"food": "lum", "meal": 1, "honey": 0}] as Array[Dictionary]
			l.phase = LURE.Phase.EATING
			l.time = 0.0
			var meal := l.step(4.0, c, KINDLE.START)
			check(meal != "" and c.bowls[0].food == "empty", "the meal is gone")
			stayed += int(meal == "caught")
		print("%d sticks: %.1f%% stay" % [sticks, stayed / 60.0])
		check(absf(stayed / 6000.0 - sticks * 0.1) < 0.025 and (sticks > 0 or stayed == 0), "%d sticks" % sticks)
	# Each bowl has its own visitors.
	c.bowls = [{"food": "empty", "meal": 0, "honey": 0}, {"food": "lum", "meal": 3, "honey": 0}] as Array[Dictionary]
	var second := LURE.new()
	second.which = 1
	second._appear(252)
	var ate := ""
	for i in 3000:
		if ate == "":
			ate = second.step(1 / 60.0, c, KINDLE.START)
	check(ate != "" and c.bowls[1].food == "empty" and second.at.distance_to(KINDLE.spot("bowl1")) < 24, "Treecko eats from the second bowl")
	# From every side they reach the bowl, eat, and are gone again.
	for i in 60:
		l = LURE.new()
		l.dice.seed = i
		c.bowls = [{"food": "cheri", "meal": 1, "honey": 0}] as Array[Dictionary]
		c.sticks = i % 2 * 5
		l._appear(4)
		var time := 0.0
		var meals := 0
		while l.phase != LURE.Phase.NONE and time < 40:
			meals += int(l.step(1 / 60.0, c, KINDLE.START) != "")
			time += 1 / 60.0
		check(meals == 1 and time < 25, "visitor %d eats once and is done in %.0f s" % [i, time])


func scavenging() -> void:
	start_over()
	var c := CAMP.new()
	var b := BIRDS.new()
	c.bag = {"plank": 8, "stick": 4}
	check(b.needs(c, [133]) != "", "building takes a Treecko or Chimchar")
	check(b.needs(c, [252]) == "", "then it can be built")
	b.hands = [16]
	b.step(500, c)
	check(b.flock.is_empty(), "no birdhouse, no scouting")
	b.build(c)
	check(b.built and c.count("plank") == 0 and c.count("stick") == 0, "it costs 8 planks and 4 sticks")
	check(b.needs(c, [252]) != "", "without planks it can't")
	b.dice.seed = 3
	c.bag = {}
	b.hands = []
	var party := [133, 16, 163, 21]
	check(BIRDS.eligible(party) == [16, 163, 21] and b.assign(0, party)[0] and b.assign(1, party)[0] and b.hands == [16, 163] and party == [133, 21], "two birds move in: %s" % [b.hands])
	check(not b.assign(2, party)[0] and party.size() == 2, "there is no room for a third")
	var saved := SAVE.fresh()
	b.store_in(saved)
	var again := BIRDS.new()
	again.load_from(SAVE.migrate(JSON.parse_string(JSON.stringify(saved))))
	check(again.hands == [16, 163] and again.built, "it is saved")
	var trips := 0
	var empty := 0
	var jump := 0.0
	for i in 60 * 3600 * 2: # two hours, two birds
		var was := b.flock.map(func(x: Dictionary) -> Vector2: return x.at)
		var words := b.step(1 / 60.0, c)
		for k in was.size():
			jump = maxf(jump, b.flock[k].at.distance_to(was[k]))
		if words != "":
			trips += 1
			empty += int(words.contains("nothing"))
	print("two birds, two hours: %d trips, %.0f%% empty, %s" % [trips, 100.0 * empty / trips, c.bag])
	check(b.flock.size() == 2, "both fly")
	check(trips > 230 and trips < 300, "about once a minute each, got %d" % trips)
	check(absf(float(empty) / trips - 0.2) < 0.09, "a fifth brings nothing")
	check(c.count("stick") > trips * 0.5 and BIRDS.SEEDS.all(func(id: String) -> bool: return c.count(id) > 0), "sticks and every kind of seed")
	check(jump <= BIRDS.SPEED / 60 + 3.1, "they fly smoothly, worst step %.1f" % jump)
	b.assign(1, party)
	b.step(0.1, c)
	check(b.flock.size() == 1 and 163 in party, "one that goes back to your party stops")
	# Wheat brings the birds.
	c.bag = {"wheat": 2}
	check(c.any_food() and c.any_berry() == "", "wheat is food, not a berry")
	c.bowls = [{"food": "empty", "meal": 0, "honey": 0}] as Array[Dictionary]
	check(c.fill("wheat", 0) != "" and c.has_food(0) and c.count("wheat") == 1, "it goes in the bowl")
	var l := LURE.new()
	l.dice.seed = 4
	var who := {}
	for i in 3000:
		c.bowls = [{"food": "wheat", "meal": 5, "honey": 0}] as Array[Dictionary]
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
	m.show("bag")
	check(m.tabs() == ["Food", "Seeds", "Crafting", "Key items", "Upgrades"] and m.entries(c, [], FARM.new()) == ["oran", "cheri", "lum"], "berries are in the Food tab")
	m.turn(1)
	check(m.entries(c, [], FARM.new()).is_empty(), "no seeds yet")
	for id: String in ["oran_seed", "wheat_seed", "flower"]:
		c.add(id, 1)
	check(m.entries(c, [], FARM.new()) == ["oran_seed", "wheat_seed", "flower"], "seeds have their own tab")
	m.turn(1)
	check(m.entries(c, [], FARM.new()) == ["stick", "stone"], "sticks and stones are in the Crafting tab")
	m.show("craft")
	check(m.entries(c, [], FARM.new()) == ["make_bowl", "make_torch", "make_plank", "make_net", "make_trap"], "the bag by the fire only shows what you can make")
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
	# Filters and sorting, wherever you choose a Pokémon.
	var owned := [133, 7, 16, 4, 495, 147]
	m.show("party")
	check(m.arrange(owned, {}, {}) == owned, "they stand in the order they came")
	m.move(Vector2.UP, 6)
	check(m.chip == 0, "up from the top row goes to the filters")
	m.turn_chip(0, owned)
	check(m.gen == 1 and m.arrange(owned, {}, {}) == [133, 7, 16, 4, 147], "generation 1")
	m.turn_chip(0, owned)
	check(m.gen == 5 and m.arrange(owned, {}, {}) == [495], "then 5, the next one you have someone of")
	m.turn_chip(0, owned)
	m.turn_chip(1, owned)
	check(m.type == "normal" and m.arrange(owned, {}, {}) == [133, 16], "a second type would count too")
	m.type = ""
	m.turn_chip(2, owned)
	check(m.arrange(owned, {16: 9, 4: 5}, {}) == [16, 4, 7, 133, 147, 495], "by level, and then by number")
	m.turn_chip(2, owned)
	check(m.arrange(owned, {}, {}) == [4, 7, 16, 133, 147, 495], "by number")
	m.turn_chip(2, owned)
	check(m.arrange(owned, {}, {147: 3, 7: 1}) == [147, 7, 4, 16, 133, 495], "by hearts")
	m.show("team")
	check(m.sort == "hearts" and m.gen == 0 and m.type == "" and m.picks(), "the sorting stays, the filters don't")
	m.sort = ""
	for what: Array in [["house", 0], ["station", 3], ["nursery", 1], ["nursery", 2], ["mine", 0], ["loom", 0], ["market", 0], ["spinda", 0]]:
		m.show(what[0])
		m.turn(what[1])
		check(m.picks() and m.hit(m.chip_box(1).get_center(), 4) == ["chip", 1], "the filters are there too: %s" % [what])
	# The attacks on the face buttons.
	var g := {"level": 30, "points": 0, "hp": 1.0}
	var keys := MOVES.keyed(7, g)
	check(keys.size() == 4 and keys.filter(func(one: String) -> bool: return one != "") == MOVES.known(7, g), "first each attack takes a button")
	MOVES.swap(7, g, 0, 2)
	check(MOVES.keyed(7, g)[2] == keys[0] and MOVES.keyed(7, g)[0] == keys[2], "two change places")
	m.show("party")
	m.show_keys(7)
	check(m.open == "keys" and m.columns() == 2 and m.back() and m.open == "party" and m.who == 0, "and B goes back")
	m.show("bag")
	m.move(Vector2.UP, 3)
	check(m.on_tabs, "up from the top row goes to the tabs")
	m.move(Vector2.RIGHT, 3)
	check(m.tab == 1 and m.on_tabs, "right goes to the next tab")
	m.move(Vector2.DOWN, 2)
	check(not m.on_tabs, "down goes back to the things")
	check(m.hit(MENU.CROSS.get_center(), 3)[0] == "close" and m.hit(Vector2(5, 340), 3)[0] == "close", "the cross and outside both close")
	check(m.hit(MENU.cell_box(1).get_center(), 3) == ["cell", 1] and m.hit(MENU.cell_box(5).get_center(), 3)[0] == "", "touch finds the things")
	check(Rect2(0, 0, 412, 360).encloses(MENU.PANEL) and MENU.PANEL.encloses(MENU.USE) and MENU.PANEL.encloses(MENU.cell_box(7)), "it all fits")


## Drawing roads on the land, clearing the way, making them, and dropping the plan.
func clearing() -> void:
	var f := start_over()
	var before := KINDLE.trees().size()
	# A shaky finger, from just beside the main road into the forest.
	var d := stroke(f, "road", [Vector2(960, 590), Vector2(962, 660), Vector2(955, 730), Vector2(1000, 790), Vector2(1100, 800), Vector2(1240, 790)])
	check(f.plans.road.size() == 1 and not d.drawing, "one stroke is one road, got %d: %s" % [f.plans.road.size(), d.why])
	var line: PackedVector2Array = f.plans.road[0]
	check(line[0].distance_to(Vector2(960, 590)) < DRAFT.STEP + 1, "it starts where you put your finger, got %s" % line[0])
	check(line[-1].distance_to(Vector2(1240, 790)) < DRAFT.STEP + 1, "and ends where you let go")
	var bend := 0.0
	for i in range(1, line.size() - 1):
		bend = maxf(bend, absf((line[i] - line[i - 1]).angle_to(line[i + 1] - line[i])))
	check(bend < 0.6, "without sharp corners, %.2f" % bend)
	check(f.lines.is_empty() and not KINDLE.on_soil(Vector2(1100, 798)) and KINDLE.trees().size() == before, "a plan changes nothing")
	# Branches, undo, cancel.
	stroke(f, "road", [Vector2(1100, 806), Vector2(1100, 900)])
	check(f.plans.road.size() == 2 and KINDLE.gap_to_line(line, f.plans.road[1][0]) < 2, "a second one joins the first")
	f.undo_plan("road")
	check(f.plans.road.size() == 1, "undo takes back the last one")
	stroke(f, "road", [Vector2(400, 700), Vector2(410, 705)])
	check(f.plans.road.size() == 1, "a slip of the finger is no road")
	var way := f.in_way("road").size()
	check(way > 2, "there are trees in the way, %d" % way)
	f.cancel_plan("road")
	check(f.plans.road.is_empty() and f.in_way("road").is_empty(), "Cancel roadplan: gone")
	check(f.road_needs([4]) != "", "without a plan there is nothing to build")
	# Not through things.
	d = stroke(f, "road", [Vector2(1040, 700), Vector2(1040, 608)])
	check(d.why == "" and f.plans.road.size() == 1, "a road goes on under a bush: " + d.why)
	f.cancel_plan("road")
	d = stroke(f, "road", [Vector2(1300, 700), Vector2(1700, 700)])
	check(d.why.contains("river"), "and at the river: " + d.why)
	d = stroke(f, "road", [Vector2(400, 300), Vector2(400, 20)])
	check(d.why.contains("mountain"), "and at the mountain: " + d.why)
	f.cancel_plan("road")
	# Clearing and building.
	stroke(f, "road", [Vector2(960, 590), Vector2(962, 660), Vector2(955, 730), Vector2(1000, 790), Vector2(1100, 800), Vector2(1240, 790)])
	check(f.road_needs([133, 4]).contains("tree"), "first the trees: " + f.road_needs([133, 4]))
	var spot: Vector2 = f.plans.road[0][20]
	check(f.actions(spot, CAMP.new(), []).is_empty(), "no fire between the trees")
	while not f.in_way("road").is_empty():
		f.fell(f.in_way("road")[0])
	check(KINDLE.trees().size() == before - way, "%d trees are gone" % way)
	check(f.road_needs([133]) != "" and f.road_needs([133, 4]) == "", "then it takes a fire Pokémon")
	check(f.actions(spot, CAMP.new(), [])[0].id == "burn", "on the line you can do it with A")
	f.build_roads()
	check(f.plans.road.is_empty() and f.lines.size() == 1 and KINDLE.on_soil(spot) and KINDLE.ground(spot) == 1.0, "a road of dirt")
	# You can walk it.
	var k := KINDLE.new()
	k.at = Vector2(930, KINDLE.road_y(930))
	for p: Vector2 in f.lines.road1:
		k.goal = p
		for i in 300:
			k.walk(Vector2.ZERO, 1 / 60.0)
			if k.goal == null:
				break
		check(k.at.distance_to(p) < 12, "you can reach %s, got to %s" % [p, k.at])
	stroke(f, "road", [Vector2(300, 700), Vector2(380, 820)])
	var save := SAVE.fresh()
	f.store_in(save)
	KINDLE.store_spots(save)
	save = SAVE.migrate(JSON.parse_string(JSON.stringify(save)))
	start_over()
	check(KINDLE.trees().size() == before and not KINDLE.on_soil(spot), "a new game has its forest back")
	var back := start_over(save)
	check(KINDLE.on_soil(spot) and back.lines.keys() == ["road1"] and back.plans.road.size() == 1 and KINDLE.trees().size() == before - way, "roads and plans are saved")
	check(back.remove_road("road1", CAMP.new())[0] and not KINDLE.on_soil(spot), "a road can go again")

	# A town from before all this: everything can be reached.
	f = old_town()
	k.at = Vector2(930, KINDLE.road_y(930))
	for p: Vector2 in Array(SAVE.OLD_ROADS.farm) + Array(SAVE.OLD_ROADS.door).slice(0, 2) + [Vector2(1182, 704), Vector2(1125, 780), Vector2(950, 712)] + Array(SAVE.OLD_ROADS.lane):
		k.goal = p
		for i in 400:
			k.walk(Vector2.ZERO, 1 / 60.0)
			if k.goal == null:
				break
		check(k.at.distance_to(p) < 14, "in an old town you can reach %s, got to %s" % [p, k.at])
	for i in f.plots.size():
		check(f.place(i).distance_to(KINDLE.keep_off(f.place(i) + Vector2(0, 16))) < FARM.BED_REACH, "you can stand at plot %d" % i)
	start_over()


func paving() -> void:
	var f := old_town()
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
	var road := Vector2(1050, 778)
	var along := Vector2(1, 0.02)
	var grass := Vector2(600, 672)
	check(absf(pace.call(road, along) - 1) < 0.02, "1.0 on dirt, got %.2f" % pace.call(road, along))
	check(absf(pace.call(grass, Vector2.RIGHT) - 0.75) < 0.02, "0.75 on grass, got %.2f" % pace.call(grass, Vector2.RIGHT))
	check(f.road_at(Vector2(945, 880)) == "lane" and f.road_at(Vector2(1030, 776)) == "farm" and f.road_at(Vector2(300, 400)) == "", "you stand on a road or you don't")
	check(not f.lay("", "wood", c)[0], "no planks on the grass")
	c.bag = {"stone": 10}
	check(not f.lay("farm", "stone", c)[0] and c.count("stone") == 10, "too few stones, and nothing is lost")
	for id: String in ["farm", "lane", "mine", "door"]:
		var wood: int = f.cost_of(id, "wood").log
		var stone: int = f.cost_of(id, "stone").stone
		print("%s: %d logs or %d stones" % [id, wood, stone])
		check(absi(wood * 2 - stone) <= 1 and stone >= 10 and stone <= 80, "a fair price")
		c.bag = {"log": wood}
		check(f.lay(id, "wood", c)[0] and c.bag.is_empty() and KINDLE.ground(KINDLE.road_line(id)[10]) == 1.25, "wood on " + id)
		check(not f.can_lay(id, "wood") and f.can_lay(id, "stone"), "then only stone is better")
	check(absf(pace.call(road, along) - 1.25) < 0.03, "1.25 on wood, got %.2f" % pace.call(road, along))
	c.bag = {"stone": 999}
	for id: String in ["farm", "lane", "mine"]:
		f.lay(id, "stone", c)
		check(KINDLE.ground(KINDLE.road_line(id)[10]) == 1.5 and not f.can_lay(id, "stone"), "stone on " + id)
	check(absf(pace.call(road, along) - 1.5) < 0.03, "1.5 on stone, got %.2f" % pace.call(road, along))
	check(KINDLE.ground(KINDLE.CENTRE + Vector2(0, 50)) == 1 and KINDLE.ground(grass) == 0.75, "the ring stays soil")
	# From stone onto the grass and back, the picture never jerks.
	var k := KINDLE.new()
	k.at = Vector2(1040, 778)
	var camera := [k.at, Vector2.ZERO]
	var was := Vector2.ZERO
	var worst := 0.0
	for i in 160:
		k.walk(Vector2(0.7, 1) if i < 80 else Vector2(0.7, -1), 1 / 60.0)
		var seen: Vector2 = camera[0]
		camera = KINDLE_VIEW.follow(camera[0], camera[1], k.at, 1 / 60.0)
		worst = maxf(worst, (camera[0] - seen).distance_to(was))
		was = camera[0] - seen
	check(worst < 0.42, "a jerk of %.2f" % worst)
	c.bag = {}
	var goes: int = f.cost_of("lane", "stone").stone
	var wood: int = f.cost_of("lane", "wood").log
	f.remove_road("lane", c)
	check(c.bag == {"log": wood, "stone": goes} and not f.lines.has("lane"), "a road that goes gives back its wood and stones")
	var save := SAVE.fresh()
	f.store_in(save)
	save = SAVE.migrate(JSON.parse_string(JSON.stringify(save)))
	start_over()
	check(KINDLE.surface.is_empty(), "a new game has dirt roads")
	var back := start_over(save)
	check(back.surface == f.surface, "it is saved")
	start_over()


func regrowing() -> void:
	var f := start_over()
	var far := Vector2(60, 1000)
	var before := KINDLE.trees().size()
	stroke(f, "road", [Vector2(960, 590), Vector2(962, 660), Vector2(955, 730), Vector2(1000, 790), Vector2(1100, 800), Vector2(1240, 790)])
	var road: Array = f.in_way("road")
	for t: Dictionary in road:
		f.fell(t)
	f.build_roads()
	var other: Array = KINDLE.trees().filter(func(t: Dictionary) -> bool: return t.at.distance_to(far) > 200 and t.at.x < 600)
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
	f = start_over(SAVE.migrate(JSON.parse_string(JSON.stringify(save))))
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
	stroke(f, "road", [Vector2(300, 600), Vector2(330, 760), Vector2(420, 860)])
	var lane: Array = f.in_way("road")
	check(lane.size() > 0, "a second plan, %d trees" % lane.size())
	for t: Dictionary in lane:
		f.fell(t)
	pass_time.call(f, 1100, far)
	check(f.in_way("road").is_empty(), "a place you are clearing stays clear")
	f.cancel_plan("road")
	pass_time.call(f, 2, far)
	check(lane.all(func(t: Dictionary) -> bool: return not KINDLE.is_felled(t)), "until you drop the plan")
	# Nor in a house or a bed.
	var t: Dictionary = KINDLE.trees().filter(func(x: Dictionary) -> bool: return x.at.distance_to(Vector2(420, 800)) < 90)[0]
	f.fell(t)
	KINDLE.spots.pot = t.at + Vector2(6, 0)
	pass_time.call(f, 1100, far)
	check(KINDLE.is_felled(t), "no tree through the pot")
	start_over()


func building() -> void:
	var f := start_over()
	var c := CAMP.new()
	check(f.house_needs(c, [1, 4]) != "", "no builder, no house")
	c.add("plank", 23)
	check(f.house_needs(c, [252]) != "", "23 planks are too few")
	c.add("plank", 1)
	check(f.house_needs(c, [390]) == "", "24 planks and Chimchar will do")
	f.raise_house(c, Vector2(500, 700))
	check(f.house and c.count("plank") == 0 and KINDLE.spot("house") == Vector2(500, 700) and KINDLE.spot("crate").distance_to(Vector2(500, 700)) < 90, "it stands where you want it, with its crate")
	# A channel, drawn from the river along the beds.
	f = old_town()
	check(not f.dig(c, [252])[0], "first draw it")
	stroke(f, "ditch", [Vector2(1300, 899), Vector2(1100, 899)])
	check(f.plans.ditch.size() == 1 and not f.dig(c, [252])[0], "water has to come from somewhere")
	f.cancel_plan("ditch")
	var d := stroke(f, "ditch", [Vector2(1390, 899), Vector2(1300, 899), Vector2(1190, 899)])
	check(f.plans.ditch.size() == 1 and KINDLE.river_gap(f.plans.ditch[0][0]) < 2, "it starts in the river, %s" % d.why)
	check(f.metres() > 1 and f.metres() < 6, "%d metres" % f.metres())
	var cost := f.ditch_cost()
	c.bag = cost.duplicate()
	c.add("stick", 3)
	while not f.in_way("ditch").is_empty():
		f.fell(f.in_way("ditch")[0])
	check(not f.dig(c, [1])[0], "it needs a builder")
	check(f.dig(c, [252])[0] and c.bag == {"stick": 3}, "10 sticks and 5 logs a metre: %s" % cost)
	check(range(12).filter(f.irrigated) == [0, 1, 2, 3], "it waters the four beds beside it, got %s" % [range(12).filter(f.irrigated)])
	stroke(f, "ditch", [Vector2(1196, 899), Vector2(1080, 899)])
	c.bag = {"stick": 99, "log": 99}
	while not f.in_way("ditch").is_empty():
		f.fell(f.in_way("ditch")[0])
	check(f.dig(c, [252])[0] and f.ditches.size() == 2, "and a second piece goes on from the first")
	LAYOUT.move("bed:0", Vector2(1100, 560), f)
	check(not f.irrigated(0), "a bed that moves away is dry")
	check(f.ditch_at(Vector2(1250, 905)) >= 0 and f.ditch_at(Vector2(600, 700)) < 0, "you can find it again")
	f.fill_ditch(f.ditch_at(Vector2(1250, 905)), c)
	check(f.ditches.size() == 1, "and fill it in")
	start_over()


func torches() -> void:
	var f := start_over()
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
	var back := start_over(SAVE.migrate(JSON.parse_string(JSON.stringify(save))))
	check(back.torches == f.torches, "they still burn after a save")
	check(back.torch_action(spot + Vector2(0, 12))[0].id == "take", "and you can take one")
	var had := c.count("torch")
	back.take_torch(0, c)
	check(c.count("torch") == had + 1 and spot not in back.lit(), "back into your bag")
	# Along the middle of a road you still get past.
	back.torches = [Vector2(1000, KINDLE.road_y(1000))] as Array[Vector2]
	back.tell_land()
	var k := KINDLE.new()
	k.at = Vector2(900, KINDLE.road_y(900))
	for i in 200:
		k.walk(Vector2.RIGHT, 1 / 60.0)
	check(k.at.x > 1100, "a torch in the middle of the road doesn't stop you, got to %.0f" % k.at.x)
	start_over()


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
	s.earn("item", 20)
	check(s.level == 4 and s.points == 102 - s.needed(3) - s.needed(4), "20 sticks are several levels at once, now %d and %d" % [s.level, s.points])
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
	check(c.earned.harvest == berries and c.earned.seed == c.count("oran_seed"), "each berry and each seed counts")
	c.earned.clear()
	for i in 2000:
		c._find("river")
		c._find("tree")
	check(c.earned.stone == c.count("stone") and c.earned.item >= c.count("stick") + c.count("log"), "stones are for mining, sticks and logs for harvesting")


func daylight() -> void:
	var s := SKY.new()
	check(s.is_dark() and s.day() == 1, "you wake up at night")
	var light := SKY.light(s.hour())
	check(light[0] == 1.0 and light[1] == 0.5 * 0.75 and light[2] == Color.WHITE, "the night is a quarter darker than it was")
	check(is_equal_approx(SKY.light(18.0)[1], 0.9 * 0.75) and is_equal_approx(SKY.light(19.5)[1], 0.68 * 0.75), "and so is the evening")
	check(SKY.sun(3.0).z == 0 and SKY.sun(21.0).z == 0 and SKY.sun(13.0).z > 0.3, "the sun only shines by day")
	check(SKY.sun(8.0).x < -0.8 and absf(SKY.sun(13.0).x) < 0.01 and SKY.sun(18.0).x > 0.8, "shadows to the left, then short, then to the right")
	for i in range(1, 24 * 60):
		var step := SKY.sun(i / 60.0) - SKY.sun((i - 1) / 60.0)
		check(SKY.sun(i / 60.0).z * SKY.sun((i - 1) / 60.0).z == 0 or step.length() < 0.02, "they turn smoothly at %.2f" % (i / 60.0))
	check(SKY.light(12.0)[0] == 0.0 and SKY.light(12.0)[1] == 1.0, "noon is bright")
	var last := SKY.light(0.0)
	for i in range(1, 24 * 60 + 1): # minute by minute, all round the clock
		var now := SKY.light(i / 60.0)
		check(absf(now[0] - last[0]) < 0.02 and absf(now[1] - last[1]) < 0.012 and absf(now[2].b - last[2].b) < 0.01, "the light changes smoothly at %.2f" % (i / 60.0))
		last = now
	s.step(SKY.HOUR * 24)
	check(is_equal_approx(s.hour(), SKY.START) and s.day() == 2, "a day later")
	s.hours = 22.0
	s.step(8 * SKY.HOUR)
	check(is_equal_approx(s.hour(), 6.0) and s.day() == 2, "eight hours later")
	s.hours = 31.35
	check(s.words() == "07:20" and s.day() == 2, "it reads 07:20, got " + s.words())


func own_house() -> void:
	var f := start_over()
	var h := HOME.new()
	h.load_from(SAVE.fresh())
	var c := CAMP.new()
	var here := KINDLE.SPOTS.home + Vector2(0, -18) as Vector2
	if LAYOUT.why_not("home", here, f) != "": # the nearest place that is free
		for i in 400:
			var at := here + Vector2.from_angle(i * 0.7) * i * 0.4
			if LAYOUT.why_not("home", at, f) == "":
				print("a house fits %.0f units from where it was" % at.distance_to(here))
				here = at.round()
				break
	c.bag = {"stick": 39}
	check(h.needs(c, KINDLE.START) != "", "39 sticks are too few")
	check(KINDLE.bench() == KINDLE.SPOTS.bag, "the bag is by the fire")
	check(LAYOUT.why_not("home", here, f) == "", "there is room above the road: " + LAYOUT.why_not("home", here, f))
	for want: Array in [["stick", 40], ["plank", 60], ["stone", 500]]:
		c.bag = {want[0]: want[1]}
		check(h.stage == 0 or h.needs(c, KINDLE.START) != "", "a better one takes you there")
		check(h.needs(c, here + Vector2(0, 40)) == "", "%d %s will do" % [want[1], want[0]])
		h.build(c)
		if h.stage == 1:
			LAYOUT.put("home", here, f)
		check(c.bag.is_empty(), "and are used up")
	check(h.stage == 3 and h.finished() and h.needs(c, here) != "", "three houses, one after the other")
	var table := KINDLE.spot("table")
	var chest := KINDLE.spot("chest")
	check(KINDLE.bench() == table and not KINDLE.spots.has("bag"), "the bag has made way for the table")
	check(c.action(table + Vector2(0, 26), false).get("id", "") == "bag" and c.action(KINDLE.SPOTS.bag + Vector2(0, 20), false).get("id", "") != "bag", "you craft at the table now")
	check(h.actions(HOME.door() + Vector2(0, 14), c)[0].id == "sleep" and h.actions(chest + Vector2(0, 22), c)[0].id == "chest", "a door and a chest")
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
	for spot: Vector2 in [HOME.door() + Vector2(0, 14), table + Vector2(4, 24), chest + Vector2(-2, 22)]:
		k.goal = spot
		for i in 300:
			k.walk(Vector2.ZERO, 1 / 60.0)
		check(k.at.distance_to(spot) < 14, "you can reach %s, got to %s" % [spot, k.at])
	for b: Dictionary in KINDLE.BUSHES:
		check(KINDLE.keep_off(b.at + Vector2(0, 30)).distance_to(b.at + Vector2(0, 30)) < 6, "the %s bush can still be picked" % b.id)
	start_over()


func mining() -> void:
	var m := MINE.new()
	var c := CAMP.new()
	m.dice.seed = 3
	var party := [133, 511, 190, 513, 515, 390, 7]
	check(MINE.eligible(party) == [511, 513, 515], "only the three elemental apes mine")
	for i in 3:
		m.assign(m.hands.size(), party)
	check(m.numbers() == [511, 513, 515] and party == [133, 190, 390, 7], "three at work, got %s" % [m.numbers()])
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
	check(m.cracked() and m.strikes >= 50 and cracks == 1, "it cracks once, after 50 that worked")
	check(tries > 24 and tries < 45, "half of the tries work")
	check(absf(m.stones / float(m.strikes) - 3) < 0.6 and m.earned.stone == m.stones, "1 to 5 stones each")
	var middle := Vector2(KINDLE.MINE_X, KINDLE.cliff(KINDLE.MINE_X) + 30)
	check(m.actions(middle)[0].id == "crack" and m.actions(middle + Vector2(70, 0))[0].id == "mine", "the crack is in the middle")
	m.open = true
	check(m.actions(middle)[0].id == "cave" and not m.cracked() and m.look() == 5, "then there is a cave")
	var count := m.strikes
	for i in 1800:
		m.step(1.0)
	check(m.strikes > count + 20, "mining goes on behind the open wall, and is counted: %d" % m.strikes)
	var by_crate := KINDLE.spot("stones") + Vector2(0, 16)
	var full := m.stones
	check(m.heap() == 3 and m.actions(by_crate)[0].id == "stones", "the crate is full of stones")
	m.take(c)
	check(c.count("stone") == full and m.stones == 0 and m.heap() == 0 and m.actions(by_crate).all(func(a: Dictionary) -> bool: return a.id != "stones"), "and all of them go into your bag")
	m.stones = 7
	m.faster = 0.5
	check(m.time() == 30, "skill makes it quicker")
	var save := SAVE.fresh()
	m.store_in(save)
	var back := MINE.new()
	back.load_from(SAVE.migrate(JSON.parse_string(JSON.stringify(save))))
	check(back.open and back.strikes == m.strikes and back.stones == 7 and back.numbers() == m.numbers(), "it is saved")
	back.assign(0, party)
	check(511 in party and back.hands.size() == 2, "and they come back")
	# You can walk up to it.
	old_town()
	var k := KINDLE.new()
	k.at = Vector2(702, 500)
	for spot: Vector2 in Array(KINDLE.road_line("mine")) + [middle + Vector2(-90, 10), middle + Vector2(90, 10), KINDLE.spot("stones") + Vector2(-8, 18), middle]:
		k.goal = spot
		for i in 200:
			k.walk(Vector2.ZERO, 1 / 60.0)
		check(k.at.distance_to(spot) < 14, "you can reach %s, got to %s" % [spot, k.at])
	start_over()
	# The cutscene.
	var s := CAVE.new()
	var seen: Array[String] = []
	var seconds := 0.0
	while not s.over() and seconds < 60:
		s.step(1 / 60.0)
		seconds += 1 / 60.0
		if s.caption() != "" and (seen.is_empty() or seen[-1] != s.caption()):
			seen.append(s.caption())
	check(seen.size() == 9 and absf(seconds - 41.5) < 0.5 and seen[-1].contains("Pokédex"), "all 9 lines in %.1f seconds, got %s" % [seconds, seen])
	s = CAVE.new()
	for i in 30:
		s.next_line()
		s.step(0.01)
	check(s.over(), "it can be skipped line by line")


func wild_ones() -> void:
	var f := old_town()
	var c := CAMP.new()
	for kind: String in WILD.KINDS:
		for dex: int in WILD.KINDS[kind]:
			check(WALKER.has(dex) and LURE.NAMES.has(dex), "%d can walk and has a name" % dex)
	var here := {}
	for kind: String in WILD.KINDS:
		here[kind] = WILD.make(kind)
		here[kind].dice.seed = 9
		check(not here[kind].draws(f, 0), "nothing draws a %s one yet" % kind)
	var miners := 2
	f.plant(8, "oran")
	check(here.bug.draws(f, 0) and not here.normal.draws(f, 0), "a berry tree draws bugs")
	f.plant(0, "wheat")
	check(here.normal.draws(f, 0) and here.rock.draws(f, 1), "wheat the normal ones, the cave the rocks")
	for at: Vector2 in SAVE.OLD_FLOWERS:
		f.flowers.append(at)
	f.plant(9, "lum")
	f.plant(10, "lum")
	for want: Array in [["bug", 0.075], ["normal", 0.025], ["rock", 0.1], ["bee", 0.1]]: # three trees, one field, two miners, ten flower beds
		var w: RefCounted = here[want[0]]
		var came := 0
		var who := {}
		for i in 20000:
			w.phase = WILD.Phase.NONE
			if w.step(15.0, f, miners, c, KINDLE.START, []) == "came":
				came += 1
				who[w.dex] = true
				check(KINDLE.keep_off(w.at).distance_to(w.at) < 6, "it stands free at %s" % w.at)
		print("%s: %.2f%% of the checks, %d kinds" % [want[0], came / 200.0, who.size()])
		check(absf(came / 20000.0 - want[1]) < 0.006 and who.size() == WILD.KINDS[want[0]].size(), "the chance of a %s one" % want[0])
		for i in 2000:
			w.phase = WILD.Phase.NONE
			check(w.step(15.0, f, miners, c, KINDLE.START, WILD.KINDS[want[0]]) != "came", "never one you have")
	f.flowers = [SAVE.OLD_FLOWERS[3]] as Array[Vector2]
	check(is_equal_approx(here.bee.chance(f), 0.01), "1% for a single flower")
	for i in 30:
		f.flowers.append(Vector2(300 + i * 20, 900))
	check(is_equal_approx(here.bee.chance(f), 0.1), "and never more than 10%")
	# It comes to where the trees are now.
	f.clear_plot(9)
	f.clear_plot(10)
	LAYOUT.move("hole:8", Vector2(1100, 560), f)
	here.bug.look_round(f)
	here.bug.appear(10)
	check(here.bug.at.distance_to(Vector2(1100, 560)) < 60, "it goes to the tree where it stands now")
	# It walks about, eats when you feed it, and stays as often as the fire says.
	var w: RefCounted = here.bug
	w.phase = WILD.Phase.NONE
	w.appear(10)
	var far := 0.0
	for i in 60 * 40:
		var was: Vector2 = w.at
		w.step(1 / 60.0, f, 0, c, KINDLE.START, [])
		far += w.at.distance_to(was)
	check(far > 80 and w.phase == WILD.Phase.ROAMING, "it walks about, %.0f units" % far)
	check(w.can_feed(w.at + Vector2(20, 0)) and not w.can_feed(w.at + Vector2(80, 0)), "you can feed it from close by")
	c.sticks = 5
	var stayed := 0
	for i in 2000:
		w.appear(10)
		w.feed(w.at + Vector2(20, 0))
		stayed += int(w.step(3.0, f, 0, c, KINDLE.START, []) == "caught")
	check(absf(stayed / 2000.0 - 0.5) < 0.04, "half of them stay with five sticks, %.2f" % (stayed / 2000.0))
	stayed = 0
	for i in 2000:
		w.appear(10)
		w.feed(w.at + Vector2(20, 0), true)
		stayed += int(w.step(3.0, f, 0, c, KINDLE.START, []) == "caught")
	check(absf(stayed / 2000.0 - 0.8) < 0.04, "with Forest Stew 30 points more, %.2f" % (stayed / 2000.0))
	w.appear(10)
	for i in 60 * 90:
		w.step(1 / 60.0, FARM.new(), 0, c, KINDLE.START, [])
	check(not w.here(), "and else it is gone after a while")
	start_over()


## The notice board: when notes go up, what they ask for and what they pay.
func notes() -> void:
	var c := CAMP.new()
	var t := TOWN.new()
	check(t.to_build([]) == ["board", "pot"] and t.needs("board", c) != "", "a board isn't free")
	c.bag = {"plank": 6, "stick": 4}
	check(t.needs("board", c) == "", "6 planks and 4 sticks are enough")
	t.build("board", c)
	check(c.bag.is_empty() and t.to_build([]) == ["pot"], "and they are used")
	var place: Vector2 = KINDLE.SPOTS.board
	LAYOUT.put("board", place, start_over())
	check(KINDLE.keep_off(place) != place, "you can't walk through it")
	var front := KINDLE.keep_off(place + Vector2(0, 16))
	check(t.actions(front)[0].id == "board" and t.actions(KINDLE.START).is_empty(), "you read it in front of it")

	var b := BOARD.new()
	b.dice.seed = 3
	var bare := {"wheat": false, "pot": false, "places": ["river"], "torches": []}
	check(b.due(22.0) and not b.write(22.0, [], bare) and b.due(22.0), "without Pokémon there is nobody to ask")
	check(b.write(22.0, [133], bare) and b.notes.size() >= 2, "one Pokémon asks for more than one thing")
	check(not b.due(30.9) and b.due(31.0) and BOARD.morning(31.0) == BOARD.morning(54.9), "new notes at 07:00 and not before")
	var full := {"wheat": true, "pot": true, "places": ["river", "house", "birdhouse", "mountain"], "torches": [BOARD.where("river")]}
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
	check(seen.size() == 11, "everything is asked for sometimes, got %s" % seen)
	check(absf(seeds / float(all) - 0.5) < 0.03, "half of them pay in seeds")
	check(BOARD.counted("oran", 1) == "1 Oran Berry" and BOARD.counted("flower", 1) == "1 Flower Seed" and BOARD.counted("stick", 8) == "8 Sticks", "one berry, more berries")

	# Every heart asks for more, and every day has something easy and something harder (owner, 0.22.0).
	for id: String in BOARD.ASKS[0]:
		for k in range(1, BOARD.ASKS.size()):
			check(BOARD.ASKS[k][id][0] > BOARD.ASKS[k - 1][id][1] and BOARD.ASKS[k][id][1] >= BOARD.ASKS[k][id][0], "%s: heart %d asks for more than the one before" % [id, k + 1])
	b.hearts = {7: 2, 4: 4, 1: 5, 16: 1, 52: 3}
	var hard := {}
	full.merge({"loom": true, "honey": true})
	seen = {}
	for i in 3000:
		b.write(31.0 + (4000 + i) * 24, [133, 7, 4, 1, 16, 52], full if i % 2 == 0 else bare)
		check(b.notes[0].hard == 1 and b.notes[1].hard > 1, "one easy, one harder")
		for n in b.notes:
			hard[n.hard] = true
			seen[n.what] = true
			check(n.hard == b.next_heart(n.dex) or n == b.notes[0] or n == b.notes[1], "as hard as its next heart")
			check(n.what == "torch" or n.amount >= BOARD.ASKS[n.hard - 1][n.what][0] and n.amount <= BOARD.ASKS[n.hard - 1][n.what][1], "as many as the table says")
			check(BOARD.words(n).length() + 14 < 52, "it fits: " + BOARD.words(n))
			check(i % 2 == 0 or n.what not in ["string", "honey", "stew"], "nothing you can't have yet")
	check(hard.size() == 5 and seen.size() == 13, "all five kinds, and everything is asked for: %s %s" % [hard.keys(), seen.keys()])
	b.hearts = {}
	b.write(200000.0, [133], bare)
	check(b.notes[0].hard == 1 and b.notes[1].hard == 2, "also with one Pokémon")
	b.hearts = {}

	b.notes = [{"dex": 7, "what": "oran", "amount": 5, "place": "", "pay": "lum_seed", "much": 2, "done": false, "hard": 1}, {"dex": 16, "what": "torch", "amount": 1, "place": "birdhouse", "pay": "harvest", "much": 60, "done": false, "hard": 2}] as Array[Dictionary]
	c.bag = {"oran": 4}
	check(not b.hand_in(0, c, [])[0] and c.count("oran") == 4 and b.open_notes() == 2, "four berries are too few, and you keep them")
	c.add("oran", 2)
	check(b.hand_in(0, c, [])[0] and c.bag == {"oran": 1, "lum_seed": 2} and b.hearts == {7: 1}, "five are enough, for seeds and a heart")
	check(not b.hand_in(0, c, [])[0] and c.count("lum_seed") == 2, "a note pays once")
	check(not b.hand_in(1, c, [Vector2(1200, 560)])[0], "a torch somewhere else is no good")
	check(b.hand_in(1, c, [KINDLE.spot("birdhouse") + Vector2(30, 20)])[0] and b.open_notes() == 0, "one by the birdhouse is")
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
	check(back.notes.is_empty() and there.built.is_empty(), "a save from 0.13.0 has neither")
	var skill := SKILLS.make("harvest")
	check(skill.gain(60) and skill.level > 1, "experience from a note counts")


## The pot: what goes in, and what each meal does.
func cooking() -> void:
	var c := CAMP.new()
	c.bag = {"oran": 5, "cheri": 5, "lum": 4, "wheat": 5}
	check(not c.can_make("stew") and not c.craft("stew")[0] and c.count("oran") == 5, "four Lum Berries are too few for a stew")
	check(c.craft("ration")[0] and c.count("wheat") == 0 and c.count("ration") == 1 and CAMP.ITEMS.ration.name == "Forest Trail Mix", "5 wheat make a trail mix")
	c.add("lum", 1)
	c.search("cook", "stew")
	check(c.step(3.0, false) == "" and c.searching == "cook", "cooking takes a while")
	c.step(0.1, true)
	check(c.searching == "" and c.count("oran") == 5, "walking off costs nothing")
	c.search("cook", "stew")
	c.step(6.1, false)
	check(c.finished == "cook" and c.searching == "" and c.craft(c.target)[0] and c.bag == {"ration": 1, "stew": 1}, "then there is stew, got %s" % c.bag)
	# Stew in a bowl.
	c.bowls = [{"food": "empty", "meal": 0, "honey": 0}] as Array[Dictionary]
	check(c.action(KINDLE.spot("bowl0") + Vector2(0, 20), false).get("id", "") == "fill", "stew alone can fill a bowl")
	check(c.use("stew", KINDLE.START)[0] and c.bowls[0] == {"food": "stew", "meal": 1, "honey": 0}, "stew goes in a bowl")
	var l := LURE.new()
	l.dice.seed = 5
	var came := {}
	for i in 400:
		for k in 16:
			l.step(1.0, c, KINDLE.START, [])
			if l.phase != LURE.Phase.NONE:
				came[l.dex] = true
				l.phase = LURE.Phase.NONE
				c.bowls[0] = {"food": "stew", "meal": 1, "honey": 0}
	check(came.size() == 6 and came.keys().all(func(dex: int) -> bool: return dex in LURE.COMERS.stew and LURE.NAMES.has(dex)), "six rare ones come for it, got %s" % [came.keys()])
	for dex: int in LURE.COMERS.stew:
		for food: String in ["oran", "cheri", "lum", "wheat"]:
			check(dex not in LURE.COMERS[food], "and for nothing else")
	# Bread is gone; old saves get back what went into it.
	var old := SAVE.migrate({"version": 6, "name": "A", "bag": {"bread": 2, "oran": 1}, "town": {"built": ["pot"], "pantry": {"bread": 1}, "recipe": "bread"}})
	check(old.bag == {"oran": 5, "wheat": 12} and old.town.pantry == {"wheat": 6, "oran": 2}, "what went into the bread: %s %s" % [old.bag, old.town.pantry])
	var t := TOWN.new()
	t.load_from(old)
	check(t.recipe == "stew", "and the order becomes stew")
	var tries := func(hearts: Dictionary) -> int:
		var m := MINE.new()
		m.assign(0, [511])
		m.hearts = hearts
		m.dice.seed = 1
		var done := 0
		for i in 36000:
			var was: float = m.hands[0].time
			m.step(0.1)
			done += int(m.hands[0].time < was)
		return done
	check(tries.call({}) == 60 or tries.call({}) == 59, "60 tries an hour, got %d" % tries.call({}))
	check(absi(tries.call({511: 5}) - 75) <= 1, "75 with five hearts, got %d" % tries.call({511: 5}))
	var m := MENU.new()
	m.show("pot")
	check(m.tabs().is_empty() and m.entries(c, [], FARM.new()) == ["make_stew", "make_ration"], "the pot has two meals")
	m.show("board")
	for i in 3:
		check(MENU.PANEL.encloses(m.box(i)) and not m.box(i).intersects(MENU.USE) and m.hit(m.box(i).get_center(), 3) == ["cell", i], "touch finds the notes")


## A finished farm from 0.12.0, where everything had its own fixed place.
func old_farms() -> void:
	var old := {"version": 3, "name": "Wren", "friends": [133.0, 252.0], "bag": {"oran": 2.0, "scarecrow": 1.0}, "sticks": 5.0, "bowls": [{"food": "oran", "meal": 2.0}], "birdhouse": true, "farm": {"felled": [], "roads": ["farm", "lane"], "made": true, "house": true,
		"scarecrow": true, "metres": 5.0, "plan": "mine", "torches": {"main": 11.0, "farm": 3.0}, "flowers": [0.0, 9.0], "crate": {"lum": 4.0}, "plots": [], "hands": [1.0], "paved": ["main"]}}
	for i in 14:
		old.farm.plots.append({"what": "oran", "stage": 1.0, "wet": false, "time": 0.0})
	var save := SAVE.migrate(JSON.parse_string(JSON.stringify(old)))
	var f := start_over(save)
	var c := CAMP.new()
	c.load_from(save)
	check(c.count("torch") == 14 and f.torches.is_empty(), "14 torches are back in the bag, got %d" % c.count("torch"))
	check(c.count("stick") == 10 and c.count("plank") == 4 and c.count("scarecrow") == 0, "and two scarecrows are sticks and planks again, got %s" % c.bag)
	check(f.lines.keys() == ["farm", "lane", "door"] and f.surface.is_empty() and c.count("stone") > 30 and f.house and KINDLE.ground(Vector2(1036, 778)) == 1, "the roads and the house stand")
	check(f.plans.road.size() == 1 and KINDLE.gap_to_line(f.plans.road[0], Vector2(694, 425)) < 6, "a road that was pointed out is a plan now")
	check(KINDLE.trees().all(func(t: Dictionary) -> bool: return KINDLE.gap_to_line(f.lines.farm, t.at) > 15), "with nothing in the way")
	check(f.plots.size() == 16 and f.plots[0].what == "oran" and f.plots[13].what == "oran" and f.plots[15].what == "" and f.is_tree(8) and not f.is_tree(7), "what grew still grows")
	check(c.count("oran_seed") == 0, "all eight beds stay, got %s" % c.bag)
	check(range(4).all(f.irrigated), "the channel waters the beds beside it, got %s" % [range(8).filter(f.irrigated)])
	check(f.flowers == [Vector2(800, 614), Vector2(1230, 1040)], "flowers stand where they stood, got %s" % [f.flowers])
	for id: String in ["house", "crate", "birdhouse", "bag", "bowl0", "stones"]:
		check(KINDLE.spots.get(id) == KINDLE.SPOTS[id], id + " is where it was")
	check(not KINDLE.spots.has("home") and not KINDLE.spots.has("pot"), "and nothing stands that you didn't build")
	f.water(0)
	f.step(FARM.CYCLE + 1, f.place(0))
	check(f.ripe(0) and f.reap(0).oran == 4, "and can be harvested")
	for key: String in ["skills", "home", "mine", "hours"]:
		check(save.has(key), "the save has " + key)
	# Saved and read once more, nothing changes.
	var again := SAVE.fresh()
	f.store_in(again)
	KINDLE.store_spots(again)
	var was := KINDLE.spots.duplicate()
	var back := start_over(SAVE.migrate(JSON.parse_string(JSON.stringify(again))))
	check(KINDLE.spots == was and back.lines.keys() == f.lines.keys() and back.plots.size() == 16 and back.ditches.size() == 1 and back.hands.size() == 1, "all of it survives a save")
	start_over()


## Lets a bed ripen with nobody near. Returns whether the berries are still there.
func ripens(f: FARM, player: Vector2) -> bool:
	f.plant(0, "oran")
	for cycle in FARM.BED_CYCLES:
		f.water(0)
		f.step(FARM.CYCLE, player)
	return f.ripe(0)


func growing() -> void:
	var f := old_town()
	f.felled = []
	f.dice.seed = 6
	f.plant(0, "oran")
	f.step(500, KINDLE.START)
	check(f.plots[0].stage == 0 and f.thirsty(0), "nothing grows without water")
	f.water(0)
	f.step(149, KINDLE.START)
	check(f.plots[0].stage == 0, "a cycle takes two and a half minutes")
	f.step(2, f.place(0))
	check(f.plots[0].stage == 1 and f.thirsty(0), "then it is thirsty again")
	f.water(0)
	f.step(151, f.place(0))
	check(f.ripe(0) and f.reap(0).oran == 4 and f.plots[0].what == "", "after two it can be harvested")
	for flowers in [0, 10]:
		f.flowers = []
		for i in flowers:
			f.flowers.append(SAVE.OLD_FLOWERS[i])
		var eaten := 0
		for i in 5000:
			eaten += int(not ripens(f, KINDLE.START))
		print("%d flowers: %.1f%% eaten" % [flowers, eaten / 50.0])
		check(absf(eaten / 5000.0 - (0.4 - flowers * 0.03)) < 0.025, "%d flowers" % flowers)
	f.flowers = []
	for i in 200:
		check(ripens(f, f.place(0) + Vector2(20, 20)), "nothing is eaten while you are next to it")
	# A Combee makes it a quarter shorter.
	f.bees = true
	f.plant(2, "wheat")
	f.water(2)
	f.step(112, KINDLE.START)
	check(f.plots[2].stage == 0, "not in 112 seconds")
	f.step(1, KINDLE.START)
	check(f.plots[2].stage == 1, "but in 113")
	f.bees = false
	f.clear_plot(2)
	# Wheat always gives one seed back, and one time in ten it gives two.
	var two := 0
	for i in 20000:
		f.plant(1, "wheat")
		f.plots[1].stage = FARM.BED_CYCLES
		var cut := f.reap(1)
		if cut.wheat != 4 or cut.wheat_seed not in [1, 2] or f.plots[1].what != "":
			check(false, "a bed of wheat, got %s" % cut)
		two += int(cut.wheat_seed == 2)
	print("wheat gives two seeds %.1f%% of the time" % (two / 200.0))
	check(absf(two / 20000.0 - 0.1) < 0.01, "two seeds in 10% of the harvests")
	# A berry tree stays and fruits five more times. The last harvest brings a seed, and then it is gone.
	f.plant(8, "lum")
	for i in 3:
		check(not f.ripe(8), "not yet")
		f.water(8)
		f.step(151, KINDLE.START)
	check(KINDLE.blocks.any(func(b: Array) -> bool: return b[0] == f.place(8)), "you walk round a berry tree")
	for harvest in 6:
		check(f.ripe(8) and f.plots[8].what == "lum", "it has fruit, time %d" % (harvest + 1))
		var got := f.reap(8)
		check(got.lum == 8 and (harvest < 5 or got.get("lum_seed", 0) == 1), "eight berries, got %s" % got)
		if harvest < 5:
			if harvest == 2: # a save remembers how far it is
				var half_way := SAVE.fresh()
				f.store_in(half_way)
				var later := FARM.new()
				later.load_from(JSON.parse_string(JSON.stringify(half_way)))
				check(later.fruits_left(8) == 2, "two more after the next, got %d" % later.fruits_left(8))
			f.water(8)
			f.step(151, KINDLE.START)
	check(f.plots[8].what == "" and f.fruits_left(8) == 5 and not KINDLE.blocks.any(func(b: Array) -> bool: return b[0] == f.place(8)), "after six harvests the hole is empty")
	f.ditches = [PackedVector2Array([Vector2(1390, 899), Vector2(1080, 899)])]
	f.tell_land()
	f.plant(0, "oran")
	for i in 310:
		f.step(1, f.place(0))
	check(f.ripe(0), "the channel waters by itself")
	start_over()


func helping() -> void:
	var f := old_town()
	f.felled = []
	f.dice.seed = 2
	var party := [133, 4, 7, 1, 152, 158, 258]
	check(FARM.eligible(party) == [7, 1, 152, 158, 258], "grass and water can work")
	check(f.assign(0, party)[0] and f.assign(1, party)[0] and party == [133, 4, 152, 158, 258], "Squirtle and Bulbasaur go to the farm, got %s" % [party])
	var c := CAMP.new()
	f.assign(2, party)
	f.assign(3, party)
	check(f.hands.size() == 4 and not f.assign(4, party)[0], "four at most")
	f.assign(3, party)
	f.assign(2, party)
	check(f.hands.size() == 2 and party.size() == 5, "and they come back")
	c.bag = {"cheri_seed": 71}
	for i in range(8, 16):
		if i < 15: # all but the last are kept for Cheri Berries
			check(f.to_keep(f.place(i), c) == {"plot": i, "berry": "cheri"}, "10 seeds are enough")
			f.keep_for(i, "cheri", c)
			check(f.plots[i].what == "cheri" and f.to_keep(f.place(i), c).is_empty(), "it grows at once, and you do it once")
		else:
			f.plant(i, "cheri")
	check(c.count("cheri_seed") == 1 and f.to_keep(f.place(15), c).is_empty(), "10 seeds for each")
	for i in 30 * 1800:
		f.step(1 / 30.0, KINDLE.START)
	print("half an hour with one of each: %s in the crate" % [f.crate])
	check(f.crate.get("cheri", 0) >= 200, "they keep the farm going by themselves")
	check(range(8, 15).all(func(i: int) -> bool: return f.plots[i].what == "cheri") and f.plots[15].what == "", "a tree that is done is planted again where you keep the plot for it, and nowhere else")
	check(f.earned.harvest == f.crate.cheri and f.earned.seed == f.crate.cheri_seed, "what they harvest counts, for each berry")
	var save := SAVE.fresh()
	f.store_in(save)
	var back := FARM.new()
	back.load_from(SAVE.migrate(JSON.parse_string(JSON.stringify(save))))
	check(back.plots[8].berry == "cheri" and back.plots[15].berry == "", "it is saved")
	f.remove_plot(14, c)
	check(c.count("cheri_seed") == 11, "the 10 seeds come back with the plot")
	f.add_plot("hole", Vector2(1400, 300))
	f.crate = {}
	for i in 16:
		f.clear_plot(i)
		if i < 4:
			f.plant(i, "wheat")
	# Nobody near: now and then something eats a ripe bed before it is cut, and they can't sow that one again.
	for i in 30 * 1500:
		f.step(1 / 30.0, f.place(0) + Vector2(-60, 20))
	print("and with wheat: %s" % [f.crate])
	check(f.crate.get("wheat", 0) >= 24 and range(4).any(func(i: int) -> bool: return f.plots[i].what == "wheat"), "wheat too")
	start_over()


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


## A hollow where nothing was built yet.
func start_over(save := SAVE.fresh()) -> FARM:
	KINDLE.load_spots(save)
	var f := FARM.new()
	f.load_from(save)
	return f


## The town as it was when every place was fixed: four roads, the farmhouse, 4 beds and 8 tree holes (number 4 to 11).
func old_town() -> FARM:
	return start_over(SAVE.migrate({"version": 4, "name": "A", "farm": {"roads": ["farm", "door", "lane", "mine"], "made": true, "house": true, "metres": 0.0}}))


## Draws a line as a finger would.
func stroke(f: FARM, kind: String, points: Array) -> DRAFT:
	var d := DRAFT.new()
	d.kind = kind
	d.begin(points[0], f)
	for i in points.size() - 1:
		for k in range(1, 21):
			d.draw_to(points[i].lerp(points[i + 1], k / 20.0), f)
	d.end(f)
	return d


## Taking food out again, and foods that nobody new comes for.
func bowls() -> void:
	start_over()
	var c := CAMP.new()
	c.bowls = [{"food": "oran", "meal": 3, "honey": 0}] as Array[Dictionary]
	KINDLE.spots.bowl0 = Vector2(790, 600)
	check(c.full_bowl_at(Vector2(790, 620)) == 0 and c.full_bowl_at(Vector2(900, 620)) == -1, "you can empty the bowl beside you")
	var l := LURE.new()
	l._appear(7)
	c.take_out(0)
	check(c.count("oran") == 3 and not c.has_food(0) and c.full_bowl_at(Vector2(790, 620)) == -1, "all three berries are back in the bag")
	l.step(0.1, c, KINDLE.START)
	check(l.phase == LURE.Phase.LEAVING, "whoever was on the way turns round")
	c.add("cheri", 2)
	check(LURE.nobody_left([133, 7]).is_empty(), "there is always someone left at first")
	c.pointless = LURE.nobody_left([133] + LURE.COMERS.oran)
	check(c.pointless == ["oran"] and c.fillings() == ["cheri"], "with all six water Pokémon, Oran Berries are no longer an option")
	check(not c.use("oran", KINDLE.START)[0] and c.count("oran") == 3, "also not from the bag")
	var m := MENU.new()
	m.show("bag")
	m.bowl = 0
	check(m.entries(c, [], FARM.new()) == ["cheri"] and m.tabs().is_empty(), "nor when you fill a bowl")
	c.bowls[0] = {"food": "cheri", "meal": 2, "honey": 0}
	c.add("lum", 2)
	check(m.entries(c, [], FARM.new()) == ["cheri"], "a bowl that isn't empty only takes more of the same")
	c.pointless = ["cheri"]
	check(c.action(Vector2(790, 620), false).get("id", "") != "more", "and nothing more once they are all here")
	# The picture shows as many as there are.
	var amounts := {}
	for meal in range(1, 6):
		var pen := PEN.new()
		DESIGNS.thing(pen, "bowl", ["oran", meal])
		amounts[pen.vertex_count()] = true
	check(amounts.size() == 5, "one to five berries look different")
	start_over()


## Finding a place for everything, and moving it.
func placing() -> void:
	var f := start_over()
	var c := CAMP.new()
	for key: String in ["home", "house", "birdhouse", "board", "pot", "bowl0", "bed", "hole", "flower"]:
		# Somewhere there is room for it, and it then stands there and not in anything.
		var found := Vector2.INF
		for y in range(200, 1060, 20):
			for x in range(60, 1380, 20):
				if found == Vector2.INF and LAYOUT.why_not(key, Vector2(x, y), f) == "":
					found = Vector2(x, y)
		check(found != Vector2.INF, "there is room for " + key)
		if key in ["bed", "hole"]:
			f.add_plot(key, found)
		elif key == "flower":
			c.add("flower", 1)
			f.put_flower(found, c)
		else:
			LAYOUT.put(key, found, f)
			check(KINDLE.spot(key) == found, key + " stands there")
		check(LAYOUT.why_not(key, found, f) != "", "and nothing else fits in its place")
	check(KINDLE.spots.has("table") and KINDLE.spots.has("chest") and KINDLE.spots.has("crate"), "the houses bring a table, a chest and a crate")
	var all := LAYOUT.everything(f)
	for a: String in all:
		for b: String in all:
			check(a == b or not LAYOUT.box(a, all[a]).intersects(LAYOUT.box(b, all[b])), "%s is not in %s" % [a, b])
		check(KINDLE.trees().all(func(t: Dictionary) -> bool: return not LAYOUT.box(a, all[a]).has_point(t.at)), "no tree in " + a)
	# What is in the way.
	for want: Array in [[Vector2(700, 190), "house", "mountain"], [Vector2(1400, 700), "pot", "river"], [KINDLE.CENTRE, "pot", "campfire"], [KINDLE.BUSHES[0].at, "pot", "bush"], [KINDLE.trees().filter(func(t: Dictionary) -> bool: return t.at.distance_to(Vector2(420, 850)) < 90)[0].at, "pot", "tree"]]:
		var why := LAYOUT.why_not(want[1], want[0], f)
		check(why.contains(want[2]), "%s at %s: %s" % [want[1], want[0], why])
	# Moving: the thing itself is not in its own way, and everything about it moves along.
	f = old_town()
	check(LAYOUT.under(KINDLE.spot("house") + Vector2(0, -40), f) == "house" and LAYOUT.under(Vector2(300, 400), f) == "", "you point at it")
	check(LAYOUT.under(f.place(3), f) == "bed:3", "also at a bed, got " + LAYOUT.under(f.place(3), f))
	var house := KINDLE.spot("house")
	check(LAYOUT.why_not("bed:0", f.place(0) + Vector2(4, 0), f, true) == "" and LAYOUT.why_not("bed:0", f.place(1), f, true) != "", "a little to the side, but not onto the next")
	LAYOUT.move("house", house + Vector2(4, 0), f)
	check(KINDLE.spot("house") == house + Vector2(4, 0) and KINDLE.spot("crate") == SAVE.KINDLE.SPOTS.crate, "the house moves, the crate stays")
	f.plant(3, "wheat")
	var was := f.place(3)
	LAYOUT.move("bed:3", Vector2(1100, 560), f)
	check(f.place(3) == Vector2(1100, 560) and f.plots[3].what == "wheat" and f.actions(was, c, []).filter(func(a: Dictionary) -> bool: return a.get("plot", -1) == 3).is_empty(), "a bed moves with what grows in it")
	check(f.how_many_plots("hole") == 8 and f.how_many_plots("bed") == 8 and FARM.MOST == {"bed": 8, "hole": 6}, "eight fields, and an old farm keeps its eight trees")
	# Whoever stands where something comes is moved aside, never into something else.
	for key: String in KINDLE.spots:
		var aside := KINDLE.keep_off(KINDLE.spots[key])
		check(KINDLE.keep_off(aside).distance_to(aside) < 30, "you get out of " + key)
	start_over()


## A stick breaks every five minutes, and takes its part of the trust and the light with it.
func burning_down() -> void:
	var c := CAMP.new()
	c.add("stick", 9)
	for i in 5:
		c.add_stick()
	check(c.step(299, false) == "" and c.sticks == 5, "nothing breaks in the first 299 seconds")
	check(c.step(2, false).contains("4 of 5") and c.sticks == 4 and is_equal_approx(c.trust(), 0.4), "then one does, 20% less")
	check(absf(c.stick_left() - 299) < 0.01, "and the next has five minutes again")
	var save := SAVE.fresh()
	c.store_in(save)
	var back := CAMP.new()
	back.load_from(JSON.parse_string(JSON.stringify(save)))
	check(back.sticks == 4 and absf(back.stick_time - c.stick_time) < 0.11, "a save remembers how far it has burnt")
	for i in 4 * 300 + 5:
		c.step(1, false)
	check(c.sticks == 0 and c.trust() == 0, "after twenty minutes more the fire has none")
	c.step(1000, false)
	c.add_stick()
	check(c.step(299, false) == "" and c.sticks == 1, "a new stick lasts its full time")
	c.search("river")
	check(c.step(2, true) == "You stop." and c.sticks == 0, "it also breaks while you are busy")


## The circle round the fire: a quarter bigger, and paved only after the trimming.
func stone_circle() -> void:
	check(KINDLE.SOIL.is_equal_approx(Vector2(118, 78) * 1.25) and is_equal_approx(KINDLE.ROAD_HALF, 21 * 1.25), "the circle and the road are 25% bigger")
	start_over()
	var t := TOWN.new()
	t.load_from(SAVE.fresh())
	var c := CAMP.new()
	var here := KINDLE.CENTRE + Vector2(-120, 20)
	check(t.to_improve() == ["trim"] and KINDLE.ground(here) == 1.0, "first only the trimming")
	check(t.needs("trim", c) != "", "it takes stones")
	c.add("stone", 80)
	t.build("trim", c)
	check(t.to_improve() == ["deck"] and c.count("stone") == 60, "then the circle in wood")
	check(t.needs("deck", c) != "", "it takes logs")
	c.add("log", TOWN.WORKS.deck.cost.log)
	t.build("deck", c)
	check(t.to_improve() == ["ring"] and c.count("log") == 0 and KINDLE.ring == "wood" and KINDLE.ground(here) == KINDLE.PACE.wood, "you walk on it as on a wooden road, and then it can be stone")
	t.build("ring", c)
	check(t.to_improve().is_empty() and c.count("stone") == 0 and KINDLE.ground(here) == KINDLE.PACE.stone, "you walk on it as on a stone road")
	var save := SAVE.fresh()
	t.store_in(save)
	KINDLE.ring = "dirt"
	var back := TOWN.new()
	back.load_from(JSON.parse_string(JSON.stringify(save)))
	check("ring" in back.works and KINDLE.ring == "stone", "it is saved")
	back.load_from({"town": {"works": ["trim", "ring"]}})
	check(KINDLE.ring == "stone" and "deck" not in back.to_improve(), "a circle from before the wooden one stays stone")
	back.load_from(SAVE.fresh())
	check(KINDLE.ring == "dirt", "and a new game starts with soil")


## Ends of roads and channels join what is near.
func snapping() -> void:
	var f := start_over()
	var d := DRAFT.new()
	f.add_plan("road", PackedVector2Array([Vector2(900, 640), Vector2(1000, 640), Vector2(1100, 640)]))
	f.build_roads()
	var main := Vector2(1000, 640)
	var joined := d.snap_at(main + Vector2(0, 44), f)
	check(KINDLE.gap_to_line(KINDLE.road_line("road1"), joined) < 1, "a road joins another from 44 units away, at %s" % joined)
	check(d.snap_at(main + Vector2(0, 90), f) == Vector2.INF, "but not from 90")
	var ring := d.snap_at(KINDLE.CENTRE + Vector2(-170, 0), f)
	check(ring != Vector2.INF and KINDLE.in_ring(ring), "and the circle round the fire, at %s" % ring)
	var one: Array = [Vector2(300, 900), Vector2(360, 900), Vector2(440, 900)]
	f.add_plan("road", PackedVector2Array(one))
	check(d.snap_at(Vector2(465, 915), f) == one[2], "a planned road is joined at its end")
	check(d.snap_at(Vector2(370, 935), f).distance_to(Vector2(370, 900)) < 1, "or in the middle")
	f.add_plan("road", PackedVector2Array([Vector2(300, 700), Vector2(440, 700)]))
	var drawn := stroke(f, "road", [Vector2(462, 890), Vector2(462, 800), Vector2(462, 718)])
	check(drawn.why != "" or f.plans.road[-1][0] == one[2] and f.plans.road[-1][-1] == Vector2(440, 700), "both ends of a stroke snap, got %s to %s" % [f.plans.road[-1][0], f.plans.road[-1][-1]])
	check(DESIGNS.goes_on(one, [Vector2(440, 900), Vector2(500, 905), Vector2(560, 910)]) and not DESIGNS.goes_on(one, [Vector2(440, 900), Vector2(440, 960)]) and not DESIGNS.goes_on(one, [Vector2(360, 900), Vector2(360, 960)]), "paving runs on where two roads meet end to end, not round a corner")
	# Every road is as wide as the main one.
	f.cancel_plan("road")
	f.add_plan("road", PackedVector2Array(one))
	f.build_roads()
	check(KINDLE.ground(Vector2(360, 900 + 25)) == 1.0 and KINDLE.ground(Vector2(360, 900 + 28)) < 1.0, "a new road is as wide as the first")
	# Channels: to the river, and to each other.
	d.kind = "ditch"
	var bank := KINDLE.river_x(900) - KINDLE.RIVER_HALF
	check(d.snap_at(Vector2(bank - 50, 900), f).x > bank, "a channel joins the river from 50 units away")
	f.ditches.append(PackedVector2Array([Vector2(1100, 950), Vector2(1200, 950)]))
	check(d.snap_at(Vector2(1085, 975), f) == Vector2(1100, 950), "and the end of another channel")
	start_over()


## Fields, berry plots, flower beds, channels and roads can go again.
func removing() -> void:
	var f := old_town()
	var c := CAMP.new()
	var party := [7, 1]
	f.assign(0, party)
	f.assign(1, party)
	f.plant(2, "wheat")
	f.step(0.1, KINDLE.START)
	check(f.hands.any(func(h: Dictionary) -> bool: return h.job == 2), "one goes to water the field")
	check(LAYOUT.removable(f.place(2), f) == "bed:2", "you point at the field")
	var next := f.place(3)
	f.remove_plot(2, c)
	check(f.how_many_plots("bed") == 7 and f.place(2) == next and c.bag == {"wheat_seed": 1}, "the field is gone and its seed is back")
	check(f.hands.all(func(h: Dictionary) -> bool: return h.job == -1), "nobody works on it any more")
	f.step(0.1, KINDLE.START)
	f.plant(7, "lum")
	f.plots[7].stage = FARM.TREE_CYCLES
	var tree := f.place(7)
	check(KINDLE.blocks.any(func(b: Array) -> bool: return b[0] == tree), "the tree stands")
	f.remove_plot(7, c)
	check(c.count("lum") == 8 and c.count("lum_seed") == 1 and not KINDLE.blocks.any(func(b: Array) -> bool: return b[0] == tree), "a berry plot too, with its harvest")
	for i in 600:
		f.step(1, KINDLE.START)
	check(true, "the workers go on")
	c.bag = {}
	f.ditches = [PackedVector2Array([Vector2(1390, 899), Vector2(1216, 899)])]
	f.tell_land()
	check(LAYOUT.removable(Vector2(1300, 904), f) == "ditch:0", "you point at the channel")
	f.fill_ditch(0, c)
	check(f.ditches.is_empty() and c.bag == {"stick": 30, "log": 15} and not range(f.plots.size()).any(f.irrigated), "three metres come back, got %s" % c.bag)
	check(LAYOUT.removable(Vector2(1036, 778), f).begins_with("road:"), "you point at a road")
	for stays: Vector2 in [KINDLE.spot("house") + Vector2(0, -20), KINDLE.CENTRE + Vector2(-120, 20)]:
		check(LAYOUT.removable(stays, f) == "", "a house and the circle round the fire stay, got '%s' at %s" % [LAYOUT.removable(stays, f), stays])
	c.bag = {"flower": 1}
	f.put_flower(Vector2(400, 900), c, 2)
	check(LAYOUT.removable(Vector2(400, 898), f) == "flower:%d" % (f.flowers.size() - 1), "you point at the flowers")
	f.remove_flower(f.flowers.size() - 1, c)
	check(c.bag == {"flower": 1}, "and their seed comes back")
	start_over()


## The cooking station: a fire Pokémon cooks what is in the chest.
func station() -> void:
	LAYOUT.put("pot", Vector2(500, 760), start_over())
	var t := TOWN.new()
	var c := CAMP.new()
	t.load_from(SAVE.fresh())
	check("station" not in t.to_improve(), "no station without a pot")
	c.bag = {"stone": 45, "stick": 6, "plank": 12}
	t.build("pot", c)
	check("station" in t.to_improve() and t.needs("station", c) == "", "the pot can become one")
	t.build("station", c)
	check(t.has_station() and c.bag.is_empty() and t.actions(KINDLE.spot("pot") + Vector2(0, 30))[0].label == "Cooking station", "it takes stones and planks")
	c.bag = {"wheat": 11, "oran": 5, "cheri": 1, "stick": 4}
	t.choose("ration")
	check(not t.start()[0], "nobody cooks yet")
	var party := [133, 7, 4, 155]
	check(TOWN.eligible(party) == [4, 155], "only fire Pokémon can")
	t.assign(0, party)
	check(t.cook == 4 and party == [133, 7, 155], "Charmander goes")
	t.assign(1, party)
	check(t.cook == 155 and party == [133, 7, 4], "there is room for one: Cyndaquil takes its place")
	check(not t.start()[0], "the chest is empty")
	t.move("wheat", c, false)
	t.move("oran", c, false)
	check(t.pantry == {"wheat": 11, "oran": 5} and t.enough_for("ration") == 2 and t.enough_for("stew") == 0, "enough for two")
	t.change_amount(5)
	check(not t.start()[0] and t.amount == 6, "not for six")
	t.change_amount(-4)
	check(t.start()[0] and t.cooking() and not t.choose("stew")[0] and not t.change_amount(1)[0], "two it is, and the order stays")
	var said := []
	var seconds := 0
	while t.cooking() and seconds < 100:
		var words := t.cook_on(1, {})
		if words != "":
			said.append(words)
		seconds += 1
		if seconds == 4: # a save goes on where it was
			var save := SAVE.fresh()
			t.store_in(save)
			t.load_from(JSON.parse_string(JSON.stringify(save)))
	check(seconds == 6 and t.pantry == {"wheat": 1, "oran": 5, "ration": 2}, "two in 6 seconds, got %s in %d" % [t.pantry, seconds])
	check(is_equal_approx(TOWN.COOK_TIME * 2, CAMP.TIMES.cook), "half of what the pot takes")
	check(said.size() == 1 and said[0].contains("2 Forest Trail Mix"), "and you hear about it: %s" % [said])
	t.move("ration", c, true)
	check(c.count("ration") == 2, "you take them out")
	# Someone empties the chest halfway.
	t.pantry = {"wheat": 12, "oran": 4}
	t.start()
	t.cook_on(3.5, {})
	t.pantry.erase("wheat")
	check(t.cook_on(1, {}).contains("empty") and not t.cooking(), "without food it stops")
	t.assign(0, party)
	check(t.cook == 0 and 155 in party, "and the cook comes back")
	# The menu.
	var m := MENU.new()
	m.show("station")
	check(m.tabs() == ["Cook", "Chest", "Bag", "Helper"] and m.entries(c, party, FARM.new(), {}, null, t).size() == 5, "four tabs")
	c.bag = {"wheat": 1, "stick": 3}
	m.turn(2)
	check(m.entries(c, party, FARM.new(), {}, null, t) == ["wheat"], "only food goes in")
	m.turn(1)
	check(m.entries(c, party, FARM.new(), {}, null, t) == [4, 155], "and the helpers")


## Eevee walks about by itself, never more than ten metres from a road.
func wandering() -> void:
	old_town()
	check(is_equal_approx(FRIEND.FURTHEST, FARM.METRE * 10), "ten metres")
	var f := FRIEND.new()
	f.dice.seed = 4
	f.join(KINDLE.START)
	var furthest := 0.0
	var box := Rect2(f.at, Vector2.ZERO)
	var walked := 0.0
	var stands := 0
	var steps := 20 * 60 * 20 # twenty minutes
	for i in steps:
		var was := f.at
		f.step(1 / 20.0, KINDLE.START, false)
		walked += was.distance_to(f.at)
		stands += int(not f.moving)
		box = box.expand(f.at)
		if i % 10 == 0:
			furthest = maxf(furthest, KINDLE.off_road(f.at))
			check(KINDLE.inside(f.at).distance_to(f.at) < 1, "it stays on the land")
	print("Eevee in 20 minutes: %.0f units, %.0f%% of the time still, %.0f from a road at most, over %s" % [walked, stands * 100.0 / steps, furthest, box.size])
	check(furthest <= FRIEND.FURTHEST, "ten metres from a road at most")
	check(box.size.x > 500 and box.size.y > 300 and walked > 15000, "it sees a lot of the land")
	start_over()


func pokedex() -> void:
	var all := DEX.all()
	check(all.size() > 50 and all[0] == 1 and all[-1] > 600 and all.all(func(dex: int) -> bool: return dex <= 649), "everyone is in it, in order, up to generation 5: %d" % all.size())
	for list: Array in LURE.COMERS.values() + WILD.KINDS.values() + NURSERY.EGGS.values().map(func(egg: Dictionary) -> Array: return egg.brings):
		check(list.all(func(dex: int) -> bool: return dex in all), "nobody else ever comes: %s" % [list])
	for dex: int in all:
		check(DUNGEON.FACTS.POKEMON.has(dex), "%d can fight" % dex)
	var ways := {}
	for dex: int in all:
		check(DEX.hint(dex) != "", "a hint for %d" % dex)
		if LURE.NAMES.has(dex):
			ways[DEX.way(dex)] = true
		else:
			check(DEX.hint(dex).contains("can evolve into it"), "%d: %s" % [dex, DEX.hint(dex)])
		check(ResourceLoader.exists("res://portraits/%d.png" % dex) and load("res://portraits/%d.png" % dex).get_size() == Vector2(40, 40), "a portrait of %d" % dex)
	check(ways.size() == DEX.HINTS.size() + CAVES.ALL.size(), "every hint is used, got %s" % [ways.keys()])
	check(ResourceLoader.exists("res://sprites/0.png"), "and the question mark")
	check(DEX.how_many([133, 7]) == 2, "it counts what you have")
	FORMS.now = {7: 9}
	check(DEX.how_many([133, 7]) == 4 and DEX.whose(8, [133, 7]) == 7 and DEX.whose(10, [133, 7]) == 0, "and what it was before it evolved")
	FORMS.now = {}
	var m := MENU.new()
	m.show("dex")
	check(m.entries(CAMP.new(), [], FARM.new()) == all and m.tabs() == ["Pokémon", "Habitats"], "the overlay shows them all")
	for i in 40:
		m.move(Vector2.DOWN, all.size())
	check(m.cursor / 7 - m.first_row == 2 and m.cursor / 7 == (all.size() - 1) / 7, "down goes to the last row")
	for slot in 21:
		check(MENU.PANEL.encloses(m.box(slot)) and not m.box(slot).intersects(MENU.CROSS), "it fits")
	m.first_row = 0
	check(m.hit(m.box(20).get_center(), all.size()) == ["cell", 20], "and you can touch one")


## Dirt, then wood, then stone.
func road_steps() -> void:
	var f := old_town()
	var c := CAMP.new()
	c.bag = {"log": 500, "stone": 900}
	check(f.can_lay("farm", "wood") and not f.can_lay("farm", "stone") and not f.can_lay("", "wood"), "dirt becomes wood first")
	var was := c.bag.duplicate()
	var told := f.lay("farm", "stone", c)
	check(not told[0] and told[1].contains("First wood") and c.bag == was and not f.surface.has("farm"), "no stone on dirt, and nothing is lost")
	check(f.lay("farm", "wood", c)[0] and not f.can_lay("farm", "wood") and f.can_lay("farm", "stone"), "then stone")
	check(f.lay("farm", "stone", c)[0] and not f.can_lay("farm", "stone") and not f.can_lay("farm", "wood"), "and that is the last")
	check(not f.lay("farm", "wood", c)[0], "never back")
	start_over()


## Levels: what each takes, what fighting gives, and how one feels.
func levels() -> void:
	var g := GROWTH.new()
	check(g.of(7).level == 1 and g.of(7).hp == 1.0, "everyone starts at level 1, and well")
	check(g.gain(7, 7) == 0 and g.of(7).level == 1, "7 exp is not enough")
	check(g.gain(7, 1) == 1 and g.of(7).level == 2 and g.of(7).points == 0, "level 2 takes 2 x 2 x 2")
	check(g.gain(7, 27 + 64 + 25) == 2 and g.of(7).level == 4 and g.of(7).points == 25, "3 x 3 x 3 and 4 x 4 x 4 after that")
	check(is_equal_approx(g.progress(7), 0.2), "a fifth of the way to level 5")
	g.gain(4, 99999999)
	check(g.of(4).level == GROWTH.MOST and g.progress(4) == 1.0 and g.gain(4, 500) == 0, "and it ends at 100")
	check(DUNGEON.EXP == {1: 10, 2: 25, 3: 50, 4: 500}, "what each stage gives")
	g.of(7).hp = 0.1
	check(not g.can_go(7) and g.can_go(4), "too tired to go in")
	for i in 960 / 4:
		g.rest(1.0)
	check(absf(g.of(7).hp - 0.35) < 0.01 and g.can_go(7), "six hours give a quarter back")
	var save := SAVE.fresh()
	g.store_in(save)
	var back := GROWTH.new()
	back.load_from(SAVE.migrate(JSON.parse_string(JSON.stringify(save))))
	check(back.of(7).level == 4 and back.of(7).points == 25 and absf(back.of(7).hp - 0.35) < 0.01 and back.of(4).level == 100, "it is saved")


## Meowth's upgrades, and that each does in the dungeon what it says.
func trading() -> void:
	var m := MARKET.new()
	m.coins = 149
	m.coins = 510
	check([1, 2, 5, 10].map(func(n: int) -> int: return MARKET.price_of("up_hp", n)) == [210, 440, 1250, 3000] and [1, 5].map(func(n: int) -> int: return MARKET.price_of("up_rest", n)) == [525, 3125], "what each step costs")
	check(m.buy(7, "up_hp")[0] and m.coins == 300 and not m.buy(7, "up_hp")[0] and m.coins == 300, "210, then 440 PokéCoins")
	check(m.buy(133, "up_hp")[0] and m.coins == 90, "for another Pokémon it starts at 210 again")
	m.coins = 210
	check(m.buy(7, "up_coins")[0] and m.has(7, "up_hp") == 1 and is_equal_approx(m.adds(7, "up_hp"), 1.0) and is_equal_approx(m.adds(7, "up_coins"), 0.01) and MARKET.words("up_regen", 3) == "+1.5 HP every minute." and MARKET.words("up_regen", 10) == "+5 HP every minute." and MARKET.words("up_speed", 7) == "+7% speed, to walk.", "each upgrade has its own price")
	check(m.has(133, "up_coins") == 0 and m.adds(4, "up_hp") == 0 and m.total(7) == 2 and m.total(133) == 1, "and is only for the one you bought it for")
	m.coins = 999999
	for i in 20:
		m.buy(7, "up_rare")
		m.buy(7, "up_rest")
	check(m.has(7, "up_rare") == MARKET.MOST and m.has(7, "up_rest") == 5 and MARKET.most("up_rest") == 5, "ten of each, but five for the countdown")
	check(is_equal_approx(m.adds(7, "up_rest"), 0.25) and is_equal_approx(DUNGEON.EGG + m.adds(7, "up_rare") * DUNGEON.EGG_MORE, 0.01) and MARKET.words("up_rare", 0).begins_with("0.10%") and MARKET.words("up_rare", 10).begins_with("1.00%"), "a quarter sooner, and eggs from 0.1%% to 1%%: %s" % MARKET.words("up_rare", 10))
	for id: String in MARKET.UPGRADES:
		for many: int in [0, 1, MARKET.most(id)]:
			check(MARKET.words(id, many) != "" and MARKET.words(id, many).length() < 48, "%s in words: %s" % [id, MARKET.words(id, many)])
	var save := SAVE.fresh()
	m.store_in(save)
	var back := MARKET.new()
	back.load_from(SAVE.migrate(JSON.parse_string(JSON.stringify(save))))
	check(back.coins == m.coins and back.has(7, "up_rare") == 10 and back.has(7, "up_hp") == 1 and back.has(133, "up_hp") == 1, "it is saved")
	var t := TOWN.new()
	check("market" not in t.to_build([133, 440]) and "market" in t.to_build([52]), "the market needs Meowth")
	check("nursery" not in t.to_build([52]) and "nursery" in t.to_build([440]), "and the nursery Happiny")
	var plain := _fighter(7, 10)
	var better := _fighter(7, 10, {"up_hp": 50.0, "up_speed": 0.1, "up_damage": 0.5, "up_defense": 1.0, "up_regen": 120.0, "up_exp": 0.5, "up_coins": 0.5})
	check(is_equal_approx(better.you.most, plain.you.most + 50), "more health")
	check(is_equal_approx(better.rests_for(0), plain.rests_for(0)), "speed does nothing for your attacks")
	for d: DUNGEON in [plain, better]:
		d.you.hp = 10.0
		d.foes = []
		d._next_in = 99.0
		for i in 60:
			d.step(1 / 60.0, Vector2.ZERO)
	check(better.you.hp - 10 > (plain.you.hp - 10) * 5, "health comes back faster: %.2f and %.2f" % [better.you.hp - 10, plain.you.hp - 10])
	var does := func(d: DUNGEON) -> Array:
		var hits := 0.0
		var hurts := 0.0
		for i in 200:
			var foe := d._add_foe(10, 10)
			var was: float = foe.hp
			d._hit(foe, "tackle", Vector2.ZERO)
			hits += was - foe.hp
			d.foes.clear()
			d.you.hp = d.you.most
			foe.moves = ["tackle"]
			d._foe_hits(foe, 1.0)
			hurts += d.you.most - d.you.hp
		return [hits, hurts]
	var a: Array = does.call(plain)
	var b: Array = does.call(better)
	check(absf(b[0] / a[0] - 1.5) < 0.1 and absf(b[1] / a[1] - 0.5) < 0.08, "half more damage, half of the hurt: %.2f and %.2f" % [b[0] / a[0], b[1] / a[1]])
	var coins := 0
	for i in 2000:
		coins += better._more(10, "up_coins")
	check(coins == 30000, "15 for every 10, got %d" % coins)


func _fighter(dex: int, level: int, plus := {}, eggs := 0, where := "mossy") -> DUNGEON:
	var g := GROWTH.new()
	g.of(dex).level = level
	var d := DUNGEON.new()
	d.dice.seed = dex + level
	d.begin(dex, LURE.NAMES[dex], g, plus, eggs, false, where)
	return d


## Eggs, beds and who works in the nursery.
func nesting() -> void:
	var n := NURSERY.new()
	var g := GROWTH.new()
	n.dice.seed = 2
	for kind: String in NURSERY.EGGS:
		check(CAMP.ITEMS.has(kind), kind + " is a thing")
		for dex: int in NURSERY.EGGS[kind].brings:
			check(WALKER.has(dex) and LURE.NAMES.has(dex) and dex <= LURE.LAST and DUNGEON.FACTS.POKEMON.has(dex), "%d can come out of it" % dex)
	var party := [7, 440, 4, 255]
	n.put_down("river_egg")
	n.step(99999.0, party, party, g)
	check(n.eggs.size() == 1, "nothing hatches without Happiny")
	check(NURSERY.eligible(party) == [440, 4, 255], "Happiny and the fire Pokémon can help")
	check(n.assign(0, party)[0] and n.carer == 440 and party == [7, 4, 255], "Happiny looks after the eggs")
	var hatches := func(seconds: int) -> Array:
		for i in seconds:
			var out := n.step(1.0, party, party, g)
			if not out.is_empty():
				return [i + 1, out[0]]
		return [0, 0]
	var first: Array = hatches.call(1000)
	check(absi(first[0] - 960) <= 1 and first[1] in NURSERY.EGGS.river_egg.brings, "after a whole day someone hatches, got %s" % [first])
	n.put_down("river_egg")
	check(n.hours(n.eggs[0]) == 24, "it says 24 hours")
	check(n.assign(1, party)[0] and n.warmer == 4 and party == [7, 255] and n.hours(n.eggs[0]) == 18, "18 with a fire Pokémon")
	check(absi(hatches.call(1000)[0] - 720) <= 1, "and that is so")
	for step: Array in [[5, 12], [6, 6]]: # Charmeleon, Charizard
		FORMS.now = {4: step[0]}
		n.put_down("river_egg")
		check(n.hours(n.eggs[0]) == step[1] and absi(hatches.call(1000)[0] - step[1] * 40) <= 1, "%d hours with number %d" % [step[1], step[0]])
	FORMS.now = {}
	n.assign(2, party)
	check(n.warmer == 255 and party == [7, 4], "another one takes its place")
	n.put_down("river_egg")
	check(n.step(99999.0, party, [54, 60, 194], g) == [422], "never one you have")
	n.put_down("river_egg")
	check(n.step(99999.0, party, [54, 60, 194, 422], g) == [0], "and else there is nobody in it")
	for i in 3:
		n.put_down("mossy_egg")
	check(not n.put_down("mossy_egg")[0], "three eggs on the desk")
	var three := n.step(99999.0, party, party, g)
	check(three.size() == 3 and three[0] != three[1] and three[1] != three[2] and three[0] != three[2], "three at once are three different ones")
	# The beds.
	party = [7, 133, 1, 16]
	for i in 4:
		g.of(party[i]).hp = [0.1, 0.45, 0.3, 0.8][i]
	n.step(1.0, party, party, g)
	check(n.resting == [7, 133], "the first two that are weak go to bed by themselves, got %s" % [n.resting])
	check(not n.to_bed(1, g)[0] and not n.to_bed(7, g)[0], "two beds")
	for i in 50:
		n.step(1.0, party, party, g)
	check(1 in n.resting and 133 not in n.resting and g.of(133).hp == 1.0, "the next one when there is room: %s" % [n.resting])
	for i in 60:
		n.step(1.0, party, party, g)
	check(g.of(7).hp == 1.0 and g.of(16).hp == 0.8, "two hours for a whole night's rest, and 80%% stays up")
	check(n.to_bed(16, g)[0], "but you can send it")
	var save := SAVE.fresh()
	n.put_down("mossy_egg")
	n.store_in(save)
	var back := NURSERY.new()
	back.load_from(SAVE.migrate(JSON.parse_string(JSON.stringify(save))))
	check(back.eggs == n.eggs and back.helpers() == [440, 255] and back.resting == n.resting, "it is saved")
	# Everyone likes it.
	var b := BOARD.new()
	b.hearts = {7: 1, 133: 5}
	b.like_all([7, 133, 16])
	check(b.hearts == {7: 2, 133: 5, 16: 1}, "a heart for everyone, got %s" % b.hearts)
	# Eggs in the wild, as often as the book says, and never when nobody new is left.
	var c := CAMP.new()
	c.dice.seed = 6
	for where: Array in [["river", ["river_egg"]], ["woods", ["bird_egg", "forest_egg"]]]:
		c.eggs = {where[0]: where[1]}
		var eggs := {}
		for i in 20000:
			c.bag = {}
			c._find(where[0])
			for kind: String in where[1]:
				eggs[kind] = eggs.get(kind, 0) + c.count(kind)
		for kind: String in where[1]:
			check(absf(eggs[kind] / 20000.0 - {"river_egg": 0.05, "bird_egg": 0.05, "forest_egg": 0.02}[kind]) < 0.005, "%.2f%% of the searches bring a %s" % [eggs[kind] / 200.0, kind])
	c.eggs = {}
	c.bag = {}
	for i in 5000:
		c._find("river")
	check(c.count("river_egg") == 0, "no eggs without someone new")


## The facts behind the fighting: types, stats and attacks.
func fighting() -> void:
	for dex: int in LURE.NAMES:
		check(DUNGEON.FACTS.POKEMON.has(dex), "facts of %d: run tools/get_facts.gd" % dex)
	check(CAVES.ALL.map(func(cave: Dictionary) -> int: return cave.waves) == [15, 20, 25, 30, 35] and CAVES.ALL.map(func(cave: Dictionary) -> Array: return cave.levels) == [[8, 10], [12, 15], [20, 24], [30, 34], [40, 45]], "five dungeons")
	for cave: Dictionary in CAVES.ALL:
		var kinds: Array = {"mossy": ["grass", "bug"], "sandy": ["ground", "rock"], "rusty": ["electric", "steel"], "crystal": ["ice", "psychic"], "cinder": ["fire", "dragon"]}[cave.key]
		for dex: int in CAVES.everyone(cave) + cave.bosses.values().map(func(one: Array) -> int: return one[0]):
			check(WALKER.has(dex) and DUNGEON.FACTS.POKEMON.has(dex) and dex <= LURE.LAST, "%d can walk and fight" % dex)
			check(DUNGEON.types_of(dex).any(func(type: String) -> bool: return type in kinds), "%s belongs in the %s" % [CAVES.name_of(dex), cave.name])
		check(cave.bosses.keys() == range(5, cave.waves + 1, 5), "a boss in each fifth wave of the " + cave.name)
		for wave: int in range(1, cave.waves + 1):
			var here := CAVES.kinds(cave, wave)
			var levels := CAVES.levels(cave, wave)
			check(here == [cave.bosses[wave][0]] if wave % 5 == 0 else here.size() >= 6 and here.all(func(dex: int) -> bool: return dex in CAVES.everyone(cave)), "wave %d of the %s" % [wave, cave.name])
			check(levels[0] >= cave.levels[0] and levels[1] <= cave.levels[1] and levels[0] <= levels[1], "its levels")
		check(CAMP.ITEMS.has(cave.key + "_egg") and CAMP.ITEMS.has(cave.key + "_chest") and NURSERY.EGGS[cave.key + "_egg"].brings.all(func(dex: int) -> bool: return dex in CAVES.everyone(cave)), "its egg and its chest")
	check(CAVES.is_open("mossy", []) and not CAVES.is_open("sandy", []) and CAVES.is_open("sandy", ["mossy"]) and not CAVES.is_open("rusty", ["mossy"]) and CAVES.is_open("rusty", ["mossy", "sandy"]), "each opens the next")
	for move: String in DUNGEON.FACTS.MOVES:
		check(MOVE_ART.has(move) and MOVE_ART.flies(move) == DUNGEON.FACTS.MOVES[move][4] and MOVE_ART.looks(move).size() == 3, move + " has three animations")
		for look: Array in MOVE_ART.looks(move):
			for one: Array in look[3] if MOVE_ART.flies(move) else look:
				check(MOVE_ART.TONES.has(one[1]) and MOVE_ART.USUAL.has(one[0]) or MOVE_ART.BODY.has(move) or MOVE_ART.FLYING.has(move), "%s: %s" % [move, one])
	for dex: int in DUNGEON.FACTS.POKEMON:
		for level: int in [1, 2, 9, 14, 18, 24, 50, 100]:
			var moves := MOVES.usual(dex, level)
			check(moves.size() >= 1 and moves.size() <= 4 and moves.all(func(m: String) -> bool: return DUNGEON.FACTS.MOVES.has(m)), "%d knows something at level %d" % [dex, level])
	check(DUNGEON.against("water", ["rock", "ground"]) == 4.0 and DUNGEON.against("fire", ["rock"]) == 0.5 and DUNGEON.against("ground", ["normal", "flying"]) == 0.0, "types matter, both of them")
	check(DUNGEON.stats_of(7, 12) == [32, 16, 20, 17, 20, 15], "the stats of a level 12 Squirtle, got %s" % [DUNGEON.stats_of(7, 12)])
	check(MOVES.usual(7, 12) == ["tackle", "water-gun", "rapid-spin", "bite"], "and its attacks, got %s" % [MOVES.usual(7, 12)])
	check(CAVES.ALL[0].bosses.values().map(func(b: Array) -> String: return CAVES.name_of(b[0])) == ["Beedrill", "Victreebel", "Venusaur"], "the bosses of the Mossy Cave")
	check(CAVES.stage_of(3) == 3 and CAVES.stage_of(15) == 3 and CAVES.stage_of(14) == 2 and CAVES.stage_of(13) == 1 and CAVES.stage_of(643) == 4, "the stages")


## The rules of the horde.
func horde() -> void:
	var any := DUNGEON.new()
	check(range(1, 12).map(any.to_beat) == [50, 60, 70, 80, 1, 90, 100, 110, 120, 1, 130], "10 more in each wave, and a boss all alone")
	check(is_equal_approx(DUNGEON.rest_of("slash"), 8.0) and DUNGEON.FACTS.MOVES.slash[2] == 70 and is_equal_approx(DUNGEON.rest_of("cut"), 6.0), "power 50 takes 6 seconds")
	check(is_equal_approx(DUNGEON.stronger(1, 1), 1.0) and is_equal_approx(DUNGEON.stronger(3, 2), 1.2) and is_equal_approx(DUNGEON.stronger(5, 3), 1.4), "5% a wave, 10% and 20% by stage")
	var strong := _fighter(7, 5)
	var usual := DUNGEON.stats_of(12, 10)
	strong.wave = 5
	var wild := strong._add_foe(12, 10)
	check(is_equal_approx(wild.most, usual[0] * 1.4 * DUNGEON.FOE_HP) and is_equal_approx(wild.stats[1], usual[1] * 1.4) and is_equal_approx(wild.stats[4], usual[4] * 1.4) and wild.stats[5] == usual[5], "more health, damage and defence, got %s" % [wild.stats])
	strong._boss_comes()
	usual = DUNGEON.stats_of(15, 16)
	check(strong.boss.level == 16 and is_equal_approx(strong.boss.most, usual[0] * 2.8) and is_equal_approx(strong.boss.stats[2], usual[2] * 2.8), "the boss has twice that")
	var d := _fighter(7, 5)
	var sides := {}
	for i in 400:
		var foe := d._add_foe(10, 2)
		var way: Vector2 = foe.at - d.you.at
		check(way.length() > 290 and Rect2(0, 0, DUNGEON.SIZE, DUNGEON.SIZE).has_point(foe.at), "it comes from out of sight, %.0f" % way.length())
		sides[int(way.angle() / (PI / 2) + 4)] = true
		d.foes.clear()
	check(sides.size() >= 4, "from all sides")
	# What they leave.
	for stage: int in [1, 2, 3]:
		var least := 999
		var most := 0
		for i in 4000:
			var much := d.coins_from(stage)
			least = mini(least, much)
			most = maxi(most, much)
		check(least == 0 and most == [10, 25, 50][stage - 1], "the coins of stage %d: %d to %d" % [stage, least, most])
	# A whole wave: nobody can hurt you here, and the stick goes round.
	d = _fighter(4, 30, {}, 3)
	var opened := 0.0
	var most_at_once := 0
	var beaten := 0
	for i in 60 * 300:
		d.you.hp = d.you.most
		_presses(d)
		d.step(1 / 60.0, Vector2.from_angle(i / 120.0) if d.pause <= 0 else Vector2.ZERO)
		most_at_once = maxi(most_at_once, d.foes.size())
		for event in d.events:
			beaten += int(event.kind == "faint")
		d.events.clear()
		if d.pause > 0:
			opened += 1 / 60.0
			if opened > DUNGEON.PAUSE - 0.1:
				break
	check(d.pause > 0 and beaten == 50 and d.left_to_beat() == 0 and not d.resting, "after 50 it is quiet for a moment, got %d" % beaten)
	check(d.foes.is_empty() and d.drops.is_empty() and d.coins > 100, "and all that lies there comes to you: %d coins" % d.coins)
	check(d.points == 500 and d._growth.of(4).points == 500, "50 times 10 exp, got %d" % d.points)
	check(most_at_once <= DUNGEON.AT_ONCE, "never more than %d at once, got %d" % [DUNGEON.AT_ONCE, most_at_once])
	for i in 20:
		d.step(1 / 60.0, Vector2.ZERO)
	check(d.wave == 2 and d.beaten == 0 and d.left_to_beat() == 60, "then the next wave begins")
	# The bosses: each at the beginning of its wave, and after it you choose.
	for where: Array in CAVES.ALL.map(func(cave: Dictionary) -> Array: return cave.bosses.keys().map(func(n: int) -> Array: return [cave, n])).reduce(func(all: Array, some: Array) -> Array: return all + some, []):
		var cave: Dictionary = where[0]
		var number: int = where[1]
		d = _fighter(7, 90, {}, 0, cave.key) # one that no boss can fell at once
		d.wave = number - 1
		d.next_wave()
		for i in 90:
			d.you.hp = d.you.most
			d.step(1 / 60.0, Vector2.ZERO)
		check(d.boss_here() and d.boss.dex == cave.bosses[number][0] and d.boss.level == cave.boss and d.foes.size() == 1, "the boss of wave %d comes" % number)
		for i in 60 * 5:
			d.you.hp = d.you.most
			d.boss.hp = 99999.0
			d.beaten = 0
			d.step(1 / 60.0, Vector2.ZERO)
			check(d.foes.size() == 1, "and nobody else, got %d" % d.foes.size())
		check(not d.resting, "the wave goes on as long as the boss stands")
		d.boss.hp = 0.0
		d._beat(d.boss)
		check(d.resting and d.bosses == 1 and not d.can_choose() and not d.go_on(), "then it is quiet, and the buttons wait a moment")
		for i in 60 * 3:
			d.step(1 / 60.0, Vector2.ZERO)
		check(d.foes.is_empty() and d.can_choose() and d.found.get(cave.key + "_chest", 0) == 1 and d.found.get("memory_stone", 0) == number / 5, "nobody comes, and its Memory Stones are yours: %s" % d.found)
		if number < cave.waves:
			check(d.go_on() and d.wave == number + 1 and not d.resting, "you can go on to wave %d" % (number + 1))
			d.go_home()
			check(d.over == "home", "or home")
		else:
			check(d.all_done() and not d.go_on(), "after the last one there is only home")
			d.go_home()
			check(d.over == "won", "and you beat them all")
	# How often there is an egg.
	for eggs: int in [0, 5]:
		var got := 0
		for i in 2000:
			d = _fighter(7, 20, {}, eggs)
			d.dice.seed = i
			d.wave = 5
			d._boss_falls(d._add_foe(15, 24))
			got += int(d.drops.any(func(x: Dictionary) -> bool: return x.item == "mossy_egg"))
		check(absf(got / 2000.0 - (DUNGEON.BOSS_EGG if eggs > 0 else 0.0)) < 0.03, "an egg from the boss in %.0f%%" % (got / 20.0))
	# The others leave coins, and very rarely an egg (owner, 0.21.0).
	for many: int in [0, 10]:
		var got := 0
		d = _fighter(7, 20, {"up_rare": many * MARKET.UPGRADES.up_rare.per}, 1, "sandy")
		for i in 30000:
			d._eggs = 1
			d._drop({"at": Vector2(500, 500), "stage": 1 + i % 3, "boss": false})
			for drop in d.drops:
				got += int(drop.item == "sandy_egg")
				check(drop.item in ["coin", "sandy_egg"], "nothing else lies there: " + drop.item)
			d.drops.clear()
		print("%d steps of Rare items: %.2f%% eggs" % [many, got / 300.0])
		check(absf(got / 30000.0 - [0.001, 0.01][many / 10]) < 0.0025, "eggs with %d steps" % many)
	d = _fighter(4, 30)
	d.keys = ["ember", "", "", ""]
	var usual_rest := d.rests_for(0)
	d._plus = {"up_rest": 0.25}
	check(is_equal_approx(d.rests_for(0), usual_rest * 0.75), "the countdown is a quarter shorter with all five")
	# Your own attacks: a level up in the middle, a Trail Bundle, the burst.
	d = _fighter(4, 1)
	d._earn(8 + 27)
	check(d.you.level == 3 and d.levels == 2 and d.you.stats == DUNGEON.stats_with(4, 3, [0, 0, 0]), "it grows while it fights")
	var c := CAMP.new()
	c.bag = {"oran": 2, "ration": 1}
	check(not d.feast(c) and c.count("ration") == 1, "no Trail Bundle when it feels well")
	d.you.hp = 1.0
	check(d.feast(c) and d.you.hp == d.you.most and c.bag == {"oran": 2} and not d.feast(c), "and then it gives everything")
	for i in 5:
		d._add_foe(13, 2).at = d.you.at + Vector2.from_angle(i) * 60
	d.keys = ["tackle", "", "", ""]
	check(d.strike(0) and not d.strike(0) and not d.strike(1) and (d.foes.size() < 5 or d.foes.all(func(foe: Dictionary) -> bool: return foe.hp < foe.most)), "an attack on a button hits all round, and then needs time")
	d.you.hp = 0.5

	var foe := d._add_foe(13, 30)
	for i in 50:
		if d.over == "":
			d._foe_hits(foe, 1.0)
	check(d.over == "lost" and d._growth.of(4).hp == 0.0, "and it can fall")


## Presses the attack that will do most now, four times a second at most.
func _presses(d: DUNGEON) -> void:
	var best := -1
	var most := 0.0
	var on := d.nearest()
	for which in 4:
		if d.keys[which] == "" or d.rests[which] > 0 or on.is_empty():
			continue
		var does := 0.0
		if DUNGEON.FACTS.MOVES[d.keys[which]][4]:
			if on.at.distance_to(d.you.at) < DUNGEON.FAR:
				does = DUNGEON.damage(d.you, on, d.keys[which]) * 1.5
		else:
			for foe in d.foes:
				if foe.at.distance_to(d.you.at) < DUNGEON.BURST:
					does += DUNGEON.damage(d.you, foe, d.keys[which])
		if does > most:
			most = does
			best = which
	if best >= 0:
		d.strike(best)


## Plays one run the way someone does who is not very good: walks round in big circles away from the crowd, and attacks who
## comes close. After a boss it goes on, or home from wave `until`. Returns [waves finished, seconds, level after, how it
## ended, bosses].
func plays(number: int, dex: int, g: GROWTH, plus := {}, until := 99, where := "mossy") -> Array:
	var d := DUNGEON.new()
	d.dice.seed = number
	d.begin(dex, LURE.NAMES[dex], g, plus, 0, false, where)
	var seconds := 0.0
	var way := Vector2.RIGHT
	var think := 0.0
	while d.over == "" and seconds < 3600:
		if d.can_choose() and (d.wave >= until or not d.go_on()):
			d.go_home()
			break
		think -= 1 / 30.0
		if think <= 0: # four times a second
			think = 0.25
			var away := Vector2.ZERO
			var close := 0
			for foe in d.foes:
				var off: Vector2 = d.you.at - foe.at
				if off.length() < 110:
					away += off.normalized() * (110 - off.length())
					close += int(off.length() < 70)
			var middle: Vector2 = Vector2.ONE * DUNGEON.SIZE / 2 - d.you.at
			if close == 0 and d.foes.size() < 4 and not d.nearest().is_empty():
				way = d.you.at.direction_to(d.nearest().at)
			elif away.length() > 40:
				way = (away.normalized() + middle / 500 + away.orthogonal().normalized() * 0.4).normalized()
			else:
				way = (middle.orthogonal().normalized() + middle / 500).normalized()
			_presses(d)
		d.events.clear()
		d.step(1 / 30.0, way)
		seconds += 1 / 30.0
	if d.over == "":
		print("stuck: %s, foes %s, left %d, came %d, at %s" % [d.you, d.foes.slice(0, 3), d.left_to_beat(), d._came, d.you.at])
	return [d.wave - int(not d.resting), seconds, g.of(dex).level, d.over, d.bosses]


## Evolves as soon as it can. Returns the stones that are left.
func _grows(dex: int, g: GROWTH, stones: int) -> int:
	while not FORMS.next(dex).is_empty() and FORMS.ready(dex, FORMS.next(dex)[0], g.of(dex).level, 0) and stones >= FORMS.cost(dex):
		stones -= FORMS.cost(dex)
		g.evolve(dex, FORMS.next(dex)[0])
	return stones


## Between two visits it puts its four best attacks on the buttons: the power of each, and half more for its own type.
func _learns(dex: int, g: GROWTH) -> void:
	var types := DUNGEON.types_of(FORMS.of(dex))
	var stats := DUNGEON.stats_of(FORMS.of(dex), g.of(dex).level)
	var all := MOVES.has_learned(dex, g.of(dex).level)
	var worth := func(move: String) -> float:
		var m: Array = DUNGEON.FACTS.MOVES[move]
		return m[2] / (m[2] / 10.0 + 1) * (1 + m[2] / 200.0) * (1.5 if m[1] in types else 1.0) * stats[3 if m[4] else 1]
	all.sort_custom(func(a: String, b: String) -> bool: return worth.call(a) > worth.call(b))
	if not all.is_empty():
		g.of(dex).moves = all.slice(0, MOVES.SLOTS)


func horde_balance() -> void:
	var fell := 0 # someone who only stands there with a strong one
	for k in 4:
		var g := GROWTH.new()
		g.of(7).level = 12
		var d := DUNGEON.new()
		d.dice.seed = k
		d.begin(7, "Squirtle", g)
		for i in 30 * 400:
			d.events.clear()
			d.step(1 / 30.0, Vector2.ZERO)
		fell += int(d.over == "lost")
		print("standing still at level 12: %s after %d" % [d.over, d.beaten])
	check(fell >= 2, "only standing there is not enough")
	_visits("mossy", 4, 1, 20)


func horde_bird() -> void:
	_visits("mossy", 16, 1, 22)


## Later dungeons, from about the level that the one before leaves you at, with a Pokémon that suits.
func horde_deep() -> void:
	_visits("sandy", 1, 32, 6)
	_visits("crystal", 228, 62, 5)


func horde_middle() -> void:
	_visits("rusty", 155, 42, 6)


func horde_deepest() -> void:
	_visits("cinder", 147, 80, 6)


## Visits a dungeon again and again until every wave is beaten, without upgrades or meals. It evolves when it can.
func _visits(where: String, dex: int, level: int, most: int) -> void:
	FORMS.now = {}
	var g := GROWTH.new()
	g.of(dex).level = level
	var first := 0
	var runs := 0
	var stones := 0 if level == 1 else 9
	var text := ""
	var won := false
	while runs < most and not won:
		stones = _grows(dex, g, stones)
		g.of(dex).hp = 1.0
		_learns(dex, g)
		var out := plays(runs * 7 + 3, dex, g, {}, 99, where)
		runs += 1
		if out[4] > 0 and first == 0:
			first = runs
		stones += out[4] * (out[4] + 1) / 2
		text += " %d(%s lv %d, %d min)" % [out[0], FORMS.name_of(dex), out[2], out[1] / 60]
		won = out[3] == "won"
	FORMS.now = {}
	print("%s: %s, waves finished in each run:%s" % [CAVES.find(where).name, LURE.NAMES[dex], text])
	check(won and first <= 10 and runs >= 2, "%s beats the first boss in run %d, and everyone in run %d" % [LURE.NAMES[dex], first, runs])


## Beating the last wave of a dungeon opens the next, and that is saved. Old saves too.
func unlocking() -> void:
	var t := TOWN.new()
	check(t.cleared.is_empty() and t.cave == "mossy", "only the first one is open")
	t.cleared = ["mossy"]
	t.beat = ["mossy", "sandy"]
	t.cave = "sandy"
	var save := SAVE.fresh()
	t.store_in(save)
	var back := TOWN.new()
	back.load_from(SAVE.migrate(JSON.parse_string(JSON.stringify(save))))
	check(back.cleared == ["mossy"] and back.beat == ["mossy", "sandy"] and back.cave == "sandy", "it is saved: %s %s %s" % [back.cleared, back.beat, back.cave])
	save = SAVE.fresh()
	save.town = {"built": [], "wins": 2}
	back = TOWN.new()
	back.load_from(save)
	check("mossy" in back.beat, "who beat a boss before 0.21.0 gets no second first egg")


## Combee's honey: making it, on a bowl, and as a treat.
func honeying() -> void:
	FORMS.now = {}
	start_over()
	var h := HONEY.new()
	var c := CAMP.new()
	for i in 1201:
		h.step(0.1, 0)
	check(h.honey == 1, "one in two minutes, got %d" % h.honey)
	check(is_equal_approx(HONEY.pace(10), 2.0) and HONEY.pace(30) == HONEY.pace(10), "ten flower beds make it twice as fast")
	h.step(99999.0, 0)
	check(h.honey == 5 and h.heap() == 3, "the hive is full with five")
	FORMS.now = {415: 416}
	check(is_equal_approx(HONEY.pace(0), 2.0), "Vespiquen is twice as fast")
	FORMS.now = {}
	var m := MARKET.new()
	m.coins = 9999
	check(h.upgrade(m)[0] and m.coins == 4999 and not h.upgrade(m)[0] and m.coins == 4999 and h.room() == 10, "5,000 PokéCoins for five more")
	h.step(99999.0, 0)
	check(h.honey == 10, "and it fills up again")
	h.honey = 24 # from before, when there was more room
	var save := SAVE.fresh()
	h.store_in(save)
	var back := HONEY.new()
	back.load_from(SAVE.migrate(JSON.parse_string(JSON.stringify(save))))
	check(back.honey == h.honey and back.room() == 10, "it is saved")
	h.step(500.0, 0)
	check(h.honey == 24, "but no more comes in")
	h.take(c)
	check(c.count("honey") == 24 and h.honey == 0, "you take it all")
	var hearts := {}
	check(h.treat(7, hearts, c)[0] and hearts == {7: 1} and c.count("honey") == 19, "a treat for 5")
	check(h.treat(7, hearts, c)[0] and c.count("honey") == 9, "the next for 10")
	check(not h.treat(7, hearts, c)[0], "the third takes 15")
	c.bag.honey = 20
	check(h.treat(7, hearts, c)[0] and hearts[7] == 3 and c.count("honey") == 5, "and is the last")
	c.bag.honey = 99
	check(not h.treat(7, hearts, c)[0] and c.count("honey") == 99, "treats stop at three hearts")
	c.bag.honey = 2
	check(not h.treat(4, hearts, c)[0] and c.count("honey") == 2, "two honey are too few")
	# In a bowl, with food or without: it draws wild ones to what is near.
	c.bag.honey = 9
	c.bowls = [{"food": "oran", "meal": 3, "honey": 0}, {"food": "empty", "meal": 0, "honey": 0}] as Array[Dictionary]
	KINDLE.spots.bowl0 = Vector2(600, 800)
	KINDLE.spots.bowl1 = Vector2(880, 800)
	for i in 7:
		c.use("honey", Vector2(745, 795))
	check(c.sweet(1) == 5 and c.sweet(0) == 2, "five in one bowl at most, the rest in the other: %s" % [c.bowls])
	check(is_equal_approx(c.lured([Vector2(900, 700)]), 0.125) and is_equal_approx(c.lured([Vector2(600, 940)]), 0.05) and c.lured([Vector2(900, 400)]) == 0.0, "2.5% each, within two and a half metres")
	var f := FARM.new()
	f.add_plot("hole", Vector2(900, 700))
	f.plant(0, "oran")
	var w := WILD.make("bug")
	w.dice.seed = 4
	var came := 0
	for i in 20000:
		c.bowls[1].honey = 5
		w.phase = WILD.Phase.NONE
		if w.step(WILD.EVERY, f, 0, c, KINDLE.START, []) == "came":
			came += 1
			check(c.sweet(1) == 4, "who comes licks one up")
	check(absf(came / 20000.0 - 0.15) < 0.01, "2.5%% and 12.5%%, got %.1f%%" % (came / 200.0))
	c.empty_bowl(0)
	check(c.sweet(0) == 2 and c.full_bowl_at(Vector2(600, 800)) == 0, "honey stays when the food is gone")
	c.take_out(0)
	check(c.sweet(0) == 0, "and you can take it back")
	start_over()
	var t := TOWN.new()
	check("honey" not in t.to_build([133]) and "honey" in t.to_build([415]), "the shop needs Combee")




## What someone evolves into, what it takes, and what stays.
func evolving() -> void:
	FORMS.now = {}
	check(FORMS.next(1) == [2] and FORMS.level_for(1, 2) == 16 and FORMS.cost(1) == 1 and FORMS.asks(1, 2) == "level 16 and 1 Memory Stone", "Bulbasaur: " + FORMS.asks(1, 2))
	check(FORMS.next(133).size() == 7 and FORMS.asks(133, 134) == "3 hearts or level 20, and 1 Memory Stone" and FORMS.next(327).is_empty(), "Eevee has seven ways: " + FORMS.asks(133, 134))
	check(not FORMS.ready(1, 2, 15, 5) and FORMS.ready(1, 2, 16, 0) and not FORMS.ready(133, 134, 19, 2) and FORMS.ready(133, 134, 1, 3) and FORMS.ready(133, 134, 20, 0), "ready or not")
	var g := GROWTH.new()
	g.of(1).level = 32
	var had := MOVES.has_learned(1, 32)
	g.evolve(1, 2)
	check(FORMS.name_of(1) == "Ivysaur" and FORMS.next(1) == [3] and FORMS.asks(1, 3) == "level 32 and 2 Memory Stones", "then Venusaur: " + FORMS.asks(1, 3))
	g.evolve(1, 3)
	check(FORMS.next(1).is_empty() and FORMS.line(1, 3) == [1, 2, 3] and FORMS.line(1, 6).is_empty(), "and that is the last")
	check(had.all(func(move: String) -> bool: return move in MOVES.has_learned(1, 32)), "it forgets nothing it had learned")
	var d := DUNGEON.new()
	d.begin(1, FORMS.name_of(1), g)
	check(d.you.dex == 3 and d.you.who == 1 and d.you.stats == DUNGEON.stats_with(3, 32, [0, 0, 0]) and d.you.name == "Venusaur", "it fights as what it is now")
	d._earn(40000)
	check(g.of(1).level > 32 and not g.all.has(3) and d.you.stats == DUNGEON.stats_with(3, g.of(1).level, [0, 0, 0]), "and its level is its own")
	var b := FORMS.now.duplicate()
	var save := SAVE.fresh()
	g.store_in(save)
	GROWTH.new().load_from(JSON.parse_string(JSON.stringify(save)))
	check(FORMS.now == b and b == {1: 3}, "saved and read back: %s" % FORMS.now)
	save.growth["1"].form = 6
	GROWTH.new().load_from(save)
	check(FORMS.now.is_empty(), "a form from another family is dropped")
	for dex: int in FORMS.EVOLUTIONS.INTO:
		for one: Array in FORMS.EVOLUTIONS.INTO[dex]:
			check(WALKER.has(one[0]) and DUNGEON.FACTS.POKEMON.has(one[0]) and ResourceLoader.exists("res://portraits/%d.png" % one[0]) and not FORMS.called(one[0]).begins_with("No."), "%d has a sprite, a portrait, a name and facts" % one[0])
	# The moment itself.
	var e := EVOLVE.new()
	var changes := 0
	var was := false
	while not e.over() and e.t < 30:
		e.step(1 / 60.0)
		changes += int(e.shows_new() != was)
		was = e.shows_new()
	check(was and changes > 12 and absf(e.t - EVOLVE.ENDS - EVOLVE.FADE) < 0.1, "it changes back and forth %d times and ends by itself after %.1f s" % [changes, e.t])
	e = EVOLVE.new()
	e.step(1.0)
	e.next()
	check(e.shows_new() and e.leaves < 0, "a button goes to the moment itself")
	e.step(EVOLVE.CLEAR + 0.1)
	e.next()
	e.step(0.6)
	check(e.over(), "and the next one home")
	var t := TOWN.new()
	check("shrine" not in t.to_build([1]), "no shrine before the first boss")
	t.wins = 1
	check("shrine" in t.to_build([1]), "and then you can build it")
	FORMS.now = {}


## More than ten flower beds, each with its own design.
func many_flowers() -> void:
	var f := start_over()
	var c := CAMP.new()
	c.add("flower", 14)
	var words := ""
	for i in 14:
		words = f.put_flower(Vector2(200 + i * 40, 900), c, i % 2)
	check(f.flowers.size() == 14 and c.count("flower") == 0 and words.contains("for show"), "14 beds: " + words)
	check(is_equal_approx(f.growth(), 1.5) and is_equal_approx(f.eaten_chance(), 0.1), "ten of them count")
	check(f.look_of("flower:4", "flower") == 0 and f.look_of("flower:5", "flower") == 1, "each has its design")
	f.set_look("flower:4", 1)
	var save := SAVE.fresh()
	f.store_in(save)
	var back := FARM.new()
	back.load_from(JSON.parse_string(JSON.stringify(save)))
	check(back.flowers == f.flowers and back.look_of("flower:4", "flower") == 1 and back.look_of("flower:13", "flower") == 1, "all of it is saved")
	start_over()


## Bug's Loom: who can work there, what they make, and when you can build it.
func weaving() -> void:
	start_over()
	var t := TOWN.new()
	check("loom" not in t.to_build([133, 7]) and "loom" in t.to_build([133, 10]), "the first bug unlocks the loom")
	check("spinda" not in t.to_build([10]) and "spinda" in t.to_build([327]), "and Spinda its own shop")
	check(LOOM.is_bug(415) and not LOOM.is_bug(7) and LOOM.eligible([7, 10, 133, 13]) == [10, 13], "only bugs spin")
	var l := LOOM.new()
	l.dice.seed = 3
	var party := [7, 10, 13]
	check(l.assign(0, party)[0] and party == [7, 13] and l.numbers() == [10], "a bug goes to the loom")
	var seen := {}
	for i in 2000: # one bug, five minutes at a time
		seen[l.step(300.0)] = true
	var each := l.string / 2000.0
	check(seen.keys().min() == 1 and seen.keys().max() == 5 and seen.size() == 5 and absf(each - 3) < 0.15, "1 to 5 string each time, %.2f on average" % each)
	l.string = 0
	check(l.step(299.0) == 0 and l.step(1.5) > 0, "after five whole minutes")
	check(l.earned.item > 0, "string is harvesting too")
	l.assign(1, party)
	check(l.numbers() == [10, 13] and party == [7], "two at work")
	var c := CAMP.new()
	l.string = 12
	KINDLE.spots.loom = Vector2(480, 620)
	check(l.actions(Vector2(480, 640), true)[0].id == "string" and l.actions(Vector2(900, 640), true).is_empty(), "you take it at the loom")
	l.take(c)
	check(c.count("string") == 12 and l.string == 0 and l.heap() == 0, "it goes into your bag")
	l.string = 7
	var save := SAVE.fresh()
	l.store_in(save)
	var back := LOOM.new()
	back.load_from(SAVE.migrate(JSON.parse_string(JSON.stringify(save))))
	check(back.string == 7 and back.numbers() == [10, 13], "it is saved")
	back.assign(0, party)
	check(party == [7, 10] and back.numbers() == [13], "and a bug can come back")
	start_over()


## Nets: made of string, in the river only, ten catches each.
func fishing() -> void:
	var f := start_over()
	var c := CAMP.new()
	c.bag = {"string": 9}
	check(CAMP.RECIPES.net.cost == {"string": 5}, "5 string for a net")
	check(LAYOUT.why_not("net", LAYOUT.settle("net", Vector2(1370, 700)), f) == "", "it goes in the river: " + LAYOUT.why_not("net", LAYOUT.settle("net", Vector2(1370, 700)), f))
	check(LAYOUT.why_not("net", LAYOUT.settle("net", Vector2(600, 900)), f) != "", "and not in the forest")
	f.nets.put(Vector2(1370, 700), 2)
	f.nets.dice.seed = 5
	var at: Vector2 = f.nets.all[0].at
	check(KINDLE.river_gap(at) == 0 and at.x < KINDLE.river_x(at.y), "it stands in the water by the bank")
	var shore := KINDLE.inside(at)
	check(shore.distance_to(at) < NETS.REACH, "and you can reach it, from %.0f away" % shore.distance_to(at))
	check(not f.nets.step(59.0) and f.nets.step(1.5) and f.nets.actions(shore)[0].id == "net", "something in it after a minute")
	f.nets.empty(0, c)
	check(f.nets.all.size() == 1 and f.nets.actions(shore).is_empty(), "emptied, it goes on")
	for i in 30:
		f.nets.step(60.0)
	check(f.nets.worn_out(0) and f.nets.all[0].used == 10, "ten times and no more")
	var save := SAVE.fresh()
	f.store_in(save)
	var back := FARM.new()
	back.load_from(JSON.parse_string(JSON.stringify(save)))
	check(back.nets.all.size() == 1 and back.nets.all[0].at == at and back.nets.all[0].look == 2 and back.nets.all[0].holds == f.nets.all[0].holds and back.nets.worn_out(0), "it is saved")
	f.nets.empty(0, c)
	check(f.nets.all.is_empty(), "then it breaks")
	var share := 0.0
	for find: Array in NETS.FINDS:
		share += find[1]
	check(is_equal_approx(share, 1.0), "the chances add up")
	start_over()


## Spinda: attacks from before, for PokéCoins, and only what it could know.
func remembering() -> void:
	var g := GROWTH.new()
	g.of(7).level = 30
	var one := g.of(7)
	var knows := MOVES.known(7, one)
	var could := MOVES.could(7, one)
	check(knows.size() == 4 and not could.is_empty() and could.all(func(m: String) -> bool: return m not in knows), "it can remember %s" % [could])
	check(MOVES.price(7, one, could[0]) == DUNGEON.FACTS.MOVES[could[0]][2] * 250, "for 250 PokéCoins for each point of power")
	MOVES.teach(7, one, could[-1], knows[1])
	var after := MOVES.known(7, one)
	check(after.size() == 4 and after[1] == could[-1] and knows[1] not in after and knows[1] in MOVES.could(7, one), "the new one takes the place of the old one, got %s" % [after])
	for i in 30:
		g.feed_candy(7, 1)
	check(MOVES.known(7, one) == after, "what you chose stays when it grows")
	var fresh := MOVES.could(7, one).filter(func(m: String) -> bool: return m not in MOVES.learned(7, 30))
	check(not fresh.is_empty() and MOVES.price(7, one, fresh[0]) == 0, "what it grew into is free")
	var save := SAVE.fresh()
	g.store_in(save)
	var back := GROWTH.new()
	back.load_from(SAVE.migrate(JSON.parse_string(JSON.stringify(save))))
	check(MOVES.known(7, back.of(7)) == after, "it is saved, got %s" % [MOVES.known(7, back.of(7))])
	var d := DUNGEON.new()
	d.begin(7, "Squirtle", back)
	check(d.you.moves == after, "and it fights with them, got %s" % [d.you.moves])
	for dex: int in LURE.NAMES:
		for level: int in [1, 20, 100]:
			g.of(dex).level = level
			check(MOVES.could(dex, g.of(dex)).all(func(m: String) -> bool: return MOVES.words(m).length() < 70), "words for the attacks of %d" % dex)


## What changed in version 6 costs nobody anything.
func giving_back() -> void:
	var save := SAVE.migrate({"version": 5, "name": "A", "bag": {"stone": 3.0}, "market": {"coins": 20.0, "up_hp": 2.0, "up_coins": 1.0}, "farm": {"house": true, "roads": [{"id": "main", "kind": "stone", "line": []}, {"id": "road1", "kind": "wood", "line": [[300.0, 900.0], [360.0, 900.0], [440.0, 900.0]]}]}})
	check(save.market.coins == 220, "50, 100 and 50 PokéCoins come back, got %s" % save.market.coins)
	check(save.bag.stone > 40 and save.bag.log > 20, "and the logs and stones of the first road, got %s" % save.bag)
	var f := start_over(save)
	check(f.lines.keys() == ["road1"] and f.surface == {"road1": "wood"}, "your own road stays, got %s" % f.surface)
	check(not KINDLE.on_soil(Vector2(1000, KINDLE.road_y(1000))) and KINDLE.in_ring(KINDLE.CENTRE), "of the first road only the circle is left")
	start_over()
	check(KINDLE.made_roads.is_empty(), "a new game has no road at all")


## Roads lie under everything: you can build on them, and draw them under what stands.
func over_roads() -> void:
	var f := old_town()
	for what: String in ["pot", "flower", "torch", "board"]:
		check(LAYOUT.why_not(what, Vector2(945, 890), f) == "", "a %s stands on a road: %s" % [what, LAYOUT.why_not(what, Vector2(945, 890), f)])
	var d := stroke(f, "road", [Vector2(1010, 640), Vector2(1125, 640), Vector2(1240, 640)])
	check(f.plans.road.size() == 1 and f.plans.road[0][-1].x > 1200, "a road goes on under the farmhouse: " + d.why)
	start_over()


## Which design everything has.
func designing() -> void:
	var f := old_town()
	for model: String in LAYOUT.LOOKS:
		var sizes := {}
		for look in LAYOUT.looks(model):
			var pen := PEN.new()
			DESIGNS.thing(pen, model, null, look)
			var drawn := [hash(pen._verts), hash(pen._cols)]
			for one: Array in pen._done:
				drawn.append(hash(one[0].surface_get_arrays(0)) if one.size() == 2 else hash(one[0]) + hash(one[1]))
			sizes[drawn] = true
		check(sizes.size() == LAYOUT.looks(model), "every design of the %s is another one" % model)
	check(f.look_of("house", "house") == 0 and f.look_of("bed:1", "bed") == 0, "everything starts with the first")
	f.set_look("house", 2)
	f.set_look("bed:1", 1)
	f.set_look("home", 2)
	f.set_look("bag", 1)
	check(f.look_of("bed:1", "bed") == 0 and f.look_of("torch:0", "torch") == 0, "a design that is gone becomes the one that stayed")
	check(f.look_of("home", "stonehouse") == 2 and f.look_of("home", "tent") == 0, "there is only one tent")
	var save := SAVE.fresh()
	f.store_in(save)
	var back := FARM.new()
	back.load_from(JSON.parse_string(JSON.stringify(save)))
	check(back.look_of("house", "house") == 2 and back.look_of("bag", "bag") == 1 and back.look_of("home", "cottage") == 2, "a save remembers it")
	LAYOUT.move("bag", Vector2(1100, 560), f)
	check(f.look_of("bag", "bag") == 1, "it keeps its design when it moves")
	check(FARM.half({"plank": 24}) == {"plank": 12} and FARM.half({"stone": 15}) == {"stone": 8}, "another one costs half, rounded up")
	start_over()


func reading() -> void:
	start_over()
	var c := CAMP.new()
	check(c.action(KINDLE.BOOK + Vector2(0, 14), false).get("id", "") == "book", "the book lies by the fire")
	c.book = true
	check(c.action(KINDLE.BOOK + Vector2(0, 14), false).get("id", "") != "book", "until you have it")
	var save := SAVE.fresh()
	c.store_in(save)
	var back := CAMP.new()
	back.load_from(SAVE.migrate(JSON.parse_string(JSON.stringify(save))))
	check(back.book, "it is saved")
	back.load_from(SAVE.migrate({"version": 4, "name": "A"}))
	check(not back.book, "in an old save it still lies there")
	# Every page has words and a picture, fits on the paper and says what the rules do.
	for tab in BOOK.TABS.size():
		check(BOOK.entries(tab).size() <= BOOK.ROWS * BOOK.columns(tab), "the list of %s fits" % BOOK.TABS[tab])
		for id: String in [""] + BOOK.entries(tab):
			var page := BOOK.page(tab, id)
			check(page.title != "" and page.words != "" and page.icon != "", "there is something about %s" % id)
			var high: float = 54 + FONT.get_multiline_string_size(page.words, HORIZONTAL_ALIGNMENT_LEFT, BOOK.LEFT.size.x, 15).y + page.rows.size() * 25
			check(high <= BOOK.LEFT.size.y, "%s fits on the page, %.0f high" % [page.title, high])
			for row: Array in page.rows:
				check(row.size() == 3 and row[2] is String, "%s is a line" % [row])
	# What you haven't unlocked is grey, with a hint (owner, 0.22.0).
	var start := {"owned": [133], "built": [], "house": false, "birds": false, "open": false, "cleared": [], "wins": 0}
	var all := {"owned": LURE.NAMES.keys(), "built": TOWN.BUILDINGS.keys(), "house": true, "birds": true, "open": true, "cleared": CAVES.keys(), "wins": 3}
	var shut := 0
	for tab in 4:
		for id: String in BOOK.entries(tab):
			check(BOOK.locked(tab, id, all) == "", "%s is open in the end" % id)
			var why := BOOK.locked(tab, id, start)
			shut += int(why != "")
			if why != "":
				var page := BOOK.page(tab, id, start)
				check(page.rows.is_empty() and page.words.contains(why) and not BOOK.page(tab, id, all).has("locked"), "only the hint for %s" % id)
	check(shut > 20 and BOOK.locked(0, "river", start) == "" and BOOK.locked(1, "bed", start) == "" and BOOK.locked(2, "fence", start) == "", "%d are grey at the start" % shut)
	check(BOOK.locked(3, "mossy", start) != "" and BOOK.locked(3, "rusty", {"owned": [], "built": [], "house": false, "birds": false, "open": true, "cleared": ["mossy"], "wins": 3}).contains("Quicksand"), "one dungeon after another")
	for id: String in ["river", "tree"]:
		var rows: Array = BOOK.page(0, id).rows.filter(func(row: Array) -> bool: return not row[0].ends_with("_egg"))
		check(rows.reduce(func(sum: float, row: Array) -> float: return sum + float(row[2]), 0.0) == 100, "%s adds up to 100%%: %s" % [id, rows])
	check(BOOK.page(0, "tree").rows[0][2] == "50%" and BOOK.page(0, "woods").rows[0][2] == "40%" and BOOK.page(0, "nets").rows[0][2] == "70%", "sticks 50%; deep in the woods 40%; stones in a net 70%")


## Rare Candies: at most one in a wave, with the number of the wave as the chance, and what they do in the nursery.
func sweets() -> void:
	var g := GROWTH.new()
	for wave: int in [1, 11, 31]:
		var d := DUNGEON.new()
		d.begin(7, "Squirtle", g, {}, 0, false, "cinder")
		d.sweets.seed = wave
		var found := 0
		for i in 4000:
			d.wave = wave - 1
			d.next_wave()
			check(d._candy_from >= 0 and d._candy_from <= d.to_beat(wave), "one of this wave has it")
			found += int(d._candy_from > 0)
		check(absf(found / 4000.0 - wave * 0.01) < 0.02, "wave %d: %.1f%%" % [wave, found / 40.0])
	g.of(7).level = 9
	g.of(7).points = 900
	check(not g.feed_candy(7, 0)[0] and g.of(7).level == 9, "not without one")
	check(g.feed_candy(7, 1)[0] and g.of(7).level == 10 and g.of(7).points == 900, "one level, and what it had learned stays")
	g.of(7).level = 99
	check(g.feed_candy(7, 1)[0] and g.of(7).level == 100 and not g.feed_candy(7, 1)[0], "up to level 100")
	check(CAMP.ITEMS.rare_candy.tab == "Upgrades" and CAMP.ITEMS.torch.tab == "Key items" and CAMP.ITEMS.trap.tab == "Key items", "where it is in the bag")
	for id: String in CAMP.ITEMS:
		check(CAMP.ITEMS[id].tab in CAMP.TABS, id + " has a tab")


## The buttons, which you can change in the book.
func rebinding() -> void:
	KEYS.file = "user://test_buttons.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(KEYS.file))
	var on := func(action: String) -> Array: return InputMap.action_get_events(action).filter(func(e: InputEvent) -> bool: return e is InputEventJoypadButton).map(func(e: InputEventJoypadButton) -> int: return e.button_index)
	var typed := func(action: String) -> int: return InputMap.action_get_events(action).filter(func(e: InputEvent) -> bool: return e is InputEventKey).size()
	var keyboard: int = typed.call("act")
	var first := {}
	for row: String in KEYS.ROWS:
		for action: String in KEYS.ROWS[row].does:
			first[action] = on.call(action)
			check(first[action] == [KEYS.ROWS[row].pad], "%s starts on %s, as in the project: %s" % [action, KEYS.NAMES[KEYS.ROWS[row].pad], first[action]])
	KEYS.read()
	check(KEYS.label("act") == "A" and KEYS.label("bag") == "Start", "the usual names")
	var words := KEYS.bind("act", 1) # A and B change places
	check(KEYS.label("act") == "B" and KEYS.label("back") == "A" and on.call("act") == [1] and on.call("back") == [0] and on.call("build") == [0] and typed.call("act") == keyboard, "they change places: " + words)
	KEYS.bind("cut", 7)
	check(KEYS.label("cut") == "L3" and on.call("cut") == [7] and not KEYS.can_be(11), "a free button, and never the D-pad")
	KEYS.pads = {}
	KEYS.read()
	check(KEYS.label("act") == "B" and KEYS.label("cut") == "L3", "they are remembered")
	KEYS.reset()
	check(first.keys().all(func(action: String) -> bool: return on.call(action) == first[action]), "and back to the beginning")
	var out := FileAccess.open(KEYS.file, FileAccess.WRITE)
	out.store_string('{"act": 3}')
	out.close()
	KEYS.read()
	check(KEYS.label("act") == "A", "a broken file changes nothing")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(KEYS.file))


## Fences: you draw them, they cost sticks, and nobody walks through one.
func fencing() -> void:
	var f := old_town()
	var c := CAMP.new()
	var at := Vector2(700, 760)
	check(f.fence_needs(c) != "", "first a plan")
	f.plans.fence = [PackedVector2Array([at, at + Vector2(FARM.METRE * 2, 0)])]
	for t: Dictionary in f.in_way("fence"):
		f.fell(t)
	c.bag = {"stick": 49}
	check(f.metres("fence") == 2 and not f.build_fence(c)[0], "two metres take 50 sticks: " + f.fence_needs(c))
	c.bag.stick = 60
	check(f.build_fence(c)[0] and c.count("stick") == 10 and f.fences.size() == 1 and f.plans.fence.is_empty(), "then it stands")
	var line: PackedVector2Array = f.fences[0].line
	# Against it from everywhere, with the stick and with a finger.
	for finger: bool in [false, true]:
		for i in 48:
			var h := KINDLE.new()
			var side := 1.0 if i % 2 else -1.0
			h.at = at + Vector2(6 + i * 2.2, 40 * side)
			var to := at + Vector2(6 + (i * 31) % 104, -40 * side)
			var was := h.at
			for k in 50:
				if finger:
					h.goal = to
				h.walk(Vector2.ZERO if finger else was.direction_to(to), 1 / 60.0)
				check(KINDLE.gap_to_line(line, h.at) > KINDLE.WALL - 0.6, "never on it, %.1f" % KINDLE.gap_to_line(line, h.at))
				check(Geometry2D.segment_intersects_segment(was, h.at, line[0], line[-1]) == null, "never through it")
				was = h.at
				if finger and h.goal == null:
					break
	var save := SAVE.fresh()
	f.store_in(save)
	var back := FARM.new()
	back.load_from(SAVE.migrate(JSON.parse_string(JSON.stringify(save))))
	check(back.fences.size() == 1 and back.fences[0].line.size() == line.size() and KINDLE.walls.size() == 1, "it is saved")
	check(LAYOUT.removable(at + Vector2(50, 0), f) == "fence:0", "you can point at it")
	check(f.built_over(at + Vector2(40, 5)), "no tree grows back there")
	f.remove_fence(0, c)
	check(f.fences.is_empty() and c.count("stick") == 60 and KINDLE.walls.is_empty(), "and the sticks come back: %d" % c.count("stick"))
	start_over()


## Every place in the Pokédex where wild ones come, with the chances of the rules.
func habitats() -> void:
	start_over()
	var f := FARM.new()
	var c := CAMP.new()
	var wilds := WILD.KINDS.keys().map(func(kind: String) -> RefCounted: return WILD.make(kind))
	check(DEX.HABITATS.size() == WILD.KINDS.size() + LURE.COMERS.size(), "all of them")
	var tell := func(id: String, owned := []) -> Array: return DEX.chances(id, wilds, f, c, 1, owned)
	check(tell.call("bug")[1] == 0.0 and tell.call("rock")[0] == "5%", "no trees, no bugs; the mountain is always there")
	f.add_plot("hole", Vector2(900, 700))
	f.plant(0, "oran")
	check(tell.call("bug")[0] == "2.5%" and tell.call("bug")[2].contains("0.5% for each of the 5"), "one of five: " + tell.call("bug")[2])
	check(tell.call("bug", WILD.KINDS.bug)[2].contains("everyone"), "nobody left: " + tell.call("bug", WILD.KINDS.bug)[2])
	KINDLE.spots["bowl0"] = Vector2(900, 800)
	c.bowls = [{"food": "empty", "meal": 0, "honey": 3}] as Array[Dictionary]
	check(tell.call("bug")[0] == "10%" and tell.call("rock")[0] == "5%" and tell.call("bug")[2].contains("Honey adds 7.5%"), "honey counts close by only: " + tell.call("bug")[2])
	check(tell.call("oran")[0] == "20% to 60%" and is_equal_approx(tell.call("oran")[1], 0.6), "a bowl")
	for id: String in DEX.HABITATS:
		check(DEX.who_comes(id).size() <= 6 and FONT.get_multiline_string_size(tell.call(id)[2], HORIZONTAL_ALIGNMENT_LEFT, 334, 14).y < FONT.get_height(14) * 2.5, "%s fits: %s" % [id, tell.call(id)[2]])
	start_over()


## Without a farmhouse there is room for one field and one berry plot, and they grow.
func first_field() -> void:
	var f := start_over()
	check(not f.house and f.most("bed") == 1 and f.most("hole") == 1, "one of each")
	f.add_plot("bed", Vector2(1000, 760))
	f.plant(0, "wheat")
	check(not f.actions(Vector2(1000, 760), CAMP.new(), []).is_empty(), "you can work on it")
	for i in 2:
		f.water(0)
		f.step(FARM.CYCLE + 1, Vector2(1000, 760))
	check(f.ripe(0), "and it grows")
	f.house = true
	check(f.most("bed") == 8 and f.most("hole") == 6, "more with a farmhouse")
	start_over()


## A trap beside a crop field.
func trapping() -> void:
	var f := old_town()
	var c := CAMP.new()
	c.bag = {"string": 5, "stone": 3}
	check(c.craft("trap")[0] and c.bag.get("trap", 0) == 1 and c.count("string") == 0 and c.count("stone") == 0, "5 string and 3 stones")
	var bed := range(f.plots.size()).filter(func(i: int) -> bool: return not f.is_tree(i))[0] as int
	var was := f.eaten_chance(bed)
	check(f.untrapped_at(f.place(bed)) == bed, "you stand by a field without one")
	f.set_trap(bed, c)
	check(is_equal_approx(was - f.eaten_chance(bed), 0.1) and c.count("trap") == 0 and f.untrapped_at(f.place(bed)) != bed, "10 points less")
	var save := SAVE.fresh()
	f.store_in(save)
	var back := FARM.new()
	back.load_from(SAVE.migrate(JSON.parse_string(JSON.stringify(save))))
	check(back.plots[bed].trap == 5, "it is saved")
	save.farm.plots[bed].trap = true
	back.load_from(save)
	check(back.plots[bed].trap == 5, "one from before is as good as new")
	# It breaks once it has saved five crops.
	var saved := 0
	var said := ""
	for i in 400:
		if f.plots[bed].trap == 0:
			break
		f.plant(bed, "wheat")
		var before: int = f.plots[bed].trap
		f.plots[bed].merge({"stage": FARM.BED_CYCLES - 1, "wet": true, "time": 9999.0}, true)
		var words := f.step(0.1, KINDLE.START)
		if f.plots[bed].trap < before:
			saved += 1
			said = words
			check(f.ripe(bed), "the crop is still there")
		f.clear_plot(bed)
	check(saved == 5 and said.contains("broke") and f.untrapped_at(f.place(bed)) == bed, "after five it breaks: %s" % said)
	c.bag.trap = 1
	f.set_trap(bed, c)
	f.remove_plot(bed, c)
	check(c.count("trap") == 1, "and it comes back with the field")
	start_over()


## The dojo: who trains, what they get, and what a better one costs.
func training() -> void:
	FORMS.now = {}
	var d := DOJO.new()
	var g := GROWTH.new()
	var m := MARKET.new()
	var party := [7, 4, 1, 16, 133]
	d.dice.seed = 5
	check(d.assign(0, party, g)[0] and d.hands == [7] and party == [4, 1, 16, 133] and not d.assign(1, party, g)[0], "one at first")
	var total := 0
	var most := 0
	for i in 600:
		var was: int = g.of(7).points
		g.of(7).level = 50
		d.step(60.0, g)
		total += g.of(7).points - was
		most = maxi(most, g.of(7).points - was)
	check(most == 25 and absf(total / 600.0 - 12.5) < 1, "0 to 25 exp a minute, got %.1f" % (total / 600.0))
	for step: Array in [[5000, 2, 50], [10000, 3, 75], [15000, 4, 100]]:
		m.coins = step[0] - 1
		check(not d.upgrade(m)[0], "not with too few coins")
		m.coins = step[0]
		check(d.upgrade(m)[0] and m.coins == 0 and d.now().room == step[1] and d.now().exp == step[2], "%d: %d can train" % [step[0], step[1]])
	m.coins = 999999
	check(not d.upgrade(m)[0] and m.coins == 999999, "that is all")
	while not party.is_empty() and d.assign(d.hands.size(), party, g)[0]:
		pass
	check(d.hands.size() == 4 and party.size() == 1, "four at once")
	g.of(4).level = 1
	g.of(4).points = 0
	var ups := []
	for i in 20:
		ups += d.step(60.0, g)
	check(4 in ups and g.of(4).level > 1, "they grow: %s" % [ups])
	var save := SAVE.fresh()
	d.store_in(save)
	var back := DOJO.new()
	back.load_from(SAVE.migrate(JSON.parse_string(JSON.stringify(save))))
	check(back.hands == d.hands and back.level == 4, "it is saved")
	back.load_from(SAVE.migrate({"version": 7, "name": "A"}))
	check(back.hands.is_empty() and back.level == 1, "older saves have none")
	check(d.assign(0, party, g)[0] and d.hands.size() == 3 and party.size() == 2, "and back")
	var t := TOWN.new()
	check("dojo" not in t.to_build([133, 7]) and "dojo" in t.to_build([447]), "the dojo needs Riolu")
	check("lab" not in t.to_build([133, 7]) and "lab" in t.to_build([172]), "the lab an electric one")


## Potential, and the vitamins that raise it.
func vitamins() -> void:
	FORMS.now = {}
	var g := GROWTH.new()
	check(g.of(133).pot == [250, 250, 250] and g.of(7).pot == [0, 0, 0], "Eevee begins with a quarter")
	check(is_equal_approx(GROWTH.times(0), 0.85) and is_equal_approx(GROWTH.times(600), 1.0) and is_equal_approx(GROWTH.times(1000), 1.1), "what it does")
	check(not g.vitamin(7, 1, 0, "Protein")[0], "not without one")
	for i in 20:
		check(g.vitamin(7, 1, 1, "Protein")[0], "5% each")
	check(g.of(7).pot == [0, 1000, 0] and not g.vitamin(7, 1, 1, "Protein")[0], "up to 100%%, and only that stat: %s" % [g.of(7).pot])
	var plain := DUNGEON.stats_of(7, 50)
	var now := DUNGEON.stats_with(7, 50, g.of(7).pot)
	check(now[0] == roundi(plain[0] * 0.85) and now[1] == roundi(plain[1] * 1.1) and now[3] == roundi(plain[3] * 1.1) and now[2] == roundi(plain[2] * 0.85) and now[5] == plain[5], "health, both attacks and both defenses: %s" % [now])
	g.of(7).level = 50
	var d := DUNGEON.new()
	d.begin(7, "Squirtle", g)
	check(d.you.stats == now, "and it fights with them")
	var save := SAVE.fresh()
	g.store_in(save)
	var back := GROWTH.new()
	back.load_from(SAVE.migrate(JSON.parse_string(JSON.stringify(save))))
	check(back.of(7).pot == [0, 1000, 0] and back.of(133).pot == [250, 250, 250], "it is saved")


## What is in the chests.
func opening() -> void:
	var dice := RandomNumberGenerator.new()
	dice.seed = 8
	for cave: Dictionary in CAVES.ALL:
		var id: String = cave.key + "_chest"
		check(CHESTS.is_chest(id) and CAMP.ITEMS.has(cave.key + "_dna"), id)
		var dna := 0
		var pills := 0
		for i in 4000:
			var got := CHESTS.open(id, dice)
			check(got.coin >= CHESTS.COINS[cave.key][0] and got.coin <= CHESTS.COINS[cave.key][1], "coins")
			dna += got.get(cave.key + "_dna", 0)
			for kind: String in CHESTS.KINDS:
				pills += int(got.has(kind))
			check(got.keys().all(func(what: String) -> bool: return what in ["coin", cave.key + "_dna"] + CHESTS.KINDS), "nothing else")
		check(absf(dna / 4000.0 - CHESTS.DNA) < 0.03 and absf(pills / 4000.0 - (CHESTS.VITAMINS if cave.key == "rusty" else 0.0)) < 0.03, "%s: %d DNA, %d times vitamins in 4000" % [id, dna, pills])
	check(CHESTS.words({"coin": 70, "iron": 2}) == "In the chest: 70 PokéCoins, 2 Iron.", CHESTS.words({"coin": 70, "iron": 2}))


## What a Pokémon learns waits until you add it.
func new_attacks() -> void:
	FORMS.now = {}
	var g := GROWTH.new()
	g.of(7)
	var had := MOVES.known(7, g.of(7))
	g.gain(7, 9000)
	var one := g.of(7)
	check(one.level > 10 and MOVES.known(7, one) == had and not MOVES.fresh(one).is_empty(), "level %d, and it still knows %s; new: %s" % [one.level, had, MOVES.fresh(one)])
	var new: String = MOVES.fresh(one)[0]
	check(MOVES.price(7, one, new) == 0, "for free")
	MOVES.teach(7, one, new)
	check(new in MOVES.known(7, one) and new not in MOVES.fresh(one) and new in MOVES.keyed(7, one), "then it is on a button")
	var save := SAVE.fresh()
	g.store_in(save)
	var back := GROWTH.new()
	back.load_from(SAVE.migrate(JSON.parse_string(JSON.stringify(save))))
	check(MOVES.fresh(back.of(7)) == MOVES.fresh(one) and MOVES.known(7, back.of(7)) == MOVES.known(7, one), "it is saved")
	back.load_from(SAVE.migrate({"version": 7, "name": "A", "growth": {"7": {"level": 20.0}}}))
	check(MOVES.known(7, back.of(7)) == MOVES.usual(7, 20), "an old save keeps what was in use")
	var was := MOVES.known(7, back.of(7))
	back.evolve(7, 8)
	check(MOVES.known(7, back.of(7)) == was, "evolving changes nothing by itself")
	FORMS.now = {}


const EXPECTED_RANDOM := [0.7202267837710679, 0.03866216051392257, 0.4561921926215291, 0.07492800964973867, 0.7630053898319602, 0.481180417817086]
