extends RefCounted
## The nursery: a desk where Happiny hatches eggs, and two straw beds where your Pokémon rest by themselves when a
## dungeon left them weak. A fire Pokémon keeps the eggs warm, and the further it has evolved the sooner they hatch. No
## drawing.

const FORMS := preload("res://game/forms.gd")
const SKY := preload("res://game/sky.gd")
const LURE := preload("res://game/lure.gd")
const GROWTH := preload("res://game/growth.gd")

const HAPPINY := 440
## Where each kind is found is in camp.gd and dungeon.gd. An egg never brings someone you have.
const EGGS := {
	"mossy_egg": {"brings": [10, 13, 43, 46, 69, 165, 167, 187, 265, 401]},
	"sandy_egg": {"brings": [27, 50, 104, 111, 231, 328, 449, 529, 551]},
	"rusty_egg": {"brings": [81, 100, 239, 304, 309, 374, 436, 595, 599]},
	"crystal_egg": {"brings": [63, 96, 177, 215, 220, 238, 361, 363, 459]},
	"cinder_egg": {"brings": [77, 218, 228, 240, 322, 371, 443, 554, 607, 610, 633]},
	"forest_egg": {"brings": [37, 58, 172, 179, 403, 427]},
	"bird_egg": {"brings": [83, 84, 198, 227, 278, 333, 441, 580, 627, 629]}, # owner, 0.23.0; which birds is ours
	"river_egg": {"brings": [54, 60, 194, 422]},
}
const HATCHES := 24 * SKY.HOUR # seconds: a whole day
const WARM := [24, 18, 12, 6] # hours with no fire Pokémon, and with one of the first, second and third stage (owner, 0.21.0)
const MOST_EGGS := 3 # on the desk
const BEDS := 2
const LOW := 0.5 # below this it goes to bed
const SLEEPS := 2 * SKY.HOUR # seconds from nothing to completely well
const FOR_NOTHING := 100 # PokéCoins, when everyone an egg can bring has come already

var carer := 0 # Happiny, or 0
var warmer := 0 # the fire Pokémon, or 0
var eggs: Array[Dictionary] = [] # {kind, left: seconds}
var resting: Array = [] # who is in the beds; they stay in your party

var dice := RandomNumberGenerator.new()


func load_from(save: Dictionary) -> void:
	var n: Dictionary = save.nursery
	carer = int(n.get("carer", 0))
	warmer = int(n.get("warmer", 0))

	eggs = []
	for egg: Dictionary in n.get("eggs", []):
		if EGGS.has(egg.kind) and eggs.size() < MOST_EGGS:
			eggs.append({"kind": egg.kind, "left": clampf(float(egg.left), 0, HATCHES)})
	resting = Array(n.get("resting", [])).map(func(dex: float) -> int: return int(dex)).slice(0, BEDS)


func store_in(save: Dictionary) -> void:
	save.nursery = {"carer": carer, "warmer": warmer, "resting": resting.duplicate(),
		"eggs": eggs.map(func(egg: Dictionary) -> Dictionary: return {"kind": egg.kind, "left": snappedf(egg.left, 0.1)})}


## The ones who work here, in a list.
func helpers() -> Array:
	return [carer, warmer].filter(func(dex: int) -> bool: return dex > 0)


static func eligible(party: Array) -> Array:
	return party.filter(func(dex: int) -> bool: return dex == HAPPINY or dex in LURE.FIRE)


## Sends Happiny or a fire Pokémon here, or back. `which` counts the ones at work first. A new fire Pokémon takes the
## place of the old one.
func assign(which: int, party: Array) -> Array:
	var here := helpers()
	if which < here.size():
		var back: int = here[which]
		party.append(back)
		if back == carer:
			carer = 0
		else:
			warmer = 0
		return [true, FORMS.name_of(back) + " is back in your party."]
	var dex: int = eligible(party)[which - here.size()]
	party.erase(dex)
	resting.erase(dex)
	if dex == HAPPINY:
		carer = dex
		return [true, "%s looks after the eggs now." % FORMS.name_of(dex)]
	if warmer > 0:
		party.append(warmer)
	warmer = dex
	return [true, "%s keeps the eggs warm now. An egg takes %d hours." % [FORMS.name_of(dex), hours_with(dex)]]


## Hours that a whole egg takes with this fire Pokémon next to it, or with 0 for nobody.
static func hours_with(dex: int) -> int:
	return WARM[mini(FORMS.line(dex, FORMS.of(dex)).size(), 3)] if dex > 0 else WARM[0]


func put_down(kind: String) -> Array:
	if eggs.size() >= MOST_EGGS:
		return [false, "There is room for %d eggs on the desk." % MOST_EGGS]
	eggs.append({"kind": kind, "left": HATCHES})
	return [true, "The egg lies on the desk." + ("" if carer > 0 else " %s has to look after it: see Helpers." % FORMS.name_of(HAPPINY))]


## For one that isn't weak enough to go by itself.
func to_bed(dex: int, growth: GROWTH) -> Array:
	if dex in resting:
		return [false, "%s is asleep. It feels better every minute." % FORMS.name_of(dex)]
	if growth.of(dex).hp >= 1:
		return [false, "%s isn't tired." % FORMS.name_of(dex)]
	if resting.size() >= BEDS:
		return [false, "Both beds are taken."]
	resting.append(dex)
	return [true, "%s lies down in the straw." % FORMS.name_of(dex)]


func pace() -> float:
	return 0.0 if carer == 0 else WARM[0] / float(hours_with(warmer))


## Hours in the game until an egg hatches.
func hours(egg: Dictionary) -> int:
	return ceili(egg.left / SKY.HOUR / maxf(pace(), 1.0))


## How many kinds of Pokémon an egg can still bring.
static func still_to_come(kind: String, owned: Array) -> Array:
	return EGGS[kind].brings.filter(func(dex: int) -> bool: return dex not in owned)


## One moment here. Returns who hatched: numbers, or 0 for an egg with nobody new in it.
func step(delta: float, party: Array, owned: Array, growth: GROWTH) -> Array:
	resting = resting.filter(func(dex: int) -> bool: return dex in party and growth.of(dex).hp < 1)
	for dex: int in party:
		if resting.size() < BEDS and dex not in resting and growth.of(dex).hp < LOW:
			resting.append(dex)
	for dex: int in resting:
		growth.heal(dex, delta / SLEEPS)
	return hatch(delta, owned)


## Only the eggs: these go on while you sleep (owner, 0.23.0).
func hatch(delta: float, owned: Array) -> Array:
	var out := []
	for egg in eggs.duplicate():
		egg.left -= delta * pace()
		if egg.left <= 0:
			eggs.erase(egg)
			var left := still_to_come(egg.kind, owned + out)
			out.append(left[dice.randi_range(0, left.size() - 1)] if not left.is_empty() else 0)
	return out
