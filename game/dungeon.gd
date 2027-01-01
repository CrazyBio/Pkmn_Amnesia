extends RefCounted
## A dungeon: one of your Pokémon alone on a square floor, while wild ones come at it from all sides. You steer it, and it
## attacks by itself. Beat enough of them and stairs open to the next floor; the last floor has a boss.
## Types, stats and attacks are the real ones, from facts.gd. No drawing: `events` says what happened, for dungeon_view.gd.

const CAMP := preload("res://game/camp.gd")
const GROWTH := preload("res://game/growth.gd")
const FACTS := preload("res://game/facts.gd")

const NAME := "Mossy Cave"
const SIZE := 1000.0 # of the square, in units
const EDGE := 34.0 # nobody comes closer to the wall
const FLOORS := 4 # the last one has the boss
const TO_BEAT := 50 # Pokémon on the first floor
const MORE := 10 # on each floor below
const KEY := "mossy" # its egg and its chest are called after it

const NAMES := {
	10: "Caterpie", 11: "Metapod", 12: "Butterfree", 13: "Weedle", 14: "Kakuna", 15: "Beedrill", 43: "Oddish", 44: "Gloom", 45: "Vileplume",
	46: "Paras", 47: "Parasect", 69: "Bellsprout", 70: "Weepinbell", 71: "Victreebel", 165: "Ledyba", 166: "Ledian", 167: "Spinarak", 168: "Ariados",
	187: "Hoppip", 188: "Skiploom", 189: "Jumpluff", 265: "Wurmple", 266: "Silcoon", 267: "Beautifly", 401: "Kricketot", 402: "Kricketune",
}
const SECOND := [11, 14, 44, 47, 70, 166, 168, 188, 266, 402] # second stage
const THIRD := [12, 15, 45, 71, 189, 267]
const LEGENDS := [] # nobody in this cave
const ON_FLOOR := {
	1: [10, 13, 43, 69, 165, 187, 265, 401],
	2: [10, 13, 43, 46, 69, 167, 187, 11, 14, 44, 402],
	3: [46, 165, 167, 401, 11, 14, 44, 70, 166, 188, 402],
	4: [46, 167, 44, 47, 70, 166, 168, 188, 12, 45, 71, 189, 267],
}
const FOE_LEVEL := {1: 2, 2: 11, 3: 17, 4: 22}
const BOSS := 15
const BOSS_LEVEL := 28
## By stage: 1, 2, 3, and 4 for a legendary one (all but the coins of the last: owner).
const EXP := {1: 10, 2: 25, 3: 50, 4: 500}
const COINS := {1: [0, 10], 2: [10, 25], 3: [25, 50], 4: [50, 100]}
const NO_COINS := 0.4 # the chance of none at all, from the second stage on

const REACH := 72.0 # an attack with the body hits everyone in front of it
const FAR := 190.0 # a special attack flies this far
const BLAST := 30.0 # and hits who is this near to where it lands
const BOLT := 360.0 # units a second
const FOE_REACH := 27.0
const FOE_EVERY := 1.3 # seconds between two attacks of one of them
const FOE_HP := 0.7 # of what the games give them, for there are many
const FOE_HITS := 0.42
const FOE_PACE := 56.0 # units a second, and more for the quick ones; you walk 104 and more
const BURST := 115.0 # A: everyone this near is hit hard and thrown back
const BURST_HITS := 2.0
const BURST_EVERY := 7.0
const BERRY_HP := 0.25 # of all its health
const REGEN := 0.002 # of its health each second, and more from the market
const ROOM := 24.0 # between two of them
const PULL := 74.0 # coins and things this near come to you

const CALM := 1.2 # seconds before the first one comes
const COME_EVERY := 0.62
const AT_ONCE := 11 # on the first floor
const AT_ONCE_MORE := 4 # on each floor below
const COMES_FROM := 390.0 # how far off: just out of sight

const BOSS_HP := 9.0
const BOSS_HITS := 0.6
const BOSS_REACH := 46.0
const BOSS_RESTS := 3.4 # seconds between two charges
const BOSS_AIMS := 0.75 # it stands still first, so you can step aside
const BOSS_CHARGE := 430.0 # units a second
const BOSS_GOES := 0.75 # seconds
const BOSS_FRIENDS := 12 # that come along, one by one
const BOSS_EGG := 0.3 # the chance that it leaves an egg

