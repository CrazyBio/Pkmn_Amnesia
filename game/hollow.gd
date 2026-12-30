extends RefCounted
## Rules for one expedition. No nodes and no drawing, so tests can run it headless.
## Everything moves when the Keeper does: player action -> followers -> wild creatures -> upkeep.

const SPECIES := preload("res://game/species.gd")
const W := 40
const H := 28
const SIGHT := 6
const FLOORS := 3
const MAX_TEAM := 3
const OIL_MAX := 320
const DIRS: Array[Vector2i] = [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]

enum Tile { WALL, FLOOR, STAIRS }
enum Mood { CALM, HOSTILE, PARTY }

class Actor:
	var id: int
	var species: String
	var mood: int
	var pos: Vector2i
	var hp: int
	var max_hp: int
	var power: int
	var stun := 0
	var guard := 0
	var cooldown := 0
	var trust := 0
	var drew_blood := false
	func alive() -> bool:
		return hp > 0

var rng := RandomNumberGenerator.new()
var floor_no := 0
var tiles := PackedByteArray()
var explored := PackedByteArray()
var visible := {}
var rooms: Array[Rect2i] = []
var actors: Array[Actor] = []
var keeper: Actor
var facing := Vector2i.DOWN
var items := {} # Vector2i -> "berry" | "amber" | "oil"
var traps := {} # Vector2i -> revealed
var berries := 2
var amber := 0
var oil := OIL_MAX
var turn := 0
var recruited: Array[String] = [] # befriended on this run
var knocked_out: Array[String] = []
## What happened since the view last looked. {t: "hit"|"heal"|"join"|"ko"|"say"|"skill", ...}
var events: Array[Dictionary] = []
var _next_id := 1


func start(seed_value: int, team: Array) -> void:
	rng.seed = seed_value
	keeper = _make("keeper", Mood.PARTY)
	actors = [keeper]
	for species: String in team.slice(0, MAX_TEAM):
		actors.append(_make(species, Mood.PARTY))
	next_floor()


func next_floor() -> void:
	floor_no += 1
	var party := followers()
	actors = [keeper]
	actors.append_array(party)
	_dig()
	keeper.pos = _center(rooms[0])
	tiles[_i(_center(rooms[-1]))] = Tile.STAIRS
	for a in party:
		a.pos = _free_near(keeper.pos)
	_populate()
	_look()
	say("Floor %d of %d" % [floor_no, FLOORS])


# --- Queries -----------------------------------------------------------------

func tile(p: Vector2i) -> int:
	return tiles[_i(p)] if inside(p) else Tile.WALL

func inside(p: Vector2i) -> bool:
	return p.x >= 0 and p.y >= 0 and p.x < W and p.y < H

func is_explored(p: Vector2i) -> bool:
	return inside(p) and explored[_i(p)] == 1

func actor_at(p: Vector2i) -> Actor:
	for a in actors:
		if a.pos == p and a.alive():
			return a
	return null

func followers() -> Array[Actor]:
	var out: Array[Actor] = []
	for a in actors:
		if a != keeper and a.mood == Mood.PARTY and a.alive():
			out.append(a)
	return out

func on_stairs() -> bool:
	return tile(keeper.pos) == Tile.STAIRS

func threat_visible() -> bool:
	for a in actors:
		if a.mood == Mood.HOSTILE and a.alive() and visible.has(a.pos):
			return true
	return false

func is_over() -> bool:
	return not keeper.alive()


# --- Player actions: each returns true when it used up a turn ------------------

func move(dir: Vector2i) -> bool:
	facing = dir
	var to := keeper.pos + dir
	if is_over() or tile(to) == Tile.WALL:
		return false
	var other := actor_at(to)
	if other != null:
		if other.mood != Mood.PARTY:
			return false # just turn to face it
		other.pos = keeper.pos # swap places
	keeper.pos = to
	_step_on(to)
	_end_turn()
	return true


func attack() -> bool:
	if is_over():
		return false
	var other := actor_at(keeper.pos + facing)
	if other == null or other.mood == Mood.PARTY:
		events.append({"t": "swing", "id": keeper.id})
	else:
		_strike(keeper, other, keeper.power)
	_end_turn()
	return true


func wait_turn() -> bool:
	if is_over():
		return false
	_end_turn()
	return true


