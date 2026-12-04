extends RefCounted
## The newsstand on the canal: a New York style kiosk selling this month's mini magazines.
## Every issue is generated from what's going on in your game (the charts, your shop, your label,
## the club, Neuro Tune, the weather) and opens full screen: flip through a cover, three articles
## with pictures and a back-page ad. Vinyl Weekly's insider column tips next year's rising genre.

const MAGS := [
	{"id": "vinyl", "n": "VINYL WEEKLY", "price": 4.0, "c": "#ff4fd8", "bg": "#1a0e22", "d": "Music industry news, charts and interviews."},
	{"id": "gazette", "n": "GRACHT GAZETTE", "price": 3.0, "c": "#ffd27a", "bg": "#f1e8d4", "d": "Amsterdam news, the canal, the weather."},
	{"id": "neuro", "n": "NEURO NEWS", "price": 0.0, "c": "#4ff3ff", "bg": "#e8f4ff", "d": "Free. Printed by Neuro Tune. Mostly about Neuro Tune."},
]
const BAND_A := ["The", "Neon", "Lunar", "Chrome", "Velvet", "Static", "Canal", "Holo", "Binary", "Tulip"]
const BAND_B := ["Drifters", "Pilots", "Machines", "Sisters", "Ghosts", "Orbit", "Cassettes", "Riot", "Echoes", "Lovers"]


static func open(m) -> void:
	var mo = int(Game.s.m)
	m.popup("Canal Newsstand", func(v):
		v.add_child(m.label("A green kiosk with a striped awning, straight off a New York corner. The robot behind the counter is buried in a crossword. \"Read all about it.\"", 16))
		for mg in MAGS:
			var owned = Game.s.flags.has("mag_%s_%d" % [mg.id, mo])
			var cost = roundf(float(mg.price) * Game.K())
			var row = HBoxContainer.new()
			row.add_theme_constant_override("separation", 12)
			var info = VBoxContainer.new()
			info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			info.add_child(m.label("%s · %s" % [mg.n, Game.date_str(mo)], 17, Color(mg.c)))
			info.add_child(m.label(mg.d, 13, Color("#93a8cc")))
			row.add_child(info)
			var t = Settings.T("Read again") if owned else (Settings.T("Take one (free)") if cost <= 0.0 else Settings.T("Buy (%s)") % Game.money(cost))
			row.add_child(m.btn(t, func():
				if not owned:
					if Game.s.cash < cost:
						return
					Game.s.cash -= cost
					Game.s.flags["mag_%s_%d" % [mg.id, mo]] = 1
					Sfx.play("buy", -6)
				read(m, mg), not owned and Game.s.cash < cost))
			v.add_child(row)
		v.add_child(m.btn("Leave", m.close_popup)))


## The full-screen reader.
static func read(m, mg: Dictionary) -> void:
	var pages = issue(mg)
	m.popup(mg.n, func(v):
		var r = Reader.new()
		r.pages = pages
		r.mag = mg
		r.custom_minimum_size = Vector2(1180, 560)
		v.add_child(r)
		var row = HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		row.add_child(m.btn("< Page", func(): r.flip(-1)))
		row.add_child(m.btn("Page >", func(): r.flip(1)))
		var gap = Control.new()
		gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(gap)
		row.add_child(m.btn("Close", m.close_popup))
		v.add_child(row))


# ---------- generating an issue ----------
static func _band(r: RandomNumberGenerator) -> String:
	return "%s %s" % [BAND_A[r.randi() % BAND_A.size()], BAND_B[r.randi() % BAND_B.size()]]


