extends RefCounted
## Wild Pokémon that come for what you made: bugs for the berry trees, normal ones for the crops, rock and ground ones
## once the cave is open. They walk about for a while. Give one something to eat and it may stay. No drawing.

const KINDLE := preload("res://game/kindle.gd")
const CAMP := preload("res://game/camp.gd")
const FARM := preload("res://game/farm.gd")

const EVERY := 15.0
## The chance that one comes (owner, 0.22.0): for each berry tree and each field where something grows, and for each
## Pokémon that mines. For the bee it is for each flower bed, and ten of those count.
const PER := {"bug": 0.025, "normal": 0.025, "rock": 0.05, "bee": 0.01}
const KINDS := {
	"bug": [10, 13, 165, 265, 543],
	"normal": [52, 440, 190, 327, 531],
	"rock": [74, 95, 207, 299, 524],
	"bee": [FARM.COMBEE],
}
const WORDS := {"bug": "Something rustles in the berry trees.", "normal": "Something walks between the crops.", "rock": "Something heavy moves through the hollow.", "bee": "Something hums between the flowers."}
const STAYS := 75.0 # seconds that it walks about
const SPEED := 46.0
const EAT_TIME := 2.6
const REACH := 42.0
const FAR := 190.0

enum Phase { NONE, ROAMING, EATING, JOINING, LEAVING }

var kind := ""
var phase: Phase = Phase.NONE
var time := 0.0
var dex := 0
var at := Vector2.ZERO
var heading := Vector2.DOWN
var moving := false
var feasts := false # it got Forest Stew
var dice := RandomNumberGenerator.new()

var _clock := 0.0
var _goal := Vector2.ZERO
var _pause := 0.0
var _likes: Array = [] # the trees, beds or flowers it goes to


static func make(what: String) -> RefCounted:
	var out: RefCounted = load("res://game/wild.gd").new()
	out.kind = what
	return out


func here() -> bool:
	return phase != Phase.NONE


## Whether there is a reason for this kind to come.
func draws(farm: FARM, miners: int) -> bool:
	match kind:
		"bug":
			return not _growing(farm, "hole").is_empty()
		"normal":
			return not _growing(farm, "bed").is_empty()
		"bee":
			return not farm.flowers.is_empty()
	return miners > 0


## Every place that draws this kind: the trees, the crops, the flowers, or the foot of the mountain. A bowl with honey
## near one of them makes it come more often (owner, 0.22.0). `miners` is 0 until the cave is open.
func places(farm: FARM, miners: int) -> Array:
	match kind:
		"bug":
			return _growing(farm, "hole")
		"normal":
			return _growing(farm, "bed")
		"bee":
			return Array(farm.flowers)
	return [Vector2(KINDLE.MINE_X, KINDLE.cliff(KINDLE.MINE_X) + 40)] if miners > 0 else []


## The places of one kind where something grows.
static func _growing(farm: FARM, plot: String) -> Array:
	return farm.plots.filter(func(p: Dictionary) -> bool: return p.kind == plot and p.what != "").map(func(p: Dictionary) -> Vector2: return p.at)


## That one comes, each time the clock goes round.
func chance(farm: FARM, camp: CAMP = null, miners := 1) -> float:
	if not draws(farm, miners):
		return 0.0
	var many: int = farm.blooming() if kind == "bee" else miners if kind == "rock" else places(farm, miners).size()
	return PER[kind] * many + (camp.lured(places(farm, miners)) if camp != null else 0.0)


