extends RefCounted
## Kindle Hollow without any drawing: the campfire, your roads, the river, the trees and how you walk.

const RAND := preload("res://game/rand.gd")
const SIZE := Vector2(1800, 1100)
const CENTRE := Vector2(700, 560) # the campfire
const CLEARING := Vector2(215, 160)
const SOIL := Vector2(147.5, 97.5) # the circle round the fire
const START := CENTRE + Vector2(-44, 34)
const BOOK := CENTRE + Vector2(-14, 62) # lies there until you pick it up
## Where things stood before 0.15, when every place was fixed. Only the bag and the crate for stones still start there.
const SPOTS := {
	"bag": CENTRE + Vector2(-78, -14),
	"bowl0": CENTRE + Vector2(74, 34),
	"bowl1": CENTRE + Vector2(86, -22),
	"birdhouse": CENTRE + Vector2(-118, 24),
	"board": CENTRE + Vector2(128, -52), # the notice board
	"pot": CENTRE + Vector2(-52, -50), # the cooking pot
	"home": Vector2(1270, 440), # your own house
	"table": Vector2(1216, 482),
	"chest": Vector2(1318, 480),
	"stones": Vector2(806, 188), # what is mined goes in here
	"house": Vector2(1125, 658), # the farmhouse
	"crate": Vector2(1176, 686),
	"market": Vector2(560, 700), # never stood there by itself: you place these two
	"nursery": Vector2(500, 480),
	"loom": Vector2(480, 620),
	"spinda": Vector2(620, 740),
	"shrine": Vector2(740, 800),
	"honey": Vector2(860, 740),
	"dojo": Vector2(980, 760),
	"lab": Vector2(420, 760),
}
## What you can't walk through: [how far its middle is above its foot, radius].
const SOLID := {
	"bag": [0, 19], "birdhouse": [0, 9], "board": [0, 25], "pot": [0, 22], "home": [14, 52], "table": [0, 21], "chest": [0, 15],
	"stones": [0, 15], "house": [12, 52], "crate": [0, 15], "market": [4, 30], "nursery": [14, 44], "loom": [14, 40], "spinda": [4, 30], "shrine": [6, 36], "honey": [4, 30], "lab": [12, 42],
}
## How much bigger than first drawn these are. designs.gd, the room they take and what you bump into all use it.
const BIG := {"home": 1.25, "house": 1.25, "table": 1.2, "chest": 1.2, "crate": 1.2, "stones": 1.2, "pot": 1.2, "board": 1.2, "birdhouse": 1.2, "bowl": 1.2, "market": 1.2, "nursery": 1.2, "loom": 1.2, "spinda": 1.2, "shrine": 1.2, "honey": 1.2, "dojo": 1.2, "lab": 1.2}
const YARD := Rect2(1164, 356, 210, 176) # nothing grows there
const MINE_X := 700.0 # the rock face
const QUARRY := Rect2(MINE_X - 140, 100, 280, 130) # nor there
const SPEED := 128.0 # on a dirt road
const ON_GRASS := 0.75 # times that
const PACE := {"dirt": 1.0, "wood": 1.25, "stone": 1.5} # and that on each kind of road
const WADE := 0.3 # seconds to lose that speed when you step onto the grass
const GET_GOING := 0.16 # seconds to full speed
const STOPPING := 0.1 # and back. A stick that passes through the middle lets go for less than that
const TURN := 30.0 # radians a second. Turning costs no speed
## Until 0.18 a road ran from the fire to the river. It is gone (owner), but no trees grow where it was: the bushes stand
## along that open strip, and it keeps every tree in the place it has in older saves.
const ROAD_END := 1322.0
const ROAD_HALF := 26.25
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


static var spots := {"bag": SPOTS.bag, "stones": SPOTS.stones} # what stands in the hollow, and where
static var bushes: Array = BUSHES # the ones that are still there
static var made_roads: Array = [] # the names of the roads you drew; these two are set by farm.gd
static var surface := {} # road -> "wood" or "stone"; the others are dirt
static var ring := "dirt" # the circle round the fire: "dirt", "wood" or "stone", set by town.gd
static var _bounds := {}
static var blocks: Array = [] # [place, radius] of berry trees and torches
static var walls: Array = [] # the fences: [line, the box round it]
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
	var top := SPEED * ground(at)
	var way := stick
	if stick != Vector2.ZERO:
		goal = null
	elif goal != null:
		way = goal - at
		if way.length() < maxf(4, _pace * _pace / (2 * top / STOPPING)): # rolls out onto the spot
			goal = null
			way = Vector2.ZERO
	walking = way != Vector2.ZERO
	if walking:
		_pace = move_toward(_pace, top, top / (GET_GOING if _pace < top else WADE) * delta)
		var want := way.normalized()
		var turn := _way.angle_to(want)
		if absf(turn) <= TURN * delta or absf(turn) > 2.0 or _pace < top * 0.3: # about-turns are made at once
			_way = want
		else:
			_way = _way.rotated(signf(turn) * TURN * delta)
	else:
		_pace = move_toward(_pace, 0.0, top / STOPPING * delta)
	if _pace == 0.0:
		return
	var before := at
	var move := _way * _pace * delta * Vector2(1, 0.86)
	var pace := move.length()
	heading = move.normalized()
	var to := keep_off(at + move)
	at = _fenced(at, inside(_past(at, move, to) if stick != Vector2.ZERO else to))
	var went := at.distance_to(before)
	if goal != null and _pace > top / 2 and went < pace * 0.12:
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


