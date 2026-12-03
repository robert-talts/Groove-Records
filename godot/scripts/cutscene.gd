extends Pix
## Illustrated story scenes (the intro). Main shows the dialogue box on top;
## this node only draws the pictures. Ported from the web version's cutscene.

const STORY := [
	{"art": "city", "lines": [["", "Amsterdam, 2069. The sea is higher now, but the canals still glow at night, and it still rains most days."]]},
	{"art": "apt", "lines": [["", "A message arrives from Mom's lawyer bot. Attached: one hologram."], ["Mom", "Hey, kiddo. It's me. If you're watching this, the shop is yours now."]]},
	{"art": "past", "lines": [["", "Back when everyone swore vinyl was dead, Mom opened a record shop in a narrow canal house anyway."], ["", "You grew up behind that counter, sorting crates and arguing with customers about B-sides."]]},
	{"art": "dusty", "lines": [["", "The last few years were hard on her. The shop is dusty, dark, and down to two crates of records."]]},
	{"art": "holo", "lines": [["Mom", "Neuro Tune beams music straight into everybody's heads now. But people still want something they can hold."], ["Mom", "Your grandfather was a union leader in New York City. He led the Lithographers Union, and people followed him because he looked after every one of them."],
		["Mom", "Continue on by being a great leader like he was. Look after your people, and they'll look after the shop."],
		["Mom", "So dust off the crates, find out what people love, and keep the music playing. I love you, kiddo."]]},
	{"art": "open", "lines": [["", "January 2070. You flip the sign, and the neon flickers on."], ["You", "Okay, Mom. Let's do this."]]},
]

var art := "city"
var t := 0.0


func _process(dt: float) -> void:
	tp += dt
	t += dt
	queue_redraw()


func show_art(a: String) -> void:
	art = a
	t = 0.0


func lights() -> Array:
	return []


func ambient() -> Color:
	return Color(1, 1, 1)


func _rain(n: int) -> void:
	for i in n:
		var x = fmod(i * 53 + t * 30, 256)
		var y = fmod(i * 97 + t * 260, 150) - 6
		R(x, y, 1, 4, Color(0.59, 0.78, 1, 0.45))


func _holo(x: float, y: float, sc: float) -> void:
	var fl = sin(tp * 23) > 0.93
	draw_set_transform(Vector2(x, y), 0, Vector2(sc, sc))
	if not fl:
		# Mom is the same sprite as in the flashback, tinted like a hologram
		var pt = people_tex()
		if pt:
			var pp = 7 % PP_N
			var fh = pt.get_height() / 4.0
			draw_texture_rect_region(pt, Rect2(-8, -fh, 16, fh), Rect2(pp * 64, 0, 16, fh), Color(1.3, 2.6, 2.8, 0.75))
	draw_set_transform(Vector2.ZERO)
	var yy = y - 18 * sc
	while yy < y:
		R(x - 6 * sc, yy, 12 * sc, 1, Color(0.02, 0.02, 0.05, 0.3))
		yy += 3


func _draw() -> void:
	var shifted = art in ["apt", "past", "dusty"]
	if shifted:
		R(0, 0, 256, 144, C("#05060c"))
		draw_set_transform(Vector2(0, -22))
	match art:
		"city":
			canal_view(0, 0, 256, 144, 0.86)
			_rain(50)
		"apt": _apt()
		"past": _past()
		"dusty": _dusty()
		"holo": _holo_scene()
	draw_set_transform(Vector2.ZERO)
	if art != "open":
		screen_fx(0.4)


func _apt() -> void:
	R(0, 0, 256, 110, C("#1a2238"))
	for x in range(0, 256, 16):
		R(x, 0, 1, 110, C("#222c46"))
	R(0, 110, 256, 34, C("#141824")); R(0, 110, 256, 1, C("#4ff3ff"))
	canal_view(160, 18, 80, 64, 0.9)
	R(158, 16, 84, 2, C("#3a4458")); R(158, 82, 84, 2, C("#3a4458")); R(158, 16, 2, 68, C("#3a4458")); R(240, 16, 2, 68, C("#3a4458")); R(199, 16, 2, 68, C("#3a4458"))
	R(60, 100, 64, 3, C("#3a4458")); R(64, 103, 3, 20, C("#2a3446")); R(117, 103, 3, 20, C("#2a3446")); R(86, 96, 12, 4, C("#555d6a")); R(88, 95, 8, 1, C("#4ff3ff"))
	draw_colored_polygon(PackedVector2Array([Vector2(88, 95), Vector2(76, 60), Vector2(108, 60), Vector2(96, 95)]), Color(0.31, 0.95, 1, 0.12))
	if get_meta("line", 0) > 0:
		_holo(92, 92, 1.6)
	elif int(t * 3) % 2:
		R(91, 90, 2, 2, C("#4ff3ff"))
	shopkeeper(150, 128, 0, false, 0)


