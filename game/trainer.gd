extends RefCounted
## The trainer in the overworld, seen from the front, back or side. About 64 units tall, feet at the origin.
## Each part is drawn as an ink outline first and then in colour, so parts stay readable where they overlap.
## No state: the caller keeps `step` (walk cycles covered) and `pace` (0 standing to 1 walking).

const PEN := preload("res://game/pen.gd")

enum View { FRONT, BACK, SIDE }

const OUTLINE := 0.95
const INK := Color("17110f")
const HAIR := Color("30262b")
const HAIR_DARK := Color("211a1e")
const HAIR_LIGHT := Color("5b474a")
const SKIN := Color("f0bb90")
const SKIN_DARK := Color("d3946c")
const CLOTH := Color("7a644e")
const CLOTH_DARK := Color("574637")
const CLOTH_LIGHT := Color("9a8063")
const SHIRT := Color("35524e")
const TROUSERS := Color("34434d")
const TROUSERS_DARK := Color("27333b")
const BOOT := Color("5a3d2b")
const BOOT_DARK := Color("432d20")
const SCARF := Color("b04a37")
const SCARF_DARK := Color("85342a")
const SCARF_LIGHT := Color("d26a4e")

const STANCE := 0.34 # the part of a cycle that a foot is on the ground
const REACH_ACROSS := 9.5
const REACH_ALONG := 5.5 # towards or away from the viewer the legs look shorter


static func view_for(heading: Vector2, now: View) -> View:
	var lead := absf(heading.x) - absf(heading.y)
	if absf(lead) < 0.2 and (now == View.SIDE or (now == View.BACK) == (heading.y < 0)):
		return now # close to a diagonal: don't flicker
	return View.SIDE if lead > 0 else (View.BACK if heading.y < 0 else View.FRONT)


static func reach(heading: Vector2) -> float:
	return lerpf(REACH_ALONG, REACH_ACROSS, absf(heading.x))


## Ground covered per walk cycle.
static func stride(heading: Vector2) -> float:
	return 2 * reach(heading) / STANCE


## Where a foot is: x along the heading, y off the ground.
static func foot(cycle: float, far: float) -> Vector2:
	var u := fposmod(cycle, 1.0)
	if u < STANCE:
		return Vector2(lerpf(far, -far, u / STANCE), 0)
	var k := (u - STANCE) / (1 - STANCE)
	return Vector2(lerpf(-far, far, k * k * (3 - 2 * k)), -sin(k * PI) * 5.5)


static func draw(c: PEN, view: View, heading: Vector2, step: float, pace: float, t: float) -> void:
	var far := reach(heading)
	var feet: Array[Vector2] = []
	for i in 2:
		var f := foot(step + i * 0.5, far) * pace
		var rest := Vector2(-2.0 + i * 4, -1.2 * i) if view == View.SIDE else Vector2(-4.2 + i * 8.4, 0)
		feet.append(rest * (1.0 if view != View.SIDE else 1 - pace * 0.7) + heading * f.x + Vector2(0, f.y))
	var bob := -cos(TAU * 2 * (step - STANCE / 2)) * 1.1 * pace + sin(t * 1.9) * 0.35 * (1 - pace)
	var swing := cos(TAU * (step - STANCE / 2 + 0.25)) * pace # arms, against the legs
	var blink := fmod(t, 3.7) < 0.12
	match view:
		View.FRONT:
			_front(c, feet, bob, swing, pace, t, blink)
		View.BACK:
			_back(c, feet, bob, swing, pace, t)
		View.SIDE:
			c.save()
			var d := -1.0 if heading.x < 0 else 1.0
			c.scale(d, 1)
			for i in 2:
				feet[i].x *= d
			_side(c, feet, bob, -swing, pace, t, blink)
			c.restore()


