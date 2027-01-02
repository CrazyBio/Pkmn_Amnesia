extends RefCounted
## The five dungeons (owner, 0.21.0): who lives there, how strong they are, and the bosses. Beating the last wave of one
## opens the next. The rules are in dungeon.gd, what they look like in cave_art.gd. Waves, levels and types are the owner's;
## the names of the last one, the chests, the eggs and the bosses are ours. No drawing.

const FACTS := preload("res://game/facts.gd")

const EACH_BOSS := 5 # waves
const TO_BEAT := 50 # Pokémon in the first wave of each

## `key` is what its egg and chest are called after. `more` is how many more come in each next wave: fewer where there are
## more waves, or a visit would take hours. `hits` is how hard their attacks land, and `exp` how many times the usual experience everyone there gives. `first`,
## `second` and `third` are who lives there, by stage. `bosses`: wave -> [who, what you read].
const ALL := [
	{"key": "mossy", "name": "Mossy Cave", "who": "Grass and bug Pokémon", "waves": 15, "more": 25, "levels": [8, 10], "boss": 16, "hits": 1.0, "exp": 1.0,
		"first": [10, 13, 43, 46, 69, 165, 167, 187, 265, 401],
		"second": [11, 14, 44, 47, 70, 166, 168, 188, 266, 402],
		"third": [12, 15, 45, 71, 189, 267, 3],
		"bosses": {
			5: [15, "A giant Beedrill dives out of the dark!"],
			10: [71, "A giant Victreebel swings down from the roof!"],
			15: [3, "The ground shakes. A giant Venusaur!"]}},
	{"key": "sandy", "name": "Quicksand Cave", "who": "Ground and rock Pokémon", "waves": 20, "more": 15, "levels": [12, 15], "boss": 20, "hits": 1.15, "exp": 1.5,
		"first": [27, 50, 74, 95, 104, 111, 231, 246, 207, 328, 449, 551, 524, 529, 557, 408, 410],
		"second": [28, 51, 75, 105, 112, 232, 247, 329, 450, 552, 525, 530, 409, 411, 472],
		"third": [76, 464, 248, 553, 526],
		"bosses": {
			5: [28, "The sand bursts open. A giant Sandslash!"],
			10: [450, "The quicksand rises. A giant Hippowdon!"],
			15: [553, "Two eyes glow in the dust. A giant Krookodile!"],
			20: [248, "The walls crack. A giant Tyranitar!"]}},
	{"key": "rusty", "name": "Abandoned Factory", "who": "Electric and steel Pokémon", "waves": 25, "more": 10, "levels": [20, 24], "boss": 30, "hits": 0.28, "exp": 3.5,
		"first": [81, 100, 239, 309, 403, 179, 304, 374, 436, 599, 595, 597, 602, 624, 311, 312, 417],
		"second": [82, 101, 125, 310, 404, 180, 305, 375, 437, 600, 596, 598, 603, 625],
		"third": [462, 466, 405, 181, 306, 376, 601, 604],
		"bosses": {
			5: [101, "An alarm goes off. A giant Electrode rolls in!"],
			10: [462, "Every screw starts to shake. A giant Magnezone!"],
			15: [208, "The floor tears open. A giant Steelix!"],
			20: [466, "The lights flash on. A giant Electivire!"],
			25: [376, "The machines fall silent. A giant Metagross!"]}},
	{"key": "crystal", "name": "Crystal Cavern", "who": "Ice and psychic Pokémon", "waves": 30, "more": 8, "levels": [30, 34], "boss": 40, "hits": 0.25, "exp": 6.0,
		"first": [220, 361, 215, 238, 363, 582, 613, 459, 63, 96, 177, 307, 325, 517, 574, 577, 605],
		"second": [221, 362, 461, 124, 364, 583, 614, 460, 64, 97, 178, 308, 326, 518, 575, 578, 606, 478],
		"third": [473, 365, 584, 65, 576, 579, 282],
		"legends": [144],
		"bosses": {
			5: [124, "Somebody sings in the cold. A giant Jynx!"],
			10: [362, "The air freezes. A giant Glalie!"],
			15: [65, "Your thoughts are not your own. A giant Alakazam!"],
			20: [473, "The ice breaks. A giant Mamoswine!"],
			25: [282, "The crystals light up. A giant Gardevoir!"],
			30: [144, "Snow falls inside the cave. It is Articuno!"]}},
	{"key": "cinder", "name": "Cinderscale Cave", "who": "Fire and dragon Pokémon", "waves": 35, "more": 6, "levels": [40, 45], "boss": 50, "hits": 0.12, "exp": 10.0,
		"first": [4, 37, 58, 77, 240, 155, 218, 228, 322, 554, 607, 147, 371, 443, 610, 633],
		"second": [5, 38, 59, 78, 126, 156, 219, 229, 323, 555, 608, 148, 372, 444, 611, 634],
		"third": [6, 467, 157, 609, 149, 373, 445, 612, 635],
		"legends": [643],
		"bosses": {
			5: [59, "Something howls. A giant Arcanine!"],
			10: [467, "The rock melts. A giant Magmortar!"],
			15: [6, "Wings beat over the lava. A giant Charizard!"],
			20: [445, "A fin cuts through the ash. A giant Garchomp!"],
			25: [373, "The roof comes down. A giant Salamence!"],
			30: [149, "The heat stands still. A giant Dragonite!"],
			35: [643, "White fire fills the cave. It is Reshiram!"]}},
]
## Who comes in each wave of the Mossy Cave. The others follow from their lists: see kinds().
const MOSSY := {
	1: [10, 13, 43, 69, 165, 187, 265, 401],
	2: [10, 13, 43, 46, 69, 165, 167, 187, 265, 401, 11, 14],
	3: [43, 46, 69, 165, 167, 401, 11, 14, 44, 166, 188, 266, 402],
	4: [46, 167, 11, 44, 47, 70, 166, 168, 188, 402, 12, 189],
	5: [13, 14, 13, 14, 165, 166, 46, 167, 11, 401], # those of Beedrill
	6: [43, 44, 69, 70, 187, 188, 46, 47, 401, 402],
	7: [44, 70, 188, 47, 166, 168, 266, 11, 14, 402],
	8: [44, 70, 188, 47, 166, 168, 402, 12, 189, 267],
	9: [47, 166, 168, 402, 12, 15, 189, 267, 44, 70],
	10: [69, 70, 69, 70, 43, 44, 187, 188, 189, 45], # of Victreebel
	11: [44, 47, 70, 168, 402, 12, 45, 189, 267, 166],
	12: [47, 168, 402, 12, 15, 45, 71, 189, 267],
	13: [12, 15, 45, 71, 189, 267, 47, 168],
	14: [12, 15, 45, 71, 189, 267],
	15: [43, 44, 45, 69, 70, 71, 187, 188, 189, 47], # of Venusaur
}
const MIX := 10 # kinds in one wave of the others


