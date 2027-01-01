extends DualScene
## The opening, start to finish: title, cutscene, name, Kindle Hollow. Holds the state and handles input.
## The two views read from here and draw.

const STORY := preload("res://game/story.gd")
const NAMING := preload("res://game/name_entry.gd")
const KINDLE := preload("res://game/kindle.gd")
const FRIEND := preload("res://game/friend.gd")
const CAMP := preload("res://game/camp.gd")
const LURE := preload("res://game/lure.gd")
const BIRDS := preload("res://game/birds.gd")
const MENU := preload("res://game/menu.gd")
const FARM := preload("res://game/farm.gd")
const SKILLS := preload("res://game/skills.gd")
const SKY := preload("res://game/sky.gd")
const HOME := preload("res://game/home.gd")
const MINE := preload("res://game/mine.gd")
const WILD := preload("res://game/wild.gd")
const CAVE := preload("res://game/cave.gd")
const TOWN := preload("res://game/town.gd")
const BOARD := preload("res://game/board.gd")
const BENCH := preload("res://game/bench.gd")
const EVEN_TIME := preload("res://game/even_time.gd")
const SAVE := preload("res://game/save.gd")
const WALKER := preload("res://game/walker.gd")
const PACKS := preload("res://shell/packs.gd")

enum Mode { TITLE, PLAY, NAME, NAMED, HOLLOW, CHECK, CAVE }

const FALLING_ASLEEP := 1.2 # seconds; waking up takes as long
const DIRECTIONS := {"move_up": Vector2.UP, "move_down": Vector2.DOWN, "move_left": Vector2.LEFT, "move_right": Vector2.RIGHT}

var state: Mode = Mode.TITLE
var story := STORY.new()
var naming := NAMING.new()
var hollow := KINDLE.new()
var friend := FRIEND.new()
var save: Dictionary
var save_path := SAVE.FILE
var camp := CAMP.new()
var birds := BIRDS.new()
var lures: Array[LURE] = [] # one for each bowl
var farm := FARM.new()
var skills: Array[SKILLS] = [] # harvesting and mining
var sky := SKY.new()
var home := HOME.new()
var mine := MINE.new()
var wilds: Array[WILD] = [] # bugs, normal ones, rock and ground ones
var cave := CAVE.new()
var town := TOWN.new() # the notice board and the pot, and what a meal does
var board := BOARD.new() # the notes, and who likes you how much
var asleep := -1.0 # seconds since you lay down, or -1
var menu_box := MENU.new() # the Bag and Party overlays
var now := 0.0
var mode_time := 0.0
var menu := 0

var _sleep_left := 0.0 # seconds of the world that still go by
var _said := ""
var _then := "" # to say when that is over
var _time := EVEN_TIME.new()
var _clock := 0 # when the last frame began, in microseconds
var _unsaved := 0.0 # seconds since something changed on the farm that isn't in the save yet
var _said_for := 0.0
var _saving := -1 # the task that is writing the save, if any
var _save_again := false
var _alive_for := 0.0
var _confirmed := false
var _typed_on_frame := -1

@onready var top: Control = %TopView
@onready var bottom: Control = %BottomView
@onready var sound: Node = %Sound


func _ready() -> void:
	save = SAVE.read()
	top.game = self
	bottom.game = self
	super._ready()
	if BENCH.watching():
		add_child(BENCH.Watcher.new(self))
	elif BENCH.wanted():
		var bench := BENCH.new()
		bench.game = self
		add_child(bench)