## Seen from the side, for the title and the cutscene: hip height, lean (back is negative), then where each foot is.
const POSES := {
	"lie": [5.6, -1.5, 17.0, 0.0, 14.0, -0.4],
	"sit": [6.2, 0.0, 16.0, 0.0, 18.6, -1.0],
	"stand": [20.0, 0.0, -2.0, 0.0, 2.0, -1.2],
	"stoop": [15.0, 0.85, -4.0, 0.0, 5.0, -1.0],
	"crouch": [10.0, 0.22, 9.0, 0.0, -5.0, -1.0],
}


static func ease_io(k: float) -> float:
	k = clampf(k, 0.0, 1.0)
	return k * k * (3.0 - 2.0 * k)


static func blend(a: String, b: String, k: float) -> Array:
	var out := []
	for i in 6:
		out.append(lerpf(POSES[a][i], POSES[b][i], k))
	return out


## One of the poses, looking to the right. Options: t time, shut (eyes), pace and step as in draw(),
## hands (where the near and the far hand are), wood (branches carried), held (draws what is in the hands).
static func act(c: PEN, pose: Array, o: Dictionary) -> void:
	var t: float = o.get("t", 0.0)
	var pace: float = o.get("pace", 0.0)
	var step: float = o.get("step", 0.0)
	var feet := [Vector2(pose[2], pose[3]), Vector2(pose[4], pose[5])]
	for i in 2:
		feet[i] = feet[i].lerp(foot(step + i * 0.5, REACH_ACROSS), pace)
	var hip := Vector2(0, -pose[0] - cos(TAU * 2 * (step - STANCE / 2)) * 1.1 * pace + sin(t * 1.9) * 0.4 * (1 - pace))
	var body := Transform2D(pose[1], hip) * Transform2D(0, Vector2(0, 20)) # the parts are drawn for a hip at -20
	var shoulder := body * Vector2(0.4, -31.5)
	var swing := cos(TAU * (step - STANCE / 2 + 0.25)) * pace
	var hands: Array = o.get("hands", [body * Vector2(0.6 - swing * 8, -18.4), body * Vector2(3 + swing * 8, -18.4)])
	_long_arm(c, shoulder + Vector2(1.4, 0), hands[1], CLOTH_DARK)
	_long_leg(c, hip + Vector2(0.8, 0), feet[1], TROUSERS_DARK)
	_long_leg(c, hip + Vector2(-0.4, 0), feet[0], TROUSERS)
	c.save()
	c.translate(hip.x, hip.y)
	c.rotate(pose[1])
	c.translate(0, 20)
	_side_body(c, pace * 2.4 + sin(t * 2.2) * 0.4)
	c.restore()
	for i: int in o.get("wood", 0):
		var at: Vector2 = (hands[0] + hands[1]) / 2 + Vector2(i % 3 * 2 - 1, -2 - i * 2.3)
		var way := Vector2(15 - i % 2 * 2, -1.5 + i % 3 * 1.6)
		_part(c, [["line", [at - way, at + way], 2.6, [Color("7a5c3e"), Color("8d7150"), Color("5d4630")][i % 3]], ["+line", [at - way * 0.8 - Vector2(0, 0.6), at + way * 0.5 - Vector2(0, 0.6)], 0.6, Color("b89468")]])
	if o.has("held"):
		o.held.call(c, hands)
	_long_arm(c, shoulder, hands[0], CLOTH)
	c.save()
	c.translate(hip.x, hip.y)
	c.rotate(pose[1])
	c.translate(0, 20)
	_side_scarf(c, pace, t)
	_side_head(c, o.get("shut", false) or fmod(t, 3.7) < 0.12)
	c.restore()


## Two bones of a given length that reach from one point to another, bent towards `side`.
static func _joint(from: Vector2, to: Vector2, bone: float, side: Vector2) -> Vector2:
	var way := to - from
	var out := way.orthogonal().normalized()
	if out.dot(side) < 0:
		out = -out
	return from + way / 2 + out * sqrt(maxf(bone * bone - way.length_squared() / 4, 0))


