extends RefCounted
## Made by tools/get_facts.gd from https://pokeapi.co. Don't change it by hand. The licence is in facts_license.txt.

## By number: types, the stats hp, attack, defence, special attack, special defence and speed, and [level, attack].
const POKEMON := {
	1: {"types": ["grass","poison"], "stats": [45, 49, 49, 65, 65, 45], "learns": [[1,"tackle"],[3,"vine-whip"],[12,"razor-leaf"],[18,"seed-bomb"],[21,"take-down"],[33,"power-whip"]]}, # bulbasaur
	4: {"types": ["fire"], "stats": [39, 52, 43, 60, 50, 65], "learns": [[1,"scratch"],[4,"ember"],[12,"dragon-breath"],[17,"fire-fang"],[20,"slash"],[24,"flamethrower"],[32,"fire-spin"],[36,"inferno"],[40,"flare-blitz"]]}, # charmander
	7: {"types": ["water"], "stats": [44, 48, 65, 50, 64, 43], "learns": [[1,"tackle"],[3,"water-gun"],[9,"rapid-spin"],[12,"bite"],[15,"water-pulse"],[24,"aqua-tail"],[33,"hydro-pump"],[36,"wave-crash"]]}, # squirtle
	10: {"types": ["bug"], "stats": [45, 30, 35, 20, 20, 45], "learns": [[1,"tackle"],[9,"bug-bite"]]}, # caterpie
	11: {"types": ["bug"], "stats": [50, 20, 55, 25, 25, 30], "learns": []}, # metapod
	12: {"types": ["bug","flying"], "stats": [60, 45, 50, 90, 80, 70], "learns": [[1,"bug-bite"],[1,"gust"],[1,"tackle"],[8,"confusion"],[16,"psybeam"],[24,"air-slash"],[32,"bug-buzz"]]}, # butterfree
	13: {"types": ["bug","poison"], "stats": [40, 35, 30, 20, 20, 50], "learns": [[1,"poison-sting"],[9,"bug-bite"]]}, # weedle
	14: {"types": ["bug","poison"], "stats": [45, 25, 50, 25, 25, 35], "learns": []}, # kakuna
	15: {"types": ["bug","poison"], "stats": [65, 90, 40, 45, 80, 75], "learns": [[1,"fury-attack"],[1,"twineedle"],[11,"fury-attack"],[14,"rage"],[17,"pursuit"],[23,"venoshock"],[26,"assurance"],[32,"pin-missile"],[35,"poison-jab"],[44,"fell-stinger"]]}, # beedrill
	16: {"types": ["normal","flying"], "stats": [40, 45, 40, 35, 35, 56], "learns": [[1,"tackle"],[9,"gust"],[13,"quick-attack"],[21,"twister"],[33,"wing-attack"],[49,"air-slash"],[53,"hurricane"]]}, # pidgey
	21: {"types": ["normal","flying"], "stats": [40, 60, 30, 31, 31, 70], "learns": [[1,"peck"],[8,"pursuit"],[11,"fury-attack"],[15,"aerial-ace"],[22,"assurance"],[36,"drill-peck"]]}, # spearow
	37: {"types": ["fire"], "stats": [38, 41, 40, 50, 65, 65], "learns": [[1,"ember"],[8,"quick-attack"],[16,"incinerate"],[28,"extrasensory"],[32,"flamethrower"],[40,"fire-spin"],[48,"inferno"],[52,"fire-blast"]]}, # vulpix
	43: {"types": ["grass","poison"], "stats": [45, 50, 55, 75, 65, 30], "learns": [[1,"absorb"],[4,"acid"],[12,"mega-drain"],[20,"giga-drain"],[28,"moonblast"],[40,"petal-dance"]]}, # oddish
	44: {"types": ["grass","poison"], "stats": [60, 65, 70, 85, 75, 40], "learns": [[1,"absorb"],[1,"acid"],[12,"mega-drain"],[20,"giga-drain"],[32,"moonblast"],[50,"petal-dance"]]}, # gloom
	45: {"types": ["grass","poison"], "stats": [75, 80, 85, 110, 90, 50], "learns": [[1,"absorb"],[1,"acid"],[1,"giga-drain"],[1,"mega-drain"],[1,"moonblast"],[1,"petal-dance"]]}, # vileplume
	46: {"types": ["bug","grass"], "stats": [35, 70, 55, 45, 55, 25], "learns": [[1,"scratch"],[11,"absorb"],[17,"fury-cutter"],[27,"slash"],[38,"giga-drain"],[54,"x-scissor"]]}, # paras
	47: {"types": ["bug","grass"], "stats": [60, 95, 80, 60, 80, 30], "learns": [[1,"absorb"],[1,"cross-poison"],[1,"scratch"],[11,"absorb"],[17,"fury-cutter"],[29,"slash"],[44,"giga-drain"],[66,"x-scissor"]]}, # parasect
	52: {"types": ["normal"], "stats": [40, 45, 35, 40, 40, 90], "learns": [[4,"feint"],[8,"scratch"],[12,"pay-day"],[16,"bite"],[24,"assurance"],[29,"fury-swipes"],[36,"slash"],[44,"play-rough"]]}, # meowth
	54: {"types": ["water"], "stats": [50, 52, 48, 65, 50, 55], "learns": [[1,"scratch"],[3,"water-gun"],[6,"confusion"],[9,"fury-swipes"],[12,"water-pulse"],[18,"zen-headbutt"],[24,"aqua-tail"]]}, # psyduck
	58: {"types": ["fire"], "stats": [55, 70, 45, 70, 50, 60], "learns": [[1,"ember"],[8,"bite"],[12,"flame-wheel"],[24,"fire-fang"],[28,"retaliate"],[32,"crunch"],[36,"take-down"],[40,"flamethrower"],[48,"play-rough"],[56,"flare-blitz"]]}, # growlithe
	60: {"types": ["water"], "stats": [40, 50, 40, 40, 40, 90], "learns": [[1,"water-gun"],[6,"pound"],[12,"mud-shot"],[18,"bubble-beam"],[30,"body-slam"],[36,"earth-power"],[42,"hydro-pump"],[54,"double-edge"]]}, # poliwag
	69: {"types": ["grass","poison"], "stats": [50, 75, 35, 70, 30, 40], "learns": [[1,"vine-whip"],[11,"wrap"],[23,"acid"],[27,"knock-off"],[39,"razor-leaf"],[41,"poison-jab"],[47,"slam"],[52,"power-whip"]]}, # bellsprout
	70: {"types": ["grass","poison"], "stats": [65, 90, 50, 85, 45, 55], "learns": [[1,"vine-whip"],[1,"wrap"],[24,"acid"],[29,"knock-off"],[44,"razor-leaf"],[47,"poison-jab"],[54,"slam"],[58,"power-whip"]]}, # weepinbell
	71: {"types": ["grass","poison"], "stats": [80, 105, 65, 100, 70, 70], "learns": [[1,"razor-leaf"],[1,"vine-whip"],[44,"leaf-blade"]]}, # victreebel
	74: {"types": ["rock","ground"], "stats": [40, 80, 100, 30, 30, 20], "learns": [[1,"tackle"],[10,"rollout"],[12,"bulldoze"],[16,"rock-throw"],[18,"smack-down"],[30,"rock-blast"],[34,"earthquake"],[40,"double-edge"],[42,"stone-edge"]]}, # geodude
	95: {"types": ["rock","ground"], "stats": [35, 45, 160, 30, 45, 70], "learns": [[1,"bind"],[1,"rock-throw"],[1,"tackle"],[4,"smack-down"],[12,"dragon-breath"],[20,"rock-slide"],[28,"sand-tomb"],[36,"slam"],[48,"iron-tail"],[52,"stone-edge"],[56,"double-edge"]]}, # onix
	133: {"types": ["normal"], "stats": [55, 55, 50, 45, 65, 55], "learns": [[1,"covet"],[1,"tackle"],[10,"quick-attack"],[20,"swift"],[25,"bite"],[40,"take-down"],[50,"double-edge"]]}, # eevee
	147: {"types": ["dragon"], "stats": [41, 64, 45, 50, 50, 50], "learns": [[1,"wrap"],[5,"twister"],[15,"dragon-tail"],[25,"slam"],[31,"aqua-tail"],[35,"dragon-rush"],[55,"outrage"]]}, # dratini
	152: {"types": ["grass"], "stats": [45, 49, 65, 49, 65, 45], "learns": [[1,"tackle"],[6,"razor-leaf"],[20,"magical-leaf"],[34,"body-slam"],[42,"giga-drain"]]}, # chikorita
	155: {"types": ["fire"], "stats": [39, 52, 43, 60, 50, 65], "learns": [[1,"tackle"],[10,"ember"],[13,"quick-attack"],[19,"flame-wheel"],[28,"flame-charge"],[31,"swift"],[37,"lava-plume"],[40,"flamethrower"],[46,"inferno"],[49,"rollout"],[55,"double-edge"],[58,"overheat"],[64,"eruption"]]}, # cyndaquil
	158: {"types": ["water"], "stats": [50, 65, 64, 44, 48, 43], "learns": [[1,"scratch"],[6,"water-gun"],[9,"bite"],[19,"ice-fang"],[27,"crunch"],[30,"slash"],[37,"thrash"],[41,"aqua-tail"],[45,"superpower"],[50,"hydro-pump"]]}, # totodile
	163: {"types": ["normal","flying"], "stats": [60, 30, 30, 36, 56, 50], "learns": [[1,"peck"],[3,"tackle"],[6,"echoed-voice"],[9,"confusion"],[18,"air-slash"],[21,"extrasensory"],[24,"take-down"],[27,"uproar"],[33,"moonblast"]]}, # hoothoot
	165: {"types": ["bug","flying"], "stats": [40, 20, 30, 40, 80, 55], "learns": [[1,"tackle"],[8,"swift"],[15,"mach-punch"],[19,"silver-wind"],[22,"comet-punch"],[33,"bug-buzz"],[36,"air-slash"],[40,"double-edge"]]}, # ledyba
	166: {"types": ["bug","flying"], "stats": [55, 35, 50, 55, 110, 85], "learns": [[1,"swift"],[1,"tackle"],[8,"swift"],[15,"mach-punch"],[20,"silver-wind"],[24,"comet-punch"],[38,"bug-buzz"],[42,"air-slash"],[47,"double-edge"]]}, # ledian
	167: {"types": ["bug","poison"], "stats": [40, 60, 40, 40, 40, 30], "learns": [[1,"poison-sting"],[5,"absorb"],[8,"infestation"],[19,"shadow-sneak"],[22,"fury-swipes"],[26,"sucker-punch"],[33,"pin-missile"],[36,"psychic"],[40,"poison-jab"],[44,"cross-poison"]]}, # spinarak
	168: {"types": ["bug","poison"], "stats": [70, 90, 70, 60, 70, 40], "learns": [[1,"absorb"],[1,"bug-bite"],[1,"fell-stinger"],[1,"poison-sting"],[8,"infestation"],[19,"shadow-sneak"],[23,"fury-swipes"],[28,"sucker-punch"],[35,"pin-missile"],[41,"psychic"],[46,"poison-jab"],[50,"cross-poison"]]}, # ariados
	172: {"types": ["electric"], "stats": [20, 40, 15, 35, 35, 60], "learns": [[1,"thunder-shock"],[12,"nuzzle"]]}, # pichu
	175: {"types": ["fairy"], "stats": [35, 20, 65, 40, 65, 20], "learns": [[1,"pound"],[16,"ancient-power"],[32,"double-edge"]]}, # togepi
	179: {"types": ["electric"], "stats": [55, 40, 40, 65, 45, 35], "learns": [[1,"tackle"],[8,"thunder-shock"],[18,"take-down"],[29,"power-gem"],[32,"discharge"],[39,"dazzling-gleam"],[46,"thunder"]]}, # mareep
	187: {"types": ["grass","flying"], "stats": [35, 35, 40, 35, 55, 50], "learns": [[1,"tackle"],[6,"absorb"],[8,"fairy-wind"],[12,"bullet-seed"],[22,"mega-drain"],[24,"acrobatics"],[29,"u-turn"],[32,"giga-drain"]]}, # hoppip
	188: {"types": ["grass","flying"], "stats": [55, 45, 50, 45, 65, 80], "learns": [[1,"absorb"],[8,"tackle"],[10,"fairy-wind"],[15,"bullet-seed"],[24,"mega-drain"],[28,"acrobatics"],[34,"u-turn"],[37,"giga-drain"]]}, # skiploom
	189: {"types": ["grass","flying"], "stats": [75, 55, 70, 55, 95, 110], "learns": [[1,"absorb"],[8,"tackle"],[10,"fairy-wind"],[15,"bullet-seed"],[24,"mega-drain"],[30,"acrobatics"],[39,"u-turn"],[43,"giga-drain"]]}, # jumpluff
	190: {"types": ["normal"], "stats": [55, 70, 55, 40, 55, 85], "learns": [[1,"scratch"],[8,"astonish"],[18,"fury-swipes"],[22,"swift"],[32,"double-hit"]]}, # aipom
	194: {"types": ["water","ground"], "stats": [55, 45, 45, 25, 25, 15], "learns": [[1,"water-gun"],[8,"mud-shot"],[16,"slam"],[24,"aqua-tail"],[28,"muddy-water"],[40,"earthquake"]]}, # wooper
	207: {"types": ["ground","flying"], "stats": [65, 75, 105, 35, 65, 85], "learns": [[1,"poison-sting"],[10,"knock-off"],[13,"quick-attack"],[16,"fury-cutter"],[19,"poison-tail"],[22,"acrobatics"],[27,"slash"],[30,"u-turn"],[40,"x-scissor"],[45,"crabhammer"]]}, # gligar
	246: {"types": ["rock","ground"], "stats": [50, 64, 50, 45, 50, 41], "learns": [[1,"tackle"],[3,"rock-throw"],[6,"payback"],[9,"bite"],[15,"rock-slide"],[18,"stomping-tantrum"],[24,"smack-down"],[27,"crunch"],[31,"earthquake"],[33,"stone-edge"],[36,"thrash"]]}, # larvitar
	252: {"types": ["grass"], "stats": [40, 45, 35, 65, 55, 70], "learns": [[1,"pound"],[3,"leafage"],[6,"quick-attack"],[9,"mega-drain"],[18,"assurance"],[21,"giga-drain"],[24,"slam"],[30,"energy-ball"],[39,"leaf-storm"]]}, # treecko
	255: {"types": ["fire"], "stats": [45, 60, 40, 70, 50, 45], "learns": [[1,"scratch"],[3,"ember"],[6,"quick-attack"],[9,"flame-charge"],[18,"aerial-ace"],[21,"slash"],[30,"flamethrower"],[39,"flare-blitz"]]}, # torchic
	258: {"types": ["water"], "stats": [50, 70, 50, 50, 50, 40], "learns": [[1,"tackle"],[3,"water-gun"],[6,"rock-smash"],[9,"rock-throw"],[18,"water-pulse"],[21,"rock-slide"],[24,"take-down"],[30,"surf"],[39,"hydro-pump"]]}, # mudkip
	265: {"types": ["bug"], "stats": [45, 45, 35, 20, 30, 20], "learns": [[1,"tackle"],[5,"poison-sting"],[15,"bug-bite"]]}, # wurmple
	266: {"types": ["bug"], "stats": [50, 35, 55, 25, 25, 15], "learns": []}, # silcoon
	267: {"types": ["bug","flying"], "stats": [60, 70, 50, 100, 50, 65], "learns": [[1,"gust"],[12,"absorb"],[20,"air-cutter"],[22,"mega-drain"],[25,"silver-wind"],[32,"giga-drain"],[35,"bug-buzz"],[37,"rage"]]}, # beautifly
	276: {"types": ["normal","flying"], "stats": [40, 55, 30, 30, 30, 85], "learns": [[1,"peck"],[9,"quick-attack"],[13,"wing-attack"],[21,"aerial-ace"],[33,"air-slash"],[41,"brave-bird"]]}, # taillow
	280: {"types": ["psychic","fairy"], "stats": [28, 25, 25, 45, 35, 40], "learns": [[1,"disarming-voice"],[6,"confusion"],[12,"draining-kiss"],[18,"psybeam"],[30,"psychic"]]}, # ralts
	299: {"types": ["rock"], "stats": [30, 45, 135, 45, 90, 30], "learns": [[1,"tackle"],[10,"rock-throw"],[19,"spark"],[22,"rock-slide"],[25,"power-gem"],[28,"rock-blast"],[31,"discharge"],[37,"earth-power"],[40,"stone-edge"],[43,"zap-cannon"]]}, # nosepass
	327: {"types": ["normal"], "stats": [60, 60, 60, 60, 60, 60], "learns": [[1,"tackle"],[10,"feint-attack"],[14,"psybeam"],[23,"dizzy-punch"],[28,"sucker-punch"],[37,"uproar"],[46,"double-edge"],[55,"thrash"]]}, # spinda
	387: {"types": ["grass"], "stats": [55, 68, 64, 45, 55, 31], "learns": [[1,"tackle"],[9,"absorb"],[13,"razor-leaf"],[21,"bite"],[25,"mega-drain"],[37,"crunch"],[41,"giga-drain"],[45,"leaf-storm"]]}, # turtwig
	390: {"types": ["fire"], "stats": [44, 58, 44, 58, 44, 61], "learns": [[1,"scratch"],[7,"ember"],[15,"fury-swipes"],[17,"flame-wheel"],[31,"facade"],[33,"fire-spin"],[39,"acrobatics"],[47,"flamethrower"]]}, # chimchar
	393: {"types": ["water"], "stats": [53, 51, 53, 61, 56, 40], "learns": [[1,"pound"],[8,"water-gun"],[15,"peck"],[18,"bubble-beam"],[25,"fury-attack"],[29,"brine"],[32,"whirlpool"],[39,"drill-peck"],[43,"hydro-pump"]]}, # piplup
	396: {"types": ["normal","flying"], "stats": [40, 55, 30, 30, 30, 60], "learns": [[1,"tackle"],[5,"quick-attack"],[9,"wing-attack"],[25,"aerial-ace"],[29,"take-down"],[37,"brave-bird"]]}, # starly
	401: {"types": ["bug"], "stats": [37, 25, 41, 25, 41, 25], "learns": [[1,"tackle"],[6,"struggle-bug"],[16,"bug-bite"]]}, # kricketot
	402: {"types": ["bug"], "stats": [77, 85, 51, 55, 51, 65], "learns": [[1,"tackle"],[14,"absorb"],[26,"slash"],[30,"x-scissor"],[36,"fell-stinger"],[42,"night-slash"],[46,"bug-buzz"]]}, # kricketune
	403: {"types": ["electric"], "stats": [45, 65, 34, 40, 34, 45], "learns": [[1,"tackle"],[4,"thunder-shock"],[12,"bite"],[16,"spark"],[24,"volt-switch"],[36,"crunch"],[40,"discharge"],[48,"wild-charge"]]}, # shinx
	415: {"types": ["bug","flying"], "stats": [30, 30, 42, 30, 42, 70], "learns": [[1,"bug-bite"],[1,"gust"],[1,"struggle-bug"]]}, # combee
	422: {"types": ["water"], "stats": [76, 48, 48, 57, 62, 34], "learns": [[1,"mud-slap"],[1,"water-gun"],[15,"water-pulse"],[20,"ancient-power"],[25,"body-slam"],[31,"muddy-water"],[35,"earth-power"]]}, # shellos
	427: {"types": ["normal"], "stats": [55, 66, 44, 44, 56, 85], "learns": [[1,"pound"],[16,"quick-attack"],[20,"double-kick"],[32,"headbutt"]]}, # buneary
	440: {"types": ["normal"], "stats": [100, 5, 5, 15, 65, 30], "learns": [[1,"pound"],[12,"disarming-voice"],[16,"covet"]]}, # happiny
	447: {"types": ["fighting"], "stats": [40, 70, 40, 35, 40, 60], "learns": [[1,"quick-attack"],[4,"feint"],[8,"metal-claw"],[20,"rock-smash"],[24,"vacuum-wave"],[36,"force-palm"]]}, # riolu
	495: {"types": ["grass"], "stats": [45, 45, 55, 45, 55, 63], "learns": [[1,"tackle"],[7,"vine-whip"],[10,"wrap"],[16,"magical-leaf"],[22,"mega-drain"],[25,"slam"],[28,"leaf-blade"],[34,"giga-drain"],[40,"leaf-storm"]]}, # snivy
	498: {"types": ["fire"], "stats": [65, 63, 45, 45, 45, 45], "learns": [[1,"tackle"],[7,"ember"],[15,"flame-charge"],[19,"smog"],[21,"rollout"],[25,"take-down"],[31,"assurance"],[33,"flamethrower"],[37,"head-smash"],[43,"flare-blitz"]]}, # tepig
	501: {"types": ["water"], "stats": [55, 55, 45, 63, 45, 45], "learns": [[1,"tackle"],[7,"water-gun"],[17,"razor-shell"],[19,"fury-cutter"],[23,"water-pulse"],[25,"aerial-ace"],[29,"aqua-jet"],[35,"aqua-tail"],[37,"retaliate"],[43,"hydro-pump"]]}, # oshawott
	511: {"types": ["grass"], "stats": [50, 53, 48, 53, 48, 64], "learns": [[1,"scratch"],[7,"lick"],[10,"vine-whip"],[13,"fury-swipes"],[19,"bite"],[22,"seed-bomb"],[31,"acrobatics"],[43,"crunch"]]}, # pansage
	513: {"types": ["fire"], "stats": [50, 53, 48, 53, 48, 64], "learns": [[1,"scratch"],[7,"lick"],[10,"incinerate"],[13,"fury-swipes"],[19,"bite"],[22,"flame-burst"],[31,"acrobatics"],[34,"fire-blast"],[43,"crunch"]]}, # pansear
	515: {"types": ["water"], "stats": [50, 53, 48, 53, 48, 64], "learns": [[1,"scratch"],[7,"lick"],[10,"water-gun"],[13,"fury-swipes"],[19,"bite"],[22,"scald"],[31,"acrobatics"],[34,"brine"],[43,"crunch"]]}, # panpour
	519: {"types": ["normal","flying"], "stats": [50, 55, 50, 36, 30, 43], "learns": [[1,"gust"],[8,"quick-attack"],[16,"air-cutter"],[32,"air-slash"]]}, # pidove
	524: {"types": ["rock"], "stats": [55, 75, 85, 25, 25, 15], "learns": [[1,"tackle"],[12,"mud-slap"],[16,"smack-down"],[24,"headbutt"],[28,"rock-slide"],[32,"rock-blast"],[40,"stone-edge"]]}, # roggenrola
	531: {"types": ["normal"], "stats": [103, 60, 86, 60, 86, 50], "learns": [[1,"pound"],[4,"disarming-voice"],[20,"zen-headbutt"],[32,"take-down"],[40,"hyper-voice"],[48,"double-edge"]]}, # audino
	543: {"types": ["bug","poison"], "stats": [30, 45, 59, 30, 39, 57], "learns": [[1,"poison-sting"],[4,"rollout"],[12,"poison-tail"],[20,"bug-bite"],[24,"venoshock"],[28,"take-down"],[44,"double-edge"]]}, # venipede
	570: {"types": ["dark"], "stats": [40, 65, 40, 80, 40, 65], "learns": [[1,"scratch"],[12,"fury-swipes"],[24,"knock-off"],[40,"night-daze"],[48,"foul-play"]]}, # zorua
}

