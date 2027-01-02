extends Node
## Plays the real game with real input events and saves pictures of both screens.
## godot --path . res://tests/tour.tscn -- --screens=single --shots=DIR

const KINDLE_START := Vector2(656, 594)

var dir := "user://shots"
var part := "" # "opening", "world" or "speed"; all when empty
var failed := 0
var finished := 0 # parts that ran to their end: a script error stops one quietly
var main: Node


func check(ok: bool, label: String) -> void:
	print(("ok    " if ok else "FAIL  ") + label)
	if not ok:
		failed += 1


func frames(count: int) -> void:
	for i in count:
		await get_tree().process_frame


func shot(label: String) -> void:
	await frames(3)
	await RenderingServer.frame_post_draw
	main.top_viewport.get_texture().get_image().save_png("%s/%s_top.png" % [dir, label])
	main.bottom_viewport.get_texture().get_image().save_png("%s/%s_bottom.png" % [dir, label])


func press(button: JoyButton) -> void:
	for down: bool in [true, false]:
		var event := InputEventJoypadButton.new()
		event.button_index = button
		event.pressed = down
		Input.parse_input_event(event)
		await frames(3)


func type(key: Key, letter := "") -> void:
	for down: bool in [true, false]:
		var event := InputEventKey.new()
		event.keycode = key
		event.physical_keycode = key
		event.unicode = letter.unicode_at(0) if down and letter != "" else 0
		event.pressed = down
		Input.parse_input_event(event)
		await frames(3)


## A finger on the bottom screen, sent through its viewport like the Android plugin does.
func touch(at: Vector2) -> void:
	for down: bool in [true, false]:
		var event := InputEventScreenTouch.new()
		event.position = at
		event.pressed = down
		main.bottom_viewport.push_input(event, true)
		await frames(2)


## A finger on the top screen, along the land, as the Android plugin and the addon send it.
func draw(points: Array) -> void:
	var view: Node2D = main.top._hollow
	for i in points.size():
		if i == 0:
			main.look = main.top.within((points[0] + points[-1]) / 2)
			await frames(40) # the picture goes there
			var down := InputEventScreenTouch.new()
			down.position = view.to_screen(points[0])
			down.pressed = true
			main.top_viewport.push_input(down, true)
			await frames(2)
			continue
		for k in range(1, 9):
			var drag := InputEventScreenDrag.new()
			drag.position = view.to_screen(points[i - 1].lerp(points[i], k / 8.0))
			main.top_viewport.push_input(drag, true)
			await frames(1)
	var up := InputEventScreenTouch.new()
	up.position = view.to_screen(points[-1])
	main.top_viewport.push_input(up, true)
	await frames(2)


## Puts what you are placing at a spot on the land.
func put(at: Vector2) -> void:
	main.aim = at
	main.look = at
	await frames(3)
	check(main.ghost.why == "", "there is room for %s at %s: %s" % [main.ghost.key, at, main.ghost.why])
	await press(JOY_BUTTON_A)


## Opens the Build menu and presses A on one entry.
func build(id: String, tab := 0) -> void:
	if main.menu_box.open != "build":
		main.open_build()
	main.menu_box.tab = tab
	main.menu_box.on_tabs = false
	main.menu_box.cursor = main.menu_entries().find(id)
	check(main.menu_box.cursor >= 0, "the Build menu has " + id)
	await frames(2)
	await press(JOY_BUTTON_A)


func at_moment(index: int, seconds: float) -> void:
	main.story.index = index
	main.story.t = seconds


func _ready() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--shots="):
			dir = arg.trim_prefix("--shots=")
		if arg.begins_with("--part="):
			part = arg.trim_prefix("--part=")
	DirAccess.make_dir_recursive_absolute(dir)
	await frames(1)
	Screens.change_scene("res://game/main.tscn")
	await frames(2)
	main = Screens.current
	main.save_path = "user://tour%s.json" % part # never the player's own save
	main.KEYS.file = "user://tour_buttons%s.json" % part # and not their buttons either
	main.KEYS.reset()
	main.save = main.SAVE.fresh()
	var thor: DeviceProfile = load("res://addons/dual_screen/profiles/devices/ayn_thor.tres")
	check(Screens.matches_top(Vector2(1920, 1080), thor) and Screens.matches_top(Vector2(1080, 1920), thor), "the wide panel is the top screen")
	check(not Screens.matches_top(Vector2(1240, 1080), thor), "the squarer panel is the bottom screen")
	if part in ["", "opening"]:
		await opening()
		check(finished == 1, "the opening ran to its end")
		finished = 0
	if part == "shrine":
		main.naming.text = "Wren"
		main.enter_hollow()
		await at_the_shrine()
		check(finished == 1, "the shrine ran to its end")
		finished = 0
	if part in ["", "world"]:
		main.naming.text = "Wren"
		main.enter_hollow()
		await world()
		check(finished == 1, "the world ran to its end")
		finished = 0
	if part in ["", "farm"]:
		main.naming.text = "Wren"
		main.enter_hollow()
		await farm()
		check(finished == 1, "the farm ran to its end")
		finished = 0
	if part in ["", "home"]:
		main.save = old_town()
		main.naming.text = "Wren"
		main.enter_hollow()
		await home()
		check(finished == 1, "home ran to its end")
		finished = 0
	if part in ["", "town"]:
		main.save = main.SAVE.fresh()
		main.naming.text = "Wren"
		main.enter_hollow()
		await town()
		check(finished == 1, "the town ran to its end")
		finished = 0
	if part in ["", "dungeon"]:
		main.save = main.SAVE.fresh()
		main.naming.text = "Wren"
		main.enter_hollow()
		await dungeon()
		check(finished == 1, "the dungeon ran to its end")
	if part == "new":
		main.save = old_town()
		main.naming.text = "Wren"
		main.enter_hollow()
		await new_things()
		check(finished == 1, "the new things ran to their end")
	if part == "latest":
		main.save = old_town()
		main.naming.text = "Wren"
		main.enter_hollow()
		await latest()
		check(finished == 1, "what came last ran to its end")
	if part in ["caves", "moves0", "moves1"]:
		main.save = main.SAVE.fresh()
		main.naming.text = "Wren"
		main.enter_hollow()
		if part == "caves":
			await caves()
		else:
			await attacks(int(part.right(1)))
		check(finished == 1, part + " ran to its end")
	if part in ["", "speed"]:
		main.enter_hollow()
		await speed()
	if part == "readme":
		main.save = old_town()
		main.naming.text = "Wren"
		main.enter_hollow()
		await readme()
	if part == "walk":
		await walk_off()
	if part == "falls":
		main.enter_hollow()
		await falls()
	print("TOUR PASSED" if failed == 0 else "TOUR: %d FAILED" % failed)
	get_tree().quit(1 if failed else 0)


## The waterfall by day, as a numbered picture for every thirtieth of a second.
func falls() -> void:
	const LENGTH := 360
	var view: Node2D = main.top._hollow
	main.friend.join(main.hollow.at)
	main.sky.hours = 24 + 11
	view.here_for = 9.0
	await stand(Vector2(1375, 214))
	await get_tree().create_timer(3.0).timeout
	say_over()
	var shown := [0]
	var clocks := func() -> void:
		for material_of: ShaderMaterial in [view._water, view._falls.material_of, view._grass] + view._sways:
			material_of.set_shader_parameter("clock", 100 + shown[0] / 30.0)
	RenderingServer.frame_pre_draw.connect(clocks)
	for i in LENGTH:
		shown[0] += 1
		await RenderingServer.frame_post_draw
		main.top_viewport.get_texture().get_image().save_jpg("%s/%04d.jpg" % [dir, shown[0]], 0.93)
	RenderingServer.frame_pre_draw.disconnect(clocks)
	check(shown[0] == LENGTH, "a film of the waterfall")


## A town from 0.14.0, with everything in its old place.
func old_town() -> Dictionary:
	return main.SAVE.migrate({"version": 4, "name": "Wren", "farm": {"roads": ["farm", "door", "lane", "mine"], "made": true, "house": true}})


## What came with 0.23.0: the dojo, the lab, chests, new attacks, the bag's last tab, and a town that goes on without you.
func latest() -> void:
	const KINDLE := preload("res://game/kindle.gd")
	var camp: RefCounted = main.camp
	var menu: RefCounted = main.menu_box
	main.friend.join(main.hollow.at)
	main.mode_time = 5.0
	main.top._hollow.here_for = 9.0
	main.mine.open = true
	main.sky.hours = 24 + 11
	main.save.friends = [133, 7, 4, 1]
	camp.book = true
	camp.bag = {"stick": 30, "log": 40, "stone": 200, "plank": 60, "torch": 2, "trap": 1, "bird_egg": 1, "rare_candy": 2, "memory_stone": 3, "mossy_dna": 2, "sandy_dna": 1, "rusty_chest": 1, "mossy_chest": 1}
	await stand(KINDLE.CENTRE + Vector2(20, 60))
	check("dojo" not in main.town.to_build(main.everyone()) and "lab" not in main.town.to_build(main.everyone()), "not without Riolu and an electric one")
	main._joins(447)
	main._joins(172)
	check(" ".join(main._then).contains("dojo") and " ".join(main._then).contains("lab"), "Riolu shows the dojo: %s" % [main._then])
	for id: String in ["dojo", "lab"]:
		await build(id)
		var place := Vector2.ZERO
		for i in 900:
			place = KINDLE.CENTRE + Vector2.from_angle(i * 0.7) * (150 + i * 0.6)
			if main.LAYOUT.why_not(id, place, main.farm) == "":
				break
		await put(place)
		check(id in main.town.built, "%s stands: %s" % [id, main.caption()])
	# The square.
	await stand(KINDLE.spot("dojo") + Vector2(0, 48))
	say_over()
	await shot("170-dojo")
	check(main.doings()[0].label.contains("ojo"), "you train at the dojo, got %s" % main.doings()[0].label)
	main.growth.of(7).level = 9
	await press(JOY_BUTTON_A)
	check(menu.open == "dojo", "it opens")
	menu.cursor = main.menu_entries().find(7)
	await press(JOY_BUTTON_A)
	check(main.dojo.hands == [7] and 7 not in main.party(), "Squirtle trains: " + menu.note)
	await shot("171-dojo-menu")
	main.market.coins = 30000
	await press(JOY_BUTTON_RIGHT_SHOULDER)
	await shot("172-dojo-upgrade")
	for i in 3:
		await press(JOY_BUTTON_A)
		if i < 2:
			await wait(0.3)
			await shot("173-dojo-level-%d" % (i + 2))
	check(main.dojo.level == 4 and main.market.coins == 0, "three upgrades for 30,000: " + menu.note)
	await press(JOY_BUTTON_LEFT_SHOULDER)
	for dex: int in [4, 1, 447]:
		menu.cursor = main.menu_entries().find(dex)
		await press(JOY_BUTTON_A)
	check(main.dojo.hands == [7, 4, 1, 447], "four at once: " + menu.note)
	await press(JOY_BUTTON_B)
	await wait(1.2)
	say_over()
	await shot("174-dojo-full")
	# The lab.
	camp.add("protein", 2)
	await stand(KINDLE.spot("lab") + Vector2(8, 34))
	say_over()
	await shot("175-lab")
	await press(JOY_BUTTON_A)
	check(menu.open == "lab", "the lab opens, got %s" % menu.open)
	menu.cursor = main.menu_entries().find(7)
	await shot("176-lab-who")
	await press(JOY_BUTTON_A)
	menu.cursor = 1
	await press(JOY_BUTTON_A)
	check(main.growth.of(7).pot == [0, 50, 0] and camp.count("protein") == 1, "a Protein: " + menu.note)
	await shot("177-lab-potential")
	menu.close()
	# The bag, and a chest.
	await press(JOY_BUTTON_START)
	menu.tab = 4
	await shot("178-bag-upgrades")
	menu.tab = 3
	menu.cursor = main.menu_entries().find("rusty_chest")
	await shot("179-bag-keys")
	var had: int = main.market.coins
	await press(JOY_BUTTON_A)
	check(camp.count("rusty_chest") == 0 and main.market.coins >= had + 150, "a chest is open: " + menu.note + main.caption())
	await shot("180-chest")
	menu.close()
	# Attacks that wait.
	main.growth.of(16).level = 1
	main._joins(16)
	main.MOVES.settle(16, main.growth.of(16))
	main.growth.gain(16, 20000)
	check(not main.MOVES.fresh(main.growth.of(16)).is_empty(), "Pidgey learned something")
	menu.show("keys")
	menu.who = 16
	menu.tab = 1
	await shot("181-new-attacks")
	var new: String = main.menu_entries()[0].trim_prefix("move:")
	await press(JOY_BUTTON_A)
	if menu.learns != "":
		await shot("182-which-goes")
		await press(JOY_BUTTON_A)
	check(new in main.MOVES.known(16, main.growth.of(16)), "and now it uses it: " + menu.note)
	menu.close()
	# The honey pot's second tab, and the town while you are in a dungeon.
	var exp_before: float = main.growth.of(7).points + main.growth.of(7).level * 100000
	var hours: float = main.sky.hours
	main.town.built.append("nursery")
	main.enter_dungeon(133)
	await wait(0.6)
	main.dungeon._next_in = 999.0
	for i in 200:
		main._town_goes_on(1.0)
	check(main.sky.hours > hours + 4 and main.growth.of(7).points + main.growth.of(7).level * 100000 > exp_before, "time goes on and the dojo with it")
	check(not main._news.is_empty() and main._said.find("training") < 0, "the news waits: %s" % [main._news])
	main.dungeon.go_home()
	for i in 60:
		await wait(0.1)
		if main.state == main.Mode.HOLLOW:
			break
	var told := ""
	for i in 120:
		await wait(0.1)
		if main.caption().begins_with("Meanwhile"):
			told = main.caption()
			break
	await wait(0.4)
	await shot("183-meanwhile")
	check(told.contains("training"), "and is told outside: " + told)
	# Sleeping.
	exp_before = main.growth.of(7).points
	var before_hp: float = main.dojo.time
	main.nursery.put_down("bird_egg")
	main.nursery.carer = 440
	var egg: float = main.nursery.hours(main.nursery.eggs[0])
	hours = main.sky.hours
	main._sleep_left = 120.0
	main.asleep = 0.0
	for i in 60:
		main._sleep(0.3)
	main.asleep = -1.0
	check(main.sky.hours > hours + 1 and main.growth.of(7).points == exp_before and is_equal_approx(main.dojo.time, before_hp), "sleeping skips time, and nobody trained")
	check(main.nursery.hours(main.nursery.eggs[0]) < egg - 1, "but the egg went on: %s of %s hours left" % [main.nursery.hours(main.nursery.eggs[0]), egg])
	await wait(0.5)
	main.keep()
	main.finish_saving()
	var saved: Dictionary = main.SAVE.read(main.save_path)
	check(saved.dojo.level == 4 and saved.dojo.hands.size() == 4, "it is saved")
	finished += 1


