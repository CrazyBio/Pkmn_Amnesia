extends Node
## Wind, fire crackle, the river, leaves, twigs, stone strikes and one soft bell, all made in code.

const RATE := 22050
const KINDLE := preload("res://game/kindle.gd")
const RIVER_LOUD := 0.36 # both 60% of what they were in 0.8.0, on the owner's wish
const LEAVES_LOUD := 0.3
const RUSTLING := 0.4 # the part of the time that the leaves move
const RIVER_HEARD := 430.0 # from this far off the water
const STRIKES := [1.4, 3.8, 6.4]

var _wind: AudioStreamPlayer
var _fire: AudioStreamPlayer
var _bell: AudioStreamPlayer
var _strike: AudioStreamPlayer
var _pops: Array[AudioStreamPlayer] = []
var _river: AudioStreamPlayer
var _leaves: AudioStreamPlayer
var _rumble: AudioStreamPlayer # the mountain
var _twigs: Array[AudioStreamPlayer] = []
var _snaps: Array[float] = [] # seconds until each one
var _struck := -1
var _rustle_left := 0.0 # above 0 while the leaves move, below 0 while they are still


func _ready() -> void:
	var noise := PackedFloat32Array()
	noise.resize(RATE * 3)
	var level := 0.0
	for i in noise.size():
		level = level * 0.97 + randf_range(-1, 1) * 0.03
		noise[i] = level * 5
	_wind = _player(_wav(_filter(noise, 420, 1.0, true), true))
	_fire = _player(_wav(_filter(noise, 900, 1.12, false), true))
	_bell = _player(_wav(_tones([[392, 2.4, 0.12, 0.0], [587, 2.4, 0.12, 0.17], [784, 2.4, 0.12, 0.34]], 2.8)))
	_strike = _player(_wav(_tones([[2300, 0.09, 0.3, 0.0], [3400, 0.05, 0.18, 0.0]], 0.1)))
	for i in 4:
		_pops.append(_player(_wav(_tones([[900 + i * 520, 0.03, 0.09, 0.0]], 0.04))))
	var hiss := PackedFloat32Array()
	hiss.resize(RATE * 4)
	for i in hiss.size():
		hiss[i] = randf_range(-1, 1)
	_river = _player(_wav(_gurgle(hiss), true))
	_rumble = _player(_wav(_filter(noise, 75, 0.8, true), true))
	_leaves = _player(_wav(_rustle(hiss), true))
	for i in 3:
		_twigs.append(_player(_wav(_twig(1500 + i * 420))))
	for loop: AudioStreamPlayer in [_wind, _fire, _river, _leaves, _rumble]:
		loop.volume_linear = 0
		loop.play()


func bell() -> void:
	_bell.play()


## Twigs breaking underfoot, one or a few in a row.
func snap(times := 1) -> void:
	var wait := 0.0
	for i in times:
		_snaps.append(wait)
		wait += randf_range(0.22, 0.5)


## 1 at the water, fading to nothing on the way back to the fire.
static func river_level(at: Vector2) -> float:
	return pow(clampf(1 - KINDLE.river_gap(at) / RIVER_HEARD, 0, 1), 1.7)


## The leaves rustle for a few seconds, then are still for longer.
func leaves_move(delta: float) -> bool:
	var before := _rustle_left
	_rustle_left = move_toward(_rustle_left, 0, delta)
	if _rustle_left == 0:
		var spell := randf_range(2, 4.5)
		_rustle_left = -spell * (1 - RUSTLING) / RUSTLING if before > 0 else spell
	return _rustle_left > 0


func _outside(game: Node, ease_by: float) -> void:
	var out: bool = game.state in [game.Mode.HOLLOW, game.Mode.CAVE]
	_rumble.volume_linear = lerpf(_rumble.volume_linear, game.cave.shaking() * 1.3 if game.state == game.Mode.CAVE else 0.0, minf(ease_by * 5, 1))
	var gust := 0.7 + 0.3 * sin(game.now * 1.25)
	_river.volume_linear = lerpf(_river.volume_linear, river_level(game.hollow.at) * RIVER_LOUD if out else 0.0, ease_by)
	_leaves.volume_linear = lerpf(_leaves.volume_linear, KINDLE.depth(game.hollow.at) * gust * LEAVES_LOUD if out and leaves_move(get_process_delta_time()) else 0.0, ease_by)
	for i in range(_snaps.size() - 1, -1, -1):
		_snaps[i] -= get_process_delta_time()
		if _snaps[i] <= 0:
			_snaps.remove_at(i)
			var twig: AudioStreamPlayer = _twigs.pick_random()
			twig.pitch_scale = randf_range(0.85, 1.15)
			twig.volume_linear = 0.7
			twig.play()


