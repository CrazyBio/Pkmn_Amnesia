extends RefCounted
## How attacks look in a dungeon. Every attack there is has three animations (owner, 0.19.0 and 0.21.0), put together from the pieces at the bottom of this file; CHOSEN says which one the game shows. An attack with the body is
## drawn by close() in front of you, or by around() when it comes from a button. One that flies has flight() on its way
## and land() where it hits. `k` runs from 0 to 1 over the animation.

const PEN := preload("res://game/pen.gd")
const FIG := preload("res://game/figures.gd")
const MORE := preload("res://game/move_more.gd").MOVES

## Dark, middle, light and the brightest.
const TONES := {
	"fire": [Color("c8321e"), Color("ff7a2e"), Color("ffc04a"), Color("fff3c4")],
	"blue": [Color("2b4fc8"), Color("4f95f5"), Color("9fdcff"), Color("f2fdff")],
	"hot": [Color("ff7a2e"), Color("ffc04a"), Color("fff0b0"), Color("ffffff")],
	"white": [Color("857f70"), Color("d9d1bd"), Color("f7f2e4"), Color("ffffff")],
	"gold": [Color("b8741e"), Color("f2b53a"), Color("ffe07a"), Color("fffbe0")],
	"dark": [Color("1c1426"), Color("4b3560"), Color("9a78c0"), Color("eadcff")],
	"dragon": [Color("3a2b90"), Color("6f5ee0"), Color("a89dff"), Color("f0ecff")],
	"psychic": [Color("8a2f78"), Color("e86ac0"), Color("ffb0e2"), Color("fff0fa")],
	"rock": [Color("4a3d2b"), Color("8d7a58"), Color("c9b48a"), Color("f0e4c4")],
	"sky": [Color("3f7690"), Color("8fc8e2"), Color("d6f0fa"), Color("ffffff")],
	"poison": [Color("3a2448"), Color("7d4a96"), Color("b98ad0"), Color("e6cdf0")],
	"pink": [Color("b8487e"), Color("f288b8"), Color("ffc2dc"), Color("fff2f8")],
	"red": [Color("7c1420"), Color("d63a35"), Color("ff8a78"), Color("ffe6dc")],
	"ghost": [Color("3b2c66"), Color("7a62b8"), Color("b8a4ec"), Color("f0e8ff")],
	"electric": [Color("a8781a"), Color("ffd633"), Color("fff08a"), Color("ffffff")],
	"grass": [Color("2b6b35"), Color("5db84a"), Color("aee86a"), Color("f2ffd6")],
	"water": [Color("1f4f9a"), Color("3f8fe0"), Color("8fd0fa"), Color("f0fbff")],
	"ice": [Color("3c83b0"), Color("86d6ee"), Color("cdf4fb"), Color("ffffff")],
	"bug": [Color("54681c"), Color("a3bf38"), Color("dcea7c"), Color("fbffe0")],
	"ground": [Color("5f3f22"), Color("b07c46"), Color("deb378"), Color("f8e6c4")],
	"steel": [Color("4a5a66"), Color("95a9b6"), Color("d3e0e8"), Color("ffffff")],
	"fight": [Color("7d2c1a"), Color("d8603c"), Color("ffb07a"), Color("fff0e0")],
	"ash": [Color("2a2624"), Color("5b5450"), Color("8f8882"), Color("cfc8c0")],
}