static func _long_arm(c: PEN, shoulder: Vector2, hand: Vector2, color: Color) -> void:
	hand = shoulder + (hand - shoulder).limit_length(17)
	var elbow := _joint(shoulder, hand, 8.0, Vector2(-0.6, 1))
	_part(c, [["oval", hand.x, hand.y, 2.7, 2.7, SKIN]])
	var cuff := hand - elbow.direction_to(hand) * 2.4
	_part(c, [["line", [shoulder, elbow, cuff], 5.2, color]])
	var across := elbow.direction_to(hand).orthogonal() * 1.9
	_part(c, [["+line", [cuff - across, cuff + across], 1.0, color.darkened(0.3)]])


static func _long_leg(c: PEN, hip: Vector2, sole: Vector2, color: Color) -> void:
	var ankle := sole + Vector2(0, -3.4)
	var knee := _joint(hip, ankle, 9.2, Vector2(1, -0.2))
	_part(c, [["line", [hip, knee, ankle], 6.4, color], ["+line", [hip.lerp(knee, 0.15) + Vector2(-0.8, 1.2), knee + Vector2(-1.2, 0.6)], 0.8, color.darkened(0.25)]])
	_boot(c, ankle, true)

# --- Views ---

static func _front(c: PEN, feet: Array[Vector2], bob: float, swing: float, pace: float, t: float, blink: bool) -> void:
	for i: int in ([0, 1] if feet[0].y < feet[1].y else [1, 0]):
		_leg(c, Vector2(-3.8 + i * 7.6, -20 + bob), feet[i], false, TROUSERS)
	c.save()
	c.translate(swing * 0.4, bob)
	_fixed(c, "front_body", func(c: PEN) -> void:
		_part(c, [["smooth", [[-10, -34], [10, -34], [12, -20], [9, -14], [3, -15.5], [-3, -15.5], [-9, -14], [-12, -20]], CLOTH_DARK]])
		_part(c, [["smooth", [[-7, -37], [7, -37], [8, -27], [7.2, -17], [-7.2, -17], [-8, -27]], SHIRT],
			["+line", [[-6.4, -20], [6.4, -20]], 2.4, BOOT], ["+oval", 0, -20, 1.7, 1.5, Color("c9a35a")],
			["+line", [[0, -31], [0, -22.5]], 0.7, Color("27403c")]]))
	for side: float in [-1.0, 1.0]:
		_arm(c, [[side * 9.5, -32], [side * 12, -25], [side * 11.6, -17.5 + side * swing * 3.6]], CLOTH)
	for side: float in [-1.0, 1.0]:
		var hem := sin(t * 2.2 + side) * 0.4 + side * swing * 0.8
		var flap := [[side * 2.6, -36.5], [side * 8.4, -36.5], [side * 12.4, -31], [side * 13.8, -22 + hem], [side * 11.8, -20 + hem],
			[side * 10.2, -21.8 + hem], [side * 8.2, -18.4 + hem], [side * 6.4, -21 + hem], [side * 4.8, -20 + hem], [side * 3.4, -28]]
		_part(c, [["sharp", flap, CLOTH],
			["+line", [[side * 11.2, -31], [side * 11.8, -24 + hem]], 1.5, CLOTH_LIGHT],
			["+line", [[side * 4.6, -31], [side * 6, -23.5 + hem]], 1.1, CLOTH_DARK],
			["+line", [[side * 8, -32], [side * 8.9, -25 + hem]], 0.8, CLOTH_DARK]])
	_part(c, [["+line", [[7.4, -27], [10, -25.4]], 0.7, CLOTH_LIGHT], ["+line", [[7.8, -25], [9.8, -27.4]], 0.7, CLOTH_LIGHT]]) # a mended tear
	_tail(c, Vector2(4.4, -35), Vector2(sin(t * 2.4) * 0.8 - swing, 12))
	_fixed(c, "front_scarf", func(c: PEN) -> void:
		_part(c, [["oval", 0, -36.4, 9.2, 3.9, SCARF], ["+line", [[-7.2, -35.4], [-2, -33.8], [4, -34.2]], 1.0, SCARF_DARK],
			["+line", [[-6.6, -37.4], [0, -36.2], [6.6, -37.4]], 0.9, SCARF_LIGHT], ["+oval", 4.6, -35.2, 2.5, 2.3, SCARF_DARK], ["+oval", 4.4, -35.6, 1.9, 1.6, SCARF]]))
	c.translate(-swing * 0.3, bob * 0.3)
	_fixed(c, "front_head%s" % blink, func(c: PEN) -> void:
		_part(c, [["oval", -11.2, -47, 2.3, 2.9, SKIN_DARK], ["oval", 11.2, -47, 2.3, 2.9, SKIN_DARK]])
		_part(c, [["smooth", [[-10.8, -52], [0, -58], [10.8, -52], [10.6, -45], [6.4, -39.6], [0, -37.8], [-6.4, -39.6], [-10.6, -45]], SKIN],
			["+oval", -7, -43.2, 2.1, 1.2, Color(0.88, 0.42, 0.32, 0.35)], ["+oval", 7, -43.2, 2.1, 1.2, Color(0.88, 0.42, 0.32, 0.35)],
			["+line", [[-1.3, -41.2], [0.2, -40.8], [1.5, -41.3]], 0.75, Color("9c5a44")], ["+line", [[0.3, -43.6], [0.7, -43.2]], 0.7, SKIN_DARK]])
		for side: float in [-1.0, 1.0]:
			_eye(c, side * 4.5, -46, 1.75, blink)
			_part(c, [["+line", [[side * 2.8, -49.9], [side * 6.4, -50.1]], 0.9, HAIR_DARK]])
		_part(c, [["sharp", [[-12.4, -43.6], [-13.6, -50], [-12.6, -56], [-15, -58.6], [-9.8, -61], [-9, -65], [-4, -63.6], [0.6, -67.4], [3.2, -63.8],
				[8.6, -64.6], [9.6, -60.8], [14.6, -59], [12.8, -55], [13.6, -50], [12.4, -43.6], [10.4, -46.4], [9.6, -50.6], [7.6, -47.6], [5.4, -51.8],
				[2.4, -47.4], [0.2, -52], [-3.2, -48], [-5.2, -52], [-8, -47.4], [-9.6, -51], [-10.4, -46.4]], HAIR]])
		_shine(c, [[-8.6, -56.6], [-4.6, -59.2], [0.4, -60], [5.4, -59], [8.8, -56.4]])
		_part(c, [["+line", [[-5.2, -53.6], [-4.2, -57]], 0.8, HAIR_DARK], ["+line", [[5.4, -53.4], [5, -56.6]], 0.8, HAIR_DARK], ["+line", [[0.2, -53.8], [0.6, -57.4]], 0.8, HAIR_DARK]]))
	c.restore()


