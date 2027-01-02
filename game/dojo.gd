extends RefCounted
## The dojo: an open square where your Pokémon train by themselves and get experience every minute (owner, 0.23.0). You
## build it once Riolu lives with you, and make it better with PokéCoins. Who trains leaves your party. No drawing.

const FORMS := preload("res://game/forms.gd")
const GROWTH := preload("res://game/growth.gd")

const RIOLU := 447
const EVERY := 60.0 # seconds
## For each level: how many can train, the most experience one gets a minute, and what it costs (owner).
const LEVELS := [
	{"room": 1, "exp": 25, "price": 0},
	{"room": 2, "exp": 50, "price": 5000},
	{"room": 3, "exp": 75, "price": 10000},
	{"room": 4, "exp": 100, "price": 15000},
]

var level := 1
var hands: Array = [] # who trains, by number
var time := 0.0
var dice := RandomNumberGenerator.new()


func load_from(save: Dictionary) -> void:
	level = clampi(int(save.dojo.get("level", 1)), 1, LEVELS.size())
	hands = Array(save.dojo.get("hands", [])).map(func(dex: float) -> int: return int(dex)).slice(0, LEVELS[-1].room)
	time = clampf(float(save.dojo.get("time", 0)), 0, EVERY)


func store_in(save: Dictionary) -> void:
	save.dojo = {"level": level, "hands": hands.duplicate(), "time": snappedf(time, 0.1)}


func now() -> Dictionary:
	return LEVELS[level - 1]


func finished() -> bool:
	return level >= LEVELS.size()


## Sends one from the party to train, or back. `which` counts the ones that train first.
func assign(which: int, party: Array, growth: GROWTH) -> Array:
	if which < hands.size():
		var back: int = hands.pop_at(which)
		party.append(back)
		return [true, FORMS.name_of(back) + " is back in your party."]
	var dex: int = party[which - hands.size()]
	if hands.size() >= now().room:
		return [false, "There is room for %d Pokémon here." % now().room]
	if growth.of(dex).level >= GROWTH.MOST:
		return [false, "%s can't get any stronger." % FORMS.name_of(dex)]
	party.erase(dex)
	hands.append(dex)
	return [true, FORMS.name_of(dex) + " trains now."]


## One moment of training. Returns who went up a level.
func step(delta: float, growth: GROWTH) -> Array:
	if hands.is_empty():
		time = 0.0
		return []
	time += delta
	if time < EVERY:
		return []
	time -= EVERY
	return hands.filter(func(dex: int) -> bool: return growth.gain(dex, dice.randi_range(0, now().exp)) > 0)


func upgrade(market: RefCounted) -> Array:
	if finished():
		return [false, "The dojo is as good as it gets."]
	var much: int = LEVELS[level].price
	if not market.pay(much):
		return [false, market.short(much)]
	level += 1
	return [true, "%d can train here now, and get up to %d exp a minute." % [now().room, now().exp]]