## What came with 0.22.0: fences, honey in bowls, traps, the habitats, the key items and the settings in the book.
func new_things() -> void:
	const KINDLE := preload("res://game/kindle.gd")
	var land: RefCounted = main.farm
	var camp: RefCounted = main.camp
	var menu: RefCounted = main.menu_box
	main.friend.join(main.hollow.at)
	main.mode_time = 5.0
	main.top._hollow.here_for = 9.0
	main.mine.open = true
	main.sky.hours = 24 + 11
	main.save.friends = [133, 7]
	camp.book = true
	camp.bag = {"stick": 400, "log": 30, "string": 10, "stone": 12, "honey": 12, "book": 1, "net": 1, "mossy_egg": 1, "mossy_chest": 2, "memory_stone": 1, "stew": 2, "ration": 1, "wheat": 7, "bowl": 1}
	# Three fences.
	for i in 3:
		await build("design_fence", 2)
		check(main.tool == "fence", "you draw a fence")
		if i == 0:
			await draw([Vector2(880, 660), Vector2(960, 650), Vector2(1030, 668)])
		elif i == 1:
			await draw([Vector2(1036, 676), Vector2(1100, 690), Vector2(1160, 680)])
		else:
			await draw([Vector2(880, 672), Vector2(884, 730), Vector2(880, 800)])
		check(land.plans.fence.size() == 1, "one stroke: " + main.draft.why)
		for t: Dictionary in land.in_way("fence"):
			land.fell(t)
		await shot("130-fence-%d" % i)
		await press(JOY_BUTTON_B)
		await build("build_fence", 2)
		check(land.fences.size() == i + 1, "fence %d stands: %s" % [i + 1, menu.note])
		await press(JOY_BUTTON_B)
	await stand(Vector2(960, 700))
	await push_stick(Vector2(0, -1))
	await wait(1.2)
	check(main.hollow.at.y > 655, "the fence stops you, at %s" % main.hollow.at)
	await push_stick(Vector2.ZERO)
	say_over()
	await shot("131-stopped")
	# A channel, twice as wide.
	land.ditches = [KINDLE.bend([Vector2(KINDLE.river_x(880) - 40, 880), Vector2(1120, 890), Vector2(1000, 880)])] as Array[PackedVector2Array]
	land.version += 1
	await stand(Vector2(1120, 920))
	say_over()
	await shot("132-channel")
	# A trap with X, beside a field where wheat grows.
	var bed := range(land.plots.size()).filter(func(i: int) -> bool: return not land.is_tree(i))[0] as int
	land.plant(bed, "wheat")
	camp.craft("trap")
	await stand(land.place(bed) + Vector2(-10, 20))
	check(main.second().get("id", "") == "trap", "X sets a trap")
	await shot("133-before")
	await press(JOY_BUTTON_X)
	check(land.plots[bed].trap and camp.count("trap") == 0, "it stands: " + main.caption())
	say_over()
	await shot("133-trap")
	# A berry plot for one berry, with X.
	var hole := range(land.plots.size()).filter(func(i: int) -> bool: return land.is_tree(i))[0] as int
	camp.add("lum_seed", 11)
	await stand(land.place(hole) + Vector2(4, 22))
	check(main.second().get("id", "") == "keep" and main.second().berry == "lum", "X keeps a plot for Lum Berries")
	await shot("133b-before")
	await press(JOY_BUTTON_X)
	check(land.plots[hole].berry == "lum" and land.plots[hole].what == "lum" and camp.count("lum_seed") == 1, "and plants one: " + main.caption())
	say_over()
	await shot("133b-kept")
	land.clear_plot(hole)
	check(main.doings()[0].id == "plant", "when it is gone you can plant it again")
	await press(JOY_BUTTON_A)
	check(land.plots[hole].what == "lum" and camp.count("lum_seed") == 1 and menu.open == "", "without a seed")
	# A Rare Candy in the nursery.
	main.town.built.append("nursery")
	camp.add("rare_candy", 1)
	main.growth.of(133).level = 7
	menu.show("nursery")
	menu.turn(3)
	check(menu.tab == 3 and main.menu_entries().size() > 0, "the tab Candy")
	menu.on_tabs = false
	menu.cursor = main.menu_entries().find(main.party()[0])
	await shot("133c-candy")
	var level_was: int = main.growth.of(main.party()[0]).level
	await press(JOY_BUTTON_A)
	check(main.growth.of(main.party()[0]).level == level_was + 1 and camp.count("rare_candy") == 0, "one level: " + menu.note)
	await press(JOY_BUTTON_A)
	check(main.growth.of(main.party()[0]).level == level_was + 1, "and then there are none left: " + menu.note)
	await shot("133d-no-candy")
	menu.close()
	main.town.built.erase("nursery")
	camp.add("rare_candy", 1)
	# Honey in a bowl close to the crops.
	var spot: Vector2 = land.place(bed) + Vector2(-70, 40)
	for i in 30:
		if main.LAYOUT.why_not("bowl0", spot, land) != "":
			spot = land.place(bed) + Vector2.from_angle(i) * (60 + i * 2)
	camp.place_bowl(spot)
	await stand(spot + Vector2(0, 22))
	for i in 5:
		await press(JOY_BUTTON_A)
		if menu.open != "":
			menu.close()
	while camp.sweet(0) < 5:
		camp.drip(0)
	say_over()
	await shot("134-honey")
	# The Pokédex.
	await press(JOY_BUTTON_LEFT_SHOULDER)
	await press(JOY_BUTTON_RIGHT_SHOULDER)
	check(menu.open == "dex" and menu.tab == 1, "R1 goes to the habitats")
	menu.cursor = 1
	await shot("135-habitats")
	for i in 7:
		await press(JOY_BUTTON_DPAD_DOWN)
	await shot("136-habitats")
	await press(JOY_BUTTON_LEFT_SHOULDER)
	check(menu.open == "dex" and menu.tab == 0, "L1 goes back")
	await shot("137-pokedex")
	await press(JOY_BUTTON_LEFT_SHOULDER)
	check(menu.open == "", "and closes it")
	# Key items, and from there the book.
	await press(JOY_BUTTON_START)
	for i in 3:
		await press(JOY_BUTTON_RIGHT_SHOULDER)
	await shot("138-key-items")
	menu.cursor = main.menu_entries().find("book")
	await press(JOY_BUTTON_A)
	check(menu.open == "book", "the book is a key item")
	menu.tab = 2
	menu.on_tabs = false
	menu.cursor = 5
	await shot("139-fences")
	menu.cursor = 10
	await shot("139b-locked")
	menu.tab = 4
	menu.cursor = 0
	await shot("140-settings")
	await press(JOY_BUTTON_A)
	check(main.binding == "act", "A waits for a button")
	await shot("141-waiting")
	await press(JOY_BUTTON_Y)
	check(main.binding == "" and main.KEYS.label("act") == "Y" and main.KEYS.label("y_button") == "A" and menu.open == "book", "A and Y changed places: " + menu.note)
	await shot("142-changed")
	await press(JOY_BUTTON_B)
	check(menu.open == "", "B still closes")
	await stand(KINDLE.BOOK + Vector2(0, 80))
	await shot("143-other-button")
	# With a finger on the top screen.
	main.menu_box.show("book")
	await frames(3)
	var tap := func(at: Vector2) -> void:
		for down: bool in [true, false]:
			var event := InputEventScreenTouch.new()
			event.position = at
			event.pressed = down
			main.top_viewport.push_input(event, true)
			await frames(2)
	await tap.call(main.BOOK.tab_box(4).get_center())
	check(menu.tab == 4, "a finger on a tab")
	await tap.call(main.BOOK.cell_box(8, 4).get_center())
	check(main.KEYS.label("act") == "A" and main.KEYS.label("y_button") == "Y", "and on the last line: all as it was")
	await tap.call(main.BOOK.CROSS.get_center())
	check(menu.open == "", "the cross closes it")
	finished += 1


## A finished town by day, for the pictures in the README: the campfire, the farm and choosing a design.
func readme() -> void:
	const KINDLE := preload("res://game/kindle.gd")
	var land: RefCounted = main.farm
	main.friend.join(main.hollow.at)
	main.mode_time = 5.0
	main.top._hollow.here_for = 9.0
	main.save.friends = [133, 7, 4, 1, 16, 163, 396, 190]
	main.sky.hours = 24 + 11
	main.camp.book = true
	main.camp.bag = {"plank": 99, "stick": 99}
	main.birds.build(main.camp)
	main.LAYOUT.put("birdhouse", KINDLE.SPOTS.birdhouse, land)
	for id: String in ["board", "pot", "bowl0"]:
		main.LAYOUT.put(id, KINDLE.SPOTS[id], land)
	main.town.built = ["board", "pot"] as Array[String]
	main.camp.bowls = [{"food": "oran", "meal": 4, "honey": 0}] as Array[Dictionary]
	land.surface.merge({"lane": "wood", "farm": "stone", "door": "stone"})
	land.set_look("house", 1)
	land.set_look("bag", 1)
	for i in land.plots.size():
		land.plant(i, ["oran", "cheri", "lum"][i % 3] if land.is_tree(i) else "wheat")
		land.plots[i].stage = 3 if land.is_tree(i) else 2
	for at: Vector2 in main.SAVE.OLD_FLOWERS:
		land.flowers.append(at)
	land.tell_land()
	await get_tree().create_timer(2.0).timeout
	let_pass(4)
	await stand(KINDLE.CENTRE + Vector2(40, 40))
	await get_tree().create_timer(1.5).timeout
	say_over()
	await shot("r-campfire")
	await stand(KINDLE.spot("house") + Vector2(-10, 50))
	await get_tree().create_timer(1.5).timeout
	say_over()
	await shot("r-farm")
	main.start_design("house")
	main.next_design()
	await get_tree().create_timer(1.5).timeout
	say_over()
	await shot("r-design")


func opening() -> void:
	await shot("0-title")
	check(main.top._version.text == "v0.23" and main.top._version.visible, "the version is on the title: " + main.top._version.text)
	check(main.menu_items()[-1].label == "GitHub" and main.GITHUB == "https://github.com/CrazyBio/Pkmn_Amnesia", "and a button to GitHub")
	await press(JOY_BUTTON_A)
	check(main.state == main.Mode.PLAY, "A on the title starts the cutscene")
	for m: Array in [["1-wake", 0, 5.6], ["2a-lie", 1, 1.0], ["2b-sits-up", 1, 3.0], ["2-rise", 1, 6.4], ["2c-calls", 1, 9.0], ["3a-stoop", 2, 5.5], ["3-wood", 2, 6.9], ["3b-wood", 2, 1.0], ["3c-wood", 2, 1.2], ["3d-wood", 2, 1.4], ["4a-raise", 3, 3.0], ["4-spark", 3, 3.85], ["4b-lit", 3, 9.4], ["5-warm", 4, 8.6]]:
		at_moment(m[1], m[2])
		await shot(m[0])
	at_moment(1, 0.0)
	await touch(Vector2(200, 200))
	check(main.story.t > 1.1 and main.story.index == 1, "a tap moves to the next line")
	await press(JOY_BUTTON_START)
	check(main.story.index == 5, "Start skips to the name")
	at_moment(5, 5.7)
	await frames(3)
	check(main.state == main.Mode.NAME, "the keyboard opens")
	await touch(main.naming.keys[22].box.get_center()) # W
	await type(KEY_R, "r")
	await type(KEY_D, "d")
	await press(JOY_BUTTON_DPAD_RIGHT)
	await shot("6-name")
	check(main.naming.text == "Wrd", "touch and typing both work, got '%s'" % main.naming.text)
	await press(JOY_BUTTON_B)
	check(main.naming.text == "Wr", "B deletes")
	await type(KEY_E, "e")
	await type(KEY_N, "n")
	await touch(main.naming.keys[30].box.get_center())
	check(main.state == main.Mode.NAMED and main.naming.text == "Wren", "That's me accepts the name")
	await shot("6b-named")
	main.mode_time = 3.6
	await frames(3)
	check(main.state == main.Mode.HOLLOW, "the name leads to Kindle Hollow")
	var before: Vector2 = main.hollow.at
	var stick := InputEventJoypadMotion.new()
	stick.axis = JOY_AXIS_LEFT_X
	stick.axis_value = -1.0
	Input.parse_input_event(stick)
	await frames(20)
	stick = stick.duplicate()
	stick.axis_value = 0.0
	Input.parse_input_event(stick)
	await frames(3)
	check(main.hollow.at.x < before.x - 5, "the stick walks")
	# "Wake up" on the title is a new game, also with the same name.
	main.camp.bag.stone = 77
	main.keep()
	main._go(main.Mode.TITLE)
	main.menu = 1
	await frames(5)
	check(main.menu_items()[1].label == "Wake up", "Wake up is the second button, got %s" % main.menu_items()[1].label)
	await press(JOY_BUTTON_A)
	await shot("6c-wake-again")
	check(main.state == main.Mode.PLAY and main.save.bag.get("stone", 0) == 77, "the old save is still there during the cutscene")
	main.resume()
	await frames(3)
	check(main.camp.count("stone") == 77, "and you can go back to it")
	main._go(main.Mode.TITLE)
	main.menu = 1
	await press(JOY_BUTTON_A)
	await press(JOY_BUTTON_START)
	at_moment(5, 5.7)
	await frames(3)
	main.naming.text = "Wren"
	await touch(main.naming.keys[30].box.get_center())
	main.mode_time = 3.6
	await frames(3)
	check(main.state == main.Mode.HOLLOW and main.camp.count("stone") == 0 and main.save.friends.is_empty(), "a new save, nothing from the old one")
	main.keep()
	main.settle()
	check(main.SAVE.read(main.save_path).bag.get("stone", 0) == 0, "on disk too")
	check(main.SAVE.read(main.save_path.trim_suffix(".json") + "_before.json").bag.get("stone", 0) == 77, "and the old one is put aside")
	# No direction may reach Godot's search for a button to focus: it goes through every node, 300 ms on the Thor.
	var key := InputEventKey.new()
	key.keycode = KEY_RIGHT
	var cross := InputEventJoypadButton.new()
	cross.button_index = JOY_BUTTON_DPAD_RIGHT
	var push := InputEventJoypadMotion.new()
	push.axis_value = 1.0
	for event: InputEvent in [key, cross, push]:
		if not event is InputEventJoypadMotion:
			event.pressed = true
		get_viewport().push_input(event)
		check(get_viewport().is_input_handled(), "a direction ends at the game: " + event.as_text())
	main._to_check()
	main.bottom.touches[0] = Vector2(300, 250)
	await shot("10-screen-test")
	main.bottom.touches.clear()
	finished += 1


