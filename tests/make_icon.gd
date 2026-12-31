extends Node
## Draws icon.png: the campfire on night. godot --path . res://tests/make_icon.tscn

const SHEET := preload("res://game/sheet.gd")
const FIG := preload("res://game/figures.gd")


func _ready() -> void:
	var view := SubViewport.new()
	view.size = Vector2i(512, 512)
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(view)
	var sheet := SHEET.make(func(c: RefCounted) -> void:
		c.rect(0, 0, 64, 64, Color("091211"))
		c.glow(32, 36, 44, Color("ff8f45"), 0.6)
		c.save()
		c.translate(32, 50)
		c.scale(1.1, 1.1)
		FIG.logs(c, 0, 0)
		FIG.fire(c, 0, -2, 0.95, 1.0)
		c.restore())
	sheet.scale = Vector2(8, 8)
	view.add_child(sheet)
	for i in 3:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	view.get_texture().get_image().save_png("res://icon.png")
	get_tree().quit()