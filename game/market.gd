extends RefCounted
## Your PokéCoins, and what Meowth sells for them: upgrades for one Pokémon at a time, that help it in a dungeon. No
## drawing.

const FORMS := preload("res://game/forms.gd")
const DUNGEON := preload("res://game/dungeon.gd")

const MEOWTH := 52
const MOST := 10 # of each upgrade, for each Pokémon, except where it says `most`
## Owner, 0.23.0: 100 for each step, or 250 where there are only five, times "2,step": 2.5 for the fifth. The tenth is
## times 3. So step 5 of 10 costs 1,250.
const PRICE := 100
const PRICE_FEW := 250
const OLD_PRICE := 50 # until 0.17.0, when they were for everyone together
## `per` is what one of them adds: a part, or for the ones with `flat` a number of HP (owner, 0.19.0).
const UPGRADES := {
	"up_hp": {"name": "HP", "per": 1.0, "flat": true, "text": "+%d HP."},
	"up_damage": {"name": "Damage", "per": 0.01, "text": "+%d%% damage."},
	"up_defense": {"name": "Defense", "per": 0.01, "text": "+%d%% defense."},
	"up_speed": {"name": "Speed", "per": 0.01, "text": "+%d%% speed, to walk."}, # attacks go by their power alone since 0.23.0
	"up_rest": {"name": "Countdown", "per": 0.05, "most": 5, "text": "Your attacks are ready %d%% sooner."}, # owner, 0.21.0
	"up_regen": {"name": "HP regen", "per": 0.5, "flat": true, "text": "+%s HP every minute."}, # at most 5 (owner, 0.23.0)
	"up_exp": {"name": "Experience", "per": 0.01, "text": "+%d%% experience earned."},
	"up_coins": {"name": "Coins", "per": 0.01, "text": "+%d%% PokéCoins earned."},
	"up_rare": {"name": "Rare items", "per": 1.0, "text": "%.2f%% for an egg each, Rare Candy +%d%%."}, # the numbers are in dungeon.gd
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


## What the next step costs.
func price(dex: int, id: String) -> int:
	return price_of(id, has(dex, id) + 1)


static func price_of(id: String, step: int) -> int:
	return step * (PRICE if most(id) == MOST else PRICE_FEW) * (20 + step) / 10


## What a number of steps of one upgrade cost together before version 6 of the save.
static func worth(many: int) -> int:
	return OLD_PRICE * many * (many + 1) / 2


static func words(id: String, many: int) -> String:
	if id == "up_rare":
		return UPGRADES[id].text % [(DUNGEON.EGG + many * DUNGEON.EGG_MORE) * 100, roundi(many * DUNGEON.CANDY_MORE * 100)]
	if id == "up_regen":
		return UPGRADES[id].text % str(many * UPGRADES[id].per).trim_suffix(".0")
	return UPGRADES[id].text % roundi(many * UPGRADES[id].per * (1 if UPGRADES[id].has("flat") else 100))


## Coins for something else than Meowth's upgrades. False when you don't have that many.
func pay(much: int) -> bool:
	if coins < much:
		return false
	coins -= much
	return true


func short(much: int) -> String:
	return "It costs %d PokéCoins. You have %d." % [much, coins]


## Returns [did it work, what to say].
func buy(dex: int, id: String) -> Array:
	if has(dex, id) >= most(id):
		return [false, "That is the most it can have of this."]
	if not pay(price(dex, id)):
		return [false, short(price(dex, id))]
	_put(dex, id, has(dex, id) + 1)
	return [true, "%s grins. Now: %s" % [FORMS.name_of(MEOWTH), words(id, has(dex, id))]]
