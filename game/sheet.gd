extends Node2D
## One layer of a picture. `paint` gets a pen and draws on it. A still layer is drawn once, a live one every frame.

const PEN := preload("res://game/pen.gd")

var pen := PEN.new()
var paint: Callable
var live := false
var shared := false # `pen` already holds the picture, and other sheets use it too


static func make(painter: Callable, is_live := false, additive := false) -> Node2D:
	var sheet: Node2D = load("res://game/sheet.gd").new()
	sheet.paint = painter
	sheet.live = is_live
	if additive:
		var mat := CanvasItemMaterial.new()
		mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		sheet.material = mat
	return sheet


func _process(_delta: float) -> void:
	if live and is_visible_in_tree():
		queue_redraw()


func _draw() -> void:
	if not shared:
		pen.clear()
		paint.call(pen)
	pen.flush(get_canvas_item())
