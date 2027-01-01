extends RefCounted
## Draws flat shapes the way the browser concept does (ellipse, filled path, round line, glow), but collects them
## into one triangle mesh with soft edges. A whole layer is then a single draw call, however many shapes it has.

const FEATHER := 0.34 # soft edge in base pixels, about one real pixel at 3x

var xf := Transform2D.IDENTITY
var alpha := 1.0

var _stack: Array = []
var _verts := PackedVector2Array()
var _cols := PackedColorArray()
var _idx := PackedInt32Array()
var _path := PackedVector2Array()
var _done: Array = [] # what came before a stamp: [vertices, colours, indices] or [mesh, transform]


func clear() -> void:
	_verts.clear()
	_cols.clear()
	_idx.clear()
	_stack.clear()
	_done.clear()
	xf = Transform2D.IDENTITY
	alpha = 1.0


## Sends everything drawn so far to a canvas item. Call from _draw.
func flush(item: RID) -> void:
	for one: Array in _done:
		if one.size() == 2:
			RenderingServer.canvas_item_add_mesh(item, one[0].get_rid(), one[1])
		else:
			RenderingServer.canvas_item_add_triangle_array(item, one[2], one[0], one[1])
	if not _idx.is_empty():
		RenderingServer.canvas_item_add_triangle_array(item, _idx, _verts, _cols)


## Adds a finished picture where the pen is now. Costs next to nothing, unlike drawing it again.
func stamp(picture: ArrayMesh) -> void:
	if not _idx.is_empty():
		_done.append([_verts, _cols, _idx])
		_verts = PackedVector2Array()
		_cols = PackedColorArray()
		_idx = PackedInt32Array()
	_done.append([picture, xf])


## The same picture as a mesh, for things that are drawn many times.
func mesh() -> ArrayMesh:
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = _verts
	arrays[Mesh.ARRAY_COLOR] = _cols
	arrays[Mesh.ARRAY_INDEX] = _idx
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return out


func vertex_count() -> int:
	return _verts.size()


# --- Transform, same order of operations as the canvas API ---

func save() -> void:
	_stack.append([xf, alpha])


func restore() -> void:
	var old: Array = _stack.pop_back()
	xf = old[0]
	alpha = old[1]


func translate(x: float, y: float) -> void:
	xf = xf * Transform2D(0.0, Vector2(x, y))


func rotate(a: float) -> void:
	xf = xf * Transform2D(a, Vector2.ZERO)


func scale(x: float, y: float) -> void:
	xf = xf * Transform2D(Vector2(x, 0), Vector2(0, y), Vector2.ZERO)


# --- Shapes ---

func ellipse(x: float, y: float, rx: float, ry: float, color: Color) -> void:
	if rx <= 0.0 or ry <= 0.0:
		return
	var n := clampi(int(6.0 + sqrt(maxf(rx, ry)) * 3.4), 8, 72)
	var pts := PackedVector2Array()
	pts.resize(n)
	for i in n:
		var a := TAU * i / n
		pts[i] = xf * Vector2(x + cos(a) * rx, y + sin(a) * ry)
	_convex(pts, color)


func poly(points: Array, color: Color) -> void:
	var pts := PackedVector2Array()
	for p: Variant in points:
		pts.append(xf * (p if p is Vector2 else Vector2(p[0], p[1])))
	_fill(pts, color)


## The same for a shape without dents. Much quicker to work out.
func convex(points: Array, color: Color) -> void:
	var pts := PackedVector2Array()
	for p: Variant in points:
		pts.append(xf * (p if p is Vector2 else Vector2(p[0], p[1])))
	_convex(pts, color)


func rect(x: float, y: float, w: float, h: float, color: Color) -> void:
	_convex(PackedVector2Array([xf * Vector2(x, y), xf * Vector2(x + w, y), xf * Vector2(x + w, y + h), xf * Vector2(x, y + h)]), color)