## Offers a berry to the creature in front, or eats it.
func use_berry() -> bool:
	if is_over():
		return false
	if berries <= 0:
		say("No berries left")
		return false
	var other := actor_at(keeper.pos + facing)
	if other != null and other.mood != Mood.PARTY:
		if SPECIES.DATA[other.species].befriend != "feed":
			say("%s isn't interested in food" % SPECIES.DATA[other.species].name)
			return false
		berries -= 1
		_befriend(other)
	else:
		var target := other if other != null else keeper
		if target.hp >= target.max_hp:
			say("Already at full health")
			return false
		berries -= 1
		_heal(target, 12)
	_end_turn()
	return true


func use_skill(index: int) -> bool:
	var team := followers()
	if is_over() or index < 0 or index >= team.size():
		return false
	var kin := team[index]
	var data: Dictionary = SPECIES.DATA[kin.species]
	if kin.cooldown > 0:
		say("%s needs %d more turns" % [data.name, kin.cooldown])
		return false
	var targets: Array[Actor] = []
	for a in actors:
		if a.mood == Mood.HOSTILE and a.alive() and visible.has(a.pos) and _dist(a.pos, kin.pos) <= 5:
			targets.append(a)
	match data.skill_id:
		"guard":
			for a in actors:
				if a.mood == Mood.PARTY:
					a.guard = 4
		"skim":
			if targets.is_empty():
				say("No target close enough")
				return false
			targets.sort_custom(func(a: Actor, b: Actor) -> bool: return _dist(a.pos, kin.pos) < _dist(b.pos, kin.pos))
			_strike(kin, targets[0], 9)
		"chime":
			if targets.is_empty():
				say("No target close enough")
				return false
			for a in targets:
				a.stun = 3
	events.append({"t": "skill", "id": kin.id, "skill": data.skill_id})
	say("%s used %s" % [data.name, data.skill])
	kin.cooldown = 9 # upkeep takes one off straight away
	_end_turn()
	return true


## Next step of the walk to a tapped tile, or ZERO when there is none.
func travel_dir(to: Vector2i) -> Vector2i:
	if not is_explored(to) or tile(to) == Tile.WALL:
		return Vector2i.ZERO
	return _path_step(keeper.pos, to, true)


# --- Turn processing -----------------------------------------------------------

func _end_turn() -> void:
	turn += 1
	_look()
	for a in followers():
		if a.stun == 0:
			_follower_act(a)
	for a in actors.duplicate():
		if keeper.alive() and a.alive() and a.mood != Mood.PARTY and a.stun == 0:
			_wild_act(a)
	_check_trust()
	for a in actors:
		a.stun = maxi(0, a.stun - 1)
		a.guard = maxi(0, a.guard - 1)
		a.cooldown = maxi(0, a.cooldown - 1)
	if keeper.alive():
		oil = maxi(0, oil - 1)
		if oil == 40:
			say("The lantern is running low")
		if oil == 0 and turn % 3 == 0:
			_hurt(keeper, 1, null)
	actors = actors.filter(func(a: Actor) -> bool: return a.alive() or a == keeper)
	_look()


func _follower_act(a: Actor) -> void:
	var foe := _nearest(a.pos, [Mood.HOSTILE], 5)
	if foe != null and _dist(a.pos, foe.pos) == 1:
		_strike(a, foe, a.power)
	elif foe != null and _dist(keeper.pos, foe.pos) <= 4:
		_walk(a, foe.pos)
	elif _dist(a.pos, keeper.pos) > 1:
		_walk(a, keeper.pos)


func _wild_act(a: Actor) -> void:
	if a.mood == Mood.HOSTILE:
		var prey := _nearest(a.pos, [Mood.PARTY], SIGHT)
		if prey != null and _dist(a.pos, prey.pos) == 1:
			_strike(a, prey, a.power)
			return
		if prey != null and _sees(a.pos, prey.pos):
			_walk(a, prey.pos)
			return
	elif _dist(a.pos, keeper.pos) <= 1:
		return # calm creatures hold still when you come close
	if rng.randf() < 0.35:
		var to := a.pos + DIRS[rng.randi() % 4]
		if tile(to) == Tile.FLOOR and actor_at(to) == null:
			a.pos = to


func _check_trust() -> void:
	for a in actors:
		if a.alive() and a.mood == Mood.CALM and SPECIES.DATA[a.species].befriend == "wait":
			if _dist(a.pos, keeper.pos) == 1:
				a.trust += 1
				if a.trust >= 3:
					_befriend(a)
				else:
					events.append({"t": "trust", "id": a.id})
			else:
				a.trust = 0


