extends RefCounted
## The same little random generator the browser concept uses, so every tree and leaf lands in the same spot.

var _s: int


func _init(seed_value: int) -> void:
	_s = seed_value


func next() -> float:
	_s = (_s + 0x6D2B79F5) & 0xFFFFFFFF
	var t := _mul(_s ^ (_s >> 15), 1 | _s)
	t = ((t + _mul(t ^ (t >> 7), 61 | t)) & 0xFFFFFFFF) ^ t
	return float((t ^ (t >> 14)) & 0xFFFFFFFF) / 4294967296.0


func pick(options: Array) -> Variant:
	return options[int(next() * options.size())]


static func _mul(a: int, b: int) -> int:
	return (a * b) & 0xFFFFFFFF