func _process(delta: float) -> void:
	# Godot's own delta now and then says 33 ms for a frame that took 17, and you would hop two steps at once.
	var clock := Time.get_ticks_usec()
	if _clock > 0:
		delta = (clock - _clock) / 1000000.0
	_clock = clock
	delta = minf(_time.even(delta, DisplayServer.screen_get_refresh_rate()), 0.05)
	now += delta
	mode_time += delta
	_alive_for += delta
	if not _confirmed and _alive_for > 3.0:
		_confirmed = true
		PACKS.confirm() # this content version works, keep it
	match state:
		Mode.TITLE, Mode.CHECK:
			_menu_input()
		Mode.PLAY:
			story.step(delta)
			if Input.is_action_just_pressed("act"):
				story.next_line()
			elif Input.is_action_just_pressed("skip"):
				story.skip_to_name()
			if story.wants_name():
				_go(Mode.NAME)
		Mode.NAME:
			_name_input()
		Mode.NAMED:
			if mode_time > 3.5:
				enter_hollow()
		Mode.HOLLOW:
			if menu_box.open != "":
				_overlay_input()
			elif asleep < 0:
				_hollow_input()
			_sleep(delta)
			live(delta, Vector2.ZERO if menu_box.open != "" or asleep >= 0 else Input.get_vector("move_left", "move_right", "move_up", "move_down", 0.3))
		Mode.CAVE:
			cave.step(delta)
			if cave.key() == "crumble" and hollow.at.y < KINDLE.cliff(KINDLE.MINE_X) + 80 and cave.t > 0.8: # get away from there
				hollow.goal = Vector2(KINDLE.MINE_X + 6, KINDLE.cliff(KINDLE.MINE_X) + 88)
			hollow.walk(Vector2.ZERO, delta)
			if hollow.goal == null:
				hollow.heading = Vector2.UP
			if Input.is_action_just_pressed("act"):
				cave.next_line()
			elif Input.is_action_just_pressed("skip"):
				cave.index = CAVE.CAVE.size() - 1
				cave.t = 99.0
			if cave.over():
				_go(Mode.HOLLOW)
	top.step(delta)
	sound.step(self)
	# In the hollow the bottom screen only draws when camp_view.gd asks for it.
	var often := Redraw.ON_CHANGE if state == Mode.HOLLOW else Redraw.ALWAYS
	if bottom_redraw != often:
		set_redraw(Screen.BOTTOM, often)
	if _saving >= 0 and WorkerThreadPool.is_task_completed(_saving):
		settle()
		if _save_again:
			keep()


func _go(next: Mode) -> void:
	state = next
	mode_time = 0.0


func _menu_input() -> void:
	var items := menu_items()
	if Input.is_action_just_pressed("move_down"):
		menu = posmod(menu + 1, items.size())
	elif Input.is_action_just_pressed("move_up"):
		menu = posmod(menu - 1, items.size())
	elif Input.is_action_just_pressed("act"):
		items[mini(menu, items.size() - 1)].call.call()


## Buttons for the title and the screen test: [{label, call}].
func menu_items() -> Array[Dictionary]:
	if state == Mode.CHECK:
		var out: Array[Dictionary] = [{"label": "Swap screens", "call": Screens.swap}]
		if Screens.mode == Screens.Mode.ANDROID:
			out.append({"label": "Change how it's sent", "call": change_transport})
		out.append({"label": "Back", "call": _to_title})
		return out
	var items: Array[Dictionary] = []
	if save.name != "":
		items.append({"label": "Return to Kindle Hollow", "call": resume})
	items.append({"label": "Wake up", "call": start})
	items.append({"label": "Screen test", "call": _to_check})
	return items


func _name_input() -> void:
	if _typed_on_frame == Engine.get_process_frames():
		return # W, A, S and D are letters here, not directions
	for action: String in DIRECTIONS:
		if Input.is_action_just_pressed(action):
			naming.move(DIRECTIONS[action])
	if Input.is_action_just_pressed("act"):
		if naming.show_cursor:
			press_key(naming.keys[naming.cursor].id)
		else:
			naming.move(Vector2.RIGHT)
	elif Input.is_action_just_pressed("back"):
		press_key("del")
	elif Input.is_action_just_pressed("skip"):
		press_key("ok")


func _input(event: InputEvent) -> void:
	if event is not InputEventJoypadMotion: # hundreds a second, and each would have both screens drawn again
		super._input(event)
	# Godot answers every direction by looking through all nodes for a button to move the focus to. In this forest that
	# took the Thor 300 ms a press. Nothing here has focus: the game asks Input, so these events end here.
	if (event is InputEventJoypadMotion or event is InputEventJoypadButton or event is InputEventKey) and not event.is_action("swap_screens") and not event.is_action("home"):
		get_viewport().set_input_as_handled()
	if state != Mode.NAME or not (event is InputEventKey and event.pressed):
		return
	if event.keycode in [KEY_ENTER, KEY_KP_ENTER] and not naming.show_cursor:
		_typed_on_frame = Engine.get_process_frames()
		press_key("ok")
	elif event.unicode > 31:
		_typed_on_frame = Engine.get_process_frames()
		var letter := char(event.unicode)
		if letter.to_upper() in NAMING.LETTERS + " " or (letter.to_upper() != letter.to_lower() and top.BOLD.has_char(event.unicode)):
			naming.show_cursor = false
			press_key(letter)


