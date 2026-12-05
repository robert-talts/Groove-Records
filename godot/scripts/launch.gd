extends Pix
## The space trip: a short launch scene to your Moon or Mars branch, and the flight home.
## Out: the spaceport outside Amsterdam at night, a countdown, liftoff, the climb through the
## clouds, then the porthole view with Earth shrinking and the destination growing.
## Home: the porthole view the other way round, then touchdown back in Amsterdam.
## Click or press any key to skip. Emits done(dest, dir) when it ends.

signal done(dest: String, dir: String)

var t := 0.0
var dest := "luna"
var dir := "out"
var shake := 0.0
var rumble := 0.0


func length() -> float:
	return 13.0 if dir == "out" else 9.0


func play(d: String, way: String) -> void:
	dest = d
	dir = way
	t = 0.0
	visible = true
	Sfx.play("door", -6, 0.6)


func finish() -> void:
	if not visible:
		return
	visible = false
	done.emit(dest, dir)


func _process(dt: float) -> void:
	tp += dt
	if visible:
		t += dt
		# the rumble of the engines while the rocket is firing near the ground
		var firing = (dir == "out" and t > 4.3 and t < 8.5) or (dir == "home" and t > 4.8 and t < 8.3)
		if firing:
			rumble -= dt
			if rumble <= 0.0:
				rumble = 0.12
				Sfx.play("thump", -8.0, 0.5 + randf() * 0.2)
		if dir == "out":
			for beep in [1.2, 2.2, 3.2]:
				if t - dt < beep and t >= beep:
					Sfx.play("click", -2, 0.8)
		if t >= length():
			finish()
	queue_redraw()


func lights() -> Array:
	return []


func ambient() -> Color:
	return Color(1, 1, 1)


func _draw() -> void:
	if not visible:
		return
	var sx = 0.0
	var sy = 0.0
	if shake > 0.0:
		sx = randf_range(-shake, shake)
		sy = randf_range(-shake, shake)
	draw_set_transform(Vector2(sx, sy))
	set_meta("tx", Vector2(sx, sy))
	shake = 0.0
	if dir == "out":
		if t < 5.6:
			_pad(t)
		elif t < 8.6:
			_climb(t - 5.6)
		else:
			_porthole((t - 8.6) / 4.4, false)
	else:
		if t < 4.6:
			_porthole(t / 4.6, true)
		else:
			_landing(t - 4.6)
	draw_set_transform(Vector2.ZERO)
	set_meta("tx", Vector2.ZERO)
	# fade in and out
	var a = 0.0
	if t < 0.5:
		a = 1.0 - t / 0.5
	elif t > length() - 0.8:
		a = (t - (length() - 0.8)) / 0.8
	if a > 0.0:
		R(0, 0, 256, 144, Color(0, 0, 0, clampf(a, 0.0, 1.0)))
	text(250, 140, "click to skip", 1, Color(1, 1, 1, 0.35), false)
	screen_fx(0.2)


# ---------- the spaceport ----------
func _sky(top: Color, bottom: Color, y0 := 0.0, y1 := 144.0) -> void:
	for b in 24:
		var q = b / 23.0
		R(0, y0 + b * (y1 - y0) / 24.0, 256, (y1 - y0) / 24.0 + 1, top.lerp(bottom, q))


func _stars(n: int, maxy: float, a := 1.0) -> void:
	for i in n:
		var tw = 0.4 + 0.6 * absf(sin(tp * 1.3 + i))
		R(_hh(i) * 256, _hh(i + 99) * maxy, 1, 1, Color(1, 1, 1, tw * a))


func _hh(i: int) -> float:
	return fposmod(sin(i * 12.9898 + 4.1) * 43758.5453, 1.0)


## The Amsterdam skyline: gabled canal houses with lit windows, a church spire, a crane.
func _skyline(ground: float, a := 1.0) -> void:
	var x = -4.0
	var i = 0
	while x < 120:
		var w = 9.0 + _hh(i) * 5.0
		var h = 18.0 + _hh(i + 3) * 14.0
		var col = Color(0.07, 0.07, 0.13, a)
		R(x, ground - h, w, h, col)
		# the gable
		for k in 4:
			R(x + 1 + k, ground - h - 4 + k, w - 2 - k * 2, 1, col)
		for wy in 3:
			for wx in 2:
				if _hh(i * 7 + wy * 3 + wx) > 0.45:
					R(x + 2 + wx * (w - 6), ground - h + 4 + wy * 5, 2, 2, Color(1.0, 0.82, 0.45, 0.8 * a))
		x += w + 1
		i += 1
	# the Westerkerk spire
	R(62, ground - 52, 4, 52, Color(0.07, 0.07, 0.13, a))
	for k in 6:
		R(63 - k * 0.0, ground - 58 + k, 2, 1, Color(0.07, 0.07, 0.13, a))
	R(63.5, ground - 61, 1, 3, Color(1.0, 0.82, 0.45, a))


