extends RefCounted
## Your PokéCoins, and what Meowth sells for them: upgrades that help every Pokémon you take into a dungeon. No drawing.

const MOST := 10 # of each upgrade
const PRICE := 50 # for the first, twice that for the second and so on
## `per` is what one of them adds.
const UPGRADES := {
	"up_hp": {"name": "HP", "per": 0.1, "text": "+%d%% health."},
	"up_damage": {"name": "Damage", "per": 0.1, "text": "+%d%% damage."},
	"up_defense": {"name": "Defense", "per": 0.1, "text": "+%d%% defense."},
	"up_regen": {"name": "HP regen", "per": 0.002, "text": "%.1f%% of its health back each second."},
	"up_exp": {"name": "Experience", "per": 0.1, "text": "+%d%% experience earned."},
	"up_coins": {"name": "Coins", "per": 0.1, "text": "+%d%% PokéCoins earned."},
	"up_rare": {"name": "Rare items", "per": 0.2, "text": "+%d%% chance of rare items and eggs."},
}

var coins := 0
var bought := {} # upgrade -> how many


func load_from(save: Dictionary) -> void:
	coins = maxi(int(save.market.get("coins", 0)), 0)
	bought = {}
	for id: String in UPGRADES:
		bought[id] = clampi(int(save.market.get(id, 0)), 0, MOST)


func store_in(save: Dictionary) -> void:
	save.market = {"coins": coins}
	save.market.merge(bought)


func has(id: String) -> int:
	return bought.get(id, 0)


## What an upgrade adds now, such as 0.3.
func adds(id: String) -> float:
	return has(id) * UPGRADES[id].per


func price(id: String) -> int:
	return PRICE * (has(id) + 1)


static func words(id: String, many: int) -> String:
	return UPGRADES[id].text % (many * UPGRADES[id].per * 100)


## Returns [did it work, what to say].
func buy(id: String) -> Array:
	if has(id) >= MOST:
		return [false, "That is the most you can have of this."]
	if coins < price(id):
		return [false, "It costs %d PokéCoins. You have %d." % [price(id), coins]]
	coins -= price(id)
	bought[id] = has(id) + 1
	return [true, "Meowth grins. Now: " + words(id, has(id))]
