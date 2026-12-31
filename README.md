# Pokémon Amnesia

A free Pokémon fan game for the AYN Thor, a handheld with two screens.

You wake in a dark forest with no memory and no one beside you. You gather wood, light a fire, and remember one thing: your name. From there you win the trust of wild Pokémon and turn the clearing around your fire into a home.

![The title screen: you and an Eevee by the fire](screenshots/title.png)

**Status:** an early test version (0.12.0). The intro, the campfire and the farm are playable. There is no story after that yet, and no battles.

## Install it on your Thor

1. On the Thor, open the [latest release](https://github.com/CrazyBio/Pkmn_Amnesia/releases/latest) and download `PokemonAmnesia.apk`.
2. Open the file. If Android asks, allow your browser to install apps.
3. Start **Pokémon Amnesia**. The forest shows on the top screen, the map and menus on the bottom one.

To update, install the newer APK over the old one. Your save stays. If Android refuses because an old Hollowkin test version is installed, uninstall that first. That also deletes its save.

The game has only been tested on an AYN Thor with Android 13. It may not work well on other devices.

## Controls

| Button | What it does |
| --- | --- |
| Stick or D-pad | Walk. You can also tap the map. |
| A | Do what the orange button says: pick, search, feed, plant, build |
| X | Cut down the tree next to you |
| B | Build menu, or close a menu |
| Y | Bag |
| Start | Party |
| L1 / R1 | Change tab in a menu |

Everything on the bottom screen also works by touch. In the intro, A goes to the next line and Start skips to the name.

## How to get going

- **Eevee** shows up a few seconds after you arrive. Pick berries along the road, feed it near the fire, then keep still.
- **Search** beside trees for sticks and logs, and at the river for stones. It repeats until you walk away.
- **Craft a bowl** at the bag by the fire (1 log, 2 stones) and put food in it. You can have two.
- **Put sticks round the fire.** Each one makes it more likely that a visitor stays.

| Food in the bowl | Who comes |
| --- | --- |
| Oran Berries | Squirtle, Totodile, Mudkip, Piplup, Panpour |
| Cheri Berries | Charmander, Cyndaquil, Torchic, Chimchar, Pansear |
| Lum Berries | Bulbasaur, Chikorita, Treecko, Turtwig, Pansage |
| Wheat | Pidgey, Spearow, Hoothoot, Taillow, Starly |

- **Build a farm.** A grass Pokémon lets you cut trees, a fire Pokémon burns the road clear, and Treecko or Chimchar helps you build the farmhouse. Then you can grow berries and wheat.
- **Wheat seeds** turn up now and then when you search deep in the forest.
- **Build a birdhouse** by the campfire (8 planks, 4 sticks, and Treecko or Chimchar in your party). Birds in your party then fly into the forest and bring back sticks and seeds.

| The campfire | The farm |
| --- | --- |
| ![The campfire with the birdhouse and birds](screenshots/campfire.png) | ![The farm with wheat and berries](screenshots/farm.png) |

## Found a bug?

[Open an issue](https://github.com/CrazyBio/Pkmn_Amnesia/issues) and say what you were doing, what happened and what you expected. A photo of both screens helps.

## For developers

The repository is a Godot 4.8 project. Open `project.godot` and press F5: on a PC the two screens are two windows.

    godot --headless --path . --import
    godot --headless --path . -s tests/run_tests.gd

`CLAUDE.md` holds the design decisions and technical notes. `concept/opening/` is the first browser version of the intro. The earlier dungeon prototype is on the `prototype-1` branch.

## Credits

- Overworld Pokémon sprites: [PMD SpriteCollab](https://sprites.pmdcollab.org), for non-commercial use with credit. All artists are listed in [`pmd/CREDITS.txt`](pmd/CREDITS.txt).
- Second screen: the `dual_screen` add-on by P1tayaa, MIT licence.
- Font: [Grenze](https://github.com/Omnibus-Type/Grenze), SIL Open Font License.
- Made with [Godot](https://godotengine.org).

This is an unofficial, non-commercial fan game. Pokémon and its characters, names and sprites belong to Nintendo, Creatures Inc., Game Freak and The Pokémon Company, who have nothing to do with this project.