## The rocket: white with pink and cyan neon stripes, a nose cone, fins and GROOVE down the side.
func _rocket(x: float, y: float, flame: float) -> void:
	# flame first (below the body)
	if flame > 0.0:
		var fl = 10.0 + flame * 18.0 + sin(tp * 40.0) * 3.0
		for k in 4:
			var w = 8.0 - k * 1.6
			var c = [C("#ff4a2a"), C("#ff8a3d"), C("#ffd24f"), C("#ffffff")][k]
			R(x - w / 2.0, y + 46, w, fl * (1.0 - k * 0.2), c)
		glow(x, y + 54, 22 + flame * 10.0, C("#ffb24f"), 0.35)
	# fins
	R(x - 9, y + 34, 4, 12, C("#ff4fd8")); R(x + 5, y + 34, 4, 12, C("#ff4fd8"))
	R(x - 10, y + 42, 2, 4, C("#c8102e")); R(x + 8, y + 42, 2, 4, C("#c8102e"))
	# the body
	R(x - 5, y + 8, 10, 38, C("#e8ecf4"))
	R(x + 2, y + 8, 3, 38, C("#b8c0cc"))
	R(x - 5, y + 18, 10, 2, C("#ff4fd8"))
	R(x - 5, y + 30, 10, 2, C("#4ff3ff"))
	# the nose cone
	for k in 8:
		R(x - 1 - k * 0.55, y + k, 2 + k * 1.1, 1, C("#e8ecf4"))
	R(x - 1, y - 1, 2, 2, C("#ff4fd8"))
	# a porthole and the name
	R(x - 2, y + 11, 4, 4, C("#2a3446")); R(x - 1, y + 12, 2, 2, C("#4ff3ff"))
	var letters = "GROOVE"
	for k in letters.length():
		text(x - 1.5, y + 23.5 + k * 1.9, letters[k], 1, C("#141824"), true)
	R(x - 6, y + 45, 12, 2, C("#3a3e4a"))


func _tower(x: float, ground: float) -> void:
	var col = C("#3a3e4e")
	R(x, ground - 74, 2, 74, col); R(x + 10, ground - 74, 2, 74, col)
	for k in 12:
		var yy = ground - 6 - k * 6
		R(x, yy, 12, 1, col)
		R(x + 2 + (k % 2) * 4, yy - 5, 1, 5, col)
	R(x - 2, ground - 76, 16, 2, col)
	# the red warning light on top
	R(x + 5, ground - 79, 2, 2, C("#ff3a3a") if fmod(tp, 1.0) < 0.5 else C("#5a1a1a"))
	glow(x + 6, ground - 78, 6, C("#ff3a3a"), 0.3 if fmod(tp, 1.0) < 0.5 else 0.05)