const RARE := 0.015 # for each one you beat
const RARES := ["oran_seed", "cheri_seed", "lum_seed", "flower", "ration", "egg"]
const BERRY := 0.035 # that one drops a berry

var floor_no := 0
var beaten := 0 # on this floor
var you := {} # {id, dex, name, types, level, stats, moves, at, way, hp, most, moving, next, side}
var foes: Array[Dictionary] = [] # the same, and {stage, boss, push, aim, rests}
var boss := {} # empty until it comes
var bolts: Array[Dictionary] = [] # {at, way, left, move}
var drops: Array[Dictionary] = [] # {at, item ("coin" or a thing), amount, time}
var stairs: Variant = null # a Vector2 once they are open
var goal: Variant = null # where a finger pointed
var coins := 0 # picked up in here
var found := {}
var points := 0 # experience earned in here
var levels := 0
var burst_in := 0.0 # seconds until A works again
var time := 0.0 # on this floor
var events: Array[Dictionary] = []
var over := "" # "won", "lost" or "home"
var dice := RandomNumberGenerator.new()

var _growth: GROWTH
var _plus := {} # what the market adds, by upgrade
var _eggs := 0 # how many more there may be: one for everyone that can still hatch
var _came := 0
var _next_in := CALM
var _next_id := 0


static func types_of(dex: int) -> Array:
	return FACTS.POKEMON[dex].types


## The attacks it knows at a level: the last four it learned.
static func moves_of(dex: int, level: int) -> Array:
	var out := []
	for one: Array in FACTS.POKEMON[dex].learns:
		if one[0] <= level:
			out.erase(one[1])
			out.append(one[1])
	return out.slice(-4) if not out.is_empty() else ["tackle"]


## What the menu says about it.
static func about(dex: int, level: int) -> String:
	return "%s. %s." % [" and ".join(types_of(dex)).capitalize().replace(" And ", " and "), ", ".join(moves_of(dex, level).map(func(move: String) -> String: return FACTS.MOVES[move][0]))]


## Its stats at a level, as the games work them out: [hp, attack, defence, special attack, special defence, speed].
static func stats_of(dex: int, level: int) -> Array:
	var out: Array = FACTS.POKEMON[dex].stats.map(func(b: int) -> int: return 2 * b * level / 100 + 5)
	out[0] += 5 + level
	return out


## How well an attack of one type does against someone: 0, a quarter, half, 1, 2 or 4.
static func against(type: String, types: Array) -> float:
	var out := 1.0
	for other: String in types:
		out *= FACTS.AGAINST[type].get(other, 1.0)
	return out


## What an attack does when it hits, before chance: the formula of the games.
static func damage(by: Dictionary, on: Dictionary, move: String) -> float:
	var m: Array = FACTS.MOVES[move]
	var k := 2 if m[4] else 0
	var out: float = (2.0 * by.level / 5 + 2) * m[2] * by.stats[1 + k] / on.stats[2 + k] / 50 + 2
	return out * (1.5 if m[1] in by.types else 1.0) * against(m[1], on.types)


## The attack that will do most, chance to miss included; `special` for only the ones that fly. "" if nothing works.
static func best_move(by: Dictionary, on: Dictionary, special := false) -> String:
	var best := ""
	var most := 0.0
	for move: String in by.moves:
		if special and not FACTS.MOVES[move][4]:
			continue
		var much: float = damage(by, on, move) * FACTS.MOVES[move][3]
		if much > most:
			most = much
			best = move
	return best


static func stage_of(dex: int) -> int:
	return 4 if dex in LEGENDS else 3 if dex in THIRD else 2 if dex in SECOND else 1


static func to_beat(floor_number: int) -> int:
	return TO_BEAT + MORE * (floor_number - 1)


## `plus` is what the market adds. `eggs` is how many of its eggs could still bring someone new.
func begin(dex: int, name: String, growth: GROWTH, plus := {}, eggs := 0) -> void:
	_growth = growth
	_plus = plus
	_eggs = eggs
	you = _someone(dex, name, growth.of(dex).level)
	you.merge({"moving": false, "next": 0.0})
	you.most = _your_most()
	you.hp = you.most * growth.of(dex).hp
	go_down()