func _strike(from: Actor, to: Actor, power: int) -> void:
	events.append({"t": "lunge", "id": from.id, "at": to.pos})
	if to.mood == Mood.CALM:
		to.mood = Mood.HOSTILE
	var amount := maxi(1, power + rng.randi_range(-1, 1))
	if to.guard > 0:
		amount = ceili(amount / 2.0)
	if from.mood == Mood.HOSTILE:
		from.drew_blood = true
	_hurt(to, amount, from)


func _hurt(a: Actor, amount: int, from: Actor) -> void:
	a.hp = maxi(0, a.hp - amount)
	events.append({"t": "hit", "id": a.id, "pos": a.pos, "n": amount})
	if a.alive():
		return
	if a == keeper:
		say("The lantern goes out...")
	elif a.mood == Mood.PARTY:
		knocked_out.append(a.species)
		events.append({"t": "ko", "id": a.id, "pos": a.pos})
		say("%s went back to camp to rest" % SPECIES.DATA[a.species].name)
	elif from != null and SPECIES.DATA[a.species].befriend == "unhurt" and not a.drew_blood:
		a.hp = 1
		_befriend(a)
	else:
		events.append({"t": "ko", "id": a.id, "pos": a.pos})
		if not items.has(a.pos) and tile(a.pos) == Tile.FLOOR:
			items[a.pos] = "amber"


func _befriend(a: Actor) -> void:
	recruited.append(a.species)
	events.append({"t": "join", "id": a.id, "pos": a.pos})
	var label: String = SPECIES.DATA[a.species].name
	if followers().size() < MAX_TEAM:
		a.mood = Mood.PARTY
		a.hp = a.max_hp
		a.stun = 0
		say("%s joined you!" % label)
	else:
		a.hp = 0
		say("%s will wait at camp!" % label)


func _heal(a: Actor, amount: int) -> void:
	var gained := mini(amount, a.max_hp - a.hp)
	a.hp += gained
	events.append({"t": "heal", "id": a.id, "pos": a.pos, "n": gained})


func _step_on(p: Vector2i) -> void:
	if items.has(p):
		match items[p]:
			"berry":
				berries += 1
				say("Found a glowberry")
			"amber":
				amber += rng.randi_range(4, 9)
				say("Picked up amber")
			"oil":
				oil = mini(OIL_MAX, oil + 120)
				say("Refilled the lantern")
		items.erase(p)
	if traps.has(p) and not traps[p]:
		traps[p] = true
		say("A thorn snare!")
		_hurt(keeper, 4, null)


func say(text: String) -> void:
	events.append({"t": "say", "text": text})


# --- Movement helpers ------------------------------------------------------------

func _walk(a: Actor, to: Vector2i) -> void:
	var step := _path_step(a.pos, to, false)
	var next := a.pos + step
	if step != Vector2i.ZERO and actor_at(next) == null:
		a.pos = next


## Breadth-first search, returns the first step. Occupied tiles are avoided, except the goal.
func _path_step(from: Vector2i, to: Vector2i, known_only: bool) -> Vector2i:
	if from == to:
		return Vector2i.ZERO
	var blocked := {}
	for a in actors:
		if a.alive() and a.pos != to and not (known_only and a.mood == Mood.PARTY):
			blocked[a.pos] = true
	# Search from the goal, so the first neighbour of `from` reached is on a shortest path.
	var queue: Array[Vector2i] = [to]
	var seen := {to: true}
	var head := 0
	while head < queue.size():
		var p := queue[head]
		head += 1
		for d in DIRS:
			var q := p + d
			if q == from:
				return p - from
			if seen.has(q) or tile(q) == Tile.WALL or blocked.has(q) or (known_only and not is_explored(q)):
				continue
			seen[q] = true
			queue.append(q)
	return Vector2i.ZERO


func _nearest(from: Vector2i, moods: Array, reach: int) -> Actor:
	var best: Actor = null
	for a in actors:
		if a.alive() and a.mood in moods and _dist(a.pos, from) <= reach:
			if best == null or _dist(a.pos, from) < _dist(best.pos, from):
				best = a
	return best


func _dist(a: Vector2i, b: Vector2i) -> int:
	return absi(a.x - b.x) + absi(a.y - b.y)


func _look() -> void:
	visible.clear()
	for y in range(-SIGHT, SIGHT + 1):
		for x in range(-SIGHT, SIGHT + 1):
			var p := keeper.pos + Vector2i(x, y)
			if inside(p) and x * x + y * y <= SIGHT * SIGHT + 4 and _sees(keeper.pos, p):
				visible[p] = true
				explored[_i(p)] = 1