static func _back(c: PEN, feet: Array[Vector2], bob: float, swing: float, pace: float, t: float) -> void:
	for i: int in ([0, 1] if feet[0].y < feet[1].y else [1, 0]):
		_leg(c, Vector2(-3.8 + i * 7.6, -20 + bob), feet[i], false, TROUSERS_DARK)
	c.save()
	c.translate(-swing * 0.4, bob)
	for side: float in [-1.0, 1.0]:
		_arm(c, [[side * 9.5, -32], [side * 12, -25], [side * 11.6, -17.5 - side * swing * 3.6]], CLOTH_DARK)
	var h := sin(t * 2.2) * 0.4 - absf(swing) * 0.8 * pace
	var s := swing * 1.1
	_part(c, [["sharp", [[-8.4, -36.6], [8.4, -36.6], [12.4, -31], [14, -22 + h], [12.4 + s, -17.6 + h], [10 + s, -19.8 + h], [7.4 + s, -14.8 + h], [4.4 + s, -18 + h],
			[1.4 + s, -13.6 + h], [-1.6 + s, -17.2 + h], [-5 + s, -14 + h], [-7.6 + s, -18.4 + h], [-11 + s, -16.4 + h], [-14, -22 + h], [-12.4, -31]], CLOTH],
		["+line", [[-10.6, -31], [-11.4, -22 + h]], 1.6, CLOTH_LIGHT],
		["+line", [[-4.4, -31], [-5 + s * 0.6, -19 + h]], 1.0, CLOTH_DARK], ["+line", [[4.6, -31], [5 + s * 0.6, -19.4 + h]], 1.0, CLOTH_DARK],
		["+line", [[0.4, -29], [1 + s * 0.6, -18 + h]], 0.8, CLOTH_DARK], ["+line", [[10.4, -30], [11.2, -21.6 + h]], 1.4, CLOTH_DARK],
		["+smooth", [[3.2, -27.6], [9, -28], [9.4, -22.6], [3.6, -22.2]], CLOTH_LIGHT],
		["+line", [[2.6, -26], [4.2, -26]], 0.6, INK], ["+line", [[8.2, -24.6], [10, -24.7]], 0.6, INK],
		["+line", [[5.6, -28.6], [5.6, -27]], 0.6, INK], ["+line", [[7.4, -23.2], [7.5, -21.7]], 0.6, INK]])
	_tail(c, Vector2(-3.6, -35), Vector2(-2.4 + sin(t * 2.4) * 0.9 + swing, 13))
	_tail(c, Vector2(-1.4, -35), Vector2(1.6 + sin(t * 2.1 + 1) * 0.9 + swing, 9.5))
	_fixed(c, "back_scarf", func(c: PEN) -> void:
		_part(c, [["oval", 0, -36.6, 9.2, 3.8, SCARF], ["+line", [[-6.8, -35.6], [0, -34.4], [6.8, -35.6]], 1.0, SCARF_DARK], ["+oval", -2.6, -35, 2.4, 2.1, SCARF_LIGHT]]))
	c.translate(swing * 0.3, bob * 0.3)
	_fixed(c, "back_head", func(c: PEN) -> void:
		_part(c, [["oval", -11.4, -47, 2.2, 2.8, SKIN_DARK], ["oval", 11.4, -47, 2.2, 2.8, SKIN_DARK]])
		_part(c, [["sharp", [[-11.6, -43], [-13.6, -49.6], [-12.6, -56], [-15, -58.6], [-9.8, -61], [-9, -65], [-4, -63.6], [-0.6, -67.4], [3.2, -63.8], [8.6, -64.6],
				[9.6, -60.8], [14.6, -59], [12.8, -55], [13.6, -49.6], [11.6, -43], [9, -41.4], [7.6, -38], [4.6, -40.6], [2.2, -36.8], [-0.8, -40.2], [-3.6, -37], [-5.6, -40.6], [-8.6, -38.6], [-9, -41.6]], HAIR],
			["+line", [[-8, -45.4], [-7, -41.8]], 0.9, HAIR_DARK], ["+line", [[-2.6, -46], [-2.8, -40.6]], 0.9, HAIR_DARK], ["+line", [[3.4, -46], [3.2, -40.8]], 0.9, HAIR_DARK],
			["+line", [[8.6, -45.4], [7.6, -41.4]], 0.9, HAIR_DARK]])
		_shine(c, [[-9, -55.4], [-5, -58.6], [0, -59.6], [5, -58.6], [9, -55.4]])
		_part(c, [["+oval", 0.4, -61.6, 1.6, 0.8, HAIR_DARK]]))
	c.restore()


