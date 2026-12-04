extends Pix
## Inside your houseboat: bunk, record player, galley and the deck door.

var pl: Dictionary
var music := false
# the record player: platter speed 0..1, tonearm swing 0 (rest) .. 1 (over the record),
# needle drop 0 (lifted) .. 1 (in the groove), platter angle, and how long the close-up stays up
var spin := 0.0
var swing := 0.0
var drop := 0.0
var rot := 0.0
var zoom_t := 0.0


var channel := 0
const WINS := [22.0, 98.0, 174.0]


## The pets' corner of the cabin: the open floor between the record player and the deck door,
## with their bowls by the galley.
func _ready() -> void:
	pet_area = Rect2(72, 110, 150, 30)
	pet_bowl = {"dog": Vector2(182, 132), "cat": Vector2(194, 134)}
	pet_feeder = Vector2(174, 136)
	place_pets()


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
	_deck_step(dt)
	if Game.pets_home() == "hboat" and not Game.s.is_empty():
		pet_blocks = [Rect2(92, 108, 58, 28)] if Game.up("hb_couch") > 0 else []
		_pets(dt)
	queue_redraw()


## Start: the platter spins up, the arm swings over the lead-in and the needle lowers into the
## groove (crackle). Stop: the needle lifts, the arm swings home and the platter winds down.
func _deck_step(dt: float) -> void:
	var was_down = drop >= 1.0
	var was_up = drop > 0.0
	if music:
		spin = move_toward(spin, 1.0, dt * 0.8)
		if spin > 0.55:
			swing = move_toward(swing, 1.0, dt * 0.9)
		if swing >= 1.0:
			drop = move_toward(drop, 1.0, dt * 1.1)
	else:
		drop = move_toward(drop, 0.0, dt * 2.2)
		if drop <= 0.0:
			swing = move_toward(swing, 0.0, dt * 0.9)
			spin = move_toward(spin, 0.0, dt * 0.45)
	if drop >= 1.0 and not was_down:
		Sfx.play("needle", -4)
	if was_up and drop <= 0.0 and not music:
		Sfx.play("lift", -6)
	rot = fmod(rot + spin * dt * TAU * 0.55, TAU)
	var busy = (music and drop < 1.0) or (not music and (swing > 0.0 or spin > 0.0))
	zoom_t = 1.4 if busy else maxf(0.0, zoom_t - dt)


