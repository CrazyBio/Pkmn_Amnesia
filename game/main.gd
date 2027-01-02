extends DualScene
## The opening, start to finish: title, cutscene, name, Kindle Hollow. Holds the state and handles input.
## The two views read from here and draw.

const FORMS := preload("res://game/forms.gd")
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
const LAYOUT := preload("res://game/layout.gd")
const DRAFT := preload("res://game/draft.gd")
const BENCH := preload("res://game/bench.gd")
const EVEN_TIME := preload("res://game/even_time.gd")
const SAVE := preload("res://game/save.gd")
const WALKER := preload("res://game/walker.gd")
const PACKS := preload("res://shell/packs.gd")

const DUNGEON := preload("res://game/dungeon.gd")
const GROWTH := preload("res://game/growth.gd")
const MARKET := preload("res://game/market.gd")
const NURSERY := preload("res://game/nursery.gd")
const DEX := preload("res://game/dex.gd")
const LOOM := preload("res://game/loom.gd")
const HONEY := preload("res://game/honey.gd")
const KEYS := preload("res://game/keys.gd")
const BOOK := preload("res://game/book.gd")
const CAVES := preload("res://game/caves.gd")
const MOVES := preload("res://game/moves.gd")
const NETS := preload("res://game/nets.gd")
const EVOLVE := preload("res://game/evolve.gd")
const DOJO := preload("res://game/dojo.gd")
const CHESTS := preload("res://game/chests.gd")

enum Mode { TITLE, PLAY, NAME, NAMED, HOLLOW, CHECK, CAVE, DUNGEON, EVOLVE }

const GITHUB := "https://github.com/CrazyBio/Pkmn_Amnesia"
const FALLING_ASLEEP := 1.2 # seconds; waking up takes as long
const DIVE := 0.5 # seconds to dark on the way out of the dungeon
const SURE := 3.0 # seconds in which a second press takes you out of the dungeon
const FALLS := 1.6 # seconds from your Pokémon's fall until you are outside
const AIM_SPEED := 200.0 # units a second that the stick moves what you place or draw
const EDGE := 42.0 # a finger this near to the edge of the top screen moves the picture along
const PREVIEWS := {"road": ["", "dirt", "wood", "stone"], "ditch": ["", "water"], "fence": ["stands", ""]}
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
var growth := GROWTH.new() # levels, and how well everyone feels
var market := MARKET.new() # your coins, and what you bought for them
var nursery := NURSERY.new()
var loom := LOOM.new() # your bugs, and the string they make
var honey := HONEY.new() # Combee's shop
var dojo := DOJO.new() # who trains by itself
var dungeon: DUNGEON = null # the run you are on
var _leave_asked := 0.0 # seconds in which B takes you home
var _fallen := 0.0 # seconds since your Pokémon fell
var _dive := -1.0 # seconds since you chose to go home, or -1
var evolving: EVOLVE = null # what happens at the shrine now
var asleep := -1.0 # seconds since you lay down, or -1
var menu_box := MENU.new() # the Bag and Party overlays
var tool := "" # what you do over the land while you stand still: "place", "move", "restyle", "design", "road", "ditch", "fence", or ""
var aim := Vector2.ZERO # where, on the land
var look := Vector2.ZERO # the middle of the picture meanwhile
var ghost := {} # what you are placing or choosing a design for: {key, moving, why, look, next}
var draft := DRAFT.new() # the line you are drawing
var finger := false # a finger is on the top screen
var finger_at := Vector2.ZERO
var preview := "" # while you draw: what your plan is shown as, one of PREVIEWS
var binding := "" # while the book waits for a button: what that button will do, a key of KEYS.ROWS
var _bound := -1 # the button you pressed for it, until you let go
var now := 0.0
var mode_time := 0.0
var menu := 0

var _new_game := false # "Wake up" was chosen: once you have a name, a new save begins
var _sleep_left := 0.0 # seconds of the world that still go by
var _said := ""
var _then: Array[String] = [] # to say when that is over, one after another
var _away := false # the town goes on while you are in a dungeon: what it has to say waits in _news
var _news: Array[String] = []
var _knew := 0 # how many new attacks the one in the dungeon had waiting when it went in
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
	KEYS.read()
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
			if tool != "":
				_tool_input(delta)
			elif menu_box.open != "":
				_overlay_input()
			elif asleep < 0:
				_hollow_input()
			_sleep(delta)
			live(delta, Vector2.ZERO if menu_box.open != "" or asleep >= 0 or tool != "" else Input.get_vector("move_left", "move_right", "move_up", "move_down", 0.3))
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
				say("You have a Pokédex now. %s opens it." % KEYS.label("prev_tab"), 6)
		Mode.DUNGEON:
			_said_for -= delta
			_town_goes_on(delta)
			_delve_on(delta)
		Mode.EVOLVE:
			var flips := evolving.flips()
			var before := evolving.t
			evolving.step(delta)
			if Input.is_action_just_pressed("act") or Input.is_action_just_pressed("back") or Input.is_action_just_pressed("skip"):
				evolving.next()
			if evolving.flips() != flips and flips < 14: # later they come too fast to hear apart
				sound.snap()
			if before < EVOLVE.BURST and evolving.t >= EVOLVE.BURST:
				sound.bell()
			if evolving.over():
				var said := evolving.words()
				evolving = null
				_go(Mode.HOLLOW)
				say(said, 5)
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
	items.append({"label": "GitHub", "call": open_github, "small": true})
	return items


func open_github() -> void:
	OS.shell_open(GITHUB)


## The way versions are written on GitHub: v0.15, and v0.15.1 for a repair in between.
static func version_words() -> String:
	return "v" + str(ProjectSettings.get_setting("application/config/version", "")).trim_suffix(".0")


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
	if binding != "":
		_bind(event)
		return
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

## A new game. The old save stays until you have a name.
func start() -> void:
	_new_game = true
	story = STORY.new()
	naming = NAMING.new()
	_go(Mode.PLAY)


func resume() -> void:
	_new_game = false
	naming.text = save.name
	enter_hollow()


func press_key(id: String) -> void:
	if naming.press(id):
		_go(Mode.NAMED)
		sound.bell()


func enter_hollow() -> void:
	if _new_game or save.name != naming.text:
		finish_old_save()
		save = SAVE.fresh()
		_new_game = false
	save.name = naming.text
	KINDLE.load_spots(save)
	tool = ""
	preview = ""
	finger = false
	camp = CAMP.new()
	camp.load_from(save)
	hollow = KINDLE.new()
	friend = FRIEND.new()
	lures = []
	for i in CAMP.MOST_BOWLS:
		lures.append(LURE.new())
		lures[i].which = i
	farm = FARM.new()
	farm.load_from(save)
	birds = BIRDS.new()
	birds.load_from(save)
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
	growth = GROWTH.new()
	growth.load_from(save)
	market = MARKET.new()
	market.load_from(save)
	nursery = NURSERY.new()
	nursery.load_from(save)
	loom = LOOM.new()
	loom.load_from(save)
	honey = HONEY.new()
	honey.load_from(save)
	dojo = DOJO.new()
	dojo.load_from(save)
	for who: RefCounted in [farm, mine, birds, loom]:
		who.hearts = board.hearts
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
	_then = []
	_news = []
	keep()
	if FRIEND.EEVEE in save.friends:
		friend.join(hollow.at)
	top.enter_hollow()
	for dex: int in everyone().map(func(one: int) -> int: return FORMS.of(one)) + LURE.NAMES.keys():
		WALKER.prepare(dex)
	_go(Mode.HOLLOW)


## Before a new game replaces it, the last one is put aside, next to the save.
func finish_old_save() -> void:
	settle()
	_save_again = false
	if save.name != "":
		SAVE.write(save, save_path.trim_suffix(".json") + "_before.json")


func keep() -> void:
	_unsaved = 0.0
	camp.store_in(save)
	farm.store_in(save)
	KINDLE.store_spots(save)
	birds.store_in(save)
	for skill in skills:
		skill.store_in(save)
	home.store_in(save)
	mine.store_in(save)
	town.store_in(save)
	board.store_in(save)
	growth.store_in(save)
	market.store_in(save)
	nursery.store_in(save)
	loom.store_in(save)
	honey.store_in(save)
	dojo.store_in(save)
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
	if LOOM.is_bug(dex) and "loom" not in town.built and not everyone().any(LOOM.is_bug):
		_later("Your first bug! You can build Bug's Loom now, where bugs spin string.")
	if dex == DOJO.RIOLU and "dojo" not in town.built:
		_later("Riolu wants to train. You can build a dojo now.")
	if TOWN.is_type(dex, "electric") and "lab" not in town.built and not everyone().any(TOWN.is_type.bind("electric")):
		_later("Your first electric Pokémon! With its power you can build a lab now.")
	save.friends.append(dex)
	if "nursery" in town.built: # whoever comes to a place with a nursery likes it there
		board.hearts[dex] = maxi(board.hearts.get(dex, 0), 1)
	keep()
	if not _away:
		sound.bell()


