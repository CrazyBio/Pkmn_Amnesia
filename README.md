# Hollowkin

An original creature-befriending dungeon crawler for the AYN Thor and other dual-screen Android handhelds, made in Godot 4.7.1.

You are the Keeper. Go down into a shifting Hollow, befriend the Kin who live there and get home before your lantern goes out. Everything moves when you do.

**Status: early prototype.** One Hollow with three random floors, three Kin, a camp with a team picker, and saving. There is no overworld, base building, breeding or sound yet. The second screen has not been tested on a real Thor.

## Install and update

1. Install `hollowkin.apk` from the latest app release, or add this repository to [Obtainium](https://github.com/ImranR98/Obtainium) and install it there.
2. Start the game while online. It checks for new content, verifies it and loads it. Press B to skip.

The repository must be **public** for both kinds of update to work.

| Change | How it reaches the Thor |
|---|---|
| Creatures, maps, rules, art, balance | The game downloads it at launch |
| Godot version, Android plugin, permissions, anything in `shell/` | A new APK, through Obtainium |

If a content update fails to start, the next launch goes back to the previous version. Saves are stored separately.

## Controls

| Button | In the Hollow | At camp |
|---|---|---|
| D-pad or left stick | Move | Choose a Kin |
| A | Attack, or go deeper on the stairs | Enter the Hollow |
| B | Wait a turn | |
| X | Use the selected Kin's skill | Add to or remove from the team |
| Y | Offer or eat a berry, or go home on the stairs | |
| L1 / R1 | Select a Kin | |
| Select | Swap the two screens | |

On the touch screen, tap the map to walk there, or tap a Kin to use its skill.

On a keyboard: WASD or arrows, J (A), K (B), L (X), I (Y), U/O (L1/R1), Q (Select).

## Befriending

| Kin | How | Skill |
|---|---|---|
| Tufflo | Face it and offer a berry | Woolguard: halves damage to the team |
| Skerrit | Beat it before it hurts anyone | Slate Skim: hits the nearest foe hard |
| Ummel | Stand beside it for 3 turns | Hush Chime: freezes nearby foes |

Husks can't be befriended.

## Project layout

| Path | Contents |
|---|---|
| `game/hollow.gd` | All dungeon rules, with no drawing |
| `game/species.gd` | Creature stats and skills |
| `game/creature_art.gd` | Creature drawings, in code |
| `game/main.gd`, `top_view.gd`, `bottom_view.gd` | Input and the two screens |
| `shell/` | Startup and updater |
| `tests/` | Rule, save and updater tests, plus a screenshot tour |

## Develop

Open the folder in Godot 4.7.1 and press Play. Two windows open, one for each screen.

    godot --headless --path . --import
    godot --headless --path . -s tests/run_tests.gd

Every push to `main` runs the tests and publishes a content update. To publish a new APK as well, raise `shell` in `build_info.json`. Players on the old APK stop getting content updates until they install the new one.

### Signing

Android only installs an update signed with the same key as the installed app. Until you set your own, builds use `signing/test.keystore`, whose password is public, so anyone could sign an APK that Android accepts as an update. That is fine for private testing, not for sharing the game.

Before sharing it, create your own key, keep a backup, and add two repository secrets: `KEYSTORE_BASE64` (the keystore file in base64) and `KEYSTORE_PASSWORD`. The key alias must be `hollowkin`, with the same password for the key and the keystore. Changing the key means uninstalling the game once, which deletes the save.

## Credits

- [godot-dual-screen](https://github.com/P1tayaa/godot-dual-screen) by P1tayaa, MIT (`addons/dual_screen/LICENSE`)
- [Gabarito](https://github.com/naipefoundry/gabarito) font, SIL Open Font License (`fonts/OFL.txt`)