## Looks to the right.
static func _side(c: PEN, feet: Array[Vector2], bob: float, swing: float, pace: float, t: float, blink: bool) -> void:
	c.save()
	c.translate(pace * 0.8, bob)
	_arm(c, [[1, -32], [1.6 - swing * 4, -25.4], [3 - swing * 8.6, -18.6 - absf(swing) * 1.4]], CLOTH_DARK)
	c.restore()
	_leg(c, Vector2(0.6, -20 + bob), feet[1], true, TROUSERS_DARK)
	_leg(c, Vector2(-0.4, -20 + bob), feet[0], true, TROUSERS)
	c.save()
	c.translate(pace * 0.8, bob)
	var trail := pace * 2.4 + sin(t * 2.2) * 0.4
	_side_shirt(c)
	_arm(c, [[-0.6, -32], [-1.4 + swing * 4, -25.4], [0.2 + swing * 8.6, -18.6 - absf(swing) * 1.4]], CLOTH)
	_side_cloak(c, trail)
	_side_scarf(c, pace, t)
	c.translate(0, bob * 0.3)
	_side_head(c, blink)
	c.restore()


static func _side_body(c: PEN, trail: float) -> void:
	_side_shirt(c)
	_side_cloak(c, trail)


static func _side_shirt(c: PEN) -> void:
	_fixed(c, "side_body", func(c: PEN) -> void:
		_part(c, [["smooth", [[-4.6, -37], [4.6, -37], [6.4, -28], [5.6, -17], [-5, -17], [-6.4, -27]], SHIRT], ["+line", [[-4.6, -20], [5.2, -20]], 2.4, BOOT]]))