# --- Life in Kindle Hollow ---

## One moment of the world, which goes on while an overlay is open.
func live(delta: float, stick: Vector2) -> void:
	_said_for -= delta
	if _said_for <= 0 and not _then.is_empty():
		say(_then.pop_front(), 4)
	sky.step(delta)
	hollow.walk(stick, delta)
	if hollow.snapped:
		sound.snap()
	camp.pointless = LURE.nobody_left(everyone())
	camp.helpers = {"woods": FARM.how_many(party(), LURE.GRASS), "river": FARM.how_many(party(), LURE.WATER)}
	if camp.searching != "":
		camp.eggs = {}
		for place: Array in [["woods", "bird_egg"], ["woods", "forest_egg"], ["river", "river_egg"]]:
			if eggs_to_find(place[1]) > 0:
				camp.eggs[place[0]] = camp.eggs.get(place[0], []) + [place[1]]
	var before := [camp.bag.hash(), camp.sticks]
	say(camp.step(delta, hollow.walking))
	if camp.finished != "":
		_finish(camp.finished)
	if [camp.bag.hash(), camp.sticks] != before:
		keep()
	_work_goes_on(delta)
	# Growing changes little by little, so that is saved now and then instead of in the middle of every step.
	if _unsaved > 0:
		_unsaved += delta
		if _unsaved > 10:
			keep()
	for wild in wilds:
		match wild.step(delta, farm, miners(), camp, hollow.at, everyone()):
			"came":
				say(WILD.WORDS[wild.kind], 5)
			"caught":
				_joins(wild.dex)
				say(FORMS.name_of(wild.dex) + " trusts you. It joins your party.", 5)
			"left":
				say(FORMS.name_of(wild.dex) + " eats and wanders off.")
	if friend.step(delta, hollow.at, hollow.walking):
		_joins(FRIEND.EEVEE)
	_visitors(delta)


## Who comes to the bowls, and eats.
func _visitors(delta: float) -> void:
	for lure in lures:
		var known := everyone()
		for other in lures: # nor one that is at the other bowl right now
			if other != lure and other.phase != LURE.Phase.NONE:
				known.append(other.dex)
		var meal := lure.step(delta, camp, hollow.at, known)
		if meal != "":
			if not _away:
				sound.snap(3) # several at once: someone was here
			if meal == "caught":
				_joins(lure.dex)
				say(FORMS.name_of(lure.dex) + " trusts you. It joins your party.", 5)
			else:
				keep()


## While you are in a dungeon the clock runs and the town goes on (owner, 0.23.0). What there is to tell you waits until
## you are back.
func _town_goes_on(delta: float) -> void:
	_away = true
	var queue := _then
	_then = []
	sky.step(delta)
	camp.pointless = LURE.nobody_left(everyone())
	say(camp.step(delta, false))
	_work_goes_on(delta)
	_visitors(delta)
	for words in _then:
		say(words)
	_then = queue
	_away = false


## What goes on by itself: growing, scouting and mining. Not in the time that you skip by sleeping (owner, 0.23.0).
func _work_goes_on(delta: float) -> void:
	var looked := farm.version
	farm.bees = FARM.COMBEE in everyone()
	say(farm.step(delta, hollow.at), 5)
	var brought := birds.step(delta, camp)
	if not _away: # every find would be too much to tell afterwards
		say(brought)
	var mined := mine.step(delta)
	if mined != "" and not _away and (_said_for <= 0 or mine.cracked()):
		say(mined, 6 if mine.strikes == MINE.CRACKS_AT else 3)
	if "honey" in town.built:
		honey.step(delta, farm.flowers.size())
	var spun := loom.step(delta)
	if farm.nets.step(delta, eggs_to_find("river_egg") > 0):
		farm.version += 1
	var to_cook := town.left
	say(town.cook_on(delta, board.hearts), 5)
	if town.left != to_cook:
		_unsaved += 0.01
	for dex: int in dojo.step(delta, growth):
		say("%s is level %d now, from training." % [FORMS.name_of(dex), growth.of(dex).level])
	if not dojo.hands.is_empty():
		_unsaved += 0.01
	var fights: int = dungeon.you.who if _away else 0 # its health is the dungeon's business
	growth.rest(delta, fights)
	if "nursery" in town.built:
		for dex: int in nursery.step(delta, party().filter(func(one: int) -> bool: return one != fights), everyone(), growth):
			_hatch(dex)
		if not nursery.eggs.is_empty() or not nursery.resting.is_empty():
			_unsaved += 0.01
	if "board" in town.built and board.due(sky.hours) and menu_box.open != "board" and board.write(sky.hours, everyone(), _what_there_is()):
		_later("There are new notes on the board.")
		_unsaved += 0.01
	if farm.version != looked or brought != "" or mined != "" or spun > 0:
		_unsaved += 0.01 # soon enough
	_learn()


## Who mines once the cave is open: each draws rock Pokémon.
func miners() -> int:
	return mine.hands.size() if mine.open else 0


## What the book has to know to say what you haven't unlocked yet.
func known() -> Dictionary:
	return {"owned": everyone(), "built": town.built, "house": farm.house, "birds": birds.built, "open": mine.open, "cleared": town.cleared, "wins": town.wins}


## Out of an egg comes someone new, or some coins if everyone it could bring lives here already.
func _hatch(dex: int) -> void:
	var words := "The egg was empty, but for %d PokéCoins." % NURSERY.FOR_NOTHING
	if dex > 0:
		_joins(dex)
		words = "An egg hatches: %s! It joins your party." % FORMS.name_of(dex)
	else:
		market.coins += NURSERY.FOR_NOTHING
	if asleep >= 0:
		_later(words)
	else:
		say(words, 6)


## How many more eggs of a kind there can be: one for everyone who can still come out of it.
func eggs_to_find(kind: String) -> int:
	var has := camp.count(kind) + int(home.chest.get(kind, 0)) + farm.nets.all.filter(func(net: Dictionary) -> bool: return net.holds.has(kind)).size() + nursery.eggs.filter(func(egg: Dictionary) -> bool: return egg.kind == kind).size()
	return maxi(NURSERY.still_to_come(kind, everyone()).size() - has, 0)


## What the ones who write on the board know about the hollow.
func _what_there_is() -> Dictionary:
	var places := ["river"]
	if birds.built:
		places.append("birdhouse")
	if farm.house:
		places.append("house")
	if mine.strikes > 0 or not mine.hands.is_empty():
		places.append("mountain")
	return {"wheat": farm.how_many_plots("bed") > 0, "pot": "pot" in town.built, "loom": not loom.hands.is_empty(), "honey": "honey" in town.built, "places": places, "torches": farm.lit()}


## Turns what everyone found and harvested into experience.
func _learn() -> void:
	for who: RefCounted in [camp, farm, birds, mine, farm.nets, loom]:
		for what: String in who.earned:
			for skill in skills:
				if skill.earn(what, who.earned[what]):
					_level_up(skill)
		who.earned.clear()


func _level_up(skill: SKILLS) -> void:
	_use_skills()
	if not _away:
		sound.bell()
	_later("%s is level %d now." % [SKILLS.KINDS[skill.kind].name, skill.level])


func _use_skills() -> void:
	camp.faster = skills[0].faster()
	camp.double_chance = skills[0].double_chance()
	farm.double_chance = skills[0].double_chance()
	camp.double_stones = skills[1].double_chance()
	mine.faster = skills[1].faster()
	mine.double_chance = skills[1].double_chance()


## While the picture is dark, the time you sleep goes by a second at a time, a part of it in every frame. Only the clock
## and the eggs run then, or sleeping would be too strong (owner, 0.23.0).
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
			if "nursery" in town.built:
				for dex: int in nursery.hatch(part, everyone()):
					_hatch(dex)
			if _sleep_left <= 0:
				sky.hours = roundf(sky.hours * 2) / 2
				keep()
				say("You slept. It is %s." % sky.words(), 5)
				break
	elif asleep > FALLING_ASLEEP * 2:
		asleep = -1.0


func everyone() -> Array:
	return farm.everyone(party()) + mine.numbers() + town.cooks() + nursery.helpers() + loom.numbers() + birds.hands + dojo.hands


## To say after what it says now.
func _later(text: String) -> void:
	if text not in _then:
		_then.append(text)


func say(text: String, seconds := 3.5) -> void:
	if _away:
		if text != "" and text not in _news:
			_news.append(text)
		return
	if text != "":
		_said = text
		_said_for = seconds


func party() -> Array:
	return save.friends


func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_WM_CLOSE_REQUEST] and state in [Mode.HOLLOW, Mode.DUNGEON]:
		keep()
		finish_saving()


