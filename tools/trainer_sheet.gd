extends SceneTree
## Saves the trainer as a sprite sheet: front, back, right and left, standing and then eight steps of the walk.
## godot --path . -s tools/trainer_sheet.gd -- OUT.png [background colour]

const TRAINER := preload("res://game/trainer.gd")
const SHEET := preload("res://game/sheet.gd")
const CELL := Vector2i(192, 256)
const SCALE := 3.4


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var view := SubViewport.new()
	view.size = Vector2i(CELL.x * 9, CELL.y * 4)
	view.transparent_bg = true
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	if args.size() > 1:
		var back := ColorRect.new()
		back.color = Color(args[1])
		back.size = view.size
		view.add_child(back)
	var rows := [[TRAINER.View.FRONT, Vector2.DOWN], [TRAINER.View.BACK, Vector2.UP], [TRAINER.View.SIDE, Vector2.RIGHT], [TRAINER.View.SIDE, Vector2.LEFT]]
	for y in 4:
		for x in 9:
			var sheet := SHEET.make(func(c: RefCounted) -> void:
				TRAINER.draw(c, rows[y][0], rows[y][1], (x - 1) / 8.0, 1.0 if x else 0.0, 1.0))
			sheet.position = Vector2(CELL * Vector2i(x, y)) + Vector2(CELL.x / 2.0, CELL.y - 20)
			sheet.scale = Vector2(SCALE, SCALE)
			view.add_child(sheet)
	for i in 4:
		await process_frame
	view.get_texture().get_image().save_png(args[0])
	quit()