static func _side_cloak(c: PEN, trail: float) -> void:
	_part(c, [["sharp", [[-4.4, -37], [4.4, -37], [6.8, -31], [7, -23.6], [4.8, -21], [3.2, -23.4], [0.8, -19.6], [-1.6, -22], [-4 - trail * 0.5, -17], [-6.4 - trail * 0.7, -19.4],
			[-9 - trail, -15.6], [-10.6 - trail, -20], [-8.6, -30]], CLOTH],
		["+line", [[-6.6, -30.6], [-8.4 - trail * 0.8, -20.6]], 1.6, CLOTH_DARK], ["+line", [[4.6, -31], [4.9, -24.6]], 1.4, CLOTH_LIGHT],
		["+line", [[-2.2, -32], [-3.4 - trail * 0.4, -21.6]], 0.9, CLOTH_DARK], ["+line", [[1.4, -32], [1.2, -23]], 0.8, CLOTH_DARK]])


static func _side_scarf(c: PEN, pace: float, t: float) -> void:
	_tail(c, Vector2(-5.6, -36), Vector2(-3.6 - pace * 6 + sin(t * 2.4) * 0.8, 10.5 - pace * 4 + sin(t * 9) * pace))
	_fixed(c, "side_scarf", func(c: PEN) -> void:
		_part(c, [["oval", 0.2, -36.6, 7.6, 3.8, SCARF], ["+line", [[-5, -35.6], [1, -34.2], [6, -35.6]], 1.0, SCARF_DARK], ["+line", [[-4.6, -37.8], [1, -36.4], [6, -37.8]], 0.9, SCARF_LIGHT],
			["+oval", -5, -36, 2.2, 2.0, SCARF_LIGHT]]))


