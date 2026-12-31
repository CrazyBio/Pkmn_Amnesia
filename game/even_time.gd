extends RefCounted
## Turns measured frame times into the times the screen really shows: whole refreshes. On the Thor a frame is now and
## then reported as 24 to 29 ms while it was shown for 16.7 like the others. Moving by that makes you hop.

const LATE := 0.9 # only from this part of a refresh on, a frame counts as one refresh longer
const FADE := 0.97 # per frame. What is left over fades, or it would add up to a hop later

var _left := 0.0 # time measured but not handed out yet


func even(delta: float, refresh_rate: float) -> float:
	if refresh_rate < 20: # unknown
		return delta
	var refreshes := maxi(1, floori((delta + _left) * refresh_rate + 1 - LATE))
	var out := refreshes / refresh_rate
	_left = clampf(_left + delta - out, -1 / refresh_rate, 1 / refresh_rate) * FADE
	return out