static func find(key: String) -> Dictionary:
	for cave: Dictionary in ALL:
		if cave.key == key:
			return cave
	return {}


## Which ones you can go into: the first, and each after one that you beat.
static func is_open(key: String, cleared: Array) -> bool:
	var i := ALL.find(find(key))
	return i == 0 or i > 0 and ALL[i - 1].key in cleared


static func keys() -> Array:
	return ALL.map(func(cave: Dictionary) -> String: return cave.key)


## Everyone who can be there.
static func everyone(cave: Dictionary) -> Array:
	return cave.first + cave.second + cave.third + cave.get("legends", [])


static func name_of(dex: int) -> String:
	return FACTS.POKEMON[dex].name


static func stage_of(dex: int) -> int:
	for cave: Dictionary in ALL:
		if dex in cave.get("legends", []):
			return 4
		if dex in cave.third:
			return 3
		if dex in cave.second:
			return 2
	return 1


static func to_beat(cave: Dictionary, wave: int) -> int:
	return TO_BEAT + cave.more * (wave - 1)


## Who comes in a wave: the young ones first, the grown ones more and more, and each wave others than the last.
static func kinds(cave: Dictionary, wave: int) -> Array:
	if cave.key == "mossy":
		return MOSSY[wave]
	var far := (wave - 1) / float(cave.waves - 1)
	var third := roundi(clampf((far - 0.35) / 0.65, 0, 1) * 5)
	var second := roundi(clampf(far * 2, 0, 1) * 5)
	var out := []
	for part: Array in [[cave.first, MIX - second - third], [cave.second, second], [cave.third, third]]:
		for i: int in mini(part[1], part[0].size()):
			out.append(part[0][(wave * 3 + i) % part[0].size()])
	return out


## The lowest and the highest level in a wave: the highest from about a third of the way on.
static func levels(cave: Dictionary, wave: int) -> Array:
	var from: int = cave.levels[0]
	var to: int = cave.levels[1]
	if cave.key == "mossy":
		return {1: [8, 8], 2: [8, 9], 3: [8, 10], 4: [9, 10]}.get(wave, [10, 10])
	var high := from + roundi((to - from) * minf((wave - 1) / (cave.waves * 0.35), 1))
	return [maxi(from, high - 1), high]


static func stones(wave: int) -> int:
	return wave / EACH_BOSS