func push_stick(way: Vector2) -> void:
	for axis: Array in [[JOY_AXIS_LEFT_X, way.x], [JOY_AXIS_LEFT_Y, way.y]]:
		var stick := InputEventJoypadMotion.new()
		stick.axis = axis[0]
		stick.axis_value = axis[1]
		Input.parse_input_event(stick)
	await frames(2)


func wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func dungeon() -> void:
	const KINDLE := preload("res://game/kindle.gd")
	const DUNGEON := preload("res://game/dungeon.gd")
	main.mine.open = true
	main.save.friends = [7, 4, 1]
	main.growth.of(7).level = 12
	main.growth.of(1).hp = 0.1
	main.board.hearts[4] = 3
	main.mode_time = 5.0
	main.top._hollow.here_for = 9.0
	main.camp.bag = {"stone": 20, "oran": 6, "ration": 1}
	await stand(Vector2(KINDLE.MINE_X, KINDLE.cliff(KINDLE.MINE_X) + 30))
	check(main.doings()[0].label == "Enter the dungeon", "at the cave you can go in, got %s" % main.doings()[0].label)
	await press(JOY_BUTTON_A)
	check(main.menu_box.open == "caves" and main.menu_entries().size() == 5, "first you choose the dungeon")
	await shot("89-which")
	main.menu_box.cursor = 1
	await press(JOY_BUTTON_A)
	check(main.menu_box.open == "caves" and main.menu_box.note.contains("Mossy Cave"), "the second one is closed: " + main.menu_box.note)
	main.menu_box.cursor = 0
	await press(JOY_BUTTON_A)
	check(main.menu_box.open == "team", "then who goes in")
	await shot("90-go-in")
	main.menu_box.cursor = 2
	await press(JOY_BUTTON_A)
	check(main.state == main.Mode.HOLLOW and main.menu_box.note.contains("too tired"), "one that is worn out stays: " + main.menu_box.note)
	main.menu_box.cursor = 0
	await press(JOY_BUTTON_A)
	check(main.state == main.Mode.DUNGEON and main.dungeon.you.dex == 7, "one goes in, and you stay outside")
	var d: RefCounted = main.dungeon
	d.dice.seed = 5
	await wait(1.0)
	await shot("91-wave-1")
	var from: Vector2 = d.you.at
	await push_stick(Vector2(1, 0))
	await wait(0.6)
	check(d.you.at.x > from.x + 30 and absf(d.you.at.y - from.y) < 2, "the stick walks: %s" % (d.you.at - from))
	await push_stick(Vector2.ZERO)
	for i in 6:
		await wait(0.9)
		d.you.hp = maxf(d.you.hp, d.you.most * 0.6)
		await shot("92-fight-%d" % i)
	check(d.beaten == 0 and d.bolts.is_empty() and d.foes.size() > 3, "it does nothing by itself (owner, 0.22.0): %d beaten" % d.beaten)
	d.keys[0] = "tackle"
	for i in 5:
		d._add_foe([10, 13, 43, 69, 165][i], 2).at = d.you.at + Vector2.from_angle(i * 1.25) * 70
	var before: int = d.beaten
	await press(JOY_BUTTON_A)
	await shot("93-burst")
	check(d.rests[0] > 0 and d.beaten > before, "A is the first attack")
	await wait(0.6)
	d.keys[2] = "tackle"
	await press(JOY_BUTTON_X)
	check(d.keys[2] == "" or d.rests[2] > 0.5, "X is the third")
	d.you.hp = d.you.most * 0.4
	await press(JOY_BUTTON_LEFT_SHOULDER)
	check(main.camp.count("oran") == 6 and d.you.hp < d.you.most * 0.6, "no berries in here")
	await press(JOY_BUTTON_RIGHT_SHOULDER)
	check(d.stock("ration", main.camp) == 0 and d.you.hp > d.you.most * 0.9, "R1 opens the Trail Bundle")
	await touch(Vector2(100, 60))
	check(d.goal != null and d.goal.y < 200, "the map sends you somewhere")
	d.goal = null
	for wave in [2, 3, 4]:
		d.foes.clear()
		d.you.hp = d.you.most
		d._came = d.to_beat(d.wave)
		d.beaten = d._came - 1
		for i in 4:
			d._lay(d.you.at + Vector2(90 + i * 8, i * 20), ["coin", "coin", "mossy_egg", "coin"][i], [7, 9, 1, 1][i])
		d._beat(d._add_foe(13, 2))
		check(d.pause > 0 and not d.resting, "a moment of quiet after a wave")
		await wait(0.9)
		if wave == 2:
			await shot("94-quiet")
			check(d.coins >= 16 and d.found.get("mossy_egg", 0) > 0, "what lies there comes to you")
			var away := InputEventScreenTouch.new()
			away.position = Vector2(420, 200)
			away.pressed = true
			main.top_viewport.push_input(away, true)
			await frames(2)
			check(d.goal != null and d.goal.distance_to(d.you.at) < 200, "a finger on the floor shows the way")
			d.goal = null
		d.pause = minf(d.pause, 0.05)
		await wait(0.5)
		check(d.wave == wave and d.beaten < 5, "then wave %d begins" % wave)
		if wave == 2:
			await shot("94b-wave-2")
		for i in 9:
			d._add_foe(DUNGEON.CAVES.kinds(d.cave, wave)[i], 9).at = d.you.at + Vector2.from_angle(i * 0.7) * (130 + i % 3 * 30)
		await wait(0.5)
		d.you.hp = d.you.most
		await shot("95-wave-%d" % wave)
		if wave == 3:
			d.you.at = Vector2(80, 90)
			await wait(0.4)
			await shot("95b-corner")
			d.you.at = Vector2(1330, 1350)
			await wait(0.4)
			await shot("95c-corner")
			d.you.at = Vector2(500, 500)
			check(d.over == "", "still on its feet")
	# The boss.
	d.foes.clear()
	d.you.hp = d.you.most
	d.foes.clear()
	d.bolts.clear()
	d.you.at = Vector2(700, 700)
	d.pause = 0.0
	d.next_wave()
	d.you.hp = d.you.most
	await wait(1.5)
	check(d.wave == 5 and d.boss_here() and d.boss.dex == 15, "wave 5 begins with Beedrill")
	d.you.hp = d.you.most
	d.boss.at = d.you.at + Vector2(130, -50)
	d.boss.aim = 1.3
	d.boss.way = Vector2.LEFT
	await frames(8)
	await shot("96-boss")
	check(is_equal_approx(main.top._dungeon._figures[d.boss.id].sprite.scale.x, main.top._dungeon.PIXEL * 2), "twice as big as the others")
	d._eggs = 9
	await beat_boss_wave(d, "97")
	check(d.found.get("mossy_chest", 0) == 1 and d.found.get("mossy_egg", 0) >= 2 and d.found.get("memory_stone", 0) == 1, "a chest, an egg and a Memory Stone: %s" % d.found)
	await press(JOY_BUTTON_A)
	check(d.wave == 6 and not d.resting, "A goes on to wave 6")
	for last in [[10, 71], [15, 3]]:
		d.foes.clear()
		d.wave = last[0] - 1
		d.next_wave()
		for i in 3:
			d.you.hp = d.you.most
			await wait(0.5)
		check(d.boss_here() and d.boss.dex == last[1], "wave %d begins with its boss" % last[0])
		d.boss.at = d.you.at + Vector2(120, -40)
		d.you.hp = d.you.most
		await frames(6)
		await shot("96b-boss-%d" % last[0])
		await beat_boss_wave(d, "97c-%d" % last[0])
		if last[0] == 10:
			d.go_on()
	check(d.all_done() and d.found.memory_stone == 6, "six Memory Stones in a whole run: %s" % d.found)
	d.you.hp = d.you.most * 0.3
	await frames(4)
	await press(JOY_BUTTON_A)
	await wait(0.9)
	check(main.state == main.Mode.HOLLOW and main.town.wins == 3 and main.market.coins >= 16 and main.camp.count("mossy_egg") >= 1 and main.camp.count("memory_stone") == 6, "A takes you home with everything")
	main._said_for = 0.0
	await frames(3)
	var told: String = main.caption() + " ".join(main._then)
	check(told.contains("Evolution Shrine") and told.contains("Quicksand"), "and it tells of the shrine: " + told)
	check(main.growth.of(7).level >= 12 and main.growth.of(7).hp < 0.5, "and it is as tired as it was: %s" % main.growth.of(7))
	main.mode_time = 5.0
	main.top._hollow.here_for = 9.0
	await frames(30)
	await shot("98-home")
	# Going home asks twice. Falling costs nothing but health.
	main.enter_dungeon(4)
	await wait(0.3)
	await press(JOY_BUTTON_BACK)
	check(main.state == main.Mode.DUNGEON and main.leaving(), "Select asks first")
	await press(JOY_BUTTON_BACK)
	await frames(4)
	check(main.state == main.Mode.HOLLOW, "and then goes")
	main.enter_dungeon(4)
	await wait(0.2)
	main.dungeon.found = {"lum": 9}
	main.dungeon.coins = 30
	var coins: int = main.market.coins
	var lum: int = main.camp.count("lum")
	main.dungeon.bosses = 1
	main.dungeon.you.hp = 0.1
	main.dungeon.you.at = Vector2(500, 500)
	var foe: Dictionary = main.dungeon._add_foe(13, 40)
	foe.at = main.dungeon.you.at + Vector2(20, 0)
	foe.next = 0.0
	await wait(1.2)
	await shot("99-falls")
	await wait(3.5)
	check(main.state == main.Mode.HOLLOW and main.camp.count("lum") == lum + 9 and main.market.coins == coins + 30 and main.growth.of(4).hp < 0.05 and main.town.wins == 4, "when it falls you keep what it found, and who it beat")
	await market_and_nursery()
	finished += 1


## Every attack there is, from a button: each is to be seen. `half` is 0 or 1, as all of them take a while.
func attacks(half: int) -> void:
	const DUNGEON := preload("res://game/dungeon.gd")
	var facts: Dictionary = DUNGEON.FACTS.MOVES
	main.growth.of(7).level = 60
	main.enter_dungeon(7)
	await wait(1.0)
	var d: RefCounted = main.dungeon
	var number := 0
	for move: String in facts.keys().slice(half * 117, half * 117 + 117):
		d._next_in = 99.0 # nobody comes now
		d.you.hp = d.you.most
		d.foes.clear()
		for i in 3:
			d._add_foe(13, 9).at = d.you.at + Vector2.from_angle(i * 2.1) * 62
		d.keys[0] = move
		d.rests[0] = 0.0
		d.strike(0)
		await frames(5 if facts[move][4] else 11)
		check(main.top._dungeon._marks.any(func(mark: Dictionary) -> bool: return mark.get("move", "") == move) or d.bolts.any(func(bolt: Dictionary) -> bool: return bolt.move == move), "%s is to be seen" % move)
		number += 1
		if number % 16 == 1:
			await shot("95d-move-%s" % move)
	check(number > 110, "%d attacks" % number)
	finished += 1


## The five dungeons, and how one opens the next. Then Combee's shop.
func caves() -> void:
	const KINDLE := preload("res://game/kindle.gd")
	const CAVES := preload("res://game/caves.gd")
	main.mine.open = true
	main.save.friends = [7, 4, 1, 415]
	main.growth.of(7).level = 70
	main.mode_time = 5.0
	main.top._hollow.here_for = 9.0
	for cave: Dictionary in CAVES.ALL:
		check(CAVES.is_open(cave.key, main.town.cleared), "%s is open now" % cave.name)
		await stand(Vector2(KINDLE.MINE_X, KINDLE.cliff(KINDLE.MINE_X) + 30))
		await press(JOY_BUTTON_A)
		main.menu_box.cursor = CAVES.keys().find(cave.key)
		await frames(3)
		await shot("150-entrance-" + cave.key)
		await press(JOY_BUTTON_A)
		await wait(0.2)
		await press(JOY_BUTTON_A)
		var d: RefCounted = main.dungeon
		check(main.state == main.Mode.DUNGEON and d.cave.key == cave.key, "into the " + cave.name)
		await wait(2.9)
		d.foes.clear()
		for i in 8:
			d._add_foe(CAVES.kinds(cave, 9)[i % CAVES.kinds(cave, 9).size()], cave.levels[0]).at = d.you.at + Vector2.from_angle(i * 0.8) * (110 + i % 3 * 30)
		await wait(0.25)
		await shot("151-" + cave.key)
		d.foes.clear()
		d.wave = cave.waves - 1
		d.next_wave()
		for i in 3:
			d.you.hp = d.you.most
			await wait(0.5)
		check(d.boss_here(), "the last boss of the " + cave.name)
		d.boss.at = d.you.at + Vector2(110, -40)
		d.you.hp = d.you.most
		await frames(5)
		await shot("152-boss-" + cave.key)
		await beat_boss_wave(d, "153-" + cave.key)
		check(d.all_done() and d.found.get(cave.key + "_chest", 0) == 1 and d.found.get(cave.key + "_egg", 0) == 1, "its chest and its egg: %s" % d.found)
		d.you.hp = d.you.most
		await press(JOY_BUTTON_A)
		await wait(0.9)
		check(main.state == main.Mode.HOLLOW and cave.key in main.town.cleared and main.camp.count(cave.key + "_egg") == 1, "home with it")
		main.mode_time = 5.0
		main.top._hollow.here_for = 9.0
		say_over()
	# The Honey Pot.
	main.sky.hours = 24 + 12
	main.camp.bag = {"plank": 12, "log": 4, "oran": 9}
	await stand(KINDLE.CENTRE + Vector2(20, 60))
	await build("honey")
	var place := Vector2.ZERO
	for i in 400:
		place = KINDLE.CENTRE + Vector2.from_angle(i * 0.7) * (150 + i)
		if main.LAYOUT.why_not("honey", place, main.farm) == "":
			break
	await put(place)
	check("honey" in main.town.built, "The Honey Pot stands: " + main.caption())
	say_over()
	let_pass(1000)
	check(main.honey.honey == 5, "Combee filled it: %d" % main.honey.honey)
	await stand(KINDLE.spot("honey") + Vector2(10, 34))
	await wait(1.0)
	await shot("155-honey-pot")
	main.honey.honey = 12
	await press(JOY_BUTTON_A)
	check(main.camp.count("honey") == 12 and main.honey.honey == 0, "A takes the honey")
	await press(JOY_BUTTON_A)
	check(main.menu_box.open == "honey", "and then opens the shop")
	await wait(0.3)
	await shot("156-honey-menu")
	var loved: int = main.board.hearts.get(main.menu_entries()[0], 0)
	await press(JOY_BUTTON_A)
	check(main.board.hearts.get(main.menu_entries()[0], 0) == loved + 1 and main.camp.count("honey") == 12 - 5 * (loved + 1), "a treat gives a heart: " + main.menu_box.note)
	main.menu_box.close()
	main.keep()
	main.finish_saving()
	var save: Dictionary = main.SAVE.read(main.save_path)
	check(save.town.cleared.size() == 5 and save.honey.has("honey"), "it is saved")
	finished += 1