func _pad(k: float) -> void:
	_sky(C("#0a0820"), C("#3a1a4a"), 0, 110)
	_stars(50, 80)
	draw_circle(Vector2(214, 24), 7, C("#e8e4dc"))  # the moon, where we're going (or a hint of it)
	_skyline(110)
	# the ground: flat concrete apron with landing lights
	R(0, 110, 256, 34, C("#14161e"))
	R(0, 110, 256, 1, C("#2a2e3a"))
	for x in range(0, 256, 16):
		var on = fmod(tp * 2.0 + x * 0.05, 1.0) < 0.5
		R(x + 4, 120, 3, 1, C("#ffd24f") if on else C("#4a4020"))
	# floodlight beams on the rocket
	for side in [-1, 1]:
		var bx = 160.0 + side * 60.0
		var pts = PackedVector2Array([Vector2(bx, 110), Vector2(158 - 6, 50), Vector2(158 + 6, 50)])
		draw_colored_polygon(pts, Color(1, 1, 0.9, 0.07))
		R(bx - 2, 106, 4, 4, C("#e8e4dc"))
	_tower(172, 110)
	var lift = 0.0
	var flame = 0.0
	if k > 4.3:
		var q = k - 4.3
		lift = q * q * 22.0
		flame = minf(1.0, q * 2.0)
		shake = 2.0 * minf(1.0, q)
	elif k > 3.4:
		flame = 0.25 + 0.15 * sin(tp * 30.0)
		shake = 0.6
	_rocket(158, 62 - lift, flame)
	# venting steam during the countdown, and smoke clouds rolling out at liftoff
	if k < 4.3:
		for p in 4:
			var py = 104 - fmod(tp * 10.0 + p * 4.0, 16.0)
			draw_circle(Vector2(150 + p * 5, py), (2.0 + fmod(tp * 3.0 + p, 3.0)), Color(1, 1, 1, 0.12))
	else:
		var q2 = k - 4.3
		for p in 14:
			var spread = q2 * (30.0 + p * 6.0)
			var side = 1.0 if p % 2 == 0 else -1.0
			var cx = 158 + side * spread * (0.4 + _hh(p) * 0.8)
			var cy = 108 - _hh(p + 5) * 8.0 - q2 * 2.0
			draw_circle(Vector2(cx, cy), (5.0 + q2 * 5.0 + _hh(p + 9) * 4.0), Color(0.85, 0.85, 0.9, minf(0.75, 0.3 + q2 * 0.3)))
	# the countdown
	var label = ""
	if k > 1.2 and k < 2.2:
		label = "3"
	elif k > 2.2 and k < 3.2:
		label = "2"
	elif k > 3.2 and k < 4.2:
		label = "1"
	elif k > 4.2 and k < 5.4:
		label = "LIFTOFF!"
	if label != "":
		text(128, 40, label, 10 if label.length() == 1 else 7, C("#ffd24f"), true, 0.0, C("#ff8a3d"))
	if k < 1.2:
		text(128, 40, Settings.T("Next stop: %s") % _dest_name(), 4, C("#c8f8ff"), true, 240.0, C("#4ff3ff"))


func _dest_name() -> String:
	return Settings.T("Lunar City") if dest == "luna" else Settings.T("Mars Colony One")


# ---------- the climb ----------
func _climb(k: float) -> void:
	# the sky darkens from night blue to black as the rocket climbs; clouds and stars stream past
	var q = clampf(k / 3.0, 0.0, 1.0)
	_sky(C("#14143a").lerp(C("#020206"), q), C("#3a2a5a").lerp(C("#05050c"), q))
	_stars(80, 144, q)
	for c in 6:
		var cy = fmod(c * 31.0 + k * 90.0, 200.0) - 30.0
		var cx = _hh(c) * 256
		if q < 0.8:
			for p in 4:
				draw_circle(Vector2(cx + p * 9 - 14, cy + sin(p) * 3), (9.0 - p), Color(0.8, 0.82, 0.92, 0.35 * (1.0 - q)))
	shake = 1.2 * (1.0 - q)
	_rocket(128 + sin(tp * 30.0) * 0.5, 40, 1.0)


# ---------- the porthole ----------
## p goes 0..1 over the cruise. Out: Earth shrinks away, the destination grows.
## Home: the destination shrinks behind you and Earth grows.
func _porthole(p: float, home: bool) -> void:
	R(0, 0, 256, 144, C("#02030a"))
	# stars streaming slowly past
	for i in 90:
		var x = fposmod(_hh(i) * 256 - tp * (6.0 + _hh(i + 3) * 10.0), 256.0)
		R(x, _hh(i + 99) * 144, 1 + (1 if _hh(i + 50) > 0.9 else 0), 1, Color(1, 1, 1, 0.5 + 0.5 * _hh(i + 7)))
	var e = p if not home else 1.0 - p   # 0 = right by Earth, 1 = right by the destination
	# Earth
	var er = lerpf(70.0, 6.0, e)
	var ec = Vector2(lerpf(60.0, 30.0, e), lerpf(120.0, 36.0, e))
	_planet(ec, er, "earth")
	# the destination
	var dr = lerpf(3.0, 52.0, e)
	var dc = Vector2(lerpf(200.0, 172.0, e), lerpf(40.0, 76.0, e))
	_planet(dc, dr, dest)
	# the cabin: a dark wall with a round porthole cut out of it
	var cx = 128.0
	var cy = 72.0
	var rr = 62.0
	for y in range(0, 144, 2):
		var dy = absf(y + 1 - cy)
		if dy >= rr:
			R(0, y, 256, 2, C("#141824"))
			continue
		var hw = sqrt(rr * rr - dy * dy)
		R(0, y, cx - hw, 2, C("#141824"))
		R(cx + hw, y, 256 - cx - hw, 2, C("#141824"))
	draw_arc(Vector2(cx, cy), rr, 0, TAU, 64, C("#5a6070"), 3.0)
	draw_arc(Vector2(cx, cy), (rr + 3), 0, TAU, 64, C("#2a2e3a"), 2.0)
	for k in 8:
		var a = k * TAU / 8.0
		draw_circle((Vector2(cx, cy) + Vector2(cos(a), sin(a)) * (rr + 2)), 1.2, C("#9aa0b0"))
	# cabin details: a seat headrest and a little screen with the trip progress
	R(8, 100, 30, 44, C("#1e2232")); R(10, 102, 26, 4, C("#ff4fd8"))
	R(214, 20, 36, 22, C("#05060a")); R(215, 21, 34, 20, C("#0c1a2a"))
	text(232, 27, "TO " + ("EARTH" if home else ("MOON" if dest == "luna" else "MARS")), 1, C("#4ff3ff"), true)
	R(218, 33, 28, 3, C("#1a2a3a")); R(218, 33, 28 * p, 3, C("#c6ff4f"))
	text(128, 138, (Settings.T("Heading home to Amsterdam") if home else Settings.T("Next stop: %s") % _dest_name()), 3, C("#c8f8ff"), true, 200.0)


