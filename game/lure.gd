extends RefCounted
## Wild Pokémon that come to the bowl, without any drawing. Which ones depends on the food in it.

const KINDLE := preload("res://game/kindle.gd")
const CAMP := preload("res://game/camp.gd")

const CHECK_EVERY := 15.0
const SPAWN_CHANCE := 0.2 # with one berry in the bowl
const PER_BERRY := 0.1 # for each one more, so 60% with five
const EAT_TIME := 3.6
const SPEED := 58.0
const COMERS := {
	"oran": [7, 158, 258, 393, 515, 501],
	"cheri": [4, 155, 255, 390, 513, 498],
	"lum": [1, 152, 252, 387, 511, 495],
	"wheat": [16, 21, 163, 276, 396, 519],
	"stew": [147, 175, 246, 280, 447, 570], # rare ones, only for a meal from the pot
}
## Who can do the work of its kind: the ones above, and the ones that hatch.
const WATER := [7, 158, 258, 393, 54, 60, 194, 422, 515, 501, 363, 278, 580]
const FIRE := [4, 155, 255, 390, 37, 58, 513, 498, 77, 218, 228, 240, 322, 554, 607]
const GRASS := [1, 152, 252, 387, 43, 46, 69, 187, 511, 495, 459]
const BIRDS := [16, 21, 163, 276, 396, 519, 83, 84, 198, 227, 278, 333, 441, 580, 627, 629]
const LAST := 649 # the last number of generation 5
const NAMES := {
	1: "Bulbasaur", 4: "Charmander", 7: "Squirtle", 133: "Eevee", 152: "Chikorita", 155: "Cyndaquil", 158: "Totodile",
	252: "Treecko", 255: "Torchic", 258: "Mudkip", 387: "Turtwig", 390: "Chimchar", 393: "Piplup",
	511: "Pansage", 513: "Pansear", 515: "Panpour",
	16: "Pidgey", 21: "Spearow", 163: "Hoothoot", 276: "Taillow", 396: "Starly", 519: "Pidove",
	495: "Snivy", 498: "Tepig", 501: "Oshawott",
	10: "Caterpie", 13: "Weedle", 165: "Ledyba", 265: "Wurmple", 543: "Venipede",
	52: "Meowth", 440: "Happiny", 190: "Aipom", 327: "Spinda", 531: "Audino",
	74: "Geodude", 95: "Onix", 207: "Gligar", 299: "Nosepass", 524: "Roggenrola", 415: "Combee",
	147: "Dratini", 175: "Togepi", 246: "Larvitar", 280: "Ralts", 447: "Riolu", 570: "Zorua",
	43: "Oddish", 46: "Paras", 69: "Bellsprout", 167: "Spinarak", 187: "Hoppip", 401: "Kricketot",
	37: "Vulpix", 58: "Growlithe", 172: "Pichu", 179: "Mareep", 403: "Shinx", 427: "Buneary",
	54: "Psyduck", 60: "Poliwag", 194: "Wooper", 422: "Shellos",
	83: "Farfetch'd", 84: "Doduo", 198: "Murkrow", 227: "Skarmory", 278: "Wingull", 333: "Swablu", 441: "Chatot", 580: "Ducklett", 627: "Rufflet", 629: "Vullaby",
	27: "Sandshrew", 50: "Diglett", 104: "Cubone", 111: "Rhyhorn", 231: "Phanpy", 328: "Trapinch", 449: "Hippopotas", 529: "Drilbur", 551: "Sandile",
	81: "Magnemite", 100: "Voltorb", 239: "Elekid", 304: "Aron", 309: "Electrike", 374: "Beldum", 436: "Bronzor", 595: "Joltik", 599: "Klink",
	63: "Abra", 96: "Drowzee", 177: "Natu", 215: "Sneasel", 220: "Swinub", 238: "Smoochum", 361: "Snorunt", 363: "Spheal", 459: "Snover",
	77: "Ponyta", 218: "Slugma", 228: "Houndour", 240: "Magby", 322: "Numel", 371: "Bagon", 443: "Gible", 554: "Darumaka", 607: "Litwick", 610: "Axew", 633: "Deino",
}

