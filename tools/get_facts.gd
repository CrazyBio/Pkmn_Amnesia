extends SceneTree
## Writes game/facts.gd: the real types, stats and attacks of every Pokémon in this game, from https://pokeapi.co.
## Run it after adding Pokémon to lure.gd or caves.gd:  godot --headless --path . -s tools/get_facts.gd
## Answers are kept in user://pokeapi, so nothing is asked twice.

const LURE := preload("res://game/lure.gd")
const CAVES := preload("res://game/caves.gd") # who lives in the dungeons
const INTO := preload("res://game/evolutions.gd") # and what yours can become
const FROM := "https://pokeapi.co/api/v2/"
const KEEP := "user://pokeapi/"
const AT_ONCE := 4
const STATS := ["hp", "attack", "defense", "special-attack", "special-defense", "speed"]
## What a Pokémon learns differs per game. The first of these that it is in counts.
const GAMES := ["scarlet-violet", "sword-shield", "ultra-sun-ultra-moon", "omega-ruby-alpha-sapphire", "black-2-white-2"]
## Attacks that need more rules than a hit: they take you down with them, need a turn more, or only work at certain times.
const NOT := ["self-destruct", "explosion", "misty-explosion", "dream-eater", "snore", "fake-out", "first-impression", "last-resort", "focus-punch", "belch", "future-sight",
	"solar-beam", "solar-blade", "razor-wind", "sky-attack", "skull-bash", "fly", "dig", "dive", "bounce", "hyper-beam", "giga-impact", "rock-wrecker", "hydro-cannon", "blast-burn",
	"frenzy-plant", "meteor-beam", "electro-shot", "steel-roller", "synchronoise", "burn-up", "comeuppance"]

var failed := 0
var _running := 0


func _initialize() -> void:
	_work()


func _work() -> void:
	await process_frame
	DirAccess.make_dir_recursive_absolute(KEEP)
	var all: Array = LURE.NAMES.keys()
	for dex: int in CAVES.ALL.map(CAVES.everyone).reduce(func(a: Array, b: Array) -> Array: return a + b) + INTO.NAMES.keys():
		if dex not in all:
			all.append(dex)
	all.sort()
	var found: Dictionary = await _get_all(all.map(func(dex: int) -> String: return "pokemon/%d" % dex))
	if failed:
		quit(1)
		return
	var learns := {}
	var names := {}
	for dex: int in all:
		learns[dex] = _learns(found["pokemon/%d" % dex].moves)
		for one: Array in learns[dex]:
			names["move/" + one[1]] = true
	var moves: Dictionary = await _get_all(names.keys())
	var types: Dictionary = await _get_all(["normal", "fire", "water", "electric", "grass", "ice", "fighting", "poison", "ground", "flying", "psychic", "bug", "rock", "ghost", "dragon", "dark", "steel", "fairy"].map(func(t: String) -> String: return "type/" + t))
	if failed:
		quit(1)
		return
	var out := "extends RefCounted\n## Made by tools/get_facts.gd from https://pokeapi.co. Don't change it by hand. The licence is in facts_license.txt.\n\n"
	out += "## By number: name, types, the stats hp, attack, defence, special attack, special defence and speed, and [level, attack].\nconst POKEMON := {\n"
	var hits := {}
	for dex: int in all:
		var p: Dictionary = found["pokemon/%d" % dex]
		var kinds: Array = p.types.map(func(t: Dictionary) -> String: return t.type.name)
		var base := STATS.map(func(s: String) -> int: return int(p.stats.filter(func(one: Dictionary) -> bool: return one.stat.name == s)[0].base_stat))
		var can: Array = learns[dex].filter(func(one: Array) -> bool: return moves["move/" + one[1]].power != null and moves["move/" + one[1]].power > 0 and one[1] not in NOT)
		for one: Array in can:
			hits[one[1]] = true
		out += "\t%d: {\"name\": \"%s\", \"types\": %s, \"stats\": %s, \"learns\": %s},\n" % [dex, p.species.name.capitalize(), JSON.stringify(kinds), base, JSON.stringify(can)]
	out += "}\n\n## Attacks: name, type, power, chance to hit in percent, and whether it is special.\nconst MOVES := {\n"
	var ids := hits.keys()
	ids.sort()
	for id: String in ids:
		var m: Dictionary = moves["move/" + id]
		var name: String = m.names.filter(func(n: Dictionary) -> bool: return n.language.name == "en")[0].name
		out += "\t\"%s\": [\"%s\", \"%s\", %d, %d, %s],\n" % [id, name, m.type.name, m.power, 100 if m.accuracy == null else m.accuracy, m.damage_class.name == "special"]
	out += "}\n\n## How well a type does against another, where that isn't 1.\nconst AGAINST := {\n"
	for key: String in types:
		var line := {}
		var r: Dictionary = types[key].damage_relations
		for one: Array in [["double_damage_to", 2.0], ["half_damage_to", 0.5], ["no_damage_to", 0.0]]:
			for t: Dictionary in r[one[0]]:
				line[t.name] = one[1]
		out += "\t\"%s\": %s,\n" % [key.trim_prefix("type/"), JSON.stringify(line)]
	out += "}\n"
	var file := FileAccess.open("res://game/facts.gd", FileAccess.WRITE)
	file.store_string(out)
	file.close()
	print("%d Pokémon, %d attacks" % [all.size(), hits.size()])
	quit()


## [[level, attack], ...] in the newest game it is in, lowest level first.
func _learns(moves: Array) -> Array:
	for game: String in GAMES:
		var out := []
		for m: Dictionary in moves:
			for d: Dictionary in m.version_group_details:
				if d.version_group.name == game and d.move_learn_method.name == "level-up" and d.level_learned_at > 0:
					out.append([int(d.level_learned_at), m.move.name])
		if not out.is_empty():
			out.sort()
			return out
	return []


func _get_all(paths: Array) -> Dictionary:
	var out := {}
	for path: String in paths:
		while _running >= AT_ONCE:
			await process_frame
		_fetch(path, out)
	while _running > 0:
		await process_frame
	return out


func _fetch(path: String, out: Dictionary) -> void:
	var file := KEEP + path.replace("/", "_") + ".json"
	if FileAccess.file_exists(file):
		out[path] = JSON.parse_string(FileAccess.get_file_as_string(file))
		return
	_running += 1
	var ask := HTTPRequest.new()
	ask.timeout = 20
	root.add_child(ask)
	for i in 3:
		if ask.request(FROM + path + "/") != OK:
			break
		var answer: Array = await ask.request_completed
		if answer[1] == 200:
			var text: String = answer[3].get_string_from_utf8()
			out[path] = JSON.parse_string(text)
			FileAccess.open(file, FileAccess.WRITE).store_string(text)
			break
	if not out.has(path):
		failed += 1
		printerr("no answer for " + path)
	ask.queue_free()
	_running -= 1
