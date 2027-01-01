extends RefCounted
## The book that lies by the fire: where you can search, what you find there and how often. The numbers come from the
## rules themselves, so the book is never wrong. No drawing.

const CAMP := preload("res://game/camp.gd")
const MINE := preload("res://game/mine.gd")
const NETS := preload("res://game/nets.gd")

const PAGES := [
	{"tab": "River", "title": "Stand by the water and search"},
	{"tab": "Trees", "title": "Stand by a tree at the edge of the forest"},
	{"tab": "Woods", "title": "Stand by a tree deep in the forest"},
	{"tab": "More", "title": "Other ways to find things"},
]


## The lines of a page: [item, what, how often or how many].
static func rows(page: int) -> Array:
	match page:
		0:
			return [["stone", _some("stones"), _percent(CAMP.SEARCH_CHANCE)], ["", "Nothing", _percent(1 - CAMP.SEARCH_CHANCE)],
				["net", "In a fishing net: " + _some("stones"), _percent(NETS.FINDS[0][1])], ["stick", "In a net: 1 to %d sticks" % NETS.FINDS[1][2], _percent(NETS.FINDS[1][1])],
				["log", "In a net: 1 log, or a seed (%s)" % _percent(NETS.FINDS[3][1]), _percent(NETS.FINDS[2][1])]]
		1:
			return [["stick", _some("sticks"), _percent(CAMP.SEARCH_CHANCE * (1 - CAMP.LOG_CHANCE))], ["log", "1 log", _percent(CAMP.SEARCH_CHANCE * CAMP.LOG_CHANCE)],
				["", "Nothing", _percent(1 - CAMP.SEARCH_CHANCE)]]
		2:
			var out := []
			var left := 1.0
			for find: Array in CAMP.DEEP_FINDS:
				left -= find[1]
				out.append([find[0], {"stick": _some("sticks"), "log": "1 log", "flower": "1 flower seed", "wheat_seed": "1 wheat seed"}[find[0]], _percent(find[1])])
			out.sort_custom(func(a: Array, b: Array) -> bool: return float(a[2]) > float(b[2]))
			return out + [["", "Nothing", _percent(left)]]
	return [["oran", "A berry bush: %d berries" % CAMP.PICKED, "every %d s" % CAMP.REGROW], ["cheri", "A bush grows back, then it's gone", "%d times" % CAMP.BUSH_REGROWS], ["oran_seed", "A seed with the berries", _percent(CAMP.SEED_CHANCE)],
		["log", "Cut a tree: %d to %d logs, and sticks" % [CAMP.LOGS_FROM, CAMP.LOGS_TO], "with grass"], ["stone", "The mountain: " + _some("stones"), _percent(CAMP.SEARCH_CHANCE)]]


static func words(page: int) -> String:
	match page:
		0:
			return "%d seconds a search, one less for each water Pokémon. %s is an egg. A net gathers something every minute, %d times." % [CAMP.TIMES.river, _percent(CAMP.EGG_CHANCE), NETS.LASTS]
		1:
			return "A search takes %d seconds and starts again by itself until you walk away." % CAMP.TIMES.tree
		2:
			return "%d seconds a search. Each grass Pokémon in your party saves a second. Now and then (%s) there is an egg in the leaves." % [CAMP.TIMES.woods, _percent(CAMP.EGG_CHANCE)]
	return "A grass Pokémon cuts trees. Pansage, Pansear and Panpour mine, a try every %d seconds." % MINE.TIME


static func _some(what: String) -> String:
	return "1 to %d %s" % [CAMP.MOST, what]


static func _percent(k: float) -> String:
	return "%d%%" % roundi(k * 100)
