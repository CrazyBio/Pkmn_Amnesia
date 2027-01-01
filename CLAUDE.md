# Pokémon Amnesia

A Pokémon fan game (called Hollowkin: Amnesia until 2026-12-31) for the AYN Thor, a dual-screen Android handheld. The owner is GitHub user CrazyBio. This file is the handoff from the chat where the project began.

## Where things stand

- The repo root is a Godot 4.8 project with the opening rebuilt from the browser concept (`concept/opening/`): title, cutscene, name entry, walkable Kindle Hollow. Tested on a Windows PC in one- and two-window mode, and **run on a real Thor on 2026-12-31** (APK 0.2.0): both screens showed the right picture the right way up, from the cutscene through name entry to Kindle Hollow, at a steady 60 frames a second with no errors logged. Sound, "Screen test", sleep and resume, and long sessions have not been checked there.
- `prototype-1` holds an earlier Godot 4.7.1 dungeon prototype. The owner chose to start over, so treat it as a parts shelf, not as the base.
- **Eevee is the first Pokémon** (owner's choice, 2026-12-31). It appears in Kindle Hollow a few seconds after you arrive. Pick berries along the road, put them down near the fire, then keep still. Walking near it scares it off for a while; nothing is lost. Once befriended it walks about by itself, at most 10 metres (`FURTHEST` in `friend.gd`) from a road (owner, 0.16.0), and is saved.
- **0.13.0** (2026-12-31) added skills, day and night, your own house, the mountain with mining, wild visitors, the split farm, placeable torches, the logo and the icon.
- **0.14.0** (2027-01-01) added the notice board, the cooking pot, logs into sticks, sticks from trees, the stone crate, trees that grow back, walking speeds and stone roads. It was made without the Thor connected.
- **0.15.0** (2027-01-01) lets players place everything and draw their own roads, and adds wooden roads, the book, bowls that show and give back their food, and the version and GitHub button on the title screen. The scarecrow is gone. Versions are shown as v0.15. It also brought the chosen designs, Change design, and berry bushes and trees that run out. On the Thor (2027-01-01, the self-running `play` bench) it held 60 frames a second, with at most one late frame in some steps, 29 ms at worst.
- **Designs:** the owner crossed out what they didn't want from three looks for every model; `designs.gd` holds the rest. `LOOKS` in `layout.gd` says how many the player can choose from. `tools/design_sheet.gd` makes pictures of all of them, and the play-through part `readme` takes README pictures.
- **0.16.0** (2027-01-01) brought the test dungeon, road upgrades in steps, a new save with "Wake up", bigger buildings, the breaking sticks, the stone circle, equal roads that snap, the preview, Remove things, 8 fields, the cooking station, the wandering Eevee, the Seeds tab, flower beds and the Pokédex.
- **0.17.0** (2027-01-01) made the dungeon a horde with real stats, types and attacks, and brought levels, PokéCoins, Meowth's Market, the nursery, eggs, sun shadows, darker evenings and a Pokédex of generations 1 to 4. Not measured on the Thor: the horde, the sun shadows and everything else since 0.15.
- **Publishing:** work stays on the PC until the owner says "Publish" (a GitHub release) or "Update and Publish" (also on the Thor).
- **Next task:** not chosen yet. Chests can't be opened (owner: "right now"), and there is one dungeon.
- **Generations 1 to 4 only** (owner, 0.17.0): `LAST` in `lure.gd`. Nobody from generation 5 appears any more; who has one keeps it, but the Pokédex doesn't show it. Older lines in this file that name generation 5 are history.

## Fixed decisions

- **Pokémon fan game.** On 2026-12-31 the owner replaced the earlier "original game only" rule: the game is called Pokémon Amnesia and uses the Pokémon sprites from their game PokeWalkGotchi. The name and sprites belong to Nintendo, Game Freak and The Pokémon Company, so ask the owner before pushing them to the public repo or publishing a release. On 2026-12-31 the owner asked for exactly that: the whole project on the public repo `CrazyBio/Pkmn_Amnesia` (the old `hollowkin` repo, renamed), so friends can test.
- Title: Pokémon Amnesia. Creatures: Pokémon. Home base: Kindle Hollow. Dungeons: Hollows.
- Genre mix: story progression through regions, dungeons where a horde comes at your one Pokémon in real time (owner, 0.17.0; before that turn-based grids), and light base building for breeding, stat training and resources.
- You start with no creatures and no memory. Memories unlock the world.
- Content updates should reach the Thor without reinstalling an APK each time.

## The opening

Top screen shows the forest from the side. Bottom screen shows the player's own hands. It runs about a minute, and any line can be skipped.

1. **Wake:** eyes open to treetops. "Cold ground. Wet leaves." / "How long have you been lying here?"
2. **Alone:** stand up. "You don't know these trees." / "You call out. Nothing answers."
3. **Firewood:** walk and pick up three lots of branches. "It's getting colder. You need a fire." / "Your hands remember what to do."
4. **Spark:** strike two stones three times. "Once." / "Again." / "There."
5. **Warmth:** hands turn from grey-green to warm, and eyes appear between the trees. "Warmth creeps back into your fingers." / "Somewhere in the dark, something sees the light."
6. **Memory:** "You start to remember..." / "Your name is..." The bottom screen becomes a keyboard (up to 12 characters, usable by touch and by gamepad).
7. "[Name]. Yes. That was it." Fade to Kindle Hollow, seen from above, with its name on screen.

## Kindle Hollow

The owner's design of 2026-12-31. It replaced the six places of the browser concept (root door, stones, nest and so on) and the three stage buttons.

- **World:** a campfire on a patch of soil, a dirt road to the right to a river, three bushes beside the road, grass and forest everywhere else. 1800 x 1100 units.
- **Sound:** the river gets louder as you come closer and fades as you leave. Leaves rustle deeper in the forest. Off the road a twig sometimes snaps underfoot.
- **Bag:** next to the campfire. The Bag button opens the same things anywhere; crafting only works at the bag by the fire. Berries are in the Food tab, seeds and flowers in Seeds (owner, 0.16.0), the rest in Crafting. A red cross, a tap outside or B closes it. D-pad moves, A uses. L1 and R1 change tab.
- **Party:** left of Bag, shows caught Pokémon with their PMD sprites.
- **Search:** beside a tree or the river, 10 seconds, 50% chance. River: 1 to 5 stones. Tree: 1 to 5 sticks, or 1 log in 10% of the finds. In the deep woods (`KINDLE.depth` above 0.6): 10% a log, 40% sticks, 5% flower seeds, 5% wheat seeds (owner, 0.11.0). A search starts again by itself until you walk away; X can still cut. Each grass Pokémon in the party takes a second off in the deep woods, each water Pokémon at the river, and the skills take off their percentage, down to 1 second (`QUICKEST`, our choice).
- **Bowls:** two at most (owner, 0.11.0), 1 log and 2 stones each, placed where you like. Each has its own visitors (`main.lures`). The picture shows exactly as many berries as are in it, X empties it back into the bag, and a food whose visitors you all have can no longer go in (owner, 0.15.0). Our choice: no emptying while someone eats. Oran Berries bring Squirtle, Totodile, Mudkip or Piplup; Cheri Berries Charmander, Cyndaquil, Torchic or Chimchar; Lum Berries Bulbasaur, Chikorita, Treecko or Turtwig; Wheat Pidgey, Spearow, Hoothoot, Taillow or Starly.
- **Catching:** with one berry in the bowl there is a 20% chance every 15 seconds that one comes, 10% more for each extra berry, at most 5 berries of one kind (60%). Once it has eaten, it stays with 10% chance per stick round the fire, at most 50%. Three twig snaps mean someone ate. One you already have, in the party or at work, never comes again (owner, 0.10.1); with all five of a kind nobody comes and the bottom screen says so.

- **Loudness and light** (owner, 0.9.0): river and leaves at 60% of 0.8.0, leaves move 40% of the time, the night at 50% brightness except the flames (`BRIGHTNESS` in `kindle_view.gd`). Since 0.13.0 `sky.gd` sets the light for the hour.
- **Bushes:** grow back every 60 seconds ("an in-game minute"). 10% chance of a seed per harvest, of that bush's own kind (owner, 0.11.0). They grow back 10 times and are then gone; that last harvest always gives a seed (owner, 0.15.0). `KINDLE.bushes` are the ones still there. Old saves start counting from zero.
- **Buttons** (owner, 0.10.0), one thing each: A searches and does what is on offer, B builds, X cuts the tree next to you, Y opens the bag, Start the party, R1 the skills (0.13.0, our choice of button), L1 the Pokédex (owner, 0.16.0). Y, Start and R1 also close what they opened, B closes any overlay. `doings()` puts what you can't do yet last, so it never hides Search.
- **Cutting:** a grass Pokémon in the party, 5 seconds, 5 to 10 logs and 1.5 sticks for each log, rounded up (sticks: owner, 0.14.0). 1 log can be broken into 20 sticks at the bag or the table.
- **Trees grow back** (owner, 0.14.0) where nothing is built: `_regrow` in `farm.gd`, `built_over` decides. Our choices: after one day (`TREE_BACK`, 16 minutes), not within 70 units of you, and not on a road plan.
- **Planks:** 1 log and 4 stones make 4.
- **Placing** (`layout.gd`; owner, 0.15.0: players build the town themselves): everything you build is placed by hand and can be moved for free from `Move things`. `why_not` is the only place that decides whether something fits. What comes with a building (a door, the crate, the table and chest) has its own box. Old saves keep their town where it stood. 8 crop fields (owner, 0.16.0) and 9 berry plots at most; the code calls them `bed` and `hole`. `BIG` in `kindle.gd` is how much bigger the models are drawn (owner asked for bigger ones in 0.16.0; which and how much was our choice), and `box` in `layout.gd` grows along. Our choices: fields and plots free, and only with a farmhouse; the farmhouse needs Treecko or Chimchar.
- **Choosing a design** (owner, 0.15.0): while you place something, X shows its next design. A better house first shows its designs where it stands. `Change design` in the Build menu costs half of what the thing took (`design_cost` in `main.gd`). Our choices: rounded up; the bag, the crafting table, the crate and the beds took nothing, so changing them is free. `farm.looks` and `look` of a bed save it; `look_of` and `model_of` in `main.gd` say what to draw.
- **Drawn roads** (`draft.gd`; owner, 0.15.0): Design roads in the Build menu, with a finger on the top screen or A and the stick. Each stroke is its own road; X undoes, Y erases, B is done. The plan stays as a dashed line with the trees in the way ringed, until it is built (no trees left, a fire Pokémon) or cancelled with Cancel roadplan. The irrigation channel is drawn with the same tool, from the river or another channel. Since 0.16.0 (owner): every road is as wide as the main one (`ROAD_HALF`, 25% more than before), ends snap to other roads, channels, the ring and the river (`SNAP` in `draft.gd`), and R1 previews the plan as dirt, wood and stone.
- **Remove things** (owner, 0.16.0): `LAYOUT.removable` says what goes. Our choices: also flower beds and drawn roads; seeds and ripe harvests come back, and so do the sticks and logs of a channel's whole metres.
- **The fire** (owner, 0.16.0): a stick breaks every 5 minutes (`STICK_LASTS`), also while you sleep. The circle is 25% larger, and can be paved once the fire has a stone trimming (`WORKS` in `town.gd`). Our choices: 20 and 60 stones, and you walk on it as on a stone road.
- **Walking speed** (owner, 0.15.0): 0.75 on grass, 1.0 on dirt, 1.25 on wood, 1.5 on stone (`ground` in `kindle.gd`; 1.0 is `SPEED`). Only you, not the Pokémon. Starting and stopping scale along.
- **Wooden and stone roads** (owner, 0.14.0 and 0.15.0): laid on the road you stand on, the main road too, and one step at a time: dirt, wood, stone (owner, 0.16.0). Our choices: a whole road at once, 1 log for 20 units or 1 stone for 10 units; taking a road away gives its cover back, and the main road stays.
- **Torches** (owner, 0.13.0, replacing the ones per metre of road): make one for 5 sticks and 1 log, use it from the bag and point where it goes (owner, 0.16.0), also on a road; A picks it up again. Old saves get their torches back in the bag.
- **Growing** (owner, 0.13.0): berry trees grow in the tree holes from a seed alone, beds take wheat only. A water Pokémon waters each cycle. If nobody is near, a ripe bed is eaten with 60% chance, less with flowers. There is no scarecrow any more (owner, 0.15.0); old saves got 5 sticks and 2 planks back. Every cycle takes 2 minutes 30 (owner, 0.15.0), so farming doesn't become overpowered. A berry tree fruits again 5 times and is then gone; that last harvest always gives a seed. Our choices: a Combee makes a cycle a quarter shorter, as before; workers plant a tree again with its last seed.
- **Wheat** (owner, 0.12.0): wheat seeds go in a bed, not in a tree spot. A harvest always gives 1 seed back, and 2 with 10% chance (owner, 0.15.0). Our choice: a bed gives 4 wheat. The item `wheat` is the crop and `wheat_seed` the seed; before save version 3 `wheat` meant the seed.
- **Birdhouse** (`birds.gd`; owner, 0.12.0): birds in the party fly out from it and bring sticks and seeds. Our choices: 8 planks and 4 sticks, with Treecko or Chimchar; 15 seconds of rest and 30 seconds in the forest, about a minute a trip; 50% 1 to 3 sticks, 30% one seed of any kind, 20% nothing.
- **Book** (`book.gd`; owner, 0.15.0): lies by the fire until you pick it up and then stays in the bag. Its chances come from the rules files, so never type them in again. Our choice: old saves find it too.
- **Workers:** at the farmhouse. Grass Pokémon harvest into the crate and plant again, water Pokémon water. They leave the party while they work.
- **Irrigation:** drawn, 10 sticks and 5 logs for each metre started. It waters the beds beside it.
- **Skills** (`skills.gd`; owner, 0.13.0): harvesting, 1.5 x n^2.5 exp for level n, and mining, n^2, both to level 100. Each 10th level adds 5% chance of a double harvest, each other level takes 1% off the search time. A harvest 10 exp, seeds 25, a tree cut down 100, stones 10 for mining. What Pokémon do counts too. Our choices: any other find 5; stones count for mining only; the mining boosts mirror the harvesting ones.
- **Day and night** (`sky.gd`; owner, 0.13.0): an hour takes 40 seconds, so a day 16 minutes, and you wake up at 22:00 (our choices). `dark.gdshader` colours the picture from the `LIGHT` table. From 18:00 to 4:30 it is 25% darker than before (owner, 0.17.0).
- **Sun shadows** (`shadows.gd`; owner, 0.17.0): `SKY.sun` says where the sun puts them. Everything that stands is drawn flat in a 480 x 270 picture of its own (`cast.gdshader`), which lies over the ground once (`shade.gdshader`) and which the grass reads too. Trees are two MultiMeshes. At night that picture isn't drawn at all. Something new that stands needs its own shadow there.
- **Your own house** (`home.gd`; owner, 0.13.0): a tent of 40 sticks, then 60 planks, then 500 stones (the 500 is the owner's, the others ours). The bag by the fire gives way to a crafting table and a chest there. Sleeping skips to 07:00, or by day to 20:00.
- **The mountain** (`mine.gd`; owner, 0.13.0) covers the top of the map. Aipom and Chimchar mine (the three apes of generation 5 still do in an old save), each for itself, 1 minute a try with the chances of the river. The stones go into a crate beside the rock face (owner, 0.14.0), and A takes them all out. Mining goes on after the cave is open, and `mine.strikes` keeps counting the finds: the owner may use that number later. After 100 finds together the wall cracks; touching the crack plays the cave cutscene (`cave.gd`, `cave_view.gd`), which sets Dungeons unlocked. The cave is then the way in to the Mossy Cave.
- **Mossy Cave** (`dungeon.gd` rules, `dungeon_view.gd` top, `delve_view.gd` bottom; owner, 0.17.0, in place of the test dungeon): one Pokémon goes in, you stay behind. A square without corridors, in real time. Grass and bug Pokémon come from all sides; after 50 the stairs open, 10 more on each floor. Exp for stage 1, 2, 3 and legendaries: 10, 25, 50, 500. Coins: 0 to 10, 0 or 10 to 25, 0 or 25 to 50. Beedrill is the boss on floor 4, drawn twice as big; it leaves a chest, which cannot be opened yet, and perhaps a Mossy Egg. Stats, types and attacks are the real ones from `facts.gd`, made by `tools/get_facts.gd` from PokeAPI; `facts_license.txt` must stay with the game. Our choices: it attacks by itself and you steer; A is a burst every 7 seconds; the boss comes after the 80 of floor 4, level 28; the egg has a 30% chance; you keep everything when you fall or go home. `horde_balance` in the tests plays it with a simple player: from level 1 it takes two or three visits to win, 3 to 6 minutes each. Those players always go in with full health and eight berries.
- **New save** (owner, 0.16.0): "Wake up" always starts one, also with the same name. Our choices: the old save stays until you have entered a name, and is then put aside as `amnesia_before.json`.
- **Wild visitors** (`wild.gd`; owner, 0.13.0), checked every 15 seconds. 5%: Caterpie, Weedle, Ledyba or Wurmple while berry trees grow; Meowth, Happiny, Aipom or Spinda while crops grow; Geodude, Onix, Gligar or Nosepass once the dungeons are unlocked. Combee: 1% for each flower bed, 10% at most (owner, 0.16.0). Our choices: they walk about for 75 seconds, you feed them any berry or wheat, and they stay by the sticks round the fire, like a visitor at the bowl.

- **Notice board** (`board.gd`, built through `town.gd`; owner, 0.14.0): every morning two or three Pokémon that live with you, at work or not, ask for something. They only ask for what you can have by then, and for a torch only where it is dark. Each pays in seeds or experience and gives that Pokémon a heart. Our choices: 6 planks and 4 sticks; new notes at 07:00 replace the old ones; half pay 2 seeds, half 60 harvesting or 40 mining exp, twice that for a meal; 5 hearts at most, each 5% faster at work (`BOARD.pace`, for the farm, the mine and the birds).
- **Cooking pot** (`town.gd`, the meals in `camp.gd`; owner, 0.14.0): 15 stones and 6 sticks, 6 seconds a meal. Forest Stew (3 of each berry) goes in a bowl and brings Dratini, Togepi, Larvitar, Ralts or Riolu. Berry Bread (6 wheat, 2 Oran) makes everyone at work 1.5 times as fast for a day. Trail Bundle (2 wheat, 2 Cheri, 2 Lum) heals your Pokémon in the dungeon completely, and Pokémon may ask for one on the board. The recipes, the Pokémon and the numbers are our choices.
- **Cooking station** (`town.gd`; owner, 0.16.0): the pot, upgraded. It has its own chest (`pantry`) and one fire Pokémon, which cooks the chosen meal as often as you asked. The meals land in the same chest. It takes half the time of the pot, 3 seconds a meal (owner, 0.17.0), also when you cook by hand there. Our choices: 30 stones and 12 planks, 50 at most.
- **Pokédex** (`dex.gd`, `dex_art.gd`; owner, 0.16.0): lies in the cave, found at the end of the cave cutscene; `mine.open` is what says you have it. It lists everyone that lives in this game, with the sprites of PokeWalkGotchi, and `0.png` with a hint for who you don't have. A new Pokémon needs to be in the lists of `lure.gd`, `wild.gd` or `nursery.gd` and in `NAMES` of `lure.gd`; then run `tools/get_facts.gd`.
- **Levels** (`growth.gd`; owner, 0.17.0): every Pokémon starts at level 1, and level n takes n x n exp. Our choices: at most 100; health stays as it was after a dungeon and comes back in a day by itself, in a nursery bed in 2 hours; below 20% it can't go in.
- **PokéCoins and Meowth's Market** (`market.gd`; owner, 0.17.0): upgrades for HP, damage, defense, HP regeneration, experience, coins and rare items, for every Pokémon in a dungeon. The owner named both "Experience" and "Experience earned"; we made one of them. Our choices: 12 planks and 10 sticks, ten steps each, 50 coins for the first and 50 more for each next one.
- **Nursery** (`nursery.gd`; owner, 0.17.0): needs Happiny. Two straw beds and a desk. Building it gives everyone a heart. An egg takes a day, half with a fire Pokémon. Our choices: 20 planks and 6 wheat; who joins later gets its first heart too; below half health they go to bed by themselves; three eggs at once; 2% of the searches find an egg, River Egg or Forest Egg; an egg never holds one you have, and gives 100 coins when you have them all.

Our own choices for the farm: farmhouse 24 planks; a bed gives 4 wheat, a tree 8 berries; a tree fruits again after one cycle; 4 workers; each flower bed +5% growth and 3 points less chance of being eaten, for the first 10 (more may be planted since 0.16.0, owner; three models).

Our own choices where the owner said nothing: 3 berries per bush; no limit on the party; walking stops a search; more sticks also make the firelight reach further.
## Look

Night forest in blue-greens, with ember orange as the only warm colour, so light always means safety. Flat, layered shapes drawn in code. The player is bare-headed with a torn brown blanket and a rust-red scarf. Font: Grenze (OFL). Colours: `#091211` night, `#1d3a38` mist, `#ff8f45` ember, `#efe3cc` bone.

## The Godot project

- `game/main.gd` holds the state and input. `top_view.gd` and `bottom_view.gd` draw the two screens from it.
- `game/story.gd`, `name_entry.gd`, `kindle.gd` (land and walking), `camp.gd` (items, searching, crafting), `farm.gd` (roads, farm, workers), `lure.gd` (wild Pokémon at the bowl) `skills.gd`, `sky.gd`, `home.gd`, `mine.gd`, `wild.gd`, `town.gd`, `board.gd`, `layout.gd` (what fits where, moving), `draft.gd` (drawing roads and channels), `book.gd`, `cave.gd` (a `story.gd` with other scenes) and `menu.gd` (overlays) are rules without drawing code. `land_art.gd` draws the mountain, the houses, the table and the chest. All chances and timers are constants at the top of those files. `tests/run_tests.gd` covers them.
- `sprites/` has the 96 x 96 Pokémon sprites: `25.png` by national number (1 to 493), `25_shiny.png` for the shiny, `0.png` for unknown. The Pokédex shows them. Set `texture_filter` to nearest when drawing them.
- **Pokémon walking around in the overworld use the PMD sprites** (owner's rule). `pmd/` has Idle, Walk and, where it exists, Eat for 975 Pokémon, from PMD SpriteCollab. `game/walker.gd` plays them for any number. `tools/add_pmd.gd` refills `pmd/` from a SpriteCollab download, for more animations or forms. Non-commercial use only, and `pmd/CREDITS.txt` must stay with the game.
- **Walks follow distance, not the clock.** The rules in `kindle.gd` and `friend.gd` own all movement; animation only follows it. `trainer.gd` does it for the trainer in the overworld, `walker.gd` for Pokémon (24 sprite pixels per cycle, one PMD tile). `tests/run_tests.gd` fails if planted feet slide.
- `game/trainer.gd` draws the overworld trainer in code: front, back and side views, inked outlines, about 2.6 heads tall (owner's wish: like the Black 2 and White 2 overworld people, but a little taller and detailed, not pixelated). `tools/trainer_sheet.gd` saves it as `art/trainer_sheet.png`. The title (owner, 0.10.1) shows this trainer sitting by the fire across from Eevee. The cutscene uses the same trainer since 0.12.0: `TRAINER.act` draws the poses in `POSES`, and `hands.gd` draws the hands with the same skin, sleeve and ink. `COLD` in both files is the light before the fire.
- Don't put work inside `assert`: release builds drop it, and the PC tests won't notice.
- `art/` holds what the owner supplied and nothing uses yet: `b2w2_environment/` (Black 2 and White 2 overworld textures) and `icons/swsh_pokemon_icons.png` (Sword and Shield menu icons).
- **Logo and icons:** `tools/make_art.gd` draws `game/logo.png` (on the title), `icon.png` and the two layers of the Android icon. Change the script, not the pictures. `screenshots/hero.png` is the owner's title picture, the banner of the README. A new icon needs a new APK.
- The package ID stays `io.github.crazybio.hollowkin`. Changing it would make a separate app and leave the save behind.
- `game/pen.gd` draws canvas-style shapes into one mesh with soft edges. Godot's Compatibility renderer has no 2D anti-aliasing of its own. `sheet.gd` is one layer: still layers are drawn once, live ones every frame, so keep live ones small.
- `game/friend.gd` is the befriending, as phases without drawing code. `kindle_view.gd` draws it. The save lists befriended Pokémon by number in `friends`.
- `kindle_view.gd` draws the world, `camp_view.gd` the bottom screen there. Grass is MultiMesh strips sorted by depth, with the wind in `grass.gdshader`; tufts bend away from your feet. `tree.gdshader` sways the crowns. `water.gdshader` repeats `river_x` from `kindle.gd`: change both together.
- `farm_view.gd` draws the farm. Each tuft of grass in the way of a road or bed is found when the grass is sown and shrunk to nothing when that thing is made.
- **Torchlight** is one small picture of the land that `dark.gdshader` reads once, so the number of torches costs nothing. `torch.gdshader` moves the flames.
- **Never redraw everything for a small change.** `farm_view.gd` keeps what each part looked like and redraws only what differs; `ART.stamp` and the map use finished meshes; letters, icons and sprites are made ready while the picture is still dark (`_warm_up`, `WALKER.prepare`); the save is written on another thread (`keep`, and `finish_saving` to wait for it). In the hollow the bottom screen only draws when `camp_view.gd` calls `request_redraw`: call it there for anything new that moves. `android_display.gd` still hands the picture to the second display every frame: that hand-over waits for the display, and doing it only sometimes made every fourth frame 34 ms on the Thor.
- **Keep walking smooth:** `even_time.gd` moves everything by whole screen refreshes, from the clock that `main.gd` reads itself (Godot's delta sometimes said 33 ms for a 17 ms frame on the Thor); turning costs no speed (0.11.0), brushing past a trunk makes up sideways for what it loses (`_past` in `kindle.gd`), and the camera follows on a spring that never overshoots (`follow` in `kindle_view.gd`). Before that the camera was tied to you, so every turn and every trunk jerked the whole picture, worst on diagonals; **no key, button or stick event may get past `_input` in `main.gd`**: Godot answers every direction by searching all nodes for a control to focus, which froze the Thor for 300 ms at each press (the cause of the stutter on turns; `Input.action_press` in a test does not show it, only real events do); the river shader is made ready behind the fade (it took the Thor 70 ms at first sight, so do the same for any new shader); parts of the trainer that never change shape are drawn once and stamped (`pen.stamp`), only grass near the screen is switched on, and the bottom screen redraws 20 times a second. `game/bench.gd` walks by itself and prints slow frames, and with `play` does everything there is to do in a finished hollow, with `intro` plays the cutscene, and with `watch` only writes down slow or jerky frames while someone plays: how to start it is at the top of that file. It uses its own save.
- `rand.gd` gives the same numbers as the concept, so the order of random calls decides where trees and leaves land.
- `addons/dual_screen/screens.gd` has one change of ours (and `android_display.gd` the one above): the shape of Android's main display decides whether it is the top screen.
- The save is `user://amnesia.json`. The old prototype's `save.json` is left alone.

    godot --headless --path . --import
    godot --headless --path . -s tests/run_tests.gd
    godot --path . res://tests/tour.tscn -- --screens=single --shots=DIR

The tests take part names after `--` (such as `-- luring overlays`) and the play-through takes `--part=opening`, `world`, `farm`, `home`, `town`, `walk`, `speed` or `readme`, so parts can run side by side. The last one plays the game with real input and saves pictures. On a PC the game opens two windows; `-- --screens=single` stacks them in one.

`.github/workflows/test-apk.yml` tests and builds an APK as a download on the run's page. It publishes nothing. It has not run yet.

## Running the concept

    python concept/opening/build.py

Then open `concept/opening/index.html` in a browser. Edit `src.html`, never `index.html`: it is generated and not in git.

## The target device

- Top screen 1920 x 1080 at 120 Hz, bottom touch screen 1240 x 1080 at 60 Hz, Android 13, arm64.
- Base sizes that worked: 640 x 360 on top and 412 x 360 below, drawn at 3x.
- Measured on the owner's Thor: Android's main display (id 0) is the top screen, and the bottom one is display 4, a presentation display. The top panel was in its 60 Hz mode during the test, so 120 is untested.
- Building the APK on Windows: use a short path. Godot's Android template (`android/build/dataLib/build.gradle`) doesn't name a build-tools version, so Gradle asks for 35.0.0. Either install that or add `buildToolsVersion = versions.buildTools` under `compileSdk` there.

## Worth reusing from `prototype-1`

Read a file with `git show prototype-1:path`.

- `addons/dual_screen`: MIT add-on by P1tayaa for the second screen. Godot's Compatibility renderer. Now in this project and working on a real Thor.
- `shell/boot.gd`, `shell/packs.gd`: the updater. It downloads a content pack at launch, checks its SHA-256, mounts it before game scripts load, and rolls back a version that crashed. Good, corrupted, broken and offline cases were tested on desktop.
- `.github/workflows/build.yml`: tests, builds the APK when `shell` in `build_info.json` goes up, and publishes content packs. Run #4 succeeded.
- `game/hollow.gd`: turn-based dungeon rules with no drawing code, covered by `tests/run_tests.gd`.
- `game/save.gd`: versioned save with a backup file.

Things to know:

- Avoid `class_name` in game scripts that arrive in content packs. Use `preload`.
- Files in `shell/`, autoloads and project settings only change with a new APK.
- `signing/test.keystore` has a public password (in the workflow). Fine for private testing. Before sharing the game, the owner needs a private key in GitHub secrets. Changing keys means uninstalling, which deletes saves.

## Ask the owner first

- Releases `app-v0.1.0` and `content` belong to the old prototype. The owner has not yet said whether to delete them. If a new app reuses `releases/download/content/manifest.json`, its content number must be above 4 or updates are ignored.