## What A can do here, best first. Each is {id, label}. What you can't do yet comes last, so it never hides a search.
func doings() -> Array:
	var first := camp.action(hollow.at, friend.wants_berries())
	if first.get("id", "") == "wait":
		return [first]
	var out := []
	var not_yet := []
	var wants: Array = wilds.filter(func(wild: WILD) -> bool: return wild.can_feed(hollow.at)).map(func(wild: WILD) -> Dictionary: return {"id": "wild", "label": "Feed " + FORMS.name_of(wild.dex), "wild": wild})
	if not camp.any_food(): # only what X gives it
		not_yet = wants
		wants = []
	for what: Dictionary in home.actions(hollow.at, camp) + mine.actions(hollow.at) + birds.actions(hollow.at):
		(out if _can(what) else not_yet).append(what)
	for what: Dictionary in farm.actions(hollow.at, camp, party()):
		(out if _can(what) else not_yet).append(what)
	if not first.is_empty():
		if first.id == "search":
			out.append(first)
		else:
			out.push_front(first)
	return wants + loom.actions(hollow.at, "loom" in town.built) + honey.actions(hollow.at, "honey" in town.built) + farm.nets.actions(hollow.at) + town.actions(hollow.at) + out + farm.torch_action(hollow.at) + not_yet


func _can(what: Dictionary) -> bool:
	match what.id:
		"burn":
			return FARM.one_of(party(), LURE.FIRE)
		"water":
			return FARM.one_of(party(), LURE.WATER)
		"plant":
			return _has_seeds(what.plot)
	return true


func _has_seeds(plot: int) -> bool:
	return farm.plots[plot].berry != "" or (CAMP.SEEDS if farm.is_tree(plot) else ["wheat_seed"]).any(func(id: String) -> bool: return camp.count(id) > 0)


## The tree that X cuts down: {id, label, tree}, or empty.
func cutting() -> Dictionary:
	var tree := CAMP.tree_at(hollow.at)
	if camp.searching not in [""] + CAMP.SEARCHES or tree.is_empty() or not FARM.one_of(party(), LURE.GRASS):
		return {}
	return {"id": "cut", "label": "Cut down", "tree": tree}


## What X does here: {id, label}, or empty. It gives a wild one Forest Stew, takes out what is in a bowl, puts a trap
## beside a crop field, or cuts a tree.
func second() -> Dictionary:
	if camp.count("stew") > 0 and camp.searching in [""] + CAMP.SEARCHES:
		for wild in wilds:
			if wild.can_feed(hollow.at):
				return {"id": "feast", "label": "Feed Forest Stew", "wild": wild}
	if camp.count("trap") > 0 and camp.searching == "" and farm.untrapped_at(hollow.at) >= 0:
		return {"id": "trap", "label": "Set a trap", "plot": farm.untrapped_at(hollow.at)}
	var bowl := camp.full_bowl_at(hollow.at) if camp.searching == "" else -1
	if bowl >= 0:
		return {"id": "empty", "label": "Empty the bowl", "bowl": bowl}
	var keeps := farm.to_keep(hollow.at, camp) if camp.searching == "" else {}
	if not keeps.is_empty():
		return {"id": "keep", "label": "Only %s (%d seeds)" % [CAMP.ITEMS[keeps.berry].name.trim_suffix(" Berries"), FARM.KEEPS], "plot": keeps.plot, "berry": keeps.berry}
	return cutting()


func cut() -> void:
	var what := second()
	if what.get("id", "") == "empty":
		if lures[what.bowl].phase == LURE.Phase.EATING:
			say("%s is eating from it." % FORMS.name_of(lures[what.bowl].dex))
			return
		say(camp.take_out(what.bowl))
		keep()
	elif what.get("id", "") == "feast":
		camp.add("stew", -1)
		what.wild.feed(hollow.at, true)
		keep()
	elif what.get("id", "") == "trap":
		say(farm.set_trap(what.plot, camp), 4.5)
		keep()
	elif what.get("id", "") == "keep":
		say(farm.keep_for(what.plot, what.berry, camp), 6)
		keep()
	elif not what.is_empty():
		_work("cut", what.tree)
	elif camp.searching in [""] + CAMP.SEARCHES and not CAMP.tree_at(hollow.at).is_empty():
		say("You need a grass Pokémon in your party to cut a tree.")


## One button for each thing: A acts, X cuts, B builds, Select is your Pokémon, Start the bag, L1 the Pokédex, R1 the
## skills. The player can change which button that is: see keys.gd.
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
	elif Input.is_action_just_pressed("prev_tab"):
		open_dex()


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
		"sleep":
			hollow.goal = null
			asleep = 0.0
			_sleep_left = home.sleep() * SKY.HOUR
			return
		"crack":
			hollow.goal = null
			mine.open = true
			cave = CAVE.new()
			keep()
			_go(Mode.CAVE)
			return
		"cave":
			hollow.goal = null
			menu_box.show("caves")
			menu_box.cursor = CAVES.keys().find(town.cave)
			return
		"stones":
			say(mine.take(camp))
		"take":
			say(farm.take_torch(what.torch, camp))
		"string":
			say(loom.take(camp))
		"honey":
			if honey.honey > 0:
				say(honey.take(camp))
			else:
				hollow.goal = null
				menu_box.show("honey")
				return
		"drip":
			say(camp.drip(what.bowl))
		"net":
			say(farm.nets.empty(what.net, camp), 5)
			farm.version += 1
		"burn":
			if FARM.one_of(party(), LURE.FIRE):
				_work("burn", farm.plans.road.duplicate())
			else:
				say("You need a fire Pokémon in your party to burn a path.")
			return
		"house", "crate", "mine", "chest", "board", "pot", "market", "nursery", "loom", "spinda", "shrine", "birdhouse", "dojo", "lab":
			hollow.goal = null
			menu_box.show("station" if what.id == "pot" and town.has_station() else what.id)
			return
		"plant":
			if not _has_seeds(what.plot):
				say("A berry tree grows from berry seeds. You sometimes find one when you pick berries." if farm.is_tree(what.plot) else "You need wheat seeds. Search for them in the deep woods.", 5)
			elif farm.plots[what.plot].berry != "":
				farm.plant(what.plot, farm.plots[what.plot].berry)
			else:
				open_bag()
				menu_box.plot = what.plot
				menu_box.note = "Choose which seeds to plant."
			return
		"water":
			if FARM.one_of(party(), LURE.WATER):
				farm.water(what.plot)
			else:
				say("You need a water Pokémon in your party.")
				return
		"reap":
			var got := farm.reap(what.plot)
			for id: String in got:
				camp.add(id, got[id])
			var after := ""
			if farm.is_tree(what.plot):
				var left := farm.fruits_left(what.plot) + 1
				after = " That was the last of this tree." if farm.plots[what.plot].what == "" else " It fruits %d more time%s." % [left, "" if left == 1 else "s"]
			say("You harvest %s.%s" % [" and ".join(got.keys().map(func(id: String) -> String: return "%d %s" % [got[id], CAMP.ITEMS[id].name if got[id] > 1 else CAMP.ITEMS[id].name.trim_suffix("s")])), after], 4.5)
		"book":
			camp.book = true
			camp.add("book", 1)
			hollow.goal = null
			menu_box.show("book")
		"more":
			say(camp.fill(camp.bowls[what.bowl].food, what.bowl))
		"bag":
			open_bench()
		"fill":
			open_bag()
			menu_box.bowl = what.bowl
			menu_box.note = "Choose something for the bowl."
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
			camp.earns("item", logs + sticks)
			var left: int = farm.plans.keys().reduce(func(sum: int, kind: String) -> int: return sum + farm.in_way(kind).size(), 0)
			say("%d logs and %d sticks.%s" % [logs, sticks, "" if farm.plans.values().all(func(plan: Array) -> bool: return plan.is_empty()) else " %d trees still in the way." % left if left > 0 else " Nothing is in the way any more."], 4.5)
		"burn":
			farm.build_roads()
			say("The grass is gone. A new road.", 4.5)
		"build":
			farm.raise_house(camp, camp.target.at)
			farm.set_look("house", camp.target.look)
			hollow.at = KINDLE.keep_off(hollow.at)
			sound.bell()
			say("The farmhouse stands. Send Pokémon there to work. There is room for more fields and plots now.", 6)
		"cook":
			say(camp.craft(camp.target)[1], 5)
			sound.bell()
		"home":
			home.build(camp)
			if home.stage == 1:
				LAYOUT.put("home", camp.target.at, farm)
			farm.set_look("home", camp.target.look)
			hollow.at = KINDLE.keep_off(hollow.at)
			sound.bell()
			say(["Your tent stands, with a crafting table and a chest. You can sleep 2 hours in it.", "A real house, with a door that shuts. You sleep 4 hours here.", "A house of stone. Nobody wakes you here for 6 hours."][home.stage - 1], 6)
	keep()


# --- Placing, moving and drawing: you stand still and point at the land ---

func start_tool(what: String) -> void:
	menu_box.close()
	hollow.goal = null
	camp.searching = ""
	tool = what
	preview = ""
	finger = false
	aim = hollow.at + Vector2(0, -10)
	look = aim
	if what in DRAFT.WIDE:
		draft = DRAFT.new()
		draft.kind = what
	if what == "fence": # you see it stand while you draw it
		preview = "stands"
		farm.version += 1


