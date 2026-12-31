extends RefCounted
## Kindle Hollow without any drawing: the campfire, the road, the river, the trees and how you walk.

const RAND := preload("res://game/rand.gd")
const SIZE := Vector2(1800, 1100)
const CENTRE := Vector2(700, 560) # the campfire
const CLEARING := Vector2(215, 160)
const SOIL := Vector2(118, 78)
const START := CENTRE + Vector2(-44, 34)
const BAG := CENTRE + Vector2(-78, -14)
const BOWLS := [CENTRE + Vector2(74, 34), CENTRE + Vector2(86, -22)]
const BIRDHOUSE := CENTRE + Vector2(-118, 24)
const SPEED := 128.0
const GET_GOING := 0.16 # seconds to full speed
const STOPPING := 0.1 # and back. A stick that passes through the middle lets go for less than that
const TURN := 30.0 # radians a second. Turning costs no speed
const ROAD_END := 1322.0
const ROAD_HALF := 21.0
const RIVER_HALF := 52.0
const BUSHES := [
	{"id": "oran", "at": Vector2(900, 532)},
	{"id": "cheri", "at": Vector2(1040, 604)},
	{"id": "lum", "at": Vector2(1180, 488)},
]
const FIRE_R := 34.0
const TRUNK := 12.0
const CELL := 100.0
const SNAP_EVERY := 50.0 # this far off the road there is a chance to step on a twig
const SNAP_CHANCE := 0.08

## Roads that can be made. They are bent smoothly through these points.
const ROADS := {
	"farm": [Vector2(930, 577), Vector2(958, 660), Vector2(1010, 735), Vector2(1080, 795), Vector2(1088, 860), Vector2(1087, 925)],
	"lane": [Vector2(1087, 925), Vector2(1084, 985), Vector2(1112, 1010), Vector2(1200, 1012), Vector2(1322, 1010)],
}
const NEW_ROAD_HALF := 15.0

static var made_roads: Array = [] # these three are set by farm.gd
static var birdhouse := false
static var blocks: Array = [] # [place, radius] of what was built
static var _felled := {}

static var _all: Array[Dictionary] = [] # every tree there ever was
static var _trees: Array[Dictionary] = []
static var _cells := {}
static var _lines := {}

var at := START
var heading := Vector2.RIGHT # on the screen; starts towards the fire
var walking := false
var _pace := 0.0 # units a second
var _way := Vector2.RIGHT
var snapped := false # stepped on a twig just now
var goal: Variant = null # a Vector2 while walking to a tapped spot
var dice := RandomNumberGenerator.new()

var _off_road := 0.0


## `stick` is the held direction, or zero.
func walk(stick: Vector2, delta: float) -> void:
	snapped = false
	var way := stick
	if stick != Vector2.ZERO:
		goal = null
	elif goal != null:
		way = goal - at
		if way.length() < maxf(4, _pace * _pace / (2 * SPEED / STOPPING)): # rolls out onto the spot
			goal = null
			way = Vector2.ZERO
	walking = way != Vector2.ZERO
	if walking:
		_pace = move_toward(_pace, SPEED, SPEED / GET_GOING * delta)
		var want := way.normalized()
		var turn := _way.angle_to(want)
		if absf(turn) <= TURN * delta or absf(turn) > 2.0 or _pace < SPEED * 0.3: # about-turns are made at once
			_way = want
		else:
			_way = _way.rotated(signf(turn) * TURN * delta)
	else:
		_pace = move_toward(_pace, 0.0, SPEED / STOPPING * delta)
	if _pace == 0.0:
		return
	var before := at
	var move := _way * _pace * delta * Vector2(1, 0.86)
	var pace := move.length()
	heading = move.normalized()
	var to := keep_off(at + move)
	at = inside(_past(at, move, to) if stick != Vector2.ZERO else to)
	var went := at.distance_to(before)
	if goal != null and _pace > SPEED / 2 and went < pace * 0.12:
		goal = null # something is in the way
	if not on_soil(at):
		_off_road += went
		if _off_road > SNAP_EVERY:
			_off_road = 0.0
			snapped = dice.randf() < SNAP_CHANCE


