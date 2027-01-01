extends RefCounted
## The first Pokémon to come to the fire, without any drawing. Bring it berries, then keep still.
## Walking near it builds up fright. Too much, and it runs back into the dark for a while. Nothing is ever lost.

const KINDLE := preload("res://game/kindle.gd")
const EEVEE := 133

enum Phase { HIDDEN, EYES, ARRIVING, WATCHING, CREEPING, EATING, JOINING, FRIEND, FLEEING }

const DARK := KINDLE.CENTRE + Vector2(-196, -112) # among the trees, but on screen from the fire
const EDGE := KINDLE.CENTRE + Vector2(-115, -82)
const BESIDE := 40.0
const SHY := [Phase.ARRIVING, Phase.WATCHING, Phase.CREEPING, Phase.EATING]
const HINT_EVERY := 18.0
const WANDER := 64.0 # units a second
const FURTHEST := 580.0 # ten metres from a road, with FARM.METRE units in each

var phase: Phase = Phase.HIDDEN
var time := 0.0 # in this phase
var at := DARK
var heading := Vector2.DOWN
var moving := false
var fright := 0.0 # runs away at 1
var berries: Variant = null # a Vector2 once they are on the ground
var dice := RandomNumberGenerator.new()

var _lines: Array = [] # [text, seconds left]
var _was_moving := false
var _side := -1.0 # of you
var _pace := 0.0
var _goal := KINDLE.START
var _rest := 4.0 # seconds that it still sits
var _stuck := 0.0


## Already a friend: starts beside you.
func join(player: Vector2) -> void:
	at = KINDLE.keep_off(player + Vector2(-BESIDE, 5))
	_side = -1.0
	_go(Phase.FRIEND)


func visible() -> bool:
	return phase not in [Phase.HIDDEN, Phase.EYES]


## 0 in the dark, 1 in sight.
func shown() -> float:
	if phase in [Phase.JOINING, Phase.FRIEND]:
		return 1.0
	return clampf(at.distance_to(DARK) / 45.0, 0, 1) if visible() else 0.0


func line() -> String:
	return "" if _lines.is_empty() else _lines[0][0]


func berries_left() -> int:
	if berries == null:
		return 0
	return ceili(5 * (1 - time / 3.6)) if phase == Phase.EATING else 5


func wants_berries() -> bool:
	return berries == null and phase in [Phase.ARRIVING, Phase.WATCHING, Phase.FLEEING]


## Puts berries down for it, on its side of you.
func feed(player: Vector2) -> void:
	berries = KINDLE.keep_off(player + (EDGE - player).limit_length(54))
	_say("Now keep still.", 5)


## Returns true at the moment it becomes your friend.
func step(delta: float, player: Vector2, walking: bool) -> bool:
	time += delta
	moving = false
	if not _lines.is_empty():
		_lines[0][1] -= delta
		if _lines[0][1] <= 0:
			_lines.pop_front()
	if phase in SHY:
		_feel(delta, player, walking)
	match phase:
		Phase.HIDDEN:
			if time > 9:
				_go(Phase.EYES)
		Phase.EYES:
			if time > 3:
				_go(Phase.ARRIVING)
				_say("Something small steps to the edge of the light.", 5)
		Phase.ARRIVING:
			if _move(EDGE, 62, delta):
				_go(Phase.WATCHING)
		Phase.WATCHING:
			_look_at(player)
			if berries != null:
				if time > 1:
					_go(Phase.CREEPING)
			elif _lines.is_empty() and fmod(time, HINT_EVERY) > 3 and fmod(time, HINT_EVERY) < 3.2:
				_say("It looks hungry. Berries grow on the bushes to the east. Put some down near the fire.", 6)
		Phase.CREEPING:
			if fright < 0.3 and fmod(time, 1.9) < 0.8:
				if _move(berries, 54, delta):
					_go(Phase.EATING)
					_say("It eats. One eye stays on you.", 3.4)
			else:
				_look_at(player)
		Phase.EATING:
			if time > 3.6:
				berries = null
				_was_moving = true
				_go(Phase.JOINING)
		Phase.JOINING:
			if _follow(player, delta):
				_go(Phase.FRIEND)
				_say("It sits down beside you, warm against your leg.", 5)
				_lines.append(["Eevee. You know its name, and not why.", 6.0])
				return true
		Phase.FRIEND:
			_wander(player, delta)
		Phase.FLEEING:
			if _move(DARK, 170, delta) and time > 5:
				_go(Phase.ARRIVING)
				_say("It's back. Keep still this time.", 4)
	return false


func _go(next: Phase) -> void:
	phase = next
	time = 0.0


func _say(text: String, seconds: float) -> void:
	_lines = [[text, seconds]]


func _feel(delta: float, player: Vector2, walking: bool) -> void:
	var near := 180.0 if phase in [Phase.CREEPING, Phase.EATING] else 110.0
	if walking and at.distance_to(player) < near:
		fright += delta * 1.5
	else:
		fright = maxf(fright - delta * 0.6, 0)
	if fright >= 1:
		fright = 0.0
		_go(Phase.FLEEING)
		_say("Too fast. It slips back into the dark.", 4)


## Comes to sit at your side. It only changes sides once it is well past you, and gathers speed. True once it is there.
func _follow(player: Vector2, delta: float) -> bool:
	if (at.x - player.x) * _side < -24:
		_side = -_side
	var spot: Vector2 = KINDLE.keep_off(player + Vector2(_side * BESIDE, 5))
	var gap := at.distance_to(spot)
	if gap < (6.0 if _was_moving else 20.0):
		_was_moving = false
		_pace = 0.0
		_look_at(player)
		return true
	_was_moving = true
	_pace = move_toward(_pace, clampf(gap * 2.6, 30, 190), 700 * delta)
	_move(spot, _pace, delta)
	return false


## Walks about in the hollow by itself, a while here and a while there. It looks up when you come near.
func _wander(player: Vector2, delta: float) -> void:
	if _rest > 0:
		_rest -= delta
		if at.distance_to(player) < 70:
			_look_at(player)
		if _rest <= 0:
			_goal = _somewhere()
			_stuck = 0.0
		return
	var was := at
	var there := _move(_goal, WANDER, delta)
	_stuck = _stuck + delta if at.distance_to(was) < WANDER * delta * 0.3 else 0.0
	if there or _stuck > 0.4:
		moving = false
		_rest = dice.randf_range(2, 8)


## A place to go to, mostly near a road, and with the whole way there less than FURTHEST from one.
func _somewhere() -> Vector2:
	for i in 24:
		var to := KINDLE.inside(KINDLE.keep_off(KINDLE.inside(at + Vector2.from_angle(dice.randf() * TAU) * dice.randf_range(70, 380))))
		var near := 30 + pow(dice.randf(), 2) * (FURTHEST - 130)
		if [0.34, 0.67, 1.0].all(func(k: float) -> bool: return KINDLE.off_road(at.lerp(to, k)) < (near if k == 1.0 else FURTHEST - 100)):
			return to
	return KINDLE.START


func _look_at(p: Vector2) -> void:
	if at.distance_to(p) > 4:
		heading = at.direction_to(p)


func _move(to: Vector2, speed: float, delta: float) -> bool:
	var way := to - at
	if way.length() < 4:
		return true
	_look_at(to)
	moving = true
	at = KINDLE.inside(KINDLE.toward(at, to, speed * delta))
	return false