static func _side_head(c: PEN, blink: bool) -> void:
	_fixed(c, "side_head%s" % blink, func(c: PEN) -> void:
		_part(c, [["smooth", [[-6, -56], [4, -57.6], [10.6, -53], [11.2, -48.4], [12.6, -45.6], [10.8, -44], [9.6, -40.4], [4.6, -38], [-3, -39], [-8, -46]], SKIN],
			["+oval", 6.4, -42.8, 2.1, 1.2, Color(0.88, 0.42, 0.32, 0.35)], ["+line", [[8.4, -41], [10, -41.3]], 0.75, Color("9c5a44")]])
		_eye(c, 7.4, -46.2, 1.55, blink)
		_part(c, [["+line", [[5.8, -50], [9.2, -50.2]], 0.9, HAIR_DARK]])
		_part(c, [["sharp", [[-3, -44.4], [-4.2, -39.6], [-6.8, -41.6], [-8.6, -38], [-10, -42], [-13.6, -42], [-12.6, -46.6], [-15.4, -50], [-12.6, -53.6], [-14.4, -58.4], [-9, -60.2], [-8, -64.8],
				[-3, -63.4], [0, -67.4], [3.4, -63.4], [8.4, -63], [9.2, -59.4], [13.4, -56.8], [11.8, -53], [11.6, -48.6], [9, -52], [6.6, -48.4], [4.4, -52.4], [2.4, -47.4], [0.2, -50.4]], HAIR],
			["+line", [[-9.4, -48], [-9.4, -43.4]], 0.9, HAIR_DARK], ["+line", [[-5.8, -48.4], [-5.8, -43.4]], 0.9, HAIR_DARK], ["+line", [[4.6, -53.8], [4.2, -57]], 0.8, HAIR_DARK]])
		_part(c, [["oval", -1.2, -45.8, 1.9, 2.5, SKIN], ["+oval", -1.0, -45.6, 0.9, 1.4, SKIN_DARK]])
		_shine(c, [[-9.4, -55.2], [-5.4, -58.4], [-0.4, -59.6], [4.6, -58.6], [7.8, -56]]))


# --- Parts ---

static var _pictures := {}


## Parts that never change shape are drawn once and stamped from then on.
static func _fixed(c: PEN, key: String, painter: Callable) -> void:
	if not _pictures.has(key):
		var pen := PEN.new()
		painter.call(pen)
		_pictures[key] = pen.mesh()
	c.stamp(_pictures[key])


## Draws every view once, so nothing has to be made at the first step.
static func prepare() -> void:
	for way: Array in [[View.FRONT, Vector2.DOWN], [View.BACK, Vector2.UP], [View.SIDE, Vector2.RIGHT]]:
		for t: float in [0.0, 1.0]:
			draw(PEN.new(), way[0], way[1], 0.0, 1.0, t)


static func _leg(c: PEN, hip: Vector2, sole: Vector2, sideways: bool, color: Color) -> void:
	var ankle := sole + Vector2(0, -3.4)
	var bend := 2.6 + maxf(0, -sole.y) * 0.5 if sideways else 0.0
	var knee := (hip + ankle) / 2 + Vector2(bend, 0)
	_part(c, [["line", [hip, knee, ankle], 6.4, color], ["+line", [hip + Vector2(-1.4, 2), knee + Vector2(-1.4, 0)], 0.8, color.darkened(0.25)]])
	_boot(c, ankle, sideways)


static func _boot(c: PEN, ankle: Vector2, sideways: bool) -> void:
	c.save()
	c.translate(ankle.x, ankle.y)
	_fixed(c, "boot%s" % sideways, func(c: PEN) -> void:
		if sideways:
			_part(c, [["smooth", [[-3, -2.6], [2.8, -2.6], [3.4, 0.2], [6.8, 1.6], [6.8, 3.4], [-3, 3.4]], BOOT],
				["+line", [[-2, -2], [2.2, -2]], 1.5, CLOTH_LIGHT], ["+line", [[-2.2, 2.9], [6, 2.9]], 0.9, BOOT_DARK]])
		else:
			_part(c, [["smooth", [[-3, -2.6], [3, -2.6], [3.9, 1.8], [2.6, 3.8], [-2.6, 3.8], [-3.9, 1.8]], BOOT],
				["+line", [[-2.2, -2], [2.2, -2]], 1.5, CLOTH_LIGHT], ["+line", [[-2.4, 3.1], [2.4, 3.1]], 0.9, BOOT_DARK]]))
	c.restore()