## Points at a place for something new.
func start_placing(key: String) -> void:
	start_tool("place")
	aim = hollow.at + (hollow.heading * Vector2(1, 0.8)).normalized() * 62
	look = aim
	ghost = {"key": key, "moving": false, "why": "", "look": 0, "next": false}
	_judge()


func _grab(key: String) -> void:
	var has := look_of(key)
	tool = "place"
	aim = LAYOUT.everything(farm)[key]
	ghost = {"key": key, "moving": true, "why": "", "look": has, "next": false}
	_judge()


# What you build can have more than one design. You see each of them in its place before you choose.

## What something is drawn as: your house is a tent, a cottage and then a stone house.
func model_of(key: String) -> String:
	if key == "pot" and town.has_station():
		return "station"
	if key == "ring":
		return KINDLE.ring
	if key.begins_with("road:"):
		return KINDLE.surface.get(key.get_slice(":", 1), "dirt")
	if key != "home":
		return LAYOUT.kind(key)
	return ["tent", "cottage", "stonehouse"][clampi(home.stage + int(tool == "design" and ghost.next), 1, 3) - 1]


## Which of its designs something has, or would get.
func look_of(key: String) -> int:
	if tool in ["place", "design"] and ghost.key == key:
		return ghost.look
	return farm.look_of(key, model_of(key))


## `next` is for a better house in the place of the old one.
func start_design(key: String, next := false) -> void:
	var has := look_of(key)
	var pointed := aim
	start_tool("design")
	aim = LAYOUT.everything(farm).get(key, pointed) # a road or the mountain is where you point
	look = top.within(aim + Vector2(0, -30))
	ghost = {"key": key, "moving": false, "why": "", "look": 0 if next else has, "next": next}
	farm.version += 1


func next_design(by := 1) -> void:
	if ghost.moving:
		return
	ghost.look = posmod(ghost.look + by, LAYOUT.looks(model_of(ghost.key)))
	farm.version += 1


## What another design costs: half of what the thing itself took. What came with a house or cost nothing is free.
func design_cost() -> Dictionary:
	if ghost.next:
		return HOME.STAGES[home.stage].cost
	match ghost.key:
		"home":
			return FARM.half(HOME.STAGES[home.stage - 1].cost)
		"house":
			return FARM.half(FARM.HOUSE_COST)
		"birdhouse":
			return FARM.half(BIRDS.COST)
		"pot":
			return FARM.half(TOWN.WORKS.station.cost)
		"ring":
			return FARM.half(TOWN.WORKS[{"wood": "deck", "stone": "ring"}[KINDLE.ring]].cost) if KINDLE.ring != "dirt" else {}
	if TOWN.BUILDINGS.has(ghost.key):
		return FARM.half(TOWN.BUILDINGS[ghost.key].cost)
	if ghost.key.begins_with("road:") and model_of(ghost.key) != "dirt":
		return FARM.half(farm.cost_of(ghost.key.get_slice(":", 1), model_of(ghost.key)))
	return {}


func _price() -> String:
	var cost := design_cost()
	if cost.is_empty():
		return "It costs nothing."
	return "%s. You have %s." % [" and ".join(cost.keys().map(func(id: String) -> String: return "%d %s" % [cost[id], CAMP.ITEMS[id].name.to_lower()])), " and ".join(cost.keys().map(func(id: String) -> String: return str(camp.count(id))))]


func take_design() -> void:
	if not ghost.next and ghost.look == farm.look_of(ghost.key, model_of(ghost.key)):
		say("It looks like this already. %s shows the next one." % KEYS.label("cut"), 2.5)
		return
	if not FARM.can_pay(camp, design_cost()):
		say("You don't have enough. It takes " + _price(), 3.5)
		return
	if ghost.next:
		tool = ""
		farm.version += 1
		_work("home", {"look": ghost.look})
		return
	FARM.pay(camp, design_cost())
	farm.set_look(ghost.key, ghost.look)
	tool = "restyle"
	sound.bell()
	say("A new look.", 2.5)
	keep()


## Points at something to give it another design.
func _pick_style(key: String) -> void:
	if key == "":
		say("Point at a building or a flower bed.", 2.5)
	elif LAYOUT.looks(model_of(key)) < 2:
		say("There is only one design for %s." % LAYOUT.NAMES[LAYOUT.kind(key)], 2.5)
	else:
		start_design(key)


func pick_style() -> void:
	_pick_style(LAYOUT.styled(aim, farm))


func _judge() -> void:
	ghost.why = LAYOUT.why_not(ghost.key, aim, farm, ghost.moving)


func _tool_input(delta: float) -> void:
	if tool == "design":
		if Input.is_action_just_pressed("act"):
			take_design()
		elif Input.is_action_just_pressed("back"):
			leave_tool()
		else:
			_turn_design()
		return
	var stick := Input.get_vector("move_left", "move_right", "move_up", "move_down", 0.3)
	if finger:
		var push := Vector2(float(finger_at.x > 640 - EDGE) - float(finger_at.x < EDGE), float(finger_at.y > 360 - EDGE) - float(finger_at.y < EDGE))
		look = top.within(look + push * AIM_SPEED * delta)
		aim = top.to_map(finger_at)
	elif stick != Vector2.ZERO:
		aim = (aim + stick * AIM_SPEED * delta).clamp(Vector2(30, 120), Vector2(KINDLE.river_x(aim.y), KINDLE.SIZE.y - 10))
		look = aim
	match tool:
		"place":
			_judge()
			if Input.is_action_just_pressed("act"):
				put_down()
			elif Input.is_action_just_pressed("back"):
				leave_tool()
			elif stick == Vector2.ZERO:
				_turn_design()
		"restyle":
			if Input.is_action_just_pressed("act"):
				pick_style()
			elif Input.is_action_just_pressed("back"):
				leave_tool()
		"remove":
			if Input.is_action_just_pressed("act"):
				remove_it()
			elif Input.is_action_just_pressed("back"):
				leave_tool()
		"move":
			if Input.is_action_just_pressed("act"):
				pick_up()
			elif Input.is_action_just_pressed("back"):
				leave_tool()
		"road", "ditch", "fence":
			if finger:
				_draw_on(aim)
			elif Input.is_action_just_pressed("act"):
				draft.begin(aim, farm)
			elif Input.is_action_pressed("act"):
				_draw_on(aim)
			elif draft.drawing:
				_stop_drawing()
			if Input.is_action_just_pressed("cut"):
				farm.undo_plan(tool)
			elif Input.is_action_just_pressed("y_button"):
				drop_plan()
			elif Input.is_action_just_pressed("next_tab"):
				next_preview()
			elif Input.is_action_just_pressed("back"):
				leave_tool()


func _turn_design() -> void:
	if Input.is_action_just_pressed("cut") or Input.is_action_just_pressed("next_tab") or tool == "design" and Input.is_action_just_pressed("move_right"):
		next_design()
	elif Input.is_action_just_pressed("prev_tab") or tool == "design" and Input.is_action_just_pressed("move_left"):
		next_design(-1)


func _draw_on(p: Vector2) -> void:
	var was := draft.why
	draft.draw_to(p, farm)
	if draft.why != "" and draft.why != was:
		say(draft.why, 2.5)


func _stop_drawing() -> void:
	draft.end(farm)
	keep()


## Shows your plan as if it were built: a road of dirt, of wood and of stone, and then as a plan again.
func next_preview() -> void:
	var all: Array = PREVIEWS[tool]
	preview = all[(all.find(preview) + 1) % all.size()]
	if preview != "" and farm.plans[tool].is_empty():
		say("Draw something first. Then you see it as it will be.", 2.5)
	farm.version += 1


## Takes away what you point at.
func remove_it() -> void:
	var key := LAYOUT.removable(aim, farm)
	match LAYOUT.kind(key):
		"bed", "hole":
			say(farm.remove_plot(LAYOUT.number(key), camp))
		"flower":
			say(farm.remove_flower(LAYOUT.number(key), camp))
		"ditch":
			say(farm.fill_ditch(LAYOUT.number(key), camp)[1])
		"road":
			say(farm.remove_road(key.get_slice(":", 1), camp)[1])
		"fence":
			say(farm.remove_fence(LAYOUT.number(key), camp))
		_:
			say("Point at a field, a berry plot, a flower bed, a fence, a channel or a road that you made.", 3)
			return
	sound.snap()
	finger = false
	keep()


func drop_plan() -> void:
	draft = DRAFT.new()
	draft.kind = tool
	farm.cancel_plan(tool)
	say("The plan is gone.")
	keep()


func pick_up() -> void:
	var key := LAYOUT.under(aim, farm)
	if key == "":
		say("Point at something that you built.", 2.5)
	else:
		_grab(key)
		look = aim


## B: back to where you stand, or to moving the next thing.
func leave_tool() -> void:
	finger = false
	if tool == "place" and ghost.moving:
		tool = "move"
		return
	if tool == "design":
		tool = "" if ghost.next else "restyle"
		farm.version += 1
		return
	if tool in DRAFT.WIDE:
		_stop_drawing()
		if preview != "":
			preview = ""
			farm.version += 1
		if not farm.plans[tool].is_empty():
			var left: int = farm.in_way(tool).size()
			say("%s %s" % ["%d trees are in the way." % left if left > 0 else "Nothing is in the way.", "You build it from the Build menu." if left == 0 else "Cut them, then build it from the Build menu."], 5)
	tool = ""


