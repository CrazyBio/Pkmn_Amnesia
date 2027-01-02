extends RefCounted
## Your PokéCoins, and what Meowth sells for them: upgrades for one Pokémon at a time, that help it in a dungeon. No
## drawing.

const FORMS := preload("res://game/forms.gd")

const MEOWTH := 52
const MOST := 10 # of each upgrade, for each Pokémon, except where it says `most`
const PRICE := 50 # for the first, twice that for the second and so on
## `per` is what one of them adds: a part, or for the ones with `flat` a number of HP (owner, 0.19.0). `from` is what
## there is without any, where the text says how much it is in all.
const UPGRADES := {
	"up_hp": {"name": "HP", "per": 1.0, "flat": true, "text": "+%d HP."},
	"up_damage": {"name": "Damage", "per": 0.01, "text": "+%d%% damage."},
	"up_defense": {"name": "Defense", "per": 0.01, "text": "+%d%% defense."},
	"up_speed": {"name": "Speed", "per": 0.01, "text": "+%d%% speed, to walk and for your attacks."},
	"up_rest": {"name": "Countdown", "per": 0.05, "most": 5, "text": "Your attacks are ready %d%% sooner."}, # owner, 0.21.0
	"up_regen": {"name": "HP regen", "per": 1.0, "flat": true, "text": "+%d HP every 10 seconds."},
	"up_exp": {"name": "Experience", "per": 0.01, "text": "+%d%% experience earned."},
	"up_coins": {"name": "Coins", "per": 0.01, "text": "+%d%% PokéCoins earned."},
	"up_rare": {"name": "Rare items", "per": 0.0009, "from": 0.001, "text": "%.2f%% chance of an egg from each Pokémon."}, # from 0.1% to 1% (owner, 0.21.0)
}

var coins := 0
var bought := {} # Pokémon -> {upgrade: how many}


func load_from(save: Dictionary) -> void:
	coins = maxi(int(save.market.get("coins", 0)), 0)
	bought = {}
	var all: Dictionary = save.market.get("bought", {})
	for dex: String in all:
		for id: String in UPGRADES:
			var many := clampi(int(all[dex].get(id, 0)), 0, most(id))
			if many > 0:
				_put(int(dex), id, many)


func store_in(save: Dictionary) -> void:
	var all := {}
	for dex: int in bought:
		all[str(dex)] = bought[dex].duplicate()
	save.market = {"coins": coins, "bought": all}


func _put(dex: int, id: String, many: int) -> void:
	if not bought.has(dex):
		bought[dex] = {}
	bought[dex][id] = many


static func most(id: String) -> int:
	return UPGRADES[id].get("most", MOST)


func has(dex: int, id: String) -> int:
	return bought.get(dex, {}).get(id, 0)


## How many upgrades one Pokémon has in all.
func total(dex: int) -> int:
	return bought.get(dex, {}).values().reduce(func(sum: int, n: int) -> int: return sum + n, 0)


## What an upgrade adds now, such as 0.03, or 3 HP.
func adds(dex: int, id: String) -> float:
	return has(dex, id) * UPGRADES[id].per


func price(dex: int, id: String) -> int:
	return PRICE * (has(dex, id) + 1)


## What a number of steps of one upgrade cost together.
static func worth(many: int) -> int:
	return PRICE * many * (many + 1) / 2


static func words(id: String, many: int) -> String:
	if UPGRADES[id].has("from"):
		return UPGRADES[id].text % ((UPGRADES[id].from + many * UPGRADES[id].per) * 100)
	return UPGRADES[id].text % roundi(many * UPGRADES[id].per * (1 if UPGRADES[id].has("flat") else 100))


## Returns [did it work, what to say].
func buy(dex: int, id: String) -> Array:
	if has(dex, id) >= most(id):
		return [false, "That is the most it can have of this."]
	if coins < price(dex, id):
		return [false, "It costs %d PokéCoins. You have %d." % [price(dex, id), coins]]
	coins -= price(dex, id)
	_put(dex, id, has(dex, id) + 1)
	return [true, "%s grins. Now: %s" % [FORMS.name_of(MEOWTH), words(id, has(dex, id))]]
