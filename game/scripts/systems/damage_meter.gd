## Damage dealt per source in one run (DPS meter, GDD 12.2): run totals and the rate over the last seconds of fighting.
class_name DamageMeter
extends RefCounted

## Seconds of fighting the current rate looks back on (one bucket per second of game time).
const WINDOW_S := 10
## Source keys that are not army forms.
const MOUSE := "mouse"
const CARDS := "cards"
const EXECUTE := "execute"
## Source id of the hero skill Nova.
const NOVA := "nova"

var total: Dictionary = {}   # source -> damage dealt this run
var _ring: Array[Dictionary] = []   # finished seconds, newest last: source -> damage in that second
var _cur: Dictionary = {}
var _acc := 0.0


## Credits damage to a source: "mouse", an army form key ("fire", "fire+", "fire+water"), "cards" or "execute".
func add(src: String, d: float) -> void:
	if src == "" or d <= 0.0:
		return
	total[src] = float(total.get(src, 0.0)) + d
	_cur[src] = float(_cur.get(src, 0.0)) + d


## Advances the fight clock (call only while enemies are on the field, so breaks do not thin the rate).
func tick(dt: float) -> void:
	_acc += dt
	while _acc >= 1.0:
		_acc -= 1.0
		_ring.append(_cur)
		_cur = {}
		if _ring.size() > WINDOW_S:
			_ring.pop_front()


## Damage per second of a source over the last WINDOW_S seconds of fighting.
func rate(src: String) -> float:
	if _ring.is_empty():
		return 0.0
	var sum := 0.0
	for b in _ring:
		sum += float(b.get(src, 0.0))
	return sum / _ring.size()


## Every source that dealt damage, strongest first: {src, total, dps, share (of the run's damage)}.
func rows() -> Array[Dictionary]:
	var all := 0.0
	for src: String in total:
		all += float(total[src])
	var out: Array[Dictionary] = []
	for src: String in total:
		out.append({"src": src, "total": float(total[src]), "dps": rate(src), "share": float(total[src]) / all if all > 0.0 else 0.0})
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return float(a["total"]) > float(b["total"]) or (float(a["total"]) == float(b["total"]) and str(a["src"]) < str(b["src"])))
	return out


## Meter source of a damage-over-time key on an enemy ("fire+", "fire+water~fire", "fire~air+"): the form that applied it.
static func dot_source(key: String) -> String:
	var k := key
	if k.begins_with("fire~"):   # Eternal Fire: an Air form's burn
		k = k.substr(5)
	return k.get_slice("~", 0)
