extends Pix
## The canal street outside the shop: houses, the shop front, bike lane and canal.

const SW := 1200.0
const DOORX := 325.0
const HOUSE := ["#5a2a24", "#3a2a22", "#6a3a2a", "#2a3446", "#e8dcc0", "#7a4a3a", "#24343a", "#8a5a3a"]

var pl: Dictionary
var cam_x = 0.0
var houses: Array = []
var bikes: Array = []
var walkers: Array = []
var bike_t = 0.0
var walk_t = 0.0


func _ready() -> void:
	var x = -4.0
	var i = 0
	while x < SW:
		if x >= 252 and x < 346:
			x = 346
			continue
		var w = 30.0 + (i * 7) % 14
		if x < 252 and x + w > 252:
			w = 252 - x
		if x < 252 and 252 - (x + w) > 0 and 252 - (x + w) < 20:
			w = 252 - x
		houses.append({"x": x, "w": w, "top": 10.0 + (i * 13) % 18, "c": HOUSE[(i * 5) % HOUSE.size()], "g": i % 3, "i": i})
		x += w
		i += 1


func sim(dt: float) -> void:
	bike_t -= dt
	if bike_t <= 0:
		bike_t = 0.8 + randf() * 2.0
		var d = 1.0 if randf() < 0.5 else -1.0
		bikes.append({"x": -10.0 if d > 0 else SW + 10, "d": d, "v": 45.0 + randf() * 25.0, "c": ["#ff4fd8", "#4ff3ff", "#ffb24f", "#e8e4dc", "#c6ff4f"].pick_random(), "spr": randi_range(1, 4)})
	for b in bikes:
		b.x += b.d * b.v * dt
	bikes = bikes.filter(func(b): return b.x > -14 and b.x < SW + 14)
	walk_t -= dt
	if walk_t <= 0:
		walk_t = 1.2 + randf() * 2.4
		var d2 = 1.0 if randf() < 0.5 else -1.0
		walkers.append({"x": -8.0 if d2 > 0 else SW + 8, "y": 103.0 + randf() * 18.0, "d": d2, "v": 12.0 + randf() * 8.0, "spr": randi_range(1, 4), "walk": 0.0,
			"kind": "alien" if randf() < 0.05 else ["human", "human", "human", "robot"].pick_random(), "shell": "#c8d0dc", "glow": "#ff4fd8"})
	for w in walkers:
		w.x += w.d * w.v * dt
		w.walk += dt
	walkers = walkers.filter(func(w): return w.x > -12 and w.x < SW + 12)


func click(p: Vector2) -> Dictionary:
	var wx = p.x + cam_x
	if absf(wx - DOORX) < 12 and p.y >= 64 and p.y <= 106:
		return {"to": Vector2(DOORX, 103), "act": "door"}
	return {"to": Vector2(clampf(wx, 6, SW - 6), clampf(p.y, 102, 122)), "act": ""}


func _process(dt: float) -> void:
	tp += dt
	queue_redraw()


func _draw() -> void:
	var f: float = Game.s.mt / Game.MONTH
	var night = f > 0.72
	var dusk = f > 0.6
	cam_x = clampf(roundf(pl.pos.x - 128), 0, SW - 256)
	var sky = C("#78c8ff").lerp(C("#ff6eaa"), clampf((f - 0.55) * 4.0, 0, 1)).lerp(C("#14103c"), clampf((f - 0.8) * 5.0, 0, 1))
	R(0, 0, 256, 100, sky)
	if night:
		for i in 14:
			R((i * 37) % 256, (i * 11) % 22 + 2, 1, 1, Color.WHITE)
	draw_set_transform(Vector2(-cam_x, 0))
	for h in houses:
		if h.x + h.w < cam_x - 20 or h.x > cam_x + 280:
			continue
		_house(h, night, dusk)
	_shop_front(night)
	# sidewalk, bike lane, canal
	R(0, 100, SW, 24, C("#5c5c64"))
	for x in range(0, int(SW), 12):
		R(x, 100, 1, 24, C("#4e4e56"))
	R(0, 111, SW, 1, C("#4e4e56")); Rf(0, 100, SW, T, Color(1, 1, 1, 0.2))
	R(0, 124, SW, 2, C("#8a8a92")); R(0, 126, SW, 7, C("#8a3a36"))
	for x in range(0, int(SW), 10):
		R(x, 129, 5, T * 2, Color(1, 1, 1, 0.35))
	R(0, 133, SW, 2, C("#4a4a52"))
	R(0, 135, SW, 9, C("#0e1630") if night else C("#3a2a50") if dusk else C("#2a4a5a"))
	for i in 40:
		R(fmod(i * 31 + tp * 6.0, SW), 136 + (i * 5) % 8, 4, T, Color(1, 1, 1, 0.18))
	# trees and lamps
	for x in [20, 200, 372, 560, 790, 905, 1110]:
		R(x, 98, 2, 26, C("#3a2a20")); R(x - 8, 76, 18, 14, C("#2f5a3a")); R(x - 5, 72, 12, 6, C("#3a6a44"))
	for x in [95, 236, 452, 580, 680, 860, 1150]:
		R(x, 78, 1, 46, C("#2a2a32")); R(x - 2, 76, 5, 2, C("#2a2a32")); R(x - 1, 78, 3, 1, C("#ffe9a8") if night else C("#9a9aa2"))
	# people, sorted by depth
	var items: Array = []
	for w in walkers:
		items.append([w.y, func(): person(w.merged({"moving": true, "face": 3 if w.d > 0 else 2}), w.x, w.y)])
	if pl.walk_on and pl.scene == "out":
		items.append([pl.pos.y, func(): shopkeeper(pl.pos.x, pl.pos.y, pl.face if pl.moving else 0, pl.moving, pl.walk)])
	items.sort_custom(func(a, b): return a[0] < b[0])
	for it in items:
		it[1].call()
	for b in bikes:
		var x = roundf(b.x)
		R(x - 4, 130, 3, 3, C("#1a1a1a")); R(x + 2, 130, 3, 3, C("#1a1a1a")); R(x - 3, 128, 7, 1, C("#555")); R(x - 1, 125, 3, 3, C(b.c))
		person({"kind": "human", "spr": b.spr, "face": 3 if b.d > 0 else 2}, x, 127)
	draw_set_transform(Vector2.ZERO)
	if f > 0.6:
		draw_rect(Rect2(0, 0, 256, 144), Color(0.04, 0.02, 0.16, minf(1, (f - 0.6) / 0.3) * 0.3))