## The same place at different hours: the shadows turn.
func sun_pictures() -> void:
	const KINDLE := preload("res://game/kindle.gd")
	var hours: float = main.sky.hours
	await stand(KINDLE.CENTRE + Vector2(40, 74))
	for h: float in [7.5, 9.5, 13.0, 17.0, 18.5, 20.5, 23.0]:
		main.sky.hours = 48 + h
		say_over()
		await wait(0.5)
		say_over()
		await shot("120-sun-%s" % h)
		check(main.top._hollow._shadows.visible == (h > 6 and h < 20), "the sun makes shadows at %s: %s" % [h, main.top._hollow._shadows.visible])
	main.sky.hours = hours


func market_and_nursery() -> void:
	const KINDLE := preload("res://game/kindle.gd")
	check("market" not in main.town.to_build(main.everyone()) and "nursery" not in main.town.to_build(main.everyone()), "no market without Meowth")
	main._joins(52)
	main._joins(440)
	main.camp.bag = {"plank": 40, "stick": 20, "wheat": 9, "mossy_egg": 1, "river_egg": 2, "mossy_chest": 1, "log": 3}
	main.sky.hours = 24 + 9.5
	main.camp.book = true
	await stand(KINDLE.CENTRE + Vector2(20, 60))
	await build("market")
	check(main.tool == "place", "you choose where the market goes")
	await put(Vector2(560, 715))
	await build("nursery")
	await put(Vector2(740, 735))
	check("market" in main.town.built and "nursery" in main.town.built, "both stand")
	check(main.board.hearts == {4: 4, 7: 1, 1: 1, 52: 1, 440: 1}, "and everyone has a heart more: %s" % main.board.hearts)
	main.growth.of(1).hp = 0.2
	await stand(KINDLE.spot("market") + Vector2(6, 30))
	await wait(1.2)
	say_over()
	await shot("100-market")
	await sun_pictures()
	await stand(KINDLE.spot("market") + Vector2(6, 30))
	check(main.doings()[0].label == "Meowth's Market", "Meowth is at work, got %s" % main.doings()[0].label)
	main.market.coins = 340
	await press(JOY_BUTTON_A)
	await shot("101-who")
	var who: int = main.menu_entries()[0]
	await press(JOY_BUTTON_A)
	check(main.menu_box.who == who, "first who it is for")
	await shot("101-buy")
	await press(JOY_BUTTON_A)
	check(main.menu_box.open == "keys", "the buttons are there too")
	var on_a: String = main.MOVES.keyed(who, main.growth.of(who))[0]
	await press(JOY_BUTTON_A)
	await press(JOY_BUTTON_DPAD_RIGHT)
	await shot("101-keys")
	await press(JOY_BUTTON_A)
	check(main.MOVES.keyed(who, main.growth.of(who))[1] == on_a, "A goes to B: " + main.menu_box.note)
	await touch(main.menu_box.box(0).get_center())
	await touch(main.menu_box.USE.get_center())
	await touch(main.menu_box.box(1).get_center())
	await touch(main.menu_box.USE.get_center())
	check(main.MOVES.keyed(who, main.growth.of(who))[0] == on_a, "and a finger puts it back")
	await press(JOY_BUTTON_B)
	main.menu_box.cursor = 1
	await press(JOY_BUTTON_A)
	check(main.market.has(who, "up_hp") == 1 and main.market.has(133, "up_hp") == 0 and main.market.coins == 130, "A buys one")
	main.menu_box.cursor = 6
	await shot("102-bought")
	await press(JOY_BUTTON_B)
	check(main.menu_box.open == "market" and main.menu_box.who == 0, "B goes back to who")
	await press(JOY_BUTTON_B)
	check(main.menu_box.open == "", "and then closes")
	await stand(KINDLE.spot("nursery") + Vector2(0, 40))
	await frames(6)
	check(main.doings()[0].label == "Nursery", "got %s" % main.doings()[0].label)
	await press(JOY_BUTTON_A)
	await shot("103-eggs")
	await press(JOY_BUTTON_A)
	check(main.nursery.eggs.size() == 1 and main.camp.count("mossy_egg") == 0, "the egg lies on the desk")
	main.menu_box.cursor = 1
	await press(JOY_BUTTON_A)
	main.menu_box.turn(2)
	await press(JOY_BUTTON_A) # Happiny
	main.menu_box.cursor = 1
	await press(JOY_BUTTON_A) # Charmander
	check(main.nursery.helpers() == [440, 4], "Happiny and a fire Pokémon at work: %s" % [main.nursery.helpers()])
	await shot("104-helpers")
	main.menu_box.turn(1)
	await shot("105-eggs")
	main.menu_box.turn(1)
	await shot("106-beds")
	main.menu_box.close()
	await wait(0.8)
	say_over()
	await shot("107-nursery")
	check(1 in main.nursery.resting, "the tired one lies in the straw")
	var before: int = main.party().size()
	main.nursery.eggs[0].left = 0.5
	await wait(0.6)
	await shot("108-hatched")
	check(main.party().size() == before + 1 and main.party()[-1] in main.NURSERY.EGGS.mossy_egg.brings, "someone hatches: %s" % main.party()[-1])
	main.keep()
	main.settle()
	var saved: Dictionary = main.SAVE.read(main.save_path)
	check(saved.nursery.carer == 440 and saved.market.coins == 130 and saved.growth.has("7"), "it is all in the save")
	for what: Array in [["109-party", main.open_party], ["110-bag", main.open_bag], ["111-dex", main.open_dex]]:
		what[1].call()
		if what[0] == "110-bag":
			main.menu_box.turn(2)
		await shot(what[0])
		main.menu_box.close()
	# Filters and sorting, and who never goes in.
	var all: Array = main.party()
	main.save.friends = [4, 133, 7, 52, 1, 495, 498, 16, 147, 280, 440, 327]
	main.growth.of(147).level = 23
	main.open_party()
	await touch(main.menu_box.chip_box(2).get_center())
	check(main.menu_entries()[0] == 147, "the highest level first: %s" % [main.menu_entries()])
	await shot("112-by-level")
	await touch(main.menu_box.chip_box(1).get_center())
	check(main.menu_entries().size() > 1 and main.menu_entries().size() < 12, "only the normal ones: %s" % [main.menu_entries()])
	await shot("113-by-type")
	await press(JOY_BUTTON_B)
	main.menu_box.sort = ""
	main.menu_box.show("team")
	check([133, 52, 327, 440].all(func(dex: int) -> bool: return dex in main.menu_entries()) and main.menu_entries().size() == 12, "everyone can go in: %s" % [main.menu_entries()])
	await shot("114-team")
	main.menu_box.close()
	main.save.friends = all
	await bugs_and_spinda()


## Bug's Loom, a net in the river, and Spinda's shop.
func bugs_and_spinda() -> void:
	const KINDLE := preload("res://game/kindle.gd")
	main.save.friends = main.save.friends.filter(func(dex: int) -> bool: return not main.LOOM.is_bug(dex)) # one may have hatched
	check("loom" not in main._to_build() and "spinda" not in main._to_build(), "no loom without a bug, no Spinda's without Spinda")
	main._joins(10)
	main._said_for = 0.0
	await frames(4)
	check(main.caption().contains("Bug's Loom"), "the first bug: " + main.caption())
	main._joins(13)
	main._joins(327)
	main.camp.bag = {"plank": 26, "stick": 12, "stone": 10}
	await stand(KINDLE.CENTRE + Vector2(20, 60))
	await build("loom")
	await put(Vector2(1030, 690))
	await build("spinda")
	await put(Vector2(1160, 700))
	check("loom" in main.town.built and "spinda" in main.town.built and main.camp.count("plank") == 0, "both stand")
	await stand(KINDLE.spot("loom") + Vector2(0, 40))
	check(main.doings()[0].label.contains("Loom"), "got %s" % main.doings()[0].label)
	await press(JOY_BUTTON_A)
	check(main.menu_box.open == "loom", "A opens the loom")
	await press(JOY_BUTTON_A)
	await press(JOY_BUTTON_DPAD_RIGHT)
	await press(JOY_BUTTON_A)
	check(main.loom.numbers() == [10, 13] and 10 not in main.party(), "both bugs spin, got %s" % [main.loom.numbers()])
	await shot("130-loom-menu")
	await press(JOY_BUTTON_B)
	main.loom.string = 0
	main.loom.step(299.5)
	await wait(1.0)
	check(main.loom.string >= 2 and main.loom.string <= 10, "string after five minutes: %d" % main.loom.string)
	say_over()
	await shot("131-loom")
	main.loom.string = 6
	await press(JOY_BUTTON_A)
	check(main.camp.count("string") == 6, "A takes the string: " + main.caption())
	# A net
	check(main.camp.craft("net")[0] and main.camp.count("string") == 1, "5 string make a net")
	await stand(KINDLE.inside(Vector2(KINDLE.river_x(720) - 60, 720)))
	main.open_bag()
	main.menu_box.tab = main.menu_box.tabs().find("Key items")
	main.menu_box.cursor = main.menu_entries().find("net")
	await press(JOY_BUTTON_A)
	check(main.tool == "place", "you choose where the net goes")
	await put(Vector2(KINDLE.river_x(720) - 30, 720))
	check(main.farm.nets.all.size() == 1 and main.camp.count("net") == 0, "the net is in the river")
	main.farm.nets.step(59.9)
	await wait(1.0)
	check(main.farm.nets.heap(0) > 0 and main.doings()[0].label.to_lower().contains("net"), "something is in it, got %s" % main.doings()[0].label)
	say_over()
	await shot("132-net")
	await press(JOY_BUTTON_A)
	check(main.farm.nets.heap(0) == 0, "A empties it: " + main.caption())
	# Spinda's
	main.growth.of(7).level = 30
	main.growth.of(7).hp = 1.0
	main.market.coins = 0
	await stand(KINDLE.spot("spinda") + Vector2(6, 30))
	say_over()
	await shot("133-spinda")
	check(main.doings()[0].label.contains("Spinda"), "got %s" % main.doings()[0].label)
	await press(JOY_BUTTON_A)
	main.menu_box.cursor = main.menu_entries().find(7)
	await shot("134-who")
	await press(JOY_BUTTON_A)
	var learns: String = main.menu_entries()[0].trim_prefix("move:")
	main.market.coins = main.MOVES.price(7, main.growth.of(7), learns)
	await shot("135-learns")
	await press(JOY_BUTTON_A)
	check(main.menu_box.learns == learns, "then what it forgets: " + main.menu_box.note)
	await shot("136-forgets")
	await press(JOY_BUTTON_A)
	check(learns in main.MOVES.known(7, main.growth.of(7)) and main.market.coins == 0, "Squirtle learned it: " + main.menu_box.note)
	await shot("137-learned")
	main.menu_box.close()
	main.keep()
	main.finish_saving()
	var saved: Dictionary = main.SAVE.read(main.save_path)
	check("loom" in saved.town.built and saved.has("loom") and saved.growth["7"].has("moves"), "and it is saved")


## The last of a boss and its wave, until you can choose.
func beat_boss_wave(d: RefCounted, name: String) -> void:
	d.foes = [d.boss] as Array[Dictionary]
	d._came = 999
	d.beaten = 999
	d.boss.hp = 0.0
	d.you.hp = d.you.most
	d._beat(d.boss)
	check(d.resting, "the wave is over with its boss")
	await frames(14)
	await shot(name + "-beaten")
	await wait(1.9)
	await shot(name + "-choose")
	check(d.can_choose(), "now you choose")


## The Evolution Shrine: you build it, and Squirtle evolves.
func at_the_shrine() -> void:
	const KINDLE := preload("res://game/kindle.gd")
	main.mine.open = true
	main.save.friends = [7, 133, 4, 327, 16, 147]
	main.growth.of(7).level = 30
	main.growth.of(4).level = 12
	main.mode_time = 5.0
	main.top._hollow.here_for = 9.0
	main.camp.bag = {"stone": 40, "flower": 2}
	check("shrine" not in main._to_build(), "no shrine before you beat a boss")
	main.town.wins = 1
	await stand(KINDLE.CENTRE + Vector2(20, 60))
	await build("shrine")
	var place := Vector2.ZERO
	for i in 400: # the first free place, going round the fire
		place = KINDLE.CENTRE + Vector2.from_angle(i * 0.7) * (150 + i)
		if main.LAYOUT.why_not("shrine", place, main.farm) == "":
			break
	await put(place)
	check("shrine" in main.town.built and main.camp.count("stone") == 0, "the shrine stands")
	await stand(KINDLE.spot("shrine") + Vector2(8, 34))
	main.sky.hours = 9.0
	say_over()
	await wait(0.4)
	await shot("140-shrine")
	check(main.doings()[0].label == "Evolution Shrine", "got %s" % main.doings()[0].label)
	await press(JOY_BUTTON_A)
	check(main.menu_box.open == "shrine" and 327 not in main.menu_entries(), "everyone who can evolve is there")
	main.menu_box.cursor = main.menu_entries().find(133)
	main.board.hearts[133] = 1
	await shot("141-who")
	await press(JOY_BUTTON_A)
	check(main.menu_entries().size() == 7, "Eevee has seven ways")
	await wait(0.2)
	await shot("142-eevee")
	await press(JOY_BUTTON_A)
	check(main.state == main.Mode.HOLLOW and main.menu_box.note.contains("hearts"), "not yet: " + main.menu_box.note)
	await press(JOY_BUTTON_B)
	main.menu_box.cursor = main.menu_entries().find(7)
	await press(JOY_BUTTON_A)
	await wait(0.2)
	await shot("143-squirtle")
	await press(JOY_BUTTON_A)
	check(main.state == main.Mode.HOLLOW and main.menu_box.note.contains("Memory Stone"), "it takes a stone: " + main.menu_box.note)
	main.camp.add("memory_stone", 1)
	await press(JOY_BUTTON_A)
	check(main.state == main.Mode.EVOLVE and main.camp.count("memory_stone") == 0, "and then it begins")
	for one: Array in [[1.6, "stone"], [3.2, "stream"], [6.6, "change"], [8.15, "burst"], [9.0, "rays"], [10.9, "there"]]:
		while main.evolving.t < one[0]:
			await frames(1)
		await shot("144-%s" % one[1])
	await press(JOY_BUTTON_A)
	await wait(1.2)
	check(main.state == main.Mode.HOLLOW and main.FORMS.name_of(7) == "Wartortle" and main.growth.of(7).level == 30, "a button takes you back: " + main.caption())
	say_over()
	main.open_party()
	main.menu_box.cursor = main.menu_entries().find(7)
	await wait(0.2)
	await shot("145-party")
	main.menu_box.close()
	main.open_dex()
	main.menu_box.cursor = main.menu_entries().find(9)
	main.menu_box.keep_in(main.menu_entries().size())
	await wait(0.2)
	await shot("146-dex")
	main.menu_box.close()
	main.keep()
	main.finish_saving()
	check(main.SAVE.read(main.save_path).growth["7"].form == 8, "and it is saved")
	main.growth.of(7).hp = 1.0
	main.enter_dungeon(7)
	await wait(1.0)
	check(main.dungeon.you.dex == 8 and main.top._dungeon._figures[main.dungeon.you.id].sprite.id == 8, "Wartortle goes into the cave")
	await shot("147-in-the-cave")
	main.dungeon.go_home()
	await frames(4)
	finished += 1


