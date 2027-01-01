extends RefCounted
## Where things may stand. You place everything yourself: this knows how much room each needs and what is in the way.
## A key is a name in KINDLE.spots, or "bed:3", "hole:0", "flower:2" and "torch:5" for what farm.gd counts. No drawing.

const KINDLE := preload("res://game/kindle.gd")

## The ground it takes: half its width and depth, and how far the middle of that is above its foot.
const ROOM := {
	"home": [56, 26, 12], "house": [54, 26, 12], "table": [25, 11, 2], "chest": [18, 9, 2], "crate": [17, 9, 2], "stones": [30, 10, 2],
	"bag": [20, 10, 2], "birdhouse": [18, 8, 1], "board": [31, 9, 1], "pot": [22, 9, 0], "bowl": [17, 8, 0], "bed": [21, 16, 0],
	"hole": [19, 12, 0], "flower": [11, 7, 1], "torch": [6, 5, 0],
}
const NAMES := {
	"home": "your house", "house": "the farmhouse", "table": "the crafting table", "chest": "the chest", "crate": "the farm crate", "stones": "the stone crate",
	"bag": "the bag", "birdhouse": "the birdhouse", "board": "the notice board", "pot": "the cooking pot", "bowl": "a bowl", "bed": "a bed",
	"hole": "a berry tree", "flower": "a flower", "torch": "a torch",
}
## What comes with a house the first time, and where it stands then. You can move it afterwards.
const WITH := {
	"home": {"table": Vector2(-54, 42), "chest": Vector2(48, 40)},
	"house": {"crate": Vector2(51, 30)},
}
## How many designs the player can choose from, for what has more than one. See designs.gd.
const LOOKS := {"cottage": 3, "stonehouse": 3, "house": 3, "bag": 2, "table": 3, "crate": 2, "birdhouse": 2, "bed": 3}
const TREE_ROOM := 14.0 # between a trunk and the ground that something takes
const BY_ROAD := 10.0 # of a road may be taken by nothing else than its edge


static func looks(model: String) -> int:
	return LOOKS.get(model, 1)


static func kind(key: String) -> String:
	return "bowl" if key.begins_with("bowl") else key.get_slice(":", 0)


static func number(key: String) -> int:
	return int(key.get_slice(":", 1))


static func box(key: String, at: Vector2) -> Rect2:
	var room: Array = ROOM[kind(key)]
	return Rect2(at.x - room[0], at.y - room[1] - room[2], room[0] * 2, room[1] * 2)


## Everything that stands in the hollow: {key: place}.
static func everything(farm: RefCounted) -> Dictionary:
	var out := KINDLE.spots.duplicate()
	for i in farm.plots.size():
		out["%s:%d" % [farm.plots[i].kind, i]] = farm.plots[i].at
	for i in farm.flowers.size():
		out["flower:%d" % i] = farm.flowers[i]
	for i in farm.torches.size():
		out["torch:%d" % i] = farm.torches[i]
	return out


## Why this can't stand there, or "". `moving` is set for something that stands already: it is not in its own way.
static func why_not(key: String, at: Vector2, farm: RefCounted, moving := false) -> String:
	var boxes: Array[Rect2] = [box(key, at)]
	if not moving:
		for other: String in WITH.get(key, {}):
			boxes.append(box(other, at + WITH[key][other]))
	var others := everything(farm)
	if moving:
		others.erase(key)
	for one in boxes:
		var why := _in_way(one, farm)
		if why != "":
			return why
		for other: String in others:
			if one.intersects(box(other, others[other])):
				return _big(NAMES[kind(other)]) + " is in the way."
	return ""


