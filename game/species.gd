extends RefCounted
## Every creature in the game. Add one here, then give it a drawing in creature_art.gd.
## befriend: "feed" (offer a berry), "unhurt" (win before it lands a hit), "wait" (stand beside it 3 turns), "" (never)
## mood: 0 calm, 1 hostile

const DATA := {
	"keeper": {"name": "Keeper", "hp": 30, "power": 4, "mood": 2, "befriend": "", "color": Color("f2b84b")},
	"tufflo": {
		"name": "Tufflo", "hp": 18, "power": 3, "mood": 0, "befriend": "feed", "color": Color("4fb3a1"),
		"skill": "Woolguard", "skill_id": "guard", "blurb": "Halves team damage",
		"hint": "Offer it a glowberry",
	},
	"skerrit": {
		"name": "Skerrit", "hp": 12, "power": 4, "mood": 1, "befriend": "unhurt", "color": Color("e8743b"),
		"skill": "Slate Skim", "skill_id": "skim", "blurb": "Hits the nearest foe hard",
		"hint": "Beat it before it hurts anyone",
	},
	"ummel": {
		"name": "Ummel", "hp": 14, "power": 2, "mood": 0, "befriend": "wait", "color": Color("b79be8"),
		"skill": "Hush Chime", "skill_id": "chime", "blurb": "Freezes nearby foes",
		"hint": "Wait beside it for 3 turns",
	},
	"husk": {"name": "Husk", "hp": 9, "power": 3, "mood": 1, "befriend": "", "color": Color("6d6478")},
}