## Runs the rules on by a number of seconds without waiting for them.
func let_pass(seconds: float) -> void:
	for i in int(seconds * 60):
		main.live(1 / 60.0, Vector2.ZERO)


func stand(at: Vector2) -> void:
	main.hollow.at = main.KINDLE.keep_off(at)
	main.hollow.goal = null
	await frames(3)


func say_over() -> void:
	main._said_for = 0.0


func world() -> void:
	const KINDLE := preload("res://game/kindle.gd")
	var camp: RefCounted = main.camp
	var menu: RefCounted = main.menu_box
	var view: Node2D = main.top._hollow
	var button: Vector2 = main.bottom.camp.ACTION.get_center()
	main.friend.phase = main.FRIEND.Phase.HIDDEN
	main.friend.time = -9999.0 # Eevee comes later
	main.mode_time = 5.0
	view.here_for = 9.0
	await frames(5)
	await shot("20-camp")
	# The book.
	await stand(KINDLE.BOOK + Vector2(0, 16))
	await shot("20b-book")
	await press(JOY_BUTTON_A)
	check(menu.open == "book" and camp.book and camp.count("book") == 1, "A picks up the book and opens it")
	check(main.top._book.visible and menu.on_tabs, "on the top screen, at the page about the book")
	for page in 5:
		await shot("20c-page-%d" % page)
		await press(JOY_BUTTON_RIGHT_SHOULDER)
	await press(JOY_BUTTON_B)
	check(menu.open == "" and not view._book.visible and not main.top._book.visible, "and it is no longer on the ground")
	# Berries along the road: with A, and with the button on the bottom screen.
	await stand(Vector2(900, 562))
	await shot("21-oran")
	await press(JOY_BUTTON_A)
	check(camp.count("oran") == 3, "A picks Oran Berries")
	await stand(Vector2(1040, 572))
	await shot("22-cheri")
	await touch(button)
	check(camp.count("cheri") == 3, "the button picks Cheri Berries")
	await stand(Vector2(1180, 520))
	await shot("23-lum")
	await touch(button)
	check(camp.count("lum") == 3, "and Lum Berries")
	# Searching.
	await stand(Vector2(1318, 556))
	await shot("24-river")
	# The river has to look the same after hours of play: how much do pixels next to each other differ?
	var rough := []
	var was: float = main.now
	for hours: float in [0.01, 1.0, 9.0]:
		main.now = hours * 3600
		await shot("24b-river-%d" % hours)
		var river: Image = main.top_viewport.get_texture().get_image()
		var sum := 0.0
		for y in range(200, river.get_height() - 200, 5):
			for x in range(int(river.get_width() * 0.62), int(river.get_width() * 0.7)):
				sum += absf(river.get_pixel(x, y).get_luminance() - river.get_pixel(x + 1, y).get_luminance())
		rough.append(sum)
	main.now = was
	print("river after 1 and 9 hours: %.2f and %.2f times as rough" % [rough[1] / rough[0], rough[2] / rough[0]])
	check(rough[1] < rough[0] * 1.5 and rough[2] < rough[0] * 1.5, "the river stays smooth")
	var light := []
	var hours_were: float = main.sky.hours
	for hour: float in [12.0, 23.0]:
		main.sky.hours = hour
		await frames(2)
		await RenderingServer.frame_post_draw
		var picture: Image = main.top_viewport.get_texture().get_image()
		picture.shrink_x2()
		var sum := 0.0
		for y in range(0, picture.get_height(), 4):
			for x in range(0, picture.get_width(), 4):
				sum += picture.get_pixel(x, y).get_luminance()
		light.append(sum)
	check(view._dark.material.get_shader_parameter("brightness") == 0.5 * 0.75, "the night is a quarter darker than half of 0.8.0")
	main.sky.hours = hours_were
	print("the night has %.0f%% of the brightness of the day" % (light[1] / light[0] * 100))
	check(light[1] / light[0] < 0.4 and light[1] / light[0] > 0.05, "a clear difference")
	camp.dice.seed = 1
	await touch(button)
	check(camp.searching == "river", "Search starts at the river")
	let_pass(4)
	await shot("25-searching")
	let_pass(6.1)
	check(camp.searching == "river" and camp.search_time < 1 and main.caption() != "", "after 10 seconds it starts again: " + main.caption())
	await shot("26-searched")
	await press(JOY_BUTTON_DPAD_LEFT)
	let_pass(0.1)
	check(camp.searching == "", "walking off ends it")
	var tree: Dictionary = KINDLE.trees().filter(func(t: Dictionary) -> bool: return t.at.distance_to(Vector2(420, 800)) < 90)[0]
	await stand(tree.at + Vector2(4, 16))
	say_over()
	await shot("27-forest")
	await press(JOY_BUTTON_A)
	check(camp.searching == "tree", "Search starts at a tree")
	let_pass(10.1)
	await press(JOY_BUTTON_DPAD_LEFT)
	let_pass(0.1)
	# The bag, with the D-pad.
	camp.bag = {"oran": 3, "cheri": 3, "lum": 3, "stick": 7, "stone": 4, "log": 1}
	await touch(main.bottom.camp.BAG.get_center())
	check(menu.open == "bag", "Bag opens")
	await press(JOY_BUTTON_DPAD_RIGHT)
	check(menu.cursor == 1, "the D-pad moves through the food")
	await shot("28-bag-food")
	await press(JOY_BUTTON_A)
	check(camp.count("cheri") == 3 and menu.note != "", "without a bowl a berry stays in the bag: " + menu.note)
	await press(JOY_BUTTON_RIGHT_SHOULDER)
	check(menu.tab == 1, "R1 goes to Crafting")
	await shot("29-bag-crafting")
	var stood: Vector2 = main.hollow.at
	await press(JOY_BUTTON_DPAD_LEFT)
	check(main.hollow.at == stood, "you stand still while the bag is open")
	await press(JOY_BUTTON_B)
	check(menu.open == "", "B closes it")
	await touch(main.bottom.camp.BAG.get_center())
	await touch(menu.CROSS.get_center())
	check(menu.open == "", "the red cross closes it")
	await touch(main.bottom.camp.BAG.get_center())
	await touch(Vector2(8, 200))
	check(menu.open == "" and main.hollow.goal == null, "a tap outside closes it, and doesn't walk")
	# Crafting at the bag by the fire.
	await stand(KINDLE.spot("bag") + Vector2(0, 26))
	say_over()
	await shot("30-by-the-bag")
	await press(JOY_BUTTON_A)
	check(menu.open == "craft" and menu.tabs().is_empty() and main.menu_entries().all(func(id: String) -> bool: return id.begins_with("make_")), "A by the fire shows only what you can make")
	await shot("31-craft")
	await press(JOY_BUTTON_A)
	check(camp.count("bowl") == 1 and camp.count("log") == 0 and camp.count("stone") == 2, "A crafts the bowl")
	menu.cursor = 3
	await shot("31b-break-a-log")
	await press(JOY_BUTTON_START)
	check(menu.open == "bag", "Start goes from there to the bag")
	menu.turn(2)
	menu.cursor = main.menu_entries().find("bowl")
	await press(JOY_BUTTON_A)
	check(main.tool == "place" and menu.open == "", "using the bowl asks where it goes")
	main.aim = KINDLE.CENTRE
	await shot("31c-in-the-fire")
	check(main.ghost.why != "", "not in the fire: " + main.ghost.why)
	await press(JOY_BUTTON_A)
	check(camp.bowls.is_empty() and main.tool == "place", "and it stays in your hands")
	main.look = KINDLE.SPOTS.bowl0
	main.aim = KINDLE.SPOTS.bowl0
	await shot("31d-there")
	await put(KINDLE.SPOTS.bowl0 + Vector2(-10, 10))
	check(camp.bowls[0].food == "empty" and main.tool == "", "A puts the bowl down")
	await frames(2)
	check(view._things.bowl0.visible and view._things.bowl0.position == KINDLE.spot("bowl0"), "and you see it there")
	await stand(KINDLE.spot("bowl0") + Vector2(4, 22))
	await press(JOY_BUTTON_A)
	check(menu.open == "bag" and menu.bowl == 0, "A opens the food")
	await shot("31e-what-goes-in")
	await touch(menu.cell_box(0).get_center())
	await touch(menu.USE.get_center())
	await touch(menu.USE.get_center())
	check(camp.bowls[0].meal == 2, "a second berry goes in")
	camp.add("oran", 1)
	check(camp.bowls[0].food == "oran" and camp.count("oran") == 2, "Use puts Oran Berries in the bowl")
	await press(JOY_BUTTON_B)
	await stand(KINDLE.spot("bowl0") + Vector2(-30, 4))
	await shot("31f-two-berries")
	camp.fill("oran", 0)
	camp.add("oran", 1)
	await shot("31g-three-berries")
	camp.bowls[0].meal = 2
	await press(JOY_BUTTON_X)
	check(camp.count("oran") == 4 and not camp.has_food(0), "X empties it: " + main.caption())
	camp.fill("oran", 0)
	camp.fill("oran", 0)
	# Sticks round the fire.
	await stand(KINDLE.CENTRE + Vector2(-8, 46))
	for i in 5:
		await press(JOY_BUTTON_A)
	check(camp.sticks == 5 and camp.count("stick") == 2, "A adds sticks, five at most, got %d" % camp.sticks)
	say_over()
	await frames(40)
	await shot("32-sticks-and-bowl")
	# Somebody comes, and stays.
	main.lures[0].dice.seed = 2
	main.lures[0]._appear(7)
	let_pass(3)
	await shot("33-visitor")
	while main.lures[0].phase != main.LURE.Phase.EATING:
		let_pass(0.1)
	let_pass(1.4)
	await shot("34-eats")
	main.lures[0].dice.seed = 0
	while main.lures[0].dice.randf() > 0.5:
		pass
	var state: int = main.lures[0].dice.state
	for i in 200: # a roll that succeeds
		main.lures[0].dice.state = state + i
		if main.lures[0].dice.randf() < 0.5:
			main.lures[0].dice.state = state + i
			break
	let_pass(2.5)
	check(main.party() == [7] and camp.bowls[0].food == "empty", "Squirtle joins and the bowl is empty")
	await shot("35-joined")
	# Two bowls, two visitors.
	KINDLE.spots.bowl1 = KINDLE.SPOTS.bowl1
	camp.bowls = [{"food": "oran", "meal": 3, "honey": 0}, {"food": "lum", "meal": 2, "honey": 0}] as Array[Dictionary]
	main.lures[0]._appear(393)
	main.lures[1]._appear(252)
	while main.lures[0].phase != main.LURE.Phase.EATING or main.lures[1].phase != main.LURE.Phase.EATING:
		let_pass(0.1)
		if main.lures[0].phase == main.LURE.Phase.EATING:
			main.lures[0].time = 0.5
		if main.lures[1].phase == main.LURE.Phase.EATING:
			main.lures[1].time = 0.5
	say_over()
	await shot("35b-two-bowls")
	for lure: RefCounted in main.lures:
		lure.phase = main.LURE.Phase.NONE
	camp.empty_bowl(0)
	camp.empty_bowl(1)
	var bag_was: Dictionary = camp.bag.duplicate()
	for id: String in ["oran_seed", "cheri_seed", "lum_seed", "wheat_seed", "wheat", "flower"]:
		camp.add(id, 2)
	main.open_bag()
	await press(JOY_BUTTON_RIGHT_SHOULDER)
	await shot("35c-seeds")
	await press(JOY_BUTTON_B)
	camp.bag = bag_was
	# Eevee.
	main.friend.phase = main.FRIEND.Phase.EYES
	main.friend.time = 1.0
	await stand(KINDLE.START)
	say_over()
	let_pass(8)
	await shot("36-eevee-waits")
	check(main.doings()[0].id == "feed", "Eevee can be fed")
	await touch(button)
	let_pass(25)
	check(main.party() == [7, 133], "Eevee joins, got %s" % [main.party()])
	for dex: int in [4, 152, 393, 255, 387, 155, 258]:
		main.save.friends.append(dex)
	await touch(main.bottom.camp.POKEMON.get_center())
	check(menu.open == "party", "Party opens")
	await shot("37-party")
	for i in 3:
		await press(JOY_BUTTON_DPAD_DOWN)
	await shot("38-party-scrolled")
	await press(JOY_BUTTON_B)
	main.keep()
	main.finish_saving()
	main.save = main.SAVE.read(main.save_path)
	main.resume()
	await frames(3)
	check(main.party().size() == 9 and main.camp.sticks == 5 and main.camp.count("lum") == 3 and main.friend.phase == main.FRIEND.Phase.FRIEND, "all of it is there when you come back")
	main.mode_time = 5.0
	view.here_for = 9.0
	for way: Array in [["down", Vector2(0, 60)], ["up", Vector2(0, -60)], ["left", Vector2(-90, 0)], ["right", Vector2(90, 0)]]:
		await stand(Vector2(980, 566))
		main.hollow.goal = main.hollow.at + way[1]
		await frames(14)
		await shot("40-" + way[0])
	finished += 1


