extends DualScene
## Connects input, the rules in hollow.gd, the two screens and the save file.

const HOLLOW := preload("res://game/hollow.gd")
const SAVE := preload("res://game/save.gd")
const SPECIES := preload("res://game/species.gd")
const PACKS := preload("res://shell/packs.gd")
const NOWHERE := Vector2i(-1, -1)
const REPEAT_FIRST := 0.24
const REPEAT_NEXT := 0.11

var save: Dictionary
var hollow: RefCounted # null at camp
var selected := 0 # which team member X uses
var cursor := 0 # camp selection
var page := 0
var camp_line := "Kin live in the Hollows below. Bring some home."
var travel_goal := NOWHERE

var _alive_for := 0.0
var _confirmed := false
var _repeat := 0.0
var _held := Vector2i.ZERO

@onready var top: Control = %TopView
@onready var bottom: Control = %BottomView


func _ready() -> void:
	save = SAVE.read()
	top.game = self
	bottom.game = self
	super._ready()
	var note: String = Engine.get_meta("boot_note", "")
	if note != "":
		top.play([{"t": "say", "text": note}])


func _process(delta: float) -> void:
	_alive_for += delta
	if not _confirmed and _alive_for > 3.0:
		_confirmed = true
		PACKS.confirm() # this content version works, keep it
	if hollow == null:
		_camp_input()
	else:
		_hollow_input(delta)


func _camp_input() -> void:
	var step := 0
	for pair: Array in [["move_left", -1], ["move_right", 1], ["move_up", -3], ["move_down", 3]]:
		if Input.is_action_just_pressed(pair[0]):
			step = pair[1]
	if step != 0:
		cursor = clampi(cursor + step, 0, save.kin.size() - 1)
		page = cursor / 9
	if Input.is_action_just_pressed("skill"):
		toggle_kin(cursor)
	if Input.is_action_just_pressed("act"):
		start_run()


func _hollow_input(delta: float) -> void:
	if Input.is_action_just_pressed("act"):
		if at_stairs():
			if hollow.floor_no == hollow.FLOORS:
				go_home()
			else:
				go_deeper()
		else:
			do_attack()
	elif Input.is_action_just_pressed("berry"):
		if at_stairs():
			go_home()
		else:
			do_berry()
	elif Input.is_action_just_pressed("wait"):
		do_wait()
	elif Input.is_action_just_pressed("skill"):
		tap_skill(selected)
	elif Input.is_action_just_pressed("prev_kin"):
		_select(-1)
	elif Input.is_action_just_pressed("next_kin"):
		_select(1)
	else:
		_walk_input(delta)


## Holding a direction keeps walking. A tapped map tile walks there until something dangerous shows up.
func _walk_input(delta: float) -> void:
	_repeat -= delta
	var stick := Vector2(Input.get_axis("move_left", "move_right"), Input.get_axis("move_up", "move_down"))
	var dir := Vector2i.ZERO
	if stick.length() > 0.4:
		dir = Vector2i(int(signf(stick.x)), 0) if absf(stick.x) > absf(stick.y) else Vector2i(0, int(signf(stick.y)))
	if dir != _held:
		_held = dir
		_repeat = 0.0 if dir != Vector2i.ZERO else _repeat
		if dir != Vector2i.ZERO:
			travel_goal = NOWHERE
			_do(hollow.move.bind(dir))
			_repeat = REPEAT_FIRST
		return
	if _repeat > 0.0:
		return
	if dir != Vector2i.ZERO:
		_repeat = REPEAT_NEXT
		_do(hollow.move.bind(dir))
	elif travel_goal != NOWHERE:
		_repeat = REPEAT_NEXT
		var step: Vector2i = hollow.travel_dir(travel_goal)
		if step == Vector2i.ZERO or hollow.threat_visible():
			travel_goal = NOWHERE
			return
		_do(hollow.move.bind(step))
		if hollow != null and hollow.keeper.pos == travel_goal:
			travel_goal = NOWHERE


func _do(action: Callable) -> void:
	action.call()
	var events: Array = hollow.events.duplicate()
	hollow.events.clear()
	top.play(events)
	for e: Dictionary in events:
		if e.t == "join":
			_welcome(hollow.recruited[-1])
		if e.t == "hit" and e.id == hollow.keeper.id:
			travel_goal = NOWHERE
	selected = clampi(selected, 0, maxi(0, hollow.followers().size() - 1))
	if hollow.is_over():
		_finish(false)


## Saved the moment it happens: a Kin you befriended is never lost.
func _welcome(species: String) -> void:
	var on_team: int = save.kin.filter(func(k: Dictionary) -> bool: return k.team).size()
	save.kin.append({"species": species, "team": on_team < HOLLOW.MAX_TEAM})
	SAVE.write(save)


func _finish(safe: bool) -> void:
	var kept: int = hollow.amber if safe else hollow.amber / 2
	save.amber = int(save.amber) + kept
	save.best_floor = maxi(int(save.best_floor), hollow.floor_no)
	save.runs = int(save.runs) + 1
	SAVE.write(save)
	var friends: int = hollow.recruited.size()
	var found := "%d amber and %d new Kin" % [kept, friends]
	if not safe:
		camp_line = "Your lantern went out on floor %d. You kept %s." % [hollow.floor_no, found]
	elif hollow.floor_no == hollow.FLOORS:
		camp_line = "You reached the bottom of the Hollow! You brought back %s." % found
	else:
		camp_line = "Home safe from floor %d with %s." % [hollow.floor_no, found]
	hollow = null
	travel_goal = NOWHERE
	top.toast_left = 0.0


# --- Called by buttons and touch ------------------------------------------------

func start_run() -> void:
	var team: Array = save.kin.filter(func(k: Dictionary) -> bool: return k.team).map(func(k: Dictionary) -> String: return k.species)
	hollow = HOLLOW.new()
	hollow.start(randi(), team)
	selected = 0
	_held = Vector2i.ZERO
	_do(func() -> void: pass)
	top.new_floor()

func at_stairs() -> bool:
	return hollow != null and hollow.on_stairs()

func go_deeper() -> void:
	travel_goal = NOWHERE
	_do(hollow.next_floor)
	top.new_floor()

func go_home() -> void:
	_finish(true)

func do_attack() -> void:
	travel_goal = NOWHERE
	_do(hollow.attack)

func do_wait() -> void:
	_do(hollow.wait_turn)

func do_berry() -> void:
	travel_goal = NOWHERE
	_do(hollow.use_berry)

func tap_skill(index: int) -> void:
	selected = index
	travel_goal = NOWHERE
	_do(hollow.use_skill.bind(index))

func travel_to(cell: Vector2i) -> void:
	travel_goal = cell if hollow.is_explored(cell) and hollow.tile(cell) != 0 else NOWHERE

func turn_page(step: int) -> void:
	page += step

func toggle_kin(index: int) -> void:
	cursor = index
	var kin: Dictionary = save.kin[index]
	var on_team: int = save.kin.filter(func(k: Dictionary) -> bool: return k.team).size()
	if not kin.team and on_team >= HOLLOW.MAX_TEAM:
		top.play([{"t": "say", "text": "The team is full. Tap someone to let them rest."}])
		return
	kin.team = not kin.team
	SAVE.write(save)

func _select(step: int) -> void:
	var count: int = hollow.followers().size()
	if count > 0:
		selected = posmod(selected + step, count)