func _house(h: Dictionary, night: bool, dusk: bool) -> void:
	var x: float = h.x
	var w: float = h.w
	var top: float = h.top
	var c = C(h.c)
	var tr = C("#7a6a5a") if h.c == "#e8dcc0" else C("#e8e4dc")
	R(x, top, w, 100 - top, c); Rf(x + w - 1, top, 1, 100 - top, Color(0, 0, 0, 0.25)); R(x, top, w, 1, tr)
	if h.g == 0:
		R(x + 3, top - 4, w - 6, 4, c); R(x + 7, top - 8, w - 14, 4, c)
	elif h.g == 1:
		R(x + 5, top - 7, w - 10, 7, c); R(x + 8, top - 12, w - 16, 5, c)
	else:
		for k in range(1, int(w / 2)):
			R(x + k, top - k, w - 2 * k, 1, c)
	var cols = maxi(1, int((w - 4) / 10))
	for wy in range(int(top) + 5, 78, 14):
		for ci in cols:
			var wx = int(x + 3 + ci * ((w - 6) / cols) + ((w - 6) / cols - 6) / 2)
			var lit = night and ((wx * 3 + wy + h.i) % 3) != 0
			R(wx - 1, wy - 1, 8, 11, tr); R(wx, wy, 6, 9, C("#ffd27a") if lit else C("#c88aa0") if dusk else C("#7fa8c0"))
			R(wx + 3, wy, 1, 9, tr); R(wx, wy + 4, 6, 1, tr)
	R(x + w - 11, 85, 7, 15, C("#2a1a14")); R(x + w - 12, 84, 9, 1, tr)


func _shop_front(night: bool) -> void:
	var x = 252.0
	var w = 94.0
	R(x, 12, w, 88, C("#141a2e")); R(x + 4, 8, w - 8, 4, C("#141a2e")); R(x, 12, w, 1, C("#4ff3ff"))
	for r in 2:
		for c in 5:
			var wx = x + 7 + c * 17
			var wy = 17 + r * 13
			R(wx, wy, 9, 9, C("#2a3446")); R(wx + 1, wy + 1, 7, 7, C("#ffd27a") if night else C("#5a7fa0"))
	R(x + 6, 44, w - 12, 12, C("#05060c")); R(x + 6, 44, w - 12, T, C("#4ff3ff"))
	text(x + w / 2, 53, String(Game.s.name).to_upper(), 8, C("#c8f8ff"))
	for k in range(0, int(w - 8), 6):
		R(x + 4 + k, 58, 3, 4, C("#ff4fd8")); R(x + 7 + k, 58, 3, 4, C("#e8f4ff"))
	R(x + 6, 62, 52, 36, C("#0a0e1c")); R(x + 7, 63, 50, 34, Color(1, 0.78, 0.47, 0.28))
	for i in 4:
		disc(x + 14 + i * 12, 78, C(Game.GENRES[i].c), 4)
	R(DOORX - 8, 64, 16, 36, C("#2a3446")); R(DOORX - 6, 66, 12, 33, Color(0.47, 0.86, 1, 0.25)); R(DOORX + 3, 81, 1, 4, C("#c8d0dc"))
