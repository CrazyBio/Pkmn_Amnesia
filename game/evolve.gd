extends RefCounted
## The evolution at the shrine as a timeline, without drawing: the Memory Stone rises, the memories stream in, the Pokémon
## turns to light, changes faster and faster between what it was and what it will be, and there it is.

const RISES := 0.7 # the stone leaves its place
const STREAMS := 2.2 # memories come from all sides
const CHANGES := 3.9 # only light is left of it
const BURST := 8.0
const CLEAR := 1.0 # seconds after that until you see it well
const ENDS := 15.0 # it goes on by itself
const FADE := 0.5

var was := 0 # the two forms
var becomes := 0
var old_name := ""
var new_name := ""
var old_stats: Array = []
var new_stats: Array = []
var level := 1
var t := 0.0
var leaves := -1.0 # seconds since the end began, or -1


func step(delta: float) -> void:
	t += delta
	if t >= ENDS and leaves < 0:
		leaves = 0.0
	elif leaves >= 0:
		leaves += delta


## A button: first to the moment itself, then home.
func next() -> void:
	if t < BURST:
		t = BURST
	elif t > BURST + CLEAR and leaves < 0:
		leaves = 0.0


func over() -> bool:
	return leaves > FADE


func blackout() -> float:
	return clampf(leaves / FADE, 0, 1) if leaves >= 0 else 1 - smoothstep(0.0, 0.6, t)


## How far it has come between two moments, 0 to 1.
func part(from: float, to: float) -> float:
	return smoothstep(from, to, t)


## How often it changed so far: slowly at first, a blur at the end.
func flips() -> int:
	var x := clampf((t - CHANGES) / (BURST - CHANGES), 0, 1)
	return int((BURST - CHANGES) * (1.3 * x + 15 * x * x * x / 3))


func shows_new() -> bool:
	return t >= BURST or t >= CHANGES and flips() % 2 == 1


## How much of it is light.
func white() -> float:
	return 1 - smoothstep(BURST + 0.15, BURST + CLEAR, t) if t >= BURST else smoothstep(STREAMS, CHANGES, t)


func flash() -> float:
	return clampf(1 - (t - BURST) / 0.7, 0, 1) if t >= BURST else 0.0


func words() -> String:
	if t < STREAMS:
		return "The Memory Stone wakes up..."
	if t < CHANGES + 0.6:
		return "%s remembers what it can become." % old_name
	if t < BURST:
		return "..."
	return "%s evolved into %s!" % [old_name, new_name]
