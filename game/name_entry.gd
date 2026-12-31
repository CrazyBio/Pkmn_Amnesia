extends RefCounted
## The name keyboard: which keys there are, where they sit, and what they do. Works by touch, gamepad and real keys.

const MAX := 12
const LETTERS := "ABCDEFGHIJKLMNOPQRSTUVWXYZ-'"
const AREA := Rect2(14, 88, 384, 258)
const GAP := 6.0

var text := ""
var cursor := 0
var show_cursor := false # only once someone uses the gamepad or arrow keys
var keys: Array[Dictionary] = [] # {id, label, box}


func _init() -> void:
	var cell := Vector2((AREA.size.x - GAP * 6) / 7, (AREA.size.y - GAP * 4) / 5)
	for i in LETTERS.length():
		_add(LETTERS[i], LETTERS[i], i % 7, i / 7, 1, cell)
	_add(" ", "Space", 0, 4, 2, cell)
	_add("del", "Delete", 2, 4, 2, cell)
	_add("ok", "That's me", 4, 4, 3, cell)


func _add(id: String, label: String, column: int, row: int, span: int, cell: Vector2) -> void:
	var at := AREA.position + Vector2(column, row) * (cell + Vector2(GAP, GAP))
	keys.append({"id": id, "label": label, "box": Rect2(at, Vector2(cell.x * span + GAP * (span - 1), cell.y))})


## Returns true when the name is finished.
func press(id: String) -> bool:
	if id == "ok":
		text = text.strip_edges()
		return text != ""
	if id == "del":
		text = text.left(-1)
	elif text.length() < MAX:
		var starts_word := text == "" or text[-1] in " -'"
		text += id.to_upper() if starts_word else id.to_lower()
		if text == " ":
			text = ""
	return false


## Key under a touch, or "". Touches in the gaps go to the nearest key.
func key_at(at: Vector2) -> String:
	for i in keys.size():
		if keys[i].box.grow(GAP / 2).has_point(at):
			cursor = i
			show_cursor = false
			return keys[i].id
	return ""


func move(dir: Vector2) -> void:
	if not show_cursor:
		show_cursor = true
		return
	var from: Vector2 = keys[cursor].box.get_center()
	var best := cursor
	var best_cost := INF
	for i in keys.size():
		var d: Vector2 = keys[i].box.get_center() - from
		if i == cursor or d.dot(dir) <= 4:
			continue
		var cost := absf(d.x) * (1 if dir.x else 3) + absf(d.y) * (1 if dir.y else 3)
		if cost < best_cost:
			best_cost = cost
			best = i
	cursor = best