## Line of sight: walls block what is behind them, but are seen themselves.
func _sees(a: Vector2i, b: Vector2i) -> bool:
	var steps := maxi(absi(b.x - a.x), absi(b.y - a.y))
	for s in range(1, steps):
		var p := Vector2i((Vector2(a).lerp(Vector2(b), float(s) / steps)).round())
		if tile(p) == Tile.WALL:
			return false
	return true


# --- Digging and filling a floor ---------------------------------------------------

func _dig() -> void:
	tiles.resize(W * H)
	tiles.fill(Tile.WALL)
	explored.resize(W * H)
	explored.fill(0)
	items.clear()
	traps.clear()
	rooms.clear()
	# A 3x2 grid of cells, one random room in each, joined to its neighbours.
	var cell := Vector2i(W / 3, H / 2)
	for cy in 2:
		for cx in 3:
			var size := Vector2i(rng.randi_range(5, cell.x - 3), rng.randi_range(5, cell.y - 3))
			var slack := cell - size - Vector2i(2, 2)
			var at := Vector2i(cx, cy) * cell + Vector2i(1 + rng.randi_range(0, slack.x), 1 + rng.randi_range(0, slack.y))
			var room := Rect2i(at, size)
			rooms.append(room)
			for y in range(room.position.y, room.end.y):
				for x in range(room.position.x, room.end.x):
					tiles[_i(Vector2i(x, y))] = Tile.FLOOR
			# Knock corners in so rooms don't read as boxes.
			for corner: Vector2i in [room.position, Vector2i(room.end.x - 1, room.position.y), Vector2i(room.position.x, room.end.y - 1), room.end - Vector2i.ONE]:
				if rng.randf() < 0.6:
					tiles[_i(corner)] = Tile.WALL
	var sure := rng.randi() % 3 # one vertical link always exists, so every room is reachable
	for cy in 2:
		for cx in 2:
			_corridor(_center(rooms[cy * 3 + cx]), _center(rooms[cy * 3 + cx + 1]))
	for cx in 3:
		if cx == sure or rng.randf() < 0.45:
			_corridor(_center(rooms[cx]), _center(rooms[cx + 3]))
	# Start and stairs rooms are the first and last of a shuffled list.
	for i in range(rooms.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp := rooms[i]
		rooms[i] = rooms[j]
		rooms[j] = tmp


func _corridor(a: Vector2i, b: Vector2i) -> void:
	var p := a
	var x_first := rng.randf() < 0.5
	while p != b:
		tiles[_i(p)] = Tile.FLOOR
		if (x_first and p.x != b.x) or p.y == b.y:
			p.x += signi(b.x - p.x)
		else:
			p.y += signi(b.y - p.y)


func _populate() -> void:
	# One of each befriendable species per floor, plus Husks that get more common deeper down.
	for species: String in ["tufflo", "skerrit", "ummel"]:
		_spawn(species)
	for i in 2 + floor_no:
		_spawn("husk")
	for kind: String in ["berry", "berry", "amber", "amber", "amber", "oil"]:
		var p := _random_floor(false)
		items[p] = kind
	for i in 2 + floor_no:
		traps[_random_floor(false)] = false


func _spawn(species: String) -> void:
	var a := _make(species, SPECIES.DATA[species].mood)
	a.max_hp += (floor_no - 1) * 2
	a.hp = a.max_hp
	a.pos = _random_floor(true)
	actors.append(a)


func _random_floor(skip_start: bool) -> Vector2i:
	while true:
		var room := rooms[rng.randi_range(1 if skip_start else 0, rooms.size() - 1)]
		var p := Vector2i(rng.randi_range(room.position.x, room.end.x - 1), rng.randi_range(room.position.y, room.end.y - 1))
		if tile(p) == Tile.FLOOR and actor_at(p) == null and not items.has(p) and not traps.has(p):
			return p
	return Vector2i.ZERO


func _free_near(p: Vector2i) -> Vector2i:
	for r in range(1, 5):
		for y in range(-r, r + 1):
			for x in range(-r, r + 1):
				var q := p + Vector2i(x, y)
				if tile(q) == Tile.FLOOR and not actors.any(func(a: Actor) -> bool: return a.pos == q):
					return q
	return p


func _make(species: String, mood: int) -> Actor:
	var data: Dictionary = SPECIES.DATA[species]
	var a := Actor.new()
	a.id = _next_id
	_next_id += 1
	a.species = species
	a.mood = mood
	a.max_hp = data.hp
	a.hp = data.hp
	a.power = data.power
	a.pos = Vector2i(-1, -1)
	return a


func _center(r: Rect2i) -> Vector2i:
	return r.position + r.size / 2

func _i(p: Vector2i) -> int:
	return p.y * W + p.x