func _someone(dex: int, name: String, level: int) -> Dictionary:
	_next_id += 1
	var stats := stats_of(dex, level)
	return {"id": _next_id, "dex": dex, "name": name, "types": types_of(dex), "level": level, "stats": stats, "moves": moves_of(dex, level), "at": Vector2.ONE * SIZE / 2, "way": Vector2.DOWN, "hp": float(stats[0]), "most": float(stats[0])}


func _plus_of(id: String) -> float:
	return _plus.get(id, 0.0)


func _your_most() -> float:
	return you.stats[0] * (1 + _plus_of("up_hp"))


func go_down() -> void:
	_sweep()
	if floor_no >= FLOORS:
		over = "won"
		return
	floor_no += 1
	beaten = 0
	_came = 0
	_next_in = CALM
	time = 0.0
	foes = []
	bolts = []
	drops = []
	boss = {}
	stairs = null
	goal = null
	you.at = Vector2.ONE * SIZE / 2
	events.append({"kind": "floor"})


func left_to_beat() -> int:
	return to_beat(floor_no) - beaten


func on_stairs() -> bool:
	return stairs != null and you.at.distance_to(stairs) < 30


func go_home() -> void:
	if over == "":
		if stairs != null:
			_sweep()
		over = "won" if beat_boss() else "home"


## What still flies towards you when you leave is yours.
func _sweep() -> void:
	for drop in drops:
		_gets(drop.item, drop.amount)
	drops = []


# --- One moment ---

func step(delta: float, stick: Vector2) -> void:
	if over != "":
		return
	time += delta
	burst_in = maxf(burst_in - delta, 0)
	_walk(delta, stick)
	you.hp = minf(you.hp + you.most * (REGEN + _plus_of("up_regen")) * delta, you.most)
	_send_foes(delta)
	_foes_go(delta)
	if over != "":
		return
	_you_attack(delta)
	_bolts_fly(delta)
	_pick_up(delta)
	_growth.of(you.dex).hp = clampf(you.hp / you.most, 0, 1)


static func speed_of(one: Dictionary) -> float:
	return FACTS.POKEMON[one.dex].stats[5]


func _walk(delta: float, stick: Vector2) -> void:
	var way := stick
	if stick != Vector2.ZERO:
		goal = null
	elif goal != null:
		way = goal - you.at
		if way.length() < 6:
			goal = null
			way = Vector2.ZERO
	you.moving = way != Vector2.ZERO
	if you.moving:
		you.way = way.normalized()
		you.at = _inside(you.at + you.way * Vector2(1, 0.86) * (104 + speed_of(you) * 0.3) * delta * clampf(stick.length() if stick != Vector2.ZERO else 1.0, 0.5, 1))


static func _inside(at: Vector2) -> Vector2:
	return at.clamp(Vector2.ONE * EDGE, Vector2.ONE * (SIZE - EDGE))


func _send_foes(delta: float) -> void:
	if stairs != null:
		return
	_next_in -= delta
	if _next_in > 0:
		return
	_next_in = COME_EVERY
	if _came < to_beat(floor_no):
		if foes.size() < AT_ONCE + AT_ONCE_MORE * (floor_no - 1):
			_came += 1
			var kinds: Array = ON_FLOOR[floor_no]
			_add_foe(kinds[dice.randi_range(0, kinds.size() - 1)], FOE_LEVEL[floor_no])
	elif floor_no == FLOORS and not boss.is_empty() and _came < to_beat(floor_no) + BOSS_FRIENDS and foes.size() < 6:
		_came += 1
		_next_in = 2.5
		_add_foe([13, 14][dice.randi_range(0, 1)], FOE_LEVEL[floor_no])


