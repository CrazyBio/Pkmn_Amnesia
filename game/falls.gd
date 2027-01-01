extends Node2D
## The waterfall where the river begins (owner, 0.18.0: one broad fall, chosen from five).
## The water is one mesh that falls.gdshader moves. Everything is measured from the foot of the mountain in the middle of
## the river. What lies behind the water is drawn with the mountain, see paths.gd.

const PEN := preload("res://game/pen.gd")
const RAND := preload("res://game/rand.gd")
const SHEET := preload("res://game/sheet.gd")
const F := preload("res://game/fine.gd")
const KINDLE := preload("res://game/kindle.gd")
const SHADER := preload("res://game/falls.gdshader")
enum Part {FALL, FOAM, SPRAY}
const TOP := -170.0 # above the edge of the land
## Half its width at the top and at the foot, and the foot itself.
const WIDE := [37.0, 43.0]
const LOW := 5.0
## The middle, half the width and half the height.
const FOAM := Rect2(0, 7, 62, 15)
const SPRAY := Rect2(0, -10, 82, 40)

var material_of := ShaderMaterial.new()
var _water := MeshInstance2D.new()
var _spray := MeshInstance2D.new()
var _front: Node2D


func _init() -> void:
	material_of.shader = SHADER
	position = foot()
	_front = SHEET.make(front)
	_water.mesh = water()
	_spray.mesh = spray()
	for node: Node2D in [_water, _front, _spray]:
		add_child(node)
	_water.material = material_of
	_spray.material = material_of


static func foot() -> Vector2:
	var x := KINDLE.river_x(150)
	return Vector2(x, KINDLE.cliff(x))


static func water() -> ArrayMesh:
	const ROWS := 14
	var out := [PackedVector2Array(), PackedVector2Array(), PackedColorArray(), PackedInt32Array()]
	for row in ROWS + 1:
		var t := row / float(ROWS)
		var half := lerpf(WIDE[0], WIDE[1], sqrt(t))
		for side: float in [-1.0, 1.0]:
			out[0].append(Vector2(side * half, lerpf(TOP, LOW, t)))
			out[1].append(Vector2(side, (LOW - TOP) * t))
			out[2].append(Color(_sign_of(Part.FALL), 0, half / 100))
		if row > 0:
			var k := row * 2
			out[3].append_array([k - 2, k - 1, k, k - 1, k + 1, k])
	_oval(out, FOAM, Part.FOAM)
	return _mesh(out)


static func spray() -> ArrayMesh:
	var out := [PackedVector2Array(), PackedVector2Array(), PackedColorArray(), PackedInt32Array()]
	_oval(out, SPRAY, Part.SPRAY)
	return _mesh(out)


static func _oval(out: Array, o: Rect2, part: Part) -> void:
	var first: int = out[0].size()
	for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		out[0].append(o.position + corner * o.size)
		out[1].append(corner)
		out[2].append(Color(_sign_of(part), 0, 0))
	out[3].append_array([first, first + 1, first + 2, first, first + 2, first + 3])


static func _sign_of(part: Part) -> float:
	return [0.0, 0.35, 1.0][part]


static func _mesh(out: Array) -> ArrayMesh:
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = out[0]
	arrays[Mesh.ARRAY_TEX_UV] = out[1]
	arrays[Mesh.ARRAY_COLOR] = out[2]
	arrays[Mesh.ARRAY_INDEX] = out[3]
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


# --- The rock round it ---

## Wet rock behind the water. `tone` are the colours of the mountain, from deep shade to light.
static func behind(c: PEN, tone: Array) -> void:
	var at := foot()
	var w: float = WIDE[1] + 7
	var shape := [[-WIDE[0] - 5, TOP], [WIDE[0] + 5, TOP], [w, LOW - 20], [w + 2, LOW + 3], [-w - 2, LOW + 3], [-w, LOW - 20]]
	c.poly(shape.map(func(p: Array) -> Vector2: return at + Vector2(p[0], p[1])), Color(tone[0].darkened(0.55), 0.72))


## What stands before the water.
static func front(c: PEN) -> void:
	var tone: Array = F.MOUNTAIN
	var r := RAND.new(5)
	_side(c, r, tone, 45, -138, 9)
	_bank(c, r, tone, 56)
	F.boulder(c, -18, 9, 6, tone)
	F.boulder(c, 27, 11, 4.6, tone)


## Rocks that hold the water on both sides.
static func _side(c: PEN, r: RAND, tone: Array, out: float, top: float, big: float) -> void:
	for side: float in [-1.0, 1.0]:
		var y := top
		while y < -4:
			var s := big * (0.75 + r.next() * 0.5)
			F.boulder(c, side * (out + r.next() * 5), y, s, tone)
			if r.next() < 0.5:
				_tuft(c, side * (out + 4), y - s * 0.7, r)
			y += s * 1.45


## Larger ones where the river begins.
static func _bank(c: PEN, r: RAND, tone: Array, out: float) -> void:
	for side: float in [-1.0, 1.0]:
		F.boulder(c, side * (out + 4), -3, 12 + r.next() * 2, tone)
		F.boulder(c, side * (out + 20), 2, 9 + r.next() * 2, tone)
		F.boulder(c, side * (out - 5), 9, 6.5 + r.next() * 2, tone)
		_tuft(c, side * (out + 14), 9, r)


static func _tuft(c: PEN, x: float, y: float, r: RAND) -> void:
	for k in 7:
		F.sliver(c, Vector2(x - 4 + k * 1.4, y + 2), Vector2(x - 7 + k * 2.3, y - 4 - r.next() * 5), 1.7, F.MOSS[k % 3])
