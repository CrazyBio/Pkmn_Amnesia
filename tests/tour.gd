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
	main.save = main.SAVE.fresh()
	var thor: DeviceProfile = load("res://addons/dual_screen/profiles/devices/ayn_thor.tres")
	check(Screens.matches_top(Vector2(1920, 1080), thor) and Screens.matches_top(Vector2(1080, 1920), thor), "the wide panel is the top screen")
	check(not Screens.matches_top(Vector2(1240, 1080), thor), "the squarer panel is the bottom screen")
	if part in ["", "opening"]:
		await opening()
		check(finished == 1, "the opening ran to its end")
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
		main.save = main.SAVE.fresh()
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
	if part in ["", "speed"]:
		main.enter_hollow()
		await speed()
	if part == "walk":
		await walk_off()
	print("TOUR PASSED" if failed == 0 else "TOUR: %d FAILED" % failed)
	get_tree().quit(1 if failed else 0)


func opening() -> void:
	await shot("0-title")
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
	check(view._dark.material.get_shader_parameter("brightness") == view.BRIGHTNESS, "the night is half as bright as in 0.8.0")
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
	check(menu.open == "bag" and not menu.at_camp, "Bag opens")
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
	await stand(KINDLE.BAG + Vector2(0, 26))
	say_over()
	await shot("30-by-the-bag")
	await press(JOY_BUTTON_A)
	check(menu.open == "bag" and menu.at_camp, "A opens the bag by the fire")
	await touch(menu.tab_box(2).get_center())
	await shot("31-craft")
	await press(JOY_BUTTON_A)
	check(camp.count("bowl") == 1 and camp.count("log") == 0 and camp.count("stone") == 2, "A crafts the bowl")
	menu.cursor = 4
	await shot("31b-break-a-log")
	menu.cursor = 0
	await press(JOY_BUTTON_B)
	await stand(KINDLE.BOWLS[0] + Vector2(4, 22))
	await press(JOY_BUTTON_A)
	check(camp.bowls[0].food == "empty", "A puts the bowl down")
	await press(JOY_BUTTON_A)
	check(menu.open == "bag" and menu.tab == 0, "A again opens the food")
	await touch(menu.cell_box(0).get_center())
	await touch(menu.USE.get_center())
	await touch(menu.USE.get_center())
	check(camp.bowls[0].meal == 2, "a second berry goes in")
	camp.add("oran", 1)
	check(camp.bowls[0].food == "oran" and camp.count("oran") == 2, "Use puts Oran Berries in the bowl")
	await press(JOY_BUTTON_B)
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
	camp.bowls = [{"food": "oran", "meal": 3}, {"food": "lum", "meal": 2}] as Array[Dictionary]
	main.lures[0]._appear(515)
	main.lures[1]._appear(511)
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
	main.open_bag(true)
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
	await touch(main.bottom.camp.PARTY.get_center())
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
	for one: Array in [[JOY_BUTTON_Y, "bag"], [JOY_BUTTON_START, "party"], [JOY_BUTTON_B, "build"]]:
		await press(one[0])
		check(menu.open == one[1], "one button opens " + one[1])
		await press(one[0])
		check(menu.open == "", "and closes it")
	await press(JOY_BUTTON_RIGHT_SHOULDER)
	check(menu.open == "skills", "R1 opens the skills")
	await press(JOY_BUTTON_B)
	await press(JOY_BUTTON_Y)
	await press(JOY_BUTTON_START)
	check(menu.open == "party", "from the bag to the party")
	await press(JOY_BUTTON_B)
	check(menu.open == "", "B closes instead of building")
	await press(JOY_BUTTON_X)
	check(camp.searching == "", "X does nothing without a tree")
	await touch(main.bottom.camp.BUILD.get_center())
	check(menu.open == "build", "Build opens")
	await shot("50-build")
	await press(JOY_BUTTON_A)
	check(land.plan == "farm", "A points out the trees")
	await press(JOY_BUTTON_B)
	var tree: Dictionary = land.in_way("farm")[0]
	var stood := land.in_way("farm").size() as int
	await stand(tree.at + Vector2(3, 17))
	await shot("51-in-the-way")
	await press(JOY_BUTTON_X)
	check(camp.searching == "cut", "X cuts it down")
	let_pass(3)
	await shot("52-cutting")
	let_pass(2.1)
	check(camp.count("log") >= 5 and camp.count("log") <= 10 and camp.count("stick") >= camp.count("log") * 1.5 and land.in_way("farm").size() == stood - 1, "it falls: " + main.caption())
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
	for id: String in ["farm", "area"]:
		while not land.in_way(id).is_empty():
			tree = land.in_way(id)[0]
			land.fell(tree)
			view.fell(tree)
	await stand(KINDLE.road_line("farm")[14])
	check(main.doings()[0].id == "burn", "the road can be burned")
	await touch(button)
	let_pass(2.4)
	await shot("54-burning")
	let_pass(2.7)
	check("farm" in land.roads, "the road is there")
	await frames(110)
	await shot("55-road")
	await stand(Vector2(1125, 740))
	await press(JOY_BUTTON_A)
	check(menu.open == "build", "the farm asks you to confirm")
	await shot("56-confirm")
	await touch(menu.USE.get_center())
	check(land.made, "confirmed")
	await stand(FARM.HOUSE + Vector2(30, 26))
	say_over()
	await shot("57-pegs")
	camp.add("plank", 24)
	await press(JOY_BUTTON_A)
	check(camp.searching == "build", "Treecko helps you build")
	let_pass(8.1)
	check(land.house and camp.count("plank") == 0, "the farmhouse stands")
	await frames(5)
	await shot("58-house")
	while not land.in_way("lane").is_empty():
		tree = land.in_way("lane")[0]
		land.fell(tree)
		view.fell(tree)
	land.burn("lane")
	await frames(4)
	# Planting, watering, the scarecrow.
	camp.bag = {"wheat_seed": 3, "oran": 9, "lum": 9, "cheri": 9, "oran_seed": 4, "cheri_seed": 4, "lum_seed": 4, "stick": 60, "log": 30, "scarecrow": 1, "flower": 3}
	await stand(FARM.BEDS[7] + Vector2(0, 18))
	await press(JOY_BUTTON_A)
	check(land.scarecrow, "A puts up the scarecrow")
	await press(JOY_BUTTON_A)
	if menu.open == "bag":
		await shot("59-plant")
		await press(JOY_BUTTON_A)
	else:
		check(false, "the bag opens to choose a seed")
	check(land.plots[7].what == "wheat" and camp.count("wheat_seed") == 2, "wheat is sown")
	await press(JOY_BUTTON_A)
	check(land.plots[7].wet, "Squirtle waters it")
	# A berry tree, from a seed alone.
	await stand(FARM.TREE_SPOTS[1] + Vector2(0, 20))
	await press(JOY_BUTTON_A)
	check(menu.open == "bag" and main.menu_entries() == ["oran_seed", "cheri_seed", "lum_seed"], "only berry seeds can be chosen, got %s" % [main.menu_entries()])
	await shot("59b-plant-tree")
	await press(JOY_BUTTON_A)
	check(land.plots[9].what == "oran" and camp.count("oran_seed") == 3 and camp.count("oran") == 9, "one seed makes a tree")
	# The farmhouse.
	await stand(FARM.HOUSE + Vector2(-14, 26))
	await press(JOY_BUTTON_A)
	check(menu.open == "house", "the farmhouse opens")
	await press(JOY_BUTTON_A)
	check(land.hands.size() == 1, "one goes to work")
	await shot("60-workers")
	await touch(menu.tab_box(1).get_center())
	await press(JOY_BUTTON_A)
	check(land.metres == 1, "a metre of channel")
	await shot("61-ditch")
	for i in 3:
		await press(JOY_BUTTON_A)
	await press(JOY_BUTTON_B)
	for i in 16:
		if land.plots[i].what == "":
			land.plant(i, "wheat" if i < 8 else ["oran", "cheri", "lum"][i % 3])
			land.plots[i].stage = i % 3 if i < 8 else i % 4
	for i in [0, 2, 3, 5, 7, 8]:
		land.put_flower(i, camp)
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
	await stand(Vector2(1180, 1012))
	await shot("63-lane")
	await stand(FARM.CRATE + Vector2(12, 20))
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
	await press(JOY_BUTTON_Y)
	await press(JOY_BUTTON_RIGHT_SHOULDER)
	await shot("67-torch-in-bag")
	await press(JOY_BUTTON_A)
	check(land.torches.size() == 1 and camp.count("torch") == 0 and menu.open == "", "Use puts it down: " + main.caption())
	await frames(3)
	check(view._torches.size() == 1, "and it burns")
	await press(JOY_BUTTON_A)
	check(land.torches.is_empty() and camp.count("torch") == 1, "A takes it back")
	await frames(3)
	check(view._torches.is_empty() and view._light[view._light.size() / 2] == 0, "and it is dark again")
	camp.add("torch", 40)
	for at: Vector2 in [Vector2(860, 545), Vector2(960, 552), Vector2(1080, 508), Vector2(1220, 560), Vector2(925, 650), Vector2(975, 700), Vector2(1100, 755), Vector2(1240, 755), Vector2(1100, 700), Vector2(918, 850), Vector2(975, 930), Vector2(1100, 985), Vector2(1240, 985)]:
		check(land.put_torch(at, camp)[0], "a torch at %s: %s" % [at, land.no_torch(at)])
	await shot("68-main-road")
	await stand(Vector2(1030, 755))
	await shot("69-farm-road")
	await stand(Vector2(1110, 1000))
	await shot("70-lane")
	# Roads of stone.
	camp.bag.stone = 400
	main.open_build()
	menu.cursor = main.menu_entries().find("pave_main")
	await shot("70b-pave")
	await press(JOY_BUTTON_A)
	check("main" in land.paved and camp.count("stone") == 350, "the main road is paved: " + menu.note)
	for id: String in ["farm", "lane"]:
		land.pave(id, camp)
	await press(JOY_BUTTON_B)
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
	check(main.birds.built and camp.count("plank") == 0, "the birdhouse is built")
	camp.bowls = [{"food": "wheat", "meal": 5}, {"food": "wheat", "meal": 2}] as Array[Dictionary]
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
	check(main.birds.built, "the birdhouse is there when you come back")
	check(main.farm.lit().size() == land.lit().size() and view._torches.size() == land.lit().size(), "all torches burn when you come back")
	check(main.farm.house and main.farm.metres == 4 and main.farm.flowers.size() == 6 and main.farm.hands.size() == land.hands.size(), "the farm is there when you come back")
	main.mode_time = 5.0
	view.here_for = 9.0
	await stand(Vector2(1000, 700))
	await shot("65-back")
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
		check(id in main.town.built and menu.open == "", "A builds the " + id)
	check(camp.bag.is_empty(), "and it is all used")
	let_pass(7)
	check(main.board.notes.size() >= 2 and main.caption().contains("notes"), "the first notes are up: " + main.caption())
	say_over()
	await stand(KINDLE.CENTRE + Vector2(40, 44))
	await shot("101-both")
	# The board.
	main.board.notes = [{"dex": 7, "what": "oran", "amount": 5, "place": "", "pay": "lum_seed", "much": 2, "done": false}, {"dex": 16, "what": "torch", "amount": 1, "place": "river", "pay": "harvest", "much": 60, "done": false}, {"dex": 133, "what": "stick", "amount": 12, "place": "", "pay": "harvest", "much": 60, "done": false}] as Array[Dictionary]
	camp.bag = {"oran": 9, "cheri": 9, "lum": 9, "wheat": 20, "stick": 5}
	await stand(KINDLE.BOARD + Vector2(30, 14))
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
	main.farm._tell_land()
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
	main._sleep_left = main.sky.sleep_for() * 40.0
	for i in 900:
		await get_tree().process_frame
		if main.asleep < 0:
			break
	let_pass(6)
	check(main.board.notes.all(func(n: Dictionary) -> bool: return not n.done) and main.caption().contains("notes"), "new notes in the morning: " + main.caption())
	await shot("105-new-notes")
	# The pot.
	await stand(KINDLE.POT + Vector2(28, 10))
	check(main.doings()[0].id == "pot", "you can cook at the pot")
	await press(JOY_BUTTON_A)
	check(menu.open == "pot", "A opens the pot")
	await shot("106-meals")
	camp.bag = {"oran": 3, "cheri": 3, "lum": 3, "wheat": 6}
	menu.cursor = 2
	await shot("106b-bundle")
	menu.cursor = 0
	await press(JOY_BUTTON_A)
	check(camp.searching == "cook" and menu.open == "", "it cooks")
	let_pass(3)
	say_over()
	await frames(60)
	await shot("107-cooking")
	let_pass(3.2)
	check(camp.bag == {"wheat": 6, "stew": 1}, "a stew: " + main.caption())
	camp.add("bread", 1)
	camp.add("ration", 1)
	await press(JOY_BUTTON_Y)
	await shot("108-food")
	menu.cursor = main.menu_entries().find("bread")
	await press(JOY_BUTTON_A)
	check(main.town.bread_left > 0 and camp.count("bread") == 0, "bread for everyone: " + menu.note)
	await press(JOY_BUTTON_B)
	main.live(0.02, Vector2.ZERO)
	check(main.mine.hurry == 1.5 and main.farm.hurry == 1.5 and main.birds.hurry == 1.5, "and they all work faster")
	# A rare one.
	camp.bowls = [{"food": "stew", "meal": 1}] as Array[Dictionary]
	main.lures[0]._appear(447)
	while main.lures[0].phase != main.LURE.Phase.EATING:
		let_pass(0.1)
	await stand(KINDLE.CENTRE + Vector2(20, 60))
	main.lures[0].time = 0.5
	say_over()
	await shot("109-riolu")
	main.board.hearts[133] = 5
	await press(JOY_BUTTON_START)
	await shot("110-hearts")
	await press(JOY_BUTTON_START)
	main.sky.hours = 48 + 23
	await shot("111-night")
	main.keep()
	main.finish_saving()
	main.save = main.SAVE.read(main.save_path)
	main.resume()
	await frames(5)
	check(main.town.built == ["board", "pot"] and main.town.bread_left > 0 and main.board.hearts.get(133) == 5 and main.farm.hearts == main.board.hearts and not main.board.notes.is_empty(), "all of it is there when you come back")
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
	await stand(KINDLE.HOME + Vector2(0, 40))
	say_over()
	await shot("80-place")
	await press(JOY_BUTTON_A)
	check(main.home.stage == 0 and main.caption().contains("40 sticks"), "a tent isn't free: " + main.caption())
	camp.bag = {"stick": 50, "oran": 4}
	await press(JOY_BUTTON_A)
	check(camp.searching == "home", "with 40 sticks you build it")
	let_pass(8.2)
	check(main.home.stage == 1 and camp.count("stick") == 10, "the tent stands")
	say_over()
	await shot("81-tent")
	# Table and chest.
	await stand(KINDLE.CHEST + Vector2(-2, 24))
	await press(JOY_BUTTON_A)
	check(menu.open == "chest", "the chest opens")
	await press(JOY_BUTTON_RIGHT_SHOULDER)
	await press(JOY_BUTTON_A)
	check(main.home.chest == {"oran": 4} and camp.count("oran") == 0, "berries go in")
	await shot("82-chest")
	await press(JOY_BUTTON_B)
	await stand(KINDLE.TABLE + Vector2(4, 24))
	await press(JOY_BUTTON_A)
	check(menu.open == "bag" and menu.at_camp, "you craft at the table")
	await press(JOY_BUTTON_B)
	# Sleep.
	await stand(KINDLE.HOME + Vector2(0, 30))
	check(main.doings()[0].id == "sleep", "you can sleep")
	await press(JOY_BUTTON_A)
	var dark := 0.0
	for i in 600:
		await get_tree().process_frame
		dark = maxf(dark, main.blackout())
		if main.asleep < 0:
			break
	check(dark == 1.0 and main.asleep < 0 and main.sky.hour() >= 7 and main.sky.hour() < 7.5 and main.sky.day() == 2, "you sleep until " + main.sky.words())
	await shot("83-morning")
	camp.bag = {"plank": 60, "stone": 500}
	main.home.build(camp)
	await shot("84-wood")
	main.home.build(camp)
	await shot("85-stone")
	# All through the day, at the same place.
	for hour: Array in [[6, "dawn"], [12, "noon"], [19, "dusk"], [23, "night"]]:
		main.sky.hours = 24 + hour[0]
		await stand(Vector2(800, 600))
		say_over()
		await shot("86-" + hour[1])
	# The mountain.
	while not land.in_way("mine").is_empty():
		view.fell(land.in_way("mine")[0])
		land.fell(land.in_way("mine")[0])
	main.sky.hours = 24 + 15
	await stand(KINDLE.road_line("mine")[10])
	check(main.doings()[0].id == "burn", "the road to the mountain can be burned")
	land.burn("mine")
	await frames(120)
	await stand(Vector2(740, 205))
	say_over()
	await shot("87-mountain")
	await press(JOY_BUTTON_A)
	check(menu.open == "mine", "the rock face opens the miners")
	for i in 3:
		menu.cursor = main.mine.hands.size()
		await press(JOY_BUTTON_A)
	check(main.mine.numbers() == [190, 390, 511], "three go to work, got %s" % [main.mine.numbers()])
	await shot("88-miners")
	await press(JOY_BUTTON_B)
	main.mine.strikes = 60
	await shot("89-mining")
	main.mine.strikes = 99
	main.mine.hands[0].time = 59.95
	main.mine.dice.seed = 1
	while main.mine.strikes < 100:
		main.mine.hands[0].time = 59.95
		let_pass(0.1)
	check(main.caption().contains("crack"), "it cracks: " + main.caption())
	check(main.skills[1].level > 1, "and you learn to mine")
	main.mine.stones = 73
	await stand(KINDLE.STONE_CRATE + Vector2(-16, 18))
	say_over()
	await shot("89b-stone-crate")
	var stones_had: int = camp.count("stone")
	await press(JOY_BUTTON_A)
	check(main.mine.stones == 0 and camp.count("stone") == stones_had + 73, "A empties the crate: " + main.caption())
	await stand(KINDLE.STONE_CRATE + Vector2(-16, 18))
	await shot("89c-empty-crate")
	await stand(Vector2(KINDLE.MINE_X, KINDLE.cliff(KINDLE.MINE_X) + 24))
	say_over()
	await shot("90-crack")
	check(main.doings()[0].id == "crack", "you can touch it")
	await press(JOY_BUTTON_A)
	check(main.state == main.Mode.CAVE, "the cutscene starts")
	for one: Array in [[0, 2.5, "touch"], [1, 2.4, "shake"], [1, 4.0, "falls"], [1, 5.9, "dust"], [2, 3.0, "deep"], [2, 9.5, "eyes"]]:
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
	await frames(130)
	await stand(stump.at + Vector2(0, 85))
	await shot("92c-gone")
	land.stumps[KINDLE.key(stump)] = 960.0
	await frames(110)
	await shot("92d-grows")
	await frames(130)
	check(not KINDLE.is_felled(stump) and view._trees[KINDLE.key(stump)].node.visible, "and it stands again")
	await shot("92e-back")
	# Who comes to look.
	land.made = true
	land.house = true
	land.roads = ["mine", "farm", "door", "lane"]
	for id: String in ["farm", "area", "lane"]:
		while not land.in_way(id).is_empty():
			view.fell(land.in_way(id)[0])
			land.fell(land.in_way(id)[0])
	for i in 16:
		land.plant(i, "wheat" if i < 8 else ["oran", "cheri", "lum"][i % 3])
		land.plots[i].stage = 2 if i < 8 else 3
	land.flowers = range(10)
	land.version += 1
	main.wilds[0].appear(165)
	main.wilds[1].appear(52)
	main.wilds[2].appear(95)
	main.wilds[3]._flowers = [1, 2, 4]
	main.wilds[3].appear(415)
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