## From any side, just out of sight, and never through the wall.
func _add_foe(dex: int, level: int) -> Dictionary:
	var foe := _someone(dex, NAMES[dex], level)
	foe.most *= FOE_HP
	foe.hp = foe.most
	foe.merge({"stage": stage_of(dex), "boss": false, "push": Vector2.ZERO, "next": dice.randf_range(0.3, 0.9), "aim": 0.0, "rests": BOSS_RESTS})
	var best: Vector2 = you.at
	for i in 12:
		var at := _inside(you.at + Vector2.from_angle(dice.randf_range(0, TAU)) * COMES_FROM)
		if at.distance_to(you.at) > best.distance_to(you.at):
			best = at
		if best.distance_to(you.at) > COMES_FROM * 0.75:
			break
	foe.at = best
	foes.append(foe)
	return foe


func _boss_comes() -> void:
	boss = _add_foe(BOSS, BOSS_LEVEL)
	boss.boss = true
	boss.most *= BOSS_HP / FOE_HP
	boss.hp = boss.most
	_next_in = 4.0
	events.append({"kind": "boss", "words": "A giant Beedrill dives out of the dark!"})


func _foes_go(delta: float) -> void:
	for i in foes.size():
		var foe := foes[i]
		foe.next -= delta
		if foe.push != Vector2.ZERO: # thrown back
			foe.at = _inside(foe.at + foe.push * delta)
			foe.push = foe.push.move_toward(Vector2.ZERO, 900 * delta)
			continue
		if foe.boss and _charges(foe, delta):
			continue
		var gap: Vector2 = you.at - foe.at
		var reach := BOSS_REACH if foe.boss else FOE_REACH
		if gap.length() > reach * 0.85:
			foe.way = gap.normalized()
			foe.at += foe.way * (FOE_PACE + speed_of(foe) * 0.45) * delta
		if gap.length() < reach and foe.next <= 0:
			foe.next = FOE_EVERY
			_foe_hits(foe, 1.0)
			if over != "":
				return
	for i in foes.size(): # nobody stands on top of another
		for k in range(i + 1, foes.size()):
			var apart: Vector2 = foes[i].at - foes[k].at
			var room := ROOM * (1.7 if foes[i].boss or foes[k].boss else 1.0)
			var far := apart.length()
			if far < room:
				var push := (apart / far if far > 0.01 else Vector2.RIGHT) * (room - far) / 2
				foes[i].at = _inside(foes[i].at + push * (0.2 if foes[i].boss else 1.0))
				foes[k].at = _inside(foes[k].at - push * (0.2 if foes[k].boss else 1.0))


## The boss looks at you, stands still, and then flies straight on. Returns whether it is busy with that.
func _charges(foe: Dictionary, delta: float) -> bool:
	if foe.aim > 0:
		foe.aim -= delta
		if foe.aim > BOSS_GOES:
			return true
		foe.at = _inside(foe.at + foe.way * BOSS_CHARGE * delta)
		if foe.next <= 0 and foe.at.distance_to(you.at) < BOSS_REACH:
			foe.next = FOE_EVERY
			_foe_hits(foe, 1.6)
		return true
	foe.rests -= delta
	if foe.rests <= 0 and foe.at.distance_to(you.at) < 330:
		foe.rests = BOSS_RESTS
		foe.aim = BOSS_AIMS + BOSS_GOES
		foe.way = foe.at.direction_to(you.at)
		foe.next = 0.0
		return true
	return false


func _foe_hits(foe: Dictionary, harder: float) -> void:
	var move := best_move(foe, you)
	if move == "":
		return
	if dice.randi_range(1, 100) > FACTS.MOVES[move][3]:
		events.append({"kind": "hit", "by": foe.id, "on": you.id, "amount": 0, "type": FACTS.MOVES[move][1]})
		return
	var much: float = damage(foe, you, move) * (BOSS_HITS if foe.boss else FOE_HITS) * harder * dice.randf_range(0.85, 1.0) / (1 + _plus_of("up_defense"))
	you.hp -= much
	events.append({"kind": "hit", "by": foe.id, "on": you.id, "amount": maxi(roundi(much), 1), "type": FACTS.MOVES[move][1]})
	if you.hp <= 0:
		you.hp = 0.0
		_growth.of(you.dex).hp = 0.0
		over = "lost"
		events.append({"kind": "faint", "who": you.id, "words": you.name + " can't go on."})


# --- Your attacks ---

## Seconds between two attacks: the quick ones are quicker.
func every() -> float:
	return clampf(1.0 - speed_of(you) / 260, 0.45, 0.95)