func _planet(c: Vector2, r: float, kind: String) -> void:
	if r < 1.0:
		return
	var base = {"earth": C("#2e6ad0"), "luna": C("#9a9aa2"), "mars": C("#c85a3a")}[kind]
	draw_circle(c, r, base)
	match kind:
		"earth":
			for k in 5:
				var a = k * 1.3 + tp * 0.05
				draw_circle((c + Vector2(cos(a), sin(a * 1.7)) * r * 0.45), r * (0.18 + _hh(k) * 0.15), C("#3fa04e"))
			for k in 4:
				var a2 = k * 1.9 - tp * 0.08
				draw_circle((c + Vector2(cos(a2), sin(a2)) * r * 0.55), r * 0.12, Color(1, 1, 1, 0.6))
			draw_arc(c, (r + 1.0), 0, TAU, 48, Color(0.5, 0.8, 1.0, 0.5), 1.5)
		"luna":
			for k in 6:
				draw_circle((c + Vector2(_hh(k) - 0.5, _hh(k + 9) - 0.5) * r * 1.3), r * (0.08 + _hh(k + 3) * 0.12), C("#7a7a82"))
		"mars":
			draw_circle((c + Vector2(-0.2, -0.75) * r), r * 0.22, C("#f0e0d8"))
			for k in 4:
				draw_circle((c + Vector2(_hh(k) - 0.5, _hh(k + 9) - 0.5) * r * 1.2), r * (0.12 + _hh(k + 3) * 0.1), C("#a84a2a"))
	# the night side
	var pts = PackedVector2Array()
	for k in 25:
		var a = -PI / 2.0 + k * PI / 24.0
		pts.append((c + Vector2(cos(a) * r, sin(a) * r)))
	for k in 25:
		var a = PI / 2.0 - k * PI / 24.0
		pts.append((c + Vector2(cos(a) * r * 0.35, sin(a) * r)))
	draw_colored_polygon(pts, Color(0, 0, 0.05, 0.45))


# ---------- touchdown back home ----------
func _landing(k: float) -> void:
	_sky(C("#0a0820"), C("#3a1a4a"), 0, 110)
	_stars(50, 80)
	_skyline(110)
	R(0, 110, 256, 34, C("#14161e"))
	R(0, 110, 256, 1, C("#2a2e3a"))
	for x in range(0, 256, 16):
		R(x + 4, 120, 3, 1, C("#ffd24f") if fmod(tp * 2.0 + x * 0.05, 1.0) < 0.5 else C("#4a4020"))
	_tower(172, 110)
	# the rocket comes down tail first, slowing, flames on, until it settles on the pad
	var q = clampf(k / 3.6, 0.0, 1.0)
	var ease = 1.0 - pow(1.0 - q, 3.0)
	var y = lerpf(-60.0, 62.0, ease)
	var flame = 1.0 - q * 0.6 if q < 1.0 else 0.0
	_rocket(158, y, flame)
	if q > 0.6:
		var q2 = (q - 0.6) / 0.4
		for p in 10:
			var side = 1.0 if p % 2 == 0 else -1.0
			draw_circle(Vector2(158 + side * q2 * (20.0 + p * 5.0), 106 - _hh(p) * 6.0), (4.0 + q2 * 4.0), Color(0.85, 0.85, 0.9, 0.5 * (1.0 - maxf(0.0, k - 3.6) / 1.0)))
	shake = 1.5 * (1.0 - q) if q < 1.0 else 0.0
	if k > 3.6:
		text(128, 40, Settings.T("Welcome home"), 6, C("#ffd24f"), true, 0.0, C("#ff8a3d"))
