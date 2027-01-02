extends RefCounted
## Where things may stand. You place everything yourself: this knows how much room each needs and what is in the way.
## A key is a name in KINDLE.spots, or "bed:3", "hole:0", "flower:2" and "torch:5" for what farm.gd counts. No drawing.

const KINDLE := preload("res://game/kindle.gd")
const NETS := preload("res://game/nets.gd")

## The ground it takes: half its width and depth, and how far the middle of that is above its foot.
const ROOM := {
	"home": [56, 26, 12], "house": [54, 26, 12], "table": [25, 11, 2], "chest": [18, 9, 2], "crate": [17, 9, 2], "stones": [30, 10, 2],
	"bag": [20, 10, 2], "birdhouse": [18, 8, 1], "board": [31, 9, 1], "pot": [30, 10, 0], "bowl": [17, 8, 0], "bed": [21, 16, 0],
	"hole": [19, 12, 0], "flower": [17, 10, 0], "torch": [6, 5, 0], "market": [36, 12, 2], "nursery": [56, 20, 10],
	"loom": [50, 20, 8], "spinda": [36, 12, 2], "shrine": [44, 15, 3], "honey": [38, 12, 2], "net": [16, 9, 0],
	"dojo": [64, 33, -34], "lab": [52, 18, 8], # the dojo lies in front of its back edge, and you walk on it
}
const NAMES := {
	"home": "your house", "house": "the farmhouse", "table": "the crafting table", "chest": "the chest", "crate": "the farm crate", "stones": "the minecart",
	"bag": "the bag", "birdhouse": "the birdhouse", "board": "the notice board", "pot": "the cooking pot", "bowl": "a bowl", "bed": "a crop field",
	"hole": "a berry plot", "flower": "a flower bed", "torch": "a torch", "market": "Meowth's Market", "nursery": "the nursery",
	"loom": "Bug's Loom", "spinda": "Spinda's Moves", "shrine": "the shrine", "honey": "The Honey Pot", "dojo": "the dojo", "lab": "the lab", "net": "a fishing net", "road": "this road", "fence": "a fence", "ring": "the circle round the fire", "mountain": "the mountain",
}
## What comes with a house the first time, and where it stands then. You can move it afterwards.
const WITH := {
	"home": {"table": Vector2(-60, 48), "chest": Vector2(54, 46)},
	"house": {"crate": Vector2(60, 38)},
}
## How many designs the player can choose from, for what has more than one. See designs.gd.
const LOOKS := {"cottage": 5, "stonehouse": 5, "house": 5, "bag": 2, "table": 3, "crate": 2, "birdhouse": 2, "flower": 2}
const TREE_ROOM := 14.0 # between a trunk and the ground that something takes
const TORCH_ROOM := 24.0 # between two torches


static func looks(model: String) -> int:
	return LOOKS.get(model, 1)


static func kind(key: String) -> String:
	return "bowl" if key.begins_with("bowl") else key.get_slice(":", 0)


static func number(key: String) -> int:
	return int(key.get_slice(":", 1))


static func box(key: String, at: Vector2) -> Rect2:
	var room: Array = ROOM[kind(key)]
	var big: float = KINDLE.BIG.get(kind(key), 1.0)
	return Rect2(at.x - room[0] * big, at.y - (room[1] + room[2]) * big, room[0] * 2 * big, room[1] * 2 * big)


## Everything that stands in the hollow: {key: place}.
static func everything(farm: RefCounted) -> Dictionary:
	var out := KINDLE.spots.duplicate()
	for i in farm.plots.size():
		out["%s:%d" % [farm.plots[i].kind, i]] = farm.plots[i].at
	for i in farm.flowers.size():
		out["flower:%d" % i] = farm.flowers[i]
	for i in farm.torches.size():
		out["torch:%d" % i] = farm.torches[i]
	for i in farm.nets.all.size():
		out["net:%d" % i] = farm.nets.all[i].at
	return out


## Where something ends up when you point here: a net jumps to the bank of the river.
static func settle(key: String, at: Vector2) -> Vector2:
	return NETS.bank(at.y) if kind(key) == "net" and NETS.by_water(at) else at


## Why this can't stand there, or "". `moving` is set for something that stands already: it is not in its own way.
static func why_not(key: String, at: Vector2, farm: RefCounted, moving := false) -> String:
	if kind(key) == "net":
		return _no_net(key, at, farm, moving)
	var boxes: Array[Rect2] = [box(key, at)]
	if not moving:
		for other: String in WITH.get(key, {}):
			boxes.append(box(other, at + WITH[key][other]))
	var others := everything(farm)
	if moving:
		others.erase(key)
	if kind(key) == "torch" and others.keys().any(func(other: String) -> bool: return kind(other) == "torch" and others[other].distance_to(at) < TORCH_ROOM):
		return "There is a torch here already."
	for one in boxes:
		var why := _in_way(one, farm)
		if why != "":
			return why
		for other: String in others:
			if one.intersects(box(other, others[other])):
				return _big(NAMES[kind(other)]) + " is in the way."
	return ""