# --- Called by buttons and touch ---

func start() -> void:
	story = STORY.new()
	naming = NAMING.new()
	_go(Mode.PLAY)


func resume() -> void:
	naming.text = save.name
	enter_hollow()


func press_key(id: String) -> void:
	if naming.press(id):
		_go(Mode.NAMED)
		sound.bell()


func enter_hollow() -> void:
	if save.name != naming.text:
		save.merge(SAVE.fresh(), true)
	save.name = naming.text
	camp = CAMP.new()
	camp.load_from(save)
	hollow = KINDLE.new()
	friend = FRIEND.new()
	lures = []
	for i in KINDLE.BOWLS.size():
		lures.append(LURE.new())
		lures[i].which = i
	farm = FARM.new()
	farm.load_from(save)
	birds = BIRDS.new()
	birds.built = save.birdhouse
	KINDLE.birdhouse = birds.built
	sky = SKY.new()
	sky.hours = save.hours
	home = HOME.new()
	home.load_from(save)
	mine = MINE.new()
	mine.load_from(save)
	town = TOWN.new()
	town.load_from(save)
	board = BOARD.new()
	board.load_from(save)
	for who: RefCounted in [farm, mine, birds]:
		who.hearts = board.hearts
		who.hurry = town.hurry()
	wilds = []
	for kind: String in WILD.KINDS:
		wilds.append(WILD.make(kind))
	asleep = -1.0
	skills = []
	for kind: String in SKILLS.KINDS:
		skills.append(SKILLS.make(kind))
		skills[-1].load_from(save)
	_use_skills()
	menu_box = MENU.new()
	_said = ""
	_then = ""
	keep()
	if FRIEND.EEVEE in save.friends:
		friend.join(hollow.at)
	top.enter_hollow()
	for dex: int in save.friends + LURE.COMERS.oran + LURE.COMERS.cheri + LURE.COMERS.lum + LURE.COMERS.wheat + LURE.COMERS.stew + WILD.KINDS.bug + WILD.KINDS.normal + WILD.KINDS.rock + WILD.KINDS.bee + [FRIEND.EEVEE]:
		WALKER.prepare(dex)
	_go(Mode.HOLLOW)


func keep() -> void:
	_unsaved = 0.0
	camp.store_in(save)
	farm.store_in(save)
	save.birdhouse = birds.built
	for skill in skills:
		skill.store_in(save)
	home.store_in(save)
	mine.store_in(save)
	town.store_in(save)
	board.store_in(save)
	save.hours = sky.hours
	# Writing a file can take longer than a frame, so that happens next to the game.
	_save_again = _saving >= 0
	if not _save_again:
		_saving = WorkerThreadPool.add_task(SAVE.write.bind(save.duplicate(true), save_path))


## Waits until the save is on disk.
func settle() -> void:
	if _saving >= 0:
		WorkerThreadPool.wait_for_task_completion(_saving)
		_saving = -1


## The same, with the last changes in it.
func finish_saving() -> void:
	settle()
	if _save_again:
		keep()
		settle()


func _exit_tree() -> void:
	finish_saving()


func _joins(dex: int) -> void:
	save.friends.append(dex)
	keep()
	sound.bell()


# --- Life in Kindle Hollow ---