## What you point at a place for goes there, if it can.
func put_down() -> void:
	_judge()
	if ghost.why != "":
		say(ghost.why, 2.5)
		return
	var key: String = ghost.key
	var at := LAYOUT.settle(key, aim).round()
	if ghost.moving:
		LAYOUT.move(key, at, farm)
		tool = "move"
	else:
		var goes_on := false
		match LAYOUT.kind(key):
			"home", "house":
				tool = ""
				_work("home" if key == "home" else "build", {"at": at, "look": ghost.look})
				return
			"birdhouse":
				if birds.needs(camp, everyone()) == "":
					birds.build(camp)
					farm.set_look(key, ghost.look)
					LAYOUT.put(key, at, farm)
					sound.bell()
					say("The birdhouse stands. Send two birds there, and they bring you sticks and seeds.", 6)
			"board", "pot", "market", "nursery", "loom", "spinda", "honey", "shrine", "dojo", "lab":
				if town.needs(key, camp) == "":
					town.build(key, camp)
					if key == "nursery":
						board.like_all(everyone())
					farm.set_look(key, ghost.look)
					LAYOUT.put(key, at, farm)
					sound.bell()
					say(TOWN.BUILDINGS[key].stands, 6)
			"bowl":
				say(camp.place_bowl(at))
				farm.tell_land()
			"bed", "hole":
				farm.add_plot(key, at, ghost.look)
				goes_on = farm.how_many_plots(key) < farm.most(key)
				say("%d of %d.%s" % [farm.how_many_plots(key), farm.most(key), "" if farm.house else " A farmhouse makes room for more."])
			"flower":
				say(farm.put_flower(at, camp, ghost.look), 4.5)
				goes_on = camp.count("flower") > 0
			"torch":
				var put := farm.put_torch(at, camp, ghost.look)
				say(put[1])
				if not put[0]:
					return
				goes_on = camp.count("torch") > 0
			"net":
				camp.add("net", -1)
				farm.nets.put(at, ghost.look)
				farm.tell_land()
				say("The net stands. It gathers something every minute, %d times." % NETS.LASTS, 4.5)
				goes_on = camp.count("net") > 0 and farm.nets.all.size() < NETS.MOST
		if not goes_on:
			tool = ""
	sound.snap()
	finger = false
	hollow.at = KINDLE.keep_off(hollow.at)
	keep()


## The buttons on the bottom screen meanwhile: [{label, key, call}].
func tool_buttons() -> Array:
	match tool:
		"place":
			var out := [{"label": "Put it here", "key": KEYS.label("act"), "main": true, "call": put_down}, {"label": "Back", "key": KEYS.label("back"), "call": leave_tool}]
			var designs := LAYOUT.looks(model_of(ghost.key))
			if designs > 1 and not ghost.moving:
				out.insert(1, {"label": "Design %d/%d" % [ghost.look + 1, designs], "key": KEYS.label("cut"), "call": next_design})
			return out
		"design":
			return [{"label": "Build" if ghost.next else "Choose", "key": KEYS.label("act"), "main": true, "call": take_design}, {"label": "Next", "key": KEYS.label("cut"), "call": next_design}, {"label": "Back", "key": KEYS.label("back"), "call": leave_tool}]
		"restyle":
			return [{"label": "Choose it", "key": KEYS.label("act"), "main": true, "call": pick_style}, {"label": "Done", "key": KEYS.label("back"), "call": leave_tool}]
		"move":
			return [{"label": "Pick it up", "key": KEYS.label("act"), "main": true, "call": pick_up}, {"label": "Done", "key": KEYS.label("back"), "call": leave_tool}]
		"remove":
			return [{"label": "Remove it", "key": KEYS.label("act"), "main": true, "call": remove_it}, {"label": "Done", "key": KEYS.label("back"), "call": leave_tool}]
		"road", "ditch", "fence":
			return [{"label": "Undo", "key": KEYS.label("cut"), "call": farm.undo_plan.bind(tool)}, {"label": "Erase", "key": KEYS.label("y_button"), "call": drop_plan},
				{"label": "Preview", "key": KEYS.label("next_tab"), "call": next_preview}, {"label": "Done", "key": KEYS.label("back"), "call": leave_tool}]
	return []


## Two lines that say how it works.
func tool_words() -> Array:
	match tool:
		"place":
			return ["Where does %s go?" % LAYOUT.NAMES[LAYOUT.kind(ghost.key)], ghost.why if ghost.why != "" else "Steer with the stick, or drag it on the top screen."]
		"design":
			var same: bool = not ghost.next and ghost.look == farm.look_of(ghost.key, model_of(ghost.key))
			return ["%s: design %d of %d" % [LAYOUT._big(LAYOUT.NAMES[LAYOUT.kind(ghost.key)]), ghost.look + 1, LAYOUT.looks(model_of(ghost.key))], "This is how it looks now." if same else _price()]
		"restyle":
			return ["Change a design", "Tap a building or a flower bed, or point at it and press %s." % KEYS.label("act")]
		"move":
			return ["Move what you built", "Tap it on the top screen, or point at it and press %s." % KEYS.label("act")]
		"remove":
			var key := LAYOUT.removable(aim, farm)
			if key == "":
				return ["Remove what you made", "Point at a field, plot, flower bed, fence, channel or road."]
			var what: String = {"ditch": "this channel", "road": "this road", "fence": "this fence"}.get(LAYOUT.kind(key), "")
			return ["Remove %s?" % (what if what != "" else LAYOUT.NAMES[LAYOUT.kind(key)]), "What it took, or its seed, comes back to your bag."]
	var left: int = farm.in_way(tool).size()
	var long := "%d steps" % roundi(farm.plan_length(tool) / 10) if tool == "road" else "%d metres" % (farm.metres(tool) if not farm.plans[tool].is_empty() else 0)
	var how := "Draw with your finger, or hold %s and steer. Ends snap together." % KEYS.label("act")
	if tool == "fence" and not farm.plans.fence.is_empty():
		how = "This takes %d sticks. You have %d." % [FARM.fence_cost(farm.plan_length("fence")).stick, camp.count("stick")]
	elif preview != "" and not farm.plans[tool].is_empty():
		how = {"dirt": "Preview: a dirt road.", "water": "Preview: the channel, full of water."}.get(preview, "")
		if FARM.ROAD_COST.has(preview):
			var goes: Array = FARM.ROAD_COST[preview]
			how = "Preview: a road of %s. That takes about %d %s%s." % [preview, maxi(roundi(farm.plan_length(tool) / goes[1]), 1), CAMP.ITEMS[goes[0]].name.to_lower(), ", after wood" if preview == "stone" else ""]
	return ["Your plan: %s, %d tree%s in the way" % [long, left, "" if left == 1 else "s"], how]


## Shows another part of the land, from the map.
func look_at_map(at: Vector2) -> void:
	if tool == "design":
		return
	aim = at
	look = top.within(at)


func lift_top(_at: Vector2) -> void:
	if finger and draft.drawing and tool in DRAFT.WIDE:
		_stop_drawing()
	finger = false


func drag_top(at: Vector2) -> void:
	if state == Mode.DUNGEON:
		dungeon.goal = top.to_cave(at)
	if finger:
		finger_at = at
		aim = top.to_map(at)
		if tool in DRAFT.WIDE:
			_draw_on(aim)


func _touch_land(at: Vector2) -> void:
	if tool == "design":
		return
	finger = true
	finger_at = at
	aim = top.to_map(at)
	if tool in DRAFT.WIDE:
		draft.begin(aim, farm)
	elif tool == "move":
		var key := LAYOUT.under(aim, farm)
		if key != "":
			_grab(key)
	elif tool == "restyle" and LAYOUT.styled(aim, farm) != "":
		pick_style()
		finger = false


# --- Overlays ---

func open_build() -> void:
	hollow.goal = null
	menu_box.show("build")


func open_bag() -> void:
	hollow.goal = null
	menu_box.show("bag")


## At the bag by the fire, and later at the crafting table: only what you can make (owner, 0.19.0).
func open_bench() -> void:
	hollow.goal = null
	menu_box.show("craft")


func open_skills() -> void:
	hollow.goal = null
	menu_box.show("skills")


## The Pokédex lies in the cave. Until then there is nothing to open.
func open_dex() -> void:
	if not mine.open:
		say("You have no Pokédex yet. Maybe the mountain hides one.", 4.5)
		return
	hollow.goal = null
	menu_box.show("dex")


# --- The dungeon ---

