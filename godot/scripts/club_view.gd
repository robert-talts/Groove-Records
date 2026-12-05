extends Pix
## Inside the club: a packed warehouse dance floor, the DJ on a raised stage,
## speaker stacks, lasers, a bar along the right and the exit on the left.

var pl: Dictionary
var crowd: Array = []

const KINDS := ["human", "human", "human", "human", "robot", "cyborg"]
const SHIRT := ["#2a2a5a", "#3a5a7a", "#ff4fd8", "#4ff3ff", "#b48cff", "#c6ff4f", "#ff8a3d", "#1c1c24", "#e8e4dc"]


func _ready() -> void:
	# a fixed crowd so dancers don't pop in and out; how many show depends on the night
	var r = RandomNumberGenerator.new()
	r.seed = 2070
	for i in 46:
		crowd.append({"x": r.randf_range(26, 186), "y": r.randf_range(96, 142), "kind": KINDS[r.randi() % KINDS.size()],
			"spr": [1, 3][r.randi() % 2], "pp": r.randi() % PP_N, "shirt": SHIRT[r.randi() % SHIRT.size()], "skin": "#f1c27d",
			"shell": ["#c8d0dc", "#7fa8c9", "#e0c060"][r.randi() % 3], "glow": ["#4ff3ff", "#ff4fd8", "#c6ff4f"][r.randi() % 3],
			"seed": r.randf() * 20.0, "arms": r.randf() < 0.3, "beer": r.randf() < 0.35})
	crowd.sort_custom(func(a, b): return a.y < b.y)


func crowd_size() -> int:
	var club: Dictionary = Game.s.club
	if not club.owned or club.last.is_empty():
		return crowd.size()
	return clampi(int(club.last.guests / 9), 6, crowd.size())


func click(p: Vector2) -> Dictionary:
	var bal = bool(Game.s.club.get("balcony", false))
	if bal and pl.get("balcony", false):
		# up on the balcony: the stairs take you back down, anything else walks along the rail
		if p.x >= 24 and p.x <= 76 and p.y >= 60 and p.y <= 100:
			return {"to": Vector2(66, 57), "act": "stairs"}
		return {"to": Vector2(clampf(p.x, 28, 70), 57), "act": ""}
	if pl.get("booth", false):
		# up in the booth: the decks start a set, the riser lets you shuffle about, anything else steps down
		if p.x >= 104 and p.x <= 148 and p.y >= 50 and p.y <= 80:
			return {"act": "dj"}
		if p.x >= 148 and p.x <= 160 and p.y >= 50 and p.y <= 80:
			return {"to": Vector2(clampf(p.x, 150, 156), 77), "act": ""}
		return {"to": Vector2(154, 77), "act": "booth"}
	if bal and p.x >= 24 and p.x <= 76 and p.y >= 40 and p.y <= 100:
		return {"to": Vector2(34, 100), "act": "stairs"}
	if p.x < 22 and p.y > 48 and p.y < 104:
		return {"to": Vector2(10, 112), "act": "clexit"}
	if p.x >= 196 and p.y >= 66 and p.y <= 108:
		return {"to": Vector2(196, 112), "act": "bar"}
	if p.x >= 100 and p.x <= 158 and p.y >= 50 and p.y <= 92:
		return {"to": Vector2(154, 98), "act": "booth"}
	if not Game.s.club.owned and Game.s.club.seen >= 2 and p.x >= 168 and p.x <= 194 and p.y >= 40 and p.y <= 60:
		return {"to": Vector2(180, 98), "act": "forsale"}
	return {"to": Vector2(clampf(p.x, 8, 190), clampf(p.y, 98, 142)), "act": ""}


var woo: Array = []  # the crowd cheering when you hype them from the booth


func _process(dt: float) -> void:
	tp += dt
	for w in woo:
		w.life -= dt; w.y -= 7.0 * dt
	woo = woo.filter(func(w): return w.life > 0)
	if visible and pl.get("booth", false) and pl.get("dance", false) and randf() < dt * 1.6 and crowd_size() > 0:
		var d = crowd[randi() % crowd_size()]
		woo.append({"x": d.x, "y": d.y - 24.0, "s": ["WOO!", "YEAH!", "♥", "ONE MORE!", "HANDS UP!"].pick_random(), "life": 1.6})
	queue_redraw()


