extends RefCounted
## The test dungeon behind the cave: random floors on a grid, where everyone does one thing each turn. You lead, your
## Pokémon follow and fight by themselves. No drawing: `events` says what happened in a turn, for dungeon_view.gd.

const CAMP := preload("res://game/camp.gd")
const LURE := preload("res://game/lure.gd")

const WIDE := 30
const HIGH := 20
const SECTOR := 10 # a floor is 3 by 2 of these, with a room in each
const FLOORS := 3 # the last one is the guard's
const TEAM := 3 # Pokémon you can take along
const WAYS := [Vector2i.DOWN, Vector2i.RIGHT, Vector2i.UP, Vector2i.LEFT]
const NOWHERE := Vector2i(-1, -1)

const YOUR_HP := 30
const HP := 24 # of your Pokémon, and HEART_HP more for each heart
const HEART_HP := 2
const HIT := 5
const YOUR_HIT := 2 # you only have a stick
const STONE_HIT := 5
const THROW := 6 # cells
const BERRY_HP := 12
const REST := 5 # turns for everyone to get 1 HP back
const SIGHT := 4 # cells, outside the room they are in
const NEW_FOE := 45 # turns until another one comes
const MOST_FOES := 7

const FOES := {41: ["Zubat", 8, 3], 50: ["Diglett", 9, 4], 74: ["Geodude", 12, 3], 46: ["Paras", 11, 3], 104: ["Cubone", 11, 4]} # name, HP, hit
const ON_FLOOR := {1: [41, 50, 74], 2: [41, 74, 46, 104]}
const GUARD := 95
const GUARD_HP := 90
const GUARD_HIT := 7
const LYING := [["stone", 1, 4], ["stick", 2, 5], ["oran", 1, 2], ["cheri", 1, 2], ["lum", 1, 2], ["log", 1, 2], ["wheat_seed", 1, 1], ["oran_seed", 1, 1]]
const TREASURE := {"stone": 40, "log": 10, "lum_seed": 2, "flower": 3}

const TYPES := {
	"grass": [1, 152, 252, 387, 511, 495], "fire": [4, 155, 255, 390, 513, 498], "water": [7, 158, 258, 393, 515, 501],
	"normal": [133, 52, 440, 190, 327, 531], "flying": [16, 21, 163, 276, 396, 519], "bug": [10, 13, 165, 265, 543, 415, 46],
	"rock": [74, 95, 299, 524, 246], "ground": [207, 50, 104], "dragon": [147], "fairy": [175], "psychic": [280], "fighting": [447],
	"dark": [570], "poison": [41],
}
const MOVES := {"grass": "Vine Whip", "fire": "Ember", "water": "Water Gun", "normal": "Tackle", "flying": "Gust", "bug": "Bug Bite", "rock": "Rock Throw",
	"ground": "Mud-Slap", "dragon": "Twister", "fairy": "Fairy Wind", "psychic": "Confusion", "fighting": "Force Palm", "dark": "Bite", "poison": "Poison Sting"}
const GOOD := {"grass": ["water", "rock", "ground"], "fire": ["grass", "bug"], "water": ["fire", "rock", "ground"], "flying": ["grass", "bug", "fighting"],
	"bug": ["grass", "psychic", "dark"], "rock": ["fire", "bug", "flying"], "ground": ["fire", "rock", "poison"], "dragon": ["dragon"],
	"fairy": ["fighting", "dark", "dragon"], "psychic": ["fighting", "poison"], "fighting": ["normal", "rock", "dark"], "dark": ["psychic"], "poison": ["grass", "fairy"]}
const BAD := {"grass": ["fire", "grass", "bug", "flying", "poison", "dragon"], "fire": ["fire", "water", "rock", "dragon"], "water": ["water", "grass", "dragon"],
	"normal": ["rock"], "flying": ["rock"], "bug": ["fire", "flying", "fighting", "poison", "fairy"], "rock": ["ground", "fighting"], "ground": ["grass", "bug", "flying"],
	"dragon": ["fairy"], "fairy": ["fire", "poison"], "psychic": ["psychic"], "fighting": ["flying", "psychic", "bug", "poison", "fairy"],
	"dark": ["dark", "fighting", "fairy"], "poison": ["rock", "ground", "poison"]}

