extends RefCounted
## Combee's shop, The Honey Pot (owner, 0.21.0: a store for Combee to get honey; the name, the look and what honey is for
## are ours). Combee fills a hive with honey by itself, faster with flower beds. You take it there and put it in a
## bowl (camp.gd), or trade it for a treat that gives one of your Pokémon a heart. No drawing.

const FORMS := preload("res://game/forms.gd")
const CAMP := preload("res://game/camp.gd")
const KINDLE := preload("res://game/kindle.gd")
const BOARD := preload("res://game/board.gd")

const COMBEE := 415
const TIME := 120.0 # seconds for one honey
const PER_FLOWER := 0.1 # this much faster for each flower bed
const FLOWERS := 10 # that count
const QUEEN := 2.0 # times as fast, once Combee has evolved
const ROOM := 5 # honey in the hive at first, and this much more with each upgrade (owner, 0.23.0)
const UPGRADE := 5000 # PokéCoins for each (owner)
const TREAT := 5 # honey for the first heart, and this much more for each next one (owner, 0.22.0)
const MOST_HEARTS := 3 # that treats can give; the others come from the notice board (owner, 0.22.0)
const REACH := 56.0

var honey := 0 # in the hive
var time := 0.0
var bigger := 0 # how many upgrades the hive has


func load_from(save: Dictionary) -> void:
	bigger = maxi(int(save.honey.get("bigger", 0)), 0)
	honey = maxi(int(save.honey.get("honey", 0)), 0) # what was made when there was more room stays
	time = clampf(float(save.honey.get("time", 0)), 0, TIME)


func store_in(save: Dictionary) -> void:
	save.honey = {"honey": honey, "time": snappedf(time, 0.1), "bigger": bigger}


static func is_queen() -> bool:
	return FORMS.of(COMBEE) != COMBEE


func room() -> int:
	return ROOM * (1 + bigger)


## Room for five more.
func upgrade(market: RefCounted) -> Array:
	if not market.pay(UPGRADE):
		return [false, market.short(UPGRADE)]
	bigger += 1
	return [true, "The hive has room for %d honey now." % room()]


static func pace(flowers: int) -> float:
	return (1 + PER_FLOWER * mini(flowers, FLOWERS)) * (QUEEN if is_queen() else 1.0)


func step(delta: float, flowers: int) -> void:
	if honey >= room():
		time = 0.0
		return
	time += delta * pace(flowers)
	while time >= TIME and honey < room():
		time -= TIME
		honey += 1


func take(camp: CAMP) -> String:
	var many := honey
	camp.add("honey", many)
	honey = 0
	return "%d honey. You have %d." % [many, camp.count("honey")]


## What the next heart of one that has `hearts` costs.
static func price(hearts: int) -> int:
	return TREAT * (hearts + 1)


## Gives one of your Pokémon a treat. `hearts` is the list of board.gd.
func treat(dex: int, hearts: Dictionary, camp: CAMP) -> Array:
	var has: int = hearts.get(dex, 0)
	var name := FORMS.name_of(dex)
	if has >= BOARD.HEARTS:
		return [false, "%s has every heart there is." % name]
	if has >= MOST_HEARTS:
		return [false, "Treats give %d hearts at most. %s earns more at the notice board." % [MOST_HEARTS, name]]
	if camp.count("honey") < price(has):
		return [false, "This treat takes %d honey. You have %d." % [price(has), camp.count("honey")]]
	camp.add("honey", -price(has))
	hearts[dex] = has + 1
	return [true, "%s licks it all up. That is a heart!" % name]


## How full the hive looks, 0 to 3.
func heap() -> int:
	return 0 if honey == 0 else 1 if honey < 4 else 2 if honey < 9 and honey < room() else 3


func actions(player: Vector2, built: bool) -> Array:
	if honey > 0 and built and player.distance_to(KINDLE.spot("honey")) < REACH:
		return [{"id": "honey", "label": "Take %d honey" % honey}]
	return []