## From forest to farm.
func farm() -> void:
	const KINDLE := preload("res://game/kindle.gd")
	const FARM := preload("res://game/farm.gd")
	var camp: RefCounted = main.camp
	var land: RefCounted = main.farm
	var menu: RefCounted = main.menu_box
	var view: Node2D = main.top._hollow
	var button: Vector2 = main.bottom.camp.ACTION.get_center()
	main.friend.join(main.hollow.at)
	main.mode_time = 5.0
	view.here_for = 9.0
	main.save.friends = [133, 252, 4, 7]
	await frames(5)
	# Every button has its own thing, and closes what it opened.
	for one: Array in [[JOY_BUTTON_START, "bag"], [JOY_BUTTON_BACK, "party"], [JOY_BUTTON_B, "build"]]:
		await press(one[0])
		check(menu.open == one[1], "one button opens " + one[1])
		await press(one[0])
		check(menu.open == "", "and closes it")
	await press(JOY_BUTTON_RIGHT_SHOULDER)
	check(menu.open == "skills", "R1 opens the skills")
	await press(JOY_BUTTON_B)
	await press(JOY_BUTTON_START)
	await press(JOY_BUTTON_BACK)
	check(menu.open == "party", "from the bag to the party")
	await press(JOY_BUTTON_B)
	check(menu.open == "", "B closes instead of building")
	await press(JOY_BUTTON_X)
	check(camp.searching == "", "X does nothing without a tree")
	await touch(main.bottom.camp.BUILD.get_center())
	check(menu.open == "build", "Build opens")
	await shot("50-build")
	await press(JOY_BUTTON_RIGHT_SHOULDER)
	await shot("50b-roads")
	check(main.menu_entries()[0] == "design_road", "the Roads tab begins with Design roads, got %s" % [main.menu_entries()])
	await press(JOY_BUTTON_A)
	check(main.tool == "road" and menu.open == "", "then you draw")
	await draw([Vector2(945, 580), Vector2(947, 640), Vector2(950, 712), Vector2(978, 762), Vector2(1036, 778)])
	check(land.plans.road.size() == 1, "one stroke, one road: " + main.draft.why)
	await shot("50c-first-stroke")
	await draw([Vector2(1036, 778), Vector2(1125, 780), Vector2(1215, 779), Vector2(1292, 778)])
	await draw([Vector2(1125, 790), Vector2(1126, 860)])
	check(land.plans.road.size() == 3, "three of them, got %d" % land.plans.road.size())
	await shot("50d-drawn")
	for look: String in ["dirt", "wood", "stone", ""]:
		await press(JOY_BUTTON_RIGHT_SHOULDER)
		check(main.preview == look and land.plans.road.size() == 3 and land.lines.is_empty(), "R1 previews '%s', and nothing is built" % look)
		await shot("50d-preview-" + look)
	await press(JOY_BUTTON_X)
	check(land.plans.road.size() == 2, "X takes back the last one")
	# With the stick: hold A and steer.
	main.aim = Vector2(950, 712)
	main.look = main.aim
	Input.action_press("act")
	await frames(2)
	for step in 15:
		main.aim = Vector2(950 - step, 712 + step * 20)
		await frames(2)
	Input.action_release("act")
	await frames(3)
	check(land.plans.road.size() == 3, "also with the stick and A")
	await press(JOY_BUTTON_Y)
	check(land.plans.road.is_empty(), "Y throws it all away")
	await draw([Vector2(945, 580), Vector2(947, 640), Vector2(950, 712), Vector2(978, 762), Vector2(1036, 778)])
	await draw([Vector2(1036, 778), Vector2(1125, 780), Vector2(1215, 779), Vector2(1292, 778)])
	await draw([Vector2(950, 712), Vector2(944, 790), Vector2(945, 880), Vector2(962, 965), Vector2(1015, 1006)])
	await press(JOY_BUTTON_B)
	check(main.tool == "" and main.caption().contains("trees"), "B is done: " + main.caption())
	await stand(Vector2(945, 590))
	say_over()
	await shot("50e-the-plan")
	main.open_build()
	menu.tab = 1
	check("cancel_road" in main.menu_entries() and "build_road" in main.menu_entries(), "now you can build or cancel it, got %s" % [main.menu_entries()])
	menu.cursor = main.menu_entries().find("build_road")
	await shot("50f-build-or-cancel")
	await press(JOY_BUTTON_A)
	check(land.lines.is_empty() and menu.note.contains("trees"), "not with trees in the way: " + menu.note)
	await press(JOY_BUTTON_B)
	var tree: Dictionary = land.in_way("road")[0]
	var stood := land.in_way("road").size() as int
	await stand(tree.at + Vector2(3, 17))
	await shot("51-in-the-way")
	await press(JOY_BUTTON_X)
	check(camp.searching == "cut", "X cuts it down")
	let_pass(3)
	await shot("52-cutting")
	let_pass(2.1)
	check(camp.count("log") >= 5 and camp.count("log") <= 10 and camp.count("stick") >= camp.count("log") * 1.5 and land.in_way("road").size() == stood - 1, "it falls: " + main.caption())
	await frames(25)
	await shot("53-falls")
	await stand(KINDLE.trees_near(Vector2(420, 800))[0].at + Vector2(0, 16))
	await shot("53b-search-and-cut")
	await press(JOY_BUTTON_A)
	check(camp.searching in ["tree", "woods"], "A searches at the same tree")
	await press(JOY_BUTTON_X)
	check(camp.searching == "cut", "X cuts it, also in the middle of a search")
	let_pass(5.1)
	main.save.friends = [133]
	await stand(KINDLE.trees_near(Vector2(420, 800))[0].at + Vector2(0, 16))
	await press(JOY_BUTTON_X)
	check(camp.searching == "" and main.caption().contains("grass"), "without a grass Pokémon: " + main.caption())
	main.save.friends = [133, 252, 4, 7]
	while not land.in_way("road").is_empty():
		tree = land.in_way("road")[0]
		land.fell(tree)
		view.fell(tree)
	await stand(land.plans.road[0][14])
	check(main.doings()[0].id == "burn", "the road can be burned")
	await touch(button)
	let_pass(2.4)
	await shot("54-burning")
	let_pass(2.7)
	check(land.lines.size() == 3 and land.plans.road.is_empty(), "the roads are there")
	await frames(110)
	await shot("55-road")
	# The farmhouse, where you want it. The trees have to go first.
	for t: Dictionary in KINDLE.all_trees():
		if not KINDLE.is_felled(t) and Rect2(960, 590, 400, 470).has_point(t.at):
			land.fell(t)
			view.fell(t)
	main.open_build()
	menu.cursor = main.menu_entries().find("house")
	await press(JOY_BUTTON_A)
	check(menu.open == "build" and menu.note.contains("24 planks"), "first the planks: " + menu.note)
	camp.add("plank", 24)
	await build("house")
	check(main.tool == "place", "then you find a place")
	main.aim = Vector2(1125, 700)
	main.look = main.aim
	await shot("57-where")
	await press(JOY_BUTTON_X)
	await shot("57b-second-design")
	await press(JOY_BUTTON_X)
	await shot("57c-third-design")
	await press(JOY_BUTTON_LEFT_SHOULDER)
	check(main.ghost.look == 1, "X and L1 go through the designs, got %s" % main.ghost.look)
	await put(Vector2(1125, 700))
	check(camp.searching == "build", "Treecko helps you build")
	let_pass(8.1)
	check(land.house and camp.count("plank") == 0 and land.look_of("house", "house") == 1, "the farmhouse stands, in the second design")
	await frames(5)
	await shot("58-house")
	# Beds and tree holes: one after the other until you go back.
	await build("bed")
	await press(JOY_BUTTON_X) # there is one design, so nothing happens
	for at: Vector2 in main.SAVE.OLD_BEDS:
		await put(at)
	check(land.how_many_plots("bed") == 8 and main.tool == "" and land.plots.all(func(p: Dictionary) -> bool: return p.look == 0), "eight fields, and then it is enough")
	await build("hole")
	for at: Vector2 in [Vector2(1045, 640), Vector2(1000, 640), Vector2(992, 850), Vector2(1034, 690), Vector2(1215, 640), Vector2(1215, 700)]:
		await put(at)
	check(land.how_many_plots("hole") == 6, "and six berry plots")
	check("bed" not in main.menu_entries(), "which are then no longer in the menu")
	await frames(10)
	# Planting and watering.
	camp.bag = {"wheat_seed": 3, "oran": 9, "lum": 9, "cheri": 9, "oran_seed": 4, "cheri_seed": 4, "lum_seed": 4, "stick": 120, "log": 90, "flower": 9}
	await stand(land.place(3) + Vector2(0, 18))
	await press(JOY_BUTTON_A)
	if menu.open == "bag":
		await shot("59-plant")
		await press(JOY_BUTTON_A)
	else:
		check(false, "the bag opens to choose a seed")
	check(land.plots[3].what == "wheat" and camp.count("wheat_seed") == 2, "wheat is sown")
	await press(JOY_BUTTON_A)
	check(land.plots[3].wet, "Squirtle waters it")
	# A berry tree, from a seed alone.
	await stand(land.place(9) + Vector2(0, 20))
	await press(JOY_BUTTON_A)
	check(menu.open == "bag" and main.menu_entries() == ["oran_seed", "cheri_seed", "lum_seed"], "only berry seeds can be chosen, got %s" % [main.menu_entries()])
	await shot("59b-plant-tree")
	await press(JOY_BUTTON_A)
	check(land.plots[9].what == "oran" and camp.count("oran_seed") == 3 and camp.count("oran") == 9, "one seed makes a tree")
	# The farmhouse.
	await stand(KINDLE.spot("house") + Vector2(-14, 26))
	await press(JOY_BUTTON_A)
	check(menu.open == "house", "the farmhouse opens")
	await press(JOY_BUTTON_A)
	check(land.hands.size() == 1, "one goes to work")
	await shot("60-workers")
	check(menu.tabs().is_empty(), "it is only for workers (owner, 0.22.0)")
	await press(JOY_BUTTON_B)
	await build("design_ditch", 1)
	check(main.tool == "ditch", "a channel is drawn too")
	await draw([Vector2(1390, 899), Vector2(1240, 899), Vector2(1080, 899)])
	await get_tree().create_timer(0.1).timeout
	await shot("61b-channel-drawn")
	await press(JOY_BUTTON_B)
	main.open_build()
	menu.tab = 1
	await build("build_ditch", 1)
	check(land.ditches.size() == 1, "and dug: " + menu.note)
	await press(JOY_BUTTON_B)
	# The last fruit of a tree.
	land.plots[9].merge({"stage": 3, "picked": 5}, true)
	land.version += 1
	await stand(land.place(9) + Vector2(0, 20))
	await shot("61c-last-fruit")
	await press(JOY_BUTTON_A)
	check(land.plots[9].what == "" and camp.count("oran_seed") == 4 and main.caption().contains("last"), "the last harvest brings a seed: " + main.caption())
	await frames(5)
	await shot("61d-tree-gone")
	for i in land.plots.size():
		if land.plots[i].what == "":
			land.plant(i, ["oran", "cheri", "lum"][i % 3] if land.is_tree(i) else "wheat")
			land.plots[i].stage = i % 4 if land.is_tree(i) else i % 3
	main.open_bag()
	menu.turn(1)
	menu.cursor = main.menu_entries().find("flower")
	await press(JOY_BUTTON_A)
	check(main.tool == "place", "a flower goes where you want it")
	for at: Vector2 in [Vector2(845, 530), Vector2(992, 614), Vector2(905, 640), Vector2(905, 690), Vector2(1055, 822), Vector2(1165, 822)]:
		await put(at)
		await press(JOY_BUTTON_X) # the next design
	await press(JOY_BUTTON_B)
	check(land.flowers.size() == 6 and main.tool == "", "six flowers")
	land.crate = {"oran": 5, "lum": 2}
	main.save.friends.append(1)
	if land.hands.size() < 2:
		land.assign(land.hands.size() + FARM.eligible(main.party()).find(1), main.party())
	await stand(Vector2(1125, 760))
	say_over()
	await shot("62b-berries")
	await stand(Vector2(1175, 960))
	let_pass(1.5)
	await shot("62-farm")
	var picture: Image = main.top_viewport.get_texture().get_image()
	for plot: Dictionary in land.plots.filter(func(one: Dictionary) -> bool: return one.kind == "bed"):
		var at: Vector2 = main.top._hollow.to_screen(plot.at + Vector2(0, 11)) * picture.get_width() / 640.0
		if Rect2(20, 20, picture.get_width() - 40, picture.get_height() - 200).has_point(at):
			var brown := 0
			for i in 81:
				var dot := picture.get_pixelv(Vector2i(at) + Vector2i(i % 9 - 4, i / 9 - 4) * 2)
				brown += int(dot.r > dot.g)
			check(brown > 40, "there is soil on the field at %s: %d of 81" % [plot.at, brown])
	await stand(Vector2(1180, 1012))
	await shot("63-lane")
	await stand(KINDLE.spot("crate") + Vector2(12, 20))
	await press(JOY_BUTTON_A)
	check(menu.open == "crate", "the crate opens")
	await shot("64-crate")
	var had: int = land.crate.oran
	var bag_had: int = camp.count("oran")
	await press(JOY_BUTTON_A)
	check(camp.count("oran") == bag_had + had and land.crate.oran == 0, "and gives its berries")
	await press(JOY_BUTTON_B)
	# Torches: made at the bag, put down anywhere.
	await stand(Vector2(820, 575))
	say_over()
	await shot("66-dark-road")
	camp.bag = {"stick": 5, "log": 1}
	camp.craft("torch")
	await press(JOY_BUTTON_START)
	for i in 3:
		await press(JOY_BUTTON_RIGHT_SHOULDER)
	await shot("67-torch-in-bag")
	await press(JOY_BUTTON_A)
	check(main.tool == "place" and main.ghost.key == "torch", "you choose where the torch goes")
	await shot("67b-where")
	await put(Vector2(826, 560))
	check(land.torches.size() == 1 and camp.count("torch") == 0 and menu.open == "", "Use puts it down: " + main.caption())
	await frames(3)
	check(view._torches.size() == 1, "and it burns")
	await press(JOY_BUTTON_A)
	check(land.torches.is_empty() and camp.count("torch") == 1, "A takes it back")
	await frames(3)
	check(view._torches.is_empty() and view._light[view._light.size() / 2] == 0, "and it is dark again")
	camp.add("torch", 40)
	for at: Vector2 in [Vector2(860, 545), Vector2(960, 552), Vector2(1080, 508), Vector2(1220, 560), Vector2(925, 650), Vector2(975, 700), Vector2(1060, 755), Vector2(1160, 800), Vector2(918, 850), Vector2(975, 930), Vector2(1100, 985), Vector2(1240, 985)]:
		check(land.put_torch(at, camp)[0], "a torch at %s: %s" % [at, land.no_torch(at)])
	await shot("68-main-road")
	await stand(Vector2(1030, 755))
	await shot("69-farm-road")
	await stand(Vector2(1110, 1000))
	await shot("70-lane")
	# Roads of wood and stone: the one you stand on.
	camp.bag.stone = 400
	camp.bag.log = 100
	var lane: PackedVector2Array = land.lines.road1
	await stand(lane[lane.size() / 2])
	main.open_build()
	menu.tab = 1
	menu.cursor = main.menu_entries().find("lay_wood")
	await shot("70b-lay")
	await press(JOY_BUTTON_A)
	check(land.surface.size() == 1 and camp.count("log") < 100, "the road is of wood: " + menu.note)
	check("lay_wood" not in main.menu_entries() and "lay_stone" in main.menu_entries(), "and can become stone")
	await press(JOY_BUTTON_B)
	camp.bag.log = 400
	for id: String in land.lines:
		land.lay(id, "wood", camp)
	check("main" not in land.lines and land.lay("road1", "stone", camp)[0], "stone goes over wood")
	await frames(60)
	main.sky.hours += 14
	for one: Array in [["main", Vector2(860, 575)], ["corner", Vector2(948, 650)], ["door", Vector2(1100, 780)], ["lane", Vector2(950, 760)]]:
		await stand(one[1])
		say_over()
		await shot("70c-stone-" + one[0])
	main.sky.hours -= 14
	# The birdhouse.
	for lure: RefCounted in main.lures:
		lure.phase = main.LURE.Phase.NONE
	camp.bag = {"plank": 8, "stick": 9, "wheat": 5}
	main.save.friends.append_array([16, 163, 396])
	await stand(KINDLE.CENTRE + Vector2(-8, 50))
	await press(JOY_BUTTON_B)
	while main.menu_entries()[menu.cursor] != "birdhouse":
		await press(JOY_BUTTON_DPAD_RIGHT)
	await shot("71-birdhouse-menu")
	await press(JOY_BUTTON_A)
	await put(KINDLE.SPOTS.birdhouse)
	check(main.birds.built and camp.count("plank") == 0, "the birdhouse is built")
	await stand(KINDLE.spot("birdhouse") + Vector2(0, 26))
	check(main.doings()[0].id == "birdhouse", "you can go to it")
	await press(JOY_BUTTON_A)
	check(menu.open == "birdhouse" and main.menu_entries().size() >= 3, "A opens it")
	menu.cursor = 0
	await press(JOY_BUTTON_A)
	menu.cursor = 1
	await press(JOY_BUTTON_A)
	await shot("71b-two-birds")
	menu.cursor = 2
	await press(JOY_BUTTON_A)
	check(main.birds.hands.size() == 2 and main.party().size() == main.save.friends.size() and menu.note.contains("room for 2"), "two live there: " + menu.note)
	await press(JOY_BUTTON_B)
	camp.bowls = [{"food": "wheat", "meal": 5, "honey": 0}, {"food": "wheat", "meal": 2, "honey": 0}] as Array[Dictionary]
	main.lures[0]._appear(21)
	let_pass(4)
	await shot("72-birdhouse")
	while main.birds.flock[0].phase != main.BIRDS.Phase.LEAVING:
		let_pass(0.1)
	let_pass(0.9)
	say_over()
	await shot("73-flies-off")
	await press(JOY_BUTTON_START)
	await shot("74-scouting")
	await press(JOY_BUTTON_START)
	main.keep()
	main.finish_saving()
	main.save = main.SAVE.read(main.save_path)
	main.resume()
	await frames(5)
	check(main.birds.built and main.birds.hands.size() == 2, "the birdhouse is there when you come back")
	check(main.farm.lit().size() == land.lit().size() and view._torches.size() == land.lit().size(), "all torches burn when you come back")
	check(main.farm.house and main.farm.ditches.size() == 1 and main.farm.flowers.size() == 6 and main.farm.plots.size() == 14 and main.farm.look_of("house", "house") == 1 and main.farm.surface.size() == land.lines.size() and not land.lines.is_empty() and main.farm.hands.size() == land.hands.size(), "the farm is there when you come back")
	main.mode_time = 5.0
	view.here_for = 9.0
	await stand(Vector2(1000, 700))
	await shot("65-back")
	# Moving things.
	land = main.farm
	await build("move")
	check(main.tool == "move", "Move things")
	main.look = main.top.within(Vector2(1125, 760))
	await frames(40)
	var finger := InputEventScreenTouch.new()
	finger.position = view.to_screen(Vector2(1120, 690))
	finger.pressed = true
	main.top_viewport.push_input(finger, true)
	await frames(2)
	finger = finger.duplicate()
	finger.pressed = false
	main.top_viewport.push_input(finger, true)
	await frames(2)
	check(main.tool == "place" and main.ghost.key == "house" and main.ghost.moving, "a tap picks up the farmhouse")
	main.aim = Vector2(1160, 700)
	await shot("75-moving")
	var beside := Vector2(1125, 700) # anywhere else that it fits
	for i in 60:
		beside = (Vector2(1125, 700) + Vector2.from_angle(i * 0.7) * (4 + i * 0.2)).round()
		if main.LAYOUT.why_not("house", beside, land, true) == "":
			break
	await put(beside)
	check(KINDLE.spot("house") == beside and main.tool == "move", "and it stands a little further: " + main.ghost.why)
	await press(JOY_BUTTON_B)
	await shot("76-moved")
	# Another design for what stands there, at half the price.
	camp = main.camp
	camp.bag = {"plank": 11}
	await build("restyle")
	check(main.tool == "restyle", "Change design")
	main.aim = KINDLE.spot("bag")
	main.look = main.aim
	await frames(40)
	await shot("77-choose-what")
	main.aim = KINDLE.spot("stones")
	await press(JOY_BUTTON_A)
	check(main.tool == "restyle" and main.caption().contains("only one"), "some things have one design: " + main.caption())
	main.aim = KINDLE.spot("house") + Vector2(0, -20)
	await press(JOY_BUTTON_A)
	check(main.tool == "design" and main.ghost.key == "house" and main.ghost.look == 1, "you choose for the farmhouse")
	await touch(main.bottom.camp._tool_box(1, 3).get_center())
	await frames(40)
	say_over()
	await shot("78-another-design")
	await press(JOY_BUTTON_A)
	check(main.farm.look_of("house", "house") == 1 and camp.count("plank") == 11, "11 planks are too few: " + main.caption())
	camp.add("plank", 1)
	await press(JOY_BUTTON_A)
	check(main.farm.look_of("house", "house") == 2 and camp.count("plank") == 0 and main.tool == "restyle", "12 are enough")
	main.aim = KINDLE.spot("bag")
	await press(JOY_BUTTON_A)
	check(main.tool == "design" and main.design_cost().is_empty(), "the bag cost nothing")
	await press(JOY_BUTTON_DPAD_RIGHT)
	await frames(40)
	await shot("78b-other-bag")
	await press(JOY_BUTTON_B)
	check(main.look_of("bag") == 0 and main.tool == "restyle", "B keeps the old one")
	await press(JOY_BUTTON_B)
	check(main.tool == "", "and B again is done")
	say_over()
	await stand(Vector2(1125, 760))
	await shot("79-changed")
	# Taking things away again.
	camp.bag = {}
	await build("remove")
	check(main.tool == "remove", "Remove things")
	main.aim = land.place(7)
	main.look = main.aim
	await frames(40)
	await shot("79c-remove-a-field")
	await press(JOY_BUTTON_A)
	check(land.how_many_plots("bed") == 7, "a field goes: " + main.caption())
	main.aim = land.ditches[0][land.ditches[0].size() / 2]
	main.look = main.aim
	await frames(40)
	await shot("79d-remove-a-channel")
	await press(JOY_BUTTON_A)
	check(land.ditches.is_empty() and camp.count("log") > 0, "and the channel: " + main.caption())
	main.aim = land.place(land.plots.size() - 1)
	await press(JOY_BUTTON_A)
	check(land.how_many_plots("hole") == 5, "and a berry plot: " + main.caption())
	main.aim = land.flowers[0]
	await press(JOY_BUTTON_A)
	check(land.flowers.size() == 5 and camp.count("flower") == 1, "and flowers: " + main.caption())
	await frames(40)
	await shot("79e-removed")
	await press(JOY_BUTTON_B)
	check(main.tool == "", "B is done")
	say_over()
	# The last berries of a bush.
	camp.bag = {}
	camp.picks.cheri = 10
	camp.bare.clear()
	await stand(KINDLE.BUSHES[1].at + Vector2(0, 30))
	await press(JOY_BUTTON_A)
	check(KINDLE.bushes.size() == 2 and camp.count("cheri_seed") == 1, "the last of the bush brings a seed: " + main.caption())
	await get_tree().create_timer(1.0).timeout
	check(not view._bushes.cheri.visible, "and the bush is gone")
	await shot("79b-bush-gone")
	finished += 1