var floor_no := 0
var rooms: Array[Rect2i] = []
var stairs := NOWHERE
var chest := NOWHERE
var things := {} # cell -> [item, how many]
var team: Array[Dictionary] = [] # you first: {id, dex, name, type, at, way, hp, most, hit}
var down: Array[Dictionary] = [] # who fainted
var foes: Array[Dictionary] = [] # the same, and {awake, goal, guard}
var found := {} # what you picked up in here; lost when you faint
var events: Array[Dictionary] = []
var over := "" # "won", "lost" or "home"
var turns := 0
var version := 0 # goes up with everything that can be seen
var dice := RandomNumberGenerator.new()

var _open := PackedByteArray() # 1 where you can walk
var _seen := PackedByteArray()
var _next_id := 0


static func type_of(dex: int) -> String:
	for type: String in TYPES:
		if dex in TYPES[type]:
			return type
	return "normal"


## How well one type does against another: 2, 1 or 0.5.
static func against(type: String, other: String) -> float:
	return 2.0 if other in GOOD.get(type, []) else 0.5 if other in BAD.get(type, []) else 1.0


func begin(numbers: Array, hearts := {}) -> void:
	team = [_someone(0, "You", "", YOUR_HP, YOUR_HIT)]
	for dex: int in numbers.slice(0, TEAM):
		team.append(_someone(dex, LURE.NAMES[dex], type_of(dex), HP + HEART_HP * int(hearts.get(dex, 0)), HIT))
	go_down()


func _someone(dex: int, name: String, type: String, hp: int, hit: int) -> Dictionary:
	_next_id += 1
	return {"id": _next_id, "dex": dex, "name": name, "type": type, "at": NOWHERE, "way": Vector2i.DOWN, "hp": hp, "most": hp, "hit": hit}


func you() -> Dictionary:
	return team[0]


# --- The floors ---

func go_down() -> void:
	floor_no += 1
	version += 1
	_open = PackedByteArray()
	_open.resize(WIDE * HIGH)
	_open.fill(0)
	_seen = _open.duplicate()
	rooms = []
	things = {}
	foes = []
	events = []
	stairs = NOWHERE
	chest = NOWHERE
	if floor_no == FLOORS:
		_guards_floor()
	else:
		_random_floor()
	_look_round()


func _random_floor() -> void:
	for i in 6:
		var size := Vector2i(dice.randi_range(4, 7), dice.randi_range(4, 6))
		var corner := Vector2i(i % 3, i / 3) * SECTOR + Vector2i(dice.randi_range(1, SECTOR - 1 - size.x), dice.randi_range(1, SECTOR - 1 - size.y))
		rooms.append(Rect2i(corner, size))
		_dig(rooms[i])
	# Every room can be reached: first a tree of ways between neighbours, then one or two more.
	var ways := [[0, 1], [1, 2], [3, 4], [4, 5], [0, 3], [1, 4], [2, 5]]
	for i in range(ways.size() - 1, 0, -1):
		var k := dice.randi_range(0, i)
		var was: Array = ways[i]
		ways[i] = ways[k]
		ways[k] = was
	var group := range(6)
	var more := dice.randi_range(1, 2)
	for way: Array in ways:
		var a: int = group[way[0]]
		var b: int = group[way[1]]
		if a == b:
			if more == 0:
				continue
			more -= 1
		_dig_way(rooms[way[0]], rooms[way[1]], way[1] - way[0] == 1)
		group = group.map(func(g: int) -> int: return a if g == b else g)
	var start := dice.randi_range(0, 5)
	var goal := (start + dice.randi_range(1, 5)) % 6
	stairs = _in_room(rooms[goal])
	_place_team(_in_room(rooms[start]))
	for i in dice.randi_range(5, 7):
		var at := _in_room(rooms[dice.randi_range(0, 5)])
		if is_free(at) and at != stairs and not things.has(at):
			var what: Array = LYING[dice.randi_range(0, LYING.size() - 1)]
			things[at] = [what[0], dice.randi_range(what[1], what[2])]
	for i in 3 + floor_no:
		_add_foe((start + 1 + i % 5) % 6)


## One way in, and a hall with the guard in front of a chest.
func _guards_floor() -> void:
	rooms = [Rect2i(13, 15, 5, 4), Rect2i(9, 3, 13, 8)]
	for room in rooms:
		_dig(room)
	_dig(Rect2i(15, 11, 1, 4))
	_place_team(Vector2i(15, 17))
	chest = Vector2i(15, 3)
	things = {Vector2i(13, 16): ["lum", 2], Vector2i(17, 16): ["stone", 5]}
	var guard := _someone(GUARD, "Onix", type_of(GUARD), GUARD_HP, GUARD_HIT)
	guard.merge({"at": Vector2i(15, 5), "awake": false, "goal": NOWHERE, "guard": true}, true)
	foes.append(guard)