func round_rect(box: Rect2, r: float, color: Color) -> void:
	var pts := PackedVector2Array()
	for corner in 4:
		var c := Vector2(box.end.x - r if corner in [0, 3] else box.position.x + r, box.end.y - r if corner < 2 else box.position.y + r)
		for i in 5:
			pts.append(xf * (c + Vector2.from_angle((corner + i / 4.0) * PI / 2.0) * r))
	_convex(pts, color)


## A line with round caps and joins.
func line(points: Array, width: float, color: Color) -> void:
	var r := width / 2.0
	var n := clampi(int(3.0 + sqrt(r) * 1.8), 3, 14)
	for i in points.size() - 1:
		var a := Vector2(points[i][0], points[i][1])
		var b := Vector2(points[i + 1][0], points[i + 1][1])
		var base := (b - a).angle() + PI / 2.0
		var pts := PackedVector2Array()
		for k in n + 1:
			pts.append(xf * (a + Vector2.from_angle(base + PI * k / n) * r))
		for k in n + 1:
			pts.append(xf * (b + Vector2.from_angle(base + PI + PI * k / n) * r))
		_convex(pts, color)


func ring(x: float, y: float, r: float, width: float, color: Color) -> void:
	var none := Color(color, 0.0)
	var half := width / 2
	radial(x, y, [[r - half - FEATHER, none], [r - half, color], [r + half, color], [r + half + FEATHER, none]])


## Radial gradient. `stops` is [[radius, color], ...] from the inside out.
func radial(x: float, y: float, stops: Array, segments := 40) -> void:
	var first := _verts.size()
	_push(xf * Vector2(x, y), stops[0][1])
	for s: Array in stops:
		for i in segments:
			_push(xf * (Vector2(x, y) + Vector2.from_angle(TAU * i / segments) * s[0]), s[1])
	for i in segments:
		var j := (i + 1) % segments
		_tri(first, first + 1 + i, first + 1 + j)
		for k in stops.size() - 1:
			var inner := first + 1 + k * segments
			var outer := inner + segments
			_tri(inner + i, outer + i, outer + j)
			_tri(inner + i, outer + j, inner + j)


func glow(x: float, y: float, r: float, color: Color, a: float) -> void:
	if r <= 0.0 or a <= 0.0:
		return
	radial(x, y, [[r * 0.45, Color(color, a * 0.35)], [r, Color(color, 0.0)]])
	# The centre is brighter than the first ring.
	_cols[_verts.size() - 81] = Color(color, a * alpha)


## Vertical gradient. `stops` is [[y, color], ...] from top to bottom.
func bands(x: float, w: float, stops: Array) -> void:
	for i in stops.size() - 1:
		var first := _verts.size()
		_push(xf * Vector2(x, stops[i][0]), stops[i][1])
		_push(xf * Vector2(x + w, stops[i][0]), stops[i][1])
		_push(xf * Vector2(x + w, stops[i + 1][0]), stops[i + 1][1])
		_push(xf * Vector2(x, stops[i + 1][0]), stops[i + 1][1])
		_tri(first, first + 1, first + 2)
		_tri(first, first + 2, first + 3)


# --- Light over what was drawn ---

## Remember this, draw, and then paint() or light() everything drawn since.
func mark() -> int:
	return _verts.size()


## Gives what was drawn since `since` colours that run from `a` at `from` to `b` at `to`.
func paint(since: int, from: Vector2, to: Vector2, a: Color, b: Color) -> void:
	_run(since, from, to, a, b, false)


## The same, but on top of the colours it has: white changes nothing, grey makes it darker.
func light(since: int, from: Vector2, to: Vector2, a: Color, b: Color) -> void:
	_run(since, from, to, a, b, true)