enum Phase { NONE, COMING, EATING, JOINING, LEAVING }

var which := 0 # the bowl it watches; each bowl has its own visitors
var phase: Phase = Phase.NONE
var time := 0.0
var dex := 0
var at := Vector2.ZERO
var heading := Vector2.DOWN
var moving := false
var dice := RandomNumberGenerator.new()

var _clock := 0.0
var _from := Vector2.ZERO


## Who may still come for this berry: never one that you have already.
static func coming(berry: String, owned: Array) -> Array:
	return COMERS.get(berry, []).filter(func(number: int) -> bool: return number not in owned)


## `owned` holds the numbers of all Pokémon you have, wherever they are.
## With nobody left to come for a food, there is no reason to put it in a bowl.
static func nobody_left(owned: Array) -> Array:
	return COMERS.keys().filter(func(food: String) -> bool: return coming(food, owned).is_empty())


## Returns "caught" or "left" at the moment a meal is finished, otherwise "".
func step(delta: float, camp: CAMP, player: Vector2, owned: Array = []) -> String:
	time += delta
	moving = false
	if camp.has_food(which):
		_clock += delta
		if _clock >= CHECK_EVERY:
			_clock -= CHECK_EVERY
			var left := coming(camp.bowls[which].food, owned)
			if phase == Phase.NONE and not left.is_empty() and dice.randf() < spawn_chance(camp.bowls[which].meal):
				_appear(left[dice.randi_range(0, left.size() - 1)])
	else:
		_clock = 0.0
	var bowl := KINDLE.spot("bowl%d" % which)
	match phase:
		Phase.COMING:
			if not camp.has_food(which): # you took it out again
				_go(Phase.LEAVING)
			elif _move(bowl + Vector2(17 * signf(_from.x - bowl.x), 1), SPEED, delta):
				heading = Vector2(signf(bowl.x - at.x), 0)
				_go(Phase.EATING)
		Phase.EATING:
			if time > EAT_TIME:
				var stays := dice.randf() < camp.trust()
				camp.empty_bowl(which)
				_go(Phase.JOINING if stays else Phase.LEAVING)
				return "caught" if stays else "left"
		Phase.JOINING:
			if _move(player + Vector2(34 * signf(at.x - player.x), 4), 90, delta):
				heading = at.direction_to(player)
			if time > 4:
				_go(Phase.NONE)
		Phase.LEAVING:
			if _move(_from, 140, delta):
				_go(Phase.NONE)
	return ""


static func spawn_chance(berries: int) -> float:
	return SPAWN_CHANCE + PER_BERRY * (berries - 1)


## 0 out of sight, 1 there.
func shown() -> float:
	match phase:
		Phase.NONE:
			return 0.0
		Phase.COMING:
			return clampf(time / 0.8, 0, 1)
		Phase.JOINING:
			return clampf((4 - time) / 0.6, 0, 1)
		Phase.LEAVING:
			return clampf(at.distance_to(_from) / 50, 0, 1)
	return 1.0


func _appear(number: int) -> void:
	dex = number
	# Out of the trees above or below the bowl, not across the river.
	var angle := dice.randf_range(0.15, 0.85) * PI * (1 if dice.randf() < 0.5 else -1)
	_from = KINDLE.keep_off(KINDLE.inside(KINDLE.spot("bowl%d" % which).lerp(KINDLE.CENTRE, 0.3) + Vector2.from_angle(angle) * Vector2(300, 235)))
	at = _from
	_go(Phase.COMING)


func _go(next: Phase) -> void:
	phase = next
	time = 0.0


func _move(to: Vector2, speed: float, delta: float) -> bool:
	if at.distance_to(to) < 4:
		return true
	moving = true
	heading = at.direction_to(to)
	# Nothing may keep it from the bowl for good: after a while it walks straight on.
	at = KINDLE.toward(at, to, speed * delta) if time < 9 else at.move_toward(to, speed * delta)
	return false