## The notice board and the cooking pot.
func town() -> void:
	const KINDLE := preload("res://game/kindle.gd")
	var camp: RefCounted = main.camp
	var menu: RefCounted = main.menu_box
	var view: Node2D = main.top._hollow
	main.friend.join(main.hollow.at)
	main.mode_time = 5.0
	view.here_for = 9.0
	main.save.friends = [133, 7, 4, 16]
	main.sky.hours = 24 + 13
	await frames(5)
	# Both come out of the Build menu.
	camp.bag = {"plank": 6, "stick": 10, "stone": 15}
	await stand(KINDLE.START)
	for id: String in ["board", "pot"]:
		await press(JOY_BUTTON_B)
		for i in 12:
			if main.menu_entries()[menu.cursor] == id:
				break
			await press(JOY_BUTTON_DPAD_RIGHT if i % 4 < 3 else JOY_BUTTON_DPAD_DOWN)
		menu.cursor = main.menu_entries().find(id)
		await shot("100-build-" + id)
		await press(JOY_BUTTON_A)
		await put(KINDLE.SPOTS[id])
		check(id in main.town.built and menu.open == "", "A builds the " + id)
	check(camp.bag.is_empty(), "and it is all used")
	let_pass(7)
	check(main.board.notes.size() >= 2 and main.caption().contains("notes"), "the first notes are up: " + main.caption())
	say_over()
	await stand(KINDLE.CENTRE + Vector2(40, 44))
	await shot("101-both")
	# The board.
	main.board.notes = [{"dex": 7, "what": "oran", "amount": 5, "place": "", "pay": "lum_seed", "much": 2, "done": false, "hard": 1}, {"dex": 16, "what": "torch", "amount": 1, "place": "river", "pay": "harvest", "much": 60, "done": false, "hard": 1}, {"dex": 133, "what": "stick", "amount": 12, "place": "", "pay": "harvest", "much": 60, "done": false, "hard": 1}] as Array[Dictionary]
	camp.bag = {"oran": 9, "cheri": 9, "lum": 9, "wheat": 20, "stick": 5}
	await stand(KINDLE.spot("board") + Vector2(30, 14))
	say_over()
	await frames(60)
	check(main.doings()[0].id == "board", "you can read the board")
	await shot("102-at-the-board")
	await press(JOY_BUTTON_A)
	check(menu.open == "board", "A opens it")
	await shot("103-notes")
	await press(JOY_BUTTON_A)
	check(camp.count("oran") == 4 and camp.count("lum_seed") == 2 and main.board.hearts == {7: 1}, "A gives the berries: " + menu.note)
	await shot("104-given")
	await press(JOY_BUTTON_DPAD_RIGHT)
	await shot("104b-torch-note")
	await press(JOY_BUTTON_A)
	check(menu.note.contains("no torch"), "a torch that isn't there doesn't count: " + menu.note)
	main.farm.torches.append(Vector2(1280, 545))
	main.farm.tell_land()
	await press(JOY_BUTTON_A)
	check(main.skills[0].level > 1 and main.board.hearts.get(16) == 1, "with the torch there is experience: " + menu.note)
	await touch(menu.box(2).get_center())
	check(menu.cursor == 2, "touch picks a note")
	await touch(menu.USE.get_center())
	check(not main.board.notes[2].done, "five sticks are too few: " + menu.note)
	await press(JOY_BUTTON_B)
	# Sleep on it.
	main.sky.hours = 24 + 22
	main.asleep = 0.0
	main._sleep_left = 9.5 * 40.0
	for i in 900:
		await get_tree().process_frame
		if main.asleep < 0:
			break
	let_pass(6)
	check(main.board.notes.all(func(n: Dictionary) -> bool: return not n.done) and main.caption().contains("notes"), "new notes in the morning: " + main.caption())
	await shot("105-new-notes")
	# The pot.
	await stand(KINDLE.spot("pot") + Vector2(28, 10))
	check(main.doings()[0].id == "pot", "you can cook at the pot")
	await press(JOY_BUTTON_A)
	check(menu.open == "pot", "A opens the pot")
	await shot("106-meals")
	camp.bag = {"oran": 5, "cheri": 5, "lum": 5, "wheat": 6}
	menu.cursor = 1
	await shot("106b-bundle")
	menu.cursor = 0
	await press(JOY_BUTTON_A)
	check(camp.searching == "cook" and menu.open == "", "it cooks: %s, %s, %s" % [menu.open, menu.note, main.caption()])
	let_pass(3)
	say_over()
	await frames(60)
	await shot("107-cooking")
	let_pass(3.2)
	check(camp.bag == {"wheat": 6, "stew": 1}, "a stew: " + main.caption())
	camp.add("ration", 1)
	await press(JOY_BUTTON_START)
	await shot("108-food")
	await press(JOY_BUTTON_B)
	# The fire: a trimming of stones, and then the circle.
	await stand(KINDLE.START)
	camp.bag = {"stone": 110, "plank": 12, "log": 12}
	camp.sticks = 3
	check("ring" not in main._to_build() and "trim" in main._to_build(), "first the trimming")
	await build("trim")
	say_over()
	await shot("112-trimming")
	check("ring" not in main._to_build(), "then a deck of wood")
	await build("deck")
	check(KINDLE.ring == "wood" and camp.count("log") == 0, "the circle of wood: " + main.caption())
	say_over()
	await frames(60)
	await shot("112b-wood-circle")
	await build("ring")
	check(KINDLE.ring == "stone" and camp.count("stone") == 30, "then the circle: " + main.caption())
	say_over()
	await frames(60)
	await shot("113-stone-circle")
	# The cooking station.
	await build("station")
	check(main.town.has_station() and camp.bag.is_empty(), "the pot becomes a station: " + main.caption())
	await frames(30)
	camp.bag = {"wheat": 12, "oran": 11, "cheri": 10, "lum": 10}
	await stand(KINDLE.spot("pot") + Vector2(28, 14))
	say_over()
	await press(JOY_BUTTON_A)
	check(menu.open == "station", "A opens the station")
	await shot("114-station")
	await press(JOY_BUTTON_LEFT_SHOULDER)
	check(menu.tab == 3, "L1 goes to the last tab")
	await shot("115-helper")
	await press(JOY_BUTTON_A)
	check(main.town.cook == 4 and 4 not in main.party() and 4 in main.everyone(), "Charmander cooks: " + menu.note)
	await press(JOY_BUTTON_LEFT_SHOULDER)
	for i in 4:
		await press(JOY_BUTTON_A)
	check(camp.bag.is_empty() and main.town.pantry == {"wheat": 12, "oran": 11, "cheri": 10, "lum": 10}, "the chest is filled: " + menu.note)
	await press(JOY_BUTTON_LEFT_SHOULDER)
	await shot("116-chest")
	menu.turn(-1)
	menu.cursor = main.menu_entries().find("make_stew")
	await press(JOY_BUTTON_A)
	menu.cursor = main.menu_entries().find("order_more")
	await press(JOY_BUTTON_A)
	await shot("117-order")
	menu.cursor = main.menu_entries().find("order_start")
	await press(JOY_BUTTON_A)
	check(main.town.cooking() and main.town.left == 2, "two stews: " + menu.note)
	await shot("118-started")
	await press(JOY_BUTTON_B)
	let_pass(3)
	say_over()
	await frames(60)
	await shot("119-it-cooks")
	let_pass(38)
	check(main.town.pantry.get("stew") == 2 and not main.town.cooking(), "and they are done: " + main.caption())
	# The Pokédex.
	await press(JOY_BUTTON_LEFT_SHOULDER)
	check(menu.open == "" and main.caption().contains("no Pokédex"), "no Pokédex yet: " + main.caption())
	main.mine.open = true
	await press(JOY_BUTTON_LEFT_SHOULDER)
	check(menu.open == "dex", "L1 opens the Pokédex")
	await shot("120-pokedex")
	menu.cursor = main.menu_entries().find(7)
	await shot("121-one-of-yours")
	for i in 12:
		await press(JOY_BUTTON_DPAD_DOWN)
	await shot("122-the-last")
	await touch(menu.box(0).get_center())
	await shot("123-touched")
	await press(JOY_BUTTON_LEFT_SHOULDER)
	check(menu.open == "", "and closes it")
	await touch(main.bottom.camp.DEX_BUTTON.get_center())
	check(menu.open == "dex", "so does its button")
	await press(JOY_BUTTON_B)
	say_over()
	# Eevee goes its own way.
	var far := 0.0
	for i in 1200:
		main.friend.step(0.1, main.hollow.at, false)
		far = maxf(far, main.friend.at.distance_to(KINDLE.START))
	check(far > 250, "Eevee walks about, %.0f away at most" % far)
	await stand(main.friend.at + Vector2(40, 20))
	say_over()
	await shot("124-eevee")
	# A rare one.
	camp.bowls = [{"food": "stew", "meal": 1, "honey": 0}] as Array[Dictionary]
	main.lures[0]._appear(447)
	while main.lures[0].phase != main.LURE.Phase.EATING:
		let_pass(0.1)
	await stand(KINDLE.CENTRE + Vector2(20, 60))
	main.lures[0].time = 0.5
	say_over()
	await shot("109-riolu")
	main.board.hearts[133] = 5
	await press(JOY_BUTTON_BACK)
	await shot("110-hearts")
	await press(JOY_BUTTON_BACK)
	main.sky.hours = 48 + 23
	await shot("111-night")
	main.keep()
	main.finish_saving()
	main.save = main.SAVE.read(main.save_path)
	main.resume()
	await frames(5)
	check(main.town.built == ["board", "pot"] and main.board.hearts.get(133) == 5 and main.farm.hearts == main.board.hearts and not main.board.notes.is_empty(), "all of it is there when you come back")
	finished += 1