func _dig(room: Rect2i) -> void:
	for y in range(room.position.y, room.end.y):
		for x in range(room.position.x, room.end.x):
			_open[y * WIDE + x] = 1


## From one room straight to the line between them, along it, and straight into the other.
func _dig_way(a: Rect2i, b: Rect2i, sideways: bool) -> void:
	var from := _in_room(a)
	var to := _in_room(b)
	var cells := [from]
	var line := (a.position.x / SECTOR + 1) * SECTOR if sideways else (a.position.y / SECTOR + 1) * SECTOR
	for corner: Vector2i in ([Vector2i(line, from.y), Vector2i(line, to.y), to] if sideways else [Vector2i(from.x, line), Vector2i(to.x, line), to]):
		while cells[-1] != corner:
			cells.append(cells[-1] + (corner - cells[-1]).sign())
	for at: Vector2i in cells:
		_open[at.y * WIDE + at.x] = 1


func _in_room(room: Rect2i) -> Vector2i:
	return room.position + Vector2i(dice.randi_range(0, room.size.x - 1), dice.randi_range(0, room.size.y - 1))


func _place_team(at: Vector2i) -> void:
	for one in team:
		one.at = NOWHERE
	for one in team:
		one.at = _near(at)


## The nearest free cell.
func _near(at: Vector2i) -> Vector2i:
	var line := [at]
	var known := {at: true}
	while not line.is_empty():
		var here: Vector2i = line.pop_front()
		if is_free(here):
			return here
		for way: Vector2i in WAYS:
			if is_open(here + way) and not known.has(here + way):
				known[here + way] = true
				line.append(here + way)
	return at


func _add_foe(room: int) -> void:
	var at := _in_room(rooms[room])
	if not is_free(at) or sees_team(at):
		return
	var kinds: Array = ON_FLOOR[floor_no]
	var dex: int = kinds[dice.randi_range(0, kinds.size() - 1)]
	var foe := _someone(dex, FOES[dex][0], type_of(dex), FOES[dex][1] + floor_no * 2, FOES[dex][2] + floor_no - 1)
	foe.merge({"at": at, "awake": dice.randf() < 0.5, "goal": NOWHERE, "guard": false}, true)
	foe.way = WAYS[dice.randi_range(0, 3)]
	foes.append(foe)


# --- What is where ---

func is_open(at: Vector2i) -> bool:
	return Rect2i(0, 0, WIDE, HIGH).has_point(at) and _open[at.y * WIDE + at.x] == 1


func is_seen(at: Vector2i) -> bool:
	return Rect2i(0, 0, WIDE, HIGH).has_point(at) and _seen[at.y * WIDE + at.x] == 1


func who_at(at: Vector2i) -> Dictionary:
	for one: Dictionary in team + foes:
		if one.at == at:
			return one
	return {}


func is_free(at: Vector2i) -> bool:
	return is_open(at) and who_at(at).is_empty()


func room_at(at: Vector2i) -> int:
	for i in rooms.size():
		if rooms[i].has_point(at):
			return i
	return -1


static func far(a: Vector2i, b: Vector2i) -> int:
	return absi(a.x - b.x) + absi(a.y - b.y)


func in_sight(a: Vector2i, b: Vector2i) -> bool:
	return far(a, b) <= SIGHT or (room_at(a) >= 0 and room_at(a) == room_at(b))


func sees_team(at: Vector2i) -> bool:
	return team.any(func(one: Dictionary) -> bool: return one.at != NOWHERE and in_sight(at, one.at))


## Everything in the room where you are, and its edge; in a narrow way only what is near.
func _look_round() -> void:
	var at: Vector2i = you().at
	var room := room_at(at)
	var all := rooms[room].grow(1) if room >= 0 else Rect2i(at, Vector2i.ONE).grow(1)
	all = all.merge(Rect2i(at, Vector2i.ONE).grow(1)).intersection(Rect2i(0, 0, WIDE, HIGH))
	for y in range(all.position.y, all.end.y):
		for x in range(all.position.x, all.end.x):
			_seen[y * WIDE + x] = 1


