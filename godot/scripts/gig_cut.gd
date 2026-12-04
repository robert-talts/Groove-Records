extends Pix
## Live band night: a short comic-book intro before the band takes the stage, in punchy panels
## with big sound-effect lettering. Click or press any key to skip.

const LEN := 7.2
var t := 0.0
var band := "The Drifters"
var club := "De Pers"
var pp := [2, 5, 3, 6]   # singer, guitarist, bassist, drummer


func play(band_name: String, club_name: String) -> void:
	band = band_name
	club = club_name
	var h = absi(hash(band_name))
	pp = [h % 9973, (h / 7) % 9973, (h / 49) % 9973, (h / 343) % 9973]
	t = 0.0
	visible = true


func _process(dt: float) -> void:
	tp += dt
	if visible:
		t += dt
		if t >= LEN:
			visible = false
	queue_redraw()


func lights() -> Array:
	return []


func ambient() -> Color:
	return Color(1, 1, 1)


## Slides a panel in from the side over the first 0.25 s of its life.
func _slide(t0: float, from: float) -> float:
	var k = clampf((t - t0) / 0.25, 0.0, 1.0)
	return from * pow(1.0 - k, 3.0)


func _panel(pts: PackedVector2Array, bg: Color, dots: Color) -> void:
	draw_colored_polygon(pts, bg)
	# halftone dots across the panel, clipped roughly by its bounding box
	var r = Rect2(pts[0], Vector2.ZERO)
	for p in pts:
		r = r.expand(p)
	for yy in range(int(r.position.y), int(r.end.y), 4):
		for xx in range(int(r.position.x) + (yy / 4 % 2) * 2, int(r.end.x), 4):
			if Geometry2D.is_point_in_polygon(Vector2(xx, yy), pts):
				draw_circle(Vector2(xx, yy), 0.7, dots)
	var closed = pts.duplicate()
	closed.append(pts[0])
	draw_polyline(closed, C("#ffffff"), 3.0)
	draw_polyline(closed, C("#05040a"), 1.2)


## Comic lettering: thick dark outline, a pop colour fill, a little jitter.
func _sfx(x: float, y: float, s: String, size: int, fill: Color, ang := 0.0) -> void:
	var j = Vector2(sin(tp * 40.0), cos(tp * 37.0)) * 0.6 + Vector2(0, -ang * 10.0)
	for o in [Vector2(-1, 0), Vector2(1, 0), Vector2(0, -1), Vector2(0, 1), Vector2(1.5, 1.5)]:
		text(x + j.x + o.x, y + j.y + o.y, s, size, C("#05040a"), true, 236.0)
	text(x + j.x, y + j.y, s, size, fill, true, 236.0)


## A band member drawn big and chunky (the townsfolk sprite scaled up).
func _big(i: int, x: float, y: float, sc: float, row := 0) -> void:
	draw_set_transform(Vector2(x, y), 0, Vector2(sc, sc) * 0.72)
	folk(pp[i], 0, 0, 1, false, row == 1)
	draw_set_transform(Vector2.ZERO)


func _speed_lines(c: Vector2, col: Color, n := 28) -> void:
	for k in n:
		var a = k * TAU / n + sin(k * 7.0) * 0.1
		var r0 = 40.0 + fmod(k * 13.0 + tp * 120.0, 30.0)
		draw_line(c + Vector2(cos(a), sin(a)) * r0, c + Vector2(cos(a), sin(a)) * 220.0, col, 1.0)


func _guitar(x: float, y: float, sc: float, body: Color) -> void:
	draw_set_transform(Vector2(x, y), -0.5, Vector2(sc, sc))
	draw_rect(Rect2(-1, -14, 2, 12), C("#6a4a2a")); draw_rect(Rect2(-2, -16, 4, 3, ), C("#2a2a2a"))
	draw_circle(Vector2(0, 1), 4.0, body); draw_circle(Vector2(0, -2), 3.0, body); draw_circle(Vector2(0, 0.5), 1.0, C("#05040a"))
	draw_set_transform(Vector2.ZERO)