func step(game: Node) -> void:
	var playing: bool = game.state == game.Mode.PLAY
	var key: String = game.story.key()
	var quiet: bool = game.state in [game.Mode.TITLE, game.Mode.CHECK, game.Mode.DUNGEON, game.Mode.EVOLVE]
	var lit: bool = not playing or key in ["warm", "recall"] or (key == "spark" and game.story.t > 6.6)
	var ease_by := 1 - exp(-get_process_delta_time() * 1.8)
	_outside(game, ease_by)
	_wind.volume_linear = lerpf(_wind.volume_linear, 0.0 if quiet else (0.11 if lit else 0.3), ease_by)
	var near := 1.0
	if game.state in [game.Mode.HOLLOW, game.Mode.CAVE]: # the fire fades behind you
		near = pow(clampf(1 - game.hollow.at.distance_to(KINDLE.CENTRE) / 420, 0, 1), 1.5)
	_fire.volume_linear = lerpf(_fire.volume_linear, 0.17 * near if lit and not quiet else 0.0, ease_by)
	if lit and not quiet and randf() < get_process_delta_time() * 5.4 * near:
		_pops.pick_random().play()
	if not playing or key != "spark":
		_struck = -1
		return
	for i in 3:
		if i > _struck and game.story.t > STRIKES[i]:
			_struck = i
			if game.story.t < STRIKES[i] + 0.3:
				_strike.play()


func _player(stream: AudioStream) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.stream = stream
	add_child(player)
	return player


## Low rushing water with bubbles on top. Everything repeats within the loop, so there is no seam.
func _gurgle(hiss: PackedFloat32Array) -> PackedFloat32Array:
	var low := _filter(hiss, 480, 0.7, true)
	var high := _filter(hiss, 1900, 1.4, true)
	var length := float(hiss.size())
	for i in low.size():
		var k := i / length * TAU
		low[i] = low[i] * (0.75 + 0.15 * sin(k * 3)) + high[i] * (0.22 + 0.16 * sin(k * 13) * sin(k * 5 + 1))
	return low


## Leaves: dry, high and in waves.
func _rustle(hiss: PackedFloat32Array) -> PackedFloat32Array:
	var dry := _filter(hiss, 4200, 0.8, true)
	var length := float(hiss.size())
	for i in dry.size():
		var k := i / length * TAU
		dry[i] *= 0.4 + 0.25 * sin(k * 2) + 0.2 * sin(k * 7 + 2) * sin(k * 17)
	return dry


## Two cracks close together.
func _twig(hz: float) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(int(RATE * 0.13))
	for crack: Array in [[0.0, 0.9], [0.028, 0.5]]:
		for i in range(int(crack[0] * RATE), out.size()):
			var s := float(i) / RATE - float(crack[0])
			out[i] += crack[1] * (randf_range(-1, 1) * exp(-s * 160) * 0.8 + sin(TAU * hz * s) * exp(-s * 110) * 0.45)
	return out


## [[pitch, length, loudness, start], ...] fading out.
func _tones(notes: Array, length: float) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(int(length * RATE))
	for n: Array in notes:
		var from := int(n[3] * RATE)
		for i in mini(int(n[1] * RATE), out.size() - from):
			var s := float(i) / RATE
			out[from + i] += sin(TAU * n[0] * s) * n[2] * pow(0.0001 / n[2], s / n[1])
	return out


## Second-order band-pass or high-pass filter.
func _filter(input: PackedFloat32Array, hz: float, q: float, band: bool) -> PackedFloat32Array:
	var w := TAU * hz / RATE
	var a := sin(w) / (2 * q)
	var b0 := (a if band else (1 + cos(w)) / 2) / (1 + a)
	var b1 := (0.0 if band else -(1 + cos(w))) / (1 + a)
	var b2 := -b0 if band else b0
	var a1 := -2 * cos(w) / (1 + a)
	var a2 := (1 - a) / (1 + a)
	var out := PackedFloat32Array()
	out.resize(input.size())
	var x1 := 0.0
	var x2 := 0.0
	var y1 := 0.0
	var y2 := 0.0
	for i in input.size():
		var x := input[i]
		var y := b0 * x + b1 * x1 + b2 * x2 - a1 * y1 - a2 * y2
		x2 = x1
		x1 = x
		y2 = y1
		y1 = y
		out[i] = y
	return out


func _wav(samples: PackedFloat32Array, looped := false) -> AudioStreamWAV:
	var bytes := PackedByteArray()
	bytes.resize(samples.size() * 2)
	for i in samples.size():
		bytes.encode_s16(i * 2, int(clampf(samples[i], -1, 1) * 32767))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = RATE
	wav.data = bytes
	if looped:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_end = samples.size()
	return wav