## The first step of the shortest way, round everyone who stands in it. NOWHERE if there is none. You can change places
## with your own, so for you only foes are in the way.
func next_step(from: Vector2i, to: Vector2i, yours := false) -> Vector2i:
	if from == to:
		return NOWHERE
	var taken := {}
	for one: Dictionary in foes if yours else team + foes:
		taken[one.at] = true
	var back := {to: to}
	var line: Array[Vector2i] = [to]
	var i := 0
	while i < line.size(): # from the goal to the start, so that the last step found is the first to take
		var here := line[i]
		i += 1
		for way: Vector2i in WAYS:
			var at := here + way
			if at == from:
				return here if not taken.has(here) else NOWHERE
			if not back.has(at) and is_open(at) and not taken.has(at):
				back[at] = here
				line.append(at)
	return NOWHERE


# --- What you can do. Each returns whether it took a turn ---

func walk(way: Vector2i) -> bool:
	if over != "":
		return false
	version += 1
	var me := you()
	me.way = way
	var to: Vector2i = me.at + way
	if not is_open(to) or to == chest and not foes.is_empty():
		return false
	var there := who_at(to)
	if not there.is_empty():
		if there in foes:
			return false
		there.at = me.at # you change places
	me.at = to
	if things.has(to):
		var what: Array = things[to]
		things.erase(to)
		found[what[0]] = found.get(what[0], 0) + what[1]
		events.append({"kind": "get", "item": what[0], "amount": what[1]})
	if to == chest:
		for id: String in TREASURE:
			found[id] = found.get(id, 0) + TREASURE[id]
		over = "won"
		return true
	_others_go()
	return true


func foe_ahead() -> Dictionary:
	var there := who_at(you().at + you().way)
	return there if there in foes else {}


## Hits what is in front of you, or waits a turn.
func strike() -> bool:
	if over != "":
		return false
	if not foe_ahead().is_empty():
		_hit(you(), foe_ahead(), YOUR_HIT, "You strike")
	_others_go()
	return true


## The first foe in the way you look, or nothing.
func in_line() -> Dictionary:
	for i in range(1, THROW + 1):
		var at: Vector2i = you().at + you().way * i
		if not is_open(at):
			break
		var there := who_at(at)
		if there in foes:
			return there
	return {}


func throw_stone(camp: CAMP) -> bool:
	var on := in_line()
	if over != "" or on.is_empty() or stock("stone", camp) == 0:
		return false
	_take("stone", camp)
	_hit(you(), on, STONE_HIT, "You throw a stone", true)
	_others_go()
	return true


## What you have of something: from home, and found in here.
func stock(id: String, camp: CAMP) -> int:
	return found.get(id, 0) + camp.count(id)


func _take(id: String, camp: CAMP) -> void:
	if found.get(id, 0) > 0:
		found[id] -= 1
		if found[id] == 0:
			found.erase(id)
	else:
		camp.add(id, -1)


## The berry you have most of, or "".
func berry(camp: CAMP) -> String:
	var best := ""
	for id: String in CAMP.BERRIES:
		if stock(id, camp) > (0 if best == "" else stock(best, camp)):
			best = id
	return best


## Whoever needs it most eats a berry.
func eat(camp: CAMP) -> bool:
	var id := berry(camp)
	var who := team[0]
	for one in team:
		if one.hp / float(one.most) < who.hp / float(who.most):
			who = one
	if over != "" or id == "" or who.hp == who.most:
		return false
	_take(id, camp)
	_heal(who, BERRY_HP)
	_others_go()
	return true


## A Trail Bundle: everyone is well again, also who fainted.
func feast(camp: CAMP) -> bool:
	if over != "" or stock("ration", camp) == 0 or (down.is_empty() and team.all(func(one: Dictionary) -> bool: return one.hp == one.most)):
		return false
	_take("ration", camp)
	for one in down:
		one.at = _near(you().at)
		team.append(one)
	down = []
	for one in team:
		_heal(one, one.most)
	_others_go()
	return true


## On the stairs: back to Kindle Hollow with everything you found.
func go_home() -> bool:
	if over != "" or not on_stairs():
		return false
	over = "home"
	return true


func on_stairs() -> bool:
	return you().at == stairs


# --- What the others do ---