func _beat() -> float:
	var bpm = Music.trk.bpm if Music.on and not Music.trk.is_empty() else 124.0
	return tp * bpm / 60.0


func _draw() -> void:
	var club: Dictionary = Game.s.club
	var b = _beat()
	var pulse = 1.0 - fmod(b, 1.0)
	# raw concrete warehouse: dark walls, pillars, ducts along the ceiling
	R(0, 0, 256, 92, C("#0c0b12"))
	for x in range(0, 256, 32):
		R(x + 14, 0, 6, 92, C("#16141e")); R(x + 14, 0, 1, 92, C("#211e2c"))
	R(0, 6, 256, 4, C("#1e1b28")); R(0, 10, 256, 1, C("#2a2636"))
	for x in range(8, 256, 40):
		R(x, 10, 2, 5, C("#2a2636")); R(x - 3, 15, 8, 2, C("#3a3448"))
	# club name in neon over the stage
	var nm = String(club.name).to_upper()
	R(86, 20, 84, 13, C("#05040a")); R(86, 20, 84, T, C("#ff4fd8")); R(86, 33 - T, 84, T, C("#ff4fd8"))
	text(128, 30, nm, 7, C("#ffd1f4"), true, 78, C("#ff4fd8"))
	# raised stage, DJ booth and speaker stacks
	R(98, 78, 60, 14, C("#1c1a26")); R(98, 78, 60, 1, C("#4ff3ff"))
	for sx in [74, 160]:
		R(sx, 46, 22, 46, C("#08080c")); R(sx, 46, 22, 1, C("#2a2a36"))
		for k in 3:
			var cy = 54 + k * 13
			var cr = 6.0 + pulse * 1.0
			draw_circle(Vector2(sx + 11, cy), cr, C("#1a1a24")); draw_circle(Vector2(sx + 11, cy), 2.5, C("#2e2e3c"))
	if String(Game.s.get("club_event", "")) == "band":
		_band(b)
	else:
		R(108, 64, 40, 14, C("#141824")); R(108, 64, 40, 1, C("#9aa6b8"))
		for d in [116, 140]:
			draw_set_transform(Vector2(d, 64), 0, Vector2(1, 0.33))
			draw_circle(Vector2.ZERO, 4.2, C("#0c0c10")); draw_circle(Vector2.ZERO, 1.2, C("#ff4fd8"))
			draw_set_transform(Vector2.ZERO)
		_robot_dj(128, 64, b)
	if Game.s.club.owned and int(Game.s.club.staff.dj) == 0 and String(Game.s.get("club_event", "")) != "band":
		text(128, 44, "GUEST DJ", 3, C("#93a8cc"))
	# the bar on the right: shelves of bottles, taps and a glowing fridge
	R(198, 40, 58, 36, C("#16121a"))
	for yy in [46, 56]:
		R(200, yy + 6, 54, 1, C("#3a2a20"))
		for k in 12:
			R(202 + k * 4, yy, 2, 6, C(["#3a8a4a", "#c8a040", "#7a2a2a", "#4a6aa0"][k % 4]))
	R(240, 66, 14, 12, Color(0.31, 0.95, 1, 0.35)); R(240, 66, 14, 1, C("#4ff3ff"))
	if Game.s.club.owned:
		var staff_n = int(Game.s.club.staff.bar)
		for i in mini(staff_n, 3):
			folk(900 + i, 214 + i * 12, 84, 1, false, false, {"S": "#1c1c24", "J": "#1c1c24", "A": "#c8a040"})
	else:
		folk(907, 220, 84, 1, false, false, {"S": "#1c1c24", "J": "#1c1c24", "A": "#c8a040"})
	R(196, 84, 60, 6, C("#3a2a20")); R(196, 84, 60, 1, C("#c8a040")); R(196, 90, 60, 18, C("#221a14"))
	for k in 3:
		R(206 + k * 10, 79, 2, 5, C("#c8d0dc")); R(205 + k * 10, 78, 4, 1, C("#9aa6b8"))
	if Game.s.club.owned:
		var beer = int(Game.s.club.beer)
		text(226, 101, Settings.T("BEER %d") % beer, 3, C("#ffd27a") if beer > 96 else C("#ff6a6a"))
	# exit on the left
	R(2, 50, 20, 52, C("#08080c")); R(4, 52, 16, 50, C("#141218")); R(5, 44, 14, 5, C("#05060c")); text(12, 48.5, "EXIT", 4, C("#5dff9a"))
	if not Game.s.club.owned and int(Game.s.club.seen) >= 2:
		R(168, 40, 26, 18, C("#e8e4dc")); R(169, 41, 24, 16, C("#c8102e")); text(181, 48, "FOR", 3, C("#ffffff")); text(181, 54, "SALE", 3, C("#ffffff"))
	# floor with pools of coloured light that pulse on the beat
	R(0, 92, 256, 52, C("#0e0c14"))
	for x in range(0, 256, 16):
		R(x, 92, 1, 52, C("#14121c"))
	var cols = [C("#ff4fd8"), C("#4ff3ff"), C("#c6ff4f"), C("#b48cff")]
	for i in 4:
		var lx = 110 + sin(tp * (0.5 + i * 0.21) + i * 1.7) * 80
		var ly = 116 + cos(tp * (0.4 + i * 0.17) + i) * 18
		var lc: Color = cols[i]
		lc.a = 0.16 + 0.08 * pulse
		draw_set_transform(Vector2(lx, ly), 0, Vector2(18, 6))
		draw_circle(Vector2.ZERO, 1, lc)
		draw_set_transform(Vector2.ZERO)
	if bool(club.get("balcony", false)):
		_balcony()
	# crowd dancing (and the player, sorted by depth)
	var n = crowd_size()
	var items = []
	for i in n:
		items.append([crowd[i].y, _dancer.bind(crowd[i])])
	if pl.walk_on and not pl.get("balcony", false):
		items.append([pl.pos.y, func(): hero(pl, pl.pos.x, pl.pos.y, pl.face if pl.moving else 0)])
	# two regulars leaning on the bar with a beer
	for rg in [[186.0, 110.0, 1, "#b48cff", 1.3], [178.0, 116.0, 3, "#c6ff4f", 2.9]]:
		items.append([rg[1], func():
			folk(int(rg[0]) * 3, rg[0], rg[1], 1, false, false, {"S": rg[3]})
			_beer(rg[0] + 7, rg[1] - 9)])
	items.sort_custom(func(a, b2): return a[0] < b2[0])
	for it in items:
		it[1].call()
	for w in woo:
		var wc = [C("#ffd24f"), C("#ff4fd8"), C("#4ff3ff")][int(w.x) % 3]
		wc.a = clampf(w.life, 0.0, 1.0)
		text(w.x, w.y, String(w.s), 3, wc, true)
	# on a Space E: the room melts into colour and the lasers go wild
	if Game.rave > 0:
		var k = clampf(Game.rave / 2.0, 0.0, 1.0)
		draw_rect(Rect2(0, 0, 256, 144), Color.from_hsv(fmod(tp * 0.5, 1.0), 0.85, 1.0, 0.22 * k))
		for i in 14:
			var a2 = tp * (1.4 + i * 0.13) + i * 0.9
			var lc2 = Color.from_hsv(fmod(i * 0.07 + tp * 0.3, 1.0), 1.0, 1.0, 0.6 * k)
			draw_line(Vector2(128, 62), Vector2(128 + sin(a2) * 200, 70 + cos(a2) * 110), lc2, 0.6)
		for i in 10:
			var px = fmod(i * 37 + tp * 30, 256)
			var py = fmod(i * 23 + tp * 18, 144)
			R(px, py, 2, 2, Color.from_hsv(fmod(i * 0.1 + tp, 1.0), 0.6, 1.0, 0.7 * k))
	# lasers fanning out from the stage
	for i in 6:
		var a = sin(tp * 0.9 + i * 1.1) * 0.9
		var end = Vector2(128 + sin(a) * 180, 70 + cos(a) * 90)
		var lcol: Color = [C("#4ff3ff"), C("#ff4fd8"), C("#c6ff4f")][i % 3]
		lcol.a = 0.55
		draw_line(Vector2(128, 62), end, lcol, 0.5)
	screen_fx(0.45)


