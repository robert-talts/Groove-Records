extends RefCounted
## A small chess engine: legal moves, check, mate, promotion and a minimax bot.
## Board is 64 strings: "" empty, uppercase white (KQRBNP), lowercase black.

const PV := {"p": 100, "n": 320, "b": 330, "r": 500, "q": 900, "k": 0}
const DIRS := {
	"n": [[-2, -1], [-2, 1], [-1, -2], [-1, 2], [1, -2], [1, 2], [2, -1], [2, 1]],
	"k": [[-1, -1], [-1, 0], [-1, 1], [0, -1], [0, 1], [1, -1], [1, 0], [1, 1]],
	"b": [[-1, -1], [-1, 1], [1, -1], [1, 1]],
	"r": [[-1, 0], [1, 0], [0, -1], [0, 1]],
	"q": [[-1, -1], [-1, 1], [1, -1], [1, 1], [-1, 0], [1, 0], [0, -1], [0, 1]],
}


static func start() -> Array:
	var b = []
	for c in "rnbqkbnrpppppppp":
		b.append(c)
	for i in 32:
		b.append("")
	for c in "PPPPPPPPRNBQKBNR":
		b.append(c)
	return b


static func is_w(c: String) -> bool:
	return c != "" and c == c.to_upper()


static func own(c: String, w: bool) -> bool:
	return c != "" and (is_w(c) if w else not is_w(c))


## mode: "" all moves, "caps" captures only, "att" attacked squares (pawn diagonals).
static func moves(b: Array, w: bool, mode := "") -> Array:
	var mv = []
	for i in 64:
		var c: String = b[i]
		if not own(c, w):
			continue
		var t = c.to_lower()
		var r = i >> 3
		var f = i & 7
		if t == "p":
			var d = -1 if w else 1
			var r1 = r + d
			if r1 < 0 or r1 > 7:
				continue
			if mode == "" and b[r1 * 8 + f] == "":
				mv.append([i, r1 * 8 + f])
				var r2 = r + 2 * d
				if (r == 6 if w else r == 1) and b[r2 * 8 + f] == "":
					mv.append([i, r2 * 8 + f])
			for df in [-1, 1]:
				var ff = f + df
				if ff < 0 or ff > 7:
					continue
				var j = r1 * 8 + ff
				if mode == "att" or (b[j] != "" and own(b[j], not w)):
					mv.append([i, j])
			continue
		var slide = t == "b" or t == "r" or t == "q"
		for dd in DIRS[t]:
			var rr = r + dd[0]
			var ff2 = f + dd[1]
			while rr >= 0 and rr < 8 and ff2 >= 0 and ff2 < 8:
				var j2 = rr * 8 + ff2
				if own(b[j2], w):
					break
				if mode != "caps" or b[j2] != "":
					mv.append([i, j2])
				if b[j2] != "" or not slide:
					break
				rr += dd[0]
				ff2 += dd[1]
	return mv


static func attacked(b: Array, sq: int, by_w: bool) -> bool:
	for m in moves(b, by_w, "att"):
		if m[1] == sq:
			return true
	return false


static func apply(b: Array, m: Array) -> Array:
	var n = b.duplicate()
	var c: String = n[m[0]]
	n[m[0]] = ""
	if c.to_lower() == "p" and (m[1] < 8 or m[1] > 55):
		c = "Q" if is_w(c) else "q"
	n[m[1]] = c
	return n


static func in_check(b: Array, w: bool) -> bool:
	var k = b.find("K" if w else "k")
	return k < 0 or attacked(b, k, not w)


static func legal(b: Array, w: bool) -> Array:
	return moves(b, w).filter(func(m): return not in_check(apply(b, m), w))


static func evaluate(b: Array) -> float:
	var v = 0.0
	for i in 64:
		var c: String = b[i]
		if c == "":
			continue
		var t = c.to_lower()
		var r = i >> 3
		var f = i & 7
		var cen = (3.5 - absf(3.5 - f)) + (3.5 - absf(3.5 - r))
		var s0 = PV[t] + (cen * 4 if t == "n" or t == "b" else ((6 - r if is_w(c) else r - 1) * 6 + cen if t == "p" else cen))
		v += -s0 if is_w(c) else s0
	return v


## Black maximises, white minimises.
static func search(b: Array, d: int, a: float, be: float, w: bool) -> float:
	var ms = legal(b, w)
	if ms.is_empty():
		return (100000.0 if w else -100000.0) if in_check(b, w) else 0.0
	if d == 0:
		return evaluate(b)
	ms.sort_custom(func(x, y): return (PV[b[x[1]].to_lower()] if b[x[1]] != "" else 0) > (PV[b[y[1]].to_lower()] if b[y[1]] != "" else 0))
	if not w:
		var v = -1e9
		for m in ms:
			v = maxf(v, search(apply(b, m), d - 1, a, be, true))
			a = maxf(a, v)
			if a >= be:
				break
		return v
	var v2 = 1e9
	for m in ms:
		v2 = minf(v2, search(apply(b, m), d - 1, a, be, false))
		be = minf(be, v2)
		if a >= be:
			break
	return v2


static func bot_move(b: Array, level: int) -> Array:
	var depth = 1 if level == 1 else 2
	var best = []
	var bv = -1e9
	for m in legal(b, false):
		var v = search(apply(b, m), depth - 1, -1e9, 1e9, true) + randf() * (60.0 if level == 1 else 15.0 if level == 2 else 4.0)
		if v > bv:
			bv = v
			best = m
	return best