## Brushing past a trunk or a bush costs no speed: what was lost is made up for sideways. Straight at it, you stop.
static func _past(from: Vector2, move: Vector2, to: Vector2) -> Vector2:
	var lost := from + move - to
	var pace := move.length()
	if lost.length() < pace * 0.05:
		return to
	var along := lost.orthogonal().normalized()
	var slant := along.dot(move) / pace
	var left := (pace - from.distance_to(to)) * clampf(absf(slant) * 2.5, 0, 1)
	if left <= 0:
		return to
	var further := keep_off(to + along * signf(slant) * left)
	return further if (further - from).dot(move) > 0 else to


# --- The lie of the land ---

static func road_y(x: float) -> float:
	return CENTRE.y + 24 * sin((x - CENTRE.x) / 610 * TAU)


## The middle of the river. water.gdshader has the same line.
static func river_x(y: float) -> float:
	return 1400 + 42 * sin(y * 0.0058 + 0.6) + 14 * sin(y * 0.017)


## How far it is to the water's edge.
static func river_gap(p: Vector2) -> float:
	return maxf(river_x(p.y) - RIVER_HALF - p.x, 0)


static func road_gap(p: Vector2) -> float:
	var x := clampf(p.x, CENTRE.x, ROAD_END)
	return p.distance_to(Vector2(x, road_y(x)))


static func road_line(id: String) -> PackedVector2Array:
	if not _lines.has(id):
		var points: Array = ROADS[id]
		var line := PackedVector2Array()
		for i in points.size() - 1:
			for k in 6:
				line.append(points[i].cubic_interpolate(points[i + 1], points[maxi(i - 1, 0)], points[mini(i + 2, points.size() - 1)], k / 6.0))
		line.append(points[-1])
		_lines[id] = line
	return _lines[id]


static func gap_to_road(id: String, p: Vector2) -> float:
	var line := road_line(id)
	var best := INF
	for i in line.size() - 1:
		best = minf(best, p.distance_to(Geometry2D.get_closest_point_to_segment(p, line[i], line[i + 1])))
	return best


## Soil underfoot, with the roads you made.
static func on_soil(p: Vector2, margin := 0.0) -> bool:
	return on_first_soil(p, margin) or made_roads.any(func(id: String) -> bool: return gap_to_road(id, p) < NEW_ROAD_HALF + margin)


## The soil that was there from the start.
static func on_first_soil(p: Vector2, margin := 0.0) -> bool:
	return road_gap(p) < ROAD_HALF + margin or ((p - CENTRE) / (SOIL + Vector2(margin, margin))).length() < 1


## 0 by the fire, on the road and at the river, 1 deep in the forest.
static func depth(p: Vector2) -> float:
	var from_fire := clampf((((p - CENTRE) / CLEARING).length() - 1.05) / 1.5, 0, 1)
	return minf(from_fire, minf(clampf((road_gap(p) - 50) / 190, 0, 1), clampf((river_gap(p) - 10) / 160, 0, 1)))


static func inside(p: Vector2) -> Vector2:
	p.y = clampf(p.y, 70, SIZE.y - 24)
	p.x = clampf(p.x, 36, river_x(p.y) - RIVER_HALF - 5)
	return p


## Moves a spot out of anything that can't be walked over.
static func keep_off(spot: Vector2) -> Vector2:
	spot = _push(spot, CENTRE + Vector2(0, 4), FIRE_R)
	spot = _push(spot, BAG, 19)
	for b: Dictionary in BUSHES:
		spot = _push(spot, b.at, 25)
	if birdhouse:
		spot = _push(spot, BIRDHOUSE, 9)
	for b: Array in blocks:
		spot = _push(spot, b[0], b[1])
	for t: Dictionary in trees_near(spot):
		spot = _push(spot, t.at, TRUNK * t.size)
	return spot