## For an attack with the body: three times a list of [piece, tone, how far in front, size, how many, when it begins].
const BODY := {
	"fire-fang": [[["jaws", "fire", 38, 1.1, 5, 0.0], ["flames", "fire", 38, 0.9, 4, 0.4]], [["jaws", "white", 38, 1.1, 5, 0.0], ["boom", "fire", 38, 0.9, 7, 0.38]], [["jaws", "hot", 38, 1.0, 4, 0.0], ["pillar", "fire", 38, 0.8, 5, 0.35]]],
	"flare-blitz": [[["comet", "fire", 6, 1.2, 8, 0.0], ["boom", "fire", 44, 1.2, 9, 0.35]], [["comet", "blue", 6, 1.2, 8, 0.0], ["ring", "blue", 30, 1.1, 10, 0.35]], [["wheel", "fire", 0, 1.0, 9, 0.0], ["streak", "hot", 20, 1.3, 6, 0.0], ["star", "hot", 46, 1.1, 9, 0.35]]],
	"flame-wheel": [[["wheel", "fire", 8, 1.0, 10, 0.0]], [["wheel", "fire", 8, 0.8, 7, 0.0], ["ring", "fire", 0, 1.3, 11, 0.25]], [["whirl", "fire", 0, 1.1, 9, 0.0], ["streak", "fire", 20, 1.1, 5, 0.1]]],
	"flame-charge": [[["streak", "fire", 14, 1.2, 7, 0.0], ["flames", "fire", -16, 0.8, 4, 0.1], ["star", "fire", 44, 0.9, 8, 0.35]], [["comet", "fire", 6, 0.9, 6, 0.0], ["embers", "fire", 30, 1.0, 8, 0.3]], [["ghosts", "fire", 0, 1.0, 5, 0.0], ["ring", "fire", 34, 0.9, 8, 0.35]]],
	"scratch": [[["claws", "white", 38, 1.0, 3, 0.0]], [["claws", "gold", 38, 0.9, 3, 0.0], ["star", "white", 40, 0.6, 7, 0.4]], [["cross", "white", 38, 0.9, 2, 0.0]]],
	"slash": [[["cut", "white", 24, 1.3, 1, 0.0]], [["claws", "white", 38, 1.5, 1, 0.0], ["streak", "white", 34, 0.9, 4, 0.2]], [["cut", "red", 24, 1.2, 1, 0.0], ["cut", "white", 32, 0.9, 1, 0.22]]],
	"quick-attack": [[["streak", "white", 16, 1.4, 8, 0.0], ["star", "white", 44, 0.7, 7, 0.4]], [["ghosts", "white", 0, 1.1, 6, 0.0], ["star", "gold", 44, 0.7, 6, 0.4]], [["zigzag", "gold", 0, 1.1, 5, 0.0], ["stars", "gold", 42, 0.7, 5, 0.4]]],
	"bite": [[["jaws", "dark", 38, 1.0, 5, 0.0]], [["jaws", "white", 38, 1.0, 5, 0.0], ["star", "dark", 38, 0.8, 8, 0.38]], [["jaws", "dark", 38, 0.9, 4, 0.0], ["claws", "dark", 38, 0.8, 2, 0.35]]],
	"crunch": [[["jaws", "dark", 38, 1.35, 6, 0.0], ["spikes", "dark", 38, 1.0, 7, 0.36]], [["jaws", "white", 36, 1.1, 5, 0.0], ["jaws", "dark", 42, 1.4, 6, 0.3]], [["jaws", "dark", 38, 1.25, 6, 0.0], ["boom", "dark", 38, 1.0, 9, 0.38]]],
	"retaliate": [[["star", "red", 40, 1.2, 9, 0.0], ["waves", "red", 40, 1.0, 3, 0.15]], [["cross", "red", 38, 1.1, 2, 0.0], ["star", "white", 38, 0.8, 8, 0.4]], [["spikes", "red", 34, 1.1, 8, 0.0], ["cut", "red", 26, 1.1, 1, 0.3]]],
	"take-down": [[["comet", "white", 6, 1.0, 7, 0.0], ["star", "white", 44, 1.1, 9, 0.36]], [["streak", "gold", 16, 1.3, 7, 0.0], ["shards", "rock", 44, 1.0, 9, 0.35], ["star", "gold", 44, 0.9, 8, 0.35]], [["ghosts", "white", 0, 1.1, 5, 0.0], ["waves", "white", 42, 1.1, 3, 0.32]]],
	"play-rough": [[["cloud", "pink", 34, 1.1, 8, 0.0], ["stars", "gold", 34, 1.0, 6, 0.15], ["star", "pink", 42, 0.7, 7, 0.4]], [["star", "pink", 40, 1.0, 8, 0.0], ["hearts", "pink", 36, 1.1, 6, 0.15]], [["cloud", "white", 34, 1.2, 9, 0.0], ["claws", "pink", 38, 0.8, 3, 0.25], ["hearts", "pink", 34, 0.9, 4, 0.4]]],
	"tackle": [[["star", "white", 42, 0.9, 8, 0.0]], [["streak", "white", 18, 1.0, 5, 0.0], ["waves", "white", 42, 0.8, 2, 0.25]], [["cloud", "rock", 6, 0.9, 6, 0.0], ["star", "gold", 42, 0.8, 7, 0.2]]],
	"rollout": [[["sphere", "rock", 14, 1.0, 5, 0.0], ["cloud", "rock", -14, 0.8, 5, 0.1]], [["sphere", "rock", 14, 0.9, 5, 0.0], ["shards", "rock", 40, 1.1, 10, 0.3]], [["wheel", "rock", 8, 1.0, 8, 0.0], ["streak", "rock", 14, 1.1, 5, 0.1]]],
	"double-edge": [[["comet", "gold", 6, 1.2, 8, 0.0], ["star", "gold", 44, 1.2, 10, 0.35]], [["cross", "gold", 38, 1.2, 2, 0.0], ["waves", "gold", 38, 1.1, 3, 0.35]], [["ghosts", "red", 0, 1.2, 6, 0.0], ["boom", "white", 42, 1.1, 10, 0.35]]],
	"aerial-ace": [[["streak", "sky", 20, 1.3, 7, 0.0], ["cut", "sky", 24, 1.2, 1, 0.15]], [["cross", "sky", 38, 1.2, 2, 0.0]], [["ghosts", "sky", 0, 1.0, 5, 0.0], ["claws", "sky", 38, 1.1, 3, 0.25]]],
	"fury-swipes": [[["claws", "white", 34, 0.9, 3, 0.0], ["slant", "white", 40, 0.9, 3, 0.25], ["claws", "white", 46, 0.9, 3, 0.5]], [["cross", "gold", 38, 0.8, 2, 0.0], ["cross", "white", 42, 1.0, 2, 0.35]], [["claws", "red", 34, 0.8, 4, 0.0], ["slant", "gold", 42, 0.9, 4, 0.3], ["star", "white", 42, 0.6, 7, 0.6]]],
	"facade": [[["star", "red", 42, 1.1, 10, 0.0], ["streak", "red", 20, 1.2, 6, 0.0]], [["comet", "red", 6, 1.0, 7, 0.0], ["star", "white", 44, 0.8, 8, 0.38]], [["waves", "red", 0, 1.0, 3, 0.0], ["boom", "red", 42, 0.9, 8, 0.35]]],
	"acrobatics": [[["wheel", "sky", 6, 1.0, 8, 0.0], ["cut", "sky", 26, 1.0, 1, 0.35]], [["whirl", "sky", 0, 1.1, 8, 0.0], ["star", "sky", 42, 0.8, 7, 0.35]], [["zigzag", "sky", 0, 1.2, 6, 0.0], ["cross", "sky", 42, 0.8, 2, 0.4]]],
	"assurance": [[["spikes", "dark", 36, 1.1, 8, 0.0], ["star", "dark", 40, 0.8, 8, 0.3]], [["ghosts", "dark", 0, 1.1, 5, 0.0], ["cut", "dark", 26, 1.2, 1, 0.25]], [["cloud", "dark", 30, 1.0, 7, 0.0], ["cross", "dark", 38, 1.0, 2, 0.2]]],
	"head-smash": [[["comet", "rock", 6, 1.2, 8, 0.0], ["star", "gold", 44, 1.2, 10, 0.34], ["shards", "rock", 44, 1.2, 10, 0.36]], [["star", "white", 42, 1.3, 11, 0.0], ["cracks", "rock", 42, 1.3, 8, 0.08]], [["sphere", "rock", 10, 1.1, 6, 0.0], ["waves", "rock", 42, 1.2, 3, 0.3], ["shards", "rock", 42, 1.1, 8, 0.32]]],
	"lick": [[["tongue", "pink", 0, 1.0, 1, 0.0]], [["tongue", "pink", 0, 1.1, 1, 0.0], ["waves", "ghost", 42, 0.8, 3, 0.35]], [["tongue", "ghost", 0, 1.1, 1, 0.0], ["cloud", "ghost", 38, 0.8, 6, 0.3]]],
}
## For one that flies: three times [what flies, its tone, its size, and what it does where it lands, like in BODY].
const FLYING := {
	"ember": [["embers", "fire", 0.9, [["flames", "fire", 0, 0.7, 4, 0.0], ["embers", "fire", 0, 0.8, 6, 0.1]]], ["ball", "fire", 0.7, [["boom", "fire", 0, 0.7, 7, 0.0]]], ["spin", "fire", 0.7, [["whirl", "fire", 0, 0.7, 6, 0.0], ["embers", "fire", 0, 0.7, 5, 0.2]]]],
	"flamethrower": [["stream", "fire", 1.0, [["flames", "fire", 0, 1.1, 6, 0.0]]], ["twist", "fire", 1.0, [["boom", "fire", 0, 1.1, 9, 0.0], ["flames", "fire", 0, 0.8, 3, 0.2]]], ["stream", "blue", 1.0, [["flames", "blue", 0, 1.1, 6, 0.0]]]],
	"fire-spin": [["spin", "fire", 1.0, [["whirl", "fire", 0, 1.1, 10, 0.0]]], ["crawl", "fire", 0.8, [["tornado", "fire", 0, 1.1, 7, 0.0]]], ["spin", "blue", 1.0, [["whirl", "blue", 0, 1.0, 8, 0.0], ["ring", "blue", 0, 1.0, 9, 0.2]]]],
	"inferno": [["crawl", "fire", 1.1, [["pillar", "fire", 0, 1.3, 8, 0.0]]], ["ball", "fire", 1.2, [["pillar", "fire", 0, 1.1, 6, 0.0], ["ring", "fire", 0, 1.3, 11, 0.1]]], ["crawl", "blue", 1.1, [["pillar", "blue", 0, 1.3, 8, 0.0]]]],
	"incinerate": [["ball", "fire", 1.0, [["boom", "fire", 0, 1.0, 8, 0.0], ["cloud", "ash", 0, 1.0, 7, 0.25]]], ["stream", "fire", 0.8, [["flames", "fire", 0, 1.0, 5, 0.0], ["shards", "ash", 0, 0.9, 8, 0.15]]], ["embers", "hot", 1.1, [["ring", "fire", 0, 1.0, 9, 0.0], ["cloud", "ash", 0, 0.9, 6, 0.3]]]],
	"fire-blast": [["five", "fire", 0.8, [["five", "fire", 0, 1.5, 5, 0.0]]], ["ball", "hot", 1.1, [["five", "fire", 0, 1.3, 5, 0.0], ["ring", "fire", 0, 1.3, 10, 0.2]]], ["five", "blue", 0.8, [["five", "blue", 0, 1.3, 5, 0.0], ["boom", "blue", 0, 1.1, 9, 0.3]]]],
	"lava-plume": [["crawl", "fire", 0.8, [["fountain", "fire", 0, 1.2, 10, 0.0], ["ring", "fire", 0, 1.0, 8, 0.1]]], ["ball", "fire", 1.0, [["ring", "fire", 0, 1.0, 9, 0.0], ["ring", "hot", 0, 1.5, 11, 0.25]]], ["smoke", "ash", 1.0, [["pillar", "fire", 0, 1.0, 6, 0.0], ["cloud", "ash", 0, 1.3, 9, 0.2]]]],
	"overheat": [["stream", "hot", 1.3, [["boom", "hot", 0, 1.4, 11, 0.0], ["flames", "fire", 0, 1.1, 5, 0.25]]], ["ball", "hot", 1.5, [["boom", "fire", 0, 1.4, 10, 0.0], ["ring", "hot", 0, 1.5, 11, 0.15]]], ["rings", "fire", 1.1, [["waves", "fire", 0, 1.4, 4, 0.0], ["pillar", "hot", 0, 1.2, 7, 0.1]]]],
	"eruption": [["ball", "rock", 1.2, [["pillar", "fire", 0, 1.3, 7, 0.0], ["shards", "rock", 0, 1.4, 11, 0.1]]], ["crawl", "fire", 1.2, [["fountain", "fire", 0, 1.5, 13, 0.0], ["boom", "fire", 0, 1.2, 8, 0.0]]], ["embers", "fire", 1.3, [["meteors", "fire", 0, 1.3, 5, 0.0]]]],
	"flame-burst": [["ball", "fire", 0.9, [["boom", "fire", 0, 1.0, 9, 0.0], ["stars", "hot", 0, 1.1, 7, 0.1]]], ["embers", "fire", 1.1, [["boom", "fire", 0, 0.8, 6, 0.0], ["fountain", "fire", 0, 1.1, 9, 0.1]]], ["spin", "hot", 0.9, [["ring", "hot", 0, 1.2, 10, 0.0], ["boom", "fire", 0, 0.9, 7, 0.1]]]],
	"dragon-breath": [["stream", "dragon", 1.0, [["flames", "dragon", 0, 1.1, 6, 0.0]]], ["smoke", "dragon", 1.0, [["cloud", "dragon", 0, 1.2, 8, 0.0], ["embers", "dragon", 0, 1.0, 7, 0.1]]], ["twist", "dragon", 1.0, [["whirl", "dragon", 0, 1.1, 8, 0.0]]]],
	"extrasensory": [["rings", "psychic", 1.0, [["waves", "psychic", 0, 1.3, 4, 0.0]]], ["stars", "psychic", 1.0, [["eye", "psychic", 0, 1.2, 1, 0.0], ["waves", "psychic", 0, 1.0, 2, 0.35]]], ["spin", "psychic", 0.9, [["whirl", "psychic", 0, 1.0, 8, 0.0], ["stars", "psychic", 0, 1.1, 7, 0.15]]]],
	"swift": [["stars", "gold", 1.0, [["stars", "gold", 0, 1.1, 8, 0.0]]], ["star", "gold", 1.1, [["star", "gold", 0, 1.0, 5, 0.0], ["stars", "gold", 0, 1.0, 6, 0.1]]], ["starry", "gold", 1.0, [["waves", "gold", 0, 1.0, 3, 0.0], ["stars", "hot", 0, 1.1, 6, 0.1]]]],
	"smog": [["smoke", "poison", 1.0, [["cloud", "poison", 0, 1.2, 9, 0.0]]], ["smoke", "poison", 0.8, [["cloud", "ash", 0, 1.1, 7, 0.0], ["fountain", "poison", 0, 0.9, 8, 0.05]]], ["rings", "poison", 0.9, [["waves", "poison", 0, 1.1, 3, 0.0], ["cloud", "poison", 0, 1.0, 6, 0.15]]]],
}
## Which of the three the game shows: {attack: 0, 1 or 2}. Without a choice they take turns.
const CHOSEN := {}
## These go round you when they come from a button, and these turn where you are.
const SWEEPS := ["comet", "streak", "ghosts", "sphere", "tongue", "zigzag", "vine", "vines", "tail", "surge"]
const FROM_YOU := ["tongue", "vine", "vines", "tail"] # of those: they begin where you stand
## For the short notation of move_more.gd: how far in front of you a piece is, and how many parts it has.
const USUAL := {
	"flames": [38, 5], "pillar": [38, 6], "boom": [40, 9], "ring": [30, 10], "whirl": [0, 9], "tornado": [38, 7], "claws": [38, 3], "slant": [38, 3], "cross": [38, 2],
	"cut": [26, 1], "jaws": [38, 5], "star": [42, 8], "streak": [18, 7], "ghosts": [0, 5], "comet": [6, 8], "wheel": [8, 9], "sphere": [12, 5], "shards": [40, 9],
	"cloud": [34, 8], "stars": [36, 7], "waves": [40, 3], "eye": [38, 1], "zigzag": [0, 5], "spikes": [36, 8], "cracks": [40, 8], "hearts": [36, 6], "embers": [30, 8],
	"fountain": [38, 9], "meteors": [38, 5], "bolts": [38, 3], "arcs": [38, 7], "leaves": [32, 10], "petals": [32, 12], "feathers": [34, 8], "splash": [38, 10],
	"surge": [12, 1], "flakes": [34, 8], "fist": [30, 1], "fists": [32, 5], "palm": [32, 1], "foot": [32, 1], "drill": [30, 1], "horn": [30, 1], "rocks": [40, 6],
	"icicles": [40, 6], "web": [38, 7], "needles": [26, 7], "vine": [0, 1], "vines": [0, 3], "bubbles": [34, 9], "notes": [36, 5], "coins": [36, 7], "bone": [34, 1],
	"moon": [38, 1], "gears": [38, 2], "drain": [40, 8], "tail": [0, 1], "wings": [6, 2], "coil": [38, 4], "pit": [38, 4], "swarm": [36, 11],
}

static var _read := {} # attack -> its three, out of move_more.gd
const TURNS := ["wheel"]


static func has(move: String) -> bool:
	return BODY.has(move) or FLYING.has(move) or MORE.has(move)


## Whether its animation flies.
static func flies(move: String) -> bool:
	return FLYING.has(move) or MORE.has(move) and ">" in MORE[move]


## The three animations of an attack, like in BODY or FLYING.
static func looks(move: String) -> Array:
	if BODY.has(move):
		return BODY[move]
	if FLYING.has(move):
		return FLYING[move]
	if not _read.has(move):
		var parts: PackedStringArray = MORE[move].split(" | ")
		_read[move] = Array(parts.slice(1)).map(func(one: String) -> Array: return _spell(one.strip_edges(), parts[0].strip_edges()))
	return _read[move]


static func _spell(words: String, tone: String) -> Array:
	if " > " not in words:
		return Array(words.split(" ")).map(func(word: String) -> Array: return _word(word, tone))
	var flying := _word(words.get_slice(" > ", 0), tone)
	var lands := Array(words.get_slice(" > ", 1).split(" ")).map(func(word: String) -> Array: return _word(word, tone))
	for one: Array in lands:
		one[2] = 0
	return [flying[0], flying[1], flying[3], lands]


## name.tone*size@begin
static func _word(word: String, tone: String) -> Array:
	var begins := float(word.get_slice("@", 1)) if "@" in word else 0.0
	word = word.get_slice("@", 0)
	var size := float(word.get_slice("*", 1)) if "*" in word else 1.0
	word = word.get_slice("*", 0)
	var name := word.get_slice(".", 0)
	var usual: Array = USUAL.get(name, [0, 1])
	return [name, word.get_slice(".", 1) if "." in word else tone, usual[0], size, usual[1], begins]


## `turn` is how many times it was used before.
static func look_of(move: String, turn: int) -> int:
	return CHOSEN.get(move, turn % 3)


## An attack with the body, in front of who stands at `at`.
static func close(c: PEN, move: String, look: int, at: Vector2, way: Vector2, k: float, size := 1.0) -> void:
	for one: Array in looks(move)[look]:
		_piece(c, one, at + way * one[2] * size, way, k, size)


## The same from a button: all round. What surrounds you is bigger, the rest comes down on every side, one after another.
static func around(c: PEN, move: String, look: int, at: Vector2, way: Vector2, k: float) -> void:
	var tones: Array = TONES[looks(move)[look][0][1]]
	c.ring(at.x, at.y + 6, 112 * FIG.ease_io(minf(k * 1.5, 1)), 5 * (1 - k) + 0.6, Color(tones[1], (1 - k) * 0.7))
	for one: Array in looks(move)[look]:
		if one[0] in SWEEPS: # once round
			var out := way.rotated(FIG.ease_io(k) * TAU)
			_piece(c, one, at + out * (0 if one[0] in FROM_YOU else 22), out, k, 1.7)
			continue
		if one[0] in TURNS:
			_piece(c, one, at - way * 20 * FIG.ease_io(minf(k * 2, 1)) * 2.5, way, k, 2.5)
			continue
		if absf(one[2]) < 20:
			_piece(c, one, at, way, k, 2.1)
			continue
		for i in 5:
			var out := Vector2.from_angle(way.angle() + i / 5.0 * TAU)
			var mine := clampf((k - i * 0.05) / 0.8, 0, 1)
			if mine > 0:
				_piece(c, one, at + out * Vector2(70, 62), out, mine, 1.15)


## Where one that flies lands. `size` is 1 by itself and more from a button.
static func land(c: PEN, move: String, look: int, at: Vector2, way: Vector2, k: float, size := 1.0) -> void:
	for one: Array in looks(move)[look][3]:
		_piece(c, one, at, way, k, size)


## On its way, from where it left to where it is now.
static func flight(c: PEN, move: String, look: int, from: Vector2, at: Vector2, way: Vector2, now: float, size := 1.0) -> void:
	var it: Array = looks(move)[look]
	var tones: Array = TONES[it[1]]
	var s: float = it[2] * size
	var side := way.orthogonal()
	var far := from.distance_to(at)
	match it[0]:
		"ball":
			for i in 5:
				var back := at - way * (30 - i * 6) * s + side * sin(now * 30 + i * 2) * 3 * s
				c.ellipse(back.x, back.y, (3 + i * 1.5) * s, (3 + i * 1.5) * s, Color(tones[0].lerp(tones[1], i / 4.0), 0.35 + i * 0.12))
			c.glow(at.x, at.y, 24 * s, tones[1], 0.5)
			for layer: Array in [[10.0, 0], [8.4, 1], [5.6, 2], [2.8, 3]]:
				c.ellipse(at.x + way.x * (10 - layer[0]) * 0.3, at.y - (10 - layer[0]) * 0.2, layer[0] * s, layer[0] * s, tones[layer[1]])
		"embers":
			for i in 4:
				var p := at - way * i * 9 * s + side * sin(now * 16 + i * 2.1) * 8 * s
				c.glow(p.x, p.y, 11 * s, tones[1], 0.45)
				_tongue(c, p + Vector2(0, 4 * s), 13 * s, 8 * s, -way.x * 5, tones)
		"stream", "twist":
			var many := clampi(int(far / 11), 2, 15)
			for i in many:
				var part := (i + fposmod(now * 7, 1)) / float(many)
				if part > 1:
					continue
				var wide := (4 + part * 12) * s
				for strand in 2 if it[0] == "twist" else 1:
					var off: float = sin(part * 9 - now * 22 + strand * PI) * (10 if it[0] == "twist" else 2.4 + part * 4) * s
					var p: Vector2 = from.lerp(at, part) + side * off
					var big := wide * (0.62 if it[0] == "twist" else 1.0)
					c.ellipse(p.x, p.y, big, big * 0.86, Color(tones[0], 0.5))
					c.ellipse(p.x, p.y - big * 0.1, big * 0.74, big * 0.62, Color(tones[1], 0.85))
					c.ellipse(p.x, p.y - big * 0.16, big * 0.42, big * 0.36, tones[2 + int(part < 0.55)])
			_tongue(c, at + Vector2(0, 7 * s), 22 * s, 13 * s, way.x * 9, tones)
		"spin":
			for i in 6:
				var a := now * 17 + i / 6.0 * TAU
				var p := at + Vector2(cos(a) * 13, sin(a) * 9) * s
				_tongue(c, p + Vector2(0, 3 * s), 12 * s, 7 * s, -sin(a) * 5 * s, tones)
		"five":
			_five(c, at, now * 9, 17 * s, tones, 1.0)
		"star":
			_star(c, at, now * 11, 14 * s, 5, 0.46, tones, 1.0)
		"starry":
			for i in 5:
				var a := now * 13 + i / 5.0 * TAU
				_star(c, at + Vector2(cos(a) * 14, sin(a) * 10) * s, a, 6 * s, 5, 0.46, tones, 1.0)
		"stars":
			for i in 4:
				_star(c, at - way * i * 10 * s + side * ((i % 2) * 2 - 1) * (4 + i * 2) * s, now * 12 + i, (8.5 - i) * s, 5, 0.46, tones, 1.0)
		"smoke":
			for i in 7:
				var p := at - way * i * 7 * s + side * sin(now * 7 + i * 1.7) * 5 * s
				_puff(c, p, (12 - i * 1.1) * s, tones, 0.75 - i * 0.08)
		"rings":
			for i in 4:
				var p := at - way * i * 11 * s
				var r := (12 - i * 2.2) * s
				c.save()
				c.translate(p.x, p.y)
				c.rotate(way.angle())
				c.scale(0.5, 1)
				c.ring(0, 0, r, 3.2, Color(tones[1], 0.95 - i * 0.2))
				c.ring(0, 0, r * 0.66, 1.8, Color(tones[3], 0.9 - i * 0.2))
				c.restore()
		"beam": # straight on, and brightest in the middle
			for layer: Array in [[13.0, 0, 0.55], [9.0, 1, 0.9], [5.0, 2, 1.0], [2.2, 3, 1.0]]:
				var wide: float = layer[0] * s * (1 + 0.12 * sin(now * 40))
				c.line([from.lerp(at, 0.04), at], wide, Color(tones[layer[1]], layer[2]))
				c.ellipse(at.x, at.y, wide * 0.72, wide * 0.72, Color(tones[layer[1]], layer[2]))
			for i in 4:
				var part := fposmod(now * 3 + i * 0.25, 1)
				var p := from.lerp(at, part) + side * sin(part * 9 + i * 2) * 11 * s
				c.ellipse(p.x, p.y, 2.2 * s, 2.2 * s, tones[3])
		"bolt":
			var many := clampi(int(far / 16), 2, 12)
			for strand in 2:
				var pts := [from]
				for i in range(1, many):
					pts.append(from.lerp(at, i / float(many)) + side * (fposmod(sin((i + strand * 5 + int(now * 22)) * 12.9) * 43.7, 1) - 0.5) * (30 - strand * 8) * s)
				pts.append(at)
				for layer: Array in [[6.4, 0], [4.2, 1], [1.8, 3]]:
					c.line(pts, layer[0] * s * (1.0 if strand == 0 else 0.5), tones[layer[1]])
			c.glow(at.x, at.y, 24 * s, tones[1], 0.7)
			_star(c, at, now * 20, 12 * s, 6, 0.4, tones, 1.0)
		"orb":
			c.glow(at.x, at.y, 34 * s, tones[1], 0.6)
			for i in 4:
				var back := at - way * (i + 1) * 9 * s
				c.ellipse(back.x, back.y, (9 - i * 1.8) * s, (9 - i * 1.8) * s, Color(tones[1], 0.3 - i * 0.06))
			for layer: Array in [[12.0, 0], [10.4, 1], [7.0, 2], [3.6, 3]]:
				c.ellipse(at.x, at.y, layer[0] * s, layer[0] * s, tones[layer[1]])
			for i in 3: # rings that turn round it
				var a := now * 9 + i * TAU / 3
				c.ellipse(at.x + cos(a) * 15 * s, at.y + sin(a) * 7 * s, 2.6 * s, 2.6 * s, tones[3])
		"leaves", "petals", "feathers":
			for i in 7:
				var p := at - way * i * 9 * s + side * sin(now * 11 + i * 2.1) * 12 * s
				_leaf(c, p, way.rotated(sin(now * 13 + i) * 0.9), (10 - i * 0.6) * s, tones, 1.0, it[0])
		"needles":
			for i in 5:
				var p := at - way * (i % 3) * 12 * s + side * (i - 2) * 7 * s
				_needle(c, p, way, 17 * s, tones, 1.0)
		"bubbles":
			for i in 8:
				var p := at - way * i * 8 * s + side * sin(now * 6 + i * 2.4) * 11 * s
				_bubble(c, p, (7.4 - i % 3 * 1.8) * s, tones, 1.0)
		"wave":
			_wave(c, at, way, (18 + minf(far, 160) * 0.12) * s, tones, 1.0, now * 9)
		"rocks":
			for i in 4:
				var p := at - way * i * 11 * s + side * sin(i * 2.6) * 9 * s + Vector2(0, -absf(sin(now * 9 + i)) * 7 * s)
				_rock(c, p, (9 - i * 1.2) * s, now * 7 + i, tones, 1.0)
		"flakes":
			for i in 8:
				var p := at - way * i * 8 * s + side * sin(now * 8 + i * 2.2) * 13 * s
				_flake(c, p, (8 - i % 3 * 1.8) * s, now * 4 + i, tones, 1.0)
		"blades":
			for i in 3:
				_crescent(c, at - way * i * 15 * s, way, (19 - i * 4) * s, tones, 1.0 - i * 0.22)
		"streaks":
			for i in 6:
				var p := at + side * (i - 2.5) * 6 * s - way * (i * 7 % 4) * 7 * s
				c.line([p - way * 30 * s, p], 4 * s, Color(tones[1], 0.8))
				c.line([p - way * 18 * s, p], 1.8 * s, tones[3])
		"hearts":
			for i in 5:
				_heart(c, at - way * i * 11 * s + side * sin(now * 8 + i * 1.9) * 8 * s, (8.6 - i * 0.9) * s, tones, 1.0)
		"notes":
			for i in 4:
				_note(c, at - way * i * 15 * s + side * sin(now * 7 + i * 1.8) * 10 * s, (10 - i) * s, tones, 1.0, i)
		"web":
			_web(c, at, (13 + minf(far, 130) * 0.08) * s, now * 3, 7, tones, 1.0)
		"swarm":
			for i in 11:
				var p := at - way * (i % 5) * 8 * s + Vector2(sin(now * 15 + i * 2.1), cos(now * 12 + i * 1.3)) * 11 * s
				_bee(c, p, 3.6 * s, now * 40 + i, tones, 1.0)
		"crawl": # fire that comes up out of the ground all along the way
			var many := clampi(int(far / 15), 1, 14)
			for i in many + 1:
				var p := from + way * i * 15 + side * ((i * 37) % 11 - 5.0) + Vector2(0, 12)
				var fresh := clampf(1 - (far - i * 15) / 130, 0, 1)
				if fresh > 0:
					_tongue(c, p, (12 + 16 * fresh + sin(now * 25 + i) * 3) * s, (8 + 5 * fresh) * s, sin(now * 15 + i * 2) * 4, tones)