## Nets stand in the river, at the near bank.
static func _no_net(key: String, at: Vector2, farm: RefCounted, moving: bool) -> String:
	if not NETS.by_water(at):
		return "A net stands in the river. Point at the water's edge."
	at = NETS.bank(at.y)
	for i: int in farm.nets.all.size():
		if (not moving or i != number(key)) and absf(farm.nets.all[i].at.y - at.y) < NETS.ROOM:
			return "There is a net here already."
	for line: PackedVector2Array in farm.ditches + farm.plans.ditch:
		if KINDLE.gap_to_line(line, at - Vector2(NETS.IN_WATER, 0)) < 26:
			return "The channel is in the way."
	return ""


## Roads are never in the way: they lie under everything (owner, 0.18.0).
static func _in_way(one: Rect2, farm: RefCounted) -> String:
	for corner: Vector2 in [one.position, Vector2(one.end.x, one.position.y), one.end, Vector2(one.position.x, one.end.y)]:
		if not in_land(corner):
			return _edge(corner)
	if one.intersects(Rect2(KINDLE.CENTRE - Vector2(36, 18), Vector2(72, 46))):
		return "The campfire is in the way."
	for b: Dictionary in KINDLE.bushes:
		if one.intersects(Rect2(b.at - Vector2(25, 13), Vector2(50, 24))):
			return "A berry bush is in the way."
	for line: PackedVector2Array in farm.ditches + farm.plans.ditch:
		if _touches(one, line, 10):
			return "The channel is in the way."
	for line: PackedVector2Array in farm.fences.map(func(f: Dictionary) -> PackedVector2Array: return f.line) + farm.plans.fence:
		if _touches(one, line, 4):
			return "A fence is in the way."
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


## Why a road or a channel can't be drawn through here, or "". Trees can be cut, and a road runs under everything else.
static func no_line(p: Vector2, farm: RefCounted, wide: float, road := false) -> String:
	if not in_land(p):
		return _edge(p)
	if road:
		return ""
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
		room = room.grow_side(SIDE_TOP, 42 if kind(key) in ["home", "house"] else 16) # you point at the thing, not at its foot
		if room.has_point(p) and (best == "" or p.distance_to(all[key]) < p.distance_to(all[best])):
			best = key
	return best


## The same for choosing another design: also a road, the circle round the fire and the mountain.
static func styled(p: Vector2, farm: RefCounted) -> String:
	var key := under(p, farm)
	if key != "":
		return key
	if p.y < KINDLE.cliff(p.x):
		return "mountain"
	if KINDLE.in_ring(p):
		return "ring"
	for id: String in KINDLE.made_roads:
		if KINDLE.on_road(id, p):
			return "road:" + id
	return ""


## What the remove tool would take away here: a field, a berry plot, a flower bed, "fence:1", "ditch:2" or "road:" and its name.
static func removable(p: Vector2, farm: RefCounted) -> String:
	var key := under(p, farm)
	var fence: int = farm.fence_at(p)
	if fence >= 0:
		return "fence:%d" % fence
	var on: int = farm.ditch_at(p)
	if on >= 0 and KINDLE.gap_to_line(farm.ditches[on], p) < 13: # right on the water, even close to a field
		return "ditch:%d" % on
	if kind(key) in ["bed", "hole", "flower"]:
		return key
	if key != "":
		return ""
	var ditch: int = farm.ditch_at(p)
	if ditch >= 0:
		return "ditch:%d" % ditch
	for id: String in KINDLE.made_roads:
		if KINDLE.on_road(id, p):
			return "road:" + id
	return ""


static func move(key: String, to: Vector2, farm: RefCounted) -> void:
	to = to.round()
	match kind(key):
		"bed", "hole":
			farm.plots[number(key)].at = to
		"flower":
			farm.flowers[number(key)] = to
		"torch":
			farm.torches[number(key)] = to
		"net":
			farm.nets.all[number(key)].at = NETS.bank(to.y)
		_:
			KINDLE.spots[key] = to
	farm.tell_land()


## Puts something new in the hollow, with what belongs to it.
static func put(key: String, at: Vector2, farm: RefCounted) -> void:
	KINDLE.spots[key] = at.round()
	for other: String in WITH.get(key, {}):
		KINDLE.spots[other] = (at + WITH[key][other]).round()
	farm.tell_land()
