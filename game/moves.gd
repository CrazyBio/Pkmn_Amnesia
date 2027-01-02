extends RefCounted
## The attacks of your Pokémon, and Spinda's shop, where one remembers an attack that it could have learned by now. Until
## you have been there, a Pokémon knows the last four it learned. After that it knows what you chose. No drawing.

const FORMS := preload("res://game/forms.gd")
const FACTS := preload("res://game/facts.gd")

const SLOTS := 4 # as many as there are face buttons, which have one each (owner, 0.19.0): KEYS.ATTACKS in keys.gd
const PRICE := 100 # PokéCoins for one it once knew. One it has grown into since your last visit is free


## Everything it has learned up to a level, oldest first.
static func learned(dex: int, level: int) -> Array:
	var out := []
	for one: Array in FACTS.POKEMON[dex].learns:
		if one[0] <= level:
			out.erase(one[1])
			out.append(one[1])
	return out


static func usual(dex: int, level: int) -> Array:
	var all := learned(dex, level)
	return all.slice(-SLOTS) if not all.is_empty() else ["tackle"]


## The same for one of yours, with what it learned before it evolved.
static func has_learned(dex: int, level: int) -> Array:
	var out := []
	for form: int in FORMS.line(dex, FORMS.of(dex)):
		for move: String in learned(form, level):
			out.erase(move)
			out.append(move)
	return out


## What it knows now. `g` is what growth.gd keeps of it.
static func known(dex: int, g: Dictionary) -> Array:
	return g.moves.duplicate() if not g.get("moves", []).is_empty() else usual(FORMS.of(dex), g.level)


## Which attack is on which button, in the order of KEYS.ATTACKS, "" for none. What you never put anywhere takes what is free.
static func keyed(dex: int, g: Dictionary) -> Array:
	var has := known(dex, g)
	var out := ["", "", "", ""]
	var was: Array = g.get("keys", [])
	for i in mini(was.size(), SLOTS):
		if was[i] in has and was[i] not in out:
			out[i] = was[i]
	for move: String in has:
		if move not in out:
			out[out.find("")] = move
	return out


## What is on two buttons changes places.
static func swap(dex: int, g: Dictionary, a: int, b: int) -> void:
	var now := keyed(dex, g)
	var move: String = now[a]
	now[a] = now[b]
	now[b] = move
	g.keys = now


## What it could know but doesn't, newest first.
static func could(dex: int, g: Dictionary) -> Array:
	var has := known(dex, g)
	var out := has_learned(dex, g.level).filter(func(move: String) -> bool: return move not in has)
	out.reverse()
	return out


static func price(dex: int, g: Dictionary, move: String) -> int:
	if g.get("moves", []).is_empty():
		return PRICE
	return PRICE if move in has_learned(dex, g.get("moves_at", 1)) else 0


## Puts an attack in the place of another one, or in a free place when `forgets` is "".
static func teach(dex: int, g: Dictionary, move: String, forgets := "") -> void:
	var has := known(dex, g)
	if forgets in has:
		has[has.find(forgets)] = move
		if g.has("keys"): # the new one comes on the same button
			g.keys = g.keys.map(func(one: String) -> String: return move if one == forgets else one)
	elif has.size() < SLOTS:
		has.append(move)
	g.moves = has
	g.moves_at = maxi(g.get("moves_at", 0), g.level)


## Reads a choice back from a save: only attacks it can have.
static func sound(dex: int, level: int, saved: Variant) -> Array:
	if saved is not Array or not FACTS.POKEMON.has(dex):
		return []
	var can := has_learned(dex, level) + ["tackle"]
	return saved.filter(func(move: Variant) -> bool: return move in can).slice(0, SLOTS)


static func name_of(move: String) -> String:
	return FACTS.MOVES[move][0]


static func words(move: String) -> String:
	var m: Array = FACTS.MOVES[move]
	return "%s: %s, power %d, hits %d%%." % [m[0], m[1].capitalize(), m[2], m[3]]
