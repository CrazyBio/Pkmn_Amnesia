extends RefCounted
## Which button of the console does what. The player can change that in the book (owner, 0.22.0). It is kept apart from
## the save, so a new game keeps your buttons. Everything on screen that names a button asks here. No drawing.

## What a button does: everything in `does` is on the same one. `pad` is where it starts.
const ROWS := {
	"act": {"does": ["act"], "pad": 0, "text": "Search, use, choose"},
	"back": {"does": ["back", "build"], "pad": 1, "text": "Build menu, go back"},
	"cut": {"does": ["cut"], "pad": 2, "text": "Cut, empty, second choice"},
	"y_button": {"does": ["y_button"], "pad": 3, "text": "Erase a plan, fourth attack"},
	"prev_tab": {"does": ["prev_tab"], "pad": 9, "text": "Pokédex, tab to the left"},
	"next_tab": {"does": ["next_tab"], "pad": 10, "text": "Skills, tab to the right"},
	"bag": {"does": ["bag", "skip"], "pad": 6, "text": "Bag, skip a scene"},
	"party": {"does": ["party"], "pad": 4, "text": "Your Pokémon"},
}
const NAMES := {0: "A", 1: "B", 2: "X", 3: "Y", 4: "Select", 6: "Start", 7: "L3", 8: "R3", 9: "L1", 10: "R1"}
const ATTACKS := ["act", "back", "cut", "y_button"] # the four buttons for attacks, in the order of moves.gd

static var file := "user://amnesia_buttons.json"
static var pads := {} # row -> number of the button


static func label(row: String) -> String:
	return NAMES[pads.get(row, ROWS[row].pad)]


static func read() -> void:
	pads = {}
	var saved: Variant = JSON.parse_string(FileAccess.get_file_as_string(file)) if FileAccess.file_exists(file) else null
	var fine: bool = saved is Dictionary and ROWS.keys().all(func(row: String) -> bool: return saved.get(row) is float and NAMES.has(int(saved[row])))
	for row: String in ROWS:
		pads[row] = int(saved[row]) if fine else ROWS[row].pad
	if fine and ROWS.keys().any(func(row: String) -> bool: return pads.values().count(pads[row]) > 1): # never two on one button
		for row: String in ROWS:
			pads[row] = ROWS[row].pad
	_apply()


static func _write() -> void:
	var out := FileAccess.open(file, FileAccess.WRITE)
	if out == null:
		push_error("Could not save the buttons: %s" % error_string(FileAccess.get_open_error()))
		return
	out.store_string(JSON.stringify(pads))


static func can_be(button: int) -> bool:
	return NAMES.has(button)


## Puts something on another button. What was on that one comes on the old button.
static func bind(row: String, button: int) -> String:
	var old: int = pads[row]
	var other := ""
	for one: String in ROWS:
		if one != row and pads[one] == button:
			other = one
			pads[one] = old
	pads[row] = button
	_apply()
	_write()
	return "%s: %s.%s" % [NAMES[button], ROWS[row].text, "" if other == "" else " %s is now: %s." % [NAMES[old], ROWS[other].text]]


static func reset() -> void:
	for row: String in ROWS:
		pads[row] = ROWS[row].pad
	_apply()
	_write()


## Tells Godot. Only the buttons of the console change; the keys of a keyboard stay.
static func _apply() -> void:
	for row: String in ROWS:
		for action: String in ROWS[row].does:
			for event in InputMap.action_get_events(action):
				if event is InputEventJoypadButton:
					InputMap.action_erase_event(action, event)
			var press := InputEventJoypadButton.new()
			press.device = -1
			press.button_index = pads[row] as JoyButton
			InputMap.action_add_event(action, press)
