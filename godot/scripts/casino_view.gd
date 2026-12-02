extends Pix
## Inside the Huis van Geluk: poker table, blackjack table, slot machines and the Don's booth.

var pl: Dictionary
const WINS := [26.0, 88.0, 152.0]   # left edge of each window (40 wide)
const CHANDELIERS := [64.0, 160.0]
var win_walkers := []


func click(p: Vector2) -> Dictionary:
	if p.x < 26 and p.y > 44 and p.y < 112:
		return {"to": Vector2(10, 116), "act": "cexit"}
	if p.x >= 124 and p.x <= 196 and p.y >= 96 and p.y <= 126:
		return {"to": Vector2(160, 130), "act": "bj"}
	if p.x >= 26 and p.x <= 104 and p.y >= 96 and p.y <= 128:
		return {"to": Vector2(64, 134), "act": "poker"}
	if p.x >= 196 and p.y >= 62 and p.y <= 108:
		return {"to": Vector2(214, 112), "act": "boss"}
	if p.x >= 106 and p.x <= 128 and p.y >= 74 and p.y <= 102:
		return {"to": Vector2(117, 106), "act": "slots"}
	return {"to": Vector2(clampf(p.x, 8, 248), clampf(p.y, 104, 142)), "act": ""}


func _process(dt: float) -> void:
	tp += dt
	# bikes and boats passing outside the windows
	if randf() < dt * 0.5:
		var d = 1 if randf() < 0.5 else -1
		win_walkers.append({"k": "bike" if randf() < 0.6 else "boat", "d": d, "p": 0.0 if d > 0 else 1.0, "v": 0.07 + randf() * 0.06, "c": ["#ff4fd8", "#4ff3ff", "#ffb24f", "#e8e4dc"].pick_random()})
	for w in win_walkers:
		w.p += w.d * w.v * dt * (0.4 if w.k == "boat" else 1.0)
	win_walkers = win_walkers.filter(func(w): return w.p >= 0 and w.p <= 1)
	queue_redraw()


## The casino crowd, from the townsfolk sheet: 9 the boss, 10 Don Vinnie, 11 a goon,
## 12 the slick one with the cigar, 13 the dealer. Falls back to the old look without the sheet.
func _mafia(pp: int, x: float, y: float, face := 0) -> void:
	if people_tex() == null:
		_mob(x, y, "#e0ac69", pp == 10)
		return
	person({"kind": "human", "spr": 1, "pp": pp, "face": face}, x, y)
	# the slick one's cigar smoke curls up
	if pp == 12:
		for k in 2:
			var q = fmod(tp * 0.6 + k * 0.5, 1.0)
			draw_circle(Vector2(x + 5 + sin(q * 6.0 + k) * 1.5, y - 9 - q * 10.0), 0.8 + q * 1.5, Color(0.85, 0.85, 0.9, 0.45 * (1.0 - q)))


## A tall arched window onto the canal: gold frame, mullions, and red velvet curtains.
func _window(wx: float, f: float) -> void:
	var w = 40.0
	var gold = C("#c8a040")
	R(wx - 2, 12, w + 4, 52, C("#1a0608"))
	canal_view(wx, 18, w, 44, f, win_walkers)
	# arched top: the frame curves in at the corners
	for k in 6:
		var inset = [6, 4, 3, 2, 1, 0][k]
		R(wx, 12 + k, w, 1, C("#1a0608"))
		R(wx + inset, 12 + k, w - inset * 2, 1, C("#2a3a5a").lerp(C("#ffd27a"), 0.25) if f > 0.72 else C("#6a9ac8"))
	R(wx - 2, 11, w + 4, 1, gold)
	R(wx - 2, 12, 2, 52, gold); R(wx + w, 12, 2, 52, gold); R(wx - 3, 62, w + 6, 3, gold)
	R(wx + w / 2 - 1, 14, 2, 48, gold); R(wx, 38, w, 1, gold)
	Rf(wx + 2, 19, 1, 16, Color(1, 1, 1, 0.25)); Rf(wx + 4, 19, 1, 8, Color(1, 1, 1, 0.18))
	# curtains gathered at the sides, tied back with gold cord
	for side in [-1, 1]:
		var cx = wx - 4 if side < 0 else wx + w - 3
		R(cx, 9, 7, 58, C("#7a0a1a"))
		for k in 3:
			R(cx + 1 + k * 2, 9, 1, 58, C("#5a0814"))
		R(cx - (0 if side < 0 else 1), 40, 8, 2, gold)
	R(wx - 6, 8, w + 12, 3, C("#5a0814")); R(wx - 6, 8, w + 12, 1, gold)