func nearest() -> Dictionary:
	var out := {}
	for foe in foes:
		if out.is_empty() or foe.at.distance_squared_to(you.at) < out.at.distance_squared_to(you.at):
			out = foe
	return out


func _you_attack(delta: float) -> void:
	you.next -= delta
	if you.next > 0:
		return
	var on := nearest()
	if on.is_empty():
		return
	var gap: Vector2 = on.at - you.at
	var close := gap.length() < REACH + (16 if on.boss else 0)
	if not close and gap.length() > FAR:
		return
	var move := best_move(you, on, not close)
	if move == "":
		return
	you.next = every()
	var m: Array = FACTS.MOVES[move]
	if m[4]:
		bolts.append({"at": you.at, "way": gap.normalized(), "left": FAR * 1.25, "move": move})
		events.append({"kind": "shoot", "type": m[1], "way": gap.normalized()})
		return
	events.append({"kind": "swing", "type": m[1], "way": gap.normalized(), "move": m[0]})
	for foe in foes.duplicate():
		var to: Vector2 = foe.at - you.at
		if to.length() < REACH + (16 if foe.boss else 0) and to.dot(gap) >= 0:
			_hit(foe, move, 1.0, to.normalized() * 90)


func _bolts_fly(delta: float) -> void:
	for bolt in bolts.duplicate():
		bolt.at += bolt.way * BOLT * delta
		bolt.left -= BOLT * delta
		var lands: bool = foes.any(func(foe: Dictionary) -> bool: return foe.at.distance_to(bolt.at) < (34 if foe.boss else 18))
		if lands:
			events.append({"kind": "blast", "at": bolt.at, "type": FACTS.MOVES[bolt.move][1]})
			for foe in foes.duplicate():
				if foe.at.distance_to(bolt.at) < BLAST + (18 if foe.boss else 0):
					_hit(foe, bolt.move, 1.0, bolt.way * 70)
		if lands or bolt.left <= 0:
			bolts.erase(bolt)


## A: everyone round you is hit hard and thrown back.
func burst() -> bool:
	if over != "" or burst_in > 0:
		return false
	burst_in = BURST_EVERY
	var near := foes.filter(func(foe: Dictionary) -> bool: return foe.at.distance_to(you.at) < BURST + (16 if foe.boss else 0))
	events.append({"kind": "burst", "type": you.types[0]})
	for foe: Dictionary in near:
		var move := best_move(you, foe)
		_hit(foe, move if move != "" else "tackle", BURST_HITS, you.at.direction_to(foe.at) * 380, true)
	return true


func _hit(foe: Dictionary, move: String, harder: float, push: Vector2, surely := false) -> void:
	var m: Array = FACTS.MOVES[move]
	var does := damage(you, foe, move)
	if does <= 0 or not surely and dice.randi_range(1, 100) > m[3]:
		events.append({"kind": "hit", "by": you.id, "on": foe.id, "amount": 0, "type": m[1]})
		return
	does *= harder * dice.randf_range(0.85, 1.0) * (1 + _plus_of("up_damage"))
	foe.hp -= does
	if not foe.boss:
		foe.push = push
	events.append({"kind": "hit", "by": you.id, "on": foe.id, "amount": maxi(roundi(does), 1), "type": m[1], "good": against(m[1], foe.types) > 1})
	if foe.hp <= 0:
		_beat(foe)


func _beat(foe: Dictionary) -> void:
	foes.erase(foe)
	beaten = mini(beaten + 1, to_beat(floor_no))
	events.append({"kind": "faint", "who": foe.id, "words": ""})
	_drop(foe)
	_earn(EXP[foe.stage])
	if foe.boss:
		_boss_falls(foe)
	elif beaten >= to_beat(floor_no) and boss.is_empty() and stairs == null:
		if floor_no == FLOORS:
			_boss_comes()
		else:
			_open_stairs(_somewhere())


func _earn(amount: int) -> void:
	var much := _more(amount, "up_exp")
	points += much
	var up := _growth.gain(you.dex, much)
	if up == 0:
		return
	levels += up
	var was: float = you.hp / you.most
	you.level = _growth.of(you.dex).level
	you.stats = stats_of(you.dex, you.level)
	you.moves = moves_of(you.dex, you.level)
	you.most = _your_most()
	you.hp = you.most * was
	events.append({"kind": "level", "level": you.level})


