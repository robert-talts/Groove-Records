extends Control
## A postcard of one branch city: your Groove Records storefront in its own skyline, animated.
## Drawn on a 256x144 pixel canvas scaled up to fit. The shopfront grows with the branch level
## (0 = not open yet: a "for lease" sign).

signal clicked

var city := "det"
var level := 0
var t := 0.0
var sc := 1.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	custom_minimum_size = Vector2(256, 144)
	clip_contents = true  # nothing (a passing train, say) draws outside the postcard


func _process(dt: float) -> void:
	t += dt
	queue_redraw()


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		clicked.emit()
		accept_event()


func R(x: float, y: float, w: float, h: float, c) -> void:
	draw_rect(Rect2(floorf(x), floorf(y), w, h), c if c is Color else Color(c))


func _hash(i: int) -> float:
	return float(((i * 2654435761) >> 7) % 1000) / 1000.0


func _draw() -> void:
	sc = minf(size.x / 256.0, size.y / 144.0)
	draw_set_transform(Vector2.ZERO, 0, Vector2(sc, sc))
	match city:
		"det": _detroit()
		"mia": _miami()
		"tok": _tokyo()
		"luna": _luna()
		"mars": _mars()
		"kep": _kepler()
	draw_set_transform(Vector2.ZERO)
	# a thin frame, like a postcard
	draw_rect(Rect2(Vector2.ZERO, Vector2(256, 144) * sc), Color("#e8e4dc"), false, 2.0)


func _sky(top: Color, bottom: Color, h := 100.0) -> void:
	for b in 25:
		var q = b / 24.0
		R(0, b * h / 25.0, 256, h / 25.0 + 1, top.lerp(bottom, q))


func _stars(n: int, maxy: float) -> void:
	for i in n:
		var a = 0.4 + 0.6 * absf(sin(t * 1.3 + i))
		R(_hash(i) * 256, _hash(i + 99) * maxy, 1, 1, Color(1, 1, 1, a))


## Your shop: a facade with a neon sign, windows with record sleeves, a door, and it grows with
## the branch level. Not open yet: shutters and a For lease sign.
func _store(cx: float, ground: float, accent: Color, body := Color("#1c2236")) -> void:
	var lv = level
	var w = 64.0 + lv * 14.0
	var h = 40.0 + lv * 12.0
	var x0 = cx - w / 2.0
	var y0 = ground - h
	R(x0, y0, w, h, body)
	R(x0, y0, w, 2, accent)
	R(x0 - 2, ground - 2, w + 4, 2, Color("#0a0a12"))
	if lv == 0:
		# shuttered, waiting for you
		for k in int((h - 18) / 3):
			R(x0 + 6, y0 + 14 + k * 3, w - 12, 2, Color("#4a5060"))
		R(cx - 22, y0 + 4, 44, 8, Color("#e8e4dc"))
		_label(cx, y0 + 10.5, "FOR LEASE", 6, Color("#c83a3a"))
		return
	# the sign
	var glow = 0.7 + 0.3 * sin(t * 3.0)
	R(x0 + 4, y0 + 4, w - 8, 10, Color("#05060c"))
	draw_rect(Rect2(x0 + 4, y0 + 4, w - 8, 10), Color(accent, 0.6 * glow), false, 1.0)
	_label(cx, y0 + 11.5, "GROOVE RECORDS", 5 + lv, accent.lightened(0.4))
	# upper floors on bigger branches
	for f in lv - 1:
		for k in int(w / 12.0):
			var lit = _hash(k + f * 13) > 0.3
			R(x0 + 4 + k * 12, y0 + 18 + f * 12, 8, 7, Color("#ffd27a") if lit else Color("#2a3446"))
	# shop windows with sleeves and the door
	var wy = ground - 22
	R(x0 + 4, wy, w / 2.0 - 12, 18, Color("#2a3a5a"))
	R(cx + 8, wy, w / 2.0 - 12, 18, Color("#2a3a5a"))
	var cols = [Color("#ff4fd8"), Color("#4ff3ff"), Color("#c6ff4f"), Color("#ffb24f")]
	for k in 3:
		R(x0 + 6 + k * 7, wy + 6, 6, 6, cols[k % 4])
		R(cx + 10 + k * 7, wy + 6, 6, 6, cols[(k + 2) % 4])
	R(cx - 5, wy - 2, 10, 20, Color("#0a0a12"))
	R(cx - 4, wy - 1, 8, 19, Color(accent, 0.25))
	# a couple of shoppers going in and out
	for k in 2:
		var px = fposmod(t * (9.0 + k * 4.0) + k * 60.0, w + 60.0) + x0 - 30.0
		R(px, ground - 9, 3, 7, cols[k + 1]); R(px, ground - 12, 3, 3, Color("#f1c27d"))


