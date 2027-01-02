extends RefCounted
## Drawing roads and channels over the land. Every stroke becomes one line of the plan in farm.gd. No drawing code.

const KINDLE := preload("res://game/kindle.gd")
const LAYOUT := preload("res://game/layout.gd")

const STEP := 22.0 # units between the points that are kept
const SHORTEST := 32.0 # anything less was a slip of the finger
const SNAP := {"road": 48.0, "ditch": 40.0, "fence": 26.0} # an end this near to another one joins it
const SHORE := 60.0 # the same for a channel and the river
const WIDE := {"road": KINDLE.ROAD_HALF, "ditch": 12.0, "fence": 6.0}

var kind := "road" # "ditch" or "fence"
var stroke: Array[Vector2] = []
var why := "" # what stopped the last stroke
var drawing := false


func begin(p: Vector2, farm: RefCounted) -> void:
	drawing = true
	stroke = []
	why = ""
	_start(p, farm)


func _start(p: Vector2, farm: RefCounted) -> void:
	why = LAYOUT.no_line(p, farm, WIDE[kind], kind == "road")
	var joins := _joint(p, farm)
	if joins != Vector2.INF and joins.distance_to(p) > 4:
		stroke.append(joins)
		if why != "":
			return
	if why == "":
		stroke.append(p)


## The finger or the crosshair went on to p. The line stops at anything that is in the way, and goes on behind it.
func draw_to(p: Vector2, farm: RefCounted) -> void:
	if not drawing:
		return
	if stroke.is_empty():
		_start(p, farm)
		return
	while drawing and stroke[-1].distance_to(p) >= STEP:
		var next := stroke[-1].move_toward(p, STEP)
		var stops := LAYOUT.no_line(next, farm, WIDE[kind], kind == "road")
		if stops != "":
			_finish(farm)
			why = stops
			return
		stroke.append(next)


func end(farm: RefCounted) -> void:
	if drawing and not stroke.is_empty():
		_finish(farm)
	drawing = false


func _finish(farm: RefCounted) -> void:
	var points: Array = stroke.duplicate()
	stroke = []
	if points.size() < 2:
		return
	var joins := _joint(points[-1], farm)
	if joins != Vector2.INF and joins.distance_to(points[0]) > SHORTEST and joins.distance_to(points[-1]) > 4:
		points.append(joins)
	if KINDLE.length_of(PackedVector2Array(points)) < SHORTEST:
		return
	# A shaky hand still gives a smooth road: every point moves towards the middle of its neighbours.
	for turn in 2:
		var calm := points.duplicate()
		for i in range(1, points.size() - 1):
			var at: Vector2 = (points[i - 1] + points[i] * 2 + points[i + 1]) / 4
			if LAYOUT.no_line(at, farm, WIDE[kind], kind == "road") == "":
				calm[i] = at
		points = calm
	farm.add_plan(kind, KINDLE.bend(points, 2))


## Where the end of a line here would snap to, for the picture: Vector2.INF when there is nothing near.
func snap_at(p: Vector2, farm: RefCounted) -> Vector2:
	var joins := _joint(p, farm)
	return Vector2.INF if drawing and not stroke.is_empty() and joins.distance_to(stroke[0]) <= SHORTEST else joins


## The nearest place on a road, or on the river and the channels, that an end at p can join, or Vector2.INF. The end of
## another line goes first, so that two of them become one.
func _joint(p: Vector2, farm: RefCounted) -> Vector2:
	var lines: Array = farm.plans[kind].duplicate()
	if kind == "road":
		for id: String in KINDLE.made_roads:
			lines.append(KINDLE.road_line(id))
		if KINDLE.in_ring(p): # the circle round the fire joins them all
			return Vector2.INF
	elif kind == "fence":
		lines.append_array(farm.fences.map(func(one: Dictionary) -> PackedVector2Array: return one.line))
	else:
		lines.append_array(farm.ditches)
		if KINDLE.river_gap(p) < SHORE:
			return Vector2(KINDLE.river_x(p.y) - KINDLE.RIVER_HALF + 6, p.y)
	var best := Vector2.INF
	for line: PackedVector2Array in lines:
		for end: Vector2 in [line[0], line[-1]]:
			if end.distance_to(p) < minf(SNAP[kind] * 0.7, best.distance_to(p)):
				best = end
	if best != Vector2.INF:
		return best
	if kind == "road" and KINDLE.in_ring(p, SNAP.road * 0.7):
		return KINDLE.CENTRE + (p - KINDLE.CENTRE) / ((p - KINDLE.CENTRE) / KINDLE.SOIL).length() * 0.9
	for line: PackedVector2Array in lines:
		for i in line.size() - 1:
			var on := Geometry2D.get_closest_point_to_segment(p, line[i], line[i + 1])
			if on.distance_to(p) < minf(SNAP[kind], best.distance_to(p)):
				best = on
	return best