## One moment of the world, which goes on while an overlay is open.
func live(delta: float, stick: Vector2) -> void:
	_said_for -= delta
	if _said_for <= 0 and _then != "":
		say(_then, 4)
		_then = ""
	sky.step(delta)
	hollow.walk(stick, delta)
	if hollow.snapped:
		sound.snap()
	camp.helpers = {"woods": FARM.how_many(party(), LURE.COMERS.lum), "river": FARM.how_many(party(), LURE.COMERS.oran)}
	var before := camp.bag.hash()
	say(camp.step(delta, hollow.walking))
	if camp.finished != "":
		_finish(camp.finished)
	if camp.bag.hash() != before:
		keep()
	_work_goes_on(delta)
	# Growing changes little by little, so that is saved now and then instead of in the middle of every step.
	if _unsaved > 0:
		_unsaved += delta
		if _unsaved > 10:
			keep()
	for wild in wilds:
		match wild.step(delta, farm, mine.open, camp, hollow.at, everyone()):
			"came":
				say(WILD.WORDS[wild.kind], 5)
			"caught":
				_joins(wild.dex)
				say(LURE.NAMES[wild.dex] + " trusts you. It joins your party.", 5)
			"left":
				say(LURE.NAMES[wild.dex] + " eats and wanders off.")
	if friend.step(delta, hollow.at, hollow.walking):
		_joins(FRIEND.EEVEE)
	for lure in lures:
		var known := everyone()
		for other in lures: # nor one that is at the other bowl right now
			if other != lure and other.phase != LURE.Phase.NONE:
				known.append(other.dex)
		var meal := lure.step(delta, camp, hollow.at, known)
		if meal != "":
			sound.snap(3) # several at once: someone was here
			if meal == "caught":
				_joins(lure.dex)
				say(LURE.NAMES[lure.dex] + " trusts you. It joins your party.", 5)
			else:
				keep()


## What goes on by itself: growing, scouting and mining, also while you sleep.
func _work_goes_on(delta: float) -> void:
	var looked := farm.version
	farm.bees = FARM.COMBEE in everyone()
	say(farm.step(delta, hollow.at), 5)
	var brought := birds.step(delta, party(), camp)
	say(brought)
	var mined := mine.step(delta)
	if mined != "" and (_said_for <= 0 or mine.cracked()):
		say(mined, 6 if mine.strikes == MINE.CRACKS_AT else 3)
	if town.step(delta):
		_then = "The bread is finished. Everyone works at their own pace again."
	for who: RefCounted in [farm, mine, birds]:
		who.hurry = town.hurry()
	if "board" in town.built and board.due(sky.hours) and menu_box.open != "board" and board.write(sky.hours, everyone(), _what_there_is()):
		_then = "There are new notes on the board."
		_unsaved += 0.01
	if farm.version != looked or brought != "" or mined != "":
		_unsaved += 0.01 # soon enough
	_learn()


## What the ones who write on the board know about the hollow.
func _what_there_is() -> Dictionary:
	var places := ["river"]
	if birds.built:
		places.append("birdhouse")
	if farm.house:
		places.append("house")
	if "mine" in farm.roads:
		places.append("mountain")
	return {"wheat": farm.house and "lane" in farm.roads, "pot": "pot" in town.built, "places": places, "torches": farm.lit()}


## Turns what everyone found and harvested into experience.
func _learn() -> void:
	for who: RefCounted in [camp, farm, birds, mine]:
		for what: String in who.earned:
			for skill in skills:
				if skill.earn(what):
					_level_up(skill)
		who.earned.clear()


func _level_up(skill: SKILLS) -> void:
	_use_skills()
	sound.bell()
	_then = "%s is level %d now." % [SKILLS.KINDS[skill.kind].name, skill.level]


func _use_skills() -> void:
	camp.faster = skills[0].faster()
	camp.double_chance = skills[0].double_chance()
	farm.double_chance = skills[0].double_chance()
	camp.double_stones = skills[1].double_chance()
	mine.faster = skills[1].faster()
	mine.double_chance = skills[1].double_chance()


## While the picture is dark, the time you sleep goes by a second at a time, a part of it in every frame.
func _sleep(delta: float) -> void:
	if asleep < 0:
		return
	asleep += delta
	if asleep < FALLING_ASLEEP:
		return
	if _sleep_left > 0:
		asleep = FALLING_ASLEEP
		for i in 12:
			var part := minf(_sleep_left, 1.0)
			_sleep_left -= part
			sky.step(part)
			camp.step(part, false)
			_work_goes_on(part)
			if _sleep_left <= 0:
				sky.hours = roundf(sky.hours * 2) / 2
				keep()
				say("You slept. It is %s." % sky.words(), 5)
				break
	elif asleep > FALLING_ASLEEP * 2:
		asleep = -1.0


