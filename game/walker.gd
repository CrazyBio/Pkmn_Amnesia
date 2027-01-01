extends Sprite2D
## A Pokémon in the overworld, drawn with its PMD sheets from pmd/. Its feet are at this node's position.
## A sheet has one row per direction (or a single row) and one column per frame. Durations are in 60ths of a second.

const SHEETS := "res://pmd/%04d/%s.png"
const LIST := "res://pmd/anims.json"
const GROUND := 4 # the format puts the feet this far below the middle of a frame

const STRIDE := 24.0 # sprite pixels per walk cycle: the sheets are drawn to cross one dungeon tile
const QUICKEST := 2.0 # times the speed a walk was drawn for; beyond that the bounds get longer

static var _all := {}
static var _kept := {} # sheets that were loaded before

var id := 0

var _anims := {} # name -> [frame width, frame height, durations, drift per row and frame if there is any]
var _sheets := {}
var _playing := ""
var _tick := 0.0
var _column := 0
var _row := 0
var _heading := Vector2.DOWN


static func has(dex: int) -> bool:
	if _all.is_empty():
		_all = JSON.parse_string(FileAccess.get_file_as_string(LIST))
	return _all.has(str(dex))


## 0 is down, then counter-clockwise as seen on screen: down-right, right, up-right, up...
static func row_for(heading: Vector2) -> int:
	return posmod(roundi(atan2(heading.x, heading.y) / (PI / 4)), 8)


func become(dex: int) -> void:
	if not has(dex): # not an assert: release builds drop those, and has() loads the list
		push_error("no PMD sprite for %d" % dex)
		return
	id = dex
	_anims = _all[str(dex)]
	_playing = ""
	_sheets.clear()
	for anim: String in _anims: # now, not in the middle of a walk
		_sheets[anim] = _sheet(id, anim)
	centered = true
	region_enabled = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


static func _sheet(dex: int, anim: String) -> Texture2D:
	var path := SHEETS % [dex, anim]
	if not _kept.has(path):
		_kept[path] = load(path)
	return _kept[path]


## Loads one now, so that nothing has to wait for it when it appears.
static func prepare(dex: int) -> void:
	if has(dex):
		for anim: String in _all[str(dex)]:
			_sheet(dex, anim)


## One still picture of it, as it stands looking at you: [texture, which part].
static func portrait(dex: int) -> Array:
	var size := Vector2(_all[str(dex)].Idle[0], _all[str(dex)].Idle[1]) if has(dex) else Vector2.ONE
	return [_sheet(dex, "Idle"), Rect2(Vector2.ZERO, size)]


## Call every frame. An animation this Pokémon doesn't have becomes Idle.
## `moved` is the distance covered since the last call. Walk follows it rather than the clock, so feet don't slide.
func play(anim: String, heading: Vector2, delta: float, moved := 0.0) -> void:
	if not _anims.has(anim):
		anim = "Idle"
	var ticks := delta * 60
	if _playing == "Walk" and anim != "Walk" and _column > 0:
		anim = "Walk" # lands before it stops
		var left := _length(_anims.Walk[2]) - _tick
		if ticks >= left:
			_tick = 0.0
			ticks = 0.0
	elif anim == "Walk":
		_heading = heading
		ticks = minf(moved / scale.x / STRIDE * _length(_anims.Walk[2]), ticks * QUICKEST)
	if anim != "Walk":
		_heading = heading
	if anim != _playing:
		_playing = anim
		_tick = 0.0
		texture = _sheets[anim]
	var about: Array = _anims[anim]
	_tick = fmod(_tick + ticks, _length(about[2]))
	_column = _frame(about[2])
	var size := Vector2(about[0], about[1])
	_row = row_for(_heading) if int(texture.get_height() / size.y) >= 8 else 0
	region_rect = Rect2(Vector2(_column, _row) * size, size)
	offset = Vector2(0, -GROUND)


## How far the body is ahead of this node, in sprite pixels. The sheets surge forward in the air and give it back
## on landing, which holds the paws still. The shadow belongs under the body.
func drift() -> Vector2:
	var about: Array = _anims[_playing]
	if about.size() < 4:
		return Vector2.ZERO
	var mark: Array = about[3][_row * about[2].size() + _column]
	return Vector2(mark[0], mark[1])


func _length(durations: Array) -> float:
	var total := 0.0
	for d: float in durations:
		total += d
	return total


func _frame(durations: Array) -> int:
	var left := _tick
	for i in durations.size():
		left -= durations[i]
		if left < 0:
			return i
	return durations.size() - 1