## One Pokémon goes in, and you stay at the mouth of the cave.
func enter_dungeon(dex: int) -> void:
	menu_box.close()
	town.went = dex
	nursery.resting.erase(dex)
	_knew = growth.of(dex).fresh.size()
	_news = []
	keep()
	dungeon = DUNGEON.new()
	dungeon.dice.randomize()
	var plus := {}
	for id: String in MARKET.UPGRADES:
		plus[id] = market.adds(dex, id)
	dungeon.begin(dex, FORMS.name_of(dex), growth, plus, eggs_to_find(town.cave + "_egg"), town.cave not in town.beat, town.cave)
	for other: int in CAVES.everyone(dungeon.cave) + dungeon.cave.bosses.values().map(func(b: Array) -> int: return b[0]):
		WALKER.prepare(other)
	_dive = -1.0
	_fallen = 0.0
	_leave_asked = 0.0
	_said = ""
	_then = []
	_go(Mode.DUNGEON)


func _delve_on(delta: float) -> void:
	if dungeon.over == "lost": # you see it fall first
		_fallen += delta
		if _fallen >= FALLS:
			_leave_dungeon()
		return
	if dungeon.over != "":
		_leave_dungeon()
		return
	if _dive >= 0:
		_dive += delta
		if _dive >= DIVE:
			dungeon.go_home()
		return
	_leave_asked -= delta
	dungeon.step(delta, Input.get_vector("move_left", "move_right", "move_up", "move_down", 0.25))
	if Input.is_action_just_pressed("act"):
		if dungeon.all_done():
			delve_down()
		elif dungeon.resting:
			delve_on()
		else:
			strike(0)
	elif Input.is_action_just_pressed("back"):
		if dungeon.resting:
			delve_down()
		else:
			strike(1)
	elif Input.is_action_just_pressed("cut"):
		strike(2)
	elif Input.is_action_just_pressed("y_button"):
		strike(3)
	elif Input.is_action_just_pressed("next_tab"):
		feast()
	elif Input.is_action_just_pressed("party"):
		delve_home()


## The attack on one of the four face buttons.
func strike(which: int) -> void:
	if state == Mode.DUNGEON and _dive < 0:
		dungeon.strike(which)


## A Forest Trail Mix. Berries don't heal in a dungeon any more (owner, 0.21.0).
func feast() -> void:
	if state != Mode.DUNGEON or _dive >= 0 or dungeon.over != "":
		return
	if not dungeon.feast(camp):
		say("You have no Forest Trail Mix. You cook one at the pot." if dungeon.stock("ration", camp) == 0 else "%s feels well." % dungeon.you.name, 2.5)


## After a boss: home.
func delve_down() -> void:
	if _dive < 0 and dungeon.can_choose():
		_dive = 0.0


## After a boss: the next wave.
func delve_on() -> void:
	if _dive < 0:
		dungeon.go_on()


## Whether the next press takes you home.
func leaving() -> bool:
	return _leave_asked > 0


## In the middle of a fight you have to press twice.
func delve_home() -> void:
	if _dive >= 0 or dungeon.over != "":
		return
	if dungeon.resting:
		delve_down()
	elif leaving():
		dungeon.go_home()
	else:
		_leave_asked = SURE
		say("Press %s again to go home. You keep what you found." % KEYS.label("party"), SURE)


## Back in front of the cave. What you found and learned stays yours, also when you fell.
func _leave_dungeon() -> void:
	var who: String = dungeon.you.name
	var words: String = {"won": "%s beat every wave!", "home": "%s is back.", "lost": "%s is worn out, and comes back to you."}[dungeon.over] % who
	words += " %d PokéCoins and %d exp." % [dungeon.coins, dungeon.points]
	var feels: float = growth.of(dungeon.you.who).hp
	if feels < NURSERY.LOW:
		words += " It goes to bed." if "nursery" in town.built and nursery.resting.size() < NURSERY.BEDS else " It needs some rest."
	for id: String in dungeon.found:
		camp.add(id, dungeon.found[id])
	market.coins += dungeon.coins
	var shrine_now: bool = town.wins == 0 and dungeon.bosses > 0
	town.wins += dungeon.bosses # also if you fell after it
	var next := []
	if dungeon.bosses > 0:
		sound.bell()
		if dungeon.cave.key not in town.beat:
			town.beat.append(dungeon.cave.key)
	if dungeon.over == "won" and dungeon.cave.key not in town.cleared:
		var i := CAVES.ALL.find(dungeon.cave) + 1
		if i < CAVES.ALL.size():
			next.append("Behind the %s lies another way in: the %s is open!" % [dungeon.cave.name, CAVES.ALL[i].name])
		town.cleared.append(dungeon.cave.key)
	if shrine_now:
		next.append("That Memory Stone hums. You can build an Evolution Shrine for it now.")
	next.append(_learned_new(dungeon.you.who, _knew))
	for said: String in _news.slice(-3): # the newest few, one after another
		next.append("Meanwhile: " + said)
	dungeon = null
	_dive = -1.0
	hollow.at = KINDLE.keep_off(Vector2(KINDLE.MINE_X, KINDLE.cliff(KINDLE.MINE_X) + 46))
	hollow.goal = null
	hollow.heading = Vector2.DOWN
	keep()
	_go(Mode.HOLLOW)
	say(words, 6)
	_then = []
	for line: String in next:
		if line != "":
			_later(line)


## New attacks wait until you put them on a button (owner, 0.23.0). `had` is how many waited before. Or "".
func _learned_new(dex: int, had: int) -> String:
	var fresh := MOVES.fresh(growth.of(dex))
	if fresh.size() <= had:
		return ""
	return "%s learned %s. Put it on a button from your Pokémon." % [FORMS.name_of(dex), MOVES.name_of(fresh[0]) if fresh.size() == had + 1 else "%d new attacks" % (fresh.size() - had)]


func open_party() -> void:
	hollow.goal = null
	menu_box.show("party")


## What the open menu shows. Who is at work comes first and always shows; the others go through the filters.
func menu_entries() -> Array:
	var all := _all_entries()
	if not menu_box.picks():
		return all
	var levels := {}
	for dex: int in all:
		levels[dex] = growth.of(dex).level
	return all.slice(0, at_work()) + menu_box.arrange(all.slice(at_work()), levels, board.hearts)


## How many at the front of the open menu work there already.
func at_work() -> int:
	match menu_box.open:
		"house":
			return farm.hands.size()
		"mine":
			return mine.hands.size()
		"loom":
			return loom.hands.size()
		"birdhouse":
			return birds.hands.size()
		"station":
			return town.cooks().size()
		"nursery":
			return nursery.helpers().size() if menu_box.tab == 2 else 0
		"dojo":
			return dojo.hands.size() if menu_box.tab == 0 else 0
	return 0


func turn_chip(which: int) -> void:
	menu_box.turn_chip(which, _all_entries())


func _all_entries() -> Array:
	if menu_box.open == "board":
		return board.notes.map(func(n: Dictionary) -> int: return n.dex)
	if menu_box.open == "build":
		return [_to_build, _road_work, _fence_work][menu_box.tab].call()
	if menu_box.open == "birdhouse":
		return birds.hands + BIRDS.eligible(party())
	if menu_box.open == "market": # first who it is for, and then the upgrades
		return party() if menu_box.who == 0 else ["keys"] + MARKET.UPGRADES.keys()
	if menu_box.open == "honey": # a treat is for everyone, at work or not
		return everyone() if menu_box.tab == 0 else ["bigger_hive"]
	if menu_box.open == "dojo":
		return dojo.hands + party() if menu_box.tab == 0 else ["bigger_dojo"]
	if menu_box.open == "lab": # who, and then the vitamins
		return everyone() if menu_box.who == 0 else CHESTS.KINDS
	if menu_box.open == "keys" and menu_box.tab == 1: # what it learned and doesn't use yet
		return MOVES.fresh(growth.of(menu_box.who)).map(func(move: String) -> String: return "move:" + move)
	if menu_box.open == "spinda": # who, what it learns, and what it forgets
		if menu_box.who == 0:
			return party()
		var g := growth.of(menu_box.who)
		return (MOVES.could(menu_box.who, g) if menu_box.learns == "" else MOVES.known(menu_box.who, g)).map(func(move: String) -> String: return "move:" + move)
	if menu_box.open == "shrine": # who, and what it becomes
		if menu_box.who == 0:
			return everyone().filter(func(dex: int) -> bool: return not FORMS.next(dex).is_empty())
		return FORMS.next(menu_box.who).map(func(to: int) -> String: return "into:%d" % to)
	if menu_box.open == "loom":
		return loom.numbers() + LOOM.eligible(party())
	if menu_box.open == "nursery":
		match menu_box.tab:
			0: # the eggs on the desk, and then the kinds in your bag
				return nursery.eggs.map(func(egg: Dictionary) -> String: return egg.kind) + NURSERY.EGGS.keys().filter(func(id: String) -> bool: return camp.count(id) > 0)
			1, 3:
				return party()
		return nursery.helpers() + NURSERY.eligible(party())
	return menu_box.entries(camp, party(), farm, home.chest, mine, town)


func _to_build() -> Array:
	var out := []
	if not home.finished():
		out.append("home")
	if not farm.house:
		out.append("house")
	if not birds.built:
		out.append("birdhouse")
	return out + town.to_build(everyone()) + town.to_improve() + _plots_to_make() + ["move", "restyle", "remove"]