func everyone() -> Array:
	return farm.everyone(party()) + mine.numbers()


func say(text: String, seconds := 3.5) -> void:
	if text != "":
		_said = text
		_said_for = seconds


func party() -> Array:
	return save.friends


func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_WM_CLOSE_REQUEST] and state == Mode.HOLLOW:
		if _unsaved > 0:
			keep()
		finish_saving()


## What A can do here, best first. Each is {id, label}. What you can't do yet comes last, so it never hides a search.
func doings() -> Array:
	var first := camp.action(hollow.at, friend.wants_berries())
	if first.get("id", "") == "wait":
		return [first]
	var out := []
	var not_yet := []
	var wants: Array = wilds.filter(func(wild: WILD) -> bool: return wild.can_feed(hollow.at)).map(func(wild: WILD) -> Dictionary: return {"id": "wild", "label": "Feed " + LURE.NAMES[wild.dex], "wild": wild})
	if not camp.any_food():
		not_yet = wants
		wants = []
	for what: Dictionary in home.actions(hollow.at, camp) + mine.actions(hollow.at, farm.roads):
		(out if _can(what) else not_yet).append(what)
	for what: Dictionary in farm.actions(hollow.at, camp, party()):
		(out if _can(what) else not_yet).append(what)
	if not first.is_empty():
		if first.id == "search":
			out.append(first)
		else:
			out.push_front(first)
	return wants + town.actions(hollow.at) + out + farm.torch_action(hollow.at) + not_yet


func _can(what: Dictionary) -> bool:
	match what.id:
		"burn":
			return FARM.one_of(party(), LURE.COMERS.cheri)
		"water":
			return FARM.one_of(party(), LURE.COMERS.oran)
		"raise":
			return farm.house_needs(camp, party()) == ""
		"plant":
			return _has_seeds(what.plot)
		"home":
			return home.needs(camp, hollow.at) == ""
	return true


func _has_seeds(plot: int) -> bool:
	return (CAMP.SEEDS if FARM.is_tree(plot) else ["wheat_seed"]).any(func(id: String) -> bool: return camp.count(id) > 0)


## The tree that X cuts down: {id, label, tree}, or empty.
func cutting() -> Dictionary:
	var tree := CAMP.tree_at(hollow.at)
	if camp.searching not in [""] + CAMP.SEARCHES or tree.is_empty() or not FARM.one_of(party(), LURE.COMERS.lum):
		return {}
	return {"id": "cut", "label": "Cut down", "tree": tree}


func cut() -> void:
	var what := cutting()
	if not what.is_empty():
		_work("cut", what.tree)
	elif camp.searching in [""] + CAMP.SEARCHES and not CAMP.tree_at(hollow.at).is_empty():
		say("You need a grass Pokémon in your party to cut a tree.")


## One button for each thing: A acts, X cuts, Y is the bag, B builds, Start is the party.
func _hollow_input() -> void:
	if Input.is_action_just_pressed("act"):
		act()
	elif Input.is_action_just_pressed("cut"):
		cut()
	elif Input.is_action_just_pressed("bag"):
		open_bag()
	elif Input.is_action_just_pressed("build"):
		open_build()
	elif Input.is_action_just_pressed("party"):
		open_party()
	elif Input.is_action_just_pressed("next_tab"):
		open_skills()