func _past() -> void:
	R(0, 0, 256, 88, C("#5a3a22"))
	for x in range(0, 256, 12):
		R(x, 0, 4, 88, C("#6b4a2a"))
	R(0, 88, 256, 56, C("#7a5a3a"))
	for x in range(0, 256, 8):
		for yy in range(88, 144, 8):
			if ((x + yy) / 8) % 2:
				R(x, yy, 8, 8, C("#6a4a2e"))
	for p in [[90, "#d94a38"], [118, "#3d6fd1"], [146, "#f2b134"]]:
		R(p[0], 18, 18, 24, C("#f7ecd9")); R(p[0] + 1, 19, 16, 22, C(p[1])); R(p[0] + 5, 23, 8, 8, C("#111"))
	R(80, 56, 110, 2, C("#3a2414"))
	for i in 36:
		R(82 + i * 3, 46, 2, 10, C(["#d94a38", "#f2b134", "#3d6fd1", "#8be04a"][i % 4]))
	R(194, 16, 52, 56, C("#5a3a22")); canal_view(197, 19, 46, 50, 0.35); R(219, 19, 2, 50, C("#5a3a22")); R(197, 42, 46, 2, C("#5a3a22"))
	person({"kind": "human", "spr": 1, "pp": 5}, 44, 102)
	draw_set_transform(Vector2(60, 104 - 22), 0, Vector2(0.75, 0.75))
	person({"kind": "human", "spr": 0, "pp": 4}, 0, 0)
	draw_set_transform(Vector2(0, -22))
	R(18, 96, 84, 3, C("#a0643a")); R(18, 99, 84, 14, C("#6b3f22")); R(76, 92, 14, 4, C("#333")); R(78, 91, 10, 1, C("#111"))
	R(82, 91, 2, 1, C("#d94a38") if int(tp * 6) % 2 else C("#f6c445"))
	for p in [[130, "#d94a38"], [160, "#f2b134"], [190, "#3d6fd1"]]:
		for j in 6:
			R(p[0] + 2 + j * 3, 104 + (j % 2), 2, 7, C(p[1]) if j % 2 else C("#111"))
		R(p[0], 110, 20, 10, C("#8a5a30"))
	person({"kind": "human", "spr": 3, "pp": 1}, 150, 132)
	person({"kind": "human", "spr": 3, "pp": 7}, 184, 134)
	person({"kind": "robot", "shell": "#c8d0dc", "glow": "#4ff3ff"}, 118, 136)
	for i in 3:
		note(roundf(82 + i * 12 + sin(t * 2 + i) * 4), roundf(80 - fmod(t * 10 + i * 8, 30)), C("#f6c445"))
	R(0, 0, 256, 166, Color(1, 0.67, 0.31, 0.22))
	R(0, 22, 256, 6, Color(0, 0, 0, 0.35)); R(0, 160, 256, 6, Color(0, 0, 0, 0.35)); R(0, 0, 6, 166, Color(0, 0, 0, 0.35)); R(250, 0, 6, 166, Color(0, 0, 0, 0.35))


func _dusty() -> void:
	R(0, 0, 256, 70, C("#141a26")); R(0, 70, 256, 18, C("#0e121c"))
	for x in range(0, 256, 8):
		for yy in range(88, 144, 8):
			R(x, yy, 8, 8, C("#141824") if ((x + yy) / 8) % 2 else C("#10141e"))
	R(222, 26, 32, 62, C("#2a3446"))
	for yy in range(29, 67, 3):
		R(225, yy, 26, 2, C("#3a4458"))
	R(225, 67, 26, 19, C("#1c2232")); R(68, 3, 124, 15, C("#05060c")); R(2, 9, 60, 61, C("#2a3446"))
	canal_view(5, 12, 54, 55, 0.95)
	R(31, 12, 2, 55, C("#2a3446")); R(5, 37, 54, 2, C("#2a3446"))
	R(4, 90, 58, 3, C("#5a6478")); R(4, 93, 58, 14, C("#141824")); R(9, 82, 12, 8, C("#222a3a"))
	for p in [[96, "#ff4fd8"], [136, "#ffb24f"]]:
		for j in 2:
			R(p[0] + 3 + j * 4, 104, 2, 7, C(p[1]) if j % 2 else C("#111"))
		R(p[0], 110, 20, 10, C("#2a3446")); R(p[0], 110, 20, 1, C("#5a6478"))
	var web = Color(0.78, 0.78, 0.86, 0.35)
	draw_polyline(PackedVector2Array([Vector2(0, 22), Vector2(0, 0), Vector2(22, 0)]), web, 1)
	draw_line(Vector2(0, 0), Vector2(16, 16), web, 0.5)
	draw_arc(Vector2(0, 0), 10, 0, PI / 2, 6, web, 0.5)
	draw_arc(Vector2(0, 0), 17, 0, PI / 2, 8, web, 0.5)
	draw_line(Vector2(256, 0), Vector2(240, 14), web, 0.5)
	draw_arc(Vector2(256, 0), 10, PI / 2, PI, 6, web, 0.5)
	var on = sin(tp * 13) > -0.6
	R(128, 0, 1, 18, C("#555")); R(126, 18, 5, 4, C("#ffe9a8") if on else C("#554"))
	if on:
		draw_colored_polygon(PackedVector2Array([Vector2(126, 22), Vector2(80, 144), Vector2(176, 144), Vector2(131, 22)]), Color(1, 0.91, 0.66, 0.08))
	for i in 25:
		R(fmod(i * 41 + t * 5, 256), fmod(i * 29 + t * 3, 144), 1, 1, Color(0.86, 0.86, 0.9, 0.4))
	shopkeeper(150, 128, 0, false, 0)
	R(0, 0, 256, 166, Color(0, 0, 0.04, 0.3))


func _holo_scene() -> void:
	R(0, 0, 256, 144, C("#05060c"))
	for x in range(0, 256, 16):
		R(x, 0, 1, 144, C("#0e1222"))
	for yy in range(0, 144, 16):
		R(0, yy, 256, 1, C("#0e1222"))
	R(108, 130, 40, 6, C("#3a4458")); R(112, 129, 32, 1, C("#4ff3ff"))
	draw_colored_polygon(PackedVector2Array([Vector2(112, 129), Vector2(80, 20), Vector2(176, 20), Vector2(144, 129)]), Color(0.31, 0.95, 1, 0.1))
	_holo(128, 124, 4.5)
	for i in 14:
		R(84 + fmod(i * 37 + t * 20, 88), 20 + fmod(i * 53 + t * 15, 100), 1, 1, Color(0.63, 0.98, 1, 0.6))