func _heal(who: Dictionary, much: int) -> void:
	var more := mini(much, who.most - who.hp)
	who.hp += more
	if more > 0:
		events.append({"kind": "heal", "who": who.id, "amount": more})


func _hit(by: Dictionary, on: Dictionary, much: int, words: String, thrown := false) -> void:
	var times := against(by.type, on.type) if by.type != "" else 1.0
	var amount := maxi(roundi((much + dice.randi_range(-1, 1)) * times), 1)
	if on.at != by.at:
		var gap: Vector2i = on.at - by.at
		by.way = Vector2i(signi(gap.x), 0) if absi(gap.x) >= absi(gap.y) else Vector2i(0, signi(gap.y))
	on.hp = maxi(on.hp - amount, 0)
	if on.has("awake"):
		on.awake = true
	events.append({"kind": "hit", "by": by.id, "on": on.id, "amount": amount, "type": by.type, "thrown": thrown, "left": on.hp,
		"words": words + "." + (" It hits hard!" if times > 1 else " It hardly hurts." if times < 1 else "")})
	if on.hp > 0:
		return
	events.append({"kind": "faint", "who": on.id, "words": ("You fall." if on.dex == 0 else on.name + " faints.")})
	if on in foes:
		foes.erase(on)
	elif on.dex == 0:
		over = "lost"
	else:
		team.erase(on)
		down.append(on)


func _others_go() -> void:
	turns += 1
	version += 1
	_look_round()
	for one: Dictionary in team.slice(1):
		if one.hp > 0:
			_helper_goes(one)
	for foe: Dictionary in foes.duplicate():
		if over == "" and foe.hp > 0:
			_foe_goes(foe)
	if over != "":
		return
	if turns % REST == 0:
		for one in team:
			one.hp = mini(one.hp + 1, one.most)
	if floor_no < FLOORS and turns % NEW_FOE == 0 and foes.size() < MOST_FOES:
		_add_foe(dice.randi_range(0, rooms.size() - 1))


func _beside(at: Vector2i, all: Array) -> Array:
	return all.filter(func(one: Dictionary) -> bool: return far(at, one.at) == 1)


func _helper_goes(one: Dictionary) -> void:
	var near := _beside(one.at, foes)
	if not near.is_empty():
		near.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.hp / against(one.type, a.type) < b.hp / against(one.type, b.type))
		_hit(one, near[0], one.hit, "%s uses %s" % [one.name, MOVES[one.type]])
		return
	# Towards a foe that is close to you, or else behind the one in front.
	var close: Dictionary = {}
	for foe in foes:
		if foe.awake and far(foe.at, you().at) <= SIGHT and in_sight(one.at, foe.at) and (close.is_empty() or far(foe.at, one.at) < far(close.at, one.at)):
			close = foe
	var ahead: Dictionary = team[team.find(one) - 1]
	for to: Vector2i in ([close.at, ahead.at] if not close.is_empty() else [ahead.at]):
		if far(one.at, to) > 1 and _step_to(one, to):
			return


func _step_to(one: Dictionary, to: Vector2i) -> bool:
	var at := next_step(one.at, to)
	if at == NOWHERE or at == chest:
		return false
	one.way = at - one.at
	one.at = at
	return true


func _foe_goes(foe: Dictionary) -> void:
	if not foe.awake:
		if team.any(func(one: Dictionary) -> bool: return far(one.at, foe.at) <= (5 if foe.guard else 2)):
			foe.awake = true
			events.append({"kind": "wake", "who": foe.id, "words": "Onix wakes up. The ground shakes." if foe.guard else ""})
		return
	var near := _beside(foe.at, team)
	if not near.is_empty():
		var on: Dictionary = near[dice.randi_range(0, near.size() - 1)]
		if foe.guard and turns % 2 == 0: # big and slow
			return
		_hit(foe, on, foe.hit, "%s uses %s" % [foe.name, MOVES[foe.type]])
		return
	var nearest: Dictionary = {}
	for one in team:
		if in_sight(foe.at, one.at) and (nearest.is_empty() or far(foe.at, one.at) < far(foe.at, nearest.at)):
			nearest = one
	if not nearest.is_empty():
		_step_to(foe, nearest.at)
		return
	if foe.guard:
		return
	if foe.goal == NOWHERE or foe.goal == foe.at or not _step_to(foe, foe.goal):
		foe.goal = _in_room(rooms[dice.randi_range(0, rooms.size() - 1)])