func _run(since: int, from: Vector2, to: Vector2, a: Color, b: Color, times: bool) -> void:
	var start := xf * from
	var way := xf * to - start
	var long := way.length_squared()
	for i in range(since, _verts.size()):
		var tone := a.lerp(b, clampf((_verts[i] - start).dot(way) / long, 0, 1))
		_cols[i] = Color(_cols[i].r * tone.r, _cols[i].g * tone.g, _cols[i].b * tone.b, _cols[i].a) if times else Color(tone, _cols[i].a * tone.a)


# --- Filled paths with curves ---

func move(x: float, y: float) -> void:
	_path = PackedVector2Array([Vector2(x, y)])


func to(x: float, y: float) -> void:
	_path.append(Vector2(x, y))


func quad(cx: float, cy: float, x: float, y: float, steps := 9) -> void:
	var a := _path[-1]
	var c := Vector2(cx, cy)
	var b := Vector2(x, y)
	for i in range(1, steps + 1):
		var k := float(i) / steps
		_path.append(a.lerp(c, k).lerp(c.lerp(b, k), k))


func cubic(c1: Vector2, c2: Vector2, b: Vector2, steps := 22) -> void:
	var a := _path[-1]
	for i in range(1, steps + 1):
		_path.append(a.bezier_interpolate(c1, c2, b, float(i) / steps))


func fill(color: Color) -> void:
	_fill(xf * _path, color)


func stroke(width: float, color: Color) -> void:
	line(Array(_path), width, color)


# --- Mesh building ---

func _push(p: Vector2, c: Color) -> void:
	_verts.append(p)
	_cols.append(Color(c, c.a * alpha))


func _tri(a: int, b: int, c: int) -> void:
	_idx.append(a)
	_idx.append(b)
	_idx.append(c)


func _convex(pts: PackedVector2Array, color: Color) -> void:
	var first := _outline(pts, color)
	for i in range(1, pts.size() - 1):
		_tri(first, first + i, first + i + 1)


func _fill(raw: PackedVector2Array, color: Color) -> void:
	var pts := PackedVector2Array()
	for p in raw:
		if pts.is_empty() or not p.is_equal_approx(pts[-1]):
			pts.append(p)
	if pts.size() > 1 and pts[0].is_equal_approx(pts[-1]):
		pts.remove_at(pts.size() - 1)
	if pts.size() < 3:
		return
	var tris := Geometry2D.triangulate_polygon(pts)
	if tris.is_empty():
		# The outline crosses itself: let the clipper split it into simple pieces.
		for piece in Geometry2D.offset_polygon(pts, 0.02):
			var piece_tris := Geometry2D.triangulate_polygon(piece)
			if not piece_tris.is_empty() and not Geometry2D.is_polygon_clockwise(piece):
				_indexed(piece, piece_tris, color)
		return
	_indexed(pts, tris, color)


func _indexed(pts: PackedVector2Array, tris: PackedInt32Array, color: Color) -> void:
	var first := _outline(pts, color)
	for i in tris:
		_idx.append(first + i)


## Adds the outline points plus a soft edge that fades to nothing. Returns the index of the first outline point.
func _outline(pts: PackedVector2Array, color: Color) -> int:
	var n := pts.size()
	var first := _verts.size()
	var solid := Color(color, color.a * alpha)
	var clear_edge := Color(color, 0.0)
	var area := 0.0
	for i in n:
		area += pts[i].cross(pts[(i + 1) % n])
	var side := 1.0 if area > 0.0 else -1.0
	_verts.append_array(pts)
	for i in n:
		_cols.append(solid)
	for i in n:
		var p := pts[i]
		var d1 := (p - pts[i - 1]).normalized()
		var d2 := (pts[(i + 1) % n] - p).normalized()
		var out := Vector2(d1.y + d2.y, -d1.x - d2.x) * side
		var l := out.length()
		_verts.append(p + (out / l * FEATHER * minf(2.0 / l, 2.0) if l > 0.01 else Vector2.ZERO))
		_cols.append(clear_edge)
	for i in n:
		var j := (i + 1) % n
		_tri(first + i, first + n + i, first + n + j)
		_tri(first + i, first + n + j, first + j)
	return first