func _plots_to_make() -> Array:
	return ["bed", "hole"].filter(func(kind: String) -> bool: return farm.how_many_plots(kind) < farm.most(kind))


func _ditch_work() -> Array:
	var out := ["design_ditch"]
	if not farm.plans.ditch.is_empty():
		out.append_array(["build_ditch", "cancel_ditch"])
	if farm.ditch_at(hollow.at) >= 0:
		out.append("fill_ditch")
	return out


## Roads: draw them, make them, and what the one under your feet can still become.
func _road_work() -> Array:
	var out := ["design_road"]
	if not farm.plans.road.is_empty():
		out.append_array(["build_road", "cancel_road"])
	var here := farm.road_at(hollow.at)
	for kind: String in FARM.ROAD_COST:
		if here == "" or farm.can_lay(here, kind):
			out.append("lay_" + kind)
	if farm.lines.has(here):
		out.append("remove_road")
	return out + _ditch_work()


## Fences: the same as roads, and they stand at once.
func _fence_work() -> Array:
	return ["design_fence"] + ([] if farm.plans.fence.is_empty() else ["build_fence", "cancel_fence"]) + ["remove"]


func _overlay_input() -> void:
	if binding != "": # the next button goes to _bind
		return
	for action: String in DIRECTIONS:
		if Input.is_action_just_pressed(action):
			menu_box.move(DIRECTIONS[action], menu_entries().size())
	if Input.is_action_just_pressed("back"):
		var who := menu_box.who
		if not menu_box.back():
			menu_box.close()
		elif menu_box.open == "caves":
			menu_box.cursor = CAVES.keys().find(town.cave)
		elif menu_box.who == 0: # back on the one it was about
			menu_box.cursor = maxi(menu_entries().find(who), 0)
			menu_box.keep_in(menu_entries().size())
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
		if menu_box.open == "dex" and menu_box.tab == 0:
			menu_box.close()
		else:
			menu_box.turn(-1)
	elif Input.is_action_just_pressed("next_tab"):
		menu_box.turn(1)
	elif Input.is_action_just_pressed("act"):
		if menu_box.chip >= 0:
			turn_chip(menu_box.chip)
		elif menu_box.on_tabs:
			menu_box.on_tabs = false
		else:
			use_chosen()