## Attacks: name, type, power, chance to hit in percent, and whether it is special.
const MOVES := {
	"absorb": ["Absorb", "grass", 20, 100, true],
	"acid": ["Acid", "poison", 40, 100, true],
	"acrobatics": ["Acrobatics", "flying", 55, 100, false],
	"aerial-ace": ["Aerial Ace", "flying", 60, 100, false],
	"air-cutter": ["Air Cutter", "flying", 60, 95, true],
	"air-slash": ["Air Slash", "flying", 75, 95, true],
	"ancient-power": ["Ancient Power", "rock", 60, 100, true],
	"aqua-jet": ["Aqua Jet", "water", 40, 100, false],
	"aqua-tail": ["Aqua Tail", "water", 90, 90, false],
	"assurance": ["Assurance", "dark", 60, 100, false],
	"astonish": ["Astonish", "ghost", 30, 100, false],
	"bind": ["Bind", "normal", 15, 85, false],
	"bite": ["Bite", "dark", 60, 100, false],
	"body-slam": ["Body Slam", "normal", 85, 100, false],
	"brave-bird": ["Brave Bird", "flying", 120, 100, false],
	"brine": ["Brine", "water", 65, 100, true],
	"bubble-beam": ["Bubble Beam", "water", 65, 100, true],
	"bug-bite": ["Bug Bite", "bug", 60, 100, false],
	"bug-buzz": ["Bug Buzz", "bug", 90, 100, true],
	"bulldoze": ["Bulldoze", "ground", 60, 100, false],
	"bullet-seed": ["Bullet Seed", "grass", 25, 100, false],
	"comet-punch": ["Comet Punch", "normal", 18, 85, false],
	"confusion": ["Confusion", "psychic", 50, 100, true],
	"covet": ["Covet", "normal", 60, 100, false],
	"crabhammer": ["Crabhammer", "water", 100, 90, false],
	"cross-poison": ["Cross Poison", "poison", 70, 100, false],
	"crunch": ["Crunch", "dark", 80, 100, false],
	"dazzling-gleam": ["Dazzling Gleam", "fairy", 80, 100, true],
	"disarming-voice": ["Disarming Voice", "fairy", 40, 100, true],
	"discharge": ["Discharge", "electric", 80, 100, true],
	"dizzy-punch": ["Dizzy Punch", "normal", 70, 100, false],
	"double-edge": ["Double-Edge", "normal", 120, 100, false],
	"double-hit": ["Double Hit", "normal", 35, 90, false],
	"double-kick": ["Double Kick", "fighting", 30, 100, false],
	"dragon-breath": ["Dragon Breath", "dragon", 60, 100, true],
	"dragon-rush": ["Dragon Rush", "dragon", 100, 75, false],
	"dragon-tail": ["Dragon Tail", "dragon", 60, 90, false],
	"draining-kiss": ["Draining Kiss", "fairy", 50, 100, true],
	"drill-peck": ["Drill Peck", "flying", 80, 100, false],
	"earth-power": ["Earth Power", "ground", 90, 100, true],
	"earthquake": ["Earthquake", "ground", 100, 100, false],
	"echoed-voice": ["Echoed Voice", "normal", 40, 100, true],
	"ember": ["Ember", "fire", 40, 100, true],
	"energy-ball": ["Energy Ball", "grass", 90, 100, true],
	"eruption": ["Eruption", "fire", 150, 100, true],
	"extrasensory": ["Extrasensory", "psychic", 80, 100, true],
	"facade": ["Facade", "normal", 70, 100, false],
	"fairy-wind": ["Fairy Wind", "fairy", 40, 100, true],
	"feint": ["Feint", "normal", 30, 100, false],
	"feint-attack": ["Feint Attack", "dark", 60, 100, false],
	"fell-stinger": ["Fell Stinger", "bug", 50, 100, false],
	"fire-blast": ["Fire Blast", "fire", 110, 85, true],
	"fire-fang": ["Fire Fang", "fire", 65, 95, false],
	"fire-spin": ["Fire Spin", "fire", 35, 85, true],
	"flame-burst": ["Flame Burst", "fire", 70, 100, true],
	"flame-charge": ["Flame Charge", "fire", 50, 100, false],
	"flame-wheel": ["Flame Wheel", "fire", 60, 100, false],
	"flamethrower": ["Flamethrower", "fire", 90, 100, true],
	"flare-blitz": ["Flare Blitz", "fire", 120, 100, false],
	"force-palm": ["Force Palm", "fighting", 60, 100, false],
	"foul-play": ["Foul Play", "dark", 95, 100, false],
	"fury-attack": ["Fury Attack", "normal", 15, 85, false],
	"fury-cutter": ["Fury Cutter", "bug", 40, 95, false],
	"fury-swipes": ["Fury Swipes", "normal", 18, 80, false],
	"giga-drain": ["Giga Drain", "grass", 75, 100, true],
	"gust": ["Gust", "flying", 40, 100, true],
	"head-smash": ["Head Smash", "rock", 150, 80, false],
	"headbutt": ["Headbutt", "normal", 70, 100, false],
	"hurricane": ["Hurricane", "flying", 110, 70, true],
	"hydro-pump": ["Hydro Pump", "water", 110, 80, true],
	"hyper-voice": ["Hyper Voice", "normal", 90, 100, true],
	"ice-fang": ["Ice Fang", "ice", 65, 95, false],
	"incinerate": ["Incinerate", "fire", 60, 100, true],
	"inferno": ["Inferno", "fire", 100, 50, true],
	"infestation": ["Infestation", "bug", 20, 100, true],
	"iron-tail": ["Iron Tail", "steel", 100, 75, false],
	"knock-off": ["Knock Off", "dark", 65, 100, false],
	"lava-plume": ["Lava Plume", "fire", 80, 100, true],
	"leaf-blade": ["Leaf Blade", "grass", 90, 100, false],
	"leaf-storm": ["Leaf Storm", "grass", 130, 90, true],
	"leafage": ["Leafage", "grass", 40, 100, false],
	"lick": ["Lick", "ghost", 30, 100, false],
	"mach-punch": ["Mach Punch", "fighting", 40, 100, false],
	"magical-leaf": ["Magical Leaf", "grass", 60, 100, true],
	"mega-drain": ["Mega Drain", "grass", 40, 100, true],
	"metal-claw": ["Metal Claw", "steel", 50, 95, false],
	"moonblast": ["Moonblast", "fairy", 95, 100, true],
	"mud-shot": ["Mud Shot", "ground", 55, 95, true],
	"mud-slap": ["Mud-Slap", "ground", 20, 100, true],
	"muddy-water": ["Muddy Water", "water", 90, 85, true],
	"night-daze": ["Night Daze", "dark", 85, 95, true],
	"night-slash": ["Night Slash", "dark", 70, 100, false],
	"nuzzle": ["Nuzzle", "electric", 20, 100, false],
	"outrage": ["Outrage", "dragon", 120, 100, false],
	"overheat": ["Overheat", "fire", 130, 90, true],
	"pay-day": ["Pay Day", "normal", 40, 100, false],
	"payback": ["Payback", "dark", 50, 100, false],
	"peck": ["Peck", "flying", 35, 100, false],
	"petal-dance": ["Petal Dance", "grass", 120, 100, true],
	"pin-missile": ["Pin Missile", "bug", 25, 95, false],
	"play-rough": ["Play Rough", "fairy", 90, 90, false],
	"poison-jab": ["Poison Jab", "poison", 80, 100, false],
	"poison-sting": ["Poison Sting", "poison", 15, 100, false],
	"poison-tail": ["Poison Tail", "poison", 50, 100, false],
	"pound": ["Pound", "normal", 40, 100, false],
	"power-gem": ["Power Gem", "rock", 80, 100, true],
	"power-whip": ["Power Whip", "grass", 120, 85, false],
	"psybeam": ["Psybeam", "psychic", 65, 100, true],
	"psychic": ["Psychic", "psychic", 90, 100, true],
	"pursuit": ["Pursuit", "dark", 40, 100, false],
	"quick-attack": ["Quick Attack", "normal", 40, 100, false],
	"rage": ["Rage", "normal", 20, 100, false],
	"rapid-spin": ["Rapid Spin", "normal", 50, 100, false],
	"razor-leaf": ["Razor Leaf", "grass", 55, 95, false],
	"razor-shell": ["Razor Shell", "water", 75, 95, false],
	"retaliate": ["Retaliate", "normal", 70, 100, false],
	"rock-blast": ["Rock Blast", "rock", 25, 90, false],
	"rock-slide": ["Rock Slide", "rock", 75, 90, false],
	"rock-smash": ["Rock Smash", "fighting", 40, 100, false],
	"rock-throw": ["Rock Throw", "rock", 50, 90, false],
	"rollout": ["Rollout", "rock", 30, 90, false],
	"sand-tomb": ["Sand Tomb", "ground", 35, 85, false],
	"scald": ["Scald", "water", 80, 100, true],
	"scratch": ["Scratch", "normal", 40, 100, false],
	"seed-bomb": ["Seed Bomb", "grass", 80, 100, false],
	"shadow-sneak": ["Shadow Sneak", "ghost", 40, 100, false],
	"silver-wind": ["Silver Wind", "bug", 60, 100, true],
	"slam": ["Slam", "normal", 80, 75, false],
	"slash": ["Slash", "normal", 70, 100, false],
	"smack-down": ["Smack Down", "rock", 50, 100, false],
	"smog": ["Smog", "poison", 30, 70, true],
	"spark": ["Spark", "electric", 65, 100, false],
	"stomping-tantrum": ["Stomping Tantrum", "ground", 75, 100, false],
	"stone-edge": ["Stone Edge", "rock", 100, 80, false],
	"struggle-bug": ["Struggle Bug", "bug", 50, 100, true],
	"sucker-punch": ["Sucker Punch", "dark", 70, 100, false],
	"superpower": ["Superpower", "fighting", 120, 100, false],
	"surf": ["Surf", "water", 90, 100, true],
	"swift": ["Swift", "normal", 60, 100, true],
	"tackle": ["Tackle", "normal", 40, 100, false],
	"take-down": ["Take Down", "normal", 90, 85, false],
	"thrash": ["Thrash", "normal", 120, 100, false],
	"thunder": ["Thunder", "electric", 110, 70, true],
	"thunder-shock": ["Thunder Shock", "electric", 40, 100, true],
	"twineedle": ["Twineedle", "bug", 25, 100, false],
	"twister": ["Twister", "dragon", 40, 100, true],
	"u-turn": ["U-turn", "bug", 70, 100, false],
	"uproar": ["Uproar", "normal", 90, 100, true],
	"vacuum-wave": ["Vacuum Wave", "fighting", 40, 100, true],
	"venoshock": ["Venoshock", "poison", 65, 100, true],
	"vine-whip": ["Vine Whip", "grass", 45, 100, false],
	"volt-switch": ["Volt Switch", "electric", 70, 100, true],
	"water-gun": ["Water Gun", "water", 40, 100, true],
	"water-pulse": ["Water Pulse", "water", 60, 100, true],
	"wave-crash": ["Wave Crash", "water", 120, 100, false],
	"whirlpool": ["Whirlpool", "water", 35, 85, true],
	"wild-charge": ["Wild Charge", "electric", 90, 100, false],
	"wing-attack": ["Wing Attack", "flying", 60, 100, false],
	"wrap": ["Wrap", "normal", 15, 90, false],
	"x-scissor": ["X-Scissor", "bug", 80, 100, false],
	"zap-cannon": ["Zap Cannon", "electric", 120, 50, true],
	"zen-headbutt": ["Zen Headbutt", "psychic", 80, 90, false],
}