func act() -> void:
	var all := doings()
	var what: Dictionary = all[0] if not all.is_empty() else {}
	match what.get("id", ""):
		"wild":
			if not camp.any_food():
				say("It looks hungry. You have no berries or wheat with you.", 5)
				return
			camp.add(camp.any_berry() if camp.any_berry() != "" else "wheat", -1)
			what.wild.feed(hollow.at)
		"home":
			var short := home.needs(camp, hollow.at)
			if short == "":
				_work("home")
			else:
				say(short, 5)
			return
		"sleep":
			hollow.goal = null
			asleep = 0.0
			_sleep_left = sky.sleep_for() * SKY.HOUR
			return
		"crack":
			hollow.goal = null
			mine.open = true
			cave = CAVE.new()
			keep()
			_go(Mode.CAVE)
			return
		"cave":
			say("It goes down into the dark. The way in to the dungeons will open here.", 5)
			return
		"stones":
			say(mine.take(camp))
		"take":
			say(farm.take_torch(what.torch, camp))
		"burn":
			if FARM.one_of(party(), LURE.COMERS.cheri):
				_work("burn", what.road)
			else:
				say("You need a fire Pokémon in your party to burn a path.")
			return
		"raise":
			var needs := farm.house_needs(camp, party())
			if needs == "":
				_work("build")
			else:
				say(needs, 5)
			return
		"confirm":
			open_build()
			menu_box.cursor = farm.projects().find("area")
			return
		"house", "crate", "mine", "chest", "board", "pot":
			hollow.goal = null
			menu_box.show(what.id)
			return
		"plant":
			if not _has_seeds(what.plot):
				say("A berry tree grows from berry seeds. You sometimes find one when you pick berries." if FARM.is_tree(what.plot) else "You need wheat seeds. Search for them in the deep woods.", 5)
			else:
				open_bag(false)
				menu_box.plot = what.plot
				menu_box.note = "Choose which seeds to plant."
			return
		"water":
			if FARM.one_of(party(), LURE.COMERS.oran):
				farm.water(what.plot)
			else:
				say("You need a water Pokémon in your party.")
				return
		"reap":
			var got := farm.reap(what.plot)
			for id: String in got:
				camp.add(id, got[id])
			say("You harvest %s." % " and ".join(got.keys().map(func(id: String) -> String: return "%d %s" % [got[id], CAMP.ITEMS[id].name])))
		"scarecrow":
			say(farm.put_scarecrow(camp), 5)
		"flower":
			say(farm.put_flower(what.spot, camp), 5)
		"more":
			say(camp.fill(camp.bowls[what.bowl].food, what.bowl))
		"bag":
			open_bag(true)
		"fill":
			open_bag(true)
			menu_box.note = "Choose something for the bowl."
		"place":
			say(camp.place_bowl())
		"feed":
			camp.add(camp.any_berry(), -1)
			friend.feed(hollow.at)
		"stick":
			say(camp.add_stick())
		"pick":
			say(camp.pick(what.bush))
		"search":
			hollow.goal = null
			camp.search(what.where)
			return
		_:
			return
	keep()


func _work(kind: String, on: Variant = null) -> void:
	hollow.goal = null
	camp.search(kind, on)


func _finish(kind: String) -> void:
	match kind:
		"cut":
			var logs := camp.dice.randi_range(CAMP.LOGS_FROM, CAMP.LOGS_TO)
			farm.fell(camp.target)
			top._hollow.fell(camp.target)
			var sticks := ceili(logs * CAMP.STICKS_PER_LOG)
			camp.add("log", logs)
			camp.add("stick", sticks)
			camp.earned.append("tree")
			var left := farm.in_way(farm.plan).size()
			say("%d logs and %d sticks.%s" % [logs, sticks, "" if farm.plan == "" else " %d trees still in the way." % left if left > 0 else " Nothing is in the way any more."], 4.5)
		"burn":
			farm.burn(camp.target)
			say("The grass is gone. A new road.", 4.5)
		"build":
			farm.raise_house(camp)
			sound.bell()
			say("The farmhouse stands. Send grass and water Pokémon to work in it.", 6)
		"cook":
			say(camp.craft(camp.target)[1], 5)
			sound.bell()
		"home":
			home.build(camp)
			hollow.at = KINDLE.keep_off(hollow.at)
			sound.bell()
			say(["Your tent stands. The bag has moved here, beside a crafting table and a chest.", "A real house, with a door that shuts.", "A house of stone. It will stand for a long time."][home.stage - 1], 6)
	keep()


func open_build() -> void:
	hollow.goal = null
	menu_box.show("build")


func open_bag(by_fire := hollow.at.distance_to(KINDLE.bench()) < CAMP.BAG_REACH) -> void:
	hollow.goal = null
	menu_box.show_bag(by_fire)


func open_skills() -> void:
	hollow.goal = null
	menu_box.show("skills")


func open_party() -> void:
	hollow.goal = null
	menu_box.show("party")


func menu_entries() -> Array:
	if menu_box.open == "board":
		return board.notes.map(func(n: Dictionary) -> int: return n.dex)
	var out := menu_box.entries(camp, party(), farm, home.chest, mine)
	if menu_box.open == "build" and not birds.built:
		out.append("birdhouse")
	if menu_box.open == "build" and not home.finished():
		out.append("home")
	if menu_box.open == "build":
		out.append_array(town.to_build())
	return out