static func _in_way(one: Rect2, farm: RefCounted) -> String:
	for corner: Vector2 in [one.position, Vector2(one.end.x, one.position.y), one.end, Vector2(one.position.x, one.end.y)]:
		if not in_land(corner):
			return _edge(corner)
	if one.intersects(Rect2(KINDLE.CENTRE - Vector2(36, 18), Vector2(72, 46))):
		return "The campfire is in the way."
	for b: Dictionary in KINDLE.bushes:
		if one.intersects(Rect2(b.at - Vector2(25, 13), Vector2(50, 24))):
			return "A berry bush is in the way."
	for id: String in ["main"] + KINDLE.made_roads:
		if _touches(one, KINDLE.road_line(id), (KINDLE.ROAD_HALF if id == "main" else KINDLE.NEW_ROAD_HALF) - 3):
			return "The road is in the way."
	for line: PackedVector2Array in farm.plans.road:
		if _touches(one, line, KINDLE.NEW_ROAD_HALF - 3):
			return "Your road plan runs here."
	for line: PackedVector2Array in farm.ditches + farm.plans.ditch:
		if _touches(one, line, 4):
			return "The channel is in the way."
	for t: Dictionary in KINDLE.trees_near(one.get_center()):
		if one.grow(TREE_ROOM).has_point(t.at):
			return "A tree is in the way. Cut it down first."
	return ""


static func _touches(one: Rect2, line: PackedVector2Array, half: float) -> bool:
	for i in line.size() - 1:
		for p: Vector2 in [line[i], (line[i] + line[i + 1]) / 2, line[i + 1]]:
			if p.distance_to(p.clamp(one.position, one.end)) < half:
				return true
	return false


static func in_land(p: Vector2) -> bool:
	return KINDLE.inside(p).distance_to(p) < 0.01


static func _edge(p: Vector2) -> String:
	if p.x > KINDLE.river_x(p.y) - KINDLE.RIVER_HALF - 5:
		return "The river is in the way."
	return "The mountain is in the way." if p.y < KINDLE.cliff(p.x) + 13 else "That is too close to the edge."


static func _big(words: String) -> String:
	return words[0].to_upper() + words.substr(1)


## Why a road or a channel can't be drawn through here, or "". Trees can be cut and torches may stand on a road.
static func no_line(p: Vector2, farm: RefCounted, wide: float) -> String:
	if not in_land(p):
		return _edge(p)
	if Rect2(KINDLE.CENTRE - Vector2(36, 18), Vector2(72, 46)).has_point(p):
		return "The campfire is in the way."
	for b: Dictionary in KINDLE.bushes:
		if Rect2(b.at - Vector2(25, 13), Vector2(50, 24)).grow(wide * 0.6).has_point(p):
			return "A berry bush is in the way."
	var all := everything(farm)
	for key: String in all:
		if kind(key) != "torch" and box(key, all[key]).grow(wide - 3).has_point(p):
			return _big(NAMES[kind(key)]) + " is in the way."
	return ""


## What stands under a finger or the crosshair, or "". The nearest when there are more.
static func under(p: Vector2, farm: RefCounted) -> String:
	var all := everything(farm)
	var best := ""
	for key: String in all:
		var room := box(key, all[key]).grow(7)
		room = room.grow_side(SIDE_TOP, 34 if kind(key) in ["home", "house"] else 14) # you point at the thing, not at its foot
		if room.has_point(p) and (best == "" or p.distance_to(all[key]) < p.distance_to(all[best])):
			best = key
	return best


static func move(key: String, to: Vector2, farm: RefCounted) -> void:
	to = to.round()
	match kind(key):
		"bed", "hole":
			farm.plots[number(key)].at = to
		"flower":
			farm.flowers[number(key)] = to
		"torch":
			farm.torches[number(key)] = to
		_:
			KINDLE.spots[key] = to
	farm.tell_land()


## Puts something new in the hollow, with what belongs to it.
static func put(key: String, at: Vector2, farm: RefCounted) -> void:
	KINDLE.spots[key] = at.round()
	for other: String in WITH.get(key, {}):
		KINDLE.spots[other] = (at + WITH[key][other]).round()
	farm.tell_land()