## The record player, drawn with its top-left at (ox, oy). top_only skips the cabinet
## (for the close-up).
func _deck(ox: float, oy: float, top_only := false) -> void:
	if not top_only:
		R(ox, oy + 8, 30, 12, C("#3a2214")); R(ox + 1, oy + 9, 28, 1, C("#5a3820"))
		R(ox + 3, oy + 12, 11, 6, C("#2a1810")); R(ox + 16, oy + 12, 11, 6, C("#2a1810"))
		for k in 3:
			disc(ox + 5 + k * 3, oy + 15, C("#4ff3ff"), 1.2)
	# plinth: a lit top face and a darker front lip, with the start button and speed light
	R(ox + 1, oy + 1, 28, 5, C("#6a4428")); R(ox + 1, oy + 6, 28, 2, C("#3a2214"))
	R(ox + 2, oy + 6.5, 2, 1, C("#5dff9a") if spin > 0.05 else C("#1a3a24"))
	R(ox + 5, oy + 6.5, 2, 1, C("#c8d0dc"))
	# platter and record (seen at a low angle, so squashed), its label turning with the platter
	var cx = ox + 12.0
	var cy = oy + 3.5
	draw_set_transform(Vector2(cx, cy) + get_meta("tx", Vector2.ZERO) if not top_only else Vector2.ZERO, 0, Vector2(1, 0.3))
	if top_only:
		draw_set_transform_matrix(get_meta("zoom_tf") * Transform2D(0, Vector2(1, 0.3), 0, Vector2(cx, cy)))
	draw_circle(Vector2.ZERO, 10.0, C("#8a8a94"))
	draw_circle(Vector2.ZERO, 9.2, C("#0c0c10"))
	for r in [7.6, 6.2, 4.8]:
		draw_arc(Vector2.ZERO, r, 0, TAU, 28, Color(1, 1, 1, 0.1), 0.35)
	# a fixed sheen and a few groove flecks that ride round with the record
	draw_arc(Vector2.ZERO, 7.0, -2.4, -1.6, 8, Color(1, 1, 1, 0.28), 1.2)
	for k in 3:
		var a = rot + k * 2.1
		draw_circle(Vector2(cos(a), sin(a)) * (5.5 + k), 0.45, Color(1, 1, 1, 0.35))
	draw_circle(Vector2.ZERO, 3.0, C("#ff4fd8"))
	draw_circle(Vector2(cos(rot), sin(rot)) * 1.9, 0.7, C("#ffd27a"))
	draw_circle(Vector2.ZERO, 0.5, C("#c8d0dc"))
	if top_only:
		draw_set_transform_matrix(get_meta("zoom_tf"))
	else:
		draw_set_transform(get_meta("tx", Vector2.ZERO))
	# tonearm: pivot post at the back right, swinging from its rest to the lead-in groove
	var pv = Vector2(ox + 26, oy + 1.5)
	var a0 = Vector2(-0.6, 5.0).angle()
	var a1 = Vector2(-7.4, 2.0).angle()
	var e = swing * swing * (3.0 - 2.0 * swing)
	var ang = lerpf(a0, a1, e)
	var lift = (1.0 - drop) * 1.6
	var head = pv + Vector2(cos(ang), sin(ang)) * Vector2(-0.6, 5.0).length() * lerpf(1.0, 1.5, e) - Vector2(0, lift)
	draw_line(pv - Vector2(cos(ang), sin(ang)) * 2.0, pv, C("#5a5a64"), 1.4)
	R(pv.x - 1, pv.y - 1, 2, 3, C("#2a2a32")); R(pv.x - 0.5, pv.y - 1.5, 1, 1, C("#c8d0dc"))
	draw_line(pv - Vector2(0, lift * 0.4), head, C("#d8dce4"), 0.6)
	R(head.x - 1.2, head.y - 0.5, 2, 1.2, C("#2a2a32"))
	if drop > 0.0 and drop < 1.0 or (swing > 0 and drop <= 0):
		# a soft shadow under the lifted needle shows it hovering
		Rf(head.x - 0.6, head.y + lift + 0.4, 1.2, 0.4, Color(0, 0, 0, 0.45))
	# the rest clip the arm sits in
	R(ox + 26.5, oy + 6, 1, 1, C("#5a5a64"))


## A close-up of the deck in the top-left corner while the needle moves on or off the record.
func _deck_zoom() -> void:
	var a = clampf(zoom_t / 0.4, 0.0, 1.0)
	if a <= 0.0:
		return
	var x0 = 4.0
	var y0 = 32.0
	draw_rect(Rect2(x0 - 1, y0 - 1, 102, 52), Color(C("#ffd27a"), a))
	draw_rect(Rect2(x0, y0, 100, 50), Color(C("#2a1a10"), a))
	draw_rect(Rect2(x0 + 1, y0 + 1, 98, 48), Color(C("#4a2e1c"), a))
	var tf = Transform2D(0, Vector2(3, 3), 0, Vector2(x0 + 6, y0 + 8))
	set_meta("zoom_tf", tf)
	draw_set_transform_matrix(tf)
	_deck(0, 0, true)
	draw_set_transform(Vector2.ZERO)
	var lbl = "33 RPM" if spin >= 1.0 and drop >= 1.0 else ("NEEDLE DOWN" if music else "NEEDLE UP")
	text(x0 + 50, y0 + 44, lbl, 4, Color(C("#ffd27a"), a))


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
		_prayer_flags(wx)
	draw_set_transform(Vector2(128, 124 + b), 0, Vector2(46, 10)); draw_circle(Vector2.ZERO, 1, C("#7a1a3a")); draw_set_transform(Vector2(0, b))
	# bunk, record player, galley and the deck door
	R(8, 104, 56, 14, C("#3a2214")); R(10, 98, 52, 10, C("#e8e4dc")); R(10, 98, 16, 6, C("#ffffff")); R(26, 100, 36, 8, C("#ff4fd8"))
	_deck(76, 86)
	if music and drop >= 1.0:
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
	var home = Game.pets_home() == "hboat"
	if home:
		_bowls()
		for p in pets:
			if p.y <= pl.pos.y or not pl.walk_on:
				_pet(p)
	if pl.walk_on and not on_couch and not (couch and pl.pos.y > 128):
		hero(pl, pl.pos.x, pl.pos.y, pl.face if pl.moving else 0)
	if home:
		for p in pets:
			if p.y > pl.pos.y and pl.walk_on:
				_pet(p)
	if couch:
		_couch(on_couch)
	if pl.walk_on and couch and not on_couch and pl.pos.y > 128:
		hero(pl, pl.pos.x, pl.pos.y, pl.face if pl.moving else 0)
	draw_set_transform(Vector2.ZERO)
	set_meta("tx", Vector2.ZERO)
	_deck_zoom()
	screen_fx(0.35)


