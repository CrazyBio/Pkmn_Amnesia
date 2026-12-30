extends Node
## Drives the real game and saves screenshots. Run: godot --fixed-fps 60 --path . res://tests/tour.tscn -- --screens=single --shots=DIR
var dir := "/tmp/shots"
func shot(m: Node, label: String) -> void:
	# Software rendering is slow: skip drawing while things settle. Needs --fixed-fps 60.
	RenderingServer.render_loop_enabled = false
	for i in 20: await get_tree().process_frame
	RenderingServer.render_loop_enabled = true
	for i in 3: await get_tree().process_frame
	await RenderingServer.frame_post_draw
	m.top_viewport.get_texture().get_image().save_png("%s/%s_top.png" % [dir, label])
	m.bottom_viewport.get_texture().get_image().save_png("%s/%s_bottom.png" % [dir, label])
func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().process_frame
	Screens.change_scene("res://game/main.tscn")
	await get_tree().process_frame
	var m := Screens.current
	for s: String in ["ummel", "skerrit", "tufflo"]: m.save.kin.append({"species": s, "team": s != "tufflo"})
	await shot(m, "camp")
	seed(4)
	m.start_run()
	var h = m.hollow
	await shot(m, "start")
	# gather the wild creatures around the keeper for one picture
	var spots := [Vector2i(1, 0), Vector2i(0, 2), Vector2i(-2, 1), Vector2i(2, 2), Vector2i(-1, -1)]
	var n := 0
	for a in h.actors:
		if a.mood != 2 and n < 5:
			var p: Vector2i = h.keeper.pos + spots[n]
			if h.tile(p) == 1 and h.actor_at(p) == null: a.pos = p
			n += 1
	h.facing = Vector2i.RIGHT
	h._look()
	# drive one action through real input and one through a real touch position
	var before: int = h.turn
	for down: bool in [true, false]:
		var press := InputEventJoypadButton.new()
		press.button_index = JOY_BUTTON_B
		press.pressed = down
		Input.parse_input_event(press)
		for i in 3: await get_tree().process_frame
	print("button turn ok: ", h.turn == before + 1)
	m.bottom.tap(Vector2(200, 330))
	print("touch turn ok: ", h.turn == before + 2)
	await shot(m, "fight")
	for i in 3: m.bottom.tap(Vector2(60 + i * 132, 260))
	await shot(m, "skills")
	for y in h.H: for x in h.W:
		if h.tile(Vector2i(x, y)) == 2: h.keeper.pos = Vector2i(x, y)
	h.explored.fill(1); h._look()
	await shot(m, "stairs")
	get_tree().quit()