static func _push(spot: Vector2, from: Vector2, r: float) -> Vector2:
	var size := Vector2(r, r * 0.62)
	var d := (spot - from) / size
	var q := d.length()
	if q >= 1:
		return spot
	return from + (d / q if q > 0 else Vector2.DOWN) * size


## One step towards a spot, sliding around whatever is in the way.
static func toward(from: Vector2, to: Vector2, reach: float) -> Vector2:
	var way := to - from
	var want := from + way.limit_length(reach)
	var clear := keep_off(want)
	if clear != want:
		clear = keep_off(clear + way.orthogonal().normalized() * reach)
	return clear


## The trees that still stand.
static func trees() -> Array[Dictionary]:
	if _all.is_empty():
		_grow()
	return _trees


## Every tree, also the ones that were cut down.
static func all_trees() -> Array[Dictionary]:
	trees()
	return _all


## A number for one tree that stays the same in every game.
static func key(tree: Dictionary) -> int:
	return roundi(tree.at.x) * 10000 + roundi(tree.at.y)


static func is_felled(tree: Dictionary) -> bool:
	return _felled.has(key(tree))


static func set_felled(keys: Array) -> void:
	trees()
	if keys.size() == _felled.size() and keys.all(func(k: int) -> bool: return _felled.has(k)):
		return
	_felled.clear()
	for k: int in keys:
		_felled[k] = true
	_trees = _all.filter(func(t: Dictionary) -> bool: return not is_felled(t))
	_cells.clear()
	for t in _trees:
		var cell := Vector2i(t.at / CELL)
		if not _cells.has(cell):
			_cells[cell] = []
		_cells[cell].append(t)


static func trees_near(p: Vector2) -> Array:
	trees()
	var out := []
	var cell := Vector2i(p / CELL)
	for y in range(-1, 2):
		for x in range(-1, 2):
			out.append_array(_cells.get(cell + Vector2i(x, y), []))
	return out


static func _grow() -> void:
	var r := RAND.new(77)
	for i in 5200:
		var spot := Vector2(r.next() * SIZE.x, 40 + r.next() * (SIZE.y + 60))
		var size := 0.85 + r.next() * 0.5
		var kind := int(r.next() * 6)
		if not _tree_fits(spot):
			continue
		var tree := {"at": spot, "size": size, "kind": kind}
		_trees.append(tree)
		_all.append(tree)
		var cell := Vector2i(spot / CELL)
		if not _cells.has(cell):
			_cells[cell] = []
		_cells[cell].append(tree)


static func _tree_fits(p: Vector2) -> bool:
	# A tree hides what is behind it, so more room is kept below the clearing and the road than above.
	if ((p - CENTRE - Vector2(0, 45)) / (CLEARING + Vector2(20, 60))).length() < 1:
		return false
	if p.x > CENTRE.x and p.x < ROAD_END + 40 and p.y > road_y(p.x) - 62 and p.y < road_y(p.x) + 145:
		return false
	if absf(p.x - river_x(p.y)) < RIVER_HALF + 34:
		return false
	if absf(p.y - 70) < 18 or absf(p.y - SIZE.y + 24) < 18 or absf(p.x - 36) < 20: # you would be squeezed against the edge
		return false
	if p.distance_to(CENTRE + Vector2(-196, -112)) < 70: # where Eevee comes from
		return false
	var room := lerpf(104, 64, depth(p)) if p.x < river_x(p.y) else 62.0
	for t: Dictionary in trees_near_grown(p):
		if t.at.distance_to(p) < room:
			return false
	return true


static func trees_near_grown(p: Vector2) -> Array:
	var out := []
	var cell := Vector2i(p / CELL)
	for y in range(-2, 3):
		for x in range(-2, 3):
			out.append_array(_cells.get(cell + Vector2i(x, y), []))
	return out