# --- The pieces ---

static func _piece(c: PEN, one: Array, p: Vector2, way: Vector2, whole: float, size: float) -> void:
	var k := clampf((whole - one[5]) / (1 - one[5]), 0, 1)
	if whole < one[5] or k >= 1:
		return
	var tones: Array = TONES[one[1]]
	var s: float = one[3] * size
	var many: int = one[4]
	var fade := clampf((1 - k) * 2.6, 0, 1)
	var grow := FIG.ease_io(minf(k * 2, 1))
	var side := way.orthogonal()
	match one[0]:
		"flames":
			c.glow(p.x, p.y - 8 * s, 36 * s, tones[1], 0.55 * fade)
			for i in many:
				var a := i * 2.4
				var q := p + Vector2(cos(a) * (6 + i * 3.4), sin(a) * (4 + i * 2)) * s
				var up := sin(clampf(k * 1.25 - i * 0.05, 0, 1) * PI)
				if up > 0.04:
					_tongue(c, q + Vector2(0, 8 * s), (34 - i * 2) * s * up, 15 * s * (0.5 + up / 2), sin(k * 17 + i * 2) * 5 * s, tones)
		"pillar":
			var up := FIG.ease_io(minf(k * 2.6, 1)) * 92 * s
			var thin := 1 - FIG.ease_io(clampf(k * 1.7 - 0.7, 0, 1))
			c.glow(p.x, p.y - up * 0.3, 52 * s, tones[1], 0.6 * fade)
			c.ellipse(p.x, p.y + 6 * s, 26 * s * thin, 9 * s * thin, Color(tones[0], 0.8))
			for layer: Array in [[1.0, 0], [0.76, 1], [0.48, 2], [0.22, 3]]:
				var pts := []
				for i in 9:
					var t := i / 8.0
					pts.append(p + Vector2((-15 * (1 - t * 0.5) + sin(t * 9 - k * 26) * 4) * layer[0] * s * thin, 8 * s - t * up * (0.72 + layer[0] * 0.28)))
				for i in 9:
					var t := 1 - i / 8.0
					pts.append(p + Vector2((15 * (1 - t * 0.5) + sin(t * 9 - k * 26 + 1) * 4) * layer[0] * s * thin, 8 * s - t * up * (0.72 + layer[0] * 0.28)))
				if thin > 0.05:
					c.poly(pts, tones[layer[1]])
			for i in many:
				var q := p + Vector2(sin(i * 2.4) * 22, -fposmod(k * 1.6 + i * 0.23, 1) * 95) * s
				c.ellipse(q.x, q.y, 2.6 * s * fade, 2.6 * s * fade, tones[2])
		"boom":
			c.glow(p.x, p.y, (28 + 26 * grow) * s, tones[1], 0.8 * fade)
			for i in many:
				var out := Vector2.from_angle((i + i % 3 * 0.24) / float(many) * TAU + 0.3) * (8 + 26 * grow) * (0.72 + i * 5 % 4 * 0.15) * s
				var r := (14.5 - i * 7 % 5 * 2) * (1 - 0.92 * k) * s
				c.ellipse(p.x + out.x, p.y + out.y * 0.85, r, r, tones[0])
				c.ellipse(p.x + out.x * 0.9, p.y + out.y * 0.76, r * 0.74, r * 0.74, tones[1])
			for layer: Array in [[24.0, 1, 1.0], [17.0, 2, 0.9], [10.0, 3, 0.75]]:
				var r: float = layer[0] * s * grow * (1 - FIG.ease_io(clampf(k / layer[2] * 1.3 - 0.35, 0, 1)))
				c.ellipse(p.x, p.y, r, r * 0.92, tones[layer[1]])
			for i in many:
				var spark := Vector2.from_angle(i * 2.4)
				var out := p + spark * (20 + (24 + i % 3 * 9) * k) * s
				c.line([out, out + spark * 7 * s * fade], 2.2 * s * fade, tones[2 + i % 2])
		"ring": # a circle of fire over the ground
			var r := (8 + 38 * FIG.ease_io(k)) * s
			for i in many:
				var a := i / float(many) * TAU
				var q := p + Vector2(cos(a) * r, sin(a) * r * 0.66 + 8 * s)
				_tongue(c, q, (24 * sin(minf(k * 1.1 + 0.12, 1) * PI) + 3) * s, 11 * s * fade, cos(a) * 7 * s, tones)
		"whirl":
			c.glow(p.x, p.y, 40 * s, tones[1], 0.4 * fade)
			for i in many:
				var a := k * 13 + i / float(many) * TAU
				var r := (30 - 9 * sin(k * PI)) * s
				var q := p + Vector2(cos(a) * r, sin(a) * r * 0.55 + (6 - i % 3 * 11 * k) * s)
				_tongue(c, q + Vector2(0, 5 * s), 19 * s * fade * grow, 11 * s * fade, sin(a) * 9 * s, tones)
		"tornado":
			for i in many * 3:
				var t := i / float(many * 3 - 1)
				var a := k * 21 + t * 15
				var r := (7 + 20 * t) * s * grow * fade
				var q := p + Vector2(cos(a) * r, 9 * s - t * 78 * s * grow + sin(a) * r * 0.3)
				c.ellipse(q.x, q.y, (4 + 5 * t) * s * fade, (3.4 + 4 * t) * s * fade, tones[i % 3])
				c.ellipse(q.x, q.y - s, (2 + 2.4 * t) * s * fade, (1.6 + 2 * t) * s * fade, tones[mini(i % 3 + 1, 3)])
		"claws", "slant":
			var tilt := 0.5 if one[0] == "claws" else -0.5
			for i in many:
				var mid := p + way.rotated(tilt) * (i - (many - 1) / 2.0) * 11 * s
				_slash(c, mid, way.rotated(tilt).orthogonal(), (46 - absf(i - (many - 1) / 2.0) * 7) * s, (7.0 if many > 1 else 11.0) * s, clampf(k * 1.15 - i * 0.05, 0, 1), tones)
		"cross":
			for i in many:
				_slash(c, p, way.rotated(PI / 4 + i * PI / 2).orthogonal(), 62 * s, 10 * s, clampf(k * 1.3 - i * 0.25, 0, 1), tones)
		"cut": # one big sweep
			var head := FIG.ease_io(minf(k * 2, 1))
			var tail := FIG.ease_io(clampf(k * 1.8 - 0.75, 0, 1))
			if tail < 0.98:
				for layer: Array in [[1.0, 0, 0.8], [0.72, 2, 1.0], [0.36, 3, 1.0]]:
					var pts := []
					for i in 13:
						var t := lerpf(tail, head, i / 12.0)
						pts.append(p + way.rotated(-1.5 + t * 3.0) * 34 * s)
					for i in 13:
						var t := lerpf(head, tail, i / 12.0)
						pts.append(p + way.rotated(-1.5 + t * 3.0) * (34 - 17 * sin(i / 12.0 * PI) * layer[0]) * s)
					c.poly(pts, Color(tones[layer[1]], layer[2]))
		"jaws":
			var shut := FIG.ease_io(minf(k * 2.7, 1))
			var gap := (30 * (1 - shut) + sin(clampf(k * 2.7 - 1, 0, 1) * PI) * 3) * s
			for row: float in [-1.0, 1.0]:
				for i in many:
					var x := (i - (many - 1) / 2.0) * 10 * s
					var tall := (19 - absf(i - (many - 1) / 2.0) * 3.2) * s
					var gum := p + Vector2(x, row * (gap + tall - 2 * s) + absf(x) * 0.1 * row)
					for layer: Array in [[1.0, 0], [0.72, 2], [0.4, 3]]:
						var half: float = 6.4 * s * layer[0]
						c.convex([gum + Vector2(-half, 0), gum + Vector2(half, 0), gum + Vector2(0, -row * tall * (0.55 + layer[0] * 0.55))], Color(tones[layer[1]], fade))
			if shut >= 1:
				for i in 6:
					var out := p + Vector2.from_angle(i * 1.05 + 0.4) * (12 + 30 * (k - 0.37)) * s * Vector2(1.5, 0.8)
					c.ellipse(out.x, out.y, 2.6 * s * fade, 2.6 * s * fade, tones[2])
		"star":
			var pop := sin(minf(k * 1.6 + 0.25, 1.0) * PI / 2) * (1 - 0.3 * k)
			_star(c, p, 0.3 + k * 0.5, 30 * s * pop, many, 0.5, tones, fade)
			for i in many:
				var out := Vector2.from_angle(0.3 + (i + 0.5) / many * TAU)
				c.line([p + out * (24 + 14 * k) * s, p + out * (30 + 24 * k) * s], 2.4 * s * fade, Color(tones[2], fade))
		"streak":
			for i in many:
				var off := (i - (many - 1) / 2.0) * 7.5 * s
				var run := fposmod(i * 0.37, 1) * 16 * s
				var front := p + side * off + way * (lerpf(-26, 34, grow) * s - run)
				var long := (38 - absf(off) * 0.4) * (1 - k)
				c.line([front, front - way * long], 3.6 * s * fade, Color(tones[1], 0.8 * fade))
				c.line([front, front - way * long * 0.6], 1.6 * s * fade, Color(tones[3], fade))
		"ghosts": # where you just were
			for i in many:
				var t := i / float(many)
				var q := p + way * lerpf(-46, 34, t) * s * grow
				var a := clampf(fade * (0.2 + t * 0.5) - k * 0.15, 0, 1)
				c.ellipse(q.x, q.y, 14 * s * (0.6 + t * 0.4), 17 * s * (0.6 + t * 0.4), Color(tones[1], a * 0.7))
				c.ellipse(q.x, q.y, 9 * s * (0.6 + t * 0.4), 12 * s * (0.6 + t * 0.4), Color(tones[2], a * 0.6))
		"comet": # fire round you that trails behind
			var front := p + way * 22 * grow * s
			c.glow(front.x, front.y, 40 * s, tones[1], 0.55 * fade)
			for i in many * 2:
				var t := i / float(many * 2)
				var q := front - way * t * 52 * s + side * sin(k * 24 + i * 2.2) * (16 - 9 * t) * s
				var r := (13 - 10 * t) * s * fade
				c.ellipse(q.x, q.y, r, r, Color(tones[0 if i % 2 else 1], 0.6))
				c.ellipse(q.x + way.x * 2, q.y + way.y * 2, r * 0.55, r * 0.55, Color(tones[2], 0.75))
			var bow := []
			for i in 11:
				bow.append(front + way.rotated(-1.5 + i * 0.3) * 27 * s)
			for i in 11:
				bow.append(front - way * 3 * s + way.rotated(1.5 - i * 0.3) * (26 - 9 * sin(i / 10.0 * PI)) * s)
			c.poly(bow, Color(tones[2], 0.9 * fade))
		"wheel": # it turns round you, upright
			for i in many:
				var a := k * 15 * (1 if way.x >= 0 else -1) + i / float(many) * TAU
				var out := Vector2.from_angle(a)
				var turn := out.orthogonal() * (-1 if way.x >= 0 else 1)
				var q := p + way * 20 * grow * s + out * 25 * s
				for layer: Array in [[1.0, 0], [0.7, 1], [0.4, 2]]:
					c.convex([q + out * 7 * s * layer[0], q - turn * 5 * s * layer[0], q - out * 6 * s * layer[0], q + turn * 21 * s * layer[0] + out * 4 * s], Color(tones[layer[1]], fade))
			var hub := p + way * 20 * grow * s
			c.ring(hub.x, hub.y, 24 * s, 4 * s * fade, Color(tones[2], fade * 0.85))
		"sphere": # a rolling stone with you inside
			var q := p + way * 24 * grow * s + Vector2(0, -absf(sin(k * PI * 2)) * 9 * s)
			c.ellipse(q.x, q.y, 24 * s, 24 * s, Color(tones[0], fade))
			c.ellipse(q.x - 1.5 * s, q.y - 2 * s, 21.6 * s, 21 * s, Color(tones[1], fade))
			c.ellipse(q.x - 6 * s, q.y - 8 * s, 11 * s, 9 * s, Color(tones[2], 0.8 * fade))
			for i in many:
				var a := k * 12 * (1 if way.x >= 0 else -1) + i / float(many) * TAU
				var out := Vector2.from_angle(a)
				c.line([q + out * 19 * s, q + out.rotated(0.35) * 12 * s, q + out.rotated(-0.1) * 5 * s], 1.9 * s, Color(tones[0], fade))
		"shards":
			for i in many:
				var out := Vector2.from_angle(i * 2.4) * (12 + 36 * grow) * s * (0.6 + i % 3 * 0.25)
				var q := p + out + Vector2(0, (-44 * k + 70 * k * k) * s)
				var r := (5.4 - i % 3 * 1.1) * s * (0.4 + fade * 0.6)
				var turn := k * 9 + i
				c.convex([q + Vector2.from_angle(turn) * r * 1.3, q + Vector2.from_angle(turn + 1.4) * r * 1.3, q + Vector2.from_angle(turn + 3.0) * r * 1.4, q + Vector2.from_angle(turn + 4.6) * r * 1.2], Color(tones[0], fade))
				c.convex([q + Vector2.from_angle(turn) * r * 0.8, q + Vector2.from_angle(turn + 1.4) * r * 0.8, q + Vector2.from_angle(turn + 3.0) * r * 0.8, q + Vector2.from_angle(turn + 4.6) * r * 0.7], Color(tones[2 - i % 2], fade))
		"cloud":
			for i in many:
				var out := Vector2.from_angle(i * 2.4) * (4 + i * 2.6 + 15 * grow) * s * Vector2(1, 0.62)
				_puff(c, p + out - Vector2(0, 13 * k * s), (9 + 8 * grow - i * 0.4) * s, tones, 0.85 * fade)
		"stars":
			for i in many:
				var out := Vector2.from_angle(i / float(many) * TAU + k) * (8 + 33 * grow) * s
				_star(c, p + out + Vector2(0, -8 * sin(k * PI)) * s, k * 8 + i, (8.4 - i % 2 * 2.4) * s * (0.3 + 0.7 * fade), 5, 0.46, tones, fade)
		"bolts": # out of the sky
			c.glow(p.x, p.y, 50 * s, tones[1], 0.7 * fade)
			for i in many:
				var mine := clampf(k * 1.6 - i * 0.2, 0, 1)
				if mine <= 0 or mine >= 0.75:
					continue
				var foot := p + Vector2((i - (many - 1) / 2.0) * 21, 7 + i % 2 * 7) * s
				var pts := []
				for j in 8:
					pts.append(foot + Vector2((0.0 if j == 0 else sin(j * 2.6 + i * 3 + int(mine * 9)) * 11), -j * 16) * s)
				for layer: Array in [[9.0, 0], [6.0, 1], [2.6, 3]]:
					c.line(pts, layer[0] * s * (1 - mine), tones[layer[1]])
				_star(c, foot, i, 14 * s * (1 - mine), 7, 0.4, tones, 1.0)
		"arcs": # sparks that jump about
			c.glow(p.x, p.y, 40 * s, tones[1], 0.55 * fade)
			for i in many:
				var a := i / float(many) * TAU + int(k * 9) * 0.9
				var pts := []
				for j in 5:
					pts.append(p + Vector2.from_angle(a + sin(j * 2.4 + i + int(k * 12)) * 0.34) * (6 + j * 8 * (0.5 + grow / 2)) * s)
				for layer: Array in [[4.6, 0], [3.0, 1], [1.3, 3]]:
					c.line(pts, layer[0] * s * fade, tones[layer[1]])
		"leaves", "petals", "feathers":
			for i in many:
				var a := i * 2.4 + k * (2.6 if one[0] == "leaves" else 1.5)
				var out := Vector2(cos(a), sin(a) * 0.7) * (8 + 34 * grow * (0.6 + i % 3 * 0.2)) * s + Vector2(0, (-16 * sin(k * PI) + 20 * k * k) * s)
				_leaf(c, p + out, Vector2.from_angle(a + 1.2 + k * 5), (11 - i % 3 * 2) * s, tones, fade, one[0])
		"splash": # a crown of water
			for i in many:
				var a := i / float(many) * TAU
				var out := Vector2(cos(a) * 31 * grow, sin(a) * 15 * grow + 8)
				var up := sin(minf(k * 1.3 + 0.1, 1) * PI) * (26 + i % 3 * 9)
				var tip := p + (out * 1.25 + Vector2(0, -up)) * s
				var foot := p + out * 0.8 * s
				for layer: Array in [[1.0, 0], [0.72, 1], [0.36, 2]]:
					c.convex([foot + Vector2(-6, 0) * s * layer[0], tip, foot + Vector2(6, 0) * s * layer[0]], Color(tones[layer[1]], fade))
				c.ellipse(tip.x, tip.y - 4 * s, 3.2 * s * fade, 3.8 * s * fade, tones[2])
			c.ellipse(p.x, p.y + 8 * s, 30 * s * grow, 11 * s * grow, Color(tones[1], 0.7 * fade))
			c.ellipse(p.x - 4 * s, p.y + 7 * s, 18 * s * grow, 5 * s * grow, Color(tones[3], 0.6 * fade))
		"surge":
			_wave(c, p + way * 34 * grow * s, way, 34 * s * (0.5 + grow / 2), tones, fade, k * 9)
		"flakes":
			c.glow(p.x, p.y, 38 * s, tones[1], 0.4 * fade)
			for i in many:
				var out := Vector2.from_angle(i * 2.4 + k) * (8 + 30 * grow * (0.55 + i % 3 * 0.22)) * s
				_flake(c, p + out + Vector2(0, 10 * k * s), (10 - i % 3 * 2.4) * s, k * 4 + i, tones, fade)
		"fist", "palm", "foot":
			var hit := FIG.ease_io(minf(k * 3, 1))
			var q := p - way * (1 - hit) * 34 * s
			if one[0] == "foot":
				q = p - Vector2(0, (1 - hit) * 50 * s)
			for i in 3: # where it came from
				var back := (way if one[0] != "foot" else Vector2.DOWN) * (i + 1) * 11 * (1 - k) * s
				c.ellipse(q.x - back.x, q.y - back.y, (13 - i * 3) * s, (13 - i * 3) * s, Color(tones[1], (0.34 - i * 0.09) * fade))
			_limb(c, q, way, s * (1.16 - 0.16 * k), one[0], tones, fade)
			if k > 0.3:
				var open := FIG.ease_io((k - 0.3) / 0.7)
				c.ring(p.x, p.y, (14 + 26 * open) * s, 4 * s * (1 - open) + 0.5, Color(tones[3], 1 - open))
		"fists":
			for i in many:
				var mine := clampf(k * 1.8 - i * 0.18, 0, 1)
				if mine > 0 and mine < 1:
					var off := side * sin(i * 2.6) * 21 * s
					_limb(c, p + off + way * lerpf(-22, 12, FIG.ease_io(minf(mine * 2, 1))) * s, way, 0.72 * s, "fist", tones, clampf((1 - mine) * 3, 0, 1))
					if mine > 0.45:
						var at := p + off + way * 20 * s
						_star(c, at, i, 13 * s * (1 - mine), 7, 0.45, tones, 1.0)
		"drill", "horn":
			var q := p + way * lerpf(-20, 14, grow) * s
			var half := (13.0 if one[0] == "drill" else 8.6) * s
			for layer: Array in [[1.16, 0], [1.0, 1], [0.5, 2]]:
				c.convex([q + way * (34 * layer[0]) * s, q - way * 12 * s + side * half * layer[0], q - way * 12 * s - side * half * layer[0]], Color(tones[layer[1]], fade))
			for i in 5: # the thread of it
				var t := fposmod(i / 5.0 + (k * 5 if one[0] == "drill" else 0.0), 1)
				var wide := half * (1 - t) * 0.96
				var mid := q + way * (-12 + t * 44) * s
				c.line([mid + side * wide - way * 3 * s, mid - side * wide + way * 3 * s], (2.4 if one[0] == "drill" else 1.1) * s, Color(tones[0 if i % 2 else 3], fade * (1.0 if one[0] == "drill" else 0.6)))
			for i in 4:
				var out := q + way * (30 + 14 * k) * s + side * (i - 1.5) * 13 * k * s
				c.ellipse(out.x, out.y, 2.6 * s * fade, 2.6 * s * fade, tones[2])
		"rocks", "icicles":
			for i in many:
				var mine := clampf(k * 1.7 - i * 0.12, 0, 1)
				if mine <= 0:
					continue
				var foot := p + Vector2(cos(i * 2.4), sin(i * 2.4) * 0.66) * (4 + i * 5.4) * s
				var down := minf(mine / 0.5, 1)
				var q := foot - Vector2(0, (1 - down * down) * 110 * s)
				if down < 1:
					c.ellipse(foot.x, foot.y + 7 * s, 9 * s * down, 3.4 * s * down, Color(0, 0, 0, 0.35))
				else:
					_puff(c, foot + Vector2(0, 6 * s), 13 * s * (1 - mine) + 1, tones, (1 - mine))
				if one[0] == "rocks":
					_rock(c, q, (11 - i % 3 * 2) * s, i + down * 3, tones, clampf((1 - mine) * 3, 0, 1))
				else:
					for layer: Array in [[1.2, 0], [0.9, 1], [0.44, 3]]:
						c.convex([q + Vector2(-5.4 * layer[0], -22) * s, q + Vector2(5.4 * layer[0], -22) * s, q + Vector2(0, 9 * layer[0]) * s], Color(tones[layer[1]], clampf((1 - mine) * 3, 0, 1)))
		"web":
			_web(c, p, 38 * s * (0.4 + 0.6 * grow), 0.2, many, tones, fade)
		"needles":
			for i in many:
				var mine := clampf(k * 1.5 - i % 4 * 0.13, 0, 1)
				if mine > 0 and mine < 1:
					_needle(c, p + side * (i - (many - 1) / 2.0) * 6.4 * s + way * lerpf(-24, 34, mine) * s, way, 19 * s, tones, clampf((1 - mine) * 4, 0, 1))
		"vine", "vines":
			for i in many:
				var turn := (i - (many - 1) / 2.0) * 0.72
				var mine := clampf(k * 1.25 - i * 0.12, 0, 1)
				var long := sin(minf(mine * 1.1, 1) * PI) * 72 * s
				if long < 2:
					continue
				var pts := []
				for j in 11:
					var t := j / 10.0
					pts.append(p + way.rotated(turn + (0.9 - mine * 1.8) * t) * (6 * s + long * t) + side * sin(t * 7 + mine * 9) * 6 * t * s)
				for layer: Array in [[8.0, 0], [5.4, 1], [1.8, 2]]:
					c.line(pts, layer[0] * s, tones[layer[1]])
				for j: int in [4, 7]:
					_leaf(c, pts[j], way.rotated(turn + (1.2 if j == 4 else -1.2)), 8 * s, tones, 1.0, "leaves")
		"bubbles":
			for i in many:
				var mine := clampf(k * 1.4 - i % 5 * 0.08, 0, 1)
				if mine > 0 and mine < 1:
					var out := Vector2.from_angle(i * 2.4) * (8 + 28 * grow * (0.6 + i % 3 * 0.2)) * s
					_bubble(c, p + out - Vector2(0, 26 * mine * s), (9 - i % 3 * 2.2) * s * (0.5 + mine * 0.6), tones, 1.0 if mine < 0.8 else (1 - mine) * 5)
		"notes":
			for i in many:
				var out := Vector2.from_angle(i * 2.4 - 0.6) * (10 + 28 * grow) * s
				_note(c, p + out - Vector2(0, 18 * k * s), (11 - i % 2 * 2) * s, tones, fade, i)
		"coins":
			for i in many:
				var mine := clampf(k * 1.25 - i % 3 * 0.07, 0, 1)
				if mine <= 0 or mine >= 1:
					continue
				var q := p + Vector2(sin(i * 2.4) * 38 * mine, 6 + (-104 * mine + 112 * mine * mine) * (0.7 + i % 3 * 0.15)) * s
				var flat := maxf(absf(cos(mine * 13 + i)), 0.18)
				c.ellipse(q.x, q.y, 7.4 * flat * s + 0.8, 8 * s, tones[0])
				c.ellipse(q.x, q.y, 6 * flat * s, 6.6 * s, tones[1])
				c.ellipse(q.x - 1.2 * s * flat, q.y - 1.4 * s, 3 * flat * s, 3.4 * s, tones[3])
		"bone":
			var q := p + way * sin(k * PI) * 16 * s
			var turn := Vector2.from_angle(k * 17)
			c.ring(q.x, q.y, 27 * s, 3 * s * fade, Color(tones[1], 0.3 * fade))
			for layer: Array in [[1.5, 0], [0.0, 3]]:
				c.line([q - turn * 23 * s, q + turn * 23 * s], (6.4 + layer[0] * 1.6) * s, Color(tones[layer[1]], fade))
				for end: float in [-1.0, 1.0]:
					for half: float in [-1.0, 1.0]:
						var knob := q + turn * 24 * end * s + turn.orthogonal() * half * 5 * s
						c.ellipse(knob.x, knob.y, (5.4 + layer[0]) * s, (5.4 + layer[0]) * s, Color(tones[layer[1]], fade))
		"moon":
			var rise := p - Vector2(0, 30 * grow * s)
			c.glow(rise.x, rise.y, 60 * s, tones[2], 0.7 * fade)
			for layer: Array in [[24.0, 0], [22.4, 2], [17.0, 3]]:
				c.ellipse(rise.x, rise.y, layer[0] * s * grow, layer[0] * s * grow, Color(tones[layer[1]], fade))
			for spot: Array in [[-7, -5, 4.0], [6, 3, 5.0], [-3, 9, 2.6]]:
				c.ellipse(rise.x + spot[0] * s * grow, rise.y + spot[1] * s * grow, spot[2] * s * grow, spot[2] * 0.8 * s * grow, Color(tones[2], fade))
			for i in 6:
				var ray := p + Vector2((i - 2.5) * 12, 12) * s
				c.line([rise + (ray - rise) * 0.5, ray], 3 * s * fade, Color(tones[3], 0.5 * fade))
		"gears":
			for i in many:
				var way_round := 1 if i % 2 == 0 else -1
				var q := p + side * (i - (many - 1) / 2.0) * 33 * (1.5 - 0.5 * grow) * s
				for layer: Array in [[1.5, 0], [0.0, 1]]:
					for j in 8:
						var out := Vector2.from_angle(k * 11 * way_round + j * TAU / 8 + i * 0.4)
						c.line([q, q + out * (21 + layer[0]) * s], (7 + layer[0] * 2) * s, Color(tones[layer[1]], fade))
					c.ellipse(q.x, q.y, (16 + layer[0]) * s, (16 + layer[0]) * s, Color(tones[layer[1]], fade))
				c.ellipse(q.x - 2 * s, q.y - 2 * s, 11 * s, 10 * s, Color(tones[2], fade))
				c.ellipse(q.x, q.y, 5 * s, 5 * s, Color(tones[0], fade))
		"drain": # what it loses flies back to you
			c.glow(p.x, p.y, 34 * s, tones[1], 0.5 * (1 - k))
			for i in many:
				var mine := clampf(k * 1.5 - i * 0.06, 0, 1)
				if mine <= 0 or mine >= 1:
					continue
				var from := p + Vector2.from_angle(i * 2.4) * 22 * s
				var q := from.lerp(p - way * 74 * s, mine * mine) + side * sin(mine * PI) * (i % 3 - 1) * 20 * s
				var r := (6.6 - i % 3) * s * (1 - mine * 0.5)
				c.glow(q.x, q.y, r * 2.4, tones[1], 0.5)
				c.ellipse(q.x, q.y, r, r, tones[1])
				c.ellipse(q.x - r * 0.2, q.y - r * 0.2, r * 0.5, r * 0.5, tones[3])
		"tail": # one broad sweep, thick where it begins
			var turn := lerpf(-1.5, 1.5, FIG.ease_io(minf(k * 1.7, 1)))
			for i in 3: # where it just was
				_tail(c, p, way.rotated(turn - (i + 1) * 0.22), 56 * s, 7 * s, turn, tones, 0.2 * fade)
			_tail(c, p, way.rotated(turn), 58 * s, 9 * s, turn, tones, fade)
		"wings":
			var beat := sin(minf(k * 1.3, 1) * PI)
			for half: float in [-1.0, 1.0]:
				var root := p + side * half * 6 * s
				for layer: Array in [[1.1, 0], [0.94, 1], [0.6, 3]]:
					for j in 4:
						var out := (side * half).rotated(half * (-0.9 + beat * 1.3 + j * 0.3) * (1 if way.cross(side) > 0 else -1))
						var long: float = (50 - j * 8) * s * layer[0] * (0.5 + beat / 2)
						c.convex([root, root + out * long * 0.5 + out.orthogonal() * 7 * s * layer[0], root + out * long, root + out * long * 0.5 - out.orthogonal() * 7 * s * layer[0]], Color(tones[layer[1]], fade))
		"coil": # it winds round and pulls tight
			var tight := lerpf(34, 17, FIG.ease_io(minf(k * 1.8, 1))) * s
			for i in many:
				var high := (i - (many - 1) / 2.0) * 10 * s
				for layer: Array in [[7.0, 0], [4.6, 1], [1.6, 3]]:
					var pts := []
					for j in 13:
						var a := j / 12.0 * PI + 0.05
						pts.append(p + Vector2(cos(a) * tight, high + sin(a) * tight * 0.34 + j * 0.5 * s))
					c.line(pts, layer[0] * s, Color(tones[layer[1]], fade))
		"pit": # the ground turns and sinks
			for i in many + 2:
				var r := 40 * s * grow * (1 - i * 0.16)
				c.ellipse(p.x, p.y + (8 + i * 1.4) * s, r, r * 0.5, Color(tones[i % 2].darkened(i * 0.09), 0.9 * fade))
			for arm in many:
				var pts := []
				for j in 9:
					pts.append(p + Vector2(0, 11 * s) + Vector2.from_angle(arm * TAU / many + j * 0.42 - k * 9) * Vector2(1, 0.5) * (38 - j * 4) * s * grow)
				c.line(pts, 2.6 * s, Color(tones[2], fade))
		"swarm":
			for i in many:
				var a := i * 2.4 + k * (9 if i % 2 else -8)
				_bee(c, p + Vector2(cos(a) * (12 + i * 2.6), sin(a * 1.3) * (9 + i * 1.8)) * s * (0.6 + grow * 0.5), 4.4 * s, k * 50 + i, tones, fade)
		"waves":
			for i in many:
				var mine := clampf(k * 1.5 - i * 0.16, 0, 1)
				if mine > 0 and mine < 1:
					c.ring(p.x, p.y, 42 * s * FIG.ease_io(mine), 5 * s * (1 - mine) + 0.8, Color(tones[1 + i % 2], 1 - mine))
					c.ring(p.x, p.y, 37 * s * FIG.ease_io(mine), 1.6 * s * (1 - mine) + 0.4, Color(tones[3], 1 - mine))
		"eye":
			var wide := sin(minf(k * 1.1, 1) * PI)
			c.glow(p.x, p.y, 44 * s, tones[1], 0.6 * fade)
			for layer: Array in [[1.0, 0], [0.88, 3]]:
				var pts := []
				for i in 12:
					pts.append(p + Vector2(lerpf(-33, 33, i / 12.0), -sin(i / 12.0 * PI) * 21 * wide) * s * layer[0])
				for i in 12:
					pts.append(p + Vector2(lerpf(33, -33, i / 12.0), sin(i / 12.0 * PI) * 21 * wide) * s * layer[0])
				if wide > 0.06:
					c.convex(pts, tones[layer[1]])
			if wide > 0.3:
				c.ellipse(p.x, p.y, 12 * s, minf(12, 17 * wide) * s, tones[1])
				c.ellipse(p.x, p.y, 5 * s, minf(8, 13 * wide) * s, tones[0])
				c.ellipse(p.x - 3.4 * s, p.y - 4 * s, 2.4 * s, 2.4 * s * wide, Color.WHITE)
		"tongue":
			var long := sin(minf(k * 1.05, 1) * PI) * 62 * s
			var bend := (0.75 - k * 1.5)
			var middle := []
			for i in 9:
				var t := i / 8.0
				middle.append(p + way.rotated(bend * t) * (8 * s + long * t))
			for layer: Array in [[1.0, 0], [0.76, 1]]:
				for i in 9:
					var r: float = (7.4 + 3.4 * i / 8.0) * s * layer[0]
					c.ellipse(middle[i].x, middle[i].y, r, r, tones[layer[1]])
			c.line(middle.slice(0, 8), 2.2 * s, tones[0].lerp(tones[1], 0.4))
			c.line(middle.map(func(q: Vector2) -> Vector2: return q - Vector2(0, 4.6 * s)).slice(1), 2 * s, tones[2])
			for i in 3:
				var q := p + way.rotated(bend) * (long + 12 * s) + Vector2(i * 6 - 6, 16 * k * (1 + i * 0.4)) * s
				c.ellipse(q.x, q.y, 2.2 * s * fade, 3 * s * fade, Color("d5f1ff"))
		"zigzag": # so quick that only its way is to be seen
			var pts := []
			for i in many + 1:
				pts.append(p - way * 30 * s + way * i / float(many) * 78 * s + side * (0.0 if i in [0, many] else (i % 2 * 2 - 1) * 17.0) * s)
			var shown := pts.slice(int(clampf(k * 1.7 - 0.7, 0, 1) * many), 2 + int(minf(k * 2.4, 1) * (many - 1)))
			if shown.size() > 1:
				for layer: Array in [[8.0, 0], [5.4, 1], [2.4, 3]]:
					c.line(shown, layer[0] * s * fade, tones[layer[1]])
		"spikes":
			for i in many:
				var a := i / float(many) * TAU + 0.2
				var out := Vector2(cos(a), sin(a) * 0.62)
				var q := p + out * 15 * s + Vector2(0, 9 * s)
				var tall := 32 * s * sin(clampf(k * 1.25 - i % 3 * 0.06, 0, 1) * PI)
				if tall > 1:
					for layer: Array in [[1.0, 0], [0.7, 1], [0.34, 2]]:
						c.convex([q + Vector2(-6 * s * layer[0], 0), q + Vector2(6 * s * layer[0], 0), q + Vector2(out.x * 15 * s, -tall * (0.5 + layer[0] * 0.5))], tones[layer[1]])
		"cracks":
			for i in many:
				var a := i / float(many) * TAU + 0.25
				var long := (42 if i % 2 else 29) * s * grow
				var pts := []
				for j in 5:
					pts.append(p + (Vector2.from_angle(a + (j % 2 * 2 - 1) * 0.16) * long * j / 4.0) * Vector2(1, 0.7) + Vector2(0, 8 * s))
				c.line(pts, 4.6 * s * fade, tones[0])
				c.line(pts.slice(0, 4), 1.6 * s * fade, tones[3])
		"hearts":
			for i in many:
				var q := p + Vector2(sin(i * 2.4 + k * 3) * (10 + i * 4), 12 - 52 * k - i % 3 * 9) * s
				var r := (7.6 - i % 3 * 1.4) * s * sin(minf(k * 2.6 + 0.1, 1) * PI / 2) * fade
				for layer: Array in [[1.24, 0], [1.0, 1]]:
					var b: float = r * layer[0]
					c.ellipse(q.x - b * 0.46, q.y - b * 0.3, b * 0.58, b * 0.58, tones[layer[1]])
					c.ellipse(q.x + b * 0.46, q.y - b * 0.3, b * 0.58, b * 0.58, tones[layer[1]])
					c.convex([q + Vector2(-b * 0.98, -b * 0.06), q + Vector2(b * 0.98, -b * 0.06), q + Vector2(0, b * 1.1)], tones[layer[1]])
				c.ellipse(q.x - r * 0.42, q.y - r * 0.44, r * 0.2, r * 0.2, tones[3])
		"embers":
			for i in many:
				var q := p + Vector2(sin(i * 2.4) * (8 + 24 * grow), 8 - (14 + i % 4 * 12) * k - cos(i * 2.4) * 12 * grow) * s
				var r := (3.8 - i % 3 * 0.8) * s * fade
				c.ellipse(q.x, q.y, r * 1.5, r * 1.5, Color(tones[1], 0.55))
				c.ellipse(q.x, q.y, r, r, tones[2])
		"five": # five arms of fire
			c.glow(p.x, p.y, 54 * s, tones[1], 0.6 * fade)
			_five(c, p, k * 0.35, 36 * s * sin(minf(k * 1.8 + 0.15, 1) * PI / 2), tones, fade)
		"fountain": # drops that are thrown up and come down
			c.glow(p.x, p.y, 36 * s, tones[1], 0.5 * fade)
			for i in many:
				var mine := clampf(k * 1.3 - i % 4 * 0.08, 0, 1)
				if mine <= 0 or mine >= 1:
					continue
				var q := p + Vector2(sin(i * 2.4) * 44 * mine, 8 + (-118 * mine + 120 * mine * mine) * (0.7 + i % 3 * 0.16)) * s
				var r := (7 - i % 3 * 1.4) * s * (1 - mine * 0.4)
				c.ellipse(q.x, q.y, r, r * 1.16, tones[0])
				c.ellipse(q.x, q.y, r * 0.74, r * 0.86, tones[1])
				c.ellipse(q.x - r * 0.16, q.y - r * 0.2, r * 0.36, r * 0.4, tones[2])
		"meteors":
			for i in many:
				var mine := clampf(k * 1.9 - i * 0.18, 0, 1)
				var spot := p + Vector2(cos(i * 2.4), sin(i * 2.4) * 0.66) * (i * 7.0) * s
				if mine <= 0:
					continue
				if mine < 0.55:
					var q := spot + Vector2(34, -96) * s * (1 - mine / 0.55)
					c.line([q, q + Vector2(13, -36) * s], 9 * s, Color(tones[0], 0.5))
					c.line([q, q + Vector2(9, -25) * s], 5 * s, Color(tones[2], 0.8))
					c.ellipse(q.x, q.y, 8 * s, 8 * s, TONES.rock[0])
					c.ellipse(q.x - s, q.y - s, 5.6 * s, 5.6 * s, tones[1])
				else:
					var after := (mine - 0.55) / 0.45
					c.glow(spot.x, spot.y, 30 * s, tones[1], 0.7 * (1 - after))
					c.ring(spot.x, spot.y, (5 + 17 * after) * s, 4 * s * (1 - after) + 0.5, Color(tones[2], 1 - after))
					_tongue(c, spot + Vector2(0, 5 * s), 24 * s * (1 - after), 13 * s * (1 - after), 0, tones)


