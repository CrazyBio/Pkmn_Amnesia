extends "res://game/story.gd"
## The script of the moment the rock face comes down, and of what you find in the cave behind it. No drawing.

const CAVE := [
	{"key": "touch", "length": 5.5, "lines": [[0.8, "The crack is cold. Air moves behind it."]]},
	{"key": "crumble", "length": 7.0, "lines": [[0.7, "The mountain groans."], [3.4, "Then the wall comes down."]]},
	{"key": "deep", "length": 14.5, "lines": [[1.2, "Dust settles. Cold air rolls out of the dark."], [5.6, "A cave. It goes down, deep under the mountain."], [10.2, "Something red blinks between the stones."]]},
	{"key": "dex", "length": 14.5, "lines": [[1.0, "You wipe off the dust. It is warm."], [4.8, "A Pokédex. Someone lost it here, long ago."], [9.6, "Pokédex found. Dungeons unlocked."]]},
]
const BLINKS_AT := 9.4 # seconds into "deep"
const OPENS_AT := 4.2 # seconds into "dex"
const FALLS_AT := 3.2 # seconds into "crumble"


func _init() -> void:
	scenes = CAVE


func over() -> bool:
	return index == scenes.size() - 1 and t >= scenes[index].length


## Jumps on, and out of the last scene when there are no lines left.
func next_line() -> void:
	var was := [index, t]
	super.next_line()
	if [index, t] == was:
		t = scenes[index].length


func blackout() -> float:
	match key():
		"touch":
			return clampf(1 - t / 0.5, 0, 1)
		"crumble":
			return clampf(1 - (scenes[index].length - t) / 0.5, 0, 1)
	return clampf(maxf(1 - t / (1.2 if key() == "deep" else 0.6), 1 - (scenes[index].length - t) / (0.5 if key() == "deep" else 0.8)), 0, 1)


## How hard the ground shakes, 0 to 1.
func shaking() -> float:
	match key():
		"touch":
			return 0.12 * smoothstep(3.5, 5.0, t)
		"crumble":
			return lerpf(0.25, 1.0, smoothstep(0.5, FALLS_AT, t)) * (1 - smoothstep(FALLS_AT + 0.8, 6.2, t))
	return 0.0


## How much of the wall has fallen, 0 to 1.
func fallen() -> float:
	match key():
		"touch":
			return 0.0
		"crumble":
			return clampf((t - FALLS_AT) / 1.5, 0, 1)
	return 1.0