static func issue(mg: Dictionary) -> Array:
	var r = RandomNumberGenerator.new()
	r.seed = int(Game.s.m) * 977 + hash(mg.id)
	var y = Game.year()
	var hot = Game.hot(y)
	var shop = String(Game.s.name)
	var pages = []
	var arts = []
	match mg.id:
		"vinyl":
			var g1 = hot[0]; var g2 = hot[1] if hot.size() > 1 else hot[0]; var g3 = hot[2] if hot.size() > 2 else hot[0]
			arts.append({"t": Settings.T("%s still rules the charts") % g1.n, "pic": "chart",
				"b": Settings.T("This month's sales are in, and %s sits on top again, with %s and %s close behind. Shop owners who keep those crates full are smiling; everyone else is dusting.") % [g1.n, g2.n, g3.n], "cap": Settings.T("The top genres this month")})
			var band = _band(r)
			arts.append({"t": Settings.T("Meet %s") % band, "pic": "band",
				"b": Settings.T("They rehearse in a houseboat, they record on tape, and their %s single is everywhere. \"We don't want music in your head,\" says their singer. \"We want it in your hands.\"") % hot[r.randi() % mini(4, hot.size())].n, "cap": Settings.T("%s, live on the canal") % band})
			# the insider tip is real: the genre rising most into next year
			var best = null
			var gain = -9.0
			for g in Game.GENRES:
				var dlt = Game.pop(g, y + 1.0) - Game.pop(g, y)
				if dlt > gain:
					gain = dlt; best = g
			arts.append({"t": Settings.T("Insider: next year belongs to %s") % best.n, "pic": "record",
				"b": Settings.T("Our sources at the pressing plants say orders for %s are climbing fast. Smart shops will stock up before the rush. You didn't hear it from us.") % best.n, "cap": Settings.T("Test pressings, fresh off the line")})
			var lab = Game.s.get("label", {})
			if lab.get("on", false) and not lab.artists.is_empty():
				var a = lab.artists[r.randi() % lab.artists.size()]
				arts[1] = {"t": Settings.T("%s, the pride of %s") % [a.name, shop], "pic": "band",
					"b": Settings.T("Signed to the little label run out of %s, %s has %d fans and counting. \"They let us be weird,\" they tell us. Labels with a heart: who knew?") % [shop, a.name, int(a.fans)], "cap": a.name}
			var djr = int(Game.s.get("dj", {}).get("xp", 0))
			if djr > 0:
				var dj = load("res://scripts/dj.gd")
				arts[0].b += " " + Settings.T("Spotted behind the decks at the club: the owner of %s, now a %s. The crowd approves.") % [shop, Settings.T(dj.rank_name())]
		"gazette":
			var rain = (int(Game.s.m) * 7 + 3) % 4 == 0
			arts.append({"t": Settings.T("Canal water level: %s") % (Settings.T("high again") if rain else Settings.T("holding steady")), "pic": "canal",
				"b": (Settings.T("More rain this month. The houseboats are bobbing, the bike lanes are rivers, and the city says the new dikes are fine. Probably.") if rain else Settings.T("A dry spell on the canals. Tourists are out on pedal boats, the herons are fat, and nobody is complaining.")), "cap": Settings.T("The canal at dawn")})
			var st = Game.s.get("story", {})
			var neuro_t = Settings.T("Neuro Tune buys another block") if float(st.get("rent_mult", 1.0)) > 1.0 else Settings.T("Neuro Tune eyes the canal")
			arts.append({"t": neuro_t, "pic": "tower",
				"b": Settings.T("The music-streaming giant says it wants to \"modernise\" the old canal. Shopkeepers say it wants their rent. A spokesperson in a silver suit declined to comment, then commented for twenty minutes."), "cap": Settings.T("The Neuro Tune tower at the edge of town")})
			var rep = int(Game.s.rep)
			arts.append({"t": Settings.T("%s: the canal's favourite shop?") % shop if rep >= 60 else Settings.T("Small shop, big dreams: %s") % shop, "pic": "shop",
				"b": Settings.T("Locals rate it %d out of 100. \"They know what I want before I do,\" says one regular. \"Also the dog is very good.\"") % rep, "cap": Settings.T("%s on the canal") % shop})
			if Game.s.club.owned:
				arts[2].b += " " + Settings.T("Their club, %s, packed the old printing house again this month.") % String(Game.s.club.name)
		"neuro":
			arts.append({"t": Settings.T("Why hold music when you can BE music?"), "pic": "robot",
				"b": Settings.T("Neuro Tune streams four billion songs straight to your cortex. No crates. No dust. No waiting. Just bliss. Subscribe today: your first thought is free."), "cap": Settings.T("Happy Neuro Tune listener, 2nd day")})
			arts.append({"t": Settings.T("Record shops: a health risk?"), "pic": "record",
				"b": Settings.T("Experts we pay agree: dusty records may cause nostalgia, conversation and joy. Neuro Tune's clean digital feed causes none of these. Stay safe."), "cap": Settings.T("A dangerous object")})
			arts.append({"t": Settings.T("Ms Vane: \"The canal will thank us\""), "pic": "tower",
				"b": Settings.T("Neuro Tune's acquisitions chief shares her vision: glass, light, and a data tower where the noisy little shops used to be. \"Progress is a song,\" she says. \"We wrote it.\""), "cap": Settings.T("Artist's impression")})
	# cover, the three articles, a back-page ad
	pages.append({"kind": "cover", "lines": arts.map(func(a): return a.t), "pic": arts[0].pic})
	for a in arts:
		pages.append({"kind": "article", "t": a.t, "b": a.b, "pic": a.pic, "cap": a.cap})
	var ads = [["ad", Settings.T("GROOVE RECORDS · on the canal since before you were born"), "shop"],
		["ad", Settings.T("THE HUIS VAN GELUK · feeling lucky? · De Wallen"), "dice"],
		["ad", Settings.T("TULIP TURF · robot horse racing · every day at the edge of town"), "horse"]]
	if mg.id == "neuro":
		ads = [["ad", Settings.T("NEURO TUNE · Don't think. Listen."), "robot"]]
	var ad = ads[r.randi() % ads.size()]
	pages.append({"kind": "ad", "t": ad[1], "pic": ad[2]})
	return pages