func _overlay_input() -> void:
	for action: String in DIRECTIONS:
		if Input.is_action_just_pressed(action):
			menu_box.move(DIRECTIONS[action], menu_entries().size())
	if Input.is_action_just_pressed("back"):
		menu_box.close()
	elif Input.is_action_just_pressed("bag"): # the button that opened it also closes it
		if menu_box.open == "bag":
			menu_box.close()
		else:
			open_bag()
	elif Input.is_action_just_pressed("party"):
		if menu_box.open == "party":
			menu_box.close()
		else:
			open_party()
	elif Input.is_action_just_pressed("prev_tab"):
		menu_box.turn(-1)
	elif Input.is_action_just_pressed("next_tab"):
		menu_box.turn(1)
	elif Input.is_action_just_pressed("act"):
		if menu_box.on_tabs:
			menu_box.on_tabs = false
		else:
			use_chosen()


func tap_menu(at: Vector2) -> void:
	var hit := menu_box.hit(at, menu_entries().size())
	match hit[0]:
		"close":
			menu_box.close()
		"tab":
			var plot := menu_box.plot
			menu_box.turn(hit[1] - menu_box.tab)
			menu_box.plot = plot
		"use":
			use_chosen()
		"cell":
			menu_box.on_tabs = false
			menu_box.note = ""
			menu_box.cursor = hit[1]


func use_chosen() -> void:
	var entries := menu_entries()
	if menu_box.open == "party" or entries.is_empty():
		return
	var result: Array = _choose(entries[menu_box.cursor])
	menu_box.note = result[1]
	if result[0]:
		keep()
	menu_box.keep_in(menu_entries().size())


## Does what the button in the overlay says. Returns [did it work, what to say].
func _choose(entry: Variant) -> Array:
	if menu_box.open == "board":
		var note := board.notes[menu_box.cursor]
		var given := board.hand_in(menu_box.cursor, camp, farm.lit())
		if given[0]:
			sound.bell()
			for skill in skills:
				if skill.kind == note.pay and skill.gain(note.much):
					_level_up(skill)
		return given
	if entry is int and menu_box.open == "mine":
		return mine.assign(menu_box.cursor, party())
	if entry is int:
		return farm.assign(menu_box.cursor, party())
	var id: String = entry
	if id.begins_with("make_"):
		var what := id.trim_prefix("make_")
		if menu_box.open != "pot":
			return camp.craft(what)
		if not camp.can_make(what):
			return [false, "Not enough. " + CAMP.MEALS[what].text]
		menu_box.close()
		_work("cook", what)
		return [false, ""]
	match menu_box.open:
		"build":
			if id == "birdhouse":
				var missing := birds.needs(camp, everyone(), hollow.at)
				if missing != "":
					return [false, missing]
				birds.build(camp)
				KINDLE.birdhouse = true
				hollow.at = KINDLE.keep_off(hollow.at)
				sound.bell()
				menu_box.close()
				say("The birdhouse stands. Birds in your party fly out from it now.", 6)
				return [true, ""]
			if id == "area" and farm.area_ready():
				var made := farm.confirm_area()
				menu_box.close()
				say(made[1], 6)
				return made
			if TOWN.BUILDINGS.has(id):
				var lacks := town.needs(id, camp, hollow.at, farm.lit())
				if lacks != "":
					return [false, lacks]
				town.build(id, camp)
				hollow.at = KINDLE.keep_off(hollow.at)
				sound.bell()
				menu_box.close()
				say(TOWN.BUILDINGS[id].stands, 6)
				return [true, ""]
			if id == "house":
				return [false, "Stand by the pegs on the farm and build it there."]
			if id.begins_with("pave_"):
				var laid := farm.pave(id.trim_prefix("pave_"), camp)
				if laid[0]:
					sound.bell()
				return laid
			if id == "home":
				var short := home.needs(camp, hollow.at)
				if short != "":
					return [false, short]
				menu_box.close()
				_work("home")
				return [false, ""]
			farm.point_out(id)
			return [true, ""]
		"house":
			return farm.dig(camp, party())
		"chest":
			var out: bool = menu_box.tab == 0
			return [true, "%d %s %s." % [home.move(id, camp, out), CAMP.ITEMS[id].name, "into your bag" if out else "into the chest"]]
		"crate": # all of one kind at once
			var taking: bool = menu_box.tab == 0
			var amount: int = farm.crate.get(id, 0) if taking else camp.count(id)
			camp.add(id, amount if taking else -amount)
			farm.crate[id] = farm.crate.get(id, 0) + (-amount if taking else amount)
			farm.version += 1
			return [true, "%d %s %s." % [amount, CAMP.ITEMS[id].name, "into your bag" if taking else "into the crate"]]
	if menu_box.plot >= 0:
		camp.add(id, -1)
		farm.plant(menu_box.plot, id.trim_suffix("_seed"))
		menu_box.close()
		say("Planted. Now it needs water.")
		return [true, ""]
	if id == "bread":
		return town.share_bread(camp)
	if id == "torch":
		var ahead := hollow.at + hollow.heading * 18 # in front of you if it can, or else where you stand
		var put := farm.put_torch(ahead if farm.no_torch(ahead) == "" else hollow.at, camp)
		if put[0]:
			hollow.at = KINDLE.keep_off(hollow.at)
			menu_box.close()
			say(put[1])
		return put
	return camp.use(id, hollow.at)