## How well a type does against another, where that isn't 1.
const AGAINST := {
	"normal": {"ghost":0.0,"rock":0.5,"steel":0.5},
	"fire": {"bug":2.0,"dragon":0.5,"fire":0.5,"grass":2.0,"ice":2.0,"rock":0.5,"steel":2.0,"water":0.5},
	"water": {"dragon":0.5,"fire":2.0,"grass":0.5,"ground":2.0,"rock":2.0,"water":0.5},
	"electric": {"dragon":0.5,"electric":0.5,"flying":2.0,"grass":0.5,"ground":0.0,"water":2.0},
	"grass": {"bug":0.5,"dragon":0.5,"fire":0.5,"flying":0.5,"grass":0.5,"ground":2.0,"poison":0.5,"rock":2.0,"steel":0.5,"water":2.0},
	"ice": {"dragon":2.0,"fire":0.5,"flying":2.0,"grass":2.0,"ground":2.0,"ice":0.5,"steel":0.5,"water":0.5},
	"fighting": {"bug":0.5,"dark":2.0,"fairy":0.5,"flying":0.5,"ghost":0.0,"ice":2.0,"normal":2.0,"poison":0.5,"psychic":0.5,"rock":2.0,"steel":2.0},
	"poison": {"fairy":2.0,"ghost":0.5,"grass":2.0,"ground":0.5,"poison":0.5,"rock":0.5,"steel":0.0},
	"ground": {"bug":0.5,"electric":2.0,"fire":2.0,"flying":0.0,"grass":0.5,"poison":2.0,"rock":2.0,"steel":2.0},
	"flying": {"bug":2.0,"electric":0.5,"fighting":2.0,"grass":2.0,"rock":0.5,"steel":0.5},
	"psychic": {"dark":0.0,"fighting":2.0,"poison":2.0,"psychic":0.5,"steel":0.5},
	"bug": {"dark":2.0,"fairy":0.5,"fighting":0.5,"fire":0.5,"flying":0.5,"ghost":0.5,"grass":2.0,"poison":0.5,"psychic":2.0,"steel":0.5},
	"rock": {"bug":2.0,"fighting":0.5,"fire":2.0,"flying":2.0,"ground":0.5,"ice":2.0,"steel":0.5},
	"ghost": {"dark":0.5,"ghost":2.0,"normal":0.0,"psychic":2.0},
	"dragon": {"dragon":2.0,"fairy":0.0,"steel":0.5},
	"dark": {"dark":0.5,"fairy":0.5,"fighting":0.5,"ghost":2.0,"psychic":2.0},
	"steel": {"electric":0.5,"fairy":2.0,"fire":0.5,"ice":2.0,"rock":2.0,"steel":0.5,"water":0.5},
	"fairy": {"dark":2.0,"dragon":2.0,"fighting":2.0,"fire":0.5,"poison":0.5,"steel":0.5},
}
