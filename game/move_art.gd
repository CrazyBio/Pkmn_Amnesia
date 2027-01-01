extends RefCounted
## How attacks look in a dungeon. Every attack that a fire Pokémon of ours can learn has three animations (owner, 0.19.0),
## put together from the pieces at the bottom of this file; CHOSEN says which one the game shows. An attack with the body is
## drawn by close() in front of you, or by around() when it comes from a button. One that flies has flight() on its way
## and land() where it hits. `k` runs from 0 to 1 over the animation.

const PEN := preload("res://game/pen.gd")
const FIG := preload("res://game/figures.gd")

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
const SWEEPS := ["comet", "streak", "ghosts", "sphere", "tongue", "zigzag"]
const TURNS := ["wheel"]


static func has(move: String) -> bool:
	return BODY.has(move) or FLYING.has(move)


## `turn` is how many times it was used before.
static func look_of(move: String, turn: int) -> int:
	return CHOSEN.get(move, turn % 3)


## An attack with the body, in front of who stands at `at`.
static func close(c: PEN, move: String, look: int, at: Vector2, way: Vector2, k: float, size := 1.0) -> void:
	for one: Array in BODY[move][look]:
		_piece(c, one, at + way * one[2] * size, way, k, size)


## The same from a button: all round. What surrounds you is bigger, the rest comes down on every side, one after another.
static func around(c: PEN, move: String, look: int, at: Vector2, way: Vector2, k: float) -> void:
	var tones: Array = TONES[BODY[move][look][0][1]]
	c.ring(at.x, at.y + 6, 112 * FIG.ease_io(minf(k * 1.5, 1)), 5 * (1 - k) + 0.6, Color(tones[1], (1 - k) * 0.7))
	for one: Array in BODY[move][look]:
		if one[0] in SWEEPS: # once round
			var out := way.rotated(FIG.ease_io(k) * TAU)
			_piece(c, one, at + out * (0 if one[0] == "tongue" else 22), out, k, 1.7)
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
	for one: Array in FLYING[move][look][3]:
		_piece(c, one, at, way, k, size)


## On its way, from where it left to where it is now.
static func flight(c: PEN, move: String, look: int, from: Vector2, at: Vector2, way: Vector2, now: float, size := 1.0) -> void:
	var it: Array = FLYING[move][look]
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