const PIXFONT := preload("res://art/fonts/press_start_2p.woff2")


func _label(cx: float, y: float, s: String, size: int, col: Color) -> void:
	var f = PIXFONT
	size = maxi(3, size - 2)
	var fs = int(size * sc)
	var w = f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x / sc
	draw_set_transform(Vector2(cx - w / 2.0, y) * sc)
	draw_string(f, Vector2.ZERO, s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
	draw_set_transform(Vector2.ZERO, 0, Vector2(sc, sc))


func _walkers(ground: float, n: int, cols: Array, hop := false) -> void:
	for i in n:
		var dir = 1.0 if i % 2 == 0 else -1.0
		var px = fposmod(t * (8.0 + i * 2.0) * dir + i * 53.0, 290.0) - 17.0
		var bob = absf(sin(t * (3.0 if hop else 9.0) + i)) * (5.0 if hop else 1.0)
		R(px, ground - 8 - bob, 3, 6, cols[i % cols.size()]); R(px, ground - 11 - bob, 3, 3, Color("#f1c27d"))


func _detroit() -> void:
	_sky(Color("#3a1e4a"), Color("#ff8a4a"))
	# factories and smokestacks with drifting smoke
	for i in 7:
		var bx = i * 40.0 - 10.0
		var bh = 34.0 + (i * 13) % 20
		R(bx, 100 - bh, 34, bh, Color("#5a2a24"))
		for k in 3:
			R(bx + 4 + k * 10, 100 - bh + 6, 6, 4, Color("#ffb24f") if _hash(i * 3 + k) > 0.4 else Color("#2a1a18"))
		if i % 2 == 0:
			R(bx + 26, 100 - bh - 22, 5, 22, Color("#3a1e1a"))
			for p in 4:
				var q = fmod(t * 0.3 + p * 0.25, 1.0)
				draw_circle(Vector2(bx + 28 + q * 10, 100 - bh - 24 - q * 20), 2.0 + q * 4.0, Color(0.6, 0.55, 0.6, 0.5 * (1.0 - q)))
	R(0, 100, 256, 44, Color("#2a2a32"))
	# the elevated train
	R(0, 58, 256, 3, Color("#1a1a20"))
	for k in 9:
		R(k * 30, 61, 3, 39, Color("#1a1a20"))
	var tx = fposmod(t * 40.0, 400.0) - 120.0
	R(tx, 50, 70, 8, Color("#c8d0dc")); R(tx, 52, 70, 2, Color("#4ff3ff"))
	_label(46, 34, "MOTOR CITY", 7, Color("#ffd27a"))
	_store(150, 124, Color("#ffb24f"), Color("#3a2a2a"))
	_walkers(132, 4, [Color("#ff8a3d"), Color("#4a6aa0"), Color("#c8d0dc")])


func _miami() -> void:
	_sky(Color("#4fe0d8"), Color("#ff8ab4"), 90)
	draw_circle(Vector2(200, 40), 16, Color("#ffe24f"))
	R(0, 84, 256, 14, Color("#1a8ac8"))
	for k in 12:
		var wx = fposmod(k * 23.0 + t * 6.0, 256.0)
		R(wx, 88 + (k % 3) * 3, 6, 1, Color(1, 1, 1, 0.6))
	R(0, 98, 256, 46, Color("#f0d8a0"))
	# pastel art-deco hotels
	var pastels = [Color("#ffb4c8"), Color("#b4f0d8"), Color("#fff0b4"), Color("#c8b4ff")]
	for i in 3:
		var bx = 6.0 + i * 82.0 if i != 1 else 210.0
		R(bx, 60, 38, 38, pastels[i])
		R(bx, 60, 38, 3, Color(1, 1, 1, 0.6))
		for k in 3:
			R(bx + 4, 66 + k * 10, 30, 2, Color("#4fe0d8"))
	# palms swaying
	for px in [40.0, 96.0, 196.0, 236.0]:
		var sway = sin(t * 1.2 + px) * 2.0
		R(px, 74, 2, 26, Color("#a87850"))
		for fr in [[-10, 4], [10, 4], [-6, -4], [6, -4]]:
			draw_line(Vector2(px + 1, 74), Vector2(px + 1 + fr[0] + sway, 74 + fr[1]), Color("#2fae6a"), 2.0)
	_label(128, 22, "NEO MIAMI", 8, Color("#ff4fd8"))
	_store(140, 124, Color("#ff4fd8"), Color("#2a3a5a"))
	_walkers(134, 4, [Color("#ff4fd8"), Color("#4fe0d8"), Color("#ffe24f")])


func _tokyo() -> void:
	_sky(Color("#07071a"), Color("#3a1a5a"))
	_stars(20, 40)
	# towers with vertical neon signs
	var neons = [Color("#ff4fd8"), Color("#4ff3ff"), Color("#c6ff4f"), Color("#ffb24f"), Color("#ff3a5a")]
	for i in 9:
		var bx = i * 30.0 - 6.0
		var bh = 50.0 + (i * 17) % 40
		R(bx, 104 - bh, 26, bh, Color("#141428"))
		for k in int(bh / 8):
			for j in 3:
				if _hash(i * 50 + k * 3 + j) > 0.45:
					R(bx + 3 + j * 8, 104 - bh + 4 + k * 8, 4, 3, Color("#ffd27a"))
		var nc: Color = neons[i % 5]
		var on = sin(t * 4.0 + i) > -0.8
		R(bx + 22, 104 - bh + 8, 4, 22, nc if on else nc.darkened(0.6))
	# the monorail
	R(0, 70, 256, 2, Color("#c8d0dc"))
	var mx = fposmod(-t * 55.0, 380.0) - 60.0
	R(mx, 62, 80, 8, Color("#e8f4ff")); R(mx, 64, 80, 2, Color("#ff4fd8"))
	R(0, 104, 256, 40, Color("#1a1a2a"))
	# cherry blossom tree and falling petals
	R(30, 82, 3, 22, Color("#3a2414"))
	for k in 8:
		draw_circle(Vector2(26 + (k % 4) * 4, 76 + int(k / 4) * 5), 6.0, Color("#ffb4d8"))
	for k in 14:
		var py = fmod(t * 10.0 + k * 11.0, 60.0) + 70.0
		R(20 + fposmod(k * 17.0 + sin(t + k) * 6.0, 120.0), py, 1, 1, Color("#ffd0e8"))
	_store(150, 128, Color("#4ff3ff"), Color("#1c1c34"))
	_walkers(136, 6, [Color("#ff4fd8"), Color("#4ff3ff"), Color("#e8e4dc"), Color("#c6ff4f")])


func _luna() -> void:
	R(0, 0, 256, 144, Color("#05060c"))
	_stars(60, 90)
	# the Earth hanging in the sky
	draw_circle(Vector2(196, 34), 20, Color("#2e6ad0"))
	draw_circle(Vector2(190, 30), 7, Color("#3fa04e"))
	draw_circle(Vector2(202, 40), 5, Color("#3fa04e"))
	draw_circle(Vector2(196, 34), 20, Color(1, 1, 1, 0.08))
	R(0, 100, 256, 44, Color("#8a8a92"))
	for k in 7:
		draw_circle(Vector2(_hash(k) * 256, 108 + _hash(k + 5) * 30), 3.0 + _hash(k + 9) * 5.0, Color("#6a6a72"))
	# habitat domes
	for d in [[40.0, 100.0, 22.0], [220.0, 100.0, 16.0]]:
		draw_circle(Vector2(d[0], d[1]), d[2], Color(0.6, 0.85, 1.0, 0.35))
		draw_arc(Vector2(d[0], d[1]), d[2], PI, TAU, 24, Color("#c8d0dc"), 1.0)
	R(0, 100, 256, 2, Color("#9a9aa2"))
	_label(128, 18, "LUNAR CITY", 7, Color("#c8d0dc"))
	_store(128, 120, Color("#c8d0dc"), Color("#2a3446"))
	_walkers(128, 3, [Color("#e8e4dc"), Color("#ffb24f")], true)


func _mars() -> void:
	_sky(Color("#c86a4a"), Color("#f0b08a"))
	draw_circle(Vector2(60, 22), 4, Color("#d8c8b8"))
	draw_circle(Vector2(210, 34), 2.5, Color("#c8b8a8"))
	# red dunes
	for k in 3:
		var pts = PackedVector2Array([Vector2(0, 144)])
		for x in range(0, 264, 8):
			pts.append(Vector2(x, 92 + k * 8 + sin(x * 0.03 + k * 2.0) * 6))
		pts.append(Vector2(256, 144))
		draw_colored_polygon(pts, [Color("#a84a2a"), Color("#8a3a20"), Color("#6a2a18")][k])
	for d in [[34.0, 104.0, 16.0], [226.0, 106.0, 12.0]]:
		draw_circle(Vector2(d[0], d[1]), d[2], Color(0.95, 0.85, 0.7, 0.35))
		draw_arc(Vector2(d[0], d[1]), d[2], PI, TAU, 24, Color("#e8e4dc"), 1.0)
	# a rover trundling by
	var rx = fposmod(t * 12.0, 320.0) - 30.0
	R(rx, 124, 16, 5, Color("#e8e4dc")); draw_circle(Vector2(rx + 3, 130), 2, Color("#2a2a32")); draw_circle(Vector2(rx + 13, 130), 2, Color("#2a2a32"))
	R(rx + 10, 120, 1, 4, Color("#9aa6b8"))
	_label(128, 18, "MARS COLONY ONE", 7, Color("#fff0e0"))
	_store(128, 118, Color("#ffb24f"), Color("#3a2a28"))
	_walkers(124, 3, [Color("#e8e4dc"), Color("#4ff3ff")])


func _kepler() -> void:
	R(0, 0, 256, 144, Color("#1a2030"))
	# a huge window onto space, with the planet below and the ring of the station
	R(10, 8, 236, 70, Color("#05060c"))
	_stars(50, 70)
	draw_circle(Vector2(128, 120), 70, Color("#3a6ac8"))
	draw_arc(Vector2(128, 120), 70, PI, TAU, 40, Color("#8ac0f0"), 2.0)
	R(0, 78, 256, 66, Color("#1a2030"))
	for x in range(10, 247, 59):
		R(x, 8, 3, 70, Color("#3a4458"))
	R(10, 76, 236, 3, Color("#3a4458"))
	R(0, 116, 256, 28, Color("#2a3446"))
	for k in 16:
		var on = fmod(t * 2.0 + k * 0.3, 2.0) < 1.0
		R(k * 16 + 4, 140, 6, 1, Color("#4ff3ff") if on else Color("#1a4a5a"))
	_label(128, 92, "KEPLER STATION", 7, Color("#4ff3ff"))
	_store(128, 128, Color("#4ff3ff"), Color("#1c2236"))
	_walkers(134, 4, [Color("#c8d0dc"), Color("#ff4fd8"), Color("#9aa6b8")])