## One flame that stands on `p`.
static func _tongue(c: PEN, p: Vector2, tall: float, wide: float, lean: float, tones: Array) -> void:
	if tall < 1 or wide < 0.6:
		return
	for layer: Array in [[1.0, 0], [0.76, 1], [0.48, 2], [0.24, 3]]:
		var h: float = tall * layer[0]
		var w: float = wide * layer[0] / 2
		c.convex([p + Vector2(lean * layer[0], -h), p + Vector2(w * 0.62 + lean * 0.3 * layer[0], -h * 0.6), p + Vector2(w, -h * 0.28), p + Vector2(w * 0.72, -h * 0.04), p + Vector2(0, h * 0.05), p + Vector2(-w * 0.72, -h * 0.04), p + Vector2(-w, -h * 0.28), p + Vector2(-w * 0.62 + lean * 0.3 * layer[0], -h * 0.6)], tones[layer[1]])


static func _slash(c: PEN, mid: Vector2, along: Vector2, long: float, wide: float, k: float, tones: Array) -> void:
	var head := FIG.ease_io(minf(k * 2.4, 1))
	var tail := FIG.ease_io(clampf(k * 2 - 0.95, 0, 1))
	if head - tail < 0.03:
		return
	var a := mid + along * long * (tail - 0.5)
	var b := mid + along * long * (head - 0.5)
	var bow := along.orthogonal()
	for layer: Array in [[1.0, 0], [0.66, 2], [0.3, 3]]:
		var w: float = wide / 2 * layer[0]
		c.poly([a, a.lerp(b, 0.3) + bow * (w + 2.4), a.lerp(b, 0.6) + bow * (w * 1.1 + 2.6), b, a.lerp(b, 0.6) - bow * (w * 0.9 - 2.6), a.lerp(b, 0.3) - bow * (w * 0.8 - 2.4)], tones[layer[1]])


