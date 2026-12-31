extends RefCounted
## The cutscene's script: which scene is on, how far in, and which line shows. No drawing.

const SCENES := [
	{"key": "wake", "length": 9.0, "lines": [[0.8, "Cold ground. Wet leaves."], [4.8, "How long have you been lying here?"]]},
	{"key": "rise", "length": 10.0, "lines": [[1.2, "You don't know these trees."], [5.4, "You call out. Nothing answers."]]},
	{"key": "wood", "length": 14.0, "lines": [[0.8, "It's getting colder. You need a fire."], [7.6, "Your hands remember what to do."]]},
	{"key": "spark", "length": 11.0, "lines": [[1.0, "Once."], [3.4, "Again."], [6.6, "There."]]},
	{"key": "warm", "length": 11.0, "lines": [[1.0, "Warmth creeps back into your fingers."], [5.8, "Somewhere in the dark, something sees the light."]]},
	{"key": "recall", "length": 1e9, "lines": [[1.0, "You start to remember..."], [4.4, "Your name is..."]]},
]
const LAST := 5
const NAME_AT := 5.6 # seconds into "recall" before the keyboard opens

var scenes: Array = SCENES # cave.gd puts its own here
var index := 0
var t := 0.0


func key() -> String:
	return scenes[index].key


func step(delta: float) -> void:
	t += delta
	if index < scenes.size() - 1 and t >= scenes[index].length:
		index += 1
		t = 0.0


## Jumps to the next line, or to the next scene when this one has no lines left.
func next_line() -> void:
	for line: Array in scenes[index].lines:
		if line[0] > t:
			t = line[0]
			return
	if index < scenes.size() - 1:
		index += 1
		t = 0.0


func skip_to_name() -> void:
	index = LAST
	t = 4.4


func wants_name() -> bool:
	return index == LAST and t > NAME_AT


func caption() -> String:
	var lines: Array = scenes[index].lines
	for i in lines.size():
		var end: float = lines[i + 1][0] if i + 1 < lines.size() else scenes[index].length
		if t >= lines[i][0] and t < end - 0.45:
			return lines[i][1]
	return ""


## How black the screens are while scenes change, 0 to 1. The fire scenes run into each other without a cut.
func blackout() -> float:
	if key() in ["warm", "recall"]:
		return 0.0
	var left: float = scenes[index].length - t
	var fade_out := 1.0 - left / 0.5 if left < 0.5 and key() != "spark" else 0.0
	return clampf(maxf(1.0 - t / 0.6, fade_out), 0.0, 1.0)