static func _arm(c: PEN, joints: Array, color: Color) -> void:
	var hand: Array = joints[2]
	_part(c, [["oval", hand[0], hand[1] + 2.9, 2.6, 2.7, SKIN], ["+line", [[hand[0] - 0.4, hand[1] + 3.6], [hand[0] - 0.4, hand[1] + 4.9]], 0.6, SKIN_DARK]])
	_part(c, [["line", joints, 5.2, color], ["+line", [[hand[0] - 1.9, hand[1] - 0.6], [hand[0] + 1.9, hand[1] - 0.6]], 1.0, color.darkened(0.3)]])


## A loose end of the scarf, with a frayed tip.
static func _tail(c: PEN, from: Vector2, way: Vector2) -> void:
	var across := way.orthogonal().normalized() * 2.1
	var tip := from + way
	var middle := from + way * 0.5 + across * 0.35
	_part(c, [["sharp", [from + across * 0.8, middle + across, tip + across * 1.25, tip + way.normalized() * -1.2 + across * 0.3, tip + way.normalized() * 0.9 - across * 0.2,
			tip - way.normalized() * 0.8 - across * 0.7, tip - across * 1.2, middle - across, from - across * 0.8], SCARF],
		["+line", [from + way * 0.2 - across * 0.3, tip - way * 0.2 - across * 0.3], 0.8, SCARF_DARK]])


static func _eye(c: PEN, x: float, y: float, w: float, blink: bool) -> void:
	if blink:
		_part(c, [["+line", [[x - w, y + 0.6], [x + w, y + 0.6]], 0.9, INK]])
		return
	_part(c, [["+oval", x, y, w + 0.35, 2.95, Color("fff6ea")], ["+oval", x + 0.1, y + 0.1, w * 0.86, 2.6, Color("33221c")],
		["+oval", x + 0.1, y + 1.2, w * 0.6, 1.2, Color("7a4c32")], ["+oval", x + 0.55, y - 1.0, 0.62, 0.8, Color.WHITE],
		["+line", [[x - w, y - 2.4], [x, y - 3], [x + w, y - 2.4]], 0.9, INK]])


static func _shine(c: PEN, points: Array) -> void:
	_part(c, [["+line", points, 1.9, HAIR_LIGHT], ["+line", points.slice(1, 4), 0.8, Color("7d6463")]])


## Shapes: oval x y rx ry colour, line points width colour, smooth or sharp points colour.
## With a + they are details: no outline of their own.
static func _part(c: PEN, shapes: Array) -> void:
	for s: Array in shapes:
		match s[0]:
			"oval":
				c.ellipse(s[1], s[2], s[3] + OUTLINE, s[4] + OUTLINE, INK)
			"line":
				c.line(s[1], s[2] + OUTLINE * 2, INK)
			"smooth", "sharp":
				for grown in Geometry2D.offset_polygon(_points(s), OUTLINE, Geometry2D.JOIN_ROUND if s[0] == "smooth" else Geometry2D.JOIN_MITER):
					c.poly(Array(grown), INK)
	for s: Array in shapes:
		match (s[0] as String).trim_prefix("+"):
			"oval":
				c.ellipse(s[1], s[2], s[3], s[4], s[5])
			"line":
				c.line(s[1], s[2], s[3])
			_:
				c.poly(Array(_points(s)), s[2])


static func _points(s: Array) -> PackedVector2Array:
	var raw := PackedVector2Array()
	for p: Variant in s[1]:
		raw.append(p if p is Vector2 else Vector2(p[0], p[1]))
	if (s[0] as String).ends_with("sharp"):
		return raw
	var out := PackedVector2Array()
	var n := raw.size()
	for i in n:
		for k in 4:
			out.append(raw[i].cubic_interpolate(raw[(i + 1) % n], raw[i - 1], raw[(i + 2) % n], k / 4.0))
	return out