## In the settings of the book you said which button to change. The next one you press is it. It only changes once you let
## go, so that it does nothing else.
func _bind(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed:
		binding = ""
	elif event is not InputEventJoypadButton:
		return
	elif event.pressed and _bound < 0:
		if KEYS.can_be(event.button_index):
			_bound = event.button_index
		else:
			menu_box.note = "That one can't be changed. Press another button."
	elif not event.pressed and event.button_index == _bound:
		menu_box.note = KEYS.bind(binding, _bound)
		binding = ""
		_bound = -1


func _start_binding(row: String) -> void:
	menu_box.note = ""
	if row == "reset":
		KEYS.reset()
		menu_box.note = "Every button does what it did at first."
		return
	binding = row
	_bound = -1


## A finger on the open book.
func _tap_book(at: Vector2) -> void:
	if binding != "":
		binding = ""
		return
	var what := BOOK.hit(at, menu_box.tab)
	match what[0]:
		"close":
			menu_box.close()
		"tab":
			menu_box.turn(what[1] - menu_box.tab)
		"cell":
			menu_box.on_tabs = false
			menu_box.note = ""
			menu_box.cursor = what[1]
			if menu_box.tab == BOOK.SETTINGS:
				_start_binding(BOOK.entries(menu_box.tab)[what[1]])


func tap_menu(at: Vector2) -> void:
	var hit := menu_box.hit(at, menu_entries().size())
	match hit[0]:
		"close":
			menu_box.close()
		"tab":
			var plot := menu_box.plot
			menu_box.turn(hit[1] - menu_box.tab)
			menu_box.plot = plot
		"chip":
			turn_chip(hit[1])
		"page":
			menu_box.move(Vector2(0, hit[1]), menu_entries().size())
		"use":
			use_chosen()
		"cell":
			menu_box.on_tabs = false
			menu_box.chip = -1
			menu_box.note = ""
			menu_box.cursor = hit[1]


func use_chosen() -> void:
	var entries := menu_entries()
	if menu_box.open == "dex" or entries.is_empty():
		return
	if menu_box.open == "book":
		if menu_box.tab == BOOK.SETTINGS:
			_start_binding(entries[menu_box.cursor])
		return
	var result: Array = _choose(entries[menu_box.cursor])
	menu_box.note = result[1]
	if result[0]:
		keep()
	menu_box.keep_in(menu_entries().size())


## Does what the button in the overlay says. Returns [did it work, what to say].
func _choose(entry: Variant) -> Array:
	var place := _all_entries().find(entry) # filters and sorting don't change who is where
	if menu_box.open == "party":
		menu_box.show_keys(entry)
		return [false, ""]
	if menu_box.open == "keys":
		return _at_keys(menu_box.cursor) if menu_box.tab == 0 else _add_attack(entry.trim_prefix("move:"))
	if menu_box.open == "dojo":
		var done := dojo.assign(place, party(), growth) if menu_box.tab == 0 else dojo.upgrade(market)
		if done[0] and menu_box.tab == 1:
			sound.bell()
		if done[0] and menu_box.tab == 0:
			nursery.resting = nursery.resting.filter(func(dex: int) -> bool: return dex in party())
		return done
	if menu_box.open == "lab":
		return _at_lab(entry)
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
		return mine.assign(place, party())
	if entry is int and menu_box.open == "station":
		return town.assign(place, party())
	if menu_box.open == "caves":
		var key: String = entry.trim_prefix("cave_")
		if not CAVES.is_open(key, town.cleared):
			return [false, _locked(key)]
		town.cave = key
		menu_box.show("team")
		menu_box.cursor = maxi(menu_entries().find(town.went), 0) # who went last time
		menu_box.keep_in(menu_entries().size())
		return [true, ""]
	if menu_box.open == "honey":
		var given := honey.treat(entry, board.hearts, camp) if menu_box.tab == 0 else honey.upgrade(market)
		if given[0]:
			sound.bell()
		return given
	if menu_box.open == "team":
		if not growth.can_go(entry):
			return [false, "%s is too tired. It needs more rest first." % FORMS.name_of(entry)]
		enter_dungeon(entry)
		return [false, ""]
	if menu_box.open == "spinda":
		return _at_spinda(entry)
	if menu_box.open == "shrine":
		return _at_shrine(entry)
	if menu_box.open == "loom":
		return loom.assign(place, party())
	if menu_box.open == "birdhouse":
		return birds.assign(place, party())
	if menu_box.open == "market":
		if entry is int:
			menu_box.go_on(entry)
			return [false, ""]
		if entry == "keys":
			menu_box.show_keys(menu_box.who)
			return [false, ""]
		var sold := market.buy(menu_box.who, entry)
		if sold[0]:
			sound.bell()
		return sold
	if menu_box.open == "nursery":
		return _at_nursery(entry)
	if entry is int:
		return farm.assign(place, party())
	var id: String = entry
	if menu_box.open == "station":
		return _at_station(id)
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
			return _choose_work(id)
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
	if menu_box.bowl >= 0:
		var filled := camp.fill(id, menu_box.bowl)
		if camp.bowls[menu_box.bowl].meal >= CAMP.FULL_BOWL or camp.count(id) == 0: # nothing left to do here
			menu_box.close()
			say(filled)
		return [true, filled]
	if menu_box.plot >= 0:
		camp.add(id, -1)
		farm.plant(menu_box.plot, id.trim_suffix("_seed"))
		menu_box.close()
		say("Planted. Now it needs water.")
		return [true, ""]
	if id == "trap":
		var field := farm.untrapped_at(hollow.at)
		if field < 0:
			return [false, "Stand beside a crop field that has no trap yet."]
		return [true, farm.set_trap(field, camp)]
	if CHESTS.is_chest(id):
		camp.add(id, -1)
		var inside := CHESTS.open(id, camp.dice)
		for what: String in inside:
			if what == "coin":
				market.coins += inside[what]
			else:
				camp.add(what, inside[what])
		sound.bell()
		return [true, CHESTS.words(inside)]
	if id == "book":
		menu_box.show("book")
		return [false, ""]
	if id == "bowl":
		start_placing("bowl%d" % camp.bowls.size())
		return [false, ""]
	if id == "net" and farm.nets.all.size() >= NETS.MOST:
		return [false, "There are %d nets in the river. That is all it has room for." % NETS.MOST]
	if id in ["flower", "torch", "net"]:
		start_placing(id)
		return [false, ""]
	return camp.use(id, hollow.at)


func _locked(key: String) -> String:
	return "Still closed. Beat every wave of the %s first." % CAVES.ALL[CAVES.keys().find(key) - 1].name


## The attacks on the face buttons: first one button, then the one it changes places with.
func _at_keys(which: int) -> Array:
	if menu_box.learns.begins_with("new:"):
		var move := menu_box.learns.trim_prefix("new:")
		var g := growth.of(menu_box.who)
		var old: String = MOVES.keyed(menu_box.who, g)[which]
		menu_box.learns = ""
		MOVES.teach(menu_box.who, g, move, old)
		sound.bell()
		return [true, "%s is on %s now, in place of %s." % [MOVES.name_of(move), KEYS.label(KEYS.ATTACKS[which]), MOVES.name_of(old)]]
	if menu_box.learns == "":
		menu_box.learns = str(which)
		return [false, "Now choose the button it changes places with."]
	var other := int(menu_box.learns)
	menu_box.learns = ""
	if other == which:
		return [false, ""]
	MOVES.swap(menu_box.who, growth.of(menu_box.who), other, which)
	return [true, "%s and %s changed places." % [KEYS.label(KEYS.ATTACKS[other]), KEYS.label(KEYS.ATTACKS[which])]]


## A new attack takes a free button, or you choose which one it gets.
func _add_attack(move: String) -> Array:
	var who := menu_box.who
	var g := growth.of(who)
	if MOVES.known(who, g).size() >= MOVES.SLOTS:
		menu_box.go_on(who, "new:" + move)
		return [false, ""]
	MOVES.teach(who, g, move)
	sound.bell()
	return [true, "%s is on %s now." % [MOVES.name_of(move), KEYS.label(KEYS.ATTACKS[MOVES.keyed(who, g).find(move)])]]


## The lab: who, and then which vitamin.
func _at_lab(entry: Variant) -> Array:
	if entry is int:
		menu_box.go_on(entry)
		return [false, ""]
	var took := growth.vitamin(menu_box.who, CHESTS.KINDS.find(entry), camp.count(entry), CAMP.ITEMS[entry].name)
	if took[0]:
		camp.add(entry, -1)
		sound.bell()
	return took


## Spinda's shop: who, then the attack it learns, and then the one that has to make room.
func _at_spinda(entry: Variant) -> Array:
	if entry is int:
		if MOVES.could(entry, growth.of(entry)).is_empty():
			return [false, "%s knows everything it has learned so far." % FORMS.name_of(entry)]
		menu_box.go_on(entry)
		return [false, ""]
	var who := menu_box.who
	var g := growth.of(who)
	var move: String = entry.trim_prefix("move:")
	var forgets := ""
	if menu_box.learns != "":
		forgets = move
		move = menu_box.learns
	var price := MOVES.price(who, g, move)
	if market.coins < price:
		return [false, "It costs %d PokéCoins. You have %d." % [price, market.coins]]
	if forgets == "" and MOVES.known(who, g).size() >= MOVES.SLOTS:
		menu_box.go_on(who, move)
		return [false, "Which attack does it forget for %s?" % MOVES.name_of(move)]
	market.coins -= price
	MOVES.teach(who, g, move, forgets)
	menu_box.go_on(0)
	sound.bell()
	return [true, "%s knows %s now%s." % [FORMS.name_of(who), MOVES.name_of(move), "" if forgets == "" else " and forgot " + MOVES.name_of(forgets)]]


## The shrine: who evolves, and into what.
func _at_shrine(entry: Variant) -> Array:
	if entry is int:
		menu_box.go_on(entry)
		return [false, ""]
	var who := menu_box.who
	var to := int(entry.trim_prefix("into:"))
	var level: int = growth.of(who).level
	if not FORMS.ready(who, to, level, board.hearts.get(who, 0)):
		return [false, "%s isn't ready yet. It takes %s." % [FORMS.name_of(who), FORMS.asks(who, to)]]
	var much := FORMS.cost(who)
	if camp.count(FORMS.STONE) < much:
		return [false, "It takes %d Memory Stone%s. The bosses in the dungeons leave them." % [much, "" if much == 1 else "s"]]
	camp.add(FORMS.STONE, -much)
	evolving = EVOLVE.new()
	evolving.was = FORMS.of(who)
	evolving.becomes = to
	evolving.old_name = FORMS.name_of(who)
	evolving.new_name = FORMS.called(to)
	evolving.level = level
	var pot: Array = growth.of(who).pot
	evolving.old_stats = DUNGEON.stats_with(evolving.was, level, pot)
	evolving.new_stats = DUNGEON.stats_with(to, level, pot)
	var had: int = growth.of(who).fresh.size()
	growth.evolve(who, to)
	menu_box.close()
	_said = ""
	_then = []
	if _learned_new(who, had) != "":
		_later(_learned_new(who, had))
	_go(Mode.EVOLVE)
	return [true, ""]


func _at_nursery(entry: Variant) -> Array:
	match menu_box.tab:
		1:
			return nursery.to_bed(entry, growth)
		2:
			return nursery.assign(_all_entries().find(entry), party())
		3:
			var had: int = growth.of(entry).fresh.size()
			var fed := growth.feed_candy(entry, camp.count("rare_candy"))
			if fed[0]:
				fed[1] = (fed[1] + " " + _learned_new(entry, had)).strip_edges()
				camp.add("rare_candy", -1)
				sound.bell()
			return fed
	if menu_box.cursor < nursery.eggs.size():
		return [false, "It lies on the desk already."]
	var put := nursery.put_down(entry)
	if put[0]:
		camp.add(entry, -1)
	return put


## The cooking station: what to make and how much, what is in its chest, and who cooks.
func _at_station(id: String) -> Array:
	match menu_box.tab:
		1, 2:
			var out: bool = menu_box.tab == 1
			return [true, "%d %s %s." % [town.move(id, camp, out), CAMP.ITEMS[id].name, "into your bag" if out else "into the chest"]]
	match id:
		"order_less":
			return town.change_amount(-1)
		"order_more":
			return town.change_amount(1)
		"order_start":
			return town.start()
		"order_stop":
			return town.stop()
	return town.choose(id.trim_prefix("make_"))


## Everything in the Build menu. First whether you have what it takes, then where it goes.
func _choose_work(id: String) -> Array:
	match id:
		"home", "house", "birdhouse", "board", "pot", "market", "nursery", "loom", "spinda", "honey", "shrine", "dojo", "lab":
			var short: String = home.needs(camp, hollow.at) if id == "home" else farm.house_needs(camp, party()) if id == "house" else birds.needs(camp, everyone()) if id == "birdhouse" else town.needs(id, camp)
			if short != "":
				return [false, short]
			if id == "home" and home.stage > 0: # a better house comes in the place of the old one
				start_design("home", true)
			else:
				start_placing(id)
		"bed", "hole":
			start_placing(id)
		"trim", "deck", "ring", "station":
			var lacks := town.needs(id, camp)
			if lacks != "":
				return [false, lacks]
			town.build(id, camp)
			farm.version += 1
			menu_box.close()
			sound.bell()
			say(TOWN.WORKS[id].stands, 6)
			return [true, ""]
		"move", "restyle", "remove":
			start_tool(id)
		"design_road", "design_ditch", "design_fence":
			start_tool(id.trim_prefix("design_"))
		"cancel_road", "cancel_ditch", "cancel_fence":
			farm.cancel_plan(id.trim_prefix("cancel_"))
			return [true, "The plan is gone."]
		"build_road":
			var needs := farm.road_needs(party())
			if needs != "":
				return [false, needs]
			menu_box.close()
			_work("burn", farm.plans.road.duplicate())
		"build_ditch":
			var dug := farm.dig(camp, party())
			if dug[0]:
				sound.bell()
			return dug
		"build_fence":
			var made := farm.build_fence(camp)
			if made[0]:
				hollow.at = KINDLE.keep_off(hollow.at)
				sound.bell()
			return made
		"fill_ditch":
			return farm.fill_ditch(farm.ditch_at(hollow.at), camp)
		"remove_road":
			return farm.remove_road(farm.road_at(hollow.at), camp)
		"lay_wood", "lay_stone":
			var laid := farm.lay(farm.road_at(hollow.at), id.trim_prefix("lay_"), camp)
			if laid[0]:
				sound.bell()
			return laid
	return [false, ""]


func tap_top(at: Vector2) -> void:
	match state:
		Mode.PLAY:
			story.next_line()
		Mode.CAVE:
			cave.next_line()
		Mode.HOLLOW:
			if tool != "":
				_touch_land(at)
			elif menu_box.open == "book":
				_tap_book(at)
			elif menu_box.open != "":
				menu_box.close()
			elif asleep < 0:
				hollow.goal = top.to_map(at)
		Mode.DUNGEON:
			dungeon.goal = top.to_cave(at)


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
		Mode.DUNGEON:
			return _said if _said_for > 0 else ""
		Mode.EVOLVE:
			return evolving.words()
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
		Mode.EVOLVE:
			return evolving.blackout()
		Mode.DUNGEON:
			if _fallen > 0:
				return smoothstep(0.7, FALLS, _fallen)
			return clampf(minf(_dive, DIVE * 2 - _dive) / DIVE * 1.15, 0, 1) if _dive >= 0 else 1.0 - smoothstep(0.0, 0.8, mode_time)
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
