extends RefCounted
## The time of day in Kindle Hollow and the light that goes with it. No drawing.

const HOUR := 40.0 # seconds, so a day takes 16 minutes
const START := 22.0 # you wake up at night
const MORNING := 7.0
const EVENING := 20.0
## Hour, how dark (0 to 1), brightness of the picture, colour of the light, glow of the sky.
const LIGHT := [
	[0.0, 1.0, 0.5, Color(1, 1, 1), Color(0, 0, 0)],
	[4.5, 1.0, 0.5, Color(1, 1, 1), Color(0, 0, 0)],
	[6.0, 0.55, 0.7, Color(1.12, 0.98, 0.98), Color(0.07, 0.03, 0.035)],
	[7.5, 0.12, 0.92, Color(1.28, 1.17, 1.0), Color(0.05, 0.03, 0)],
	[10.0, 0.0, 1.0, Color(1.38, 1.34, 1.16), Color(0, 0, 0)],
	[16.0, 0.0, 1.0, Color(1.38, 1.32, 1.12), Color(0, 0, 0)],
	[18.0, 0.12, 0.9, Color(1.36, 1.12, 0.86), Color(0.07, 0.03, 0)],
	[19.5, 0.5, 0.68, Color(1.16, 0.92, 0.88), Color(0.08, 0.02, 0.03)],
	[21.0, 1.0, 0.5, Color(1, 1, 1), Color(0, 0, 0)],
	[24.0, 1.0, 0.5, Color(1, 1, 1), Color(0, 0, 0)],
]

var hours := START # since the first midnight


func step(delta: float) -> void:
	hours += delta / HOUR


func hour() -> float:
	return fposmod(hours, 24.0)


func day() -> int:
	return int(hours / 24) + 1


func is_dark() -> bool:
	return hour() < 6 or hour() >= 20


## Such as "07:20", in steps of ten minutes.
func words() -> String:
	var minutes := int(hour() * 6) * 10
	return "%02d:%02d" % [minutes / 60, minutes % 60]


## Hours until you wake up: in the morning, or in the evening if you lie down by day.
func sleep_for() -> float:
	var until := EVENING if hour() >= MORNING and hour() < EVENING - 1 else MORNING
	return fposmod(until - hour(), 24.0)


## [how dark, brightness, colour of the light, glow] at an hour of the day.
static func light(at: float) -> Array:
	for i in LIGHT.size() - 1:
		if at <= LIGHT[i + 1][0]:
			var k := smoothstep(LIGHT[i][0], LIGHT[i + 1][0], at)
			return range(1, 5).map(func(n: int) -> Variant: return lerp(LIGHT[i][n], LIGHT[i + 1][n], k))
	return LIGHT[0].slice(1)