# --- Fences ---

const WALL := 9.0 # you come no nearer to the middle of a fence


static func set_walls(lines: Array) -> void:
	walls = lines.map(func(line: PackedVector2Array) -> Array:
		var box := Rect2(line[0], Vector2.ZERO)
		for p in line:
			box = box.expand(p)
		return [line, box.grow(WALL + 12)])


## One step from `from` to `to`, sliding along a fence and never through it.
static func _fenced(from: Vector2, to: Vector2) -> Vector2:
	var near := walls.filter(func(wall: Array) -> bool: return wall[1].has_point(to) or wall[1].has_point(from))
	if near.is_empty() or from == to:
		return to
	var at := to
	for turn in 2:
		for wall: Array in near:
			var line: PackedVector2Array = wall[0]
			for i in line.size() - 1:
				var side := from - Geometry2D.get_closest_point_to_segment(from, line[i], line[i + 1])
				var foot := Geometry2D.get_closest_point_to_segment(at, line[i], line[i + 1])
				if at.distance_to(foot) >= WALL and not _crosses(from, at, line[i], line[i + 1]):
					continue
				if side.length() < 0.01: # right on it: either side will do
					side = (line[i + 1] - line[i]).orthogonal()
				var out := at - foot
				# Round the end of a fence you slide off it; along it you stay on your own side.
				at = foot + (out.normalized() if out.dot(side) > 0 and out.length() > 0.01 else side.normalized()) * WALL
	for wall: Array in near:
		var line: PackedVector2Array = wall[0]
		for i in line.size() - 1:
			if _crosses(from, at, line[i], line[i + 1]):
				return from
	return inside(at)


static func _crosses(a: Vector2, b: Vector2, c: Vector2, d: Vector2) -> bool:
	return Geometry2D.segment_intersects_segment(a, b, c, d) != null


## How high someone who may cross a fence jumps here: the ones at work, and who is on the way to a bowl.
static func hop(p: Vector2) -> float:
	var best := INF
	for wall: Array in walls:
		if wall[1].has_point(p):
			best = minf(best, gap_to_line(wall[0], p))
	return 22.0 * (1 - pow(best / 16, 2)) if best < WALL - 1 else 0.0


# --- The lie of the land ---

## The middle of the open strip from the fire to the river.
static func road_y(x: float) -> float:
	return CENTRE.y + 24 * sin((x - CENTRE.x) / 610 * TAU)


## The middle of the river. water.gdshader has the same line.
static func river_x(y: float) -> float:
	return 1400 + 42 * sin(y * 0.0058 + 0.6) + 14 * sin(y * 0.017)


## The foot of the mountain that fills the top of the land.
static func cliff(x: float) -> float:
	return 150 + 13 * sin(x * 0.011) + 6 * sin(x * 0.031 + 1)


## Where you craft: at the bag by the fire, or at the table once you have a house.
static func bench() -> Vector2:
	return spots.table if spots.has("table") else spot("bag")


static func spot(id: String) -> Vector2:
	return spots.get(id, SPOTS[id])


static func set_bushes(gone: Array) -> void:
	bushes = BUSHES.filter(func(b: Dictionary) -> bool: return b.id not in gone)


static func load_spots(save: Dictionary) -> void:
	set_bushes([])
	spots = {}
	for id: String in save.spots:
		if SPOTS.has(id):
			spots[id] = Vector2(save.spots[id][0], save.spots[id][1])


static func store_spots(save: Dictionary) -> void:
	save.spots = {}
	for id: String in spots:
		save.spots[id] = [spots[id].x, spots[id].y]


## How far it is to the water's edge.
static func river_gap(p: Vector2) -> float:
	return maxf(river_x(p.y) - RIVER_HALF - p.x, 0)


static func road_gap(p: Vector2) -> float:
	var x := clampf(p.x, CENTRE.x, ROAD_END)
	return p.distance_to(Vector2(x, road_y(x)))


## Bends a line smoothly through the points.
static func bend(points: Array, parts := 6) -> PackedVector2Array:
	var line := PackedVector2Array()
	for i in points.size() - 1:
		for k in parts:
			line.append(points[i].cubic_interpolate(points[i + 1], points[maxi(i - 1, 0)], points[mini(i + 2, points.size() - 1)], float(k) / parts))
	line.append(points[-1])
	return line


## Takes the roads you drew: {name: line}.
static func set_roads(lines: Dictionary, kinds: Dictionary) -> void:
	made_roads = lines.keys()
	surface = kinds
	_lines = lines.duplicate()
	_bounds.clear()