## The mountain, your own house, night and day, and who comes to look.
func home() -> void:
	const KINDLE := preload("res://game/kindle.gd")
	const FARM := preload("res://game/farm.gd")
	var camp: RefCounted = main.camp
	var land: RefCounted = main.farm
	var menu: RefCounted = main.menu_box
	var view: Node2D = main.top._hollow
	main.friend.join(main.hollow.at)
	main.mode_time = 5.0
	view.here_for = 9.0
	main.save.friends = [133, 252, 4, 7, 190, 390, 511, 513, 515]
	await frames(5)
	# A tent.
	var here: Vector2 = KINDLE.SPOTS.home + Vector2(0, -26)
	await stand(here + Vector2(0, 50))
	await build("home")
	check(main.home.stage == 0 and menu.note.contains("40 sticks"), "a tent isn't free: " + menu.note)
	camp.bag = {"stick": 50, "oran": 4}
	await build("home")
	main.aim = here
	main.look = here
	await shot("80-place")
	await put(here)
	check(camp.searching == "home", "with 40 sticks you build it")
	let_pass(8.2)
	check(main.home.stage == 1 and camp.count("stick") == 10, "the tent stands")
	say_over()
	await shot("81-tent")
	# Table and chest.
	await stand(KINDLE.spot("chest") + Vector2(-2, 24))
	await press(JOY_BUTTON_A)
	check(menu.open == "chest", "the chest opens")
	await press(JOY_BUTTON_RIGHT_SHOULDER)
	await press(JOY_BUTTON_A)
	check(main.home.chest == {"oran": 4} and camp.count("oran") == 0, "berries go in")
	await shot("82-chest")
	await press(JOY_BUTTON_B)
	await stand(KINDLE.spot("table") + Vector2(4, 24))
	await press(JOY_BUTTON_A)
	check(menu.open == "craft", "you craft at the table")
	await press(JOY_BUTTON_B)
	# Sleep.
	await stand(here + Vector2(0, 30))
	check(main.doings()[0].label == "Sleep 2 hours", "you can sleep two hours in a straw tent")
	var _lay: float = main.sky.hours
	await press(JOY_BUTTON_A)
	var dark := 0.0
	for i in 600:
		await get_tree().process_frame
		dark = maxf(dark, main.blackout())
		if main.asleep < 0:
			break
	check(dark == 1.0 and main.asleep < 0 and main.sky.hours - _lay >= 2 and main.sky.hours - _lay < 2.6, "two hours later it is " + main.sky.words())
	await shot("83-morning")
	camp.bag = {"plank": 60, "stone": 500}
	await build("home")
	check(main.tool == "design" and main.ghost.next, "a better house starts with its design: " + menu.note)
	await frames(40)
	await shot("84a-wood-1")
	await press(JOY_BUTTON_X)
	await shot("84b-wood-2")
	await press(JOY_BUTTON_X)
	await shot("84c-wood-3")
	await press(JOY_BUTTON_B)
	check(main.tool == "" and main.home.stage == 1 and camp.count("plank") == 60, "B changes nothing")
	await build("home")
	await press(JOY_BUTTON_X)
	await press(JOY_BUTTON_A)
	check(camp.searching == "home", "then you build it")
	let_pass(8.2)
	check(main.home.stage == 2 and camp.count("plank") == 0 and main.look_of("home") == 1, "the wooden house stands, in the second design")
	say_over()
	await shot("84-wood")
	await build("home")
	await press(JOY_BUTTON_X)
	await press(JOY_BUTTON_X)
	await press(JOY_BUTTON_A)
	let_pass(8.2)
	check(main.home.stage == 3 and main.look_of("home") == 2, "and the stone house in the third")
	say_over()
	await shot("85-stone")
	# All through the day, at the same place.
	for hour: Array in [[6, "dawn"], [12, "noon"], [19, "dusk"], [23, "night"]]:
		main.sky.hours = 24 + hour[0]
		await stand(Vector2(800, 600))
		say_over()
		await shot("86-" + hour[1])
	# The mountain.
	main.sky.hours = 24 + 15
	await stand(Vector2(740, 205))
	say_over()
	await shot("87-mountain")
	await press(JOY_BUTTON_A)
	check(menu.open == "mine", "the rock face opens the miners")
	for i in 3:
		menu.cursor = main.mine.hands.size()
		await press(JOY_BUTTON_A)
	check(main.mine.numbers() == [511, 513, 515], "three go to work, got %s" % [main.mine.numbers()])
	await shot("88-miners")
	await press(JOY_BUTTON_B)
	main.mine.strikes = 30
	await shot("89-mining")
	main.mine.strikes = 49
	main.mine.hands[0].time = 59.95
	main.mine.dice.seed = 1
	while main.mine.strikes < 50:
		main.mine.hands[0].time = 59.95
		let_pass(0.1)
	check(main.caption().contains("crack"), "it cracks: " + main.caption())
	check(main.skills[1].level > 1, "and you learn to mine")
	main.mine.stones = 73
	await stand(KINDLE.spot("stones") + Vector2(-16, 18))
	say_over()
	await shot("89b-stone-crate")
	var stones_had: int = camp.count("stone")
	await press(JOY_BUTTON_A)
	check(main.mine.stones == 0 and camp.count("stone") == stones_had + 73, "A empties the crate: " + main.caption())
	await stand(KINDLE.spot("stones") + Vector2(-16, 18))
	await shot("89c-empty-crate")
	await stand(Vector2(KINDLE.MINE_X, KINDLE.cliff(KINDLE.MINE_X) + 24))
	say_over()
	await shot("90-crack")
	check(main.doings()[0].id == "crack", "you can touch it")
	await press(JOY_BUTTON_A)
	check(main.state == main.Mode.CAVE, "the cutscene starts")
	for one: Array in [[0, 2.5, "touch"], [1, 2.4, "shake"], [1, 4.0, "falls"], [1, 5.9, "dust"], [2, 3.0, "deep"], [2, 11.2, "blink"], [3, 2.0, "dust"], [3, 4.9, "opens"], [3, 9.0, "open"]]:
		main.cave.index = one[0]
		main.cave.t = one[1]
		await frames(12)
		await shot("91-%d%s-%s" % [one[0], str(one[1]).replace(".", ""), one[2]])
	await press(JOY_BUTTON_START)
	await frames(3)
	check(main.state == main.Mode.HOLLOW and main.mine.open, "and ends in the hollow, with the cave open")
	main.mode_time = 5.0
	await stand(Vector2(KINDLE.MINE_X + 20, 210))
	say_over()
	await shot("92-cave")
	await stand(Vector2(740, 205))
	main.mine.strikes = 137
	await press(JOY_BUTTON_A)
	check(menu.open == "mine", "you can still mine beside the cave")
	await shot("92b-still-mining")
	await press(JOY_BUTTON_B)
	# A tree that was cut comes back.
	var stump: Dictionary = KINDLE.trees().filter(func(t: Dictionary) -> bool: return t.at.distance_to(Vector2(480, 420)) < 90)[0]
	view.fell(stump)
	land.fell(stump)
	await get_tree().create_timer(2.2).timeout
	await stand(stump.at + Vector2(0, 85))
	await shot("92c-gone")
	land.stumps[KINDLE.key(stump)] = 960.0
	await get_tree().create_timer(1.8).timeout
	await shot("92d-grows")
	await get_tree().create_timer(2.2).timeout
	check(not KINDLE.is_felled(stump) and view._trees[KINDLE.key(stump)].node.visible, "and it stands again")
	await shot("92e-back")
	# Who comes to look.
	for i in land.plots.size():
		land.plant(i, ["oran", "cheri", "lum"][i % 3] if land.is_tree(i) else "wheat")
		land.plots[i].stage = 3 if land.is_tree(i) else 2
	for at: Vector2 in main.SAVE.OLD_FLOWERS:
		land.flowers.append(at)
	land.version += 1
	for i in 4:
		main.wilds[i].look_round(land)
		main.wilds[i].appear([165, 52, 95, 415][i])
	main.sky.hours = 24 + 9
	await frames(120)
	for one: Array in [[0, "bug"], [1, "normal"], [2, "rock"], [3, "bee"]]:
		await stand(main.wilds[one[0]].at + Vector2(24, 14))
		say_over()
		await shot("93-" + one[1])
	camp.bag = {"wheat": 3}
	camp.sticks = 5
	var bee: RefCounted = main.wilds[3]
	bee.phase = main.WILD.Phase.ROAMING
	bee.time = 5.0
	await stand(bee.at + Vector2(16, 10))
	bee.time = 5.0
	check(main.doings()[0].id == "wild", "you can feed the Combee")
	await press(JOY_BUTTON_A)
	check(bee.phase == main.WILD.Phase.EATING and camp.count("wheat") == 2, "it eats")
	for i in 400: # a roll that succeeds
		bee.dice.seed = i
		if bee.dice.randf() < 0.4:
			bee.dice.seed = i
			break
	let_pass(3)
	check(415 in main.party() and main.farm.bees, "it stays, and everything grows faster: " + main.caption())
	main.skills[0].level = 23
	main.skills[0].points = 900
	await press(JOY_BUTTON_RIGHT_SHOULDER)
	await shot("94-skills")
	await press(JOY_BUTTON_RIGHT_SHOULDER)
	check(menu.tab == 1, "R1 goes to mining")
	await shot("95-mining-skill")
	await press(JOY_BUTTON_B)
	await press(JOY_BUTTON_B)
	await shot("96-build")
	await press(JOY_BUTTON_B)
	main.keep()
	main.finish_saving()
	main.save = main.SAVE.read(main.save_path)
	main.resume()
	await frames(5)
	check(main.home.stage == 3 and main.home.chest == {"oran": 4} and main.mine.open and main.skills[0].level == 23 and int(main.sky.hour()) == 9, "all of it is there when you come back")
	finished += 1

## Frame by frame: standing still, then setting off, over and over. What takes long, and when?
func walk_off() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	main.enter_hollow()
	main.friend.join(main.hollow.at)
	main.mode_time = 5.0
	main.top._hollow.here_for = 9.0
	await frames(60)
	for go: Array in [[Vector2(780, 566), Vector2(1300, 566)], [Vector2(1300, 566), Vector2(800, 566)], [Vector2(600, 760), Vector2(300, 900)]]:
		main.hollow.at = main.KINDLE.keep_off(go[0])
		await frames(80)
		var still: Array[float] = []
		var moving: Array[float] = []
		for i in 200:
			if i == 60:
				main.hollow.goal = go[1]
			var from := Time.get_ticks_usec()
			await get_tree().process_frame
			(still if i < 60 else moving).append((Time.get_ticks_usec() - from) / 1000.0)
		var a := still.duplicate()
		var b := moving.duplicate()
		a.sort()
		b.sort()
		print("still: middle %.2f worst %.2f | moving: middle %.2f worst %.2f at frame %d, first ten %s" % [a[30], a[-1], b[70], b[-1], moving.find(b[-1]), moving.slice(0, 10).map(func(x: float) -> String: return "%.1f" % x)])
	var view: Node2D = main.top._hollow
	for one: Array in [["rules", func() -> void: main.live(0.0001, Vector2.RIGHT)], ["view step", func() -> void: view.step(0.0001, main.now)],
			["draw you standing", func() -> void: view._player.pen.clear(); view._pace = 0.0; view._draw_player(view._player.pen)],
			["draw you walking", func() -> void: view._player.pen.clear(); view._pace = 1.0; view._draw_player(view._player.pen)],
			["bottom screen", func() -> void: main.bottom.camp._pen.clear(); main.bottom.camp._marks()]]:
		var from := Time.get_ticks_usec()
		for i in 200:
			one[1].call()
		print("%s: %.3f ms" % [one[0], (Time.get_ticks_usec() - from) / 200000.0])


## Real frame time in the busiest moments, on this machine, without waiting for the monitor.
func speed() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	for m: Array in [["camp", KINDLE_START], ["road", Vector2(1040, 560)], ["river", Vector2(1310, 556)], ["forest", Vector2(400, 820)]]:
		await stand(m[1])
		await frames(30)
		var from := Time.get_ticks_usec()
		await frames(200)
		var each := (Time.get_ticks_usec() - from) / 200000.0
		print("%s: %.2f ms a frame, %d draw calls" % [m[0], each, Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)])