func _draw() -> void:
	R(0, 0, 256, 144, C("#05040a"))
	if t < 1.9:
		# 1: the title card, the band's name smashed across a diagonal split
		var ox = _slide(0.0, 260.0)
		_panel(PackedVector2Array([Vector2(6 + ox, 6), Vector2(250 + ox, 6), Vector2(250 + ox, 138), Vector2(6 + ox, 138)]), C("#ff4fd8"), C("#ff9ae8"))
		draw_colored_polygon(PackedVector2Array([Vector2(6 + ox, 96), Vector2(250 + ox, 40), Vector2(250 + ox, 138), Vector2(6 + ox, 138)]), C("#4ff3ff"))
		_big(0, 196 + ox, 132, 5.0)
		text(70 + ox, 26, Settings.T("TONIGHT AT %s") % club.to_upper(), 5, C("#05040a"))
		_sfx(84 + ox, 72, band.to_upper(), 11, C("#ffd24f"), -0.12)
		text(70 + ox, 124, Settings.T("LIVE · NO DJ · ALL VOLUME"), 4, C("#05040a"))
	elif t < 3.5:
		# 2: drummer close-up, sticks blurring
		var oy = _slide(1.9, -150.0)
		_panel(PackedVector2Array([Vector2(6, 6 + oy), Vector2(250, 6 + oy), Vector2(250, 138 + oy), Vector2(6, 138 + oy)]), C("#ffd24f"), C("#ffe89a"))
		_speed_lines(Vector2(128, 80 + oy), Color(1, 1, 1, 0.5))
		_big(3, 128, 98 + oy, 5.0)
		draw_circle(Vector2(128, 120 + oy), 30, C("#e8e4dc")); draw_arc(Vector2(128, 120 + oy), 30, 0, TAU, 40, C("#05040a"), 2.0)
		draw_circle(Vector2(82, 96 + oy), 14, C("#c8a040")); draw_circle(Vector2(176, 92 + oy), 16, C("#c8a040"))
		for s in [-1, 1]:
			var a = sin(tp * 30.0 + s) * 0.6
			draw_line(Vector2(128 + s * 18, 70 + oy), Vector2(128 + s * 18 + cos(a) * 28 * s, 70 + oy + sin(a) * 18), C("#f4e0b0"), 3.0)
		_sfx(70, 34 + oy, "BA-DUM", 10, C("#ff4fd8"), -0.2)
		_sfx(186, 50 + oy, "TSSS!", 9, C("#4ff3ff"), 0.25)
	elif t < 5.1:
		# 3: guitarist and singer in two slanted panels
		var o1 = _slide(3.5, -200.0)
		var o2 = _slide(3.7, 200.0)
		_panel(PackedVector2Array([Vector2(6 + o1, 6), Vector2(150 + o1, 6), Vector2(110 + o1, 138), Vector2(6 + o1, 138)]), C("#ff3a4a"), C("#ff8a8a"))
		_speed_lines(Vector2(60 + o1, 90), Color(1, 1, 0.8, 0.4), 18)
		_big(1, 62 + o1, 130, 5.0)
		_guitar(66 + o1, 108, 3.0, C("#4ff3ff"))
		_sfx(70 + o1, 30, "KRRANG!!", 10, C("#ffd24f"), -0.15)
		_panel(PackedVector2Array([Vector2(156 + o2, 6), Vector2(250 + o2, 6), Vector2(250 + o2, 138), Vector2(116 + o2, 138)]), C("#4ff3ff"), C("#b8faff"))
		_big(0, 196 + o2, 132, 5.0)
		draw_line(Vector2(176 + o2, 76), Vector2(180 + o2, 140), C("#2a2a2a"), 2.0)
		draw_circle(Vector2(176 + o2, 74), 4.0, C("#3a3a40"))
		_sfx(200 + o2, 30, "YEAAAH!", 8, C("#ff4fd8"), 0.18)
	else:
		# 4: wide shot, the whole band on stage, the crowd going up
		var ox4 = _slide(5.1, 0.0)
		_panel(PackedVector2Array([Vector2(6, 6), Vector2(250, 6), Vector2(250, 138), Vector2(6, 138)]), C("#1a1030"), C("#3a2a5a"))
		for k in 6:
			var lc: Color = [C("#ff4fd8"), C("#4ff3ff"), C("#ffd24f")][k % 3]
			lc.a = 0.35
			draw_colored_polygon(PackedVector2Array([Vector2(30 + k * 40, 8), Vector2(10 + k * 40 + sin(tp * 2 + k) * 30, 96), Vector2(50 + k * 40 + sin(tp * 2 + k) * 30, 96)]), lc)
		R(30, 92, 196, 10, C("#2a2236")); R(30, 92, 196, 1, C("#ffd24f"))
		for i in 4:
			var bob = -absf(sin(tp * 8.0 + i)) * 2.0
			_big(i, [128, 92, 164, 128][i] if i != 3 else 128, (92 if i != 3 else 80) + bob, 2.4)
		for k in 22:
			var jx = 12 + k * 11
			var jy = 134 - absf(sin(tp * 7.0 + k * 1.3)) * 8.0
			draw_circle(Vector2(jx, jy - 8), 3.5, C("#05040a")); R(jx - 4, jy - 5, 8, 12, C("#05040a"))
			if k % 3 == 0:
				draw_line(Vector2(jx - 3, jy - 4), Vector2(jx - 6, jy - 14), C("#05040a"), 2.0)
		_sfx(128 + ox4, 34, band.to_upper(), 9, C("#ffd24f"), -0.05)
		_sfx(128, 58, Settings.T("LIVE!"), 8, C("#ff4fd8"), 0.1)
	# the little skip hint
	text(226, 141, "click to skip", 3, Color(1, 1, 1, 0.5))
