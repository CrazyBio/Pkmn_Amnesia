extends SceneTree
## godot --headless --path . -s tests/run_tests.gd

const HOLLOW := preload("res://game/hollow.gd")
const SAVE := preload("res://game/save.gd")
const PACKS := preload("res://shell/packs.gd")
var failed := 0

func check(ok: bool, label: String) -> void:
	if not ok:
		failed += 1
		printerr("FAIL: ", label)

func _init() -> void:
	floors_are_connected()
	befriending()
	random_play()
	saves()
	packs()
	print("ALL TESTS PASSED" if failed == 0 else "%d FAILED" % failed)
	quit(1 if failed else 0)

func fresh(seed_value := 1, team := ["tufflo"]) -> HOLLOW:
	var h := HOLLOW.new()
	h.start(seed_value, team)
	return h

func floors_are_connected() -> void:
	for s in 300:
		var h := fresh(s)
		var seen := {h.keeper.pos: true}
		var queue := [h.keeper.pos]
		while queue:
			var p: Vector2i = queue.pop_back()
			for d in h.DIRS:
				if h.tile(p + d) != 0 and not seen.has(p + d):
					seen[p + d] = true
					queue.append(p + d)
		check(h.tiles.count(2) == 1, "seed %d has one staircase" % s)
		check(seen.size() == h.W * h.H - h.tiles.count(0), "seed %d fully reachable" % s)
		for a in h.actors:
			check(h.tile(a.pos) != 0, "seed %d actor on floor" % s)

## Puts one wild creature beside a lone Keeper.
func duel(species: String) -> HOLLOW:
	var h := fresh(5, [])
	h.actors = [h.keeper]
	h.traps.clear()
	h._spawn(species)
	h.actors[1].pos = h.keeper.pos + Vector2i.RIGHT
	h.facing = Vector2i.RIGHT
	return h

func befriending() -> void:
	var h := duel("tufflo")
	h.use_berry()
	check(h.recruited == ["tufflo"] and h.berries == 1, "tufflo joins when fed")
	h = duel("ummel")
	h.use_berry()
	check(h.berries == 2, "ummel refuses food and keeps the berry")
	for i in 3: h.wait_turn()
	check(h.recruited == ["ummel"], "ummel joins after 3 calm turns")
	h = duel("skerrit")
	h.keeper.power = 50
	h.attack()
	check(h.recruited == ["skerrit"], "skerrit joins when beaten unhurt")
	h = duel("skerrit")
	h.wait_turn()
	h.keeper.power = 50
	h.attack()
	check(h.recruited.is_empty(), "skerrit does not join after landing a hit")

func random_play() -> void:
	var died := 0
	for s in 60:
		var h := fresh(s, ["tufflo", "skerrit", "ummel"])
		var rng := RandomNumberGenerator.new()
		rng.seed = s
		for i in 400:
			if h.is_over():
				died += 1
				break
			match rng.randi() % 8:
				0: h.attack()
				1: h.use_skill(rng.randi() % 3)
				2: h.use_berry()
				3: h.wait_turn()
				_: h.move(h.DIRS[rng.randi() % 4])
			if h.on_stairs() and h.floor_no < h.FLOORS: h.next_floor()
			var spots := {}
			for a in h.actors:
				if a.alive():
					check(not spots.has(a.pos), "no two actors share a tile")
					spots[a.pos] = true
			check(h.followers().size() <= h.MAX_TEAM, "team size")
	# A sensible player: walk to the stairs, fight what gets in the way.
	var won := 0
	for s in 100:
		var h := fresh(s)
		for i in 1500:
			if h.is_over(): break
			if h.on_stairs():
				if h.floor_no == h.FLOORS:
					won += 1
					break
				h.next_floor()
			var goal := Vector2i.ZERO
			for y in h.H: for x in h.W: if h.tile(Vector2i(x, y)) == 2: goal = Vector2i(x, y)
			var foe = h._nearest(h.keeper.pos, [1], 1)
			if h.keeper.hp < 14 and h.berries > 0:
				h.facing = Vector2i.ZERO
				if h.use_berry(): continue
			if foe != null:
				h.facing = foe.pos - h.keeper.pos
				h.attack()
			else:
				var d := h._path_step(h.keeper.pos, goal, false)
				if d == Vector2i.ZERO or not h.move(d): h.wait_turn()
	print("random play deaths %d/60, direct route clears %d/100" % [died, won])
	check(won > 40, "the Hollow can be cleared")

func saves() -> void:
	var path := "user://test_save.json"
	var data := SAVE.fresh()
	data.amber = 42
	SAVE.write(data, path)
	SAVE.write(data, path)
	check(int(SAVE.read(path).amber) == 42, "save round trip")
	FileAccess.open(path, FileAccess.WRITE).store_string("{broken")
	check(int(SAVE.read(path).amber) == 42, "damaged save falls back to backup")
	check(SAVE.migrate({"kin": []}).has("amber"), "old save gains new fields")

func packs() -> void:
	var good := {"content": 7, "shell": 1, "sha256": "a".repeat(64), "url": "https://github.com/x.pck", "size": 10}
	check(PACKS.decide(good, 1, 3, []) == "download", "newer content downloads")
	check(PACKS.decide(good, 1, 7, []) == "current", "same content is current")
	check(PACKS.decide(good, 1, 3, [7]) == "current", "a version that crashed is not fetched again")
	check(PACKS.decide(good.merged({"shell": 2}, true), 1, 3, []) == "app", "new shell asks for an app update")
	check(PACKS.decide({"content": 9}, 1, 3, []) == "invalid", "incomplete manifest rejected")
	check(PACKS.decide(good.merged({"url": "http://x/y"}, true), 1, 3, []) == "invalid", "plain http rejected")
