## Player-facing number formatting (GDD 12.3 / 14.4): 999, 1.23K ... 1.00Dc, then 1.25e36.
class_name NumberFormat
extends RefCounted

## Short-scale suffixes; index = power of 1000.
const SUFFIX := ["", "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No", "Dc"]

## Number Format setting "Scientific": 1000 and above always as 1.25e6 (GameSettings sets it).
static var scientific := false


## Formats a number with three significant digits and a suffix.
static func fmt(x: float) -> String:
	var ax := absf(x)
	if ax < 1000.0:
		if is_equal_approx(x, roundf(x)):
			return str(int(roundf(x)))
		if ax >= 100.0:
			return "%.0f" % x
		if ax >= 10.0:
			return _trim("%.1f" % x)
		return _trim("%.2f" % x)
	if scientific:
		return _sci(x)
	var e := int(floor(log(ax) / log(10.0) / 3.0 + 1e-12))
	if e < SUFFIX.size():
		var v := x / pow(1000.0, e)
		if absf(v) >= 999.5:
			e += 1
			if e >= SUFFIX.size():
				return _sci(x)
			v = x / pow(1000.0, e)
		return _sig3(v) + str(SUFFIX[e])
	return _sci(x)


## Three significant digits keeping trailing zeros (1.00, 12.3, 456).
static func _sig3(v: float) -> String:
	var av := absf(v)
	if av >= 100.0:
		return "%.0f" % v
	if av >= 10.0:
		return "%.1f" % v
	return "%.2f" % v


## Scientific form such as 1.25e36.
static func _sci(x: float) -> String:
	var ex := int(floor(log(absf(x)) / log(10.0) + 1e-12))
	var m := x / pow(10.0, ex)
	if absf(m) >= 9.995:
		m /= 10.0
		ex += 1
	return "%.2fe%d" % [m, ex]


## Removes trailing zeros and a trailing dot.
static func _trim(s: String) -> String:
	if s.contains("."):
		s = s.rstrip("0").rstrip(".")
	return s


## Whole number with thousands separators (e.g. 1,482) for counters such as kills.
static func grouped(n: int) -> String:
	var s := str(absi(n))
	var out := ""
	while s.length() > 3:
		out = "," + s.substr(s.length() - 3) + out
		s = s.substr(0, s.length() - 3)
	return ("-" if n < 0 else "") + s + out
