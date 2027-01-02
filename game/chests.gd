extends RefCounted
## What is in the chests that the bosses leave (owner, 0.23.0: each has a chance of the DNA of its cave, and the one of
## the factory also of vitamins). How often, how much, and the coins that are always in there are ours. No drawing.

const CAMP := preload("res://game/camp.gd")

const COINS := {"mossy": [50, 150], "sandy": [100, 250], "rusty": [150, 400], "crystal": [250, 600], "cinder": [400, 1000]}
const DNA := 0.25
const VITAMINS := 0.6 # in a Rusty Chest: one kind
const MOST_VITAMINS := 3
const KINDS := ["hp_up", "protein", "iron"] # for HP, attack and defense, in the order of growth.gd


static func is_chest(id: String) -> bool:
	return COINS.has(id.trim_suffix("_chest")) and id.ends_with("_chest")


## Opens one: {item: how many}, with "coin" for PokéCoins.
static func open(id: String, dice: RandomNumberGenerator) -> Dictionary:
	var cave := id.trim_suffix("_chest")
	var out := {"coin": dice.randi_range(COINS[cave][0], COINS[cave][1])}
	if cave == "rusty" and dice.randf() < VITAMINS:
		out[KINDS[dice.randi_range(0, KINDS.size() - 1)]] = dice.randi_range(1, MOST_VITAMINS)
	if dice.randf() < DNA:
		out[cave + "_dna"] = 1
	return out


static func words(got: Dictionary) -> String:
	return "In the chest: %s." % ", ".join(got.keys().map(func(id: String) -> String: return "%d %s" % [got[id], "PokéCoins" if id == "coin" else CAMP.ITEMS[id].name]))