## The balcony upgrade: a mezzanine on the left with a rail, stairs and smokers watching the floor.
func _balcony() -> void:
	var steel = C("#3a3644")
	var rail = C("#c8a040")
	# stairs climbing from the dance floor up to the balcony
	for k in 8:
		var sx = 30 + k * 5
		var sy = 96 - k * 5
		R(sx, sy, 8, 2, steel); R(sx, sy, 8, 1, C("#5a5466"))
	R(29, 62, 1, 36, steel); R(74, 62, 1, 6, steel)
	# the deck, its underside and a little light strip
	R(22, 58, 54, 3, C("#26222e")); R(22, 61, 54, 2, C("#141218")); R(22, 61, 54, 1, C("#ff4fd8"))
	R(24, 63, 2, 33, steel); R(70, 63, 2, 6, steel)
	# people up there, leaning on the rail; some smoke, some drink
	var folks = [[32.0, 1, "#ff8a3d", "smoke"], [42.0, 3, "#4ff3ff", "beer"], [53.0, 1, "#b48cff", "smoke"], [63.0, 3, "#e8e4dc", ""]]
	for f in folks:
		folk(int(f[0]) * 7, f[0], 57, 1, false, false, {"S": f[2]})
		if f[3] == "beer":
			_beer(f[0] + 7, 48)
		elif f[3] == "smoke":
			R(f[0] + 3, 44, 3, 1, C("#f4f1e8")); R(f[0] + 5, 44, 1, 1, C("#ff8a3d") if int(tp * 3 + f[0]) % 2 else C("#ffd27a"))
			for k in 3:
				var q = fmod(tp * 0.35 + k * 0.33 + f[0] * 0.01, 1.0)
				draw_circle(Vector2(f[0] + 6 + q * 4 + sin(tp + k) * 1.5, 42 - q * 16), 0.8 + q * 2.0, Color(0.85, 0.85, 0.9, 0.35 * (1.0 - q)))
	if pl.walk_on and pl.get("balcony", false):
		hero(pl, pl.pos.x, pl.pos.y, pl.face if pl.moving else 0)
	# railing in front of everyone up there
	R(22, 50, 54, 1, rail)
	for x in range(22, 77, 4):
		R(x, 50, 1, 8, rail)