static func _star(c: PEN, p: Vector2, turn: float, r: float, points: int, inner: float, tones: Array, fade: float) -> void:
	if r < 0.8:
		return
	for layer: Array in [[1.0, 0], [0.84, 1], [0.6, 2], [0.32, 3]]:
		var pts := []
		for i in points * 2:
			pts.append(p + Vector2.from_angle(turn - PI / 2 + i * PI / points) * r * layer[0] * (1.0 if i % 2 == 0 else inner))
		c.poly(pts, Color(tones[layer[1]], fade))


static func _five(c: PEN, p: Vector2, turn: float, r: float, tones: Array, fade: float) -> void:
	for layer: Array in [[1.0, 0], [0.78, 1], [0.52, 2], [0.26, 3]]:
		for i in 5:
			var out := Vector2.from_angle(turn - PI / 2 + i / 5.0 * TAU)
			var side := out.orthogonal()
			var w: float = r * 0.27 * layer[0]
			var long: float = r * (0.5 + 0.5 * layer[0])
			c.convex([p - out * w * 0.5 + side * w, p + out * long * 0.66 + side * w * 1.3, p + out * long * 1.1, p + out * long * 0.66 - side * w * 1.3, p - out * w * 0.5 - side * w], Color(tones[layer[1]], fade))
		c.ellipse(p.x, p.y, r * 0.38 * layer[0], r * 0.38 * layer[0], Color(tones[layer[1]], fade))


