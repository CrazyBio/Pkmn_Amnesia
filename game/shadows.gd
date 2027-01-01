extends Node2D
## The shadows that turn with the sun. Everything that stands is drawn once more as a flat shape in a small picture of
## its own, and that picture lies over the ground once: where two shadows meet it isn't darker. The grass looks in the
## same picture. At night there is no sun and nothing of this is drawn.

const PEN := preload("res://game/pen.gd")
const SHEET := preload("res://game/sheet.gd")
const KINDLE := preload("res://game/kindle.gd")
const SKY := preload("res://game/sky.gd")
const CAST := preload("res://game/cast.gdshader")
const SHADE := preload("res://game/shade.gdshader")
const SIZE := Vector2i(480, 270) # a quarter of the Thor's screen each way, which also makes the edges soft
const SCREEN := Vector2(640, 360)
const EVERYWHERE := Rect2(-400, -300, 800, 600) # a shadow reaches further than the thing itself
const PINES := [1, 4]
const WARM := 0.6 # seconds behind the fade in which it is drawn anyway, so the first morning doesn't stutter

var _room := SubViewport.new()
var _land := Node2D.new()
var _cast := ShaderMaterial.new()
var _sheet := Sprite2D.new()
var _woods: Array = [] # [multimesh, its trees] for round ones and for pines
var _crown: ArrayMesh
var _movers: Array[Sprite2D] = []
var _you: MeshInstance2D
var _fruit: Array[MeshInstance2D] = []


func _ready() -> void:
	_room.size = SIZE
	_room.transparent_bg = false
	_room.disable_3d = true
	_room.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_room.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	var black := ColorRect.new()
	black.color = Color.BLACK
	black.size = SIZE
	_room.add_child(black)
	_room.add_child(_land)
	add_child(_room)
	_cast.shader = CAST
	_sheet.texture = _room.get_texture()
	_sheet.centered = false
	_sheet.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_sheet.material = ShaderMaterial.new()
	_sheet.material.shader = SHADE
	add_child(_sheet)
	var you := PEN.new()
	you.ellipse(0, -14, 9, 15, Color.WHITE)
	you.ellipse(0, -36, 13, 12, Color.WHITE)
	_you = _still(you.mesh())


func texture() -> Texture2D:
	return _room.get_texture()


func _still(mesh: ArrayMesh) -> MeshInstance2D:
	var node := MeshInstance2D.new()
	node.mesh = mesh
	_lay(node)
	return node


func _lay(node: CanvasItem) -> void:
	node.material = _cast
	_land.add_child(node)
	RenderingServer.canvas_item_set_custom_rect(node.get_canvas_item(), true, EVERYWHERE)


## All trees in two draw calls. Their shapes are simple: you only see them lying down.
func plant(trees: Array) -> void:
	for pine: bool in [false, true]:
		var pen := PEN.new()
		pen.poly([[-5, 2], [-4, -56], [4, -56], [5, 2]], Color.WHITE)
		if pine:
			for tier in 3:
				var y := -24 - tier * 26.0
				var w := 34 - tier * 9.0
				pen.poly([[-w, y], [0, y - 44], [w, y]], Color.WHITE)
		else:
			for l: Array in [[-20, -53, 20, 16], [20, -54, 20, 16], [0, -66, 30, 26], [0, -88, 18, 14]]:
				pen.ellipse(l[0], l[1], l[2], l[3], Color.WHITE)
		var mesh := pen.mesh()
		if not pine:
			_crown = mesh
		var of := trees.filter(func(t: Dictionary) -> bool: return (t.kind in PINES) == pine)
		var multi := MultiMesh.new()
		multi.transform_format = MultiMesh.TRANSFORM_2D
		multi.mesh = mesh
		multi.instance_count = of.size()
		var node := MultiMeshInstance2D.new()
		node.multimesh = multi
		node.material = _cast
		_land.add_child(node)
		RenderingServer.canvas_item_set_custom_rect(node.get_canvas_item(), true, Rect2(Vector2.ZERO, KINDLE.SIZE).grow(400))
		_woods.append([multi, of])


## After trees were cut or came back.
func count_trees() -> void:
	for wood: Array in _woods:
		for i: int in wood[1].size():
			var t: Dictionary = wood[1][i]
			wood[0].set_instance_transform_2d(i, Transform2D(0, Vector2.ZERO if KINDLE.is_felled(t) else Vector2.ONE * t.size, 0, t.at))


## The shadow of something that stays where it is, from the same painter as the thing itself.
func of_thing(painter: Callable) -> Node2D:
	var sheet := SHEET.make(painter)
	_lay(sheet)
	return sheet


## The berry trees: [[where, how big], ...].
func of_fruit(trees: Array) -> void:
	while _fruit.size() < trees.size():
		_fruit.append(_still(_crown))
	for i in _fruit.size():
		_fruit[i].visible = i < trees.size()
		if _fruit[i].visible:
			_fruit[i].position = trees[i][0]
			_fruit[i].scale = Vector2.ONE * trees[i][1]


## `animals` are the ones of kindle_view.gd: {node, sprite}. One in the air casts its shadow further off.
func step(hour: float, here_for: float, you: Vector2, animals: Array, world: Transform2D) -> float:
	var sun := SKY.sun(hour)
	var shown := sun.z > 0 or here_for < WARM
	_room.render_target_update_mode = SubViewport.UPDATE_ALWAYS if shown else SubViewport.UPDATE_DISABLED
	visible = shown
	if not shown:
		return 0.0
	var way := Vector2(sun.x, sun.y)
	_cast.set_shader_parameter("sun", way)
	_sheet.material.set_shader_parameter("strength", maxf(sun.z, 0.004))
	_land.transform = Transform2D(0, Vector2(SIZE) / SCREEN, 0, Vector2.ZERO) * world
	_sheet.transform = world.affine_inverse() * Transform2D(0, SCREEN / Vector2(SIZE), 0, Vector2.ZERO)
	_you.position = you
	while _movers.size() < animals.size():
		_movers.append(Sprite2D.new())
		_movers[-1].region_enabled = true
		_lay(_movers[-1])
	for i in animals.size():
		var sprite: Sprite2D = animals[i].sprite
		var node: Node2D = animals[i].node
		_movers[i].visible = node.visible and sprite.texture != null
		if _movers[i].visible:
			_movers[i].texture = sprite.texture
			_movers[i].region_rect = sprite.region_rect
			_movers[i].offset = sprite.offset
			_movers[i].scale = sprite.scale
			_movers[i].self_modulate.a = node.modulate.a
			_movers[i].position = node.position + way * -sprite.position.y
	return maxf(sun.z, 0.004)