## Band night: drummer behind the kit, guitar and bass either side, the singer up front at the mic,
## all of them moving on the beat, with the band's name on a banner.
func _band(b: float) -> void:
	var name = String(Game.s.get("club_band", "The Drifters"))
	var h = absi(hash(name))
	var pp = [h % 9973, (h / 7) % 9973, (h / 49) % 9973, (h / 343) % 9973]
	var hit = fmod(b, 1.0) < 0.2
	var bob = -1.0 if hit else 0.0
	R(100, 36, 56, 8, C("#05040a")); R(100, 36, 56, 1, C("#ffd24f")); text(128, 42, name.to_upper(), 4, C("#ffd24f"), true, 52.0)
	# drum kit: bass drum, toms, a cymbal that wobbles on the hit
	folk(pp[3], 128, 74 + bob)
	draw_circle(Vector2(128, 74), 6, C("#e8e4dc")); draw_circle(Vector2(128, 74), 5, C("#c8102e")); draw_circle(Vector2(128, 74), 2, C("#e8e4dc"))
	draw_circle(Vector2(120, 68), 2.5, C("#c8c8d0")); draw_circle(Vector2(136, 68), 2.5, C("#c8c8d0"))
	R(140, 60 + (1 if hit else 0), 8, 1, C("#e0c060")); R(143, 61, 1, 13, C("#6a6a72"))
	# guitarist and bassist, swinging their instruments
	for side in [[108.0, pp[1], "#4ff3ff"], [148.0, pp[2], "#ff4fd8"]]:
		var sw = sin(b * PI) * 1.0
		folk(side[1], side[0], 90 + bob)
		draw_line(Vector2(side[0] - 5, 82 + sw), Vector2(side[0] + 7, 74 - sw), C("#6a4a2a"), 1.0)
		draw_circle(Vector2(side[0] - 4, 82 + sw), 2.6, C(side[2]))
	# the singer at the mic stand, front and centre
	folk(pp[0], 128, 92 + (bob if int(b) % 2 == 0 else 0.0))
	R(134, 76, 1, 16, C("#3a3a40")); draw_circle(Vector2(134, 76), 1.4, C("#2a2a2a"))
	# little amps on the floor
	for ax in [100, 152]:
		R(ax - 4, 84, 8, 8, C("#1a1a20")); R(ax - 3, 85, 6, 5, C("#2a2a30")); R(ax - 4, 84, 8, 1, C("#c8a040"))