static func _puff(c: PEN, p: Vector2, r: float, tones: Array, a: float) -> void:
	c.ellipse(p.x, p.y + r * 0.1, r, r * 0.9, Color(tones[0], a * 0.7))
	c.ellipse(p.x - r * 0.08, p.y - r * 0.08, r * 0.82, r * 0.72, Color(tones[1], a))
	c.ellipse(p.x - r * 0.26, p.y - r * 0.3, r * 0.42, r * 0.32, Color(tones[2], a * 0.8))


# --- Parts that several pieces use ---

## One leaf, petal or feather that points along `way`.
static func _leaf(c: PEN, p: Vector2, way: Vector2, long: float, tones: Array, fade: float, kind: String) -> void:
	var half := way.orthogonal() * long * (0.36 if kind == "leaves" else 0.5 if kind == "petals" else 0.24)
	var tip := way * long
	for layer: Array in [[1.16, 0], [0.9, 1]]:
		c.convex([p - tip * layer[0], p - tip * 0.3 + half * layer[0], p + tip * 0.4 + half * 0.8 * layer[0], p + tip * layer[0], p + tip * 0.4 - half * 0.8 * layer[0], p - tip * 0.3 - half * layer[0]], Color(tones[layer[1]], fade))
	c.line([p - tip * 0.8, p + tip * 0.7], maxf(long * 0.12, 0.8), Color(tones[2 if kind != "feathers" else 3], fade))
	if kind == "petals":
		c.ellipse(p.x - half.x * 0.3, p.y - half.y * 0.3, long * 0.3, long * 0.3, Color(tones[3], 0.7 * fade))