## The middle of a road.
static func road_line(id: String) -> PackedVector2Array:
	return _lines[id]


static func length_of(line: PackedVector2Array) -> float:
	var far := 0.0
	for i in line.size() - 1:
		far += line[i].distance_to(line[i + 1])
	return far


static func gap_to_line(line: PackedVector2Array, p: Vector2) -> float:
	var best := INF
	for i in line.size() - 1:
		best = minf(best, p.distance_to(Geometry2D.get_closest_point_to_segment(p, line[i], line[i + 1])))
	return best


static func gap_to_road(id: String, p: Vector2) -> float:
	var line := road_line(id)
	if not _bounds.has(id):
		var box := Rect2(line[0], Vector2.ZERO)
		for q in line:
			box = box.expand(q)
		_bounds[id] = box.grow(70)
	if not _bounds[id].has_point(p): # far away; how far exactly makes no difference
		return 999.0
	return gap_to_line(line, p)


## Soil underfoot: the circle round the fire and the roads you made.
static func on_soil(p: Vector2, margin := 0.0) -> bool:
	return in_ring(p, margin) or made_roads.any(func(id: String) -> bool: return gap_to_road(id, p) < ROAD_HALF + margin)


## How far it is to the edge of the nearest road or the circle round the fire; 0 when you are on it.
static func off_road(p: Vector2) -> float:
	var from_ring := (p - CENTRE).length() * (1 - 1 / maxf(((p - CENTRE) / SOIL).length(), 1))
	var best := from_ring
	for id: String in made_roads:
		best = minf(best, gap_to_line(road_line(id), p) - ROAD_HALF)
	return maxf(best, 0)


## How fast you walk here, as a part of SPEED.
static func ground(p: Vector2) -> float:
	if in_ring(p):
		return PACE[ring]
	var best := ON_GRASS
	for id: String in made_roads:
		if best < PACE[surface.get(id, "dirt")] and on_road(id, p):
			best = PACE[surface.get(id, "dirt")]
	return best


## On one road. The circle round the fire lies over every road.
static func on_road(id: String, p: Vector2) -> bool:
	return not in_ring(p, -4) and gap_to_road(id, p) < ROAD_HALF


static func in_ring(p: Vector2, margin := 0.0) -> bool:
	return ((p - CENTRE) / (SOIL + Vector2(margin, margin))).length() < 1


## 0 by the fire, on the open strip and at the river, 1 deep in the forest.
static func depth(p: Vector2) -> float:
	var from_fire := clampf((((p - CENTRE) / CLEARING).length() - 1.05) / 1.5, 0, 1)
	return minf(from_fire, minf(clampf((road_gap(p) - 50) / 190, 0, 1), clampf((river_gap(p) - 10) / 160, 0, 1)))


static func inside(p: Vector2) -> Vector2:
	p.y = clampf(p.y, cliff(p.x) + 13, SIZE.y - 24)
	p.x = clampf(p.x, 36, river_x(p.y) - RIVER_HALF - 5)
	return p


## Moves a spot out of anything that can't be walked over.
static func keep_off(p: Vector2) -> Vector2:
	p = _push(p, CENTRE + Vector2(0, 4), FIRE_R)
	for id: String in spots:
		if SOLID.has(id):
			var big: float = BIG.get(id, 1.0)
			p = _push(p, spots[id] - Vector2(0, SOLID[id][0] * big), SOLID[id][1] * big)
	for b: Dictionary in bushes:
		p = _push(p, b.at, 25)
	for b: Array in blocks:
		p = _push(p, b[0], b[1])
	for t: Dictionary in trees_near(p):
		p = _push(p, t.at, TRUNK * t.size)
	return p


static func _push(p: Vector2, from: Vector2, r: float) -> Vector2:
	var size := Vector2(r, r * 0.62)
	var d := (p - from) / size
	var q := d.length()
	if q >= 1:
		return p
	return from + (d / q if q > 0 else Vector2.DOWN) * size


## One step towards a spot, sliding around whatever is in the way.
static func toward(from: Vector2, to: Vector2, reach: float) -> Vector2:
	var way := to - from
	var want := from + way.limit_length(reach)
	var clear := keep_off(want)
	if clear != want:
		clear = keep_off(clear + way.orthogonal().normalized() * reach)
	return _fenced(from, clear)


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
	_sort_trees()


static func _sort_trees() -> void:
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
		_all.append(tree)
		var cell := Vector2i(spot / CELL)
		if not _cells.has(cell):
			_cells[cell] = []
		_cells[cell].append(tree)
	_all = _all.filter(_in_the_open)
	_sort_trees()


## What grew where the mountain is now, in front of the rock face, or in the open place above the road, is not there.
static func _in_the_open(tree: Dictionary) -> bool:
	return tree.at.y > cliff(tree.at.x) + 30 and not YARD.has_point(tree.at) and not QUARRY.has_point(tree.at)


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