## A neon sign in a dark box on the wall, flickering now and then.
func _neon_sign(cx: float, y: float, s: String, tube: Color, txt: Color) -> void:
	var w = 8.0 + s.length() * 5.0
	R(cx - w / 2, y - 1, w, 12, C("#05060c")); R(cx - w / 2, y - 1, w, 1, tube.darkened(0.3))
	var fl = fmod(tp * 1.1 + cx, 9.0) < 0.12
	text(cx, y + 8, s, 7, txt if not fl else txt.darkened(0.6), true, 0.0, tube)
	glow(cx, y + 5, w * 0.7, tube, 0.2 if not fl else 0.05)


func _mob(x: float, y: float, skin: String, white := false) -> void:
	person({"kind": "cyborg", "shirt": "#e8e4dc" if white else "#1c1c24", "skin": skin, "hair": "#141414"}, x, y)
	var hc = C("#e8e4dc") if white else C("#141414")
	R(x - 3, y - 14, 6, 1, hc); R(x - 2, y - 16, 4, 2, hc); Rf(x - 2, y - 14 - T, 4, T, C("#111") if white else C("#8a1a1a"))


func _draw() -> void:
	var f: float = Game.dayf()
	var gold = C("#c8a040")
	var gold_hi = C("#ffe08a")
	# damask wallpaper: deep burgundy with a gold diamond motif and fine pinstripes
	R(0, 0, 256, 80, C("#2a0a12"))
	for x in range(0, 256, 4):
		R(x, 6, 1, 74, C("#320d17"))
	for x in range(0, 256, 14):
		for yy in range(10, 78, 14):
			var ox = 7 if (yy / 14) % 2 else 0
			var dx = x + ox
			R(dx + 3, yy, 1, 1, C("#5a1a26")); R(dx + 2, yy + 1, 3, 1, C("#5a1a26")); R(dx + 1, yy + 2, 5, 1, C("#4a1420"))
			R(dx + 2, yy + 3, 3, 1, C("#5a1a26")); R(dx + 3, yy + 4, 1, 1, C("#6a2430"))
	# crown moulding
	R(0, 0, 256, 5, C("#1a0608")); R(0, 4, 256, 1, gold); R(0, 6, 256, 1, C("#7a5a20"))
	for x in range(2, 256, 6):
		R(x, 2, 2, 1, C("#5a3a14"))
	# arched windows onto the canal, with gold frames and red velvet curtains tied back
	for wx in WINS:
		_window(wx, f)
	# gold pilasters between the windows
	for px in [18, 78, 144, 206]:
		R(px, 7, 6, 73, C("#3a1018")); R(px + 1, 7, 4, 73, C("#4a1420")); R(px + 1, 7, 1, 73, gold); R(px + 4, 7, 1, 73, C("#7a5a20"))
		R(px - 1, 7, 8, 3, gold); R(px - 1, 76, 8, 4, gold); R(px, 77, 6, 1, gold_hi)
	# wood wainscot with panels and a brass rail
	R(0, 80, 256, 20, C("#3a1e10"))
	for x in range(0, 256, 16):
		R(x + 1, 82, 14, 16, C("#4a2814")); R(x + 2, 83, 12, 1, C("#5a3418")); R(x + 2, 96, 12, 1, C("#2a140a"))
	R(0, 80, 256, 1, gold); R(0, 81, 256, 1, C("#7a5a20"))
	# casino carpet: wine red with gold lozenges and teal flecks
	R(0, 100, 256, 44, C("#3a0c18"))
	for yy in range(100, 144, 8):
		for x in range(0, 256, 8):
			var o = 4 if (yy / 8) % 2 else 0
			var cx = x + o
			R(cx + 3, yy + 2, 2, 1, C("#7a5a20")); R(cx + 2, yy + 3, 4, 2, C("#5a1424")); R(cx + 3, yy + 3, 2, 2, C("#a07a2a"))
			R(cx + 3, yy + 5, 2, 1, C("#7a5a20"))
			R(cx, yy + 7, 1, 1, C("#1a6a6a"))
	R(0, 100, 256, 1, C("#1a0608"))
	# neon signs mounted on the wall above each table
	_neon_sign(64, 66, "POKER", C("#5dff9a"), C("#c6ffd8"))
	_neon_sign(160, 66, "BLACKJACK", C("#ff3a3a"), C("#ffd27a"))
	# two crystal chandeliers
	for ch in CHANDELIERS:
		R(ch, 0, 1, 7, gold)
		R(ch - 8, 7, 17, 2, gold); R(ch - 5, 9, 11, 2, gold); R(ch - 2, 11, 5, 2, gold)
		for k in 6:
			var tw = 0.6 + 0.4 * sin(tp * 3.0 + k * 1.7 + ch)
			R(ch - 7 + k * 3, 9 + (k % 2), 1, 2, Color(1, 0.95, 0.75, tw))
		R(ch, 13, 1, 2, C("#ffe9a8"))
		glow(ch, 9, 30, C("#ffdc96"), 0.3)
	# the exit
	R(2, 50, 14, 50, C("#1a0c06")); R(3, 52, 12, 48, C("#3a1e10")); R(4, 54, 10, 20, C("#4a2814")); R(4, 76, 10, 20, C("#4a2814")); R(12, 74, 1, 3, gold)
	R(2, 44, 14, 5, C("#05060c")); text(9, 48.5, "EXIT", 4, C("#ff4a4a"))
	# the Don's booth: a red velvet alcove with gold trim
	R(212, 60, 44, 40, C("#5a0a14")); R(212, 60, 44, 1, gold)
	for k in range(214, 256, 6):
		R(k, 61, 1, 39, C("#4a0810"))
	# slot machines
	for sx in [108, 118]:
		R(sx, 78, 9, 22, gold); R(sx + 1, 79, 7, 20, C("#7a1a1a")); R(sx + 2, 82, 5, 5, C("#111"))
		for k in 3:
			Rf(sx + 2 + k * 1.67, 83.5, 1.33, 2, [C("#ff4a4a"), C("#ffd27a"), C("#5dff9a"), C("#4ff3ff")][int(tp * (6 + k) + sx) % 4])
		R(sx + 9, 82, 1, 6, C("#888")); R(sx + 9, 81, 1, 1, C("#ff3a3a"))
		R(sx + 1, 78, 7, 1, Color.from_hsv(fmod(tp * 0.5 + sx * 0.1, 1.0), 0.7, 1.0))
	var items = []
	items.append([118, func():
		draw_set_transform(Vector2(64, 116), 0, Vector2(36, 11)); draw_circle(Vector2.ZERO, 1, C("#3a1e10")); draw_set_transform(Vector2(64, 115), 0, Vector2(33, 9)); draw_circle(Vector2.ZERO, 1, C("#0e6a3a")); draw_set_transform(Vector2.ZERO)
		for k in 5:
			R(56 + k * 3, 113, 2, 3, C("#f4f1e8"))])
	items.append([121, func():
		R(124, 108, 72, 3, C("#3a1e10")); R(126, 111, 68, 10, C("#0e6a3a")); R(124, 121, 72, 2, C("#3a1e10")); text(160, 119, "PAYS 3 TO 2", 3, C("#e0c060"))])
	# round the poker table: the slick one, the boss, a goon and another boss type
	for m in [[38, 113, 12, 3], [90, 113, 9, 2], [52, 108, 11, 0], [76, 108, 9, 0]]:
		items.append([m[1], _mafia.bind(m[2], m[0], m[1], m[3])])
	items.append([106, _mafia.bind(13, 160, 106, 0)])
	items.append([101, func():
		_mafia(10, 224, 98, 0)
		R(206, 96, 36, 5, C("#2a1a10")); R(206, 96, 36, 1, C("#c8a040"))])
	items.append([116, _mafia.bind(11, 198, 116, 0)])
	items.append([116, _mafia.bind(11, 250, 116, 0)])
	if pl.walk_on:
		items.append([pl.pos.y, func(): hero(pl, pl.pos.x, pl.pos.y, pl.face if pl.moving else 0)])
	items.sort_custom(func(a, b): return a[0] < b[0])
	for it in items:
		it[1].call()
	draw_rect(Rect2(0, 0, 256, 144), Color(0.35, 0.15, 0.24, 0.1))
	screen_fx(0.5)


func lights() -> Array:
	return [[64, 10, 70, C("#ffdc96"), 0.7], [160, 10, 70, C("#ffdc96"), 0.7], [64, 70, 30, C("#5dff9a"), 0.5], [160, 70, 36, C("#ff3a3a"), 0.55],
		[46, 40, 26, C("#8cd2ff"), 0.25], [108, 40, 26, C("#8cd2ff"), 0.25], [172, 40, 26, C("#8cd2ff"), 0.25],
		[13, 46, 14, C("#ff3a3a"), 0.6], [117, 86, 18, Color.from_hsv(fmod(tp * 0.5, 1.0), 0.8, 1.0), 0.6], [224, 80, 30, C("#ff8a3d"), 0.35]]


func ambient() -> Color:
	return Color(0.78, 0.72, 0.78)
