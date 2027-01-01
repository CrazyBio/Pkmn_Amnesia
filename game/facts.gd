extends RefCounted
## Made by tools/get_facts.gd from https://pokeapi.co. Don't change it by hand. The licence is in facts_license.txt.

## By number: types, the stats hp, attack, defence, special attack, special defence and speed, and [level, attack].
const POKEMON := {
	1: {"types": ["grass","poison"], "stats": [45, 49, 49, 65, 65, 45], "learns": [[1,"tackle"],[3,"vine-whip"],[12,"razor-leaf"],[18,"seed-bomb"],[21,"take-down"],[33,"power-whip"]]}, # bulbasaur
	2: {"types": ["grass","poison"], "stats": [60, 62, 63, 80, 80, 60], "learns": [[1,"tackle"],[1,"vine-whip"],[12,"razor-leaf"],[20,"seed-bomb"],[25,"take-down"],[45,"power-whip"]]}, # ivysaur
	3: {"types": ["grass","poison"], "stats": [80, 82, 83, 100, 100, 80], "learns": [[1,"petal-dance"],[1,"tackle"],[1,"vine-whip"],[12,"razor-leaf"],[20,"seed-bomb"],[25,"take-down"],[51,"power-whip"]]}, # venusaur
	4: {"types": ["fire"], "stats": [39, 52, 43, 60, 50, 65], "learns": [[1,"scratch"],[4,"ember"],[12,"dragon-breath"],[17,"fire-fang"],[20,"slash"],[24,"flamethrower"],[32,"fire-spin"],[36,"inferno"],[40,"flare-blitz"]]}, # charmander
	5: {"types": ["fire"], "stats": [58, 64, 58, 80, 65, 80], "learns": [[1,"ember"],[1,"scratch"],[12,"dragon-breath"],[19,"fire-fang"],[24,"slash"],[30,"flamethrower"],[48,"inferno"],[54,"flare-blitz"]]}, # charmeleon
	6: {"types": ["fire","flying"], "stats": [78, 84, 78, 109, 85, 100], "learns": [[1,"dragon-claw"],[1,"ember"],[1,"heat-wave"],[1,"scratch"],[12,"dragon-breath"],[19,"fire-fang"],[24,"slash"],[30,"flamethrower"],[46,"fire-spin"],[54,"inferno"],[62,"flare-blitz"]]}, # charizard
	7: {"types": ["water"], "stats": [44, 48, 65, 50, 64, 43], "learns": [[1,"tackle"],[3,"water-gun"],[9,"rapid-spin"],[12,"bite"],[15,"water-pulse"],[24,"aqua-tail"],[33,"hydro-pump"],[36,"wave-crash"]]}, # squirtle
	8: {"types": ["water"], "stats": [59, 63, 80, 65, 80, 58], "learns": [[1,"tackle"],[1,"water-gun"],[9,"rapid-spin"],[12,"bite"],[15,"water-pulse"],[30,"aqua-tail"],[45,"hydro-pump"],[50,"wave-crash"]]}, # wartortle
	9: {"types": ["water"], "stats": [79, 83, 100, 85, 105, 78], "learns": [[1,"tackle"],[1,"water-gun"],[9,"rapid-spin"],[12,"bite"],[15,"water-pulse"],[30,"aqua-tail"],[49,"hydro-pump"],[56,"wave-crash"]]}, # blastoise
	10: {"types": ["bug"], "stats": [45, 30, 35, 20, 20, 45], "learns": [[1,"tackle"],[9,"bug-bite"]]}, # caterpie
	11: {"types": ["bug"], "stats": [50, 20, 55, 25, 25, 30], "learns": []}, # metapod
	12: {"types": ["bug","flying"], "stats": [60, 45, 50, 90, 80, 70], "learns": [[1,"bug-bite"],[1,"gust"],[1,"tackle"],[8,"confusion"],[16,"psybeam"],[24,"air-slash"],[32,"bug-buzz"]]}, # butterfree
	13: {"types": ["bug","poison"], "stats": [40, 35, 30, 20, 20, 50], "learns": [[1,"poison-sting"],[9,"bug-bite"]]}, # weedle
	14: {"types": ["bug","poison"], "stats": [45, 25, 50, 25, 25, 35], "learns": []}, # kakuna
	15: {"types": ["bug","poison"], "stats": [65, 90, 40, 45, 80, 75], "learns": [[1,"fury-attack"],[1,"twineedle"],[11,"fury-attack"],[14,"rage"],[17,"pursuit"],[23,"venoshock"],[26,"assurance"],[32,"pin-missile"],[35,"poison-jab"],[44,"fell-stinger"]]}, # beedrill
	16: {"types": ["normal","flying"], "stats": [40, 45, 40, 35, 35, 56], "learns": [[1,"tackle"],[9,"gust"],[13,"quick-attack"],[21,"twister"],[33,"wing-attack"],[49,"air-slash"],[53,"hurricane"]]}, # pidgey
	17: {"types": ["normal","flying"], "stats": [63, 60, 55, 50, 50, 71], "learns": [[1,"gust"],[1,"tackle"],[9,"gust"],[13,"quick-attack"],[22,"twister"],[37,"wing-attack"],[57,"air-slash"],[62,"hurricane"]]}, # pidgeotto
	18: {"types": ["normal","flying"], "stats": [83, 80, 75, 70, 70, 101], "learns": [[1,"gust"],[1,"hurricane"],[1,"quick-attack"],[1,"tackle"],[9,"gust"],[13,"quick-attack"],[22,"twister"],[38,"wing-attack"],[62,"air-slash"],[68,"hurricane"]]}, # pidgeot
	21: {"types": ["normal","flying"], "stats": [40, 60, 30, 31, 31, 70], "learns": [[1,"peck"],[8,"pursuit"],[11,"fury-attack"],[15,"aerial-ace"],[22,"assurance"],[36,"drill-peck"]]}, # spearow
	22: {"types": ["normal","flying"], "stats": [65, 90, 65, 61, 61, 100], "learns": [[1,"drill-run"],[1,"peck"],[1,"pluck"],[1,"pursuit"],[8,"pursuit"],[11,"fury-attack"],[15,"aerial-ace"],[23,"assurance"],[41,"drill-peck"],[45,"drill-run"]]}, # fearow
	25: {"types": ["electric"], "stats": [35, 55, 40, 50, 50, 90], "learns": [[1,"nuzzle"],[1,"quick-attack"],[1,"thunder-shock"],[16,"feint"],[20,"spark"],[28,"iron-tail"],[32,"discharge"],[36,"thunderbolt"],[44,"thunder"]]}, # pikachu
	26: {"types": ["electric"], "stats": [60, 90, 55, 90, 80, 110], "learns": [[1,"discharge"],[1,"feint"],[1,"iron-tail"],[1,"nuzzle"],[1,"quick-attack"],[1,"spark"],[1,"thunder"],[1,"thunder-shock"],[5,"thunderbolt"]]}, # raichu
	37: {"types": ["fire"], "stats": [38, 41, 40, 50, 65, 65], "learns": [[1,"ember"],[8,"quick-attack"],[16,"incinerate"],[28,"extrasensory"],[32,"flamethrower"],[40,"fire-spin"],[48,"inferno"],[52,"fire-blast"]]}, # vulpix
	38: {"types": ["fire"], "stats": [73, 76, 75, 81, 100, 100], "learns": [[1,"flamethrower"],[1,"quick-attack"]]}, # ninetales
	43: {"types": ["grass","poison"], "stats": [45, 50, 55, 75, 65, 30], "learns": [[1,"absorb"],[4,"acid"],[12,"mega-drain"],[20,"giga-drain"],[28,"moonblast"],[40,"petal-dance"]]}, # oddish
	44: {"types": ["grass","poison"], "stats": [60, 65, 70, 85, 75, 40], "learns": [[1,"absorb"],[1,"acid"],[12,"mega-drain"],[20,"giga-drain"],[32,"moonblast"],[50,"petal-dance"]]}, # gloom
	45: {"types": ["grass","poison"], "stats": [75, 80, 85, 110, 90, 50], "learns": [[1,"absorb"],[1,"acid"],[1,"giga-drain"],[1,"mega-drain"],[1,"moonblast"],[1,"petal-dance"]]}, # vileplume
	46: {"types": ["bug","grass"], "stats": [35, 70, 55, 45, 55, 25], "learns": [[1,"scratch"],[11,"absorb"],[17,"fury-cutter"],[27,"slash"],[38,"giga-drain"],[54,"x-scissor"]]}, # paras
	47: {"types": ["bug","grass"], "stats": [60, 95, 80, 60, 80, 30], "learns": [[1,"absorb"],[1,"cross-poison"],[1,"scratch"],[11,"absorb"],[17,"fury-cutter"],[29,"slash"],[44,"giga-drain"],[66,"x-scissor"]]}, # parasect
	52: {"types": ["normal"], "stats": [40, 45, 35, 40, 40, 90], "learns": [[4,"feint"],[8,"scratch"],[12,"pay-day"],[16,"bite"],[24,"assurance"],[29,"fury-swipes"],[36,"slash"],[44,"play-rough"]]}, # meowth
	53: {"types": ["normal"], "stats": [65, 70, 60, 65, 65, 115], "learns": [[1,"feint"],[1,"scratch"],[12,"pay-day"],[16,"bite"],[24,"assurance"],[31,"fury-swipes"],[42,"slash"],[54,"play-rough"]]}, # persian
	54: {"types": ["water"], "stats": [50, 52, 48, 65, 50, 55], "learns": [[1,"scratch"],[3,"water-gun"],[6,"confusion"],[9,"fury-swipes"],[12,"water-pulse"],[18,"zen-headbutt"],[24,"aqua-tail"]]}, # psyduck
	55: {"types": ["water"], "stats": [80, 82, 78, 95, 80, 85], "learns": [[1,"aqua-jet"],[1,"confusion"],[1,"scratch"],[1,"water-gun"],[9,"fury-swipes"],[12,"water-pulse"],[18,"zen-headbutt"],[24,"aqua-tail"],[40,"hydro-pump"]]}, # golduck
	58: {"types": ["fire"], "stats": [55, 70, 45, 70, 50, 60], "learns": [[1,"ember"],[8,"bite"],[12,"flame-wheel"],[24,"fire-fang"],[28,"retaliate"],[32,"crunch"],[36,"take-down"],[40,"flamethrower"],[48,"play-rough"],[56,"flare-blitz"]]}, # growlithe
	59: {"types": ["fire"], "stats": [90, 110, 80, 100, 80, 95], "learns": [[1,"bite"],[1,"crunch"],[1,"ember"],[1,"fire-fang"],[1,"flame-wheel"],[1,"flare-blitz"],[1,"play-rough"],[1,"retaliate"],[1,"take-down"],[5,"flamethrower"]]}, # arcanine
	60: {"types": ["water"], "stats": [40, 50, 40, 40, 40, 90], "learns": [[1,"water-gun"],[6,"pound"],[12,"mud-shot"],[18,"bubble-beam"],[30,"body-slam"],[36,"earth-power"],[42,"hydro-pump"],[54,"double-edge"]]}, # poliwag
	61: {"types": ["water"], "stats": [65, 65, 65, 50, 50, 90], "learns": [[1,"mud-shot"],[1,"pound"],[1,"water-gun"],[18,"bubble-beam"],[32,"body-slam"],[40,"earth-power"],[48,"hydro-pump"],[66,"double-edge"]]}, # poliwhirl
	62: {"types": ["water","fighting"], "stats": [90, 95, 95, 70, 90, 70], "learns": [[1,"body-slam"],[1,"bubble-beam"]]}, # poliwrath
	69: {"types": ["grass","poison"], "stats": [50, 75, 35, 70, 30, 40], "learns": [[1,"vine-whip"],[11,"wrap"],[23,"acid"],[27,"knock-off"],[39,"razor-leaf"],[41,"poison-jab"],[47,"slam"],[52,"power-whip"]]}, # bellsprout
	70: {"types": ["grass","poison"], "stats": [65, 90, 50, 85, 45, 55], "learns": [[1,"vine-whip"],[1,"wrap"],[24,"acid"],[29,"knock-off"],[44,"razor-leaf"],[47,"poison-jab"],[54,"slam"],[58,"power-whip"]]}, # weepinbell
	71: {"types": ["grass","poison"], "stats": [80, 105, 65, 100, 70, 70], "learns": [[1,"razor-leaf"],[1,"vine-whip"],[44,"leaf-blade"]]}, # victreebel
	74: {"types": ["rock","ground"], "stats": [40, 80, 100, 30, 30, 20], "learns": [[1,"tackle"],[10,"rollout"],[12,"bulldoze"],[16,"rock-throw"],[18,"smack-down"],[30,"rock-blast"],[34,"earthquake"],[40,"double-edge"],[42,"stone-edge"]]}, # geodude
	75: {"types": ["rock","ground"], "stats": [55, 95, 115, 45, 45, 35], "learns": [[1,"tackle"],[10,"rollout"],[12,"bulldoze"],[16,"rock-throw"],[18,"smack-down"],[34,"rock-blast"],[40,"earthquake"],[50,"double-edge"],[54,"stone-edge"]]}, # graveler
	76: {"types": ["rock","ground"], "stats": [80, 120, 130, 55, 65, 45], "learns": [[1,"tackle"],[16,"rock-throw"],[18,"smack-down"],[22,"bulldoze"],[34,"rock-blast"],[40,"earthquake"],[50,"double-edge"],[54,"stone-edge"]]}, # golem
	95: {"types": ["rock","ground"], "stats": [35, 45, 160, 30, 45, 70], "learns": [[1,"bind"],[1,"rock-throw"],[1,"tackle"],[4,"smack-down"],[12,"dragon-breath"],[20,"rock-slide"],[28,"sand-tomb"],[36,"slam"],[48,"iron-tail"],[52,"stone-edge"],[56,"double-edge"]]}, # onix
	113: {"types": ["normal"], "stats": [250, 5, 5, 35, 105, 50], "learns": [[1,"covet"],[1,"disarming-voice"],[1,"pound"],[8,"echoed-voice"],[24,"take-down"],[40,"double-edge"]]}, # chansey
	133: {"types": ["normal"], "stats": [55, 55, 50, 45, 65, 55], "learns": [[1,"covet"],[1,"tackle"],[10,"quick-attack"],[20,"swift"],[25,"bite"],[40,"take-down"],[50,"double-edge"]]}, # eevee
	134: {"types": ["water"], "stats": [130, 65, 60, 110, 95, 65], "learns": [[1,"bite"],[1,"covet"],[1,"double-edge"],[1,"swift"],[1,"tackle"],[1,"take-down"],[10,"quick-attack"],[25,"water-pulse"],[30,"aurora-beam"],[40,"muddy-water"],[50,"hydro-pump"]]}, # vaporeon
	135: {"types": ["electric"], "stats": [65, 65, 60, 110, 95, 130], "learns": [[1,"bite"],[1,"covet"],[1,"double-edge"],[1,"swift"],[1,"tackle"],[1,"take-down"],[10,"quick-attack"],[25,"double-kick"],[30,"thunder-fang"],[35,"pin-missile"],[40,"discharge"],[50,"thunder"]]}, # jolteon
	136: {"types": ["fire"], "stats": [65, 130, 60, 95, 110, 65], "learns": [[1,"covet"],[1,"double-edge"],[1,"swift"],[1,"tackle"],[1,"take-down"],[10,"quick-attack"],[20,"smog"],[25,"bite"],[30,"fire-fang"],[35,"fire-spin"],[40,"lava-plume"],[50,"flare-blitz"]]}, # flareon
	147: {"types": ["dragon"], "stats": [41, 64, 45, 50, 50, 50], "learns": [[1,"wrap"],[5,"twister"],[15,"dragon-tail"],[25,"slam"],[31,"aqua-tail"],[35,"dragon-rush"],[55,"outrage"]]}, # dratini
	148: {"types": ["dragon"], "stats": [61, 84, 65, 70, 70, 70], "learns": [[1,"twister"],[1,"wrap"],[15,"dragon-tail"],[25,"slam"],[33,"aqua-tail"],[39,"dragon-rush"],[67,"outrage"]]}, # dragonair
	149: {"types": ["dragon","flying"], "stats": [91, 134, 95, 100, 100, 80], "learns": [[1,"extreme-speed"],[1,"fire-punch"],[1,"thunder-punch"],[1,"twister"],[1,"wing-attack"],[1,"wrap"],[15,"dragon-tail"],[25,"slam"],[33,"aqua-tail"],[39,"dragon-rush"],[41,"outrage"]]}, # dragonite
	152: {"types": ["grass"], "stats": [45, 49, 65, 49, 65, 45], "learns": [[1,"tackle"],[6,"razor-leaf"],[20,"magical-leaf"],[34,"body-slam"],[42,"giga-drain"]]}, # chikorita
	153: {"types": ["grass"], "stats": [60, 62, 80, 63, 80, 60], "learns": [[1,"razor-leaf"],[1,"tackle"],[22,"magical-leaf"],[40,"body-slam"],[50,"giga-drain"]]}, # bayleef
	154: {"types": ["grass"], "stats": [80, 82, 100, 83, 100, 80], "learns": [[1,"petal-blizzard"],[1,"razor-leaf"],[1,"tackle"],[22,"magical-leaf"],[46,"body-slam"],[60,"giga-drain"]]}, # meganium
	155: {"types": ["fire"], "stats": [39, 52, 43, 60, 50, 65], "learns": [[1,"tackle"],[10,"ember"],[13,"quick-attack"],[19,"flame-wheel"],[28,"flame-charge"],[31,"swift"],[37,"lava-plume"],[40,"flamethrower"],[46,"inferno"],[49,"rollout"],[55,"double-edge"],[58,"overheat"],[64,"eruption"]]}, # cyndaquil
	156: {"types": ["fire"], "stats": [58, 64, 58, 80, 65, 80], "learns": [[1,"tackle"],[10,"ember"],[13,"quick-attack"],[20,"flame-wheel"],[31,"swift"],[35,"flame-charge"],[42,"lava-plume"],[46,"flamethrower"],[53,"inferno"],[57,"rollout"],[64,"double-edge"],[68,"overheat"],[75,"eruption"]]}, # quilava
	157: {"types": ["fire"], "stats": [78, 84, 78, 109, 85, 100], "learns": [[1,"double-edge"],[1,"ember"],[1,"eruption"],[1,"tackle"],[13,"quick-attack"],[20,"flame-wheel"],[31,"swift"],[35,"flame-charge"],[43,"lava-plume"],[48,"flamethrower"],[56,"inferno"],[61,"rollout"],[74,"overheat"]]}, # typhlosion
	158: {"types": ["water"], "stats": [50, 65, 64, 44, 48, 43], "learns": [[1,"scratch"],[6,"water-gun"],[9,"bite"],[19,"ice-fang"],[27,"crunch"],[30,"slash"],[37,"thrash"],[41,"aqua-tail"],[45,"superpower"],[50,"hydro-pump"]]}, # totodile
	159: {"types": ["water"], "stats": [65, 80, 80, 59, 63, 58], "learns": [[1,"scratch"],[1,"water-gun"],[13,"bite"],[21,"ice-fang"],[30,"crunch"],[34,"slash"],[42,"thrash"],[47,"aqua-tail"],[50,"superpower"],[55,"hydro-pump"]]}, # croconaw
	160: {"types": ["water"], "stats": [85, 105, 100, 79, 83, 78], "learns": [[1,"scratch"],[1,"water-gun"],[13,"bite"],[21,"ice-fang"],[32,"crunch"],[37,"slash"],[51,"thrash"],[59,"aqua-tail"],[65,"superpower"],[70,"hydro-pump"]]}, # feraligatr
	163: {"types": ["normal","flying"], "stats": [60, 30, 30, 36, 56, 50], "learns": [[1,"peck"],[3,"tackle"],[6,"echoed-voice"],[9,"confusion"],[18,"air-slash"],[21,"extrasensory"],[24,"take-down"],[27,"uproar"],[33,"moonblast"]]}, # hoothoot
	164: {"types": ["normal","flying"], "stats": [100, 50, 50, 86, 96, 70], "learns": [[1,"echoed-voice"],[1,"peck"],[1,"tackle"],[9,"confusion"],[18,"air-slash"],[23,"extrasensory"],[28,"take-down"],[33,"uproar"],[43,"moonblast"]]}, # noctowl
	165: {"types": ["bug","flying"], "stats": [40, 20, 30, 40, 80, 55], "learns": [[1,"tackle"],[8,"swift"],[15,"mach-punch"],[19,"silver-wind"],[22,"comet-punch"],[33,"bug-buzz"],[36,"air-slash"],[40,"double-edge"]]}, # ledyba
	166: {"types": ["bug","flying"], "stats": [55, 35, 50, 55, 110, 85], "learns": [[1,"swift"],[1,"tackle"],[8,"swift"],[15,"mach-punch"],[20,"silver-wind"],[24,"comet-punch"],[38,"bug-buzz"],[42,"air-slash"],[47,"double-edge"]]}, # ledian
	167: {"types": ["bug","poison"], "stats": [40, 60, 40, 40, 40, 30], "learns": [[1,"poison-sting"],[5,"absorb"],[8,"infestation"],[19,"shadow-sneak"],[22,"fury-swipes"],[26,"sucker-punch"],[33,"pin-missile"],[36,"psychic"],[40,"poison-jab"],[44,"cross-poison"]]}, # spinarak
	168: {"types": ["bug","poison"], "stats": [70, 90, 70, 60, 70, 40], "learns": [[1,"absorb"],[1,"bug-bite"],[1,"fell-stinger"],[1,"poison-sting"],[8,"infestation"],[19,"shadow-sneak"],[23,"fury-swipes"],[28,"sucker-punch"],[35,"pin-missile"],[41,"psychic"],[46,"poison-jab"],[50,"cross-poison"]]}, # ariados
	172: {"types": ["electric"], "stats": [20, 40, 15, 35, 35, 60], "learns": [[1,"thunder-shock"],[12,"nuzzle"]]}, # pichu
	175: {"types": ["fairy"], "stats": [35, 20, 65, 40, 65, 20], "learns": [[1,"pound"],[16,"ancient-power"],[32,"double-edge"]]}, # togepi
	176: {"types": ["fairy","flying"], "stats": [55, 40, 85, 80, 105, 40], "learns": [[1,"fairy-wind"],[1,"pound"],[16,"ancient-power"],[32,"double-edge"]]}, # togetic
	179: {"types": ["electric"], "stats": [55, 40, 40, 65, 45, 35], "learns": [[1,"tackle"],[8,"thunder-shock"],[18,"take-down"],[29,"power-gem"],[32,"discharge"],[39,"dazzling-gleam"],[46,"thunder"]]}, # mareep
	180: {"types": ["electric"], "stats": [70, 55, 55, 80, 60, 45], "learns": [[1,"tackle"],[6,"thunder-shock"],[20,"take-down"],[34,"power-gem"],[38,"discharge"],[47,"dazzling-gleam"],[56,"thunder"]]}, # flaaffy
	181: {"types": ["electric"], "stats": [90, 75, 85, 115, 90, 55], "learns": [[1,"dragon-pulse"],[1,"fire-punch"],[1,"tackle"],[1,"thunder-shock"],[1,"zap-cannon"],[20,"take-down"],[35,"power-gem"],[40,"discharge"],[51,"dazzling-gleam"],[62,"thunder"]]}, # ampharos
	182: {"types": ["grass"], "stats": [75, 80, 95, 90, 100, 50], "learns": [[1,"absorb"],[1,"acid"],[1,"giga-drain"],[1,"mega-drain"],[1,"moonblast"],[1,"petal-dance"]]}, # bellossom
	186: {"types": ["water"], "stats": [90, 75, 75, 90, 100, 70], "learns": [[1,"hydro-pump"],[1,"pound"]]}, # politoed
	187: {"types": ["grass","flying"], "stats": [35, 35, 40, 35, 55, 50], "learns": [[1,"tackle"],[6,"absorb"],[8,"fairy-wind"],[12,"bullet-seed"],[22,"mega-drain"],[24,"acrobatics"],[29,"u-turn"],[32,"giga-drain"]]}, # hoppip
	188: {"types": ["grass","flying"], "stats": [55, 45, 50, 45, 65, 80], "learns": [[1,"absorb"],[8,"tackle"],[10,"fairy-wind"],[15,"bullet-seed"],[24,"mega-drain"],[28,"acrobatics"],[34,"u-turn"],[37,"giga-drain"]]}, # skiploom
	189: {"types": ["grass","flying"], "stats": [75, 55, 70, 55, 95, 110], "learns": [[1,"absorb"],[8,"tackle"],[10,"fairy-wind"],[15,"bullet-seed"],[24,"mega-drain"],[30,"acrobatics"],[39,"u-turn"],[43,"giga-drain"]]}, # jumpluff
	190: {"types": ["normal"], "stats": [55, 70, 55, 40, 55, 85], "learns": [[1,"scratch"],[8,"astonish"],[18,"fury-swipes"],[22,"swift"],[32,"double-hit"]]}, # aipom
	194: {"types": ["water","ground"], "stats": [55, 45, 45, 25, 25, 15], "learns": [[1,"water-gun"],[8,"mud-shot"],[16,"slam"],[24,"aqua-tail"],[28,"muddy-water"],[40,"earthquake"]]}, # wooper
	195: {"types": ["water","ground"], "stats": [95, 85, 85, 65, 65, 35], "learns": [[1,"mud-shot"],[1,"water-gun"],[16,"slam"],[28,"aqua-tail"],[34,"muddy-water"],[52,"earthquake"]]}, # quagsire
	196: {"types": ["psychic"], "stats": [65, 65, 60, 130, 95, 110], "learns": [[1,"bite"],[1,"covet"],[1,"double-edge"],[1,"tackle"],[1,"take-down"],[10,"quick-attack"],[20,"swift"],[25,"psybeam"],[40,"psychic"]]}, # espeon
	197: {"types": ["dark"], "stats": [95, 65, 110, 60, 130, 65], "learns": [[1,"bite"],[1,"covet"],[1,"double-edge"],[1,"swift"],[1,"tackle"],[1,"take-down"],[10,"quick-attack"],[25,"assurance"],[40,"dark-pulse"]]}, # umbreon
	207: {"types": ["ground","flying"], "stats": [65, 75, 105, 35, 65, 85], "learns": [[1,"poison-sting"],[10,"knock-off"],[13,"quick-attack"],[16,"fury-cutter"],[19,"poison-tail"],[22,"acrobatics"],[27,"slash"],[30,"u-turn"],[40,"x-scissor"],[45,"crabhammer"]]}, # gligar
	208: {"types": ["steel","ground"], "stats": [75, 85, 200, 55, 65, 30], "learns": [[1,"bind"],[1,"crunch"],[1,"fire-fang"],[1,"ice-fang"],[1,"rock-throw"],[1,"tackle"],[1,"thunder-fang"],[4,"smack-down"],[12,"dragon-breath"],[20,"rock-slide"],[28,"sand-tomb"],[36,"slam"],[48,"iron-tail"],[52,"stone-edge"],[56,"double-edge"]]}, # steelix
	242: {"types": ["normal"], "stats": [255, 10, 10, 75, 135, 55], "learns": [[1,"covet"],[1,"disarming-voice"],[1,"pound"],[8,"echoed-voice"],[24,"take-down"],[40,"double-edge"]]}, # blissey
	246: {"types": ["rock","ground"], "stats": [50, 64, 50, 45, 50, 41], "learns": [[1,"tackle"],[3,"rock-throw"],[6,"payback"],[9,"bite"],[15,"rock-slide"],[18,"stomping-tantrum"],[24,"smack-down"],[27,"crunch"],[31,"earthquake"],[33,"stone-edge"],[36,"thrash"]]}, # larvitar
	247: {"types": ["rock","ground"], "stats": [70, 84, 70, 65, 70, 51], "learns": [[1,"payback"],[1,"rock-throw"],[1,"tackle"],[9,"bite"],[15,"rock-slide"],[18,"stomping-tantrum"],[24,"smack-down"],[27,"crunch"],[33,"earthquake"],[37,"stone-edge"],[42,"thrash"]]}, # pupitar
	248: {"types": ["rock","dark"], "stats": [100, 134, 110, 95, 100, 61], "learns": [[1,"dark-pulse"],[1,"fire-fang"],[1,"ice-fang"],[1,"payback"],[1,"rock-throw"],[1,"tackle"],[1,"thunder-fang"],[9,"bite"],[15,"rock-slide"],[18,"stomping-tantrum"],[24,"smack-down"],[27,"crunch"],[33,"earthquake"],[37,"stone-edge"],[42,"thrash"]]}, # tyranitar
	252: {"types": ["grass"], "stats": [40, 45, 35, 65, 55, 70], "learns": [[1,"pound"],[3,"leafage"],[6,"quick-attack"],[9,"mega-drain"],[18,"assurance"],[21,"giga-drain"],[24,"slam"],[30,"energy-ball"],[39,"leaf-storm"]]}, # treecko
	253: {"types": ["grass"], "stats": [50, 65, 45, 85, 65, 95], "learns": [[1,"leafage"],[1,"pound"],[1,"quick-attack"],[9,"mega-drain"],[20,"assurance"],[25,"giga-drain"],[30,"slam"],[40,"leaf-blade"],[55,"leaf-storm"]]}, # grovyle
	254: {"types": ["grass"], "stats": [70, 85, 65, 105, 85, 120], "learns": [[1,"leafage"],[1,"pound"],[1,"quick-attack"],[5,"mega-drain"],[20,"assurance"],[25,"giga-drain"],[30,"slam"],[56,"leaf-storm"]]}, # sceptile
	255: {"types": ["fire"], "stats": [45, 60, 40, 70, 50, 45], "learns": [[1,"scratch"],[3,"ember"],[6,"quick-attack"],[9,"flame-charge"],[18,"aerial-ace"],[21,"slash"],[30,"flamethrower"],[39,"flare-blitz"]]}, # torchic
	256: {"types": ["fire","fighting"], "stats": [60, 85, 60, 85, 60, 55], "learns": [[1,"ember"],[1,"quick-attack"],[1,"scratch"],[9,"flame-charge"],[20,"aerial-ace"],[25,"slash"],[40,"blaze-kick"],[55,"flare-blitz"]]}, # combusken
	257: {"types": ["fire","fighting"], "stats": [80, 120, 70, 110, 70, 80], "learns": [[1,"double-kick"],[1,"quick-attack"],[1,"scratch"],[9,"flame-charge"],[20,"aerial-ace"],[25,"slash"],[56,"flare-blitz"],[63,"brave-bird"]]}, # blaziken
	258: {"types": ["water"], "stats": [50, 70, 50, 50, 50, 40], "learns": [[1,"tackle"],[3,"water-gun"],[6,"rock-smash"],[9,"rock-throw"],[18,"water-pulse"],[21,"rock-slide"],[24,"take-down"],[30,"surf"],[39,"hydro-pump"]]}, # mudkip
	259: {"types": ["water","ground"], "stats": [70, 85, 70, 60, 70, 50], "learns": [[1,"tackle"],[1,"water-gun"],[9,"rock-throw"],[20,"water-pulse"],[25,"rock-slide"],[30,"take-down"],[40,"muddy-water"],[55,"hydro-pump"]]}, # marshtomp
	260: {"types": ["water","ground"], "stats": [100, 110, 90, 85, 90, 60], "learns": [[1,"mud-shot"],[1,"tackle"],[1,"water-gun"],[9,"rock-throw"],[20,"water-pulse"],[25,"rock-slide"],[30,"take-down"],[42,"muddy-water"],[63,"hydro-pump"]]}, # swampert
	265: {"types": ["bug"], "stats": [45, 45, 35, 20, 30, 20], "learns": [[1,"tackle"],[5,"poison-sting"],[15,"bug-bite"]]}, # wurmple
	266: {"types": ["bug"], "stats": [50, 35, 55, 25, 25, 15], "learns": []}, # silcoon
	267: {"types": ["bug","flying"], "stats": [60, 70, 50, 100, 50, 65], "learns": [[1,"gust"],[12,"absorb"],[20,"air-cutter"],[22,"mega-drain"],[25,"silver-wind"],[32,"giga-drain"],[35,"bug-buzz"],[37,"rage"]]}, # beautifly
	268: {"types": ["bug"], "stats": [50, 35, 55, 25, 25, 15], "learns": []}, # cascoon
	269: {"types": ["bug","poison"], "stats": [60, 50, 70, 50, 90, 65], "learns": [[1,"gust"],[12,"confusion"],[20,"venoshock"],[22,"psybeam"],[25,"silver-wind"],[35,"bug-buzz"]]}, # dustox
	276: {"types": ["normal","flying"], "stats": [40, 55, 30, 30, 30, 85], "learns": [[1,"peck"],[9,"quick-attack"],[13,"wing-attack"],[21,"aerial-ace"],[33,"air-slash"],[41,"brave-bird"]]}, # taillow
	277: {"types": ["normal","flying"], "stats": [60, 85, 60, 75, 50, 125], "learns": [[1,"air-slash"],[1,"brave-bird"],[1,"peck"],[1,"pluck"],[1,"quick-attack"],[9,"quick-attack"],[13,"wing-attack"],[21,"aerial-ace"],[39,"air-slash"],[51,"brave-bird"]]}, # swellow
	280: {"types": ["psychic","fairy"], "stats": [28, 25, 25, 45, 35, 40], "learns": [[1,"disarming-voice"],[6,"confusion"],[12,"draining-kiss"],[18,"psybeam"],[30,"psychic"]]}, # ralts
	281: {"types": ["psychic","fairy"], "stats": [38, 35, 35, 65, 55, 50], "learns": [[1,"confusion"],[1,"disarming-voice"],[12,"draining-kiss"],[18,"psybeam"],[38,"psychic"]]}, # kirlia
	282: {"types": ["psychic","fairy"], "stats": [68, 65, 65, 125, 115, 80], "learns": [[1,"confusion"],[1,"disarming-voice"],[1,"mystical-fire"],[12,"draining-kiss"],[18,"psybeam"],[42,"psychic"],[49,"moonblast"]]}, # gardevoir
	299: {"types": ["rock"], "stats": [30, 45, 135, 45, 90, 30], "learns": [[1,"tackle"],[10,"rock-throw"],[19,"spark"],[22,"rock-slide"],[25,"power-gem"],[28,"rock-blast"],[31,"discharge"],[37,"earth-power"],[40,"stone-edge"],[43,"zap-cannon"]]}, # nosepass
	327: {"types": ["normal"], "stats": [60, 60, 60, 60, 60, 60], "learns": [[1,"tackle"],[10,"feint-attack"],[14,"psybeam"],[23,"dizzy-punch"],[28,"sucker-punch"],[37,"uproar"],[46,"double-edge"],[55,"thrash"]]}, # spinda
	387: {"types": ["grass"], "stats": [55, 68, 64, 45, 55, 31], "learns": [[1,"tackle"],[9,"absorb"],[13,"razor-leaf"],[21,"bite"],[25,"mega-drain"],[37,"crunch"],[41,"giga-drain"],[45,"leaf-storm"]]}, # turtwig
	388: {"types": ["grass"], "stats": [75, 89, 85, 55, 65, 36], "learns": [[1,"absorb"],[1,"tackle"],[13,"razor-leaf"],[22,"bite"],[27,"mega-drain"],[42,"crunch"],[47,"giga-drain"],[52,"leaf-storm"]]}, # grotle
	389: {"types": ["grass","ground"], "stats": [95, 109, 105, 75, 85, 56], "learns": [[1,"absorb"],[1,"razor-leaf"],[1,"tackle"],[1,"wood-hammer"],[22,"bite"],[27,"mega-drain"],[45,"crunch"],[51,"giga-drain"],[57,"leaf-storm"],[63,"headlong-rush"]]}, # torterra
	390: {"types": ["fire"], "stats": [44, 58, 44, 58, 44, 61], "learns": [[1,"scratch"],[7,"ember"],[15,"fury-swipes"],[17,"flame-wheel"],[31,"facade"],[33,"fire-spin"],[39,"acrobatics"],[47,"flamethrower"]]}, # chimchar
	391: {"types": ["fire","fighting"], "stats": [64, 78, 52, 78, 52, 81], "learns": [[1,"ember"],[1,"scratch"],[16,"fury-swipes"],[19,"flame-wheel"],[26,"feint"],[36,"close-combat"],[39,"fire-spin"],[46,"acrobatics"],[56,"flare-blitz"]]}, # monferno
	392: {"types": ["fire","fighting"], "stats": [76, 104, 71, 104, 71, 108], "learns": [[1,"ember"],[1,"mach-punch"],[1,"scratch"],[16,"fury-swipes"],[19,"flame-wheel"],[26,"feint"],[42,"fire-spin"],[47,"flare-blitz"],[52,"acrobatics"],[65,"raging-fury"]]}, # infernape
	393: {"types": ["water"], "stats": [53, 51, 53, 61, 56, 40], "learns": [[1,"pound"],[8,"water-gun"],[15,"peck"],[18,"bubble-beam"],[25,"fury-attack"],[29,"brine"],[32,"whirlpool"],[39,"drill-peck"],[43,"hydro-pump"]]}, # piplup
	394: {"types": ["water"], "stats": [64, 66, 68, 81, 76, 50], "learns": [[1,"tackle"],[1,"water-gun"],[15,"peck"],[19,"bubble-beam"],[28,"fury-attack"],[33,"brine"],[37,"whirlpool"],[46,"drill-peck"],[50,"hydro-pump"]]}, # prinplup
	395: {"types": ["water","steel"], "stats": [84, 86, 88, 111, 101, 60], "learns": [[1,"metal-claw"],[1,"tackle"],[1,"water-gun"],[15,"peck"],[19,"bubble-beam"],[28,"fury-attack"],[33,"brine"],[39,"whirlpool"],[52,"drill-peck"],[59,"hydro-pump"],[66,"wave-crash"]]}, # empoleon
	396: {"types": ["normal","flying"], "stats": [40, 55, 30, 30, 30, 60], "learns": [[1,"tackle"],[5,"quick-attack"],[9,"wing-attack"],[25,"aerial-ace"],[29,"take-down"],[37,"brave-bird"]]}, # starly
	397: {"types": ["normal","flying"], "stats": [55, 75, 50, 40, 40, 80], "learns": [[1,"quick-attack"],[1,"tackle"],[9,"wing-attack"],[28,"aerial-ace"],[33,"take-down"],[43,"brave-bird"]]}, # staravia
	398: {"types": ["normal","flying"], "stats": [85, 120, 70, 50, 60, 100], "learns": [[1,"quick-attack"],[1,"tackle"],[1,"wing-attack"],[28,"aerial-ace"],[33,"take-down"],[49,"brave-bird"]]}, # staraptor
	401: {"types": ["bug"], "stats": [37, 25, 41, 25, 41, 25], "learns": [[1,"tackle"],[6,"struggle-bug"],[16,"bug-bite"]]}, # kricketot
	402: {"types": ["bug"], "stats": [77, 85, 51, 55, 51, 65], "learns": [[1,"tackle"],[14,"absorb"],[26,"slash"],[30,"x-scissor"],[36,"fell-stinger"],[42,"night-slash"],[46,"bug-buzz"]]}, # kricketune
	403: {"types": ["electric"], "stats": [45, 65, 34, 40, 34, 45], "learns": [[1,"tackle"],[4,"thunder-shock"],[12,"bite"],[16,"spark"],[24,"volt-switch"],[36,"crunch"],[40,"discharge"],[48,"wild-charge"]]}, # shinx
	404: {"types": ["electric"], "stats": [60, 85, 49, 60, 49, 60], "learns": [[1,"tackle"],[1,"thunder-shock"],[12,"bite"],[18,"spark"],[31,"volt-switch"],[48,"crunch"],[54,"discharge"],[68,"wild-charge"]]}, # luxio
	405: {"types": ["electric"], "stats": [80, 120, 79, 95, 79, 70], "learns": [[1,"tackle"],[1,"thunder-shock"],[12,"bite"],[18,"spark"],[33,"volt-switch"],[56,"crunch"],[64,"discharge"],[80,"wild-charge"]]}, # luxray
	415: {"types": ["bug","flying"], "stats": [30, 30, 42, 30, 42, 70], "learns": [[1,"bug-bite"],[1,"gust"],[1,"struggle-bug"]]}, # combee
	416: {"types": ["bug","flying"], "stats": [70, 80, 102, 80, 102, 40], "learns": [[1,"bug-bite"],[1,"gust"],[1,"poison-sting"],[1,"struggle-bug"],[4,"fury-cutter"],[12,"fell-stinger"],[16,"fury-swipes"],[28,"air-slash"],[32,"power-gem"],[40,"attack-order"]]}, # vespiquen
	422: {"types": ["water"], "stats": [76, 48, 48, 57, 62, 34], "learns": [[1,"mud-slap"],[1,"water-gun"],[15,"water-pulse"],[20,"ancient-power"],[25,"body-slam"],[31,"muddy-water"],[35,"earth-power"]]}, # shellos
	423: {"types": ["water","ground"], "stats": [111, 83, 68, 92, 82, 39], "learns": [[1,"mud-slap"],[1,"water-gun"],[15,"water-pulse"],[20,"ancient-power"],[25,"body-slam"],[33,"muddy-water"],[39,"earth-power"]]}, # gastrodon
	424: {"types": ["normal"], "stats": [75, 100, 66, 60, 66, 115], "learns": [[1,"astonish"],[1,"scratch"],[18,"fury-swipes"],[22,"swift"],[32,"double-hit"]]}, # ambipom
	427: {"types": ["normal"], "stats": [55, 66, 44, 44, 56, 85], "learns": [[1,"pound"],[16,"quick-attack"],[20,"double-kick"],[32,"headbutt"]]}, # buneary
	428: {"types": ["normal"], "stats": [65, 76, 84, 54, 96, 105], "learns": [[1,"pound"],[16,"quick-attack"],[20,"double-kick"],[32,"headbutt"],[56,"high-jump-kick"]]}, # lopunny
	440: {"types": ["normal"], "stats": [100, 5, 5, 15, 65, 30], "learns": [[1,"pound"],[12,"disarming-voice"],[16,"covet"]]}, # happiny
	447: {"types": ["fighting"], "stats": [40, 70, 40, 35, 40, 60], "learns": [[1,"quick-attack"],[4,"feint"],[8,"metal-claw"],[20,"rock-smash"],[24,"vacuum-wave"],[36,"force-palm"]]}, # riolu
	448: {"types": ["fighting","steel"], "stats": [70, 110, 70, 115, 70, 90], "learns": [[1,"feint"],[1,"metal-claw"],[1,"quick-attack"],[1,"rock-smash"],[1,"vacuum-wave"],[20,"force-palm"],[36,"bone-rush"],[48,"meteor-mash"],[52,"dragon-pulse"],[56,"extreme-speed"],[60,"close-combat"]]}, # lucario
	468: {"types": ["fairy","flying"], "stats": [85, 50, 95, 120, 115, 80], "learns": [[1,"air-slash"],[1,"ancient-power"],[1,"aura-sphere"],[1,"double-edge"],[1,"extreme-speed"],[1,"fairy-wind"],[1,"pound"],[1,"tri-attack"]]}, # togekiss
	470: {"types": ["grass"], "stats": [65, 110, 130, 60, 65, 95], "learns": [[1,"bite"],[1,"covet"],[1,"double-edge"],[1,"swift"],[1,"tackle"],[1,"take-down"],[10,"quick-attack"],[25,"magical-leaf"],[40,"giga-drain"],[50,"leaf-blade"]]}, # leafeon
	471: {"types": ["ice"], "stats": [65, 60, 110, 130, 95, 65], "learns": [[1,"covet"],[1,"double-edge"],[1,"swift"],[1,"tackle"],[1,"take-down"],[10,"quick-attack"],[20,"ice-shard"],[25,"bite"],[30,"ice-fang"],[35,"snowscape"],[40,"freeze-dry"],[50,"blizzard"]]}, # glaceon
	472: {"types": ["ground","flying"], "stats": [75, 95, 125, 45, 75, 95], "learns": [[1,"fire-fang"],[1,"ice-fang"],[1,"poison-jab"],[1,"thunder-fang"],[13,"quick-attack"],[16,"fury-cutter"],[19,"knock-off"],[22,"acrobatics"],[27,"night-slash"],[30,"u-turn"],[40,"x-scissor"],[45,"crabhammer"]]}, # gliscor
	475: {"types": ["psychic","fighting"], "stats": [68, 125, 65, 65, 115, 80], "learns": [[1,"aqua-cutter"],[1,"confusion"],[1,"disarming-voice"],[1,"draining-kiss"],[1,"fury-cutter"],[1,"leaf-blade"],[1,"night-slash"],[1,"psybeam"],[1,"psychic"],[1,"sacred-sword"],[12,"feint"],[18,"aerial-ace"],[23,"false-swipe"],[42,"psycho-cut"],[63,"close-combat"]]}, # gallade
	476: {"types": ["rock","steel"], "stats": [60, 55, 145, 75, 150, 40], "learns": [[1,"tackle"],[19,"spark"],[22,"rock-slide"],[25,"power-gem"],[28,"rock-blast"],[31,"discharge"],[37,"earth-power"],[40,"stone-edge"],[43,"zap-cannon"]]}, # probopass
	495: {"types": ["grass"], "stats": [45, 45, 55, 45, 55, 63], "learns": [[1,"tackle"],[7,"vine-whip"],[10,"wrap"],[16,"magical-leaf"],[22,"mega-drain"],[25,"slam"],[28,"leaf-blade"],[34,"giga-drain"],[40,"leaf-storm"]]}, # snivy
	496: {"types": ["grass"], "stats": [60, 60, 75, 60, 75, 83], "learns": [[1,"tackle"],[1,"vine-whip"],[1,"wrap"],[16,"magical-leaf"],[24,"mega-drain"],[28,"slam"],[32,"leaf-blade"],[40,"giga-drain"],[48,"leaf-storm"]]}, # servine
	497: {"types": ["grass"], "stats": [75, 75, 95, 75, 95, 113], "learns": [[1,"tackle"],[1,"vine-whip"],[1,"wrap"],[16,"magical-leaf"],[24,"mega-drain"],[28,"slam"],[32,"leaf-blade"],[44,"giga-drain"],[56,"leaf-storm"]]}, # serperior
	498: {"types": ["fire"], "stats": [65, 63, 45, 45, 45, 45], "learns": [[1,"tackle"],[7,"ember"],[15,"flame-charge"],[19,"smog"],[21,"rollout"],[25,"take-down"],[31,"assurance"],[33,"flamethrower"],[37,"head-smash"],[43,"flare-blitz"]]}, # tepig
	499: {"types": ["fire","fighting"], "stats": [90, 93, 55, 70, 55, 55], "learns": [[1,"ember"],[1,"tackle"],[15,"flame-charge"],[20,"smog"],[23,"rollout"],[28,"take-down"],[36,"assurance"],[39,"flamethrower"],[44,"head-smash"],[52,"flare-blitz"]]}, # pignite
	500: {"types": ["fire","fighting"], "stats": [110, 123, 65, 100, 65, 65], "learns": [[1,"arm-thrust"],[1,"ember"],[1,"tackle"],[15,"flame-charge"],[20,"smog"],[23,"rollout"],[28,"take-down"],[38,"assurance"],[43,"flamethrower"],[50,"head-smash"],[62,"flare-blitz"]]}, # emboar
	501: {"types": ["water"], "stats": [55, 55, 45, 63, 45, 45], "learns": [[1,"tackle"],[7,"water-gun"],[17,"razor-shell"],[19,"fury-cutter"],[23,"water-pulse"],[25,"aerial-ace"],[29,"aqua-jet"],[35,"aqua-tail"],[37,"retaliate"],[43,"hydro-pump"]]}, # oshawott
	502: {"types": ["water"], "stats": [75, 75, 60, 83, 60, 60], "learns": [[1,"tackle"],[1,"water-gun"],[18,"razor-shell"],[21,"fury-cutter"],[26,"water-pulse"],[29,"aerial-ace"],[34,"aqua-jet"],[42,"aqua-tail"],[45,"retaliate"],[53,"hydro-pump"]]}, # dewott
	503: {"types": ["water"], "stats": [95, 100, 85, 108, 70, 70], "learns": [[1,"megahorn"],[1,"tackle"],[1,"water-gun"],[18,"razor-shell"],[21,"fury-cutter"],[25,"water-pulse"],[29,"aerial-ace"],[34,"aqua-jet"],[46,"aqua-tail"],[51,"retaliate"],[63,"hydro-pump"]]}, # samurott
	511: {"types": ["grass"], "stats": [50, 53, 48, 53, 48, 64], "learns": [[1,"scratch"],[7,"lick"],[10,"vine-whip"],[13,"fury-swipes"],[19,"bite"],[22,"seed-bomb"],[31,"acrobatics"],[43,"crunch"]]}, # pansage
	512: {"types": ["grass"], "stats": [75, 98, 63, 98, 63, 101], "learns": [[1,"fury-swipes"],[1,"lick"],[1,"seed-bomb"]]}, # simisage
	513: {"types": ["fire"], "stats": [50, 53, 48, 53, 48, 64], "learns": [[1,"scratch"],[7,"lick"],[10,"incinerate"],[13,"fury-swipes"],[19,"bite"],[22,"flame-burst"],[31,"acrobatics"],[34,"fire-blast"],[43,"crunch"]]}, # pansear
	515: {"types": ["water"], "stats": [50, 53, 48, 53, 48, 64], "learns": [[1,"scratch"],[7,"lick"],[10,"water-gun"],[13,"fury-swipes"],[19,"bite"],[22,"scald"],[31,"acrobatics"],[34,"brine"],[43,"crunch"]]}, # panpour
	519: {"types": ["normal","flying"], "stats": [50, 55, 50, 36, 30, 43], "learns": [[1,"gust"],[8,"quick-attack"],[16,"air-cutter"],[32,"air-slash"]]}, # pidove
	524: {"types": ["rock"], "stats": [55, 75, 85, 25, 25, 15], "learns": [[1,"tackle"],[12,"mud-slap"],[16,"smack-down"],[24,"headbutt"],[28,"rock-slide"],[32,"rock-blast"],[40,"stone-edge"]]}, # roggenrola
	525: {"types": ["rock"], "stats": [70, 105, 105, 50, 40, 20], "learns": [[1,"power-gem"],[1,"tackle"],[12,"mud-slap"],[16,"smack-down"],[24,"headbutt"],[30,"rock-slide"],[36,"rock-blast"],[48,"stone-edge"]]}, # boldore
	526: {"types": ["rock"], "stats": [85, 135, 130, 60, 80, 25], "learns": [[1,"power-gem"],[1,"tackle"],[12,"mud-slap"],[16,"smack-down"],[24,"headbutt"],[30,"rock-slide"],[36,"rock-blast"],[48,"stone-edge"]]}, # gigalith
	531: {"types": ["normal"], "stats": [103, 60, 86, 60, 86, 50], "learns": [[1,"pound"],[4,"disarming-voice"],[20,"zen-headbutt"],[32,"take-down"],[40,"hyper-voice"],[48,"double-edge"]]}, # audino
	543: {"types": ["bug","poison"], "stats": [30, 45, 59, 30, 39, 57], "learns": [[1,"poison-sting"],[4,"rollout"],[12,"poison-tail"],[20,"bug-bite"],[24,"venoshock"],[28,"take-down"],[44,"double-edge"]]}, # venipede
	544: {"types": ["bug","poison"], "stats": [40, 55, 99, 40, 79, 47], "learns": [[1,"poison-sting"],[1,"rollout"],[12,"poison-tail"],[20,"bug-bite"],[26,"venoshock"],[32,"take-down"],[56,"double-edge"]]}, # whirlipede
	545: {"types": ["bug","poison"], "stats": [60, 100, 89, 55, 69, 112], "learns": [[1,"poison-sting"],[1,"rollout"],[12,"poison-tail"],[20,"bug-bite"],[26,"venoshock"],[34,"take-down"],[66,"double-edge"],[74,"megahorn"]]}, # scolipede
	570: {"types": ["dark"], "stats": [40, 65, 40, 80, 40, 65], "learns": [[1,"scratch"],[12,"fury-swipes"],[24,"knock-off"],[40,"night-daze"],[48,"foul-play"]]}, # zorua
	571: {"types": ["dark"], "stats": [60, 105, 60, 120, 60, 105], "learns": [[1,"scratch"],[1,"u-turn"],[12,"fury-swipes"],[24,"knock-off"],[46,"night-daze"],[58,"foul-play"]]}, # zoroark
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
	"aqua-cutter": ["Aqua Cutter", "water", 70, 100, false],
	"aqua-jet": ["Aqua Jet", "water", 40, 100, false],
	"aqua-tail": ["Aqua Tail", "water", 90, 90, false],
	"arm-thrust": ["Arm Thrust", "fighting", 15, 100, false],
	"assurance": ["Assurance", "dark", 60, 100, false],
	"astonish": ["Astonish", "ghost", 30, 100, false],
	"attack-order": ["Attack Order", "bug", 90, 100, false],
	"aura-sphere": ["Aura Sphere", "fighting", 80, 100, true],
	"aurora-beam": ["Aurora Beam", "ice", 65, 100, true],
	"bind": ["Bind", "normal", 15, 85, false],
	"bite": ["Bite", "dark", 60, 100, false],
	"blaze-kick": ["Blaze Kick", "fire", 85, 90, false],
	"blizzard": ["Blizzard", "ice", 110, 70, true],
	"body-slam": ["Body Slam", "normal", 85, 100, false],
	"bone-rush": ["Bone Rush", "ground", 25, 90, false],
	"brave-bird": ["Brave Bird", "flying", 120, 100, false],
	"brine": ["Brine", "water", 65, 100, true],
	"bubble-beam": ["Bubble Beam", "water", 65, 100, true],
	"bug-bite": ["Bug Bite", "bug", 60, 100, false],
	"bug-buzz": ["Bug Buzz", "bug", 90, 100, true],
	"bulldoze": ["Bulldoze", "ground", 60, 100, false],
	"bullet-seed": ["Bullet Seed", "grass", 25, 100, false],
	"close-combat": ["Close Combat", "fighting", 120, 100, false],
	"comet-punch": ["Comet Punch", "normal", 18, 85, false],
	"confusion": ["Confusion", "psychic", 50, 100, true],
	"covet": ["Covet", "normal", 60, 100, false],
	"crabhammer": ["Crabhammer", "water", 100, 90, false],
	"cross-poison": ["Cross Poison", "poison", 70, 100, false],
	"crunch": ["Crunch", "dark", 80, 100, false],
	"dark-pulse": ["Dark Pulse", "dark", 80, 100, true],
	"dazzling-gleam": ["Dazzling Gleam", "fairy", 80, 100, true],
	"disarming-voice": ["Disarming Voice", "fairy", 40, 100, true],
	"discharge": ["Discharge", "electric", 80, 100, true],
	"dizzy-punch": ["Dizzy Punch", "normal", 70, 100, false],
	"double-edge": ["Double-Edge", "normal", 120, 100, false],
	"double-hit": ["Double Hit", "normal", 35, 90, false],
	"double-kick": ["Double Kick", "fighting", 30, 100, false],
	"dragon-breath": ["Dragon Breath", "dragon", 60, 100, true],
	"dragon-claw": ["Dragon Claw", "dragon", 80, 100, false],
	"dragon-pulse": ["Dragon Pulse", "dragon", 85, 100, true],
	"dragon-rush": ["Dragon Rush", "dragon", 100, 75, false],
	"dragon-tail": ["Dragon Tail", "dragon", 60, 90, false],
	"draining-kiss": ["Draining Kiss", "fairy", 50, 100, true],
	"drill-peck": ["Drill Peck", "flying", 80, 100, false],
	"drill-run": ["Drill Run", "ground", 80, 95, false],
	"earth-power": ["Earth Power", "ground", 90, 100, true],
	"earthquake": ["Earthquake", "ground", 100, 100, false],
	"echoed-voice": ["Echoed Voice", "normal", 40, 100, true],
	"ember": ["Ember", "fire", 40, 100, true],
	"energy-ball": ["Energy Ball", "grass", 90, 100, true],
	"eruption": ["Eruption", "fire", 150, 100, true],
	"extrasensory": ["Extrasensory", "psychic", 80, 100, true],
	"extreme-speed": ["Extreme Speed", "normal", 80, 100, false],
	"facade": ["Facade", "normal", 70, 100, false],
	"fairy-wind": ["Fairy Wind", "fairy", 40, 100, true],
	"false-swipe": ["False Swipe", "normal", 40, 100, false],
	"feint": ["Feint", "normal", 30, 100, false],
	"feint-attack": ["Feint Attack", "dark", 60, 100, false],
	"fell-stinger": ["Fell Stinger", "bug", 50, 100, false],
	"fire-blast": ["Fire Blast", "fire", 110, 85, true],
	"fire-fang": ["Fire Fang", "fire", 65, 95, false],
	"fire-punch": ["Fire Punch", "fire", 75, 100, false],
	"fire-spin": ["Fire Spin", "fire", 35, 85, true],
	"flame-burst": ["Flame Burst", "fire", 70, 100, true],
	"flame-charge": ["Flame Charge", "fire", 50, 100, false],
	"flame-wheel": ["Flame Wheel", "fire", 60, 100, false],
	"flamethrower": ["Flamethrower", "fire", 90, 100, true],
	"flare-blitz": ["Flare Blitz", "fire", 120, 100, false],
	"force-palm": ["Force Palm", "fighting", 60, 100, false],
	"foul-play": ["Foul Play", "dark", 95, 100, false],
	"freeze-dry": ["Freeze-Dry", "ice", 70, 100, true],
	"fury-attack": ["Fury Attack", "normal", 15, 85, false],
	"fury-cutter": ["Fury Cutter", "bug", 40, 95, false],
	"fury-swipes": ["Fury Swipes", "normal", 18, 80, false],
	"giga-drain": ["Giga Drain", "grass", 75, 100, true],
	"gust": ["Gust", "flying", 40, 100, true],
	"head-smash": ["Head Smash", "rock", 150, 80, false],
	"headbutt": ["Headbutt", "normal", 70, 100, false],
	"headlong-rush": ["Headlong Rush", "ground", 120, 100, false],
	"heat-wave": ["Heat Wave", "fire", 95, 90, true],
	"high-jump-kick": ["High Jump Kick", "fighting", 130, 90, false],
	"hurricane": ["Hurricane", "flying", 110, 70, true],
	"hydro-pump": ["Hydro Pump", "water", 110, 80, true],
	"hyper-voice": ["Hyper Voice", "normal", 90, 100, true],
	"ice-fang": ["Ice Fang", "ice", 65, 95, false],
	"ice-shard": ["Ice Shard", "ice", 40, 100, false],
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
	"megahorn": ["Megahorn", "bug", 120, 85, false],
	"metal-claw": ["Metal Claw", "steel", 50, 95, false],
	"meteor-mash": ["Meteor Mash", "steel", 90, 90, false],
	"moonblast": ["Moonblast", "fairy", 95, 100, true],
	"mud-shot": ["Mud Shot", "ground", 55, 95, true],
	"mud-slap": ["Mud-Slap", "ground", 20, 100, true],
	"muddy-water": ["Muddy Water", "water", 90, 85, true],
	"mystical-fire": ["Mystical Fire", "fire", 75, 100, true],
	"night-daze": ["Night Daze", "dark", 85, 95, true],
	"night-slash": ["Night Slash", "dark", 70, 100, false],
	"nuzzle": ["Nuzzle", "electric", 20, 100, false],
	"outrage": ["Outrage", "dragon", 120, 100, false],
	"overheat": ["Overheat", "fire", 130, 90, true],
	"pay-day": ["Pay Day", "normal", 40, 100, false],
	"payback": ["Payback", "dark", 50, 100, false],
	"peck": ["Peck", "flying", 35, 100, false],
	"petal-blizzard": ["Petal Blizzard", "grass", 90, 100, false],
	"petal-dance": ["Petal Dance", "grass", 120, 100, true],
	"pin-missile": ["Pin Missile", "bug", 25, 95, false],
	"play-rough": ["Play Rough", "fairy", 90, 90, false],
	"pluck": ["Pluck", "flying", 60, 100, false],
	"poison-jab": ["Poison Jab", "poison", 80, 100, false],
	"poison-sting": ["Poison Sting", "poison", 15, 100, false],
	"poison-tail": ["Poison Tail", "poison", 50, 100, false],
	"pound": ["Pound", "normal", 40, 100, false],
	"power-gem": ["Power Gem", "rock", 80, 100, true],
	"power-whip": ["Power Whip", "grass", 120, 85, false],
	"psybeam": ["Psybeam", "psychic", 65, 100, true],
	"psychic": ["Psychic", "psychic", 90, 100, true],
	"psycho-cut": ["Psycho Cut", "psychic", 70, 100, false],
	"pursuit": ["Pursuit", "dark", 40, 100, false],
	"quick-attack": ["Quick Attack", "normal", 40, 100, false],
	"rage": ["Rage", "normal", 20, 100, false],
	"raging-fury": ["Raging Fury", "fire", 120, 100, false],
	"rapid-spin": ["Rapid Spin", "normal", 50, 100, false],
	"razor-leaf": ["Razor Leaf", "grass", 55, 95, false],
	"razor-shell": ["Razor Shell", "water", 75, 95, false],
	"retaliate": ["Retaliate", "normal", 70, 100, false],
	"rock-blast": ["Rock Blast", "rock", 25, 90, false],
	"rock-slide": ["Rock Slide", "rock", 75, 90, false],
	"rock-smash": ["Rock Smash", "fighting", 40, 100, false],
	"rock-throw": ["Rock Throw", "rock", 50, 90, false],
	"rollout": ["Rollout", "rock", 30, 90, false],
	"sacred-sword": ["Sacred Sword", "fighting", 90, 100, false],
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
	"snowscape": ["Snowscape", "ice", 0, 100, false],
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
	"thunder-fang": ["Thunder Fang", "electric", 65, 95, false],
	"thunder-punch": ["Thunder Punch", "electric", 75, 100, false],
	"thunder-shock": ["Thunder Shock", "electric", 40, 100, true],
	"thunderbolt": ["Thunderbolt", "electric", 90, 100, true],
	"tri-attack": ["Tri Attack", "normal", 80, 100, true],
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
	"wood-hammer": ["Wood Hammer", "grass", 120, 100, false],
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
