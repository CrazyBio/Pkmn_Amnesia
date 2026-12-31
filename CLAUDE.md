# Hollowkin: Amnesia

An original creature-befriending game for the AYN Thor, a dual-screen Android handheld. The owner is GitHub user CrazyBio. This file is the handoff from the chat where the project began.

## Where things stand

- `main` holds a browser concept of the opening (`concept/opening/`). **There is no Godot project on `main` yet.**
- `prototype-1` holds an earlier Godot 4.7.1 dungeon prototype. The owner chose to start over, so treat it as a parts shelf, not as the base.
- **Next task:** rebuild the opening in Godot for the Thor: cutscene, name entry, then a walkable Kindle Hollow. After that, the first Kin that steps out of the dark.

## Fixed decisions

- **Original game.** Own name, creatures, art, places and text. Don't use Pokémon names, characters, art or places, or close copies of them.
- Title: Hollowkin: Amnesia. Creatures: Kin. Home base: Kindle Hollow. Dungeons: Hollows.
- Genre mix: story progression through regions, turn-based grid dungeons with random floors, and light base building for breeding, stat training and resources.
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

A round clearing with the campfire in the centre and six paths. The reach of the firelight is the progress meter: a bigger fire makes more of the clearing usable. It has three stages: First night, Settled, Thriving.

| Place | Direction | Purpose |
|---|---|---|
| Campfire | centre | rest, save, push back the dark |
| Root door | north | entrance to the Hollows |
| Black stream | east | gathering, shy Kin |
| Leaning stones | southeast | stat training |
| Fogged road | south | the wider world, opens as memories return |
| Nest roots | southwest | breeding and eggs |
| Fallen giant | west | storage and crafting |

The text for each place at each stage is in the `SP` array in `concept/opening/src.html`. Positions there use a 1000 x 780 map.

## Look

Night forest in blue-greens, with ember orange as the only warm colour, so light always means safety. Flat, layered shapes drawn in code. The player is bare-headed with a torn brown blanket and a rust-red scarf. Font: Grenze (OFL). Colours: `#091211` night, `#1d3a38` mist, `#ff8f45` ember, `#efe3cc` bone.

## Running the concept

    python concept/opening/build.py

Then open `concept/opening/index.html` in a browser. Edit `src.html`, never `index.html`: it is generated and not in git.

## The target device

- Top screen 1920 x 1080 at 120 Hz, bottom touch screen 1240 x 1080 at 60 Hz, Android 13, arm64.
- Base sizes that worked: 640 x 360 on top and 412 x 360 below, drawn at 3x.

## Worth reusing from `prototype-1`

Read a file with `git show prototype-1:path`.

- `addons/dual_screen`: MIT add-on by P1tayaa for the second screen. Godot's Compatibility renderer. **Never tested on a real Thor**, the biggest technical risk, so test it early.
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
- Which Kin comes first, and how it is befriended.