## The magazine itself: a page at a time, with a page-turn slide.
class Reader extends Control:
	var pages: Array = []
	var mag: Dictionary
	var page := 0
	var slide := 0.0
	var tp := 0.0

	func _ready() -> void:
		focus_mode = Control.FOCUS_ALL

	func flip(d: int) -> void:
		var np = clampi(page + d, 0, pages.size() - 1)
		if np != page:
			page = np
			slide = float(d)
			Sfx.play("card", -8)

	func _input(e: InputEvent) -> void:
		if not is_visible_in_tree():
			return
		var d = 0
		if e is InputEventKey and e.pressed and not e.echo:
			d = -1 if e.keycode in [KEY_LEFT, KEY_A] else (1 if e.keycode in [KEY_RIGHT, KEY_D, KEY_SPACE] else 0)
		elif e is InputEventJoypadButton and e.pressed:
			d = -1 if e.button_index in [JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_DPAD_LEFT] else (1 if e.button_index in [JOY_BUTTON_RIGHT_SHOULDER, JOY_BUTTON_DPAD_RIGHT] else 0)
		if d != 0:
			flip(d)
			get_viewport().set_input_as_handled()

	func _process(dt: float) -> void:
		tp += dt
		slide = move_toward(slide, 0.0, dt * 5.0)
		queue_redraw()

	func _draw() -> void:
		var f = get_theme_font("font", "Label")
		var big = load("res://art/fonts/press_start_2p.woff2")
		var paper = Color(mag.bg)
		var ink = Color("#141018") if paper.v > 0.5 else Color("#f4f1e8")
		var accent = Color(mag.c)
		var w = 760.0
		var x0 = (size.x - w) / 2.0 + slide * 120.0
		var pr = Rect2(x0, 0, w, size.y)
		draw_rect(Rect2(x0 + 8, 8, w, size.y), Color(0, 0, 0, 0.4))
		draw_rect(pr, paper)
		var P = pages[page]
		# masthead
		draw_rect(Rect2(x0, 0, w, 54), accent if P.kind != "ad" else Color("#141018"))
		draw_string(big, Vector2(x0 + 20, 38), String(mag.n), HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color("#141018") if P.kind != "ad" else accent)
		draw_string(f, Vector2(x0 + w - 230, 34), "%s · %s" % [Game.date_str(Game.s.m), Settings.T("page %d of %d") % [page + 1, pages.size()]], HORIZONTAL_ALIGNMENT_RIGHT, 210, 15, Color("#141018") if P.kind != "ad" else accent)
		match P.kind:
			"cover":
				_pic(P.pic, Rect2(x0 + 20, 70, w - 40, 280), 5)
				var yy = 390.0
				for i in P.lines.size():
					draw_string(f, Vector2(x0 + 24, yy), ("★ " if i == 0 else "· ") + String(P.lines[i]), HORIZONTAL_ALIGNMENT_LEFT, w - 48, 28 if i == 0 else 20, accent if i == 0 else ink)
					yy += 46.0 if i == 0 else 34.0
				draw_string(f, Vector2(x0 + 24, size.y - 18), Settings.T("Flip the pages: arrow keys, LB/RB or the buttons below"), HORIZONTAL_ALIGNMENT_LEFT, w - 48, 13, Color(ink, 0.6))
			"article":
				draw_multiline_string(f, Vector2(x0 + 24, 96), String(P.t), HORIZONTAL_ALIGNMENT_LEFT, w - 48, 30, 2, accent if paper.v < 0.5 else Color("#8a1a3a"))
				_pic(P.pic, Rect2(x0 + 24, 150, 300, 220), 3)
				draw_string(f, Vector2(x0 + 24, 392), String(P.cap), HORIZONTAL_ALIGNMENT_LEFT, 300, 13, Color(ink, 0.65))
				draw_multiline_string(f, Vector2(x0 + 344, 172), String(P.b), HORIZONTAL_ALIGNMENT_LEFT, w - 368, 23, 12, ink)
				# a pull quote: the headline again, big, across the bottom
				draw_rect(Rect2(x0 + 24, 418, w - 48, 3), accent)
				draw_multiline_string(f, Vector2(x0 + 24, 456), "\u201c" + String(P.t) + "\u201d", HORIZONTAL_ALIGNMENT_CENTER, w - 48, 24, 2, Color(ink, 0.8))
				draw_rect(Rect2(x0 + 24, 500, w - 48, 3), accent)
			"ad":
				_pic(P.pic, Rect2(x0 + 60, 90, w - 120, 300), 5)
				draw_multiline_string(f, Vector2(x0 + 40, 440), String(P.t), HORIZONTAL_ALIGNMENT_CENTER, w - 80, 26, 3, ink)
				draw_string(f, Vector2(x0 + 24, size.y - 18), Settings.T("ADVERTISEMENT"), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(ink, 0.5))

	## Little pixel-art pictures, drawn on a 64x40 grid scaled up into the frame.
	func _pic(kind: String, r: Rect2, _s: int) -> void:
		var sx = r.size.x / 64.0
		var sy = r.size.y / 40.0
		var B = func(x: float, y: float, w: float, h: float, c: Color): draw_rect(Rect2(r.position.x + x * sx, r.position.y + y * sy, w * sx, h * sy), c)
		B.call(0, 0, 64, 40, Color("#0e1222"))
		match kind:
			"chart":
				var hs = Game.hot(Game.year())
				var lf = get_theme_font("font", "Label")
				for i in mini(5, hs.size()):
					var hgt = 26.0 * Game.pop(hs[i], Game.year()) / maxf(0.01, Game.pop(hs[0], Game.year()))
					B.call(6 + i * 11, 32 - hgt, 8, hgt, Color(hs[i].c))
					draw_string(lf, Vector2(r.position.x + (4 + i * 11) * sx, r.position.y + 38 * sy), String(hs[i].n), HORIZONTAL_ALIGNMENT_CENTER, 12 * sx, 13, Color("#c8d0dc"))
				B.call(4, 32, 56, 1, Color("#93a8cc"))
			"band":
				# a stage under three spotlights, the band lit up in neon
				B.call(0, 0, 64, 40, Color("#160c22"))
				var lc = [Color("#ff4fd8"), Color("#4ff3ff"), Color("#ffd27a")]
				for i in 3:
					var bx = 14 + i * 16
					var bob = 1.0 if sin(tp * 6.0 + i) > 0 else 0.0
					draw_colored_polygon(PackedVector2Array([Vector2(r.position.x + (bx + 1) * sx, r.position.y), Vector2(r.position.x + (bx + 5) * sx, r.position.y),
						Vector2(r.position.x + (bx + 12) * sx, r.position.y + 30 * sy), Vector2(r.position.x + (bx - 6) * sx, r.position.y + 30 * sy)]), Color(lc[i], 0.18))
					B.call(bx, 13 - bob, 6, 6, Color("#f1c27d")); B.call(bx, 12 - bob, 6, 2, Color(["#5dff6a", "#1a1a22", "#ff8a3d"][i]))
					B.call(bx - 1, 19 - bob, 8, 9, lc[i]); B.call(bx, 28, 2, 3, Color("#2a2c3e")); B.call(bx + 4, 28, 2, 3, Color("#2a2c3e"))
				B.call(24, 22, 12, 3, Color("#c8883a")); B.call(36, 21, 2, 6, Color("#c8883a"))  # a guitar
				B.call(46, 18, 1, 13, Color("#9aa6b8")); B.call(45, 17, 3, 2, Color("#9aa6b8"))  # mic stand
				B.call(0, 31, 64, 9, Color("#2a1a34")); B.call(0, 31, 64, 1, Color("#ff4fd8"))
			"record":
				var c = r.position + r.size / 2.0
				draw_circle(c, r.size.y * 0.42, Color("#08080c"))
				for k in 4:
					draw_arc(c, r.size.y * (0.18 + k * 0.06), 0, TAU, 40, Color("#22222c"), 2.0)
				draw_circle(c, r.size.y * 0.12, Color("#ff4fd8"))
				var a = tp * 2.0
				draw_line(c + Vector2(cos(a), sin(a)) * r.size.y * 0.15, c + Vector2(cos(a), sin(a)) * r.size.y * 0.4, Color(1, 1, 1, 0.25), 2.0)
			"canal":
				B.call(0, 0, 64, 18, Color("#6ab0e0"))
				for i in 8:
					B.call(i * 8, 6 + (i * 3) % 5, 7, 14 - (i * 3) % 5, Color(["#6a3a2a", "#8a5a3a", "#4a3a5a", "#7a2a2a"][i % 4]))
					B.call(i * 8 + 2, 10 + (i * 3) % 5, 2, 2, Color("#ffe9a8"))
				B.call(0, 20, 64, 20, Color("#2a5a7a"))
				for i in 6:
					B.call(fmod(i * 11 + tp * 3.0, 64), 26 + i % 3 * 4, 5, 1, Color(1, 1, 1, 0.3))
			"tower":
				B.call(0, 0, 64, 40, Color("#1a2a4a"))
				B.call(26, 2, 12, 36, Color("#4ff3ff", 0.35)); B.call(28, 4, 8, 34, Color("#9fefff", 0.5))
				for k in 8:
					B.call(28, 6 + k * 4, 8, 1, Color("#0e1222"))
				B.call(24, 2, 16, 2, Color("#4ff3ff"))
				B.call(0, 36, 64, 4, Color("#141018"))
			"shop":
				B.call(8, 6, 48, 32, Color("#2a3446")); B.call(12, 4, 40, 6, Color("#05060c")); B.call(12, 4, 40, 1, Color("#4ff3ff"))
				B.call(14, 14, 18, 18, Color("#c8d0dc", 0.6)); B.call(36, 14, 12, 24, Color("#141824"))
				for k in 4:
					B.call(15 + k * 4, 22, 3, 4, Color(["#ff4fd8", "#4ff3ff", "#ffd27a", "#c6ff4f"][k]))
				B.call(8, 36, 48, 2, Color("#ff4fd8"))
			"robot":
				B.call(22, 6, 20, 18, Color("#c8d0dc")); B.call(24, 12, 16, 4, Color("#0a0a14"))
				B.call(26 + (int(tp * 2) % 2) * 6, 13, 4, 2, Color("#4ff3ff"))
				B.call(31, 2, 2, 4, Color("#9aa6b8")); B.call(18, 24, 28, 14, Color("#9aa6b8"))
				B.call(30, 28, 4, 4, Color("#4ff3ff"))
			"dice":
				B.call(18, 10, 14, 14, Color("#f4f1e8")); B.call(34, 16, 14, 14, Color("#ff3a3a"))
				for d in [[21, 13], [27, 19], [24, 16]]:
					B.call(d[0], d[1], 2, 2, Color("#141018"))
				for d in [[37, 19], [43, 25]]:
					B.call(d[0], d[1], 2, 2, Color("#f4f1e8"))
			"horse":
				var run = fmod(tp * 20.0, 80.0) - 10.0
				B.call(0, 32, 64, 8, Color("#2a6a3a"))
				B.call(run, 18, 14, 8, Color("#c8d0dc")); B.call(run + 12, 13, 5, 7, Color("#c8d0dc")); B.call(run + 14, 14, 1, 1, Color("#ff4fd8"))
				for k in 4:
					B.call(run + 1 + k * 4, 26, 2, 6, Color("#9aa6b8"))
