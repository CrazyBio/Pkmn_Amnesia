extends RefCounted
## The birdhouse, and the two birds you send there (owner, 0.22.0), which fly out to look for sticks and seeds. They
## leave your party while they live there. No drawing.

const FORMS := preload("res://game/forms.gd")
const KINDLE := preload("res://game/kindle.gd")
const CAMP := preload("res://game/camp.gd")
const LURE := preload("res://game/lure.gd")
const FARM := preload("res://game/farm.gd")
const BOARD := preload("res://game/board.gd")

const COST := {"plank": 8, "stick": 4}
const PERCHES := [Vector2(-22, 8), Vector2(24, 10), Vector2(-8, 20), Vector2(12, 24), Vector2(-34, 22), Vector2(34, 26)]
const REST := 15.0 # seconds at the birdhouse between two flights
const SEARCH := 30.0 # seconds out of sight
const ROOM := 2 # birds
const REACH := 46.0
const FAR := 430.0 # how far off the forest is where they look
const SPEED := 150.0
const HEIGHT := 46.0
const FINDS := [["stick", 0.5], ["seed", 0.3]] # the rest of the flights bring nothing
const MOST_STICKS := 3
const SEEDS := ["oran_seed", "cheri_seed", "lum_seed", "wheat_seed", "flower"]

enum Phase { RESTING, LEAVING, AWAY, RETURNING }

var hearts := {} # from board.gd: these are faster
var built := false
var hands: Array = [] # the birds that live there, by number
var flock: Array[Dictionary] = [] # {dex, phase, time, at, heading, height, goal}
var earned := {} # what there is experience for, and how many of it: see skills.gd
var dice := RandomNumberGenerator.new()


## Why it can't be built now, or "".
func needs(camp: CAMP, everyone: Array) -> String:
	if not FARM.one_of(everyone, FARM.BUILDERS):
		return "You need a Treecko or a Chimchar to help you build."
	if not FARM.can_pay(camp, COST):
		return "It takes 8 planks and 4 sticks. You have %d and %d." % [camp.count("plank"), camp.count("stick")]
	return ""


static func house() -> Vector2:
	return KINDLE.spot("birdhouse")


func build(camp: CAMP) -> void:
	FARM.pay(camp, COST)
	built = true


func load_from(save: Dictionary) -> void:
	built = save.birdhouse
	hands = save.birds.map(func(dex: float) -> int: return int(dex)).slice(0, ROOM)


func store_in(save: Dictionary) -> void:
	save.birdhouse = built
	save.birds = hands.duplicate()


static func eligible(party: Array) -> Array:
	return party.filter(is_bird)


## Sends a bird from the party to the birdhouse, or back. `which` counts the ones that live there first.
func assign(which: int, party: Array) -> Array:
	if which < hands.size():
		var back: int = hands.pop_at(which)
		party.append(back)
		return [true, FORMS.name_of(back) + " is back in your party."]
	if hands.size() >= ROOM:
		return [false, "There is room for %d birds in the birdhouse." % ROOM]
	var dex: int = eligible(party)[which - hands.size()]
	party.erase(dex)
	hands.append(dex)
	return [true, FORMS.name_of(dex) + " looks for sticks and seeds now."]


func actions(player: Vector2) -> Array:
	return [{"id": "birdhouse", "label": "Birdhouse"}] if built and player.distance_to(house()) < REACH else []


static func is_bird(dex: int) -> bool:
	return dex in LURE.BIRDS


## One moment for the birds that live there. Returns what to tell the player, if anything.
func step(delta: float, camp: CAMP) -> String:
	if not built:
		return ""
	flock = flock.filter(func(b: Dictionary) -> bool: return b.dex in hands)
	for dex: int in hands:
		if not flock.any(func(b: Dictionary) -> bool: return b.dex == dex):
			# Not all at once: each new one waits a little longer.
			flock.append({"dex": dex, "phase": Phase.RESTING, "time": -4.0 * flock.size(), "at": house() + PERCHES[flock.size() % PERCHES.size()], "heading": Vector2.DOWN, "height": 0.0, "goal": Vector2.ZERO})
	var words := ""
	for i in flock.size():
		var b := flock[i]
		var perch: Vector2 = house() + PERCHES[i % PERCHES.size()]
		b.time += delta * (BOARD.pace(hearts, b.dex) if b.phase in [Phase.RESTING, Phase.AWAY] else 1.0)
		match b.phase:
			Phase.RESTING:
				b.heading = Vector2.DOWN
				b.at = perch # also when you moved the birdhouse
				if b.time > REST:
					b.goal = _forest()
					_go(b, Phase.LEAVING)
			Phase.LEAVING:
				if _fly(b, b.goal, delta):
					_go(b, Phase.AWAY)
			Phase.AWAY:
				if b.time > SEARCH:
					_go(b, Phase.RETURNING)
			Phase.RETURNING:
				if _fly(b, perch, delta):
					_go(b, Phase.RESTING)
					words = _unload(b.dex, camp)
	return words


## 0 out of sight in the forest, 1 here.
static func shown(b: Dictionary) -> float:
	return 0.0 if b.phase == Phase.AWAY else clampf((FAR - b.at.distance_to(house())) / 60 + 0.1, 0, 1)


func _go(b: Dictionary, next: Phase) -> void:
	b.phase = next
	b.time = 0.0


func _fly(b: Dictionary, to: Vector2, delta: float) -> bool:
	var way: Vector2 = to - b.at
	var gap := way.length()
	b.height = move_toward(b.height, minf(HEIGHT, gap * 0.7), 90 * delta)
	if gap < 3:
		b.at = to
		b.height = 0.0 if b.phase == Phase.RETURNING else b.height
		return true
	b.heading = way / gap
	var pace := clampf(minf(b.time * 300 + 20, gap * 4 + 20 if b.phase == Phase.RETURNING else SPEED), 20, SPEED)
	b.at = b.at.move_toward(to, pace * delta)
	return false


func _forest() -> Vector2:
	var angle := dice.randf_range(0, TAU)
	return house() + Vector2.from_angle(angle) * FAR


func _unload(dex: int, camp: CAMP) -> String:
	var name: String = FORMS.name_of(dex)
	var roll := dice.randf()
	for find: Array in FINDS:
		roll -= find[1]
		if roll < 0:
			var id: String = find[0] if find[0] == "stick" else SEEDS[dice.randi_range(0, SEEDS.size() - 1)]
			var amount := dice.randi_range(1, MOST_STICKS) if id == "stick" else 1
			camp.add(id, amount)
			var what := "item" if id == "stick" else "seed"
			earned[what] = earned.get(what, 0) + amount
			var thing: String = CAMP.ITEMS[id].name.to_lower()
			return "%s brings you %d %s." % [name, amount, thing if amount > 1 else thing.trim_suffix("s")]
	return "%s comes back with nothing." % name