## A string of prayer flags hung across the top of a window, in the Buddhist flag's colours
## (blue, yellow, red, white, orange) you see at temples in Thailand, each with a Thai blessing:
## สุข happiness, รัก love, บุญ merit, ชัย victory, ใจ heart. They sway in the draught.
const THAI_FONT := preload("res://art/fonts/noto_sans_thai_700.woff2")
const FLAG_WORDS := ["สุข", "รัก", "บุญ", "ชัย", "ใจ"]
const FLAG_COLS := [["#2a5ad8", "#f4f1e8"], ["#ffc21a", "#8a1a1a"], ["#e0283a", "#fff4e0"], ["#f4f1e8", "#2a4ab8"], ["#ff8a1a", "#3a1408"]]


func _prayer_flags(wx: float) -> void:
	var base: Vector2 = get_meta("tx", Vector2.ZERO)
	var x0 = wx - 1.0
	var x1 = wx + 45.0
	var sag = func(xx: float) -> float: return 17.5 + sin((xx - x0) / (x1 - x0) * PI) * 2.5
	for k in 12:
		var xa = lerpf(x0, x1, k / 12.0)
		var xb = lerpf(x0, x1, (k + 1) / 12.0)
		draw_line(Vector2(xa, sag.call(xa)), Vector2(xb, sag.call(xb)), C("#d8c8a8"), 0.5)
	var fs = int(4.2 * TS)
	for k in 5:
		var fx = wx + 2.0 + k * 9.0
		var fy = sag.call(fx + 3.5)
		var sway = sin(tp * 1.7 + k * 0.9 + wx * 0.1) * 0.5
		var col = FLAG_COLS[(k + int(wx)) % FLAG_COLS.size()]
		Rf(fx + sway, fy + 0.5, 7.0, 8.0, C(col[0]))
		Rf(fx + sway, fy + 0.5, 7.0, 0.6, Color(1, 1, 1, 0.3))
		Rf(fx + sway, fy + 7.9, 7.0, 0.6, Color(0, 0, 0, 0.25))
		var word: String = FLAG_WORDS[(k + int(wx / 10.0)) % FLAG_WORDS.size()]
		var tw = THAI_FONT.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x / TS
		draw_set_transform(base + Vector2(fx + sway + 3.5 - tw / 2.0, fy + 6.2), 0, Vector2(1.0 / TS, 1.0 / TS))
		draw_string(THAI_FONT, Vector2.ZERO, word, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, C(col[1]))
		draw_set_transform(base)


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
	if music and drop >= 1.0:
		L.append([91, 92, 18, C("#4ff3ff"), 0.6])
	return L


func ambient() -> Color:
	return Color(0.82, 0.76, 0.72)