static func _needle(c: PEN, p: Vector2, way: Vector2, long: float, tones: Array, fade: float) -> void:
	for layer: Array in [[1.0, 0, 3.4], [0.9, 1, 2.3], [0.6, 3, 1.0]]:
		var half: Vector2 = way.orthogonal() * layer[2]
		c.convex([p + way * long * 0.5 * layer[0], p - way * long * 0.3 + half, p - way * long * 0.5 * layer[0], p - way * long * 0.3 - half], Color(tones[layer[1]], fade))


static func _bubble(c: PEN, p: Vector2, r: float, tones: Array, fade: float) -> void:
	if r < 0.7:
		return
	c.ellipse(p.x, p.y, r, r, Color(tones[1], 0.35 * fade))
	c.ring(p.x, p.y, r, maxf(r * 0.24, 0.8), Color(tones[2], fade))
	c.ellipse(p.x - r * 0.36, p.y - r * 0.4, r * 0.26, r * 0.2, Color(tones[3], fade))


static func _rock(c: PEN, p: Vector2, r: float, turn: float, tones: Array, fade: float) -> void:
	for layer: Array in [[1.18, 0], [1.0, 1]]:
		c.convex(range(7).map(func(i: int) -> Vector2: return p + Vector2.from_angle(turn + i * TAU / 7) * r * layer[0] * (1.0 - 0.18 * (i % 2))), Color(tones[layer[1]], fade))
	c.convex(range(5).map(func(i: int) -> Vector2: return p + Vector2(-r * 0.2, -r * 0.26) + Vector2.from_angle(turn + i * TAU / 5) * r * 0.5), Color(tones[2], fade))


static func _flake(c: PEN, p: Vector2, r: float, turn: float, tones: Array, fade: float) -> void:
	for layer: Array in [[0.36, 0], [0.18, 3]]:
		for i in 3:
			var out := Vector2.from_angle(turn + i * PI / 3)
			c.line([p - out * r, p + out * r], maxf(r * layer[0], 0.8), Color(tones[layer[1]], fade))
			for end: float in [-1.0, 1.0]:
				var knot := p + out * r * 0.55 * end
				c.line([knot + (out * end).rotated(0.8) * r * 0.4, knot, knot + (out * end).rotated(-0.8) * r * 0.4], maxf(r * layer[0] * 0.8, 0.7), Color(tones[layer[1]], fade))


static func _crescent(c: PEN, p: Vector2, way: Vector2, r: float, tones: Array, fade: float) -> void:
	for layer: Array in [[1.0, 0], [0.72, 1], [0.36, 3]]:
		var pts := []
		for i in 10:
			pts.append(p + way.rotated(-1.35 + i * 0.3) * r)
		for i in 10:
			pts.append(p + way.rotated(1.35 - i * 0.3) * r * (1 - 0.5 * sin(i / 9.0 * PI) * layer[0]))
		c.poly(pts, Color(tones[layer[1]], fade))


static func _heart(c: PEN, p: Vector2, r: float, tones: Array, fade: float) -> void:
	for layer: Array in [[1.24, 0], [1.0, 1]]:
		var b: float = r * layer[0]
		c.ellipse(p.x - b * 0.46, p.y - b * 0.3, b * 0.58, b * 0.58, Color(tones[layer[1]], fade))
		c.ellipse(p.x + b * 0.46, p.y - b * 0.3, b * 0.58, b * 0.58, Color(tones[layer[1]], fade))
		c.convex([p + Vector2(-b * 0.98, -b * 0.06), p + Vector2(b * 0.98, -b * 0.06), p + Vector2(0, b * 1.1)], Color(tones[layer[1]], fade))
	c.ellipse(p.x - r * 0.42, p.y - r * 0.44, r * 0.2, r * 0.2, Color(tones[3], fade))


static func _note(c: PEN, p: Vector2, r: float, tones: Array, fade: float, which: int) -> void:
	for layer: Array in [[1.6, 0], [0.0, 2]]:
		var tone := Color(tones[layer[1]], fade)
		c.ellipse(p.x, p.y, r * 0.5 + layer[0], r * 0.38 + layer[0], tone)
		c.line([p + Vector2(r * 0.4, 0), p + Vector2(r * 0.4, -r * 1.3)], r * 0.18 + layer[0] * 1.4, tone)
		if which % 2 == 0:
			c.line([p + Vector2(r * 0.4, -r * 1.3), p + Vector2(r * 1.0, -r * 0.9), p + Vector2(r * 0.9, -r * 0.5)], r * 0.22 + layer[0] * 1.4, tone)
		else:
			c.ellipse(p.x + r * 1.2, p.y - r * 0.1, r * 0.5 + layer[0], r * 0.38 + layer[0], tone)
			c.line([p + Vector2(r * 1.6, -r * 0.1), p + Vector2(r * 1.6, -r * 1.4), p + Vector2(r * 0.4, -r * 1.3)], r * 0.2 + layer[0] * 1.4, tone)


static func _web(c: PEN, p: Vector2, r: float, turn: float, many: int, tones: Array, fade: float) -> void:
	for layer: Array in [[3.2, 0], [1.5, 3]]:
		for i in many:
			c.line([p, p + Vector2.from_angle(turn + i * TAU / many) * r], layer[0], Color(tones[layer[1]], fade))
		for ring in 3:
			var pts := []
			for i in many * 2 + 1:
				pts.append(p + Vector2.from_angle(turn + i * PI / many) * r * (ring + 1) * 0.3 * (1.0 if i % 2 == 0 else 0.84))
			c.line(pts, layer[0] * 0.8, Color(tones[layer[1]], fade))


static func _bee(c: PEN, p: Vector2, r: float, beat: float, tones: Array, fade: float) -> void:
	for half: float in [-1.0, 1.0]:
		c.ellipse(p.x + half * r * 0.7, p.y - r * 0.8, r * 0.7, r * (0.4 + 0.3 * absf(sin(beat))), Color(1, 1, 1, 0.55 * fade))
	c.ellipse(p.x, p.y, r * 1.2, r * 0.95, Color(tones[0].darkened(0.4), fade))
	c.ellipse(p.x, p.y, r * 0.9, r * 0.68, Color(tones[1], fade))
	c.line([p + Vector2(0, -r * 0.6), p + Vector2(0, r * 0.6)], r * 0.36, Color(tones[0].darkened(0.4), fade))


## A wave that rolls along `way`, with foam on top.
static func _wave(c: PEN, p: Vector2, way: Vector2, half: float, tones: Array, fade: float, now: float) -> void:
	var side := way.orthogonal()
	for layer: Array in [[1.0, 0, 0.9], [0.82, 1, 0.92], [0.56, 2, 0.9]]:
		var pts := []
		for i in 13:
			var t := i / 6.0 - 1
			pts.append(p + side * t * half * 1.25 * layer[0] + way * (half * 0.42 * (1 - t * t) + sin(t * 9 + now) * 1.6) - Vector2(0, half * 0.34 * (1 - t * t)))
		for i in 13:
			var t := 1 - i / 6.0
			pts.append(p + side * t * half * 1.25 * layer[0] - way * half * 0.42 * (1 - t * t) * layer[0])
		c.poly(pts, Color(tones[layer[1]], layer[2] * fade))
	for i in 9:
		var t := i / 4.0 - 1
		var q := p + side * t * half * 1.16 + way * half * 0.44 * (1 - t * t) - Vector2(0, half * 0.36 * (1 - t * t))
		var r := half * (0.15 + 0.05 * sin(now * 1.7 + i * 2))
		c.ellipse(q.x, q.y, r, r, Color(tones[3], fade))


## A fist, a flat hand or a foot, with lines round it.
static func _limb(c: PEN, p: Vector2, way: Vector2, s: float, kind: String, tones: Array, fade: float) -> void:
	c.save()
	c.translate(p.x, p.y)
	if kind != "foot":
		c.rotate(way.angle())
		if way.x < 0:
			c.scale(1, -1)
	c.scale(s, s)
	var ink := Color(tones[0].darkened(0.35), fade)
	var skin := Color(tones[1], fade)
	var lit := Color(tones[2], fade)
	match kind:
		"fist":
			c.round_rect(Rect2(-16, -13, 30, 27), 9, ink)
			c.round_rect(Rect2(-14, -11, 26, 23), 7.4, skin)
			for i in 4:
				c.round_rect(Rect2(3, -11.6 + i * 5.9, 12, 6.6), 3, ink)
				c.round_rect(Rect2(3.6, -10.6 + i * 5.9, 10.2, 4.8), 2.3, lit)
			c.round_rect(Rect2(-7, -1, 14, 7.4), 3.4, ink)
			c.round_rect(Rect2(-6, 0, 12, 5.4), 2.6, lit)
		"palm":
			for i in 4:
				c.round_rect(Rect2(-2, -14 + i * 7, 21 - absf(i - 1.4) * 2.4, 7.4), 3.6, ink)
			c.round_rect(Rect2(-15, -14, 24, 28.4), 8, ink)
			c.save()
			c.rotate(0.8)
			c.round_rect(Rect2(0, 8, 9, 14), 4, ink)
			c.round_rect(Rect2(1.2, 8, 6.6, 12.6), 3.2, skin)
			c.restore()
			for i in 4:
				c.round_rect(Rect2(0, -12.8 + i * 7, 17.6 - absf(i - 1.4) * 2.4, 5), 2.5, lit)
			c.round_rect(Rect2(-13.6, -12.6, 21, 25.6), 7, skin)
			c.ellipse(-3, 1, 6, 7, lit)
		"foot":
			c.ellipse(0, 4, 13.6, 15.4, ink)
			c.ellipse(0, 4, 11.8, 13.6, skin)
			for i in 3:
				var x := (i - 1) * 9.0
				c.ellipse(x, 16 - absf(x) * 0.3, 5.6, 6.4, ink)
				c.ellipse(x, 15.6 - absf(x) * 0.3, 4.2, 5, lit)
			c.ellipse(-3, -1, 5, 6, lit)
	c.restore()


static func _tail(c: PEN, p: Vector2, way: Vector2, long: float, thick: float, bend: float, tones: Array, fade: float) -> void:
	for layer: Array in [[1.2, 0], [0.92, 1], [0.4, 2]]:
		var left := []
		var right := []
		for i in 9:
			var t := i / 8.0
			var out := way.rotated(-bend * 0.42 * t * t)
			var q := p + out * (8 + (long - 8) * t)
			var half: float = (thick * (1 - t * 0.74) + sin(t * PI) * 2) * layer[0]
			left.append(q + out.orthogonal() * half)
			right.push_front(q - out.orthogonal() * half)
		c.poly(left + [left[-1].lerp(right[0], 0.5) + way * 5 * layer[0]] + right, Color(tones[layer[1]], fade))