## The resident robot DJ: chrome head, shades, gold chain, headphones, nodding on the beat.
func _robot_dj(x: float, y: float, b: float) -> void:
	var nod = 1.0 if fmod(b, 1.0) < 0.22 else 0.0
	var hy = y - nod
	var chrome = C("#c8d0dc")
	var dark = C("#5a6478")
	# body in a black tee, chrome arms on the decks
	R(x - 4, y - 9, 8, 6, C("#141418")); R(x - 4, y - 9, 8, 1, C("#2a2a32"))
	R(x - 6, y - 8, 2, 4, chrome); R(x + 4, y - 8, 2, 4, chrome)
	var hand = 1.0 if fmod(b * 0.5, 1.0) < 0.5 else 0.0
	R(x - 7, y - 4 - hand, 2, 1, chrome); R(x + 5, y - 4 - (1.0 - hand), 2, 1, chrome)
	# gold chain with a little record pendant
	R(x - 2, y - 8, 1, 1, C("#ffd24f")); R(x + 1, y - 8, 1, 1, C("#ffd24f")); R(x - 1, y - 7, 2, 1, C("#ffd24f")); R(x - 1, y - 6, 2, 2, C("#c8a040"))
	# chrome head, black shades with a glint, antenna, headphones
	R(x - 4, hy - 16, 8, 7, chrome); R(x - 4, hy - 16, 8, 1, C("#f0f4fa")); R(x - 4, hy - 10, 8, 1, dark)
	R(x - 4, hy - 14, 8, 2, C("#0a0a12")); R(x - 3, hy - 14, 1, 1, C("#8fd8ff")); R(x + 1, hy - 14, 1, 1, C("#8fd8ff"))
	R(x - 1, hy - 11, 2, 1, dark)
	R(x - 5, hy - 17, 10, 1, C("#2a2a32")); R(x - 6, hy - 15, 2, 4, C("#ff4fd8")); R(x + 4, hy - 15, 2, 4, C("#ff4fd8"))
	R(x, hy - 19, 1, 2, dark); R(x, hy - 20, 1, 1, C("#ff3a3a") if int(b) % 2 == 0 else C("#4ff3ff"))


func _dancer(d: Dictionary) -> void:
	var p = dance_pose(_beat() * 0.5, d.seed)
	var up = d.arms and fmod(_beat() + d.seed, 2.0) < 1.0
	if d.kind != "human":
		person(d.merged({"face": p.row, "moving": p.moving, "walk": p.walk}), d.x + p.dx, d.y + p.dy)
		if up:
			var hc = C(d.shell) if d.kind == "robot" else C("#f1c27d")
			R(d.x + p.dx - 4, d.y + p.dy - 16, 1, 3, hc); R(d.x + p.dx + 3, d.y + p.dy - 16, 1, 3, hc)
		return
	var dir = -1 if p.row == 2 else 1
	var seed = int(d.seed * 997.0)
	folk(seed, d.x + p.dx, d.y + p.dy, dir, up, p.row == 1)
	if d.get("beer", false) and not up and p.row != 1:
		_beer(d.x + p.dx + 7 * dir, d.y + p.dy - 9)


## A beer held at hand height.
func _beer(x: float, y: float) -> void:
	R(x - 1, y - 3, 3, 4, C("#e0a030")); R(x - 1, y - 4, 3, 1, C("#f4f1e8")); R(x + 2, y - 2, 1, 2, C("#c8c8d0"))


func lights() -> Array:
	var b = 1.0 - fmod(_beat(), 1.0)
	if Game.rave > 0:
		var R2 = []
		for i in 5:
			R2.append([40 + i * 45, 80 + sin(tp * 2 + i) * 30, 70, Color.from_hsv(fmod(tp * 0.6 + i * 0.2, 1.0), 1.0, 1.0), 1.2])
		return R2
	var L = [[128, 64, 60, C("#ff4fd8"), 0.5 + 0.3 * b], [226, 70, 40, C("#ffb24f"), 0.45], [12, 48, 16, C("#5dff9a"), 0.5], [128, 26, 50, C("#ff4fd8"), 0.4]]
	for i in 3:
		L.append([110 + sin(tp * (0.5 + i * 0.21) + i * 1.7) * 80, 116, 40, [C("#4ff3ff"), C("#c6ff4f"), C("#b48cff")][i], 0.5])
	return L


func ambient() -> Color:
	if Game.rave > 0:
		return Color.from_hsv(fmod(tp * 0.4, 1.0), 0.5, 0.75)
	return Color(0.42, 0.38, 0.52)
