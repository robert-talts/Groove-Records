extends Pix
## Inside your houseboat: bunk, record player, galley and the deck door.

var pl: Dictionary
var music := false


var channel := 0
const WINS := [22.0, 98.0, 174.0]


func click(p: Vector2) -> Dictionary:
	if p.x > 224 and p.y > 54 and p.y < 106:
		return {"to": Vector2(240, 118), "act": "hbexit"}
	if Game.up("hb_couch") > 0 and p.x >= 94 and p.x <= 148 and p.y >= 110 and p.y <= 134:
		return {"to": Vector2(121, 127), "act": "couch"}
	if Game.up("hb_console") > 0 and p.x >= 114 and p.x <= 138 and p.y >= 84 and p.y <= 100:
		return {"to": Vector2(126, 108), "act": "console"}
	if Game.up("hb_tv") > 0 and p.x >= 108 and p.x <= 144 and p.y >= 48 and p.y <= 76:
		return {"to": Vector2(126, 108), "act": "tv"}
	if Game.up("hb_synth") > 0 and p.x >= 204 and p.x <= 228 and p.y >= 82 and p.y <= 108:
		return {"to": Vector2(216, 112), "act": "synth"}
	if Game.up("hb_guitar") > 0 and p.x >= 64 and p.x <= 76 and p.y >= 80 and p.y <= 108:
		return {"to": Vector2(70, 112), "act": "guitar"}
	if p.x >= 8 and p.x <= 64 and p.y >= 92 and p.y <= 126:
		return {"to": Vector2(54, 118), "act": "nap"}
	if p.x >= 74 and p.x <= 106 and p.y >= 78 and p.y <= 106:
		return {"to": Vector2(90, 110), "act": "rp"}
	if p.x >= 150 and p.x <= 204 and p.y >= 70 and p.y <= 106:
		return {"to": Vector2(178, 110), "act": "kit"}
	return {"to": Vector2(clampf(p.x, 10, 246), clampf(p.y, 104, 140)), "act": ""}


func _process(dt: float) -> void:
	tp += dt
	queue_redraw()