## An amount with what the market adds. Parts of one count as a chance of one.
func _more(amount: int, id: String) -> int:
	return int(amount * (1 + _plus_of(id)) + dice.randf()) if _plus_of(id) > 0 else amount


func coins_from(stage: int) -> int:
	if stage > 1 and dice.randf() < NO_COINS:
		return 0
	return dice.randi_range(COINS[stage][0], COINS[stage][1])


func _drop(foe: Dictionary) -> void:
	var much := COINS[3][1] as int if foe.boss else coins_from(foe.stage)
	if much > 0:
		_lay(foe.at, "coin", _more(much, "up_coins"))
	if dice.randf() < BERRY:
		_lay(foe.at, CAMP.BERRIES[dice.randi_range(0, 2)], 1)
	if dice.randf() < RARE * (1 + _plus_of("up_rare")):
		var kind: String = RARES[dice.randi_range(0, RARES.size() - 1)]
		if kind != "egg":
			_lay(foe.at, kind, 1)
		elif _eggs > 0:
			_lay_egg(foe.at)


func _lay(at: Vector2, item: String, amount: int) -> void:
	drops.append({"at": _inside(at + Vector2.from_angle(dice.randf_range(0, TAU)) * 9), "item": item, "amount": amount, "time": 0.0})


func _lay_egg(at: Vector2) -> void:
	_eggs -= 1
	_lay(at, KEY + "_egg", 1)


## It leaves a chest, sometimes an egg, and a way out. Who is still there runs away.
func _boss_falls(foe: Dictionary) -> void:
	for other in foes:
		events.append({"kind": "faint", "who": other.id, "words": ""})
	foes = []
	_lay(foe.at, KEY + "_chest", 1)
	if _eggs > 0 and dice.randf() < BOSS_EGG * (1 + _plus_of("up_rare")):
		_lay_egg(foe.at + Vector2(26, 8))
	_open_stairs(_inside(foe.at + Vector2(0, -90) if foe.at.y > 200 else foe.at + Vector2(0, 90)))


func beat_boss() -> bool:
	return floor_no == FLOORS and stairs != null


func _somewhere() -> Vector2:
	for i in 20:
		var at := Vector2(dice.randf_range(120, SIZE - 120), dice.randf_range(120, SIZE - 120))
		if at.distance_to(you.at) > 170 and at.distance_to(you.at) < 480:
			return at
	return Vector2.ONE * SIZE / 2


func _open_stairs(at: Vector2) -> void:
	stairs = at
	bolts = []
	events.append({"kind": "stairs", "words": "The way out is open." if floor_no == FLOORS else "Stairs open up in the moss."})


## Coins and things come to you when you are near, and all of them once the floor is done.
func _pick_up(delta: float) -> void:
	for drop in drops.duplicate():
		drop.time += delta
		var far: float = drop.at.distance_to(you.at)
		if drop.time < 0.35 or far > PULL and stairs == null:
			continue
		drop.at = drop.at.move_toward(you.at, (260 if far < PULL else 520) * delta)
		if far > 14:
			continue
		drops.erase(drop)
		_gets(drop.item, drop.amount)
		events.append({"kind": "get", "item": drop.item, "amount": drop.amount})


func _gets(item: String, amount: int) -> void:
	if item == "coin":
		coins += amount
	else:
		found[item] = found.get(item, 0) + amount


# --- What you have with you ---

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


func eat(camp: CAMP) -> bool:
	var id := berry(camp)
	if over != "" or id == "" or you.hp > you.most - 1:
		return false
	_take(id, camp)
	_heal(BERRY_HP)
	return true


## A Trail Bundle: completely well again.
func feast(camp: CAMP) -> bool:
	if over != "" or stock("ration", camp) == 0 or you.hp > you.most - 1:
		return false
	_take("ration", camp)
	_heal(1.0)
	return true


func _heal(part: float) -> void:
	var was: float = you.hp
	you.hp = minf(you.hp + you.most * part, you.most)
	events.append({"kind": "heal", "amount": maxi(roundi(you.hp - was), 1)})