## `owned` holds everyone you have. Returns "came", "caught", "left" or "".
func step(delta: float, farm: FARM, miners: int, camp: CAMP, player: Vector2, owned: Array) -> String:
	time += delta
	moving = false
	if draws(farm, miners):
		_clock += delta
		if _clock >= EVERY:
			_clock -= EVERY
			var left: Array = KINDS[kind].filter(func(n: int) -> bool: return n not in owned)
			if phase == Phase.NONE and not left.is_empty() and dice.randf() < chance(farm, camp, miners):
				var bowl := camp.sweetest(places(farm, miners))
				if bowl >= 0: # whoever comes for honey licks some of it up
					camp.bowls[bowl].honey -= 1
				look_round(farm)
				appear(left[dice.randi_range(0, left.size() - 1)])
				return "came"
	else:
		_clock = 0.0
	match phase:
		Phase.ROAMING:
			_pause -= delta
			if _pause <= 0 and _move(_goal, SPEED, delta):
				_pause = dice.randf_range(1.2, 3.5)
				_goal = _spot()
			if player.distance_to(at) < REACH: # it stops and looks at you
				moving = false
				heading = at.direction_to(player)
			if time > STAYS:
				_go(Phase.LEAVING)
				_goal = at + Vector2(FAR, 0).rotated(dice.randf_range(0, TAU))
		Phase.EATING:
			if time > EAT_TIME:
				var stays := dice.randf() < camp.trust(feasts)
				_go(Phase.JOINING if stays else Phase.LEAVING)
				_goal = at + Vector2(FAR, 0).rotated(dice.randf_range(0, TAU))
				return "caught" if stays else "left"
		Phase.JOINING:
			if _move(player + Vector2(34 * signf(at.x - player.x), 4), 90, delta):
				heading = at.direction_to(player)
			if time > 4:
				_go(Phase.NONE)
		Phase.LEAVING:
			_move(_goal, 95, delta)
			if time > 2:
				_go(Phase.NONE)
	return ""


## Where it likes to be, as the farm is now.
func look_round(farm: FARM) -> void:
	_likes = Array(farm.flowers) if kind == "bee" else _growing(farm, "hole" if kind == "bug" else "bed") if kind in ["bug", "normal"] else []


func appear(number: int) -> void:
	dex = number
	at = _spot()
	_goal = _spot()
	_pause = 1.0
	_go(Phase.ROAMING)


func can_feed(player: Vector2) -> bool:
	return phase == Phase.ROAMING and player.distance_to(at) < REACH


## Any berry or wheat will do. Forest Stew makes it trust you sooner (owner, 0.22.0).
func feed(player: Vector2, stew := false) -> void:
	feasts = stew
	heading = at.direction_to(player)
	_go(Phase.EATING)


func shown() -> float:
	match phase:
		Phase.NONE:
			return 0.0
		Phase.ROAMING:
			return clampf(time / 1.0, 0, 1)
		Phase.JOINING:
			return clampf((4 - time) / 0.6, 0, 1)
		Phase.LEAVING:
			return clampf((2 - time) / 0.8, 0, 1)
	return 1.0


## Somewhere it likes to be, where it can stand.
func _spot() -> Vector2:
	var out := KINDLE.START
	var liked: Vector2 = _likes[dice.randi_range(0, _likes.size() - 1)] if not _likes.is_empty() else KINDLE.START
	match kind:
		"bug":
			out = liked + Vector2(dice.randf_range(-26, 26), dice.randf_range(12, 26))
		"normal":
			out = liked + Vector2(29, dice.randf_range(-22, 22))
		"bee":
			out = liked + Vector2(dice.randf_range(-20, 20), 12)
		"rock": # anywhere in the open: by the mountain, the fire or the road
			var places := [Vector2(KINDLE.MINE_X, 235), KINDLE.CENTRE + Vector2(0, 110), Vector2(1000, 540), Vector2(500, 330), Vector2(1080, 420)]
			out = places[dice.randi_range(0, places.size() - 1)] + Vector2(dice.randf_range(-60, 60), dice.randf_range(-24, 24))
	return KINDLE.inside(KINDLE.keep_off(out))


func _go(next: Phase) -> void:
	phase = next
	time = 0.0


func _move(to: Vector2, speed: float, delta: float) -> bool:
	if at.distance_to(to) < 5:
		return true
	var was := at
	at = KINDLE.toward(at, to, speed * delta)
	if at.distance_to(was) < speed * delta * 0.2: # stuck behind something: somewhere else, then
		return true
	moving = true
	heading = at.direction_to(to)
	return false