func _draw() -> void:
	# the boat sits still most of the time; now and then a passing wave rocks it gently for a few
	# seconds, and never while you're playing the synth or a game
	var swell = clampf(sin(fmod(tp, 26.0) / 5.0 * PI), 0.0, 1.0) if fmod(tp, 26.0) < 5.0 else 0.0
	var busy = get_tree().current_scene != null and get_tree().current_scene.get("overlay") != null
	var b = 0.0 if busy else roundf(sin(tp * 1.4) * 0.6 * swell)
	draw_set_transform(Vector2(0, b))
	set_meta("tx", Vector2(0, b))
	var f: float = Game.dayf()
	# panelled cabin walls and a plank floor
	R(0, -2, 256, 104, C("#4a2e1c"))
	for yy in range(0, 102, 6):
		R(0, yy, 256, 1, C("#3a2214"))
	R(0, 12, 256, 2, C("#6a4428")); R(0, 74, 256, 2, C("#6a4428"))
	R(0, 100, 256, 46, C("#6a4428"))
	for x in range(0, 256, 10):
		R(x, 100, 1, 46, C("#5a3820"))
	# cabin windows looking out over the canal, with brass frames and little curtains
	for wx in WINS:
		R(wx - 3, 15, 50, 32, C("#2a1a10"))
		canal_view(wx, 18, 44, 26, f)
		Rf(wx, 18, 44, 26, Color(0.6, 0.85, 1.0, 0.06))
		Rf(wx + 3, 19, 1, 10, Color(1, 1, 1, 0.25)); Rf(wx + 5, 19, 1, 5, Color(1, 1, 1, 0.18))
		for c in [[wx - 2, 16], [wx + 45, 16], [wx - 2, 44], [wx + 45, 44]]:
			R(c[0], c[1], 1, 1, C("#c8a040"))
		R(wx - 2, 16, 48, 1, C("#c8a040")); R(wx - 2, 45, 48, 1, C("#c8a040")); R(wx - 2, 16, 1, 30, C("#c8a040")); R(wx + 45, 16, 1, 30, C("#c8a040"))
		R(wx + 21, 18, 2, 26, C("#2a1a10"))
		R(wx - 5, 14, 5, 22, C("#7a1a3a")); R(wx + 44, 14, 5, 22, C("#7a1a3a")); R(wx - 4, 14, 1, 22, C("#9a2a4a")); R(wx + 45, 14, 1, 22, C("#9a2a4a"))
		R(wx - 6, 13, 56, 2, C("#c8a040"))
	draw_set_transform(Vector2(128, 124 + b), 0, Vector2(46, 10)); draw_circle(Vector2.ZERO, 1, C("#7a1a3a")); draw_set_transform(Vector2(0, b))
	# bunk, record player, galley and the deck door
	R(8, 104, 56, 14, C("#3a2214")); R(10, 98, 52, 10, C("#e8e4dc")); R(10, 98, 16, 6, C("#ffffff")); R(26, 100, 36, 8, C("#ff4fd8"))
	R(76, 94, 30, 12, C("#3a2214")); R(78, 92, 26, 3, C("#5a3820")); disc(91, 92, C("#4ff3ff"), 4)
	if music:
		for i in 2:
			text(86 + i * 8 + sin(tp * 2 + i) * 3, 80 - fmod(tp * 10 + i * 7, 14), "♪", 7, [C("#ff4fd8"), C("#4ff3ff")][i])
	R(150, 78, 22, 28, C("#c8d0dc")); R(151, 79, 20, 12, C("#e8eef4")); R(174, 90, 30, 16, C("#5a3820")); R(176, 88, 26, 3, C("#2a2a32"))
	if Game.up("hb_guitar") > 0:
		# an acoustic guitar on its stand where the plant used to be
		R(68, 104, 6, 2, C("#2a2a32")); R(69, 100, 1, 4, C("#2a2a32"))
		draw_circle(Vector2(71, 100), 4.0, C("#c8883a")); draw_circle(Vector2(71, 96), 3.0, C("#c8883a"))
		draw_circle(Vector2(71, 98), 1.2, C("#1a1008"))
		R(70, 82, 2, 13, C("#5a3a20")); R(69, 81, 4, 2, C("#3a2414"))
		R(71, 83, 1, 17, Color(1, 1, 1, 0.5))
	else:
		R(67, 94, 7, 12, C("#3a8a4a")); R(66, 106, 9, 2, C("#7a4a22"))
	R(228, 54, 20, 52, C("#2a1a10")); R(230, 56, 16, 50, C("#7a4a22")); text(238, 52, "DECK", 4, C("#ffd27a"))
	if Game.up("hb_tv") > 0:
		_tv(110, 50)
	if Game.up("hb_console") > 0:
		R(112, 96, 28, 2, C("#3a2214")); R(113, 98, 1, 8, C("#3a2214")); R(138, 98, 1, 8, C("#3a2214"))
		R(118, 90, 16, 6, C("#1a1a24")); R(119, 91, 14, 1, C("#2a2a38")); R(131, 93, 1, 1, C("#5dff9a") if int(tp * 2) % 2 else C("#1a5a3a"))
		R(120, 102, 6, 3, C("#2a2a38")); R(121, 103, 1, 1, C("#ff4fd8")); R(124, 103, 1, 1, C("#4ff3ff"))
		draw_line(Vector2(123, 102), Vector2(124, 96), C("#141418"), T)
	if Game.up("hb_lava") > 0:
		_lava_lamp(199, 88)
	if Game.up("hb_synth") > 0:
		R(206, 96, 22, 4, C("#1a1626")); R(207, 96, 20, 2, C("#ecebf2"))
		for k in 6:
			R(208 + k * 3 + 1, 96, 1, 1, C("#1a1620"))
		R(208, 100, 1, 8, C("#555")); R(225, 100, 1, 8, C("#555")); R(206, 94, 22, 2, C("#2a2440")); R(208, 94, 2, 1, C("#ff4fd8")); R(212, 94, 2, 1, C("#4ff3ff"))
	R(120, 0, 1, 8, C("#888")); R(116, 8, 9, 4, C("#ffd27a"))
	glow(120, 14, 40, C("#ffd27a"), 0.25)
	var couch = Game.up("hb_couch") > 0
	var on_couch = couch and pl.walk_on and pl.get("couch", false)
	if pl.walk_on and not on_couch and not (couch and pl.pos.y > 128):
		hero(pl, pl.pos.x, pl.pos.y, pl.face if pl.moving else 0)
	if couch:
		_couch(on_couch)
	if pl.walk_on and couch and not on_couch and pl.pos.y > 128:
		hero(pl, pl.pos.x, pl.pos.y, pl.face if pl.moving else 0)
	draw_set_transform(Vector2.ZERO)
	set_meta("tx", Vector2.ZERO)
	screen_fx(0.35)


