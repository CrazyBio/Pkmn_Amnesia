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
	for level: float in [1.0, view.BRIGHTNESS]:
		view._dark.material.set_shader_parameter("brightness", level)
		await frames(2)
		await RenderingServer.frame_post_draw
		var picture: Image = main.top_viewport.get_texture().get_image()
		picture.shrink_x2()
		var sum := 0.0
		for y in range(0, picture.get_height(), 4):
			for x in range(0, picture.get_width(), 4):
				sum += picture.get_pixel(x, y).get_luminance()
		light.append(sum)
	print("the picture has %.0f%% of its old brightness" % (light[1] / light[0] * 100))
	check(absf(light[1] / light[0] - 0.5) < 0.12, "half as bright as it was")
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
	check(camp.count("log") >= 5 and camp.count("log") <= 10 and land.in_way("farm").size() == stood - 1, "it falls: " + main.caption())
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
	await stand(KINDLE.road_line("farm")[8])
	check(main.doings()[0].id == "burn", "the road can be burned")
	await touch(button)
	let_pass(2.4)
	await shot("54-burning")
	let_pass(2.7)
	check("farm" in land.roads, "the road is there")
	await frames(110)
	await shot("55-road")
	await stand(Vector2(1087, 905))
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
	# Planting, watering, the scarecrow.
	camp.bag = {"oran": 9, "lum": 9, "cheri": 9, "oran_seed": 4, "cheri_seed": 4, "lum_seed": 4, "stick": 60, "log": 30, "scarecrow": 1, "flower": 3}
	await stand(FARM.BEDS[7] + Vector2(0, 18))
	await press(JOY_BUTTON_A)
	check(land.scarecrow, "A puts up the scarecrow")
	await press(JOY_BUTTON_A)
	if menu.open == "bag":
		await shot("59-plant")
		await press(JOY_BUTTON_A)
	else:
		check(false, "the bag opens to choose a berry")
	check(land.plots[7].what == "oran", "a berry is planted")
	await press(JOY_BUTTON_A)
	check(land.plots[7].wet, "Squirtle waters it")
	# Wheat.
	camp.add("wheat_seed", 1)
	await stand(FARM.BEDS[6] + Vector2(0, 18))
	await press(JOY_BUTTON_A)
	check(menu.open == "bag" and main.menu_entries().has("wheat_seed"), "wheat seeds can be chosen")
	await shot("59b-plant-wheat")
	menu.cursor = main.menu_entries().find("wheat_seed")
	await press(JOY_BUTTON_A)
	check(land.plots[6].what == "wheat" and camp.count("wheat_seed") == 0, "wheat is sown")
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
	for i in 14:
		if land.plots[i].what == "":
			land.plant(i, ["oran", "cheri", "lum"][i % 3])
			land.plots[i].stage = i % 3 if i < 8 else i % 4
	for i in 3:
		land.plots[4 + i] = {"what": "wheat", "stage": i, "wet": false, "time": 0.0}
	for i in [0, 2, 3, 5, 7, 8]:
		land.put_flower(i, camp)
	land.crate = {"oran": 5, "lum": 2}
	main.save.friends.append(1)
	if land.hands.size() < 2:
		land.assign(land.hands.size() + FARM.eligible(main.party()).find(1), main.party())
	await stand(Vector2(1110, 930))
	say_over()
	let_pass(1.5)
	await shot("62-farm")
	await stand(Vector2(1180, 1012))
	await shot("63-lane")
	await stand(FARM.CRATE + Vector2(4, 20))
	await press(JOY_BUTTON_A)
	check(menu.open == "crate", "the crate opens")
	await shot("64-crate")
	var had: int = land.crate.oran
	var bag_had: int = camp.count("oran")
	await press(JOY_BUTTON_A)
	check(camp.count("oran") == bag_had + had and land.crate.oran == 0, "and gives its berries")
	await press(JOY_BUTTON_B)
	# Torches.
	await stand(Vector2(1000, 566))
	say_over()
	await shot("66-dark-road")
	await press(JOY_BUTTON_B)
	while main.menu_entries()[menu.cursor] != "torch_main":
		await press(JOY_BUTTON_DPAD_RIGHT)
	camp.bag = {"stick": 500, "log": 100}
	await press(JOY_BUTTON_A)
	check(land.torches == {"main": 1} and camp.count("stick") == 495 and camp.count("log") == 99, "a metre of light: " + menu.note)
	await shot("67-torch-menu")
	for id: String in ["main", "farm", "lane"]:
		while land.torches.get(id, 0) < FARM.torch_spots(id).size():
			land.put_torch(id, camp)
	await press(JOY_BUTTON_B)
	await shot("68-main-road")
	await stand(Vector2(1030, 755))
	await shot("69-farm-road")
	await stand(Vector2(1160, 1012))
	await shot("70-lane")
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
