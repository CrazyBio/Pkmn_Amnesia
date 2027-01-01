extends "res://tools/get_facts.gd"
## Writes game/evolutions.gd: what every Pokémon that can live with you evolves into, up to generation 5, from
## https://pokeapi.co. Who has no walking sprite in pmd/ is left out, for everyone who walks about has one. Run it after adding Pokémon to lure.gd, and get_facts.gd after it:
## godot --headless --path . -s tools/get_evolutions.gd


const WALKER := preload("res://game/walker.gd")


func _work() -> void:
	await process_frame
	DirAccess.make_dir_recursive_absolute(KEEP)
	var all: Array = LURE.NAMES.keys()
	all.sort()
	var kinds: Dictionary = await _get_all(all.map(func(dex: int) -> String: return "pokemon-species/%d" % dex))
	if failed:
		quit(1)
		return
	var chains := {}
	for key: String in kinds:
		chains[_number(kinds[key].evolution_chain.url)] = true
	var found: Dictionary = await _get_all(chains.keys().map(func(id: int) -> String: return "evolution-chain/%d" % id))
	if failed:
		quit(1)
		return
	var into := {}
	for key: String in found:
		_follow(found[key].chain, into)
	var wanted := []
	for dex: int in all:
		_after(dex, into, wanted)
	wanted.sort()
	var names: Dictionary = await _get_all(wanted.map(func(dex: int) -> String: return "pokemon-species/%d" % dex))
	if failed:
		quit(1)
		return
	var out := "extends RefCounted\n## Made by tools/get_evolutions.gd from https://pokeapi.co. Don't change it by hand. The licence is in facts_license.txt.\n\n"
	out += "## Number: [[what it can become, from which level (0 if the games ask for something else than a level)], ...].\nconst INTO := {\n"
	var from := into.keys().filter(func(dex: int) -> bool: return dex in all or dex in wanted)
	from.sort()
	for dex: int in from:
		out += "\t%d: %s,\n" % [dex, JSON.stringify(into[dex])]
	out += "}\n\n## Only who isn't in lure.gd already.\nconst NAMES := {\n"
	for dex: int in wanted:
		if dex not in all:
			out += "\t%d: \"%s\",\n" % [dex, names["pokemon-species/%d" % dex].names.filter(func(n: Dictionary) -> bool: return n.language.name == "en")[0].name]
	out += "}\n"
	var file := FileAccess.open("res://game/evolutions.gd", FileAccess.WRITE)
	file.store_string(out)
	file.close()
	print("%d evolve, into %d" % [from.size(), wanted.size()])
	quit()


static func _number(url: String) -> int:
	return int(url.trim_suffix("/").get_slice("/", url.trim_suffix("/").get_slice_count("/") - 1))


func _follow(link: Dictionary, into: Dictionary) -> void:
	var dex := _number(link.species.url)
	for next: Dictionary in link.evolves_to:
		var number := _number(next.species.url)
		if number > LURE.LAST or not WALKER.has(number):
			continue
		var level := 0
		for how: Dictionary in next.evolution_details:
			if how.min_level != null and level == 0:
				level = int(how.min_level)
		if not into.has(dex):
			into[dex] = []
		into[dex].append([number, level])
		_follow(next, into)


func _after(dex: int, into: Dictionary, out: Array) -> void:
	for one: Array in into.get(dex, []):
		if one[0] not in out:
			out.append(one[0])
			_after(one[0], into, out)