func _tv(x: float, y: float) -> void:
	R(x - 2, y - 2, 36, 26, C("#141418")); R(x, y, 32, 22, C("#05060c"))
	match channel:
		0:
			# a music video: colour-cycling backdrop, a dancing figure and an equaliser
			R(x, y, 32, 22, Color.from_hsv(fmod(tp * 0.08, 1.0), 0.6, 0.35))
			for k in 8:
				var hh = 2.0 + absf(sin(tp * 6.0 + k * 1.3)) * 7.0
				Rf(x + 1 + k * 4, y + 22 - hh, 3, hh, Color.from_hsv(fmod(k * 0.12 + tp * 0.2, 1.0), 0.8, 1.0, 0.55))
			var d = dance_pose(tp)
			person({"kind": "human", "spr": 1, "pp": 2, "face": d.row, "moving": d.moving, "walk": d.walk}, x + 16 + d.dx, y + 18 + d.dy)
		1:
			canal_view(x, y, 32, 22, Game.dayf())
			text(x + 3, y + 5, "LIVE", 3, C("#ff3a3a"), false)
		2:
			R(x, y, 32, 22, C("#2a5a2a")); R(x, y + 4, 32, 14, C("#6a4428"))
			for k in 3:
				var hx = fmod(tp * (14.0 + k * 3.0) + k * 9.0, 40.0) - 4
				R(x + hx, y + 6 + k * 4, 5, 3, [C("#ff4fd8"), C("#4ff3ff"), C("#ffd24f")][k]); R(x + hx + 4, y + 5 + k * 4, 2, 2, C("#c8d0dc"))
			R(x + 28, y + 4, 1, 14, C("#ffffff"))
	Rf(x, y, 32, 22, Color(1, 1, 1, 0.04))
	for k in range(0, 22, 2):
		Rf(x, y + k, 32, T, Color(0, 0, 0, 0.15))


## The couch faces the TV, so from here you see its back; sitting on it, you face the screen too.
func _couch(sitting: bool) -> void:
	var cc = C("#3a5a8a")
	var dk = C("#2a4268")
	var hi = C("#5a7aaa")
	if sitting:
		# drawn before the backrest so only your head and shoulders show over it
		shopkeeper(121, 125, 1, false, 0)
	R(93, 115, 56, 2, hi)
	R(94, 117, 54, 10, cc)
	R(112, 118, 1, 9, dk); R(130, 118, 1, 9, dk)
	R(94, 125, 54, 2, dk)
	R(90, 117, 5, 11, dk); R(147, 117, 5, 11, dk); R(90, 117, 5, 1, hi); R(147, 117, 5, 1, hi)
	R(95, 127, 2, 2, C("#1a1210")); R(145, 127, 2, 2, C("#1a1210"))


## A pixel lava lamp on the galley counter: blobs rise, stretch, split and merge in glowing goo.
func _lava_lamp(x: float, base_y: float) -> void:
	var glass_top = base_y - 17
	# the base and the cap
	R(x - 3, base_y - 3, 7, 3, C("#9aa6b8")); R(x - 4, base_y - 1, 9, 1, C("#6a7488"))
	R(x - 1, glass_top - 2, 3, 2, C("#9aa6b8"))
	# the glass: a tapered column of warm liquid
	for k in 14:
		var y = glass_top + k
		var hw = 1.0 + k / 13.0 * 2.0
		R(x - hw, y, hw * 2 + 1, 1, Color("#7a1a6a").lerp(Color("#c8306a"), k / 13.0))
	# the blobs
	for i in 3:
		var phase = tp * (0.35 + i * 0.12) + i * 2.1
		var by = base_y - 5 - (sin(phase) * 0.5 + 0.5) * 10.0
		var r = 1.2 + 0.6 * sin(phase * 1.7 + i)
		var bx = x + 0.5 + sin(phase * 0.8 + i) * 0.8
		draw_circle(Vector2(bx, by), r, C("#ffb24f"))
		draw_circle(Vector2(bx, by - r * 0.6), r * 0.7, C("#ffd27a"))
	Rf(x - 1, glass_top + 1, T, 12, Color(1, 1, 1, 0.35))
	glow(x + 0.5, base_y - 9, 14, C("#ff6eaa"), 0.35)


func lights() -> Array:
	var L = [[120, 16, 90, C("#ffd27a"), 0.75]]
	for wx in WINS:
		L.append([wx + 22, 30, 26, C("#8cd2ff"), 0.35])
	if Game.up("hb_tv") > 0:
		L.append([126, 60, 30, C("#ff4fd8") if channel == 0 else C("#4ff3ff"), 0.5])
	if Game.up("hb_lava") > 0:
		L.append([199, 78, 26, C("#ff6eaa"), 0.6])
	if music:
		L.append([91, 92, 18, C("#4ff3ff"), 0.6])
	return L


func ambient() -> Color:
	return Color(0.82, 0.76, 0.72)