func tap_top(at: Vector2) -> void:
	match state:
		Mode.PLAY:
			story.next_line()
		Mode.CAVE:
			cave.next_line()
		Mode.HOLLOW:
			if menu_box.open != "":
				menu_box.close()
			elif asleep < 0:
				hollow.goal = top.to_map(at)


func change_transport() -> void:
	var display: AndroidDisplay = Screens._android_display
	display.open(AndroidDisplay.Transport.READBACK if display.transport == AndroidDisplay.Transport.GL else AndroidDisplay.Transport.GL)


func _to_check() -> void:
	menu = 0
	_go(Mode.CHECK)


func _to_title() -> void:
	menu = 0
	_go(Mode.TITLE)


# --- What the views need to know ---

## Which cutscene picture is up, and how far in: [key, seconds].
func moment() -> Array:
	match state:
		Mode.TITLE:
			return ["title", now]
		Mode.NAMED:
			return ["recall", 20.0]
	return [story.key(), story.t]


func caption() -> String:
	match state:
		Mode.PLAY:
			return story.caption()
		Mode.NAME:
			return "Your name is " + naming.text if naming.text != "" else "Your name is..."
		Mode.NAMED:
			return naming.text + ". Yes. That was it." if mode_time < 2.2 else ""
		Mode.HOLLOW:
			return _said if _said_for > 0 else friend.line()
		Mode.CAVE:
			return cave.caption()
	return ""


func blackout() -> float:
	match state:
		Mode.PLAY:
			return story.blackout()
		Mode.NAMED:
			return smoothstep(2.2, 3.4, mode_time)
		Mode.HOLLOW:
			var sleeping := clampf(minf(asleep, FALLING_ASLEEP * 2 - asleep) / FALLING_ASLEEP * 1.15, 0, 1) if asleep >= 0 else 0.0
			return maxf(1.0 - smoothstep(0.0, 0.8, mode_time), sleeping)
		Mode.CAVE:
			return cave.blackout()
	return 0.0


## Lines for the screen test.
func screen_report() -> PackedStringArray:
	var out := PackedStringArray()
	out.append("Layout: " + ["one window", "two windows", "two displays"][Screens.mode])
	out.append("Device: %s, profile %s" % [OS.get_model_name(), Screens.profile.display_name])
	for i in DisplayServer.get_screen_count():
		out.append("Display %d: %s at %d Hz" % [i, DisplayServer.screen_get_size(i), roundi(DisplayServer.screen_get_refresh_rate(i))])
	out.append("Drawing: %d frames a second" % Engine.get_frames_per_second())
	if Screens._android_display != null:
		var display: AndroidDisplay = Screens._android_display
		out.append("Sent by: %s" % ("shared texture" if display.transport == AndroidDisplay.Transport.GL else "copied frames"))
		out.append("Second display: %d frames shown" % display.frames_shown())
	return out
