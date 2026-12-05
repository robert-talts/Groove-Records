extends Pix
## The canal street: the robot park, houses, the shop front, the coffeeshop,
## De Wallen, the Huis van Geluk, vending machines, rides, the houseboat, fishing,
## romance characters, pedestrians and the bike lane.

## The city is a ring of districts that share one coordinate line, each showing its own slice:
## the canal (home), De Wallen, the edge of town and Museumplein. Walk off either end of a
## district and you come out in the next one round the ring.
const DIST := {
	"canal": {"n": "The canal", "x0": -300.0, "x1": 1260.0, "blocks": [[252, 346]],
		"trees": [20, 168, 378, 545, 650, 790, 935, 1076, 1180], "lamps": [-250, -150, -40, 95, 236, 452, 580, 680, 860, 1128, 1236], "racks": [600, 835, 1050], "tram": 1004.0},
	"wallen": {"n": "De Wallen", "x0": 440.0, "x1": 1440.0, "blocks": [[960, 1068], [1110, 1200], [1260, 1360]],
		"trees": [545, 790, 1400], "lamps": [470, 580, 680, 860, 1100, 1236, 1395], "racks": [835], "tram": 1225.0},
	"edge": {"n": "Edge of town", "x0": 1240.0, "x1": 2260.0, "blocks": [[1454, 1570], [1580, 1696], [1730, 1970], [2010, 2160]],
		"trees": [1290, 2210], "lamps": [1270, 1395, 1712, 1990, 2180], "racks": [1300], "tram": 1350.0},
	"museum": {"n": "Museumplein", "x0": 600.0, "x1": 1640.0, "blocks": [[860, 1010], [1390, 1540]],
		"trees": [1560, 1610], "lamps": [620, 850, 1028, 1360, 1550, 1620], "racks": [1050], "tram": 1046.0},
}
const RING := ["canal", "wallen", "edge", "museum"]
var district := "canal"
var SW := 1260.0
var PX0 := -300.0
var BLOCKS: Array = DIST.canal.blocks
var TREES: Array = DIST.canal.trees
var LAMPS: Array = DIST.canal.lamps
var BIKE_RACKS: Array = DIST.canal.racks
var houses_by := {}
## where each parked ride was left, and in which district
var park_d := {"bike": "canal", "moto": "canal", "skate": "canal", "car": "canal"}
## which district each fixed spot belongs to; anything not listed is on the canal
const SPOT_D := {"comedy": "wallen", "coffee": "wallen", "casino": "wallen", "club": "wallen", "bouncer": "wallen", "uva": "museum", "museum": "museum",
	"market": "museum", "races": "edge", "warehouse": "edge", "tower": "edge", "scrap": "edge", "garage": "edge"}
const ROM_D := {"mira": "wallen", "zara": "wallen", "nova": "canal"}
const NPC_D := {}
const DOORX := 325.0
const CASDOOR := 1010.0
const UVA_X := 1390.0      # the University of Amsterdam, 150 px wide
const UVA_DOOR := 1465.0
const CLUBDOOR := 1310.0
const COMEDY_DOOR := 1155.0
## The Museumplein market, laid out like the Albert Cuyp: two long rows of stalls, each its own trade.
const STALLS := [[640, "stroop"], [672, "tulips"], [704, "cheese"], [736, "records"], [768, "herring"], [800, "fruit"], [832, "clothes"],
	[1080, "poffer"], [1112, "antiques"], [1144, "cheese"], [1176, "tulips"], [1208, "records"], [1240, "bikes"], [1272, "fruit"], [1304, "herring"], [1336, "stroop"]]
## Shoppers browsing the stalls: x, y, seed, facing (1 right, -1 left, 0 the stall)
const SHOPPERS := [[655, 110, 31, 0], [690, 114, 47, -1], [742, 109, 58, 0], [782, 113, 66, 1], [818, 110, 71, 0],
	[626, 113, 23, 1], [710, 111, 39, 0], [762, 114, 51, -1], [846, 112, 77, -1],
	[1094, 111, 83, 0], [1130, 114, 97, 1], [1150, 110, 101, 0], [1250, 112, 119, 0], [1342, 111, 139, 0], [1190, 109, 105, 0], [1226, 113, 113, -1], [1288, 110, 127, 0], [1322, 114, 133, 1]]
const RACEDOOR := 1638.0
const CHESS_X := [-262, -205, -150, -95]
const VEND_SPR := ["#e0c060", "#ff4fd8", "#4ff3ff", "#5dff9a", "#ff4fd8", "#e0c060"]
## Canal elms along the pavement (they change with the seasons).
var avond_x := 1217.0      # the corner night shop that sells vending stock
const VGM_POST := 762.0   # the fingerpost to the Van Gogh Museum
const KIOSK_X := 700.0    # the New York style newsstand
const CLUB_BAY := 1372.0  # a marked parking bay outside the club (De Wallen)
const GARAGE_X := 1480.0  # Garage Pistons at the edge of town: the open bay
const VGM_BANNER := 940.0  # the museum's banner hung on a facade
# the canal road, between the pavement and the bike lane: westbound lane on top, eastbound below
const ROAD_TOP := 117.0
const ROAD_BOT := 126.0
const LANE_W := 121.0
const LANE_E := 125.0
## Cars you can buy: [upgrade id, name, body, accent, glow, style, speed mult, top km/h]
## style 0 coupe, 1 GT with a rear wing, 2 Gridrunner with neon outlines
const CAR_MODELS := [["car_coupe", "Vapor Coupe", "#ff4fd8", "#4ff3ff", "#4ff3ff", 0, 1.0, 110.0],
	["car_gt", "Sunset GT", "#ff8a3d", "#b48cff", "#ff4fd8", 1, 1.15, 135.0],
	["car_grid", "Gridrunner X", "#141420", "#4ff3ff", "#4ff3ff", 2, 1.3, 165.0]]
const TRAFFIC_COLS := [["#e8e4dc", "#ff4fd8", "#ff4fd8"], ["#3a6aa8", "#ffd27a", "#4ff3ff"], ["#c83a3a", "#ffd27a", "#ff8a3d"],
	["#2a2a32", "#c6ff4f", "#c6ff4f"], ["#ffd24f", "#141414", "#ffd24f"], ["#5dff9a", "#1a3a2a", "#5dff9a"], ["#b48cff", "#e8e4dc", "#b48cff"]]
var cars: Array = []
var car_t := 1.0
var park_strollers: Array = []
var stroll_t := 0.0
# graffiti: a tagger now and then sprays a throw-up on a plain ground-floor wall
var students: Array = []
var stu_t := 1.0
var tagger = null
var tag_t := 240.0
var mist: Array = []
const TAG_WORDS := ["NEO", "ZAP", "DUB", "VNL", "KRS", "RIOT", "404", "GRV", "ACID", "BEAT", "AMS", "HYPE"]
const TAG_COLS := [["#ff4fd8", "#1a0a2a"], ["#4ff3ff", "#0a1a2a"], ["#c6ff4f", "#14200a"], ["#ffb24f", "#2a140a"], ["#e8e4dc", "#c83a3a"], ["#ffd24f", "#2a0a3a"]]

var pl: Dictionary
var cam_x := 0.0
var houses: Array = []
var bikes: Array = []
var walkers: Array = []
var bike_t := 0.0
var walk_t := 0.0
var crash_t := 8.0
var park := {"bike": 292.0, "moto": 268.0, "skate": 244.0, "car": 206.0}
const NPC_SPR := [1, 3]  # sprites 2 and 4 looked like ninjas, so random people skip them
var fishing = null  # {st, t, bx}
const Quests := preload("res://scripts/quests.gd")
var paint_intro := 0.0  # seconds left of the brushstroke wash when you step out at night
var dog := {}  # the shop dog when you take him out: {x, y, walk, dir, sniff}
var fish_anim = null
var floats: Array = []
var coffee_x := 0.0
var clog_x := 880.0
var automat_x := 1140.0
var cafe_x := -999.0  # the internet cafe's door (set when the canal is laid out)
var cam_f := 0.0


func _ready() -> void:
	set_district("canal")


## Move the street to another district: new bounds, new buildings, fresh crowds.
func set_district(d: String) -> void:
	if tow != null:
		_tow_finish()  # you walked off: the truck gets there without you watching
	if not DIST.has(d):
		d = "canal"
	district = d
	var D = DIST[d]
	PX0 = D.x0; SW = D.x1; BLOCKS = D.blocks; TREES = D.trees; LAMPS = D.lamps; BIKE_RACKS = D.racks
	houses = []; bikes = []; walkers = []; cars = []; students = []; park_strollers = []; tagger = null
	fishing = null; mist = []
	_build_houses()


func _build_houses() -> void:
	var x = -4.0 if district == "canal" else PX0 - 4.0
	var i = 0
	while x < SW:
		var inb = false
		for b in BLOCKS:
			if x >= b[0] and x < b[1]:
				x = b[1]
				inb = true
		if inb:
			continue
		var w = 30.0 + (i * 7) % 14
		for b in BLOCKS:
			if x < b[0] and x + w > b[0]:
				w = b[0] - x
			if x < b[0] and b[0] - (x + w) > 0 and b[0] - (x + w) < 20:
				w = b[0] - x
		var h = {"x": x, "w": w, "top": 10.0 + (i * 13) % 18, "c": HOUSE[(i * 5) % HOUSE.size()], "g": i % 3, "i": i}
		if district == "wallen":
			if x <= 720 and x + w > 720:
				h.cs = true
				coffee_x = x + w / 2.0
			elif (x >= 456 and x + w <= 700) or (x >= 1070 and x + w <= 1255 and i % 2 == 0):
				h.rld = true
		elif district == "museum":
			h.grand = true
		elif district == "edge":
			h.brick = true
		elif x <= 420 and x + w > 420:
			h.cheese = true
		elif x <= 880 and x + w > 880:
			h.souv = true
			clog_x = x + w / 2.0
		elif x <= 1140 and x + w > 1140:
			h.automat = true
			automat_x = x + w / 2.0
		elif x <= 1215 and x + w > 1215:
			h.avond = true
			avond_x = x + w / 2.0
		houses.append(h)
		x += w
		i += 1
	if district != "canal":
		return
	# one shopfront becomes the internet cafe: the first wide enough house with nothing in front of it
	for h in houses:
		if h.w < 30 or h.x < 40 or h.get("cs", false) or h.get("rld", false) or h.get("cheese", false) or h.get("souv", false) or h.get("automat", false) or h.get("avond", false):
			continue
		var clear = true
		for tx in TREES:
			if tx + 20 > h.x and tx - 20 < h.x + h.w:
				clear = false
		# nor a vending machine, cart, food stand, bench or chess table in front of it
		var props = spots().map(func(sp): return float(sp.x)) + [98.0]
		for px in props:
			if px + 16 > h.x and px - 16 < h.x + h.w:
				clear = false
		if clear:
			h.cafe = true
			cafe_x = h.x + h.w / 2.0
			break


# ---------- simulation ----------
func sim(dt: float) -> void:
	bike_t -= dt
	if bike_t <= 0:
		bike_t = 0.8 + randf() * 2.0
		var d = 1.0 if randf() < 0.5 else -1.0
		bikes.append({"x": PX0 - 10 if d > 0 else SW + 10, "d": d, "v": 45.0 + randf() * 25.0, "c": ["#ff4fd8", "#4ff3ff", "#ffb24f", "#e8e4dc", "#c6ff4f"].pick_random(),
			"spr": NPC_SPR.pick_random(), "pp": randi() % PP_N, "skate": randf() < 0.4, "crash": false, "ct": 0.0})
	if not Game.s.done.has("crash" + str(Game.s.m)):
		crash_t -= dt
		if crash_t <= 0:
			crash_t = 4 + randf() * 12
			var vis = bikes.filter(func(b): return not b.crash and absf(b.x - (cam_x + VW / 2.0)) < VW / 2.0 - 13.0)
			if vis.size() > 0:
				var b = vis.pick_random()
				b.crash = true; b.rx = b.x; b.ry = 127.0; b.vx = b.d * 22; b.vy = -34.0
				Game.s.done["crash" + str(Game.s.m)] = 1
	for b in bikes:
		if b.crash:
			b.ct += dt
			if b.ry < 121 or b.vy < 0:
				b.rx += b.vx * dt; b.vy += 95 * dt; b.ry += b.vy * dt
				if b.ry >= 121 and b.vy > 0:
					b.ry = 121.0; b.vy = 0.0
		else:
			b.x += b.d * b.v * dt
	bikes = bikes.filter(func(b): return b.x > PX0 - 14 and b.x < SW + 14 and not (b.crash and b.ct > 3.6))
	_traffic(dt)
	_tow_tick(dt)
	if district == "canal":
		_park_strollers(dt)
	_taggers(dt)
	if district == "museum":
		_students(dt)
	walk_t -= dt
	if walk_t <= 0:
		walk_t = 1.2 + randf() * 2.4
		var d2 = 1.0 if randf() < 0.5 else -1.0
		walkers.append({"x": PX0 - 8 if d2 > 0 else SW + 8, "y": 103.0 + randf() * 11.0, "d": d2, "v": 12.0 + randf() * 8.0, "spr": NPC_SPR.pick_random(), "pp": randi() % PP_N, "walk": 0.0,
			"kind": "alien" if randf() < 0.05 else ["human", "human", "human", "robot", "cyborg"].pick_random(), "shell": "#c8d0dc", "glow": "#ff4fd8", "skin": "#f1c27d", "shirt": "#3a5a7a",
			"hold": ["", "", "", "", "mug", "mug", "can", "snack"].pick_random(), "seed": randf() * 5.0})
	for w in walkers:
		w.x += w.d * w.v * dt
		w.walk += dt
	walkers = walkers.filter(func(w): return w.x > PX0 - 12 and w.x < SW + 12)
	if fishing != null:
		fishing.t -= dt
		if fishing.st == "wait" and fishing.t <= 0:
			fishing.st = "bite"; fishing.t = 1.3
			Sfx.play("bloop")
		elif fishing.st == "bite" and fishing.t <= 0:
			fishing.st = "wait"; fishing.t = 3 + randf() * 5
		elif fishing.st == "reel":
			# the fish pulls back all the time; the line slackens slowly between clicks
			fishing.prog -= fishing.pull * dt
			fishing.tension = maxf(0.0, fishing.tension - 0.5 * dt)
			if fishing.prog <= 0.0:
				Sfx.play("splash", -8)
				Game.say("It got away! Too slow on the reel. Cast again.", false)
				fishing = {"st": "wait", "t": 3 + randf() * 5, "bx": fishing.bx}
			Game.say("It got away...", false)


## The best car you own (the one parked by the shop), or null.
func my_car():
	var pick = null
	for m in CAR_MODELS:
		if Game.up(m[0]) > 0:
			pick = m
	return pick


## Is anything in this lane within `gap` ahead of x, going direction d? Returns the distance or -1.
func _ahead(x: float, lane_y: float, d: float, gap: float, skip = null) -> float:
	var best = -1.0
	for c in cars:
		if c == skip or absf(c.y - lane_y) > 2.0:
			continue
		var dx = (c.x - x) * d
		if dx > 0 and dx < gap and (best < 0 or dx < best):
			best = dx
	# the player, on foot in the road or driving in this lane
	if pl.scene == "out" and pl.walk_on:
		var py = pl.pos.y
		var in_lane = (pl.ride in ["car", "moto"] and absf(py - lane_y) < 2.5) or (pl.ride == "" and not pl.drive and py > ROAD_TOP and py < ROAD_BOT + 1 and absf(py - lane_y) < 4.0)
		if in_lane:
			var dx2 = (pl.pos.x - x) * d
			if dx2 > 0 and dx2 < gap and (best < 0 or dx2 < best):
				best = dx2
	return best


## Students coming and going at the university: out of the doors and off down the street, or
## from the street up the steps and inside. Backpacks, books, the odd skateboard.
func _students(dt: float) -> void:
	stu_t -= dt
	var f = Game.dayf()
	if stu_t <= 0 and students.size() < 6 and f > 0.25 and f < 0.8:
		stu_t = 2.0 + randf() * 4.0
		var leaving = randf() < 0.5
		var d = 1.0 if randf() < 0.5 else -1.0
		students.append({"x": UVA_DOOR if leaving else UVA_DOOR - d * 140.0, "y": 101.0 if leaving else 104.0, "d": d, "leaving": leaving,
			"pp": randi() % PP_N, "walk": 0.0, "bag": ["#c83a3a", "#3a6aa8", "#2a2a32", "#3a8a4a", "#ffd24f"].pick_random(), "book": randf() < 0.4})
	for st in students:
		st.walk += dt
		if st.leaving:
			st.y = move_toward(st.y, 104.0, 6.0 * dt)
			st.x += st.d * 14.0 * dt
		else:
			if absf(st.x - UVA_DOOR) > 1.0:
				st.x += st.d * 14.0 * dt
				if (UVA_DOOR - st.x) * st.d < 0:
					st.x = UVA_DOOR
			else:
				st.y -= 6.0 * dt
	students = students.filter(func(st): return absf(st.x - UVA_DOOR) < 150 and st.y > 99.5)


func _student(st: Dictionary) -> void:
	var up = not st.leaving and absf(st.x - UVA_DOOR) <= 1.0
	var face = 1 if up else (3 if st.d > 0 else 2)
	person({"kind": "human", "spr": 1, "pp": st.pp, "face": face, "moving": true, "walk": st.walk}, st.x, st.y)
	# a backpack on the back, or a book under the arm
	var bx = st.x - 4 if face == 3 else st.x + 2
	if face == 1:
		R(st.x - 2, st.y - 10, 4, 4, C(st.bag))
	elif face != 0:
		R(bx, st.y - 10, 2, 4, C(st.bag))
	if st.book and face != 1:
		R(st.x + (2 if face == 3 else -4), st.y - 8, 2, 3, C("#e8e4dc"))


## The University of Amsterdam's Science Park building: a modern mid-rise of glass and pale
## concrete. Horizontal floor bands, a grid of tall windows (offices and labs lit at night), a
## coloured accent panel, a flat roof with the UvA sign and plant, a glass entrance with a canopy.
func _uva_front(night: bool) -> void:
	var x = UVA_X
	var w = 150.0
	var a = load_art("res://art/buildings/uva_front.png")
	if a:
		art_at(a, x, 100, w)
		return
	var f = Game.dayf()
	var lit_t = clampf((f - 0.6) / 0.12, 0.0, 1.0)
	var concrete = C("#c8ccd0")
	var band = C("#e4e6e8")
	var frame = C("#3a4048")
	var top = 6.0
	R(x, top, w, 100 - top, concrete)
	Rf(x + w - 1, top, 1, 100 - top, Color(0, 0, 0, 0.2))
	# rooftop plant room and the sign
	R(x + 12, top - 6, 44, 6, C("#9aa0a6")); R(x + 14, top - 5, 40, 1, C("#7a8086"))
	for k in 6:
		R(x + 16 + k * 6, top - 4, 3, 3, C("#5a6066"))
	R(x + w - 52, top - 10, 44, 9, C("#141418"))
	text(x + w - 30, top - 3.2, "UNIVERSITEIT VAN AMSTERDAM", 2, C("#ffffff"), true, 42)
	R(x + w - 52, top - 10, 4, 9, C("#bc0031"))
	# floors: a pale band, then a row of tall windows
	var floors = 6
	var fh = 13.0
	for fl in floors:
		var fy = top + 2 + fl * fh
		R(x, fy, w, 2, band)
		for k in 15:
			var wx = x + 3 + k * 9.8
			# a coloured accent panel up one corner of the facade
			if k == 2 and fl < 5:
				R(wx, fy + 2, 8, fh - 2, C("#4fb0a0") if fl % 2 == 0 else C("#3a9a8a"))
				continue
			var lit = float(posmod(int(wx) * 13 + fl * 7, 10)) / 10.0 < lit_t * 0.85
			var glass = C("#ffe6a8") if lit else (C("#9a8aa8") if f > 0.55 and f < 0.75 else C("#5a7a90"))
			R(wx, fy + 2, 8, fh - 2, frame)
			R(wx + 0.5, fy + 2.5, 7, fh - 3, glass)
			if not lit:
				Rf(wx + 1, fy + 3, 2, fh - 5, Color(1, 1, 1, 0.2))
			# blinds half down in some offices
			if posmod(int(wx) + fl * 3, 5) == 0:
				R(wx + 0.5, fy + 2.5, 7, 3, C("#d8d0c0"))
	# ground floor: a glass lobby under a canopy
	var gy = top + 2 + floors * fh
	R(x, gy, w, 100 - gy, C("#2a3038"))
	R(x + 2, gy + 2, w - 4, 100 - gy - 3, C("#ffe6a8") if lit_t > 0.3 else C("#4a6a80"))
	for k in 16:
		R(x + 2 + k * 9.2, gy + 2, 1, 100 - gy - 3, frame)
	R(x - 2, gy - 1, w + 4, 2, C("#e8eaec"))
	# entrance doors with the UvA red stripe
	var dx = UVA_DOOR
	R(dx - 9, gy + 1, 18, 100 - gy - 1, C("#1a2028"))
	R(dx - 8, gy + 2, 7, 100 - gy - 2, C("#bfe0f0") if lit_t <= 0.3 else C("#fff0c8")); R(dx + 1, gy + 2, 7, 100 - gy - 2, C("#bfe0f0") if lit_t <= 0.3 else C("#fff0c8"))
	R(dx - 9, gy - 3, 18, 2, C("#bc0031"))
	if lit_t > 0.3:
		glow(dx, gy + 6, 22, C("#ffe6a8"), 0.25)


## Plain ground-floor walls a tagger can paint: [x, y] spots, away from doors, shop windows,
## signs and the special shopfronts.
func _tag_spots() -> Array:
	var out = []
	for h in houses:
		if h.w < 30 or int(h.i) % 4 == 1:
			continue
		var special = false
		for k in ["cs", "rld", "cheese", "souv", "automat", "avond", "cafe"]:
			if h.get(k, false):
				special = true
		if special:
			continue
		# keep clear of carts, billboards, vending machines and other things in front of the wall
		var blocked = false
		for sp in spots():
			if absf(float(sp.x) - (h.x + 10)) < 20 and sp.id != "door":
				blocked = true
		if absf(98.0 - (h.x + 10)) < 24 or absf(VGM_POST - (h.x + 10)) < 24:
			blocked = true
		if not blocked:
			# the wall between the left edge and the door (door starts at w - 12)
			out.append(Vector2(h.x + 2, 87))
	return out


## Taggers: someone walks up with a spray can, paints a throw-up on a wall over a few seconds
## (outline, then fill, then drips), and walks off. Pieces stay (saved), up to 12.
func _taggers(dt: float) -> void:
	if not Game.s.has("graf"):
		Game.s.graf = []
	if tagger == null:
		tag_t -= dt
		if tag_t > 0:
			return
		# about one piece every month and a half to two months, and never more than 7 a year
		tag_t = Game.MONTH * randf_range(1.4, 2.0)
		var yr = str(int(Game.s.m) / 12)
		if int(Game.s.get("graf_year", {}).get(yr, 0)) >= 7:
			return
		var spots = _tag_spots().filter(func(p): return not Game.s.graf.any(func(g): return absf(g.x - p.x) < 4))
		if spots.is_empty():
			return
		# prefer a wall near where the player is, so it might be seen
		spots.sort_custom(func(a, b): return absf(a.x - pl.pos.x) < absf(b.x - pl.pos.x))
		var spot: Vector2 = spots[mini(randi() % 3, spots.size() - 1)]
		var d = 1.0 if randf() < 0.5 else -1.0
		var col = TAG_COLS.pick_random()
		tagger = {"x": spot.x - d * 160.0, "y": 104.0, "d": d, "tx": spot.x + 8, "spot": spot, "st": "walk", "t": 0.0, "pp": randi() % PP_N, "walk": 0.0,
			"word": TAG_WORDS.pick_random(), "c1": col[0], "c2": col[1]}
		return
	var tg = tagger
	match tg.st:
		"walk":
			tg.x += tg.d * 18.0 * dt
			tg.walk += dt
			if (tg.tx - tg.x) * tg.d <= 0:
				tg.x = tg.tx; tg.st = "spray"; tg.t = 0.0
				var yr2 = str(int(Game.s.m) / 12)
				if not Game.s.has("graf_year"):
					Game.s.graf_year = {}
				Game.s.graf_year[yr2] = int(Game.s.graf_year.get(yr2, 0)) + 1
				var piece = {"x": tg.spot.x, "y": tg.spot.y, "word": tg.word, "c1": tg.c1, "c2": tg.c2, "prog": 0.0}
				piece.d = district
				Game.s.graf.append(piece)
				while Game.s.graf.size() > 12:
					Game.s.graf.pop_front()
				tg.piece = piece
		"spray":
			tg.t += dt
			tg.piece.prog = clampf(tg.t / 6.0, 0.0, 1.0)
			if randf() < dt * 30.0:
				mist.append({"x": tg.spot.x + 1 + tg.piece.prog * 15.0 + randf_range(-2, 2), "y": tg.spot.y + randf_range(0, 8), "life": 0.6, "c": tg.c1})
			if absf(tg.x - cam_x - VW / 2.0) < VW / 2.0:
				Sfx.play("spray", -14, randf_range(0.9, 1.1), 0.45)
			if tg.t >= 6.5:
				tg.st = "leave"; tg.d = -tg.d if randf() < 0.5 else tg.d
		"leave":
			tg.x += tg.d * 24.0 * dt
			tg.walk += dt
			if absf(tg.x - tg.tx) > 220:
				tagger = null
	for m2 in mist:
		m2.life -= dt
		m2.y -= 3.0 * dt
	mist = mist.filter(func(m2): return m2.life > 0)


## A throw-up: bubble letters with a thick outline, a fill, a highlight and drips. prog < 0.55
## draws the outline appearing letter by letter; after that the fill and drips come in.
func _throwup(g: Dictionary) -> void:
	var x = float(g.x)
	var y = float(g.y)
	var c1 = C(g.c1)
	var c2 = C(g.c2)
	var prog = float(g.get("prog", 1.0))
	var word: String = g.word
	var n = word.length()
	var shown = word.substr(0, int(ceil(clampf(prog / 0.55, 0.0, 1.0) * n)))
	if shown == "":
		return
	var cx = x + 8
	var by = y + 8
	# a rough backing blob, like a quick fill-in behind the letters
	if prog > 0.55:
		Rf(x, y + 1, 17, 7, Color(c2, 0.35))
	for o in [Vector2(-1, 0), Vector2(1, 0), Vector2(0, -1), Vector2(0, 1), Vector2(-1, -1), Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1)]:
		text(cx + o.x, by + o.y, shown, 5, c2, true, 16)
	if prog > 0.55:
		var fill = c1 if prog >= 0.75 else c1.darkened(0.4)
		text(cx, by, shown, 5, fill, true, 16)
		# highlight dots and drips
		R(x + 3, y + 2, 1, 1, Color(1, 1, 1, 0.8)); R(x + 12, y + 2, 1, 1, Color(1, 1, 1, 0.7))
		if prog >= 0.9:
			for k in 4:
				var dx = x + 2 + k * 4 + (int(g.x) * 7 + k * 3) % 3
				var dl = 1 + (int(g.x) + k * 5) % 3
				R(dx, by + 1, 1, dl, c1.darkened(0.15))


func _tagger_draw(tg: Dictionary) -> void:
	var spraying = tg.st == "spray"
	person({"kind": "human", "spr": 1, "pp": tg.pp, "face": 1 if spraying else (3 if tg.d > 0 else 2), "moving": not spraying, "walk": tg.walk}, tg.x, tg.y)
	if spraying:
		# arm up with the can, a mist cone towards the wall
		R(tg.x - 3, tg.y - 12, 2, 3, C(tg.c1)); R(tg.x - 3, tg.y - 13, 2, 1, C("#c8d0dc"))
	else:
		R(tg.x + (3 if tg.d > 0 else -5), tg.y - 7, 2, 3, C(tg.c1))


## People strolling the park path: they walk in from the far end or the gate, cross the park and
## leave, and new ones keep arriving. About half have a dog.
func _park_strollers(dt: float) -> void:
	stroll_t -= dt
	if stroll_t <= 0 and park_strollers.size() < 5:
		stroll_t = 3.0 + randf() * 6.0
		var d = 1.0 if randf() < 0.5 else -1.0
		var dogs = [["#a0643a", "#f0e0c0"], ["#22202c", "#e8e4dc"], ["#e8e4dc", "#5a3a1e"], ["#c8883a", "#f4f1e8"]].pick_random()
		park_strollers.append({"x": PX0 - 12 if d > 0 else -16.0, "d": d, "v": 7.0 + randf() * 6.0, "pp": randi() % PP_N, "dog": randf() < 0.55,
			"c1": dogs[0], "c2": dogs[1], "walk": 0.0, "ph": randf() * 100.0})
	for w in park_strollers:
		w.x += w.d * w.v * dt
		w.walk += dt * 0.9
	park_strollers = park_strollers.filter(func(w): return w.x > PX0 - 16 and w.x < -10)


## Synthwave traffic on the canal road: cars keep their distance, brake for anything in the
## lane and honk at people standing in the road.
func _traffic(dt: float) -> void:
	car_t -= dt
	if car_t <= 0:
		car_t = 1.4 + randf() * 3.0
		var d = 1.0 if randf() < 0.5 else -1.0
		var lane = LANE_E if d > 0 else LANE_W
		var x0 = PX0 - 20 if d > 0 else SW + 20
		if _ahead(x0 - d * 40, lane, d, 70) < 0:
			var col = TRAFFIC_COLS.pick_random()
			cars.append({"x": x0, "y": lane, "d": d, "v": 0.0, "vmax": 55.0 + randf() * 30.0, "c": col, "style": randi() % 3, "honk": 0.0})
	for c in cars:
		var gap = _ahead(c.x, c.y, c.d, 42.0, c)
		var want = c.vmax
		if gap >= 0:
			want = clampf((gap - 26.0) * 3.0, 0.0, c.vmax)
		c.v = move_toward(c.v, want, (90.0 if want < c.v else 40.0) * dt)
		c.x += c.d * c.v * dt
		c.honk = maxf(0.0, c.honk - dt)
		# somebody's standing in the road: lean on the horn
		if gap >= 0 and gap < 34 and c.v < 8 and c.honk <= 0 and pl.ride == "" and absf(pl.pos.x - c.x) < 40 and absf(c.x - cam_x - VW / 2.0) < VW / 2.0:
			c.honk = 2.5
			Sfx.play("honk", -6)
	cars = cars.filter(func(c): return c.x > PX0 - 30 and c.x < SW + 30)


## A low synthwave car seen from the side, nose towards d. Wedge body, a glass canopy with a
## pink sheen, a stripe, neon underglow, pop-up headlights and a tail-light strip.
## style 0 coupe, 1 GT with a rear wing, 2 Gridrunner: black with neon edges.
func draw_car(x: float, y: float, d: float, body: Color, accent: Color, glow: Color, style: int, moving: bool, driver := false) -> void:
	x = roundf(x); y = roundf(y)
	var night = Game.dayf() > 0.7 or Game.dayf() < 0.22
	Rf(x - 13, y - T, 26, 1 + T, Color(0, 0, 0, 0.4))
	# underglow
	Rf(x - 11, y - 1, 22, 1, Color(glow, 0.75))
	if night:
		glow(x, y, 14, glow, 0.3)
	var P = func(pts: Array) -> PackedVector2Array:
		var out = PackedVector2Array()
		for q in pts:
			out.append(Vector2(x + q.x * d, y + q.y))
		return out
	# body: low wedge with a long hood
	draw_colored_polygon(P.call([Vector2(-13, -2), Vector2(-13, -6), Vector2(-9, -7), Vector2(5, -7), Vector2(13, -5), Vector2(13, -2)]), body)
	# canopy
	draw_colored_polygon(P.call([Vector2(-8, -7), Vector2(-5, -10), Vector2(1, -10), Vector2(5, -7)]), body.lightened(0.15) if style != 2 else C("#0a0a12"))
	draw_colored_polygon(P.call([Vector2(-6.5, -7.3), Vector2(-4.5, -9.3), Vector2(0.5, -9.3), Vector2(3.5, -7.3)]), C("#1a1438"))
	draw_line(Vector2(x + -4 * d, y - 9), Vector2(x + 0 * d, y - 9), Color(1, 0.4, 0.85, 0.6), 0.6)
	if driver and pl.get("smoking", false):
		# window down: the driver's head in the opening, elbow on the sill, cigarette out the window
		draw_colored_polygon(P.call([Vector2(-6.5, -7.3), Vector2(-4.5, -8.6), Vector2(3.0, -8.6), Vector2(3.5, -7.3)]), C("#0a0a14"))
		draw_line(Vector2(x + -4.5 * d, y - 9), Vector2(x + 0.5 * d, y - 9), body.lightened(0.15), 0.8)  # the glass, wound down
		var hx = x + (-3 if d > 0 else 1)
		R(hx, y - 10, 3, 1, C("#141414")); R(hx, y - 9, 3, 2, C("#e8b88a")); R(hx, y - 9, 3, 1, C("#141414")); R(hx + (2 if d > 0 else 0), y - 9, 1, 1, C("#8fd8ff"))
		R(x + (0 if d > 0 else -2), y - 7, 3, 1, C("#3a5a9a"))  # the elbow on the sill
		var cx = x + 2.5 * d
		R(cx - (0 if d > 0 else 2), y - 8, 3, T * 2, C("#f4f1e8"))
		Rf(cx + (2 if d > 0 else -2), y - 8, 1, 1, C("#ff8a3d") if int(tp * 6) % 2 else C("#ffd27a"))
	elif driver:
		R(x + (-2 if d > 0 else 0), y - 9, 2, 2, C("#141414")); R(x + (-2 if d > 0 else 0), y - 8, 2, 1, C("#8fd8ff"))
	# stripe and sills
	R(x - 12, y - 5, 24, 1, accent)
	R(x - 12, y - 3, 24, 1, body.darkened(0.35))
	if style == 2:
		# Gridrunner: neon edges all round
		draw_polyline(P.call([Vector2(-13, -6), Vector2(-9, -7), Vector2(-5, -10), Vector2(1, -10), Vector2(5, -7), Vector2(13, -5)]), accent, 0.6)
	if style == 1:
		# GT: a rear wing on two struts
		R(x + -13 * d - (1 if d > 0 else 0), y - 10, 1, 3, body.darkened(0.3)); draw_line(Vector2(x + -15 * d, y - 10), Vector2(x + -10 * d, y - 10), accent, 1.0)
	# lights: pop-up headlight (up at night) and a tail strip
	var hx = x + 12 * d - (1 if d > 0 else 0)
	R(hx, y - 6 - (1 if night else 0), 1, 1, C("#fff8e0"))
	if night:
		draw_colored_polygon(PackedVector2Array([Vector2(hx + d, y - 6), Vector2(hx + 30 * d, y - 9), Vector2(hx + 30 * d, y - 1)]), Color(1, 0.95, 0.75, 0.12))
	R(x - 13 * d - (0 if d > 0 else 1), y - 6, 1, 2, C("#ff2a4a"))
	# wheels
	for wx in [-8, 8]:
		draw_circle(Vector2(x + wx * d, y - 2), 2.5, C("#0e0e14"))
		draw_circle(Vector2(x + wx * d, y - 2), 1.1, accent.darkened(0.2))
		if moving:
			var a = tp * 14.0 * d
			R(x + wx * d + cos(a) * 1.6, y - 2 + sin(a) * 1.6, 1, 1, C("#5a5a64"))


# ---------- the tow truck ----------
## A flatbed from Garage Pistons: drives in, tilts its bed, winches the wreck up and drives off
## with it. done is called when it's gone (the car then waits, fixed, outside the garage).
var tow = null
const GARAGE_PARK := 1530.0  # where the fixed car is left, in front of the garage


func start_tow(done: Callable) -> void:
	tow = {"ph": "arrive", "car": float(park.car), "x": minf(cam_x - 60.0, float(park.car) - 120.0), "t": 0.0, "lift": 0.0, "done": done}
	Sfx.play("honk", -4, 0.75)


func _tow_tick(dt: float) -> void:
	if tow == null:
		return
	tow.t += dt
	match tow.ph:
		"arrive":
			var target = tow.car + 5.0
			tow.x = move_toward(tow.x, target, dt * clampf((target - tow.x) * 1.4, 14.0, 70.0))
			if absf(tow.x - target) < 0.5:
				tow.ph = "load"; tow.t = 0.0
				Sfx.play("thump", -8, 1.4)
		"load":
			# the bed tilts down, the winch drags the car up, the bed levels out again
			tow.lift = clampf((tow.t - 0.8) / 2.0, 0.0, 1.0)
			if fmod(tow.t, 0.22) < dt and tow.t > 0.8 and tow.t < 2.8:
				Sfx.play("tick", -10, 0.6)
			if tow.t > 3.6:
				tow.ph = "leave"; tow.t = 0.0
				Sfx.play("moto", -6, 0.55)
		"leave":
			tow.x += dt * minf(10.0 + tow.t * 30.0, 90.0)
			if tow.x > cam_x + VW + 80.0 or tow.x > SW + 60.0:
				_tow_finish()


func _tow_finish() -> void:
	var cb: Callable = tow.done
	tow = null
	park.car = GARAGE_PARK
	park_d.car = "edge"
	if cb.is_valid():
		cb.call()


## The bed's tilt now (0 level, negative = rear end down, like a ramp).
func _tow_tilt() -> float:
	if tow.ph != "load":
		return 0.0
	var t = tow.t
	return -0.16 * (clampf(t / 0.8, 0.0, 1.0) if t < 2.8 else clampf(1.0 - (t - 2.8) / 0.8, 0.0, 1.0))


func _tow_draw() -> void:
	var x = roundf(tow.x)
	var y = 116.0
	var base: Vector2 = get_meta("tx", Vector2.ZERO)
	var tilt = _tow_tilt()
	var night = Game.dayf() > 0.7 or Game.dayf() < 0.22
	# the wreck: on the ground, sliding up the tilted bed, then riding on top
	var mc = my_car()
	if mc != null and tow.ph != "arrive":
		var k = tow.lift if tow.ph == "load" else 1.0
		var cx = lerpf(tow.car, x - 7.0, k) if tow.ph == "load" else x - 7.0
		var cy = lerpf(115.5, 107.5, k)
		var ang = tilt * (1.0 if k > 0.05 and k < 0.98 else 0.0)
		draw_set_transform(base + Vector2(cx, cy), ang)
		draw_car(0, 0, 1.0, C(mc[2]).darkened(0.25), C(mc[3]).darkened(0.3), C("#000000"), mc[5], false)
		draw_set_transform(base)
		if tow.ph == "load" and tow.t > 0.8 and tow.t < 3.0:
			draw_line(Vector2(x + 11, 101), Vector2(cx + 12, cy - 4), C("#2a2a30"), 1.0)  # the winch cable
	# the bed (tilting around its front, behind the cab)
	draw_set_transform(base + Vector2(x + 10, y - 7), tilt)
	R(-34, -2, 34, 3, C("#3a3a42")); R(-34, -2, 34, 1, C("#6a6a72"))
	for k in 8:
		Rf(-33 + k * 4, 1, 2, 1, C("#ffd24f") if k % 2 == 0 else C("#1a1a1e"))
	R(-35, -4, 1, 5, C("#3a3a42"))
	draw_set_transform(base)
	# chassis, cab, wheels and the orange beacon
	R(x - 22, y - 5, 40, 3, C("#1a1a20"))
	R(x + 10, y - 16, 12, 11, C("#ff8a3d")); R(x + 10, y - 16, 12, 1, C("#ffb070"))
	R(x + 15, y - 14, 6, 4, C("#9ac8e8")); R(x + 15, y - 14, 6, 1, C("#d8f0ff"))
	R(x + 21, y - 8, 2, 3, C("#c8c8d0")); R(x + 10, y - 8, 12, 1, C("#c85a1a"))
	text(x + 14, y - 6.5, "PISTONS", 1, C("#1a1a20"), true, 8.0)
	R(x + 12, y - 19, 3, 3, C("#ff6a00") if int(tp * 6.0) % 2 == 0 else C("#7a3a10"))
	if int(tp * 6.0) % 2 == 0:
		glow(x + 13, y - 18, 10, C("#ff8a3d"), 0.4)
	if night:
		draw_colored_polygon(PackedVector2Array([Vector2(x + 22, y - 9), Vector2(x + 50, y - 13), Vector2(x + 50, y - 3)]), Color(1, 0.95, 0.75, 0.12))
	for wx in [x - 16, x - 6, x + 16]:
		draw_circle(Vector2(wx, y - 2), 2.6, C("#0e0e14")); draw_circle(Vector2(wx, y - 2), 1.0, C("#9aa0b0"))
	Rf(x - 22, y, 44, 1, Color(0, 0, 0, 0.35))


## Would the player's car at p run into traffic? (cars are 26 px long)
func car_blocked(p: Vector2) -> bool:
	for c in cars:
		if absf(c.y - p.y) < 2.5 and absf(c.x - p.x) < 27.0 and absf(c.x - p.x) < absf(c.x - pl.pos.x):
			return true
	return false


func _traffic_car(c: Dictionary) -> void:
	draw_car(c.x, c.y, c.d, C(c.c[0]), C(c.c[1]), C(c.c[2]), c.style, c.v > 1.0)


var birds: Array = []
var bird_t := 6.0


func _process(dt: float) -> void:
	tp += dt
	bird_t -= dt
	if bird_t <= 0:
		bird_t = 10.0 + randf() * 18.0
		var d = 1.0 if randf() < 0.5 else -1.0
		var n = randi_range(3, 6)
		var fl = []
		for i in n:
			fl.append(Vector2(-i * 5.0 * d + randf_range(-1, 1), (i % 2) * 3.0 + i * 1.2 + randf_range(-1, 1)))
		birds.append({"x": -20.0 if d > 0 else 276.0, "y": 8.0 + randf() * 26.0, "d": d, "v": 20.0 + randf() * 12.0, "fl": fl, "ph": randf() * 6.0})
	for b in birds:
		b.x += b.d * b.v * dt
		b.y += sin(tp * 0.8 + b.ph) * 2.0 * dt
	birds = birds.filter(func(b): return b.x > -60 and b.x < 320)
	for f in floats:
		f.y -= 7 * dt; f.life -= dt
	floats = floats.filter(func(f): return f.life > 0)
	queue_redraw()


# ---------- clicks ----------
## Did the player walk or ride into someone in the bike lane? Knocks the rider over.
## Walking in the lane, anyone can hit you; riding, only head-on traffic can.
func collide(p: Vector2, dir := 0) -> bool:
	if p.y < 124:
		return false
	for b in bikes:
		if not b.crash and absf(b.x - p.x) < 6 and (dir == 0 or int(b.d) != dir):
			b.crash = true; b.rx = b.x; b.ry = 127.0; b.vx = -b.d * 16; b.vy = -30.0
			return true
	return false


func spots() -> Array:
	var a = [{"id": "door", "x": DOORX, "y0": 64, "y1": 106}, {"id": "cart", "x": 130.0, "y0": 84, "y1": 116}, {"id": "bench", "x": 420.0, "y0": 100, "y1": 122},
		{"id": "board", "x": 505.0, "y0": 80, "y1": 112}, {"id": "coffee", "x": coffee_x, "y0": 70, "y1": 106}, {"id": "casino", "x": CASDOOR, "y0": 60, "y1": 106}, {"id": "comedy", "x": COMEDY_DOOR, "y0": 30, "y1": 106}, {"id": "races", "x": RACEDOOR, "y0": 40, "y1": 106}, {"id": "club", "x": CLUBDOOR, "y0": 30, "y1": 106}, {"id": "bouncer", "x": CLUBDOOR + 20.0, "y0": 86, "y1": 108},
		{"id": "automat", "x": automat_x, "y0": 70, "y1": 106}, {"id": "vgm", "x": VGM_POST, "y0": 84, "y1": 114}, {"id": "avond", "x": avond_x, "y0": 68, "y1": 106}, {"id": "parkgate", "x": -21.0, "y0": 60, "y1": 104}, {"id": "uva", "x": UVA_DOOR, "y0": 20, "y1": 106}]
	if district == "canal" and cafe_x > -999.0:
		a.append({"id": "netcafe", "x": cafe_x, "y0": 70, "y1": 106})
	if district == "museum":
		for st in STALLS:
			a.append({"id": "market", "x": float(st[0]), "y0": 80, "y1": 114})
	a += [{"id": "museum", "x": 935.0, "y0": 40, "y1": 106}, 
		{"id": "warehouse", "x": 1850.0, "y0": 50, "y1": 106}, {"id": "tower", "x": 2085.0, "y0": 10, "y1": 106}, {"id": "scrap", "x": 1426.0, "y0": 80, "y1": 114},
		{"id": "garage", "x": GARAGE_X, "y0": 20, "y1": 112}, {"id": "garage", "x": 1512.0, "y0": 20, "y1": 112}, {"id": "garage", "x": 1552.0, "y0": 20, "y1": 112}]
	a = a.filter(func(sp): return SPOT_D.get(sp.id, "canal") == district)
	a.append({"id": "tram", "x": float(DIST[district].tram), "y0": 76, "y1": 114})
	if district == "canal":
		a.append({"id": "kiosk", "x": KIOSK_X, "y0": 80, "y1": 112})
		for i in Game.VENDS.size():
			a.append({"id": "vend" + str(i), "x": Game.VENDS[i][0] + 7.0, "y0": 78, "y1": 106})
		for i in CHESS_X.size():
			a.append({"id": "chess" + str(i), "x": CHESS_X[i] - 9.0, "y0": 96, "y1": 124})
	for c in Game.dialogue.get("characters", []):
		if ROM_D.get(c.id, "canal") == district:
			a.append({"id": "rom:" + c.id, "x": float(c.x), "y0": c.y - 18, "y1": c.y + 3})
	return a


## Yara's flyer posts: two on the canal, one in De Wallen.
func flyer_here(fx) -> bool:
	return ("wallen" if float(fx) > 500 else "canal") == district


## Is a quest NPC (or anyone placed by x on the canal line) standing in this district?
func npc_here(n: Dictionary) -> bool:
	return String(n.get("d", NPC_D.get(n.id, "canal"))) == district


func click(p: Vector2) -> Dictionary:
	var wx = p.x + cam_x
	if fishing != null:
		if fishing.st == "bite" or fishing.st == "reel":
			return {"act": "catch"}
		if p.y >= 133:
			return {"act": "wait"}
		fishing = null
	if pl.drive:
		var hx = Game.s.hbx
		if absf(wx - hx) < 36 and p.y >= 120:
			return {"act": "moor"}
		return {"to": Vector2(clampf(wx + 21, PX0 + 61, SW - 19), 137), "act": ""}
	if pl.ride != "":
		if absf(wx - pl.pos.x) < 9 and p.y > pl.pos.y - 16:
			return {"act": "dismount"}
		# cars and motorbikes stay on the road (the eastbound lane); bikes and boards use the bike lane
		var ry = LANE_E if pl.ride in ["car", "moto"] else 129.0
		for s in spots():
			if absf(s.x - wx) < 10 and p.y >= s.y0 and p.y <= s.y1:
				var sx = s.x
				if pl.ride == "car" and district == "wallen" and s.id in ["club", "bouncer"]:
					sx = CLUB_BAY  # pull into the parking bay
				return {"to": Vector2(sx, ry), "act": "ride_to", "spot": s.id}
		return {"to": Vector2(clampf(wx, PX0 + 6, SW - 6), ry), "act": ""}
	# side quests: the canal regulars, the lost cat in the park and Yara's flyer posts
	for n in Quests.NPCS:
		if npc_here(n) and absf(wx - n.x) < 7 and p.y >= n.y - 18 and p.y <= n.y + 2:
			return {"to": Vector2(n.x + (10 if pl.pos.x > n.x else -10), clampf(n.y + 1, 102, 124)), "act": "npc", "id": n.id}
	if district == "canal" and Quests.st("cat") == 1 and absf(wx - Quests.CAT_SPOT.x) < 10 and p.y >= 80 and p.y <= 98:
		return {"to": Vector2(Quests.CAT_SPOT.x, 102), "act": "findcat"}
	if Quests.st("flyers") == 1:
		for fx in Quests.FLYER_POSTS:
			if flyer_here(fx) and absf(wx - fx) < 6 and p.y >= 74 and p.y <= 112:
				return {"to": Vector2(fx + 6, 106), "act": "flyer", "x": fx}
	var dl = dealer_at(wx, p.y)
	if dl != null:
		return {"to": Vector2(dl.x + (10 if pl.pos.x > dl.x else -10), dl.y), "act": "dealer"}
	for k in ["bike", "moto", "skate"]:
		if Game.up(k) > 0 and park_d[k] == district and absf(wx - park[k]) < 9 and p.y >= 104 and p.y <= 118:
			return {"to": Vector2(park[k], 113), "act": "mount", "v": k}
	if my_car() != null and pl.ride != "car" and park_d.car == district and tow == null and absf(wx - park.car) < 14 and p.y >= 104 and p.y <= 118:
		return {"to": Vector2(park.car, 112), "act": "mount", "v": "car"}
	for s in spots():
		if absf(s.x - wx) < (8 if s.id.begins_with("vend") else 12) and p.y >= s.y0 and p.y <= s.y1:
			return {"to": Vector2(s.x, 114 if s.id.begins_with("chess") else 103), "act": "spot", "spot": s.id}
	if Game.up("hboat") > 0 and district == "canal" and absf(wx - Game.s.hbx) < 34 and p.y >= 125:
		return {"to": Vector2(clampf(pl.pos.x, Game.s.hbx - 30, Game.s.hbx + 30), 122), "act": "hb"}
	if p.y >= 133:
		if Game.up("rod") == 0:
			return {"act": "norod"}
		return {"to": Vector2(clampf(wx, PX0 + 6, SW - 6), 133), "act": "fish"}
	return {"to": Vector2(clampf(wx, PX0 + 6, SW - 6), clampf(p.y, 102, 122)), "act": ""}


func start_fish() -> void:
	fishing = {"st": "wait", "t": 2 + randf() * 5, "bx": clampf(pl.pos.x + (-8 if pl.face == 2 else 8), PX0 + 8, SW - 8)}
	Game.say("You cast your line into the canal.", false)
	Sfx.play("splash", -6, 1.2)


const FISH := [["an old boot", 0, 10, "#6a4424"], ["a canal herring", 8, 30, "#c8d0dc"], ["a neon eel", 20, 22, "#4ff3ff"], ["a mutant carp", 35, 18, "#ff8a3d"],
	["a robo-pike", 60, 12, "#9aa6b8"], ["a lost VR headset", 40, 5, "#2a2a34"], ["a GOLDEN KOI", 250, 3, "#ffd24f"]]


## A click while fishing: hook the fish on a bite, then each click reels it in a bit but
## tightens the line. Reel too slowly and it escapes; too hard and the line snaps.
func catch_fish() -> void:
	if fishing == null:
		return
	if fishing.st == "bite":
		var f = _pick_fish()
		var heavy = clampf(f[1] / 100.0, 0.0, 1.0)
		fishing.merge({"st": "reel", "fish": f, "prog": 0.3, "tension": 0.15, "pull": 0.16 + heavy * 0.14, "step": 0.11 - heavy * 0.035, "tug": 0.17 + heavy * 0.1}, true)
		Sfx.play("bloop", -6)
		Game.say("Hooked something! Keep clicking to reel it in, but don't snap the line.", false)
		return
	if fishing.st != "reel":
		return
	fishing.prog += fishing.step
	fishing.tension += fishing.tug
	Sfx.play("tick", -6, 1.0 + fishing.tension * 0.6)
	if fishing.tension >= 1.0:
		Sfx.play("error", -6)
		Game.say("SNAP! The line breaks and the fish swims off with your hook. Cast again.", false)
		fishing = null
		return
	if fishing.prog >= 1.0:
		_land_fish(fishing.fish)


func _pick_fish() -> Array:
	var tot = 0
	for f in FISH:
		tot += f[2]
	var r = randf() * tot
	var f = FISH[0]
	for q in FISH:
		r -= q[2]
		if r <= 0:
			f = q
			break
	return f


func _land_fish(f: Array) -> void:
	if Quests.st("record") == 1 and randf() < 0.6:
		# Bas's demo LP, dripping canal water
		Quests.set_st("record", 2)
		Sfx.play("splash")
		fish_anim = {"t0": tp, "x0": fishing.bx, "x1": pl.pos.x + (-3 if fishing.bx < pl.pos.x else 3), "y1": pl.pos.y - 10, "c": "#1a1a22", "v": 0}
		Game.say("You reel in... a soggy LP in a sleeve that says BAS - DEMO. Take it back to him!", false)
		fishing = {"st": "wait", "t": 3 + randf() * 5, "bx": fishing.bx}
		return
	var v = roundf(f[1] * Game.K())
	Game.s.cash += v
	Sfx.play("splash")
	Game.s.fish_n += 1
	if f[1] >= 100:
		Game.s.flags.koi = 1
		get_tree().current_scene.punch(0.06)
	fish_anim = {"t0": tp, "x0": fishing.bx, "x1": pl.pos.x + (-3 if fishing.bx < pl.pos.x else 3), "y1": pl.pos.y - 10, "c": f[3], "v": v}
	Game.say(Settings.T("You caught %s! Sold on the spot for %s.") % [f[0], Game.money(v)] if v > 0 else Settings.T("You caught %s. Nobody wants to buy it.") % f[0], false)
	fishing = {"st": "wait", "t": 3 + randf() * 5, "bx": fishing.bx}


# ---------- drawing ----------
func _draw() -> void:
	var f: float = 0.93 if Game.party != null else Game.dayf()
	var night = f > 0.72
	var dusk = f > 0.6
	var focus = pl.pos.x - (21 if pl.drive else 0)
	var target = clampf(focus - VW / 2.0, PX0, SW - VW)
	cam_f = target if absf(cam_f - target) > 160 else lerpf(cam_f, target, 0.12)
	cam_x = roundf(cam_f * 3.0) / 3.0
	var hw = Game.heatwave()
	var sky = C("#78c8ff").lerp(C("#ff6eaa"), clampf((f - 0.55) * 4.0, 0, 1)).lerp(C("#14103c"), clampf((f - 0.8) * 5.0, 0, 1))
	if hw:
		sky = C("#4fe0d8").lerp(C("#ff3d8a"), clampf((f - 0.5) * 3.5, 0, 1)).lerp(C("#2a0a4a"), clampf((f - 0.8) * 5.0, 0, 1))
	R(0, 0, VW, 100, sky)
	if hw:
		_miami_sky(f)
	var paint = clampf((f - 0.68) / 0.12, 0.0, 1.0) if Settings.d.get("vangogh", true) and Game.party == null else 0.0
	if paint <= 0 and night:
		for i in int(14 * VW / 256.0):
			R((i * 37) % int(VW), (i * 11) % 22 + 2, 1, 1, Color.WHITE)
	_skyline(f, night)
	if paint > 0:
		_starry_sky(paint)
	_birds(night)
	draw_set_transform(Vector2(-cam_x, 0))
	set_meta("tx", Vector2(-cam_x, 0))
	if district == "canal":
		_park(night)
	for h in houses:
		if h.x + h.w < cam_x - 20 or h.x > cam_x + VW + 24:
			continue
		_house(h, night, dusk)
	for g in Game.s.get("graf", []):
		if String(g.get("d", "canal")) == district and absf(float(g.x) - cam_x - VW / 2.0) < VW:
			_throwup(g)
	for m2 in mist:
		Rf(m2.x, m2.y, 1, 1, Color(C(m2.c), m2.life))
	signs = []
	match district:
		"canal":
			_shop_front(night)
			_ams_flag(250.0, 34.0)
		"wallen":
			_casino_front(night)
			_comedy_front(night)
			_club_front(night)
		"museum":
			_museum_front(night)
			_uva_front(night)
		"edge":
			_garage(night)
			_races_front(night)
			_warehouse_front(night)
			_tower_front(night)
	# pavement
	R(PX0, 100, SW - PX0, 16, C("#5c5c64"))
	for x in range(int(PX0), int(SW), 12):
		R(x, 100, 1, 16, C("#4e4e56"))
	R(PX0, 108, SW - PX0, 1, C("#4e4e56")); Rf(PX0, 100, SW - PX0, T, Color(1, 1, 1, 0.2))
	if district == "canal":
		R(PX0, 100, 296, 16, C("#6a6a62"))
	elif district == "museum":
		# Museumplein's pale square in front of the museum
		R(820, 100, 230, 16, C("#8a8478"))
		for xx in range(820, 1050, 10):
			R(xx, 100, 1, 16, C("#7a7468"))
	# kerb, then the canal road: dark asphalt, a dashed centre line, a glowing edge line at night
	R(PX0, 116, SW - PX0, 1, C("#9a9aa2"))
	R(PX0, 117, SW - PX0, 9, C("#24242c"))
	for x in range(int(PX0), int(SW), 14):
		R(x, 121.5 - 0.5, 7, T * 2, C("#e8c84a"))
	var neon_edge = Color(1.0, 0.31, 0.85, 0.5 if night else 0.18)
	Rf(PX0, 117, SW - PX0, T, neon_edge); Rf(PX0, 126 - T, SW - PX0, T, Color(0.31, 0.95, 1.0, 0.5 if night else 0.18))
	# bike lane
	R(PX0, 126, SW - PX0, 1, C("#8a8a92")); R(PX0, 127, SW - PX0, 6, C("#8a3a36"))
	for x in range(int(PX0), int(SW), 10):
		R(x, 130, 5, T * 2, Color(1, 1, 1, 0.35))
	R(PX0, 133, SW - PX0, 2, C("#4a4a52"))
	R(PX0, 135, SW - PX0, 9, C("#0e1630") if night else C("#3a2a50") if dusk else C("#2a4a5a"))
	for i in 60:
		R(PX0 + fmod(i * 31 + tp * 6.0, SW - PX0), 136 + (i * 5) % 8, 4, T, Color(1, 1, 1, 0.18))
	if rainy() and _winter():
		Rf(PX0, 100, SW - PX0, 16, Color(1, 1, 1, 0.12))
	for o in [0, 470]:
		R(370 + o, 139, 72, 5, C("#2a3a2a")); R(372 + o, 138, 68, 1, C("#4a5a3a")); R(380 + o, 131, 48, 7, C("#c8a060")); R(378 + o, 130, 52, 1, C("#7a4a22"))
		for k in 5:
			R(384 + o + k * 9, 133, 5, 3, C("#ffd27a") if night else C("#7fa8c0"))
		for q in [[392, "#ff4f6a"], [404, "#ffe24f"], [416, "#c6ff4f"]]:
			R(q[0] + o, 127, 3, 3, C("#3a8a4a")); R(q[0] + o, 126, 2, 1, C(q[1]))
	for x in TREES:
		if x > cam_x - 30 and x < cam_x + VW + 34:
			if Game.heatwave():
				_palm(x, night)
			else:
				_tree(x, night)
	for x in LAMPS:
		if not obj("lamp", Rect2(x - 2, 76, 5, 48)):
			R(x, 78, 1, 46, C("#2a2a32")); R(x - 2, 76, 5, 2, C("#2a2a32")); R(x - 1, 78, 3, 1, C("#ffe9a8") if night else C("#9a9aa2"))
		if night:
			glow2(x, 80, 30, C("#ffe9a8"), 0.18)
			if paint > 0 and x > cam_x - 30 and x < cam_x + VW + 30:
				_lamp_halo(x, paint)
	var items: Array = []
	if district == "wallen":
		R(606, 78, 1, 22, C("#2a2a32")); R(596, 74, 22, 5, C("#2a4a9a")); text(607, 78.4, "DE WALLEN", 3, C("#e8f4ff"))
	if district == "canal":
		items.append([112, _cart])
		items.append([118, _bench])
		items.append([112, _board])
		items.append([112, func(): spr("sEat247", 84, 81)])
		for tx in [101, 242, 458]:
			items.append([104, func(): spr("trash1", tx, 89)])
	elif district == "museum":
		for st in STALLS:
			items.append([111, _stall.bind(float(st[0]), String(st[1]), night)])
		if not night:
			items.append([106, _vgm_queue])
		if night:
			items.append([90, _market_lights])
		for sh in SHOPPERS:
			items.append([sh[1], _shopper.bind(sh)])
	elif district == "edge":
		items.append([112, _scrap_stall.bind(1426.0, night)])
		items.append([103, _garage_apron.bind(night)])
	items.append([104, _tram_stop.bind(float(DIST[district].tram), night)])
	for bx in range(200, int(SW), 130):
		items.append([122, func():
			R(bx, 118, 4, 4, C("#1a1a1a")); R(bx + 8, 118, 4, 4, C("#1a1a1a")); R(bx + 2, 116, 8, 1, C("#c83a3a")); R(bx + 3, 113, 1, 3, C("#555"))])
	if district == "canal":
		for i in Game.VENDS.size():
			items.append([101, _vend.bind(i)])
		for i in CHESS_X.size():
			items.append([112, _chess_table.bind(i)])
	for bx in BIKE_RACKS:
		items.append([115, _bike_rack.bind(bx)])
	for k in ["bike", "moto", "skate"]:
		if Game.up(k) > 0 and pl.ride != k and park_d[k] == district:
			items.append([115, _vehicle.bind(k, park[k], 115.0, 1, false)])
	var mc = my_car()
	if tow != null:
		items.append([116.0, _tow_draw])
	if mc != null and pl.ride != "car" and park_d.car == district and (tow == null or tow.ph == "arrive"):
		items.append([115.5, func():
			draw_car(park.car, 115.5, 1.0, C(mc[2]), C(mc[3]), C(mc[4]), mc[5], false)
			car_smoke(park.car, 115.5)])
	for c in cars:
		items.append([c.y, _traffic_car.bind(c)])
	if tagger != null:
		items.append([tagger.y, _tagger_draw.bind(tagger)])
	for st in students:
		items.append([st.y, _student.bind(st)])
	if district == "wallen":
		items.append([104, _mob.bind(984.0, 104.0)])
		items.append([110, _parking_bay])
		items.append([104.5, _club_door_people.bind(night)])
	if district == "canal" and absf(clog_x - cam_x - VW / 2.0) < VW:
		items.append([113, _clog])
	if district == "canal" and absf(VGM_POST - cam_x - VW / 2.0) < VW:
		items.append([112, _vgm_post])
	if district == "canal" and absf(KIOSK_X - cam_x - VW / 2.0) < VW:
		items.append([111, _kiosk.bind(night)])
	for rx in [PX0 + 10.0, SW - 10.0]:
		if absf(rx - cam_x - VW / 2.0) < VW:
			items.append([110, _ring_sign.bind(rx, 1.0 if rx > PX0 + 20.0 else -1.0)])
	if night and district == "wallen":
		for dx in DEALERS:
			var dpos = _dealer_pos(dx)
			items.append([dpos.y, _dealer.bind(dpos)])
	for c in Game.dialogue.get("characters", []):
		if ROM_D.get(c.id, "canal") == district:
			items.append([float(c.y), _rom_npc.bind(c)])
	for w in walkers:
		items.append([w.y, _walker.bind(w)])
	for n in Quests.NPCS:
		if npc_here(n) and n.x > cam_x - 20 and n.x < cam_x + VW + 20:
			items.append([n.y, _quest_npc.bind(n)])
	for fx in Quests.flyers_done():
		if flyer_here(fx):
			items.append([99, func(): R(fx - 1, 92, 3, 4, C("#ff4fd8")); R(fx - 1, 92, 3, 1, C("#ffe9f8"))])
	if pl.get("dog", false) and pl.walk_on and pl.scene == "out" and not dog.is_empty():
		items.append([dog.y, _walk_dog])
	var front = not pl.drive and pl.ride == "" and pl.pos.y >= 125
	if pl.walk_on and pl.scene == "out" and not pl.drive and not front:
		items.append([pl.pos.y, _player])
	items.sort_custom(func(a, b): return a[0] < b[0])
	for it in items:
		it[1].call()
	for b in bikes:
		_lane(b)
	if pl.walk_on and pl.scene == "out" and front:
		_player()
	if Game.up("hboat") > 0 and district == "canal":
		_houseboat(Game.s.hbx, night)
	if fishing != null:
		_fishing()
	if fish_anim != null:
		_fish_anim()
	if district == "canal":
		glow2(DOORX - 40, 80, 40, C("#ff4fd8") if Game.party != null else C("#ffc878"), 0.12 + (0.1 if night else 0.0))
		glow2(299, 50, 44, C("#ff4fd8") if Game.up("neon") > 0 else C("#4ff3ff"), 0.12)
	for sg in signs:
		glow2(sg[0], sg[1], 16, sg[2], 0.1 + (0.14 if night else 0.04))
	for fl in floats:
		text(fl.x, fl.y, fl.t, 6, Color(0.5, 1.0, 0.4, clampf(fl.life, 0, 1)))
	draw_set_transform(Vector2.ZERO)
	set_meta("tx", Vector2.ZERO)
	if rainy() and _winter():
		draw_rect(Rect2(0, 0, VW, 144), Color(0.75, 0.8, 0.95, 0.06))
		for i in int(40 * VW / 256.0):
			var sxx = roundf(fmod(i * 53 + sin(tp * 0.8 + i) * 6 + tp * 6, VW))
			R(sxx, roundf(fmod(i * 97 + tp * (14 + i % 5 * 3), 150) - 4), 1, 1, Color(1, 1, 1, 0.6))
	elif rainy():
		draw_rect(Rect2(0, 0, VW, 144), Color(0.1, 0.14, 0.24, 0.18))
		for i in int(60 * VW / 256.0):
			Rf(fmod(i * 53 + tp * 20, VW), fmod(i * 97 + tp * 120, 150) - 6, T, 3, Color(0.7, 0.82, 1, 0.45))
		for i in 14:
			var q = fmod(tp * 1.7 + i * 0.37, 1.0)
			var sx = fmod(i * 41 + int(tp * 1.7 + i * 0.37) * 23, VW)
			var sy = 103 + (i * 7) % 20 if i % 2 else 136 + (i * 5) % 7
			draw_arc(Vector2(sx, sy), 0.5 + q * 2.5, PI, TAU, 8, Color(0.8, 0.9, 1, 0.5 * (1 - q)), T)
	if f > 0.6:
		draw_rect(Rect2(0, 0, VW, 144), Color(0.04, 0.02, 0.16, minf(1, (f - 0.6) / 0.3) * 0.3))
	if Game.heatwave():
		# pastel wash over the facades and a teal sheen on the water
		draw_rect(Rect2(0, 0, VW, 100), Color(1.0, 0.55, 0.78, 0.09))
		draw_rect(Rect2(0, 135, VW, 9), Color(0.3, 0.95, 0.9, 0.12))
	if paint_intro > 0:
		_paint_wash(paint_intro / WASH_T)
	screen_fx(0.35, VW)


## spring, summer, autumn or winter from the month.
## Heatwave sky: a warm band on the horizon and a striped synthwave sun that sinks at dusk.
func _miami_sky(f: float) -> void:
	vgrad(0, 40, VW, 60, Color(1, 0.55, 0.35, 0.0), Color(1, 0.5, 0.4, 0.45 * clampf(1.2 - absf(f - 0.62) * 3.0, 0.15, 1.0)))
	var sy = lerpf(8.0, 30.0, clampf((f - 0.3) / 0.5, 0, 1))
	if f < 0.85:
		var sx = VW * 0.72
		var r = 16.0
		for yy in range(-int(r), int(r)):
			var hw2 = sqrt(maxf(0.0, r * r - yy * yy))
			var k = float(yy + r) / (r * 2.0)
			# stripes cut through the lower half of the sun
			if yy > 0 and int(yy) % 4 < (1 + int(yy / 5)):
				continue
			R(sx - hw2, sy + yy, hw2 * 2, 1, C("#ffe24f").lerp(C("#ff3d8a"), k))
		glow(sx, sy, 34, C("#ff6e9a"), 0.25)


## A palm tree in a big planter (the heatwave's street trees).
func _palm(x: float, night: bool) -> void:
	var sh = 1.0 if not night else 0.55
	Rf(x - 9, 123, 20, 1, Color(0, 0, 0, 0.25))
	R(x - 5, 114, 13, 9, C("#e8a0b8").darkened(1.0 - sh)); R(x - 5, 114, 13, 1, C("#ffd0e0").darkened(1.0 - sh))
	R(x - 4, 117, 11, 1, C("#4fe0d8").darkened(1.0 - sh))
	# a gently curved trunk with rings
	for k in 30:
		var ty = 113 - k
		var tx = x + roundf(sin(k / 30.0 * 1.6) * 4.0)
		R(tx, ty, 3, 1, C("#a87850").darkened(1.0 - sh) if k % 3 else C("#7a5434").darkened(1.0 - sh))
	var top = Vector2(x + roundf(sin(1.6) * 4.0) + 1, 83)
	var sway = sin(tp * 1.2 + x) * 1.5
	var leaf = C("#2fae6a").darkened(1.0 - sh)
	var leaf2 = C("#5ad48a").darkened(1.0 - sh)
	for fr in [[-14, 6], [-10, 10], [14, 6], [10, 10], [-6, -6], [6, -6], [0, -8]]:
		var tip = top + Vector2(fr[0] + sway, fr[1])
		var mid = (top + tip) / 2.0 + Vector2(0, -3)
		draw_polyline(PackedVector2Array([top, mid, tip]), leaf, 2.0)
		draw_polyline(PackedVector2Array([top + Vector2(0, -1), mid + Vector2(0, -1), tip]), leaf2, 1.0)
	R(top.x - 2, top.y, 2, 2, C("#6a4428")); R(top.x + 1, top.y + 1, 2, 2, C("#6a4428"))


## The dog trots behind you, stops to sniff lamp posts now and then, and catches up.
func dog_follow(dt: float, p: Dictionary) -> void:
	if dog.is_empty():
		dog = {"x": p.pos.x, "y": p.pos.y, "walk": 0.0, "dir": 1, "sniff": 0.0}
	var side = -1 if p.face == 3 else 1 if p.face == 2 else -1
	var target = Vector2(p.pos.x + side * 13, clampf(p.pos.y + 3, 102, 124))
	var d = target - Vector2(dog.x, dog.y)
	if d.length() > 80:
		# just came out of a door (or zoomed off on a bike): he's right there with you
		dog.x = target.x; dog.y = target.y; dog.sniff = 0.0
		return
	if dog.sniff > 0:
		dog.sniff -= dt
		if d.length() < 26:
			return
	var sp = (58.0 if d.length() > 30 else 36.0) * dt
	if p.ride != "":
		sp *= 2.2
	if d.length() > 2.0:
		var n = d.normalized()
		dog.x += n.x * minf(sp, d.length()); dog.y += n.y * minf(sp, d.length()); dog.walk += dt
		if absf(n.x) > 0.2:
			dog.dir = 1 if n.x > 0 else -1
	elif randf() < dt * 0.15:
		dog.sniff = 1.5 + randf() * 2.0


func _walk_dog() -> void:
	var moving = dog.sniff <= 0 and Vector2(dog.x, dog.y).distance_to(Vector2(pl.pos.x, pl.pos.y + 3)) > 15
	var pose = "walk" if moving else ("eat" if dog.sniff > 0 else "sit")
	pet_sprite("dog", pose, dog.x, dog.y, dog.dir, dog.walk)
	var hand = Vector2(pl.pos.x + (4 if pl.face == 3 else -4), pl.pos.y - 7 - (5 if pl.ride != "" else 0))
	var collar = Vector2(dog.x + dog.dir * 4, dog.y - (4 if pose == "eat" else 6))
	var mid = (hand + collar) / 2.0 + Vector2(0, 3 if hand.distance_to(collar) < 14 else 0)
	draw_polyline(PackedVector2Array([hand, mid, collar]), C("#ff4fd8"), T * 2)
	if pose == "eat":
		text(dog.x + dog.dir * 8, dog.y - 9, "?", 4, C("#e8e4dc"))


# ---------- painted nights (after Van Gogh's Starry Night) ----------
const SWIRLS := [[0.18, 16.0, 18.0], [0.45, 10.0, 12.0], [0.66, 20.0, 16.0], [0.95, 14.0, 10.0]]
const PAINT_SKY := ["#2a4aa8", "#3a6ad0", "#6a9ae8", "#a8d0ff", "#f4e690"]


## A sky of swirling brushstrokes, haloed stars and a glowing crescent moon.
## How far the painted sky drifts as you walk (0 = pinned to the screen, 1 = moves with the street),
## and how wide the painted panorama is before it repeats.
const SKY_PARALLAX := 0.12
const SKY_PW := 760.0


## Where a point of the sky panorama lands on screen right now (x), or -999 when off screen.
func _sky_x(px: float, margin := 30.0) -> float:
	var x = fposmod(px - cam_x * SKY_PARALLAX, SKY_PW)
	if x > VW + margin:
		x -= SKY_PW
	return x if x > -margin and x < VW + margin else -999.0


func _starry_sky(n: float) -> void:
	var a = n
	var off = cam_x * SKY_PARALLAX
	# long wavy strokes across the whole sky, drifting slowly past as you walk
	for row in 7:
		var yy = 3.0 + row * 4.0
		var x = -fmod(off + tp * 2.0 + row * 13.0, 8.0)
		while x < VW:
			var wx = x + off  # the stroke's place in the panorama, so its wobble stays put on it
			var wob = sin(wx * 0.07 + row + tp * 0.4) * 1.5
			var c = Color(PAINT_SKY[(row + int(wx / 8)) % 4])
			draw_line(Vector2(x, yy + wob), Vector2(x + 5, yy + sin((wx + 5) * 0.07 + row + tp * 0.4) * 1.5), Color(c, 0.8 * a), 1.4)
			x += 7.0
	# spiral swirls spread across the panorama, each its own size, slowly turning
	for i in 7:
		var cx = _sky_x(40.0 + i * 108.0 + (i * 37) % 40, 30.0)
		if cx < -900:
			continue
		var cy = 10.0 + (i * 23) % 16
		var rmax = 9.0 + (i * 7) % 11
		for k in 48:
			var q = float(k) / 48.0
			var ang = q * TAU * 2.2 + tp * 0.35 * (1.0 if i % 2 == 0 else -1.0)
			var r = 1.0 + q * rmax
			var p0 = Vector2(cx + cos(ang) * r, cy + sin(ang) * r * 0.7)
			var tang = Vector2(-sin(ang), cos(ang) * 0.7) * 2.2
			var c = Color(PAINT_SKY[2 + int(q * 6) % 3])
			draw_line(p0, p0 + tang, Color(c, 0.95 * a), 1.4)
	# stars with rings of light around them, scattered along the panorama
	for i in 26:
		var sx = _sky_x(fmod(i * 97.0 + 11.0, SKY_PW), 10.0)
		if sx < -900:
			continue
		var sy = 4.0 + (i * 13) % 24
		var tw = 0.6 + 0.4 * sin(tp * 1.7 + i)
		for ring in 3:
			draw_arc(Vector2(sx, sy), 1.5 + ring * 1.8, 0, TAU, 12, Color(1.0, 0.92, 0.45, (0.8 - ring * 0.22) * a * tw), 1.0)
		R(sx - 0.5, sy - 0.5, 2, 2, Color(1, 1, 0.85, a))
	# the moon: far away, so it barely moves, a crescent wrapped in orange halos
	var mx = VW * 0.82 - cam_x * 0.02
	mx = fposmod(mx + 40.0, VW + 80.0) - 40.0
	var my = 11.0
	for ring in 4:
		draw_arc(Vector2(mx, my), 6.0 + ring * 2.6, 0, TAU, 24, Color(1.0, 0.8, 0.3, (0.85 - ring * 0.18) * a), 1.4)
	draw_circle(Vector2(mx, my), 5.0, Color(1.0, 0.9, 0.45, a))
	draw_circle(Vector2(mx - 2.0, my - 1.0), 4.2, Color(PAINT_SKY[0], a))


## Stepping out at night: a Starry Night painting of the canal fills the view for a moment,
## then dissolves into the live street. Thick strokes flow round the big swirls, stars burn
## in rings of yellow, a crescent moon glows, a cypress flickers up the left side, and the
## canal houses sit below with their windows lit.
const WASH_T := 3.4
const STARRY := ["#0e1a4a", "#1a3a8a", "#2a5ab8", "#4a86d8", "#8ac0f0", "#cfe6f0"]


func _paint_wash(k: float) -> void:
	paint_intro = maxf(0.0, paint_intro - get_process_delta_time())
	var el = (1.0 - k) * WASH_T  # seconds since stepping out
	var a = 1.0 if el < 1.4 else clampf(1.0 - (el - 1.4) / 2.0, 0.0, 1.0)
	if a <= 0:
		return
	var W = VW
	# a calm night sky first: deep blue at the top, softer ultramarine towards the rooftops
	for band in 24:
		var q = band / 23.0
		draw_rect(Rect2(0, band * 4.0, W, 4.0), Color(Color("#0c1640").lerp(Color("#2a4a9a"), q * q), a))
	draw_rect(Rect2(0, 96, W, 48), Color(Color("#2a4a9a"), a))
	var vort = [[W * 0.42, 40.0, 26.0, 1.0], [W * 0.56, 34.0, 18.0, -1.0], [W * 0.18, 26.0, 11.0, 1.0]]
	var stars = []
	for i in 9:
		stars.append(Vector2(fmod(i * 67.0 + 23.0, W), 8.0 + (i * 19) % 50))
	# long brushstrokes that follow the wind: a few dozen, each traced through the flow
	for sidx in 46:
		var p = Vector2(_hash1(sidx, 11) * W, 6.0 + _hash1(sidx, 12) * 80.0)
		var pts = PackedVector2Array([p])
		var near = 0.0
		for step in 9:
			var ang = sin(p.x * 0.03 + p.y * 0.07) * 0.3
			for v in vort:
				var d = Vector2(p.x - v[0], (p.y - v[1]) * 1.3)
				var w = 1.0 / (1.0 + pow(d.length() / (v[2] * 1.4), 2.0))
				ang = lerp_angle(ang, atan2(d.y, d.x) + PI / 2.0 * v[3], w)
				near = maxf(near, w)
			p += Vector2(cos(ang), sin(ang)) * 3.2
			pts.append(p)
		var c: Color = Color(["#3a6ac8", "#5a8ad8", "#7aaee8", "#a8cff0"][int(_hash1(sidx, 13) * 3.0 + near * 1.5) % 4])
		draw_polyline(pts, Color(c, a * 0.85), 2.0)
		var hi = PackedVector2Array()
		for q2 in pts:
			hi.append(q2 + Vector2(0, -0.8))
		draw_polyline(hi, Color(c.lightened(0.35), a * 0.55), 0.8)
	# the great swirl: two interlocking spirals of thick strokes, slowly turning
	for sp in [[vort[0], 1.0, 0.0], [vort[1], -1.0, 1.7]]:
		var v = sp[0]
		for arm in 3:
			var pts2 = PackedVector2Array()
			for j in 30:
				var q3 = float(j) / 29.0
				var ang2 = sp[1] * (q3 * TAU * 1.6 + el * 0.35) + sp[2] + arm * 2.1
				var rr = 3.0 + q3 * v[2] * (0.75 + arm * 0.12)
				pts2.append(Vector2(v[0] + cos(ang2) * rr, v[1] + sin(ang2) * rr * 0.72))
			draw_polyline(pts2, Color(Color(["#cfe6f0", "#8ac0f0", "#f4e690"][arm]), a * 0.9), 1.8)
	# stars: burning cores in rings of yellow and white
	for i in stars.size():
		var sp: Vector2 = stars[i]
		var pul = 0.8 + 0.2 * sin(el * 3.0 + i)
		for ring in 3:
			draw_arc(sp, (2.0 + ring * 2.2) * pul, 0, TAU, 14, Color(1.0, 0.94 - ring * 0.08, 0.5, (0.9 - ring * 0.25) * a), 1.4)
		draw_circle(sp, 1.6, Color(1, 1, 0.85, a))
	# the crescent moon, wrapped in orange halos
	var mc = Vector2(W * 0.86, 16.0)
	for ring in 4:
		draw_arc(mc, 8.0 + ring * 3.0, 0, TAU, 26, Color(1.0, 0.78, 0.25, (0.9 - ring * 0.2) * a), 2.0)
	draw_circle(mc, 7.0, Color(1.0, 0.86, 0.35, a))
	draw_circle(mc + Vector2(-3.0, -1.5), 6.0, Color(STARRY[1], a))
	# canal-house gables below the sky, windows glowing yellow
	var hx = 0.0
	var hi = 0
	while hx < W:
		var hw = 14.0 + (hi * 7) % 9
		var top = 78.0 + (hi * 5) % 10
		var body = Color("#16224a").lerp(Color("#22305a"), float(hi % 3) / 3.0)
		draw_colored_polygon(PackedVector2Array([Vector2(hx, 118), Vector2(hx, top), Vector2(hx + hw / 2.0, top - 7), Vector2(hx + hw, top), Vector2(hx + hw, 118)]), Color(body, a))
		draw_line(Vector2(hx, top), Vector2(hx + hw / 2.0, top - 7), Color("#3a5aa0", a * 0.8), 1.0)
		for wy in range(int(top) + 4, 112, 7):
			for wx in [hx + 3, hx + hw - 6]:
				if _hash1(int(wx), wy) > 0.35:
					draw_rect(Rect2(wx, wy, 3, 3), Color("#f4c040", a))
		hx += hw + 1.0
		hi += 1
	# the canal: horizontal strokes with gold reflections under the windows
	draw_rect(Rect2(0, 118, W, 26), Color(STARRY[1], a))
	var cy = 120.0
	while cy < 144.0:
		var cx2 = fmod(cy * 3.1 + el * 6.0, 6.0) - 6.0
		while cx2 < W:
			var gold = _hash1(int(cx2 / 5.0), 3) > 0.7
			var cc = Color("#f4c040") if gold else Color(STARRY[2 + int(_hash1(int(cx2), int(cy)) * 3.0) % 3])
			draw_line(Vector2(cx2, cy), Vector2(cx2 + 4.0, cy + sin(cx2 * 0.2 + el * 2.0) * 0.5), Color(cc, a * (0.9 if gold else 0.8)), 1.4)
			cx2 += 6.0
		cy += 2.5
	# the cypress: a dark flame licking up the left side, swaying, with curling strokes inside
	var left = PackedVector2Array()
	var right = PackedVector2Array()
	var mid = []
	for k2 in 31:
		var q = float(k2) / 30.0
		var yy = 146.0 - q * 136.0
		var wdt = 15.0 * pow(1.0 - q, 0.75) * (0.8 + 0.2 * sin(q * 19.0 + el * 2.0)) + 1.0
		var cxm = 24.0 + sin(q * 3.2 + el * 1.2) * q * 6.0
		left.append(Vector2(cxm - wdt, yy))
		right.insert(0, Vector2(cxm + wdt * (0.85 + 0.15 * sin(q * 11.0)), yy))
		mid.append([cxm, yy, wdt])
	var poly = left + right
	draw_colored_polygon(poly, Color("#0a1e12", a))
	for k2 in 70:
		var m2 = mid[int(_hash1(k2, 1) * 29.0)]
		var off = (_hash1(k2, 2) - 0.5) * 1.6 * m2[2]
		var p0 = Vector2(m2[0] + off, m2[1] + 3.0)
		var p1 = Vector2(m2[0] + off * 0.55 + sin(el * 2.0 + k2) * 1.2, m2[1] - 5.0)
		var pm = (p0 + p1) / 2.0 + Vector2(-off * 0.25, 0)
		var gc = [Color("#1e4a2a"), Color("#2e6a3a"), Color("#12301c"), Color("#3a7a3e")][k2 % 4]
		draw_polyline(PackedVector2Array([p0, pm, p1]), Color(gc, a), 1.4)


func _hash1(x: int, y: int) -> float:
	var h = (x * 73856093) ^ (y * 19349663)
	h = (h ^ (h >> 13)) * 1274126177
	return float(abs(h) % 1000) / 1000.0


## Rings of painted light around a street lamp, and streaky gold reflections on the canal.
func _lamp_halo(x: float, n: float) -> void:
	for ring in 3:
		var r = 3.0 + ring * 2.5
		for k in 10:
			var ang = k * TAU / 10.0 + tp * (0.3 - ring * 0.1) + ring
			var p0 = Vector2(x + cos(ang) * r, 79 + sin(ang) * r)
			var tang = Vector2(-sin(ang), cos(ang)) * 1.6
			draw_line(p0, p0 + tang, Color(1.0, 0.85 - ring * 0.1, 0.4, (0.95 - ring * 0.25) * n), 1.0)
	# a column of gold strokes rippling on the water under each lamp
	for k in 6:
		var wy = 136.0 + k * 1.4
		for col in 2:
			var wx = x + (col * 4 - 2) + sin(tp * 2.0 + k * 1.3 + x + col) * (1.0 + k * 0.7)
			var wl = 4.0 - k * 0.4
			draw_line(Vector2(wx - wl / 2.0, wy), Vector2(wx + wl / 2.0, wy), Color(1.0, 0.8 - k * 0.06, 0.3, (0.9 - k * 0.13) * n), 1.0)


## A canal regular with a quest marker over their head.
func _quest_npc(n: Dictionary) -> void:
	var face = 2 if pl.pos.x < n.x - 6 else 3 if pl.pos.x > n.x + 6 else 0
	if absf(pl.pos.x - n.x) > 60:
		face = 0
	person({"kind": "human", "spr": 1, "pp": n.pp, "face": face, "moving": false}, n.x, n.y)
	match n.id:
		"record":
			R(n.x + 2, n.y - 9, 5, 3, C("#c8883a")); R(n.x + 6, n.y - 12, 1, 4, C("#5a3a1e"))
		"coffee":
			R(n.x + 3, n.y - 13, 2, 3, C("#1a1a24")); R(n.x + 3, n.y - 13, 2, 1, C("#4ff3ff"))
		"flyers":
			if Quests.st("flyers") < 2:
				R(n.x + 3, n.y - 9, 3, 4, C("#ff4fd8")); R(n.x + 3, n.y - 9, 3, 1, C("#ffe9f8"))
	var mk = Quests.marker(n.id, get_tree().current_scene)
	if mk != "":
		var bob = roundf(sin(tp * 4.0 + n.x) * 1.0)
		R(n.x - 3, n.y - 27 + bob, 7, 8, C("#5a3410")); R(n.x - 2, n.y - 26 + bob, 5, 6, C("#ffd24f") if mk == "!" else C("#5dff9a"))
		text(n.x + 0.5, n.y - 20.6 + bob, mk, 5, C("#3a1a08"))
	# the lost cat hiding by the pond, and flyers already stuck up
	if n.id == "cat" and Quests.st("cat") == 1:
		var c = Quests.CAT_SPOT
		pet_sprite("cat", "sit", c.x, c.y, -1)
		if int(tp * 1.5) % 4 == 0:
			text(c.x + 6, c.y - 12, "?", 4, C("#e8e4dc"))


func _season() -> String:
	var mo = posmod(int(Game.s.m), 12)
	return "spring" if mo >= 2 and mo <= 4 else "summer" if mo >= 5 and mo <= 7 else "autumn" if mo >= 8 and mo <= 10 else "winter"


## A filled pixel-art circle (row by row, so it stays crisp).
func _pcirc(cx: float, cy: float, r: int, col: Color) -> void:
	for dy in range(-r, r + 1):
		var w = int(sqrt(float(r * r - dy * dy)) + 0.35)
		R(cx - w, cy + dy, w * 2 + 1, 1, col)


const LEAF_COLS := {
	"spring": [["#3e7a3a", "#5fae4a", "#a8e070"]],
	"summer": [["#24502c", "#3a7a3a", "#62a84a"]],
	"autumn": [["#7a3010", "#d0661c", "#ffb040"], ["#621818", "#b42e28", "#e8604a"], ["#7a5a0e", "#d4aa22", "#ffe060"]],
}


## A canal elm that changes with the seasons; art/objects/tree_<season>.png or tree.png replaces it.
func _tree(x: float, night: bool) -> void:
	var season = _season()
	if obj("tree_" + season, Rect2(x - 18, 52, 38, 72)) or obj("tree", Rect2(x - 14, 60, 30, 64)):
		return
	var seed = int(x) * 7 + 3
	var sh = 1.0 if not night else 0.6
	# shadow, trunk and roots
	Rf(x - 9, 123, 20, 1, Color(0, 0, 0, 0.25))
	R(x, 84, 3, 40, C("#3a2a20")); R(x + 2, 84, 1, 40, C("#2a1c14")); R(x - 1, 121, 5, 3, C("#3a2a20"))
	R(x + 1, 98, 1, 2, C("#4a3626")); R(x, 106, 1, 3, C("#4a3626"))
	var mo = posmod(int(Game.s.m), 12)
	if season == "winter":
		# bare branches with snow resting on top
		var br = C("#4a3626")
		var snow = C("#f0f4ff")
		var limbs = [[0, 86, -16, 62], [2, 86, 17, 64], [1, 84, -6, 54], [2, 84, 8, 56], [0, 92, -12, 78], [2, 92, 14, 80]]
		for L in limbs:
			var n = 20
			for k in n + 1:
				var q = float(k) / n
				var bx = roundf(x + lerpf(L[0], L[2], q))
				var by = roundf(lerpf(L[1], L[3], q))
				R(bx, by, 1, 1, br)
				if k % 3 == 1 and rainy():
					R(bx, by - 1, 1, 1, snow)
		for t in [[-16, 62, -19, 58], [17, 64, 20, 60], [-6, 54, -8, 50], [8, 56, 10, 52], [-12, 78, -15, 76], [14, 80, 17, 78]]:
			R(x + t[0], t[1], 1, 1, br); R(x + (t[0] + t[2]) / 2.0, (t[1] + t[3]) / 2.0, 1, 1, br); R(x + t[2], t[3], 1, 1, br)
		if rainy():
			R(x - 1, 121, 5, 1, snow)
		return
	var pals: Array = LEAF_COLS[season]
	var pal = pals[seed % pals.size()]
	var dk = C(pal[0]).darkened(1.0 - sh)
	var md = C(pal[1]).darkened(1.0 - sh)
	var hi = C(pal[2]).darkened(1.0 - sh)
	# late autumn trees thin out
	var blobs = [[0, 70, 12], [-10, 77, 9], [11, 76, 9], [-4, 61, 8], [6, 62, 8], [0, 81, 8], [-14, 70, 6], [15, 69, 6]]
	if season == "autumn" and mo == 10:
		blobs = [[0, 70, 9], [-10, 78, 6], [11, 77, 6], [2, 62, 5]]
	for b in blobs:
		_pcirc(x + b[0], b[1], b[2], dk)
	for b in blobs:
		_pcirc(x + b[0] - 1, b[1] - 1, b[2] - 2, md)
	for b in blobs:
		_pcirc(x + b[0] - 2, b[1] - 3, maxi(1, b[2] - 5), hi)
	if season == "spring" and seed % 3 == 0:
		# blossom
		for k in 14:
			R(x - 15 + (seed * (k + 3) * 7) % 31, 58 + (seed * (k + 5) * 13) % 28, 1, 1, C("#ffd0e4"))
	if season == "autumn":
		# leaf litter around the trunk, and leaves drifting down
		for k in 12:
			R(x - 12 + (seed * (k + 2) * 5) % 26, 122 + (k % 2), 1, 1, C(pal[(k % 2) + 1]))
		for k in 4:
			var q = fmod(tp * 0.22 + float(seed % 17) * 0.13 + k * 0.33, 1.0)
			var lx = roundf(x - 10 + k * 7 + sin(tp * 1.7 + k + seed) * 3 + q * 8)
			var ly = roundf(76 + q * 46)
			R(lx, ly, 1 + (int(tp * 4 + k) % 2), 1, C(pal[1 + k % 2]))


## A bike rack with a row of parked bikes, very Amsterdam.
func _bike_rack(x: float) -> void:
	var cols = ["#c83a3a", "#3a6aa8", "#2a2a32", "#e8e4dc", "#3a8a4a"]
	R(x - 14, 111, 37, 1, C("#7a8494"))
	for k in 6:
		R(x - 13 + k * 7, 111, 1, 4, C("#7a8494"))
	for k in 4:
		var bx = x - 10 + k * 7
		_vehicle("bike", bx, 115, 1 if k % 2 == 0 else -1, false, cols[(int(x) / 7 + k) % cols.size()])


func _winter() -> bool:
	return posmod(int(Game.s.m), 12) in [11, 0, 1]



func _player() -> void:
	if pl.get("stun", 0.0) > 0:
		for i in 3:
			text(pl.pos.x + cos(tp * 6 + i * 2.1) * 4, pl.pos.y - 19 + sin(tp * 6 + i * 2.1) * 1.5, "*", 5, C("#ffe24f"))
	if pl.ride == "skate":
		var fd = -1 if pl.face == 2 else 1
		_skateboard(pl.pos.x, pl.pos.y + 2)
		var push = pl.get("kick", 0.0) > 0.0  # the foot goes down each time you push off
		shopkeeper(pl.pos.x, pl.pos.y, 2 if fd < 0 else 3, push, tp)
		return
	if pl.ride == "car":
		var mc = my_car()
		if mc != null:
			draw_car(pl.pos.x, pl.pos.y, -1.0 if pl.face == 2 else 1.0, C(mc[2]), C(mc[3]), C(mc[4]), mc[5], pl.moving, true)
			car_smoke(pl.pos.x, pl.pos.y)
		return
	if pl.ride != "":
		var fdir = -1 if pl.face == 2 else 1
		_vehicle(pl.ride, pl.pos.x, pl.pos.y, fdir, pl.moving)
		shopkeeper(pl.pos.x, pl.pos.y - 5, 2 if fdir < 0 else 3, false, 0)
		return
	var row = pl.face if pl.moving else (2 if fishing != null and fishing.bx < pl.pos.x else (3 if fishing != null else 0))
	hero(pl, pl.pos.x, pl.pos.y, row)


func _walker(w: Dictionary) -> void:
	var row = 3 if w.d > 0 else 2
	var st = float(w.get("startle", 0.0))
	var hop = 2.0 if st > 0.3 else 0.0
	if w.kind == "alien":
		person(w.merged({"moving": true, "face": row}), w.x, w.y - hop)
		held(str(w.get("hold", "")), w.x, w.y - hop, row, float(w.get("seed", 0.0)))
	else:
		# the chunky townsfolk and robots, bobbing a pixel with each step
		if not w.has("sid"):
			w.sid = randi() % 9000
		var dir = 1 if w.d > 0 else -1
		var step = 1.0 if int(float(w.walk) * 6.0) % 2 == 0 else 0.0
		if w.kind == "human":
			folk(int(w.sid), w.x, w.y - hop - step, dir)
		else:
			robo(int(w.sid), w.x, w.y - hop - step, dir)
		var h = str(w.get("hold", ""))
		if h != "":
			var hx = w.x + 7.0 * dir
			var hy = w.y - hop - step - 9.0
			match h:
				"mug": R(hx - 1, hy - 2, 3, 3, C("#e8e4dc")); R(hx - 1, hy - 3, 3, 1, C("#6a3a1a"))
				"can": R(hx - 1, hy - 3, 2, 4, C("#c6ff4f")); R(hx - 1, hy - 3, 2, 1, C("#c8c8d0"))
				_: R(hx - 1, hy - 2, 3, 3, C("#ffb24f"))
	if st > 0.0:
		w.startle = st - get_process_delta_time()
		text(w.x, w.y - 20, "!", 5, C("#ffd24f"))


## The robot park: lawn with a duck pond, a fountain, a gravel path with dog walkers and benches.
const POND := Vector2(-250, 79)
const FOUNTAIN_X := -162.0
const PARK_TREES := [[-296, 0.5], [-212, 0.56], [-122, 0.6], [-84, 0.5], [-22, 0.54]]
const PARK_BENCHES := [-196.0, -60.0]
## Dog walkers: [speed, phase, person index, dog colour, dog patch colour]
const DOG_WALKERS := [[9.0, 0.0, 5, "#a0643a", "#f0e0c0"], [7.0, 140.0, 6, "#22202c", "#e8e4dc"], [11.0, 70.0, 1, "#e8e4dc", "#5a3a1e"]]


func _park(night: bool) -> void:
	var x0 = PX0
	var w = -4 - PX0
	var f = Game.dayf()
	var dusk = f > 0.55 and f < 0.75
	# distant skyline and a soft tree line on the far side of the park
	for i in 14:
		var bh = 18.0 + ((i * 37) % 26)
		R(x0 + i * 22, 62 - bh, 20, bh + 20, C("#161c34") if night else C("#7a8aa8"))
	var far = C("#173a26") if night else C("#3f7a4a")
	for i in 30:
		_pcirc(x0 + 4 + i * 10.3, 66 + (i * 7) % 3, 6 + (i * 5) % 3, far)
	# the lawn: two tones with mown stripes and tufts
	var g1 = C("#24502c") if night else C("#3f8a3e")
	var g2 = C("#2a5a32") if night else C("#4a9a46")
	R(x0, 66, w, 34, g1)
	for i in range(0, int(w), 16):
		R(x0 + i, 66, 8, 34, g2)
	for i in 90:
		var tx = x0 + (i * 29) % int(w)
		var ty = 68 + (i * 13) % 30
		R(tx, ty, 1, 1, C("#5ab052") if not night else C("#2e6638"))
		if i % 9 == 0:
			R(tx + 1, ty, 1, 1, [C("#ffe24f"), C("#ffffff"), C("#ff8ad8")][i % 3])
	_pond(night, dusk)
	for t in PARK_TREES:
		if t[0] < -150:
			_park_tree(t[0], t[1], night)
	_fountain(night)
	for t in PARK_TREES:
		if t[0] >= -150:
			_park_tree(t[0], t[1], night)
	# the gravel path
	var gv = C("#6a6458") if night else C("#c8b890")
	R(x0, 86, w, 5, gv)
	R(x0, 86, w, 1, C("#8a8070") if night else C("#e0d4b0"))
	R(x0, 91, w, 1, C("#4a4438") if night else C("#a89870"))
	for i in 50:
		R(x0 + (i * 23) % int(w), 87 + (i * 7) % 4, 1, 1, C("#a89870") if not night else C("#4a4438"))
	for bx in PARK_BENCHES:
		_park_bench(bx, night)
	# park strollers and dog walkers come in at one end of the path and leave at the other
	for dw in park_strollers:
		var dir = dw.d
		var px = dw.x
		person({"kind": "human", "spr": 1, "pp": dw.pp, "face": 3 if dir > 0 else 2, "moving": true, "walk": dw.walk}, px, 89)
		if dw.dog:
			var dx = px + dir * 11
			draw_line(Vector2(px + dir * 3, 82), Vector2(dx + dir * 2, 86), C("#c83a3a"), T)
			_dog(dx, 90, dir, C(dw.c1), C(dw.c2), dw.ph)
	# hedge and flowers along the railing, then the railing itself
	R(x0, 92, w, 3, C("#1e4026") if night else C("#2e6a34"))
	for i in range(0, int(w), 4):
		R(x0 + i, 91, 3, 1, C("#24502c") if night else C("#3a7a3e"))
	for i in 20:
		R(x0 + 6 + i * 14.5, 92, 2, 2, [C("#ff4f6a"), C("#ffe24f"), C("#ff4fd8"), C("#ffffff")][i % 4])
	R(x0, 95, w, 1, C("#1a1a1a"))
	for x in range(int(x0), -4, 5):
		R(x, 95, 1, 5, C("#1a1a1a"))
	R(-34, 64, 2, 36, C("#2a2a2a")); R(-8, 64, 2, 36, C("#2a2a2a")); R(-38, 60, 34, 7, C("#1a3a1a")); text(-21, 65.2, "ROBOT PARK", 4, C("#ffd27a"))


## A street tree, scaled down so it reads as standing further back on the lawn.
func _park_tree(x: float, sc: float, night: bool) -> void:
	var base = 85.0
	Rf(x - 8 * sc, base, 18 * sc, 1, Color(0, 0, 0, 0.2))
	draw_set_transform(Vector2(x - cam_x, base - 124.0 * sc), 0, Vector2(sc, sc))
	_tree(0, night)
	draw_set_transform(Vector2(-cam_x, 0))


func _pond(night: bool, dusk: bool) -> void:
	var cx = POND.x
	var cy = POND.y
	var rx = 26.0
	var ry = 6.0
	var water = C("#0e1a34") if night else C("#5a4a7a") if dusk else C("#3a7aa0")
	var deep = C("#0a1428") if night else C("#463a64") if dusk else C("#2e6488")
	var shore = C("#5a5040") if not night else C("#2e2a24")
	for yy in range(-int(ry) - 1, int(ry) + 2):
		var hw = (rx + 1.5) * sqrt(maxf(0.0, 1.0 - pow(yy / (ry + 1.0), 2)))
		R(cx - hw, cy + yy, hw * 2, 1, shore)
	for yy in range(-int(ry), int(ry) + 1):
		var hw = rx * sqrt(maxf(0.0, 1.0 - pow(yy / (ry + 0.5), 2)))
		R(cx - hw, cy + yy, hw * 2, 1, deep if yy > 1 else water)
	# sky glints and slow ripples
	for i in 6:
		var gx = cx - 18 + fmod(i * 7.3 + tp * 1.5, 36.0)
		Rf(gx, cy - 3 + (i % 3) * 2, 3, T, Color(1, 1, 1, 0.25 if not night else 0.12))
	for i in 2:
		var q = fmod(tp * 0.35 + i * 0.5, 1.0)
		draw_arc(Vector2(cx - 8 + i * 15, cy + 1), 1.0 + q * 5.0, 0, TAU, 14, Color(1, 1, 1, 0.3 * (1.0 - q)), T)
	# lily pads and reeds
	for lp in [[-266, 81], [-258, 83], [-236, 77]]:
		R(lp[0], lp[1], 3, 1, C("#3a8a3a")); R(lp[0] + 1, lp[1] - 1 if lp[0] == -258 else lp[1], 1, 1, C("#ff8ad8") if lp[0] == -258 else C("#3a8a3a"))
	for rd in [-277, -275, -226, -223, -221]:
		var hgt = 5 + (int(rd) % 3 + 3) % 3
		R(rd, cy - hgt + 2, 1, hgt, C("#4a7a2a")); R(rd, cy - hgt + 1, 1, 2, C("#6a4a2a"))
	# two ducks paddling around
	for d in 2:
		var a = tp * (0.25 + d * 0.08) + d * 2.4
		var dx = roundf(cx + cos(a) * (rx - 7))
		var dy = roundf(cy + sin(a) * (ry - 2.5))
		var fr = 1 if -sin(a) > 0 else -1
		var bob = 1 if fmod(tp * 1.6 + d, 2.0) < 1.0 else 0
		R(dx - 2, dy - 1 + bob, 4, 2, C("#8a6a4a") if d else C("#e8e4dc"))
		R(dx + fr * 2, dy - 2 + bob, 1, 2, C("#2a7a3a") if d else C("#e8e4dc"))
		R(dx + fr * 3, dy - 1 + bob, 1, 1, C("#ffb24f"))
		Rf(dx - 3, dy + 1 + bob, 6, T, Color(1, 1, 1, 0.3))


func _fountain(night: bool) -> void:
	var x = FOUNTAIN_X
	var stone = C("#8a8a94") if not night else C("#4a4a58")
	var dk = C("#6a6a74") if not night else C("#34343e")
	var water = C("#5ab0e0") if not night else C("#2a8ab0")
	# basin
	R(x - 14, 82, 28, 4, stone); R(x - 15, 83, 30, 2, stone); R(x - 14, 85, 28, 1, dk)
	R(x - 12, 81, 24, 2, water); Rf(x - 12, 81, 24, T, Color(1, 1, 1, 0.45))
	# pedestal and top bowl
	R(x - 2, 72, 4, 10, stone); R(x - 1, 72, 1, 10, C("#a8a8b4") if not night else C("#5a5a68"))
	R(x - 6, 71, 12, 2, stone); R(x - 5, 70, 10, 1, water)
	# the spout and falling water, animated
	var gl = Color(0.75, 0.92, 1.0, 0.85)
	for i in 3:
		R(x, 62 + i * 2 - (1 if fmod(tp * 6 + i, 2.0) < 1.0 else 0), 1, 2, gl)
	for side in [-1, 1]:
		for i in 6:
			var q = fmod(tp * 1.4 + i / 6.0, 1.0)
			var px = x + side * (1.0 + q * 6.0)
			var py = 62.0 - sin(q * PI * 0.9) * 3.0 + q * q * 9.0
			Rf(px, py, T * 2, T * 2, gl)
		for i in 5:
			var q = fmod(tp * 1.1 + i / 5.0 + (0.5 if side > 0 else 0.0), 1.0)
			Rf(x + side * (6 + q * 3), 71 + q * 10, T * 2, T * 2, Color(gl.r, gl.g, gl.b, 0.7 * (1.0 - q * 0.5)))
	# splash rings in the basin
	for i in 2:
		var q = fmod(tp * 0.9 + i * 0.5, 1.0)
		draw_arc(Vector2(x + (-8 if i else 8), 82), 0.5 + q * 3.0, PI, TAU, 8, Color(1, 1, 1, 0.5 * (1.0 - q)), T)


func _park_bench(x: float, night: bool) -> void:
	var wood = C("#8a5a36") if not night else C("#4a3420")
	R(x - 7, 82, 14, 1, wood); R(x - 7, 84, 14, 1, wood)
	R(x - 6, 85, 1, 3, C("#2a2a2a")); R(x + 5, 85, 1, 3, C("#2a2a2a"))
	R(x - 7, 86, 14, 1, wood)


## A small dog trotting: dir is 1 (right) or -1 (left).
func _dog(x: float, y: float, dir: int, col: Color, patch: Color, seed: float) -> void:
	x = roundf(x)
	var step = int(tp * 8.0 + seed) % 2
	var o = C("#14101c")
	Rf(x - 4, y - T, 8, 1, Color(0, 0, 0, 0.25))
	R(x - 3, y - 4, 6, 3, col)
	R(x - 1 * dir, y - 3, 2, 1, patch)
	R(x + dir * 3 - (1 if dir < 0 else 0), y - 6, 3, 3, col)
	R(x + dir * 5 - (0 if dir > 0 else 0), y - 5, 1, 1, o)
	R(x + dir * 3 + (1 if dir > 0 else 0), y - 5, 1, 1, o)
	R(x + dir * 3 - (0 if dir > 0 else 0), y - 7, 1, 1, col)
	R(x - 3 + step, y - 1, 1, 1, col); R(x + 2 - step, y - 1, 1, 1, col)
	var wag = 1 if int(tp * 10.0 + seed) % 2 else 0
	R(x - dir * 4 - (1 if dir < 0 else 0), y - 5 - wag, 1, 2, col)


func _chess_table(i: int) -> void:
	var x = float(CHESS_X[i])
	var y = 104.0
	var shells = ["#c8a040", "#e0c060", "#c86a6a", "#9a8ac8"]
	var glows = ["#ff4f6a", "#c6ff4f", "#ffb24f", "#ff4fd8"]
	R(x - 11, y + 5, 5, 1, C("#5a4028")); R(x + 7, y + 5, 5, 1, C("#5a4028"))
	if i == 0:
		person({"kind": "robot", "shell": "#7fa8c9", "glow": "#4ff3ff"}, x - 9, y + 9)
	person({"kind": "robot", "shell": shells[i], "glow": glows[i]}, x + 9, y + 9)
	R(x - 6, y, 12, 2, C("#7a5a3a")); R(x - 1, y + 2, 2, 6, C("#5a4028"))
	for a in 6:
		Rf(x - 5 + a * 1.67, y - T, 1.67, T * 2, C("#3a2a1a") if a % 2 else C("#e8dcc0"))
	if i > 0 and fmod(tp * 0.8 + i, 3.0) < 0.5:
		text(x - 10, y - 12, "?", 7, C("#ffe24f"))


var signs = []


## Artist facades in res://art/buildings/house_1.png, house_2.png ... replace the code-drawn houses.
var _house_art = null


func _house_imgs() -> Array:
	if _house_art == null:
		_house_art = []
		for k in range(1, 25):
			var t = load_art("res://art/buildings/house_%d.png" % k)
			if t:
				_house_art.append(t)
	return _house_art


func _house(h: Dictionary, night: bool, dusk: bool) -> void:
	if h.get("grand", false):
		_grand_house(h, night)
		return
	if h.get("brick", false):
		_brick_house(h, night)
		return
	var imgs = _house_imgs()
	if not imgs.is_empty() and not h.get("cs", false) and not h.get("rld", false):
		art_at(imgs[int(h.i) % imgs.size()], h.x, 100, h.w)
		return
	var x: float = h.x
	var w: float = h.w
	var top: float = h.top
	var fday: float = 0.93 if Game.party != null else Game.dayf()
	var c = C(h.c)
	var i = int(h.i)
	var tr = C("#7a6a5a") if h.c == "#e8dcc0" else C("#e8e4dc")
	R(x, top, w, 100 - top, c); Rf(x + w - 1, top, 1, 100 - top, Color(0, 0, 0, 0.25)); R(x, top, w, 1, tr)
	if h.g == 0:
		R(x + 3, top - 4, w - 6, 4, c); R(x + 7, top - 8, w - 14, 4, c); R(x + 11, top - 11, w - 22, 3, c)
	elif h.g == 1:
		R(x + 5, top - 7, w - 10, 7, c); R(x + 8, top - 12, w - 16, 5, c); R(x + 4, top - 7, 2, 2, tr); R(x + w - 6, top - 7, 2, 2, tr)
	else:
		for k in range(1, int(w / 2)):
			R(x + k, top - k, w - 2 * k, 1, c)
	R(x + int(w) / 2 - 1, top - (int(w) / 2 if h.g == 2 else 12 if h.g == 1 else 11) - 2, 2, 3, C("#1a1a1a"))
	var cols = maxi(1, int((w - 4) / 10))
	for wy in range(int(top) + 5, 78, 14):
		for ci in cols:
			var wx = int(x + 3 + ci * ((w - 6) / cols) + ((w - 6) / cols - 6) / 2)
			var hsh = wx * 3 + wy + i
			# each window switches on at its own moment as evening falls, then stays on
			var dark = clampf((fday - 0.6) / 0.15, 0.0, 1.0)
			var lit = float(posmod(hsh * 7919, 100)) / 100.0 < dark * 0.8
			R(wx - 1, wy - 1, 8, 11, tr); R(wx, wy, 6, 9, (C("#ffd27a") if hsh % 5 else C("#ffe8c0")) if lit else C("#c88aa0") if dusk else C("#7fa8c0"))
			# only some lit windows at night show someone at home
			var who = posmod(hsh * 31, 1000) if lit else 1000
			if who < 35:
				# someone at home: a silhouette that sways slowly behind the glass
				var sc2 = Color(0.16, 0.09, 0.12)
				var off = roundf((sin(tp * 0.45 + hsh) + 1.0))
				R(wx + 1 + off, wy + 1, 2, 3, sc2); R(wx + off, wy + 4, 4, 5, sc2); R(wx + off - (1 if off > 0 else 0), wy + 5, 1, 3, sc2)
			elif who < 50:
				# a cat on the windowsill
				var cc2 = Color(0.16, 0.09, 0.12)
				R(wx + 1, wy + 6, 4, 3, cc2); R(wx + 1, wy + 5, 1, 1, cc2); R(wx + 3, wy + 5, 1, 1, cc2)
				if int(tp * 0.7 + hsh) % 5 == 0:
					R(wx + 5, wy + 7, 1, 2, cc2)
			if who >= 15:
				R(wx + 3, wy, 1, 9, tr); R(wx, wy + 4, 6, 1, tr)
			if not lit:
				Rf(wx, wy, 2, T, Color(1, 1, 1, 0.4))
	if not h.get("cs", false) and not h.get("rld", false) and i % 4 == 1:
		var ac = C(["#c83a3a", "#3a5a9a", "#2f6a4a"][i % 3])
		R(x + 3, 82, w - 6, 3, ac)
		for k in range(0, int(w - 6), 4):
			R(x + 3 + k, 85, 2, 1, ac)
		R(x + 4, 86, w - 16, 13, Color(1, 0.82, 0.48, 0.55) if night else Color(0.55, 0.75, 0.86, 0.5))
	var VS = ["sClub", "sFood", "sHotel", "sInn", "sEat", "sBar"]
	var AN = ["a_red", "a_cy", "a_gr", "a_bl", "a_pk", "a_or"]
	var NC = ["#ff4fd8", "#ffb24f", "#ff4f6a", "#5dff9a", "#ff4f6a", "#5dff9a"]
	if h.get("cs", false):
		R(x + 2, 73, w - 4, 8, C("#0a1a0a")); R(x + 2, 73, w - 4, T, C("#5dff9a")); R(x + 2, 81 - T, w - 4, T, C("#5dff9a"))
		text(x + w / 2, 79, "COFFEESHOP", 3, C("#c6ff9a"), true, w - 6, C("#5dff9a"))
		for k in range(0, int(w - 6), 4):
			R(x + 3 + k, 82, 2, 3, C("#2f8a3a")); R(x + 5 + k, 82, 2, 3, C("#e0c040"))
		R(x + 3, 86, w - 16, 13, Color(0.6, 1, 0.47, 0.55) if night else Color(0.47, 0.78, 0.43, 0.45))
		var lx = x + 6
		R(lx + 2, 89, 1, 6, C("#3a8a2a")); R(lx, 90, 2, 1, C("#5dbf3a")); R(lx + 3, 90, 2, 1, C("#5dbf3a")); R(lx + 1, 88, 3, 1, C("#5dbf3a")); R(lx + 5, 92, 2, 4, C("#ff6a3a")); R(lx + 5, 90, 2, 2, Color(1, 0.55, 0.31, 0.7))
		signs.append([x + w / 2, 77, C("#5dff9a")])
	elif h.get("rld", false):
		R(x + 1, 82, w - 2, 17, c)
		var n = 2 if w >= 36 else 1
		var ww = (w - 10) / 2 if n == 2 else w - 8
		for k in n:
			var wx2 = roundf(x + 3 + k * (ww + 3))
			var fl = fmod(tp * 1.3 + i + k, 7.0) < 0.15
			R(wx2 - 1, 84, ww + 2, 15, C("#2a0a10")); R(wx2, 85, ww, 13, C("#5a0a14") if fl else C("#c8102e")); Rf(wx2, 85, ww, 13, Color(1, 0.24, 0.35, 0.35))
			R(wx2, 85, 2, 13, C("#6a0814")); R(wx2 + ww - 2, 85, 2, 13, C("#6a0814")); Rf(wx2 - 1, 84, ww + 2, T, C("#ff4a6a")); Rf(wx2 - 1, 99 - T, ww + 2, T, C("#ff4a6a"))
			signs.append([wx2 + ww / 2, 91, C("#ff2846")])
		if i % 2 == 0:
			R(x + w - 6, 74, 1, 4, C("#2a2a32")); R(x + w - 8, 78, 5, 5, C("#c8102e")); Rf(x + w - 8, 78, 5, T, C("#ff8aa0"))
			signs.append([x + w - 5, 80, C("#ff2846")])
	elif i % 3 == 0:
		spr(VS[(i / 3) % 6], x + 3, 42)
		signs.append([x + 7, 56, C(NC[(i / 3) % 6])])
	elif i % 3 == 2 and w >= 32:
		spr(AN[i % 6] + str(int(tp * 4 + i) % 3), x + w - 17, 38)
		signs.append([x + w - 9, 54, C("#78dcff")])
	if h.get("cafe", false):
		_internet_cafe(x, w, night)
	elif not h.get("cs", false) and not h.get("rld", false) and i % 4 == 1:
		var nn = ["sMarket", "sShopping", "sMart"][i % 3]
		if spr_w(nn) <= w:
			spr(nn, x + int(w - spr_w(nn)) / 2, 70)
	R(x + w - 11, 85, 7, 15, C("#2a1a14")); R(x + w - 12, 84, 9, 1, tr); Rf(x + w - 6, 92, T * 2, T * 2, C("#e0c060")); R(x + w - 12, 99, 9, 1, C("#6a6a72"))
	if h.get("avond", false):
		_avond_front(x, w, night)
	if h.get("cheese", false):
		_cheese_front(x, w, night)
	elif h.get("souv", false):
		_souvenir_front(x, w, night)
	elif h.get("automat", false):
		_automat_front(x, w, night)


# ---------- Amsterdam staples on the canal ----------
## A cheese shop: stacked wheels of Gouda in the window, an orange-and-white awning.
func _cheese_front(x: float, w: float, night: bool) -> void:
	R(x + 1, 70, w - 2, 30, C("#3a2a18"))
	R(x + 3, 71, w - 6, 8, C("#f2c230")); R(x + 3, 71, w - 6, 1, C("#fff0a0"))
	text(x + w / 2, 77.4, "KAASHUIS", 3, C("#5a3410"), true, w - 8)
	for k in range(0, int(w - 6), 4):
		R(x + 3 + k, 80, 2, 3, C("#ff8a2a")); R(x + 5 + k, 80, 2, 3, C("#fff4e0"))
	var gx = x + 3
	var gw = w - 16
	R(gx, 84, gw, 15, Color(1, 0.86, 0.5, 0.6) if night else Color(0.86, 0.8, 0.6, 0.55))
	R(gx, 91, gw, 1, C("#7a5a3a"))
	# rows of cheese wheels: yellow with a red or black wax rind
	for row in 2:
		var cy = 89 + row * 7
		var k = 0
		while gx + 2 + k * 6 + 5 < gx + gw:
			var rind = C("#c8302a") if (k + row) % 3 else C("#2a2a32")
			draw_circle(Vector2(gx + 4.5 + k * 6, cy), 2.6, rind)
			draw_circle(Vector2(gx + 4.5 + k * 6, cy), 1.9, C("#f2c230"))
			k += 1
	R(x + w - 11, 85, 7, 15, C("#5a3410")); Rf(x + w - 6, 92, T * 2, T * 2, C("#e0c060"))
	signs.append([x + w / 2, 75, C("#ffd27a")])


## A souvenir shop: tulips and little windmills in the window (the giant clog sits outside).
func _souvenir_front(x: float, w: float, night: bool) -> void:
	R(x + 1, 70, w - 2, 30, C("#1c3a6a"))
	R(x + 3, 71, w - 6, 8, C("#e8e4dc"))
	text(x + w / 2, 77.4, "SOUVENIRS", 3, C("#c8302a"), true, w - 8)
	R(x + 3, 84, w - 16, 15, Color(1, 0.86, 0.6, 0.6) if night else Color(0.7, 0.82, 0.95, 0.55))
	for k in int((w - 16) / 6):
		var tx = x + 5 + k * 6
		R(tx + 1, 92, 1, 5, C("#2f8a3a"))
		R(tx, 90, 3, 2, [C("#ff4f6a"), C("#ffe24f"), C("#ff8a2a"), C("#ff4fd8")][k % 4])
	# a little windmill whose sails turn
	var mx = x + w - 18
	R(mx, 88, 3, 8, C("#8a5a36"))
	var a = tp * 2.0
	for s2 in 4:
		var q = a + s2 * PI / 2.0
		draw_line(Vector2(mx + 1.5, 88), Vector2(mx + 1.5 + cos(q) * 4.0, 88 + sin(q) * 4.0), C("#e8e4dc"), 1.0)
	R(x + w - 11, 85, 7, 15, C("#2a1a14")); Rf(x + w - 6, 92, T * 2, T * 2, C("#e0c060"))
	signs.append([x + w / 2, 75, C("#e8f4ff")])


## The giant wooden clog on the pavement outside the souvenir shop.
func _clog() -> void:
	var x = clog_x - 14.0
	var y = 104.0
	Rf(x + 2, y + 9, 28, 1, Color(0, 0, 0, 0.3))
	draw_colored_polygon(PackedVector2Array([Vector2(x, y + 9), Vector2(x, y + 3), Vector2(x + 4, y), Vector2(x + 14, y + 1), Vector2(x + 22, y + 3),
		Vector2(x + 28, y + 5), Vector2(x + 29, y + 8), Vector2(x + 27, y + 9)]), C("#f2c230"))
	draw_colored_polygon(PackedVector2Array([Vector2(x + 2, y + 2), Vector2(x + 5, y + 0.5), Vector2(x + 11, y + 1), Vector2(x + 10, y + 3), Vector2(x + 3, y + 3.5)]), C("#8a5a20"))
	draw_polyline(PackedVector2Array([Vector2(x, y + 9), Vector2(x + 27, y + 9)]), C("#c89a20"), 1.0)
	# a painted tulip on the side
	R(x + 18, y + 4, 1, 3, C("#2f8a3a")); R(x + 17, y + 3, 3, 2, C("#c8302a"))
	Rf(x + 6, y + 2, 12, T, Color(1, 1, 1, 0.45))


## At each end of the street: a little bridge sign saying the canal ring carries on round.
func _ring_sign(x: float, d: float) -> void:
	R(x, 96, 2, 15, C("#1a1a20"))
	draw_colored_polygon(PackedVector2Array([Vector2(x - 12, 90), Vector2(x + 12, 90), Vector2(x + 12 + 4 * d, 94), Vector2(x + 12, 98), Vector2(x - 12, 98)]) if d > 0 else
		PackedVector2Array([Vector2(x + 12, 90), Vector2(x - 12, 90), Vector2(x - 16, 94), Vector2(x - 12, 98), Vector2(x + 12, 98)]), C("#1a5a8a"))
	var nb = RING[posmod(RING.find(district) + (1 if d > 0 else -1), RING.size())]
	text(x + 1, 96.2, String(Settings.T(DIST[nb].n)).to_upper(), 2, C("#e8f4ff"), true, 22)
	R(x - 1, 99, 4, 2, C("#e8f4ff"))


## A New York style newsstand: a green box kiosk with a striped awning, magazines pinned up all
## over the front, newspaper bundles at its feet and a robot vendor in the window.
func _kiosk(night: bool) -> void:
	var x = KIOSK_X - 13.0
	Rf(x - 1, 111, 28, 1, Color(0, 0, 0, 0.35))
	R(x, 86, 26, 25, C("#1e4a32")); R(x, 86, 26, 1, C("#2e6a48")); R(x + 25, 86, 1, 25, C("#14321f"))
	# the awning: green and white stripes, overhanging the front
	for k in 7:
		R(x - 2 + k * 4, 82, 4, 4, C("#2a7a4a") if k % 2 == 0 else C("#e8e4dc"))
	R(x - 2, 86, 30, 1, C("#14321f"))
	# NEWS on top
	R(x + 5, 76, 16, 6, C("#14321f")); text(x + 13, 81, "NEWS", 3, C("#ffd24f"), true, 14, C("#ffb24f") if night else null)
	# the window with the robot vendor doing a crossword
	R(x + 3, 88, 20, 8, C("#0c1810"))
	R(x + 10, 90, 6, 5, C("#9aa6b8")); R(x + 11, 91, 4, 1, C("#0a0a14")); R(x + 11 + int(tp) % 3, 91, 1, 1, C("#4ff3ff"))
	R(x + 12, 89, 1, 1, C("#9aa6b8"))
	# magazines pinned all over the front, in their neon colours
	var cols = ["#ff4fd8", "#4ff3ff", "#ffd27a", "#c6ff4f", "#ff8a3d", "#f4f1e8"]
	for row in 2:
		for k in 6:
			var mx = x + 1 + k * 4
			var my = 98 + row * 6
			R(mx, my, 3, 5, C(cols[(k + row * 2) % cols.size()]))
			R(mx, my + 1, 3, 1, Color(0, 0, 0, 0.35))
	# bundles of newspapers on the pavement, tied with string
	for k in 2:
		R(x - 4 + k * 30, 106, 5, 5, C("#e8e4dc")); R(x - 4 + k * 30, 108, 5, 1, C("#8a7a5a"))
	if night:
		glow(x + 13, 79, 12, C("#ffd24f"), 0.25)


## An Amsterdam fingerpost: black post, white arms with red lettering, pointing the way to the
## Van Gogh Museum (and back to Centraal).
func _vgm_post() -> void:
	var x = VGM_POST
	Rf(x - 3, 112, 7, 1, Color(0, 0, 0, 0.3))
	R(x, 82, 2, 31, C("#1a1a20")); R(x - 1, 110, 4, 3, C("#1a1a20")); R(x, 80, 2, 2, C("#c8302a"))
	# arm pointing left: the museum
	draw_colored_polygon(PackedVector2Array([Vector2(x - 40, 89), Vector2(x - 36, 85), Vector2(x, 85), Vector2(x, 93), Vector2(x - 36, 93)]), C("#f4f1e8"))
	R(x - 36, 85, 36, 1, C("#c8302a")); R(x - 36, 92, 36, 1, C("#c8302a"))
	text(x - 19, 91.2, "VAN GOGH MUSEUM", 3, C("#1a1a20"), true, 34)
	# arm pointing right: back to the station
	draw_colored_polygon(PackedVector2Array([Vector2(x + 2, 95), Vector2(x + 30, 95), Vector2(x + 34, 99), Vector2(x + 30, 103), Vector2(x + 2, 103)]), C("#f4f1e8"))
	R(x + 2, 95, 28, 1, C("#c8302a")); R(x + 2, 102, 28, 1, C("#c8302a"))
	text(x + 16, 101.2, "CENTRAAL", 3, C("#1a1a20"), true, 26)
	# the three St Andrew's crosses of the city arms on the post
	for k in 3:
		R(x, 104 + k * 2, 2, 1, C("#e8e4dc"))


## The museum's banner on a facade: The Starry Night over a strip of sunflowers, swaying a little.
func _vgm_banner(night: bool) -> void:
	var x = VGM_BANNER
	var sway = roundf(sin(tp * 0.8) * 0.6)
	R(x - 1, 22, 16, 1, C("#2a2a32")); R(x - 1, 22, 1, 2, C("#2a2a32")); R(x + 14, 22, 1, 2, C("#2a2a32"))
	var bx = x + sway
	R(bx, 24, 14, 32, C("#f4f1e8"))
	# the night sky, swirls and stars
	R(bx + 1, 25, 12, 15, C("#1a3a8a"))
	for k in 4:
		var a = tp * 0.6 + k * 1.6
		R(bx + 6 + cos(a) * 3.5, 31 + sin(a) * 2.5, 2, 1, C("#7aa8ff"))
	R(bx + 10, 26, 2, 2, C("#ffe24f")); R(bx + 3, 27, 1, 1, C("#ffe24f")); R(bx + 7, 26, 1, 1, C("#fff0a0"))
	R(bx + 2, 35, 1, 5, C("#1a2a14")); R(bx + 1, 37, 3, 3, C("#1a2a14"))  # the cypress
	R(bx + 4, 38, 9, 2, C("#2a3a6a"))  # the village below
	# sunflowers
	R(bx + 1, 41, 12, 6, C("#e8c040"))
	for k in 3:
		R(bx + 2 + k * 4, 42, 2, 2, C("#c87a10")); R(bx + 2 + k * 4, 42, 1, 1, C("#5a3a10"))
	text(bx + 7, 51.5, "VAN", 3, C("#1a1a20"), true, 12)
	text(bx + 7, 55.5, "GOGH", 3, C("#c8302a"), true, 12)
	if night:
		glow(bx + 7, 40, 14, C("#ffe9a8"), 0.25)


## The avondwinkel: a Dutch corner night shop. Striped awning, a lit sign, shelves of crisps,
## bottles and cans in the window, a crate of oranges by the door. Sells stock for your machines.
func _avond_front(x: float, w: float, night: bool) -> void:
	R(x + 1, 70, w - 2, 30, C("#e8e4dc"))
	R(x + 2, 71, w - 4, 7, C("#1a5a3a"))
	text(x + w / 2, 76.4, "AVONDWINKEL", 3, C("#c6ffd8"), true, w - 6, C("#5dff9a"))
	for k in range(0, int(w - 4), 4):
		R(x + 2 + k, 79, 2, 3, C("#2f8a4a")); R(x + 4 + k, 79, 2, 3, C("#f4f1e8"))
	# window shelves
	var ww = w - 14
	R(x + 3, 83, ww, 15, C("#fff2c8") if night else C("#d8e4ea"))
	var cols = [C("#ff4a4a"), C("#ffd24f"), C("#4ff3ff"), C("#5dff9a"), C("#ff8a3d"), C("#b48cff")]
	for row in 3:
		R(x + 3, 87 + row * 4, ww, 1, C("#8a6a40"))
		for k in int(ww / 3):
			R(x + 4 + k * 3, 84 + row * 4, 2, 3, cols[(k + row * 2) % cols.size()])
	R(x + 3, 83, ww, 1, Color(1, 1, 1, 0.4))
	# open door with a warm glow, and a crate of oranges outside
	R(x + w - 10, 84, 8, 16, C("#ffe9a8") if night else C("#3a3a48"))
	R(x + w - 10, 84, 8, 1, C("#1a5a3a"))
	R(x + 3, 98, 8, 2, C("#8a5a30"))
	for k in 4:
		R(x + 3 + k * 2, 97, 2, 1, C("#ff8a2a"))
	if night:
		glow(x + w - 6, 92, 10, C("#ffe9a8"), 0.3)
	text(x + w - 6, 82, "24/7", 2, C("#5dff9a"))


## A snack wall: rows of little lit windows with croquettes and fries. Walk up to buy one.
func _automat_front(x: float, w: float, night: bool) -> void:
	R(x + 1, 70, w - 2, 30, C("#f2c230"))
	R(x + 3, 71, w - 6, 7, C("#c8302a"))
	text(x + w / 2, 76.6, "AUTOMAT", 3, C("#fff0a0"), true, w - 8, C("#ffe24f"))
	var cols = int((w - 6) / 7)
	for row in 3:
		for k in cols:
			var wx = x + 4 + k * 7
			var wy = 80 + row * 6
			R(wx, wy, 6, 5, C("#3a3a42"))
			R(wx + 0.5, wy + 0.5, 5, 4, Color(1, 0.92, 0.7, 0.9 if night else 0.65))
			if (k + row * 2) % 5 != 3:
				if row == 1:
					R(wx + 2, wy + 1, 2, 3, C("#e8c040")); R(wx + 1, wy + 2, 1, 2, C("#ffe24f")); R(wx + 4, wy + 2, 1, 2, C("#ffe24f"))
				else:
					R(wx + 1, wy + 2, 4, 2, C("#a0642a")); R(wx + 1, wy + 2, 4, 1, C("#c88a4a"))
	R(x + 3, 98, w - 6, 2, C("#2a2a32"))
	signs.append([x + w / 2, 75, C("#ffe24f")])


## The Amsterdam flag on a pole outside the record shop: red, black, red, with the three
## white crosses down the middle, rippling in the wind.
func _ams_flag(x: float, y: float) -> void:
	R(x - 15, y, 16, 1, C("#9aa6b8")); R(x, y - 1, 2, 3, C("#5a6478"))
	draw_circle(Vector2(x - 15.5, y + 0.5), 1.0, C("#ffd24f"))
	for col in 12:
		var fx = x - 14 + col
		var wave = roundf(sin(tp * 4.0 - col * 0.7) * (col / 11.0) * 1.2)
		var top = y + 1 + wave
		R(fx, top, 1, 3, C("#c8102e"))
		R(fx, top + 3, 1, 4, C("#14101c"))
		R(fx, top + 7, 1, 3, C("#c8102e"))
		# the three white X's in the black band
		var lx = col % 4
		if col < 12 and (lx == 1 or lx == 2):
			R(fx, top + 4 + (0 if lx == 1 else 1), 1, 1, C("#f4f1e8"))
			R(fx, top + 5 - (0 if lx == 1 else 1), 1, 1, C("#f4f1e8"))


func _shop_front(night: bool) -> void:
	var x = 252.0
	var w = 94.0
	var neon = C("#4ff3ff")
	var a = load_art("res://art/buildings/shop_front.png")
	if a:
		# the artist leaves the sign blank; the player's shop name is written on it
		art_at(a, x, 100, w)
		var sc2 = C("#ff4fd8") if Game.up("neon") > 0 else neon
		glow2(x + w / 2, 50, 36, sc2, 0.18)
		text(x + w / 2, 53.5, String(Game.s.name).to_upper().substr(0, 14), 6, C("#ffd1f4") if Game.up("neon") > 0 else C("#c8f8ff"), true, 80, sc2)
		signs.append([x + w / 2, 50, sc2])
		return
	R(x, 12, w, 88, C("#141a2e")); R(x + 4, 8, w - 8, 4, C("#141a2e")); R(x + 10, 4, w - 20, 4, C("#141a2e")); R(x, 12, w, 1, neon)
	for r in 2:
		for c in 5:
			var wx = x + 7 + c * 17
			var wy = 17 + r * 13
			R(wx, wy, 9, 9, C("#2a3446")); R(wx + 1, wy + 1, 7, 7, C("#ffd27a") if night or Game.party != null else C("#5a7fa0")); R(wx + 4, wy + 1, 1, 7, C("#2a3446"))
	R(x + 6, 44, w - 12, 12, C("#05060c")); R(x + 6, 44, w - 12, T, neon); R(x + 6, 56 - T, w - 12, T, neon)
	var sc = C("#ff4fd8") if Game.up("neon") > 0 else neon
	glow2(x + w / 2, 50, 36, sc, 0.18)
	text(x + w / 2, 53.5, String(Game.s.name).to_upper().substr(0, 14), 6, C("#ffd1f4") if Game.up("neon") > 0 else C("#c8f8ff"), true, 80, sc)
	for k in range(0, int(w - 8), 6):
		R(x + 4 + k, 58, 3, 4, C("#ff4fd8")); R(x + 7 + k, 58, 3, 4, C("#e8f4ff"))
	R(x + 6, 62, 52, 36, C("#0a0e1c")); R(x + 7, 63, 50, 34, Color(1, 0.31, 0.85, 0.35) if Game.party != null else Color(1, 0.78, 0.47, 0.28))
	var held = Game.s.slots.filter(func(q): return q != null)
	if held.is_empty():
		held = ["rock"]
	for i in 4:
		cover(x + 10 + i * 12, 74, 9, held[(i * 5 + int(Game.s.m)) % held.size()], i * 5 + int(Game.s.m) + 2, i)
	R(x + 6, 86, 52, 2, C("#2a3446"))
	R(x + 42, 66, 13, 5, C("#05060c")); text(x + 48.5, 70.5, "OPEN", 3, C("#ff4f6a") if int(tp * 2) % 4 else C("#5a1a2a"))
	R(DOORX - 8, 64, 16, 36, C("#2a3446")); R(DOORX - 6, 66, 12, 33, Color(0.47, 0.86, 1, 0.25)); R(DOORX - 6, 66, 12, T, C("#9fefff")); R(DOORX + 3, 81, 1, 4, C("#c8d0dc")); R(DOORX - 9, 99, 18, 1, C("#7a8aa0"))

func _casino_front(night: bool) -> void:
	var x = 960.0
	var w = 108.0
	var D = CASDOOR
	var a = load_art("res://art/buildings/casino_front.png")
	if a:
		art_at(a, x, 100, w)
		signs.append([x + w / 2, 50, C("#ff3a3a")])
		return
	R(x, 6, w, 94, C("#1a0c12")); R(x + 6, 2, w - 12, 4, C("#1a0c12")); R(x, 6, w, 1, C("#c8a040")); R(x, 99, w, 1, C("#c8a040"))
	for r in 2:
		for c in 6:
			var wx = x + 6 + c * 17
			var wy = 12 + r * 14
			R(wx, wy, 10, 10, C("#2a1a10")); R(wx + 1, wy + 1, 8, 8, Color(0.78, 0.16, 0.24, 0.6) if (c + r) % 3 else C("#3a0a14"))
			for k in range(0, 8, 2):
				Rf(wx + 1, wy + 1 + k, 8, T, Color(0, 0, 0, 0.35))
	R(x + 12, 42, w - 24, 16, C("#05060c")); R(x + 12, 42, w - 24, T, C("#ff3a3a")); R(x + 12, 58 - T, w - 24, T, C("#ff3a3a"))
	text(x + w / 2, 54, "HUIS VAN GELUK", 8, C("#ffd27a") if int(tp * 1.5) % 6 else C("#ff6a6a"), true, w - 30, C("#ff3a3a"))
	for k in range(0, int(w - 20), 6):
		R(x + 10 + k, 62, 3, 4, C("#7a0a14")); R(x + 13 + k, 62, 3, 4, C("#c8a040"))
	R(D - 9, 66, 18, 34, C("#2a1a10")); R(D - 8, 68, 16, 32, C("#5a0a14")); R(D, 68, T, 32, C("#2a0a0a")); Rf(D - 3, 83, T * 2, 2, C("#c8a040")); Rf(D + 2, 83, T * 2, 2, C("#c8a040")); R(D - 10, 65, 20, 1, C("#c8a040"))
	for px in [D - 17, D + 15]:
		R(px, 93, 2, 8, C("#c8a040")); R(px, 92, 2, 1, C("#ffd27a"))
	draw_polyline(PackedVector2Array([Vector2(D - 15, 95), Vector2(D - 12, 98), Vector2(D - 10, 96)]), C("#b0102a"), 1.0)
	draw_polyline(PackedVector2Array([Vector2(D + 10, 96), Vector2(D + 12, 98), Vector2(D + 15, 95)]), C("#b0102a"), 1.0)
	signs.append([x + w / 2, 50, C("#ff3a3a")]); signs.append([D, 80, C("#ff5050")])

## The Laughing Circuit: a narrow brick comedy club with a bulb marquee and a neon robot smiley.
func _comedy_front(night: bool) -> void:
	var x = 1110.0
	var w = 90.0
	var D = COMEDY_DOOR
	R(x, 14, w, 86, C("#4a2018")); R(x + 4, 8, w - 8, 6, C("#4a2018")); R(x + 4, 8, w - 8, 1, C("#6a3a28"))
	for yy in range(16, 98, 4):
		var off = 0 if (yy / 4) % 2 == 0 else 5
		for xx in range(int(x) + off, int(x + w) - 2, 10):
			Rf(xx, yy, 1, 3, C("#3a1810"))
		R(x, yy + 3, w, T, C("#3a1810"))
	for c in 4:
		var wx = x + 8 + c * 20
		R(wx, 20, 12, 14, C("#1a0c0a")); R(wx + 1, 21, 10, 12, C("#ffd27a") if night and (c + 1) % 3 else C("#2a3446"))
	# the neon robot smiley
	var cx = x + w / 2.0
	var wink = fmod(tp, 4.0) < 0.3
	draw_arc(Vector2(cx, 44), 7, 0, TAU, 20, C("#4ff3ff"), 1.0)
	R(cx - 3, 41, 2, 2 if not wink else 1, C("#4ff3ff")); R(cx + 2, 41, 2, 2, C("#4ff3ff"))
	draw_arc(Vector2(cx, 45), 4, 0.3, PI - 0.3, 10, C("#4ff3ff"), 1.0)
	R(cx - 0.5, 33, 1, 4, C("#4ff3ff")); R(cx - 1.5, 32, 3, 1, C("#ff4fd8"))
	if night:
		glow(cx, 44, 16, C("#4ff3ff"), 0.25)
	# the marquee with chasing bulbs
	R(x + 6, 56, w - 12, 14, C("#1a0c0a")); R(x + 6, 56, w - 12, 1, C("#c8a040")); R(x + 6, 69, w - 12, 1, C("#c8a040"))
	text(cx, 63, "THE LAUGHING CIRCUIT", 4, C("#ffd1f4"), true, w - 18, C("#ff4fd8"))
	text(cx, 68.5, "ROBOT STANDUP TONIGHT", 2, C("#ffd27a"), true, w - 18)
	for k in range(0, int(w - 12), 4):
		var on = (int(tp * 6.0) + k / 4) % 3 == 0
		Rf(x + 7 + k, 55, 1, 1, C("#fff4c0") if on else C("#7a5a20")); Rf(x + 7 + k, 70, 1, 1, C("#fff4c0") if not on else C("#7a5a20"))
	# the door and a poster of tonight's headliner
	R(D - 9, 74, 18, 26, C("#1a0c0a")); R(D - 8, 76, 16, 24, C("#2a1a3a")); R(D - 1, 76, T * 2, 24, C("#1a0c0a")); Rf(D + 4, 88, 1, 2, C("#c8a040"))
	R(x + 66, 76, 16, 20, C("#e8e4dc")); R(x + 67, 77, 14, 12, C("#ff4fd8")); draw_circle(Vector2(x + 74, 83), 3, C("#c8d0dc")); R(x + 72, 82, 1, 1, C("#4ff3ff")); R(x + 75, 82, 1, 1, C("#4ff3ff"))
	text(x + 74, 94, "HA HA", 2, C("#2a2a2a"))
	signs.append([cx, 62, C("#ff4fd8")]); signs.append([cx, 44, C("#4ff3ff")])


## The club: a hulking old printing house with its name in neon and a queue at night.
func _club_front(night: bool) -> void:
	var x = 1260.0
	var w = 100.0
	var D = CLUBDOOR
	var a = load_art("res://art/buildings/club_front.png")
	if a:
		art_at(a, x, 100, w)
		signs.append([x + w / 2, 30, C("#ff4fd8")])
		return
	R(x, 8, w, 92, C("#3a3632")); R(x, 8, w, 2, C("#4a4540")); Rf(x + w - 1, 8, 1, 92, Color(0, 0, 0, 0.3))
	for yy in range(14, 92, 8):
		R(x, yy, w, 1, C("#33302c"))
	# rows of factory windows; at night they flash with the party inside
	var beat = int(tp * 2.1)
	for r in 3:
		for c in 6:
			var wx = x + 6 + c * 16
			var wy = 14 + r * 13
			R(wx, wy, 12, 8, C("#1c1a18"))
			var lc = C("#2a2a34")
			if night:
				lc = [C("#ff4fd8"), C("#4ff3ff"), C("#b48cff"), C("#1e1430")][(c + r + beat) % 4]
			R(wx + 1, wy + 1, 10, 6, lc)
			R(wx + 6, wy + 1, 1, 6, C("#1c1a18")); R(wx + 1, wy + 4, 10, 1, C("#1c1a18"))
	# the old printing-house lettering, with the club's name in neon below
	R(x + 8, 54, w - 16, 14, C("#05040a")); R(x + 8, 54, w - 16, T, C("#ff4fd8")); R(x + 8, 68 - T, w - 16, T, C("#ff4fd8"))
	text(x + w / 2, 64, String(Game.s.club.name).to_upper(), 7, C("#ffd1f4") if int(tp * 1.7) % 9 else C("#ff4fd8"), true, w - 22, C("#ff4fd8"))
	if not Game.s.club.owned and int(Game.s.club.seen) >= 2:
		R(x + w - 26, 72, 22, 9, C("#c8102e")); text(x + w - 15, 78, "FOR SALE", 3, C("#ffffff"))
	# entrance with a velvet rope
	R(D - 9, 74, 18, 26, C("#0a0a0e")); R(D - 8, 76, 16, 24, C("#141218")); R(D - 10, 73, 20, 1, C("#ff4fd8"))
	for px in [D - 16, D + 14]:
		R(px, 93, 2, 7, C("#c8a040")); R(px, 92, 2, 1, C("#ffd27a"))
	draw_polyline(PackedVector2Array([Vector2(D - 14, 95), Vector2(D - 11, 98), Vector2(D - 9, 96)]), C("#b0102a"), 1.0)
	if night:
		glow2(D, 78, 26, C("#ff4fd8"), 0.18)
	signs.append([x + w / 2, 60, C("#ff4fd8")]); signs.append([D, 74, C("#ff4fd8")])


## Doug Hefferman on the door all day; at night a queue of clubbers, some smoking.
func _club_door_people(night: bool) -> void:
	var D = CLUBDOOR
	# Doug Hefferman: townsfolk-sized, brown hair, shades and earpiece, all in black (sheet index 8);
	# now and then his shades catch the light
	if people_tex() != null:
		person({"kind": "human", "spr": 1, "pp": PP_BOUNCER, "face": 0}, D + 20, 105)
		if fmod(tp + 1.0, 5.0) < 0.25:
			R(D + 17, 94, 1, 1, Color(1, 1, 1, 0.95))
	else:
		pet_sprite("doug", "idle", D + 20, 105, 1)
	if not night:
		return
	var looks = [["human", 1, "#ff4fd8"], ["human", 3, "#4ff3ff"], ["robot", 1, "#b48cff"], ["human", 1, "#c6ff4f"], ["cyborg", 3, "#e8e4dc"], ["human", 3, "#ff8a3d"]]
	for i in looks.size():
		var qx = roundf(D - 19 - i * 11)
		var qy = 105.0 + (i % 2)
		var lk = looks[i]
		person({"kind": lk[0], "spr": lk[1], "shirt": lk[2], "shell": "#c8d0dc", "glow": "#ff4fd8", "skin": "#f1c27d", "hair": "#2a1a10", "face": 3, "seed": i * 3}, qx, qy)
		if i % 2 == 0:
			# smoking while they wait
			R(qx + 3, qy - 9, 2, 1, C("#f4f1e8")); R(qx + 5, qy - 9, 1, 1, C("#ff8a3d") if int(tp * 3 + i) % 2 else C("#ffd27a"))
			for k in 2:
				var q = fmod(tp * 0.35 + k * 0.5 + i * 0.17, 1.0)
				draw_circle(Vector2(qx + 6 + q * 3 + sin(tp + i + k) * 1.2, qy - 11 - q * 12), 0.7 + q * 1.8, Color(0.85, 0.85, 0.9, 0.35 * (1.0 - q)))


## Dealers pacing the street at night near the club and De Wallen.
const DEALERS := [620.0, 1225.0, 1372.0]


func _dealer_pos(base: float) -> Vector2:
	return Vector2(roundf(base + sin(tp * 0.25 + base) * 18.0), 110.0)


func _dealer(p: Vector2) -> void:
	var facing = 3 if cos(tp * 0.25 + p.x) > 0 else 2
	person({"kind": "cyborg", "shirt": "#2a2238", "skin": "#c68642", "hair": "#141418", "face": facing, "moving": true, "walk": tp * 0.6}, p.x, p.y)
	R(p.x - 3, p.y - 15, 6, 2, C("#2a2238"))  # hood
	if fmod(tp * 0.4 + p.x * 0.01, 5.0) < 2.2:
		var msg = "SPACE E FOR TONIGHT'S RAVE?"
		R(p.x - 30, p.y - 27, 60, 7, C("#05060c")); R(p.x - 30, p.y - 27, 60, T, C("#c6ff4f"))
		text(p.x, p.y - 22, msg, 3, C("#c6ff4f"), true, 58)


## Is a dealer at (or near) world x? Returns their position or null.
func dealer_at(wx: float, py: float):
	if district != "wallen" or not (Game.dayf() > 0.6 or Game.party != null):
		return null
	for dx in DEALERS:
		var dp = _dealer_pos(dx)
		if absf(dp.x - wx) < 9 and py > dp.y - 20 and py < dp.y + 4:
			return dp
	return null


func _races_front(night: bool) -> void:
	var x = 1580.0
	var w = 116.0
	var D = RACEDOOR
	var a = load_art("res://art/buildings/races_front.png")
	if a:
		art_at(a, x, 100, w)
		signs.append([x + w / 2, 46, C("#c6ff4f")])
		return
	# grandstand roof and floodlights peeking over the wall
	R(x + 4, 22, w - 8, 10, C("#2a2a3a")); R(x + 2, 20, w - 4, 3, C("#3a3a4a"))
	for k in range(0, int(w - 12), 5):
		R(x + 8 + k, 26 + (k / 5) % 2, 3, 3, C(["#ff4fd8", "#4ff3ff", "#c6ff4f", "#ffb24f", "#e8e4dc"][(k / 5) % 5]))
	for fx in [x + 10, x + w - 12]:
		R(fx, 2, 2, 20, C("#3a3a44")); R(fx - 4, 0, 10, 4, C("#ffe9a8") if night else C("#c8c8b0"))
		if night:
			glow2(fx + 1, 3, 26, C("#ffe9a8"), 0.25)
	# green wall with a white fence and a big neon sign
	R(x, 32, w, 68, C("#1e4a2e")); R(x, 32, w, 1, C("#e8e4dc"))
	for k in range(0, int(w), 8):
		R(x + k, 88, 1, 12, C("#e8e4dc"))
	R(x, 88, w, 1, C("#e8e4dc")); R(x, 93, w, 1, C("#e8e4dc"))
	R(x + 8, 38, w - 16, 18, C("#05060c")); R(x + 8, 38, w - 16, T, C("#c6ff4f")); R(x + 8, 56 - T, w - 16, T, C("#c6ff4f"))
	text(x + w / 2, 49, "TULIP TURF", 7, C("#e8ffd0") if int(tp * 1.3) % 7 else C("#c6ff4f"), true, w - 22, C("#c6ff4f"))
	text(x + w / 2, 55, "ROBO-RACING", 3, C("#ffd27a"))
	# a little neon horse that gallops on the sign
	var fr = int(tp * 6) % 2
	var hx = x + 16
	var hy = 72
	var hc = C("#ff4fd8")
	R(hx, hy - 5, 10, 3, hc); R(hx + 8, hy - 8, 3, 3, hc); R(hx + 10, hy - 8, 2, 2, hc); R(hx - 2, hy - 6, 2, 1, hc)
	R(hx + (0 if fr else 1), hy - 2, 1, 3, hc); R(hx + (8 if fr else 9), hy - 2, 1, 3, hc)
	R(hx + w - 44, hy - 5, 10, 3, C("#4ff3ff")); R(hx + w - 44 - 2, hy - 8, 3, 3, C("#4ff3ff")); R(hx + w - 46, hy - 8, 2, 2, C("#4ff3ff"))
	R(hx + w - 43 + (0 if fr else 1), hy - 2, 1, 3, C("#4ff3ff")); R(hx + w - 36 + (0 if fr else 1), hy - 2, 1, 3, C("#4ff3ff"))
	# a bed of tulips along the fence
	for k in range(0, int(w) - 4, 5):
		if absf(x + 2 + k - D) < 15:
			continue
		var tc = C(["#ff4a6a", "#ffd24f", "#ff4fd8", "#ff8a3d"][(k / 5) % 4])
		R(x + 2 + k, 97, 1, 3, C("#3a8a4a")); R(x + 1 + k, 95, 3, 2, tc); R(x + 2 + k, 94, 1, 1, tc)
	# the gate
	R(D - 12, 62, 24, 38, C("#141a14")); R(D - 11, 64, 22, 36, C("#2a3a2a"))
	for k in range(0, 22, 3):
		R(D - 11 + k, 64, 1, 36, C("#7a8a7a"))
	R(D - 13, 60, 26, 3, C("#c6ff4f")); text(D, 59, "TICKETS", 3, C("#c6ff4f"))
	signs.append([x + w / 2, 46, C("#c6ff4f")]); signs.append([D, 62, C("#c6ff4f")])


## A damaged car smokes from under the bonnet: a wisp at 40%, a plume when it's nearly dead.
func car_smoke(x: float, y: float) -> void:
	var dmg = float(Game.s.get("car_dmg", 0.0))
	if dmg < 40.0:
		return
	var n = 2 if dmg < 75.0 else 4
	for k in n:
		var q = fmod(tp * 0.7 + k / float(n), 1.0)
		var c = Color(0.25, 0.25, 0.28, 0.6 * (1.0 - q)) if dmg >= 75.0 else Color(0.8, 0.8, 0.85, 0.45 * (1.0 - q))
		draw_circle(Vector2(x + 9 + sin(q * 5.0 + k) * 2.0, y - 7 - q * 14.0), 1.0 + q * 2.0, c)


## You honked: a car right ahead may honk back, and people nearby flinch.
func honked(p: Vector2) -> void:
	for c in cars:
		if absf(c.y - p.y) < 3.0 and (c.x - p.x) * c.d > 0 and absf(c.x - p.x) < 70 and randf() < 0.4:
			c.honk = 0.0
			get_tree().create_timer(0.45).timeout.connect(func(): Sfx.play("honk", -4, 0.85))
			break
	for w in walkers:
		if absf(w.x - p.x) < 40:
			w.startle = 0.6


## A marked parking bay outside the club, with a blue P sign on a pole.
func _parking_bay() -> void:
	var x = CLUB_BAY
	for k in 2:
		R(x - 15 + k * 30, 117, 1, 8, Color(1, 1, 1, 0.55))
	R(x - 15, 117, 31, 1, Color(1, 1, 1, 0.45))
	R(x + 18, 96, 1, 18, C("#9aa6b8"))
	R(x + 14, 89, 9, 9, C("#1e5ad8")); R(x + 14, 89, 9, 1, C("#e8e4dc")); R(x + 14, 97, 9, 1, C("#e8e4dc"))
	text(x + 18.5, 96.5, "P", 6, C("#ffffff"), true)


## The Don's crew hanging around outside the Huis van Geluk: the boss, a goon and the slick one
## with the cigar, from the townsfolk sheet (9, 11, 12).
## The casino's door muscle: one big bouncer, pistol held across his chest where everyone can see it.
func _mob(x: float, y: float) -> void:
	mafioso("bouncer", x, y, 1)


func _cart() -> void:
	var x = 118.0
	if obj("cart", Rect2(x, 82, 24, 31)):
		person({"kind": "human", "spr": 1, "pp": 6}, x + 30, 108)
		return
	R(x, 100, 24, 12, C("#c8d0dc")); R(x + 2, 103, 20, 5, C("#ffb24f")); R(x + 2, 112, 2, 1, C("#222")); R(x + 20, 112, 2, 1, C("#222"))
	R(x + 11, 84, 1, 16, C("#888"))
	for k in 11:
		R(x + 1 + k * 2, 82, 2, 3, C("#ff4fd8") if k % 2 else C("#e8f4ff"))
	person({"kind": "human", "spr": 1, "pp": 6}, x + 30, 108)


func _bench() -> void:
	spr("benchO", 399, 99)

func _board() -> void:
	var x = 496.0
	if obj("notice_board", Rect2(x, 82, 19, 30)):
		return
	R(x + 2, 96, 1, 16, C("#2a2a32")); R(x + 16, 96, 1, 16, C("#2a2a32")); R(x, 82, 19, 14, C("#3a4458")); R(x + 1, 83, 17, 12, C("#e8dcc0"))
	for q in [["#ff4fd8", 2, 84], ["#4ff3ff", 9, 85], ["#c6ff4f", 3, 90], ["#ffb24f", 11, 90]]:
		R(x + q[1], q[2], 5, 4, C(q[0]))


func _vend(i: int) -> void:
	var x = float(Game.VENDS[i][0])
	spr(["vend1", "vend2", "vend3", "vend4", "vend2", "vend1"][i], x, 81)
	if Game.s.vends.has(str(i)):
		R(x + 3, 78, 8, 3, C("#05060c")); R(x + 3, 78, 8, T, C("#ff4fd8")); Rf(x + 4, 79, 6, 1, C("#ff4fd8") if int(tp * 2 + i) % 3 else C("#ffd1f4"))
		if Game.vend_stock(i) <= 0:
			# sold out: a blinking red EMPTY plate
			if int(tp * 2.0) % 2 == 0:
				R(x - 1, 72, 16, 5, C("#2a0a0a")); text(x + 7, 76, "EMPTY", 2, C("#ff4a4a"))
		elif fmod(tp * 0.7 + i * 0.37, 3.0) < 0.4:
			text(x + 7, 76 - fmod(tp * 0.7 + i * 0.37, 3.0) * 8, "€", 5, C("#ffe24f"))

func _rom_npc(c: Dictionary) -> void:
	var dx = cos(tp * 0.25 + c.x) * 6
	var x = c.x + sin(tp * 0.25 + c.x) * 6
	var o = c.look.duplicate()
	o.moving = absf(dx) > 3
	o.walk = tp
	o.face = 3 if dx > 0 else 2
	if o.kind == "robot":
		o.shell = o.get("shell", "#e8e4dc")
	person(o, x, c.y)
	var r = Game.s.rom.get(c.id, {})
	var a = float(r.get("a", 0))
	if a >= 55:
		text(x, c.y - 21, "♥", 7, C("#ff4fd8"))
	elif fmod(tp * 0.8 + c.x, 4.0) < 0.6:
		text(x, c.y - 21, "?", 7, C("#ffe24f"))


func _lane(b: Dictionary) -> void:
	var x = roundf(b.x)
	if b.crash:
		R(x - 5, 131, 4, 2, C("#1a1a1a")); R(x + 2, 130, 3, 3, C("#1a1a1a")); R(x - 3, 129, 6, 1, C("#444"))
		if b.ct < 3.2:
			person({"kind": "human", "spr": b.spr, "pp": b.get("pp", 0)}, b.rx, b.ry)
			if b.ry >= 121:
				for i in 3:
					text(b.rx + cos(tp * 5 + i * 2.1) * 4, b.ry - 18 + sin(tp * 5 + i * 2.1) * 1.5, "*", 5, C("#ffe24f"))
		return
	if b.skate:
		var sf = 1 if b.d > 0 else -1
		_skateboard(x, 132, b.c)
		var push = fmod(tp * 1.4 + b.x * 0.05, 1.0) < 0.3
		person({"kind": "human", "spr": b.spr, "pp": b.get("pp", 0), "face": 3 if b.d > 0 else 2, "moving": push, "walk": tp}, x, 130 - (0 if push else 1))
		if push:
			R(x - sf * 4, 131, 2, 1, C("#222"))
	else:
		var f = 1 if b.d > 0 else -1
		_vehicle("bike", x, 132, f, true, b.c)
		var bob = roundf(absf(sin(tp * 9 + b.x * 0.1)) * 0.6)
		person({"kind": "human", "spr": b.spr, "pp": b.get("pp", 0), "face": 3 if f > 0 else 2}, x - f, 127 - bob)
		R(x + 3 * f - (1 if f < 0 else 0), 120 - bob, 2, 1, C("#9aa6b8"))


## An internet cafe: a glowing sign and rows of old CRT monitors in the window, people hunched
## over keyboards, screens flickering between green text and game colours.
func _internet_cafe(x: float, w: float, night: bool) -> void:
	R(x + 2, 72, w - 4, 9, C("#06101e")); Rf(x + 2, 72, w - 4, T, C("#4ff3ff")); Rf(x + 2, 81 - T, w - 4, T, C("#4ff3ff"))
	text(x + w / 2, 78.5, "INTERNET CAFE", 3, C("#c8f8ff"), true, w - 6, C("#4ff3ff"))
	signs.append([x + w / 2, 76, C("#4ff3ff")])
	R(x + 4, 86, w - 16, 13, C("#0c1424") if night else C("#1a2a3a"))
	var n = int((w - 18) / 7)
	for k in n:
		var mx = x + 5 + k * 7
		var flick = int(tp * 3.0 + k * 1.7) % 7
		var sc = [C("#3aff6a"), C("#4f8aff"), C("#ff4fd8"), C("#3aff6a"), C("#ffd27a"), C("#3aff6a"), C("#4ff3ff")][flick]
		R(mx, 89, 6, 5, C("#c8c4b4")); R(mx + 1, 90, 4, 3, sc.darkened(0.3))
		R(mx + 1, 90 + (int(tp * 6 + k) % 3), 3, T, sc)
		R(mx + 2, 94, 2, 1, C("#8a8678"))
		glow(mx + 3, 91, 6, sc, 0.25)
		# someone hunched over the keyboard in front of every other screen
		if k % 2 == 0:
			R(mx + 1, 95, 4, 4, C("#1a1a24")); R(mx + 2, 93, 2, 2, C("#2a2a34"))
	R(x + 4, 98, w - 16, 1, C("#3a3a48"))


## A skateboard: coloured deck, grip tape and glowing wheels.
func _skateboard(x: float, y: float, col := "") -> void:
	x = roundf(x); y = roundf(y)
	if obj("skateboard", Rect2(x - 6, y - 2, 12, 3)):
		return
	var c = C(col) if col != "" else C("#ff4fd8")
	Rf(x - 6, y + 1, 12, T, Color(0, 0, 0, 0.35))
	R(x - 5, y - 1, 10, 1, c); R(x - 6, y - 2, 1, 1, c); R(x + 5, y - 2, 1, 1, c); Rf(x - 4, y - 1, 8, T, C("#222"))
	R(x - 4, y, 2, 1, C("#4ff3ff")); R(x + 2, y, 2, 1, C("#4ff3ff"))


func _vehicle(k: String, x: float, y: float, f: int, mv: bool, col := "") -> void:
	if k == "skate":
		_skateboard(x, y - 1)
		return
	x = roundf(x); y = roundf(y)
	if obj(k, Rect2(x - 8, y - 11, 16, 11), f < 0):
		return
	Rf(x - 8, y - T, 16, 1 + T, Color(0, 0, 0, 0.35))
	for dx in [-5, 5]:
		draw_arc(Vector2(x + dx * f, y - 3), 2.6, 0, TAU, 12, C("#111"), 1.0)
		var a = tp * 10.0 * f if mv else 0.0
		for sp in 2:
			var q = a + sp * PI / 2
			draw_line(Vector2(x + dx * f + cos(q) * 2.0, y - 3 + sin(q) * 2.0), Vector2(x + dx * f - cos(q) * 2.0, y - 3 - sin(q) * 2.0), C("#9aa6b8"), T)
	if k == "bike":
		var c = C(col) if col != "" else C("#c83a3a")
		draw_line(Vector2(x - 5 * f, y - 3), Vector2(x - f, y - 8), c, 0.7)
		draw_line(Vector2(x - f, y - 8), Vector2(x + 4 * f, y - 8), c, 0.7)
		draw_line(Vector2(x + 4 * f, y - 8), Vector2(x + 5 * f, y - 3), c, 0.7)
		draw_line(Vector2(x - f, y - 8), Vector2(x, y - 3), c, 0.7)
		R(x - 3 * f - (2 if f < 0 else 0), y - 9, 3, 1, C("#111"))
	else:
		R(x - 5, y - 9, 11, 4, C("#22222e")); R(x - 1, y - 11, 5, 3, C("#ff4fd8")); R(x - 6, y - 10, 5, 1, C("#111"))
		Rf(x - 6, y - 2, 12, T, Color(0.31, 0.95, 1, 0.9))
		if mv:
			for i in 3:
				var t = fmod(tp * 3 + i / 3.0, 1.0)
				draw_circle(Vector2(x - f * (9 + t * 8), y - 5 - t * 2), 1 + t * 2, Color(0.8, 0.8, 0.85, 0.4 * (1 - t)))


func _houseboat(x: float, night: bool) -> void:
	x = roundf(x)
	# the boat faces the way you last steered it: drawn mirrored around its middle when heading left
	if pl.drive:
		if pl.face == 2:
			Game.s.hb_left = true
		elif pl.face == 3:
			Game.s.hb_left = false
	var left = bool(Game.s.get("hb_left", false))
	var base = Vector2(2.0 * x - cam_x, 0) if left else Vector2(-cam_x, 0)
	var flip = Vector2(-1, 1) if left else Vector2.ONE
	draw_set_transform(base, 0, flip)
	R(x - 34, 137, 64, 7, C("#1c2a4a")); R(x + 30, 137, 3, 5, C("#1c2a4a")); R(x - 34, 137, 69, 1, C("#ff4fd8"))
	R(x - 30, 127, 38, 10, C("#2a3446")); R(x - 32, 126, 42, 1, C("#9aa6b8"))
	for k in 4:
		R(x - 27 + k * 8, 130, 5, 4, C("#ffd27a") if night else C("#7fa8c0"))
	R(x + 3, 129, 4, 8, C("#ff4fd8"))
	R(x + 9, 136, 24, 1, C("#5a4028"))
	draw_set_transform(Vector2(-cam_x, 0))
	if pl.drive:
		# the skipper stands behind the helm, facing the bow
		shopkeeper((2.0 * x - (pl.pos.x - 2)) if left else pl.pos.x - 2, 137, 2 if left else 3, false, 0)
	draw_set_transform(base, 0, flip)
	R(x + 8, 133, 26, 4, C("#1c2a4a")); Rf(x + 8, 133, 26, T * 3, C("#9aa6b8"))
	# the helm: a brass post at the bow with the wheel seen side-on, at hand height in front of you
	var hx = x + 30.0
	R(hx, 131, 1, 3, C("#9aa6b8")); R(hx - 1, 133, 3, 1, C("#5a6478"))
	Rf(hx - 1, 128.5, 1, 1, C("#ffe9a8"))
	var a = tp * 4 if pl.drive and pl.moving else 0.0
	var wheel_x = (2.0 * x - (hx - 0.5)) if left else hx - 0.5
	draw_set_transform(Vector2(wheel_x - cam_x, 129), 0, Vector2(0.45, 1.0))
	draw_arc(Vector2.ZERO, 2.8, 0, TAU, 14, C("#c8a040"), 1.0)
	for k in 6:
		var q = a + k * PI / 3
		draw_line(Vector2.ZERO, Vector2(cos(q) * 3.6, sin(q) * 3.6), C("#e0b850"), 0.8)
	draw_set_transform(Vector2(-cam_x, 0))
	# the name on the hull always reads the right way round
	text(x - 12 if not left else x + 12, 142, "GROOVE II", 3, C("#ffd1f4"))
	if night:
		glow(x - 12 if not left else x + 12, 132, 22, C("#ffd27a"), 0.3)


func _fishing() -> void:
	var f = fishing
	var dir = -1 if f.bx < pl.pos.x else 1
	var hx = pl.pos.x + dir * 5
	var hy = pl.pos.y - 12
	var by = 140.0 + (roundf(absf(sin(tp * 20))) if f.st == "bite" else 0.0)
	draw_line(Vector2(pl.pos.x + dir * 2, pl.pos.y - 6), Vector2(hx, hy), C("#7a4a22"), 0.6)
	draw_line(Vector2(hx, hy), Vector2(f.bx, by), Color(0.9, 0.9, 0.94, 0.75), T)
	if f.st == "bite":
		draw_circle(Vector2(f.bx + cos(tp * 5) * 3, 141.5), 1.6, Color(0.04, 0.08, 0.12, 0.55))
		text(f.bx, by - 4, "!", 8, C("#ffe24f"))
	if f.st == "reel":
		# the bobber is dragged under and thrashes; bars show the catch and the line tension
		var th = sin(tp * 18.0) * (1.0 + f.tension * 2.0)
		draw_circle(Vector2(f.bx + th, 141.0), 2.0, Color(0.8, 0.92, 1.0, 0.5))
		var bx = pl.pos.x - 12
		var top = pl.pos.y - 34
		R(bx - 1, top - 1, 26, 10, Color(0.02, 0.03, 0.08, 0.8))
		R(bx, top, 24, 3, C("#1a2238")); R(bx, top, 24.0 * clampf(f.prog, 0, 1), 3, C("#4ff3ff"))
		var tc = C("#5dff9a").lerp(C("#ff3a3a"), clampf(f.tension, 0, 1))
		R(bx, top + 5, 24, 3, C("#1a2238")); R(bx, top + 5, 24.0 * clampf(f.tension, 0, 1), 3, tc)
		if f.tension > 0.75 and int(tp * 8) % 2 == 0:
			text(pl.pos.x, top - 3, "EASY!", 4, C("#ff5a6a"))
		else:
			text(pl.pos.x, top - 3, "CLICK!", 4, C("#ffe24f"))
		R(f.bx - 1, 141, 2, 1, C("#ff3a3a"))
		return
	R(f.bx - 1, by - 1, 2, 1, C("#ff3a3a")); R(f.bx - 1, by, 2, 1, C("#ffffff"))


func _fish_anim() -> void:
	var a = fish_anim
	var t = (tp - a.t0) / 1.1
	if t >= 1:
		floats.append({"x": a.x1, "y": a.y1 - 2, "t": ("+" + str(int(a.v))) if a.v > 0 else "0", "life": 1.6})
		fish_anim = null
		return
	if t < 0.35:
		for i in 8:
			var q = t / 0.35
			var ang = -PI * (i + 0.5) / 8
			Rf(a.x0 + cos(ang) * q * 7, 140 + sin(ang) * q * 8 + q * q * 6, T * 2, T * 2, Color(0.8, 0.92, 1, 1 - q))
	var x = a.x0 + (a.x1 - a.x0) * t
	var y = 140 + (a.y1 - 140) * t - sin(PI * t) * 12
	var d = 1 if a.x1 > a.x0 else -1
	var c = C(a.c)
	draw_colored_polygon(PackedVector2Array([Vector2(x - d * 2.4, y), Vector2(x - d * 4, y - 1.6), Vector2(x - d * 4, y + 1.6)]), c)
	draw_circle(Vector2(x, y), 1.7, c)
	Rf(x + d * 1.2, y - 0.6, T, T, Color.BLACK)


# ---------- distant 2070s skyline with hover-cars (parallax) ----------
func _skyline(f: float, night: bool) -> void:
	var dusk = f > 0.6
	var base = C("#141a30") if night else (C("#5a5a8a") if dusk else C("#9aaccc"))
	var far = base.lerp(sky(f), 0.45)
	for layer in 2:
		var k = 0.12 if layer == 0 else 0.3
		var col = far if layer == 0 else base
		for i in 16:
			var w = 12.0 + (i * 13 + layer * 5) % 14
			var x = fposmod(i * 37.0 + layer * 19 - cam_x * k, 600.0) - 80
			var top = (14.0 if layer == 0 else 4.0) + (i * 17 + layer * 11) % 26
			R(x, top, w, 100 - top, col)
			if i % 3 == 0:
				R(x + w / 2 - 1, top - 6, 2, 6, col); R(x + w / 2, top - 10, 1, 4, col)
				if int(tp * 1.5 + i) % 2 == 0:
					R(x + w / 2, top - 11, 1, 1, C("#ff3a3a"))
			if night or dusk:
				for wy in range(int(top) + 3, 60, 4):
					for wx in range(int(x) + 2, int(x + w) - 2, 3):
						if (wx * 7 + wy * 3 + i) % 5 == 0:
							R(wx, wy, 1, 1, Color(1, 0.85, 0.5, 0.7) if (wx + wy) % 3 else Color(0.3, 0.95, 1, 0.7))
			elif layer == 1 and i % 4 == 1:
				R(x + 1, top + 4, w - 2, 1, Color(1, 1, 1, 0.25))
	for i in 5:
		var d = 1 if i % 2 == 0 else -1
		var sp = 18.0 + i * 7
		var x2 = fposmod(tp * sp * d + i * 131.0, 420.0) - 80
		var y2 = 8.0 + i * 5 + sin(tp * 1.3 + i) * 1.5
		var c2 = [C("#ff4fd8"), C("#4ff3ff"), C("#ffb24f"), C("#c6ff4f"), C("#e8f4ff")][i]
		for t in 6:
			Rf(x2 - d * (4 + t * 2), y2 + 1, 2, T, Color(c2.r, c2.g, c2.b, 0.3 * (1 - t / 6.0)))
		R(x2 - 3, y2, 6, 2, C("#2a3446")); R(x2 - 2, y2 - 1, 4, 1, C("#3a4458")); R(x2 + (2 if d > 0 else -3), y2, 1, 1, C("#ffe9a8")); Rf(x2 - 3, y2 + 2, 6, T, c2)


# ---------- real lights (see lighting.gd) ----------
func lights() -> Array:
	var f: float = 0.93 if Game.party != null else Game.dayf()
	var night = clampf((f - 0.6) / 0.35, 0, 1)
	var L = []
	for x in LAMPS:
		if absf(x - cam_x - VW / 2.0) < VW / 2.0 + 42.0:
			L.append([x, 84, 40, C("#ffe9a8"), 0.95 * night])
	for sg in signs:
		if absf(sg[0] - cam_x - VW / 2.0) < VW / 2.0 + 42.0:
			L.append([sg[0], sg[1], 26, sg[2], 0.35 + 0.45 * night])
	if district == "canal":
		L.append([299, 50, 46, C("#ff4fd8") if Game.up("neon") > 0 else C("#4ff3ff"), 0.45 + 0.4 * night])
		if cam_x < 0:
			L.append([FOUNTAIN_X, 72, 26, C("#4ff3ff"), 0.55 * night])
		L.append([284, 82, 34, C("#ff4fd8") if Game.party != null else C("#ffc878"), 0.3 + 0.5 * night])
	if Game.up("hboat") > 0 and district == "canal":
		L.append([Game.s.hbx - 12, 132, 26, C("#ffd27a"), 0.6 * night])
	if pl.ride == "moto" and pl.scene == "out":
		L.append([pl.pos.x + (-14 if pl.face == 2 else 14), pl.pos.y - 6, 22, C("#ffe9a8"), 0.8])
	return L


func ambient() -> Color:
	var f: float = 0.93 if Game.party != null else Game.dayf()
	var night = clampf((f - 0.6) / 0.35, 0, 1)
	var c = Color(1, 1, 1).lerp(Color(0.62, 0.62, 0.84), night)
	return c * (0.9 if rainy() else 1.0)



func _birds(night: bool) -> void:
	var c = C("#1a1a2a") if not night else C("#2a2a44")
	for b in birds:
		for i in b.fl.size():
			var o: Vector2 = b.fl[i]
			var x = roundf(b.x + o.x)
			var y = roundf(b.y + o.y)
			var up = int(tp * 7 + i * 1.7 + b.ph) % 2 == 0
			R(x, y, 1, 1, c)
			if up:
				R(x - 2, y - 1, 2, 1, c); R(x + 1, y - 1, 2, 1, c)
			else:
				R(x - 2, y + 1, 2, 1, c); R(x + 1, y + 1, 2, 1, c); R(x - 1, y, 1, 1, c); R(x + 1, y, 1, 1, c)


# ---------- the other districts ----------
func _lit(hsh: int) -> bool:
	var fday: float = 0.93 if Game.party != null else Game.dayf()
	return float(posmod(hsh * 7919, 100)) / 100.0 < clampf((fday - 0.6) / 0.15, 0.0, 1.0) * 0.85


## Museumplein mansions: tall stone-and-brick fronts with white cornices and big sash windows.
func _grand_house(h: Dictionary, night: bool) -> void:
	var x: float = h.x
	var w: float = h.w
	var i = int(h.i)
	var top = 4.0 + (i * 7) % 10
	var c = C(["#b8a888", "#8a4a36", "#c8bca0", "#6a3a2e", "#a89a7a"][i % 5])
	var trim = C("#efe8d8")
	R(x, top, w, 100 - top, c); Rf(x + w - 1, top, 1, 100 - top, Color(0, 0, 0, 0.25))
	R(x - 1, top, w + 2, 2, trim); R(x, top + 2, w, 1, Color(0, 0, 0, 0.2))
	if i % 2 == 0:
		R(x + w / 2 - 6, top - 5, 12, 5, c); R(x + w / 2 - 6, top - 5, 12, 1, trim)
	for wy in range(int(top) + 6, 80, 15):
		R(x, wy + 12, w, 1, trim)
		for k in maxi(1, int((w - 4) / 11)):
			var wx = x + 4 + k * 11
			var hsh = int(wx) * 3 + wy + i
			R(wx - 1, wy - 1, 7, 12, trim)
			R(wx, wy, 5, 10, (C("#ffd9a0") if hsh % 4 else C("#fff0d0")) if _lit(hsh) else C("#5a7a98"))
			R(wx, wy + 5, 5, 1, trim)
	# a stoop with railings up to a tall door
	R(x + w - 12, 82, 8, 18, C("#2a1e1a")); R(x + w - 13, 81, 10, 1, trim)
	R(x + w - 15, 97, 14, 3, C("#9a948a")); R(x + w - 16, 94, 1, 6, C("#1a1a1a")); R(x + w - 2, 94, 1, 6, C("#1a1a1a"))
	if i % 3 == 0:
		R(x + 3, 84, w - 20, 9, C("#1a2a3a")); text(x + (w - 14) / 2.0, 90, ["GALERIE", "ANTIQUES", "CAFE", "BOOKS"][i % 4], 3, C("#ffe9a8"), true, w - 22)
		if night:
			signs.append([x + (w - 14) / 2.0, 88, C("#ffd27a")])


## Edge of town: low brick lofts and workshops, roller shutters, wires overhead.
func _brick_house(h: Dictionary, night: bool) -> void:
	var x: float = h.x
	var w: float = h.w
	var i = int(h.i)
	var top = 34.0 + (i * 11) % 20
	var c = C(["#6a3226", "#4a2a24", "#5a3a2e", "#3a3236"][i % 4])
	R(x, top, w, 100 - top, c); Rf(x + w - 1, top, 1, 100 - top, Color(0, 0, 0, 0.3)); R(x, top, w, 2, C("#2a1a18"))
	for by in range(int(top) + 4, 100, 4):
		for bx in range(int(x) + (0 if (by / 4) % 2 else 3), int(x + w), 7):
			R(bx, by, 1, 1, Color(0, 0, 0, 0.18))
	for k in maxi(1, int((w - 4) / 12)):
		var wx = x + 4 + k * 12
		var hsh = int(wx) + i * 13
		R(wx - 1, top + 7, 9, 8, C("#1a1a1e")); R(wx, top + 8, 7, 6, C("#ffb86a") if _lit(hsh) else C("#4a5a6a"))
		R(wx + 3, top + 8, 1, 6, C("#1a1a1e"))
	R(x + 3, 80, w - 6, 20, C("#3a3a42"))
	for sy in range(81, 100, 2):
		R(x + 3, sy, w - 6, 1, C("#2a2a32"))
	if i % 3 == 1:
		text(x + w / 2, 77, ["AUTO", "PARTS", "PRINT", "BIKES"][i % 4], 3, C("#ffd24f"), true, w - 4)
	R(x, top + 2, w, T, Color(0, 0, 0, 0.4))


## The Van Gogh Museum on Museumplein: a pale stone wing with a curved glass hall and the
## sunflower banner. Its front door is a spot.
func _museum_front(night: bool) -> void:
	var x = 860.0
	var w = 150.0
	R(x, 22, w, 78, C("#c8c4bc")); R(x, 22, w, 2, C("#e8e4dc")); Rf(x + w - 1, 22, 1, 78, Color(0, 0, 0, 0.25))
	for k in 6:
		R(x + 6 + k * 13, 30, 7, 40, C("#a8a49c"))
	# the curved glass hall
	for r in 24:
		var hw = int(sqrt(float(24 * 24 - r * r)) * 1.8)
		R(x + 112 - hw / 2.0 + 10, 76 - r, hw, 1, C("#2a4a6a") if not night else C("#ffd9a0"))
	Rf(x + 92, 56, 52, T, Color(1, 1, 1, 0.5))
	# banner with a sunflower
	R(x + 18, 26, 30, 44, C("#ffd24f")); R(x + 18, 26, 30, 2, C("#c8901a"))
	_pcirc(x + 33, 40, 7, C("#e89a1a")); _pcirc(x + 33, 40, 3, C("#5a3410"))
	R(x + 32, 47, 2, 14, C("#3a7a2a")); R(x + 28, 52, 4, 2, C("#3a7a2a"))
	text(x + 33, 66, "VINCENT", 3, C("#3a1a08"), true, 28)
	R(x + 56, 34, 50, 9, C("#1a1a20")); text(x + 81, 40.5, "VAN GOGH MUSEUM", 3, C("#ffd24f"), true, 48)
	# glass doors and a queue
	R(x + 62, 78, 26, 22, C("#1a2a3a")); R(x + 63, 79, 24, 20, Color(0.6, 0.85, 1.0, 0.35) if not night else Color(1.0, 0.85, 0.6, 0.5)); R(x + 75, 79, 1, 20, C("#1a2a3a"))
	R(x + 58, 99, 34, 1, C("#e8e4dc"))
	signs.append([x + 81, 40, C("#ffd24f")])
	signs.append([x + 33, 40, C("#ffb24f")])


## The queue outside the Van Gogh Museum (daytime): drawn on the pavement, so nobody is cut off.
func _vgm_queue() -> void:
	var x = 860.0
	for q in 5:
		var qx = x + 100 + q * 13
		var bob = 1.0 if fmod(tp * 0.4 + q * 1.3, 6.0) < 0.3 else 0.0
		if q == 2:
			robo(610 + q, qx, 106 - bob, -1)
		else:
			folk(600 + q * 7, qx, 106 - bob, -1)


## A market stall on Museumplein, Albert Cuyp style: canvas awning on poles, a trestle table
## of whatever this trader sells, a hand-lettered price board and the trader behind it.
func _stall(x: float, kind: String, night: bool) -> void:
	var i = int(x / 32.0)
	var cols = [["#c83a3a", "#f4efe4"], ["#2f6a4a", "#f4efe4"], ["#3a5a9a", "#f4efe4"], ["#e8a020", "#f4efe4"], ["#7a3a7a", "#f4efe4"]][i % 5]
	# the trader, then the poles, the awning and the table in front of them
	folk(i * 13 + 5, x + 2, 101, 1, false, false, {"S": "#e8e4dc", "J": "#2a4a7a"} if kind in ["herring", "cheese"] else {})
	R(x - 14, 76, 1, 34, C("#3a2a22")); R(x + 14, 76, 1, 34, C("#3a2a22"))
	for k in 8:
		R(x - 16 + k * 4, 71, 4, 5, C(cols[k % 2]))
		R(x - 16 + k * 4, 76, 4, 1, C(cols[k % 2]).darkened(0.25))
		Rf(x - 16 + k * 4 + 1, 77, 2, 1, C(cols[k % 2]))  # the scalloped edge
	R(x - 16, 78, 32, 1, Color(0, 0, 0, 0.25))
	R(x - 14, 99, 29, 3, C("#8a6034")); R(x - 14, 102, 29, 6, C("#5a3a1e"))  # trestle table with a cloth front
	R(x - 13, 108, 1, 4, C("#3a2a22")); R(x + 13, 108, 1, 4, C("#3a2a22"))
	match kind:
		"stroop":
			for k in 4:
				for h in 3:
					R(x - 12 + k * 6, 97 - h * 1.5, 5, 1.5, C("#c8862a") if h % 2 == 0 else C("#8a5a1a"))
			R(x + 7, 93, 6, 6, C("#2a2a30")); R(x + 8, 94, 4, 1, C("#c8862a"))  # the waffle iron
			for k in 3:
				var q = fmod(tp * 0.6 + k * 0.33, 1.0)
				draw_circle(Vector2(x + 10 + sin(q * 6.0 + k) * 1.5, 91 - q * 12.0), 0.8 + q * 1.4, Color(1, 1, 1, 0.35 * (1.0 - q)))
			_price(x, "STROOPWAFELS", "2,50")
		"tulips":
			for k in 6:
				R(x - 12 + k * 5, 96, 4, 4, C("#5a5a62"))
				for f in 3:
					var fc = C(["#ff3a5a", "#ffd24f", "#ff8a3d", "#ff4fd8", "#e8e4dc", "#b48cff"][(k + i) % 6])
					R(x - 12 + k * 5 + f, 93 - (f % 2), 1, 3, C("#3a8a3a")); R(x - 12 + k * 5 + f, 92 - (f % 2), 1, 1, fc)
			_price(x, "TULPEN", "5,-")
		"cheese":
			for k in 3:
				_dot(x - 9 + k * 8, 97, 3.4, C("#f0b830")); R(x - 12 + k * 8, 96, 7, 1, C("#c88a1a"))
			_dot(x - 5, 92, 3.0, C("#e8a020")); _dot(x + 3, 92, 3.0, C("#d84a2a"))  # the red one is Edam
			R(x + 6, 92, 3, 2, C("#fff0a0"))  # a tasting plate
			_price(x, "KAAS", "4,95")
		"records":
			for k in 5:
				cover(x - 12 + k * 5, 96, 4, ["rock", "jazz", "funk", "soul", "disco"][k], k + i, k)
			R(x - 13, 99, 27, 1, C("#3a2a22"))
			_price(x, "LP's", "3,-")
		"herring":
			R(x - 13, 96, 26, 3, C("#e8f0f8")); R(x - 13, 96, 26, 1, C("#c8d8e8"))  # the ice
			for k in 5:
				R(x - 12 + k * 5, 95, 4, 1, C("#9ab0c8")); R(x - 9 + k * 5, 95, 1, 1, C("#2a2a30"))
			text(x, 91, "VIS", 4, C("#2a5aa8"))
			_price(x, "HARING · KIBBELING", "3,50")
		"fruit":
			for k in 4:
				R(x - 12 + k * 6, 96, 5, 3, C("#8a6034"))
				for a in 3:
					_dot(x - 11 + k * 6 + a * 1.5, 95, 1.0, C(["#e83a2a", "#ffb030", "#8ac83a", "#ffe24f"][k]))
			_price(x, "FRUIT", "1,-")
		"clothes":
			R(x - 12, 87, 24, 1, C("#9aa0b0"))
			for k in 6:
				R(x - 11 + k * 4, 89, 3, 9, C(["#3a5a9a", "#c83a3a", "#e8e4dc", "#2a2a30", "#ff8a3d", "#7a3a7a"][(k + i) % 6]))
			_price(x, "VINTAGE", "10,-")
		"poffer":
			R(x - 12, 95, 16, 4, C("#2a2a30"))
			for k in 6:
				_dot(x - 10 + k * 2.5, 96, 0.9, C("#d8a050"))
			R(x + 6, 94, 6, 5, C("#f4f1e8")); R(x + 7, 93, 4, 1, C("#ffffff"))  # powdered sugar
			_price(x, "POFFERTJES", "4,-")
		"antiques":
			R(x - 11, 94, 6, 5, C("#2a2a30")); _dot(x - 8, 96, 1.5, C("#9ab0c8"))  # an old camera
			R(x - 2, 92, 2, 7, C("#c8a040")); R(x - 3, 92, 4, 1, C("#c8a040"))  # a brass candlestick
			R(x + 3, 95, 8, 4, C("#6a4a2a")); R(x + 4, 95, 6, 1, C("#c8a040"))  # a music box
			_price(x, "ANTIEK", "?")
		"bikes":
			draw_arc(Vector2(x - 6, 95), 3.5, 0, TAU, 12, C("#2a2a30"), 1.0); draw_arc(Vector2(x + 4, 95), 3.5, 0, TAU, 12, C("#2a2a30"), 1.0)
			R(x + 9, 92, 1, 7, C("#9aa0b0")); R(x + 8, 92, 3, 1, C("#9aa0b0"))
			_price(x, "FIETSONDERDELEN", "7,50")
	if night:
		R(x - 1, 79, 2, 2, C("#ffe9a8"))
		signs.append([x, 84, C("#ffe9a8")])


func _dot(cx: float, cy: float, r: float, col: Color) -> void:
	draw_circle(Vector2(cx, cy), r, col)


## The trader's chalkboard price sign leaning on the table.
func _price(x: float, what: String, price: String) -> void:
	R(x - 15, 103, 12, 8, C("#1a1a1e")); R(x - 15, 103, 12, 1, C("#8a6034"))
	text(x - 9, 106.5, what, 1, C("#f4f1e8"), true, 11.0)
	text(x - 9, 110, "€" + price, 2, C("#ffd24f"), true, 11.0)


## Strings of bulbs swagged between the stalls after dark.
func _market_lights() -> void:
	for row in [[620.0, 852.0], [1060.0, 1356.0]]:
		var x = row[0]
		while x < row[1]:
			for k in 8:
				var px = x + k * 4
				var sag = sin(k / 8.0 * PI) * 4.0
				Rf(px, 70 + sag, 1, 1, C(["#ffd27a", "#ff4fd8", "#4ff3ff", "#c6ff4f"][(k + int(x)) % 4]) if int(tp * 2 + k) % 5 else C("#5a4a3a"))
			x += 32.0


## A shopper browsing: either facing a stall or strolling past it.
func _shopper(sh: Array) -> void:
	var sway = sin(tp * 1.2 + sh[2]) * 0.6
	folk(int(sh[2]), sh[0] + sway, sh[1], -1 if sh[3] < 0 else 1, false, sh[3] == 0)


## A scrap trader's table at the edge of town: old decks, speaker cones, crates of records.
## Garage Pistons: a two-storey Dutch repair garage. A clad upper floor and painted block below,
## a roof sign, the open service bay with a car up on a two-post lift (the robot mechanic welding
## underneath), a second bay with its roller shutter down, the office with an OPEN sign, and
## tyres, oil drums and an air pump outside.
func _garage(night: bool) -> void:
	var x = 1454.0
	var w = 116.0
	# the building: corrugated cladding up top, painted concrete block below, a parapet on the flat roof
	R(x, 30, w, 70, C("#86868a"))
	R(x, 30, w, 22, C("#3a4a5c"))
	for cx in range(int(x), int(x + w), 3):
		R(cx, 30, 1, 22, C("#2e3c4c"))
	for by in range(54, 100, 4):
		R(x, by, w, T, C("#74747a"))
		var off = 0 if (by / 4) % 2 == 0 else 4
		for bx in range(int(x) + off, int(x + w), 8):
			Rf(bx, by, T, 4, C("#74747a"))
	R(x - 1, 27, w + 2, 3, C("#4a4a52")); R(x - 1, 27, w + 2, T, C("#6a6a72"))
	# upstairs windows (the parts store), one lit at night
	for k in 3:
		var wx = x + 54 + k * 18
		R(wx, 34, 12, 9, C("#1a1e26")); R(wx + 1, 35, 10, 7, (C("#ffd27a") if k == 1 else C("#2a3446")) if night else C("#8aa8c8"))
		R(wx + 6, 35, T, 7, C("#1a1e26"))
	# the roof sign: a piston in a gear, and the name
	var sx = x + 8
	R(sx, 10, 44, 17, C("#14141c")); R(sx, 10, 44, 1, C("#ff8a3d")); R(sx, 26, 44, 1, C("#ff8a3d"))
	R(sx + 10, 27, 1, 3, C("#3a3a42")); R(sx + 34, 27, 1, 3, C("#3a3a42"))
	draw_arc(Vector2(sx + 7, 18), 4.5, 0, TAU, 14, C("#c8d0dc"), 1.0)
	for g in 6:
		var ga = g * TAU / 6.0 + tp * 0.4
		Rf(sx + 7 + cos(ga) * 5.5 - 0.5, 18 + sin(ga) * 5.5 - 0.5, 1, 1, C("#c8d0dc"))
	R(sx + 6, 15, 2, 4, C("#ff8a3d")); R(sx + 5, 14, 4, 1, C("#ff8a3d"))
	text(sx + 28, 17.5, "GARAGE", 4, C("#e8e4dc"), true, 28)
	text(sx + 28, 23.5, "PISTONS", 4, C("#ff8a3d"), true, 28, C("#ff5a1a") if night else null)
	# the fascia over the bays
	R(x + 2, 46, 86, 6, C("#1a2a5a")); text(x + 45, 50.5, "APK · BANDEN · REPARATIE · ROBO-SERVICE 24/7", 2, C("#ffd24f"), true, 82)
	# bay 1: open, with the lift, a car up on it, tools and the mechanic
	var b1 = x + 4
	R(b1, 54, 42, 46, C("#26262c"))
	R(b1, 54, 42, 4, C("#5a5a62")); R(b1, 57, 42, T, C("#3a3a42"))  # the rolled-up shutter's housing
	var lit = 1.0 if night else 0.75
	for tk in 2:
		Rf(b1 + 6 + tk * 18, 59, 12, 1, Color(0.95, 1.0, 1.0, lit))
	draw_colored_polygon(PackedVector2Array([Vector2(b1 + 2, 60), Vector2(b1 + 40, 60), Vector2(b1 + 42, 100), Vector2(b1, 100)]), Color(0.85, 0.95, 1.0, 0.07 if night else 0.04))
	R(b1 + 3, 62, 15, 10, C("#5a4a3a"))  # the pegboard, with tools hung on it
	for tl in [[5, 63, 1, 6], [8, 63, 1, 5], [11, 64, 2, 1], [11, 66, 2, 1], [14, 63, 1, 7], [16, 64, 1, 4]]:
		R(b1 + tl[0], tl[1], tl[2], tl[3], C("#c8d0dc"))
	R(b1 + 32, 84, 8, 16, C("#c8102e")); R(b1 + 32, 84, 8, 1, C("#e84a5a"))  # the tool chest
	for dr in 4:
		R(b1 + 33, 87 + dr * 3, 6, T, C("#7a0a1a"))
	R(b1 + 22, 92, 6, 8, C("#4a5a3a")); draw_arc(Vector2(b1 + 25, 91), 3, PI, TAU, 6, C("#1a1a1e"), 1.0)  # a compressor and its hose
	# the two-post lift and a hatchback up on it, seen from the side
	for px in [b1 + 4, b1 + 38]:
		R(px, 64, 2, 36, C("#ffd24f")); R(px, 64, 2, 1, C("#c8a020"))
	R(b1 + 6, 74, 32, 1, C("#9aa0b0"))
	var car_y = 61.0
	R(b1 + 7, car_y + 4, 30, 6, C("#2a6ad8")); R(b1 + 12, car_y, 18, 5, C("#2a6ad8")); R(b1 + 13, car_y + 1, 7, 3, C("#9ac8e8")); R(b1 + 21, car_y + 1, 7, 3, C("#9ac8e8"))
	R(b1 + 7, car_y + 10, 30, 1, C("#14141a"))
	draw_circle(Vector2(b1 + 12, car_y + 11), 2.6, C("#141418")); draw_circle(Vector2(b1 + 12, car_y + 11), 1.0, C("#9aa0b0"))
	draw_circle(Vector2(b1 + 31, car_y + 11), 2.6, C("#141418")); draw_circle(Vector2(b1 + 31, car_y + 11), 1.0, C("#9aa0b0"))
	# the robot mechanic underneath, welding: sparks every few seconds
	var weld = fmod(tp, 3.0) < 1.2
	robo(808, b1 + 21, 99, 1, false, false, {"H": "#ff8a3d", "B": "#2a3a5a", "T": "#2a3a5a"})
	R(b1 + 26, 73, 1, 5, C("#9aa0b0"))  # the torch, reaching up to the exhaust
	if weld:
		Rf(b1 + 26, 72, 2, 1, C("#e8f4ff"))
		glow(b1 + 26, 72, 6, C("#9ad8ff"), 0.5)
		for k in 6:
			var q = fmod(tp * 3.0 + k * 0.37, 1.0)
			Rf(b1 + 26 + (k - 3) * q * 3.0, 72 + q * q * 16.0, 1, 1, C("#ffd24f") if k % 2 else C("#ff8a3d"))
	# hazard stripes on the door frame
	for side in [b1 - 2, b1 + 42]:
		for k in 12:
			R(side, 54 + k * 4, 2, 4, C("#ffd24f") if k % 2 == 0 else C("#1a1a1e"))
	# bay 2: roller shutter down, a little row of windows
	var b2 = x + 50
	R(b2, 54, 36, 46, C("#a0a0a6"))
	for ry in range(56, 100, 2):
		R(b2, ry, 36, T, C("#7a7a80"))
	for k in 4:
		R(b2 + 3 + k * 8, 72, 6, 3, C("#2a3446"))
	text(b2 + 18, 90, "BAY 2", 2, C("#4a4a52"))
	for side in [b2 - 2, b2 + 36]:
		for k in 12:
			R(side, 54 + k * 4, 2, 4, C("#ffd24f") if k % 2 == 0 else C("#1a1a1e"))
	# the office: glass door, a window with blinds and an OPEN sign, a little nameplate
	var of = x + 90
	R(of, 60, 24, 40, C("#5a5a62"))
	R(of + 2, 70, 10, 30, C("#1a1e26")); R(of + 3, 71, 8, 29, C("#4a6a8a") if not night else C("#ffe9a8").darkened(0.35)); R(of + 10, 84, 1, 3, C("#c8d0dc"))
	R(of + 13, 62, 10, 22, C("#1a1e26")); R(of + 14, 63, 8, 20, C("#8aa8c8") if not night else C("#ffe9a8").darkened(0.2))
	for bl in range(64, 82, 2):
		Rf(of + 14, bl, 8, T, Color(0.9, 0.9, 0.85, 0.45))
	var on = int(tp * 1.2) % 5 != 0
	R(of + 14, 74, 8, 4, C("#14141c")); text(of + 18, 77.3, "OPEN", 1, C("#ff3a5a") if on else C("#5a1a2a"), true, 7.0)
	R(of + 3, 64, 8, 4, C("#e8e4dc")); text(of + 7, 67, "KANTOOR", 1, C("#2a2a32"), true, 7.0)
	# outside: stacked tyres, a tyre rack, oil drums and the air pump
	for k in 5:
		R(x - 6, 96 - k * 4, 8, 4, C("#1a1a1e")); R(x - 4, 97 - k * 4, 4, 1, C("#3a3a42")); R(x - 6, 96 - k * 4, 8, T, C("#2a2a30"))
	for k in 2:
		R(x + 114 + k * 5, 90, 4, 10, C("#2a5aa8")); R(x + 114 + k * 5, 92, 4, 1, C("#1a3a78")); R(x + 114 + k * 5, 97, 4, 1, C("#1a3a78")); R(x + 114 + k * 5, 90, 4, T, C("#4a7ac8"))
	R(x + 88, 82, 3, 18, C("#c8102e")); R(x + 87, 82, 5, 4, C("#e8e4dc")); R(x + 88, 83, 3, 1, C("#2a2a32"))
	draw_arc(Vector2(x + 91, 92), 3, -PI * 0.5, PI * 0.5, 6, C("#1a1a1e"), 1.0)
	if night:
		glow(sx + 22, 18, 26, C("#ff8a3d"), 0.25)
		glow(b1 + 21, 70, 24, C("#d8f4ff"), 0.25)
		signs.append([sx + 22, 18, C("#ff8a3d")]); signs.append([of + 18, 76, C("#ff3a5a")])


## In front of the garage on the pavement: an oil stain, a hose, and an APK board.
func _garage_apron(night: bool) -> void:
	var x = 1454.0
	var base: Vector2 = get_meta("tx", Vector2.ZERO)
	for blob in [[18, 104, 4.0], [24, 105, 3.0], [14, 105, 2.5], [29, 104, 2.0]]:
		draw_set_transform(base + Vector2(x + blob[0], blob[1]), 0, Vector2(blob[2], blob[2] * 0.4))
		draw_circle(Vector2.ZERO, 1, Color(0.05, 0.05, 0.1, 0.28))
	draw_set_transform(base)
	Rf(x + 22, 104, 3, T, Color(0.6, 0.3, 0.8, 0.25))  # a rainbow sheen on the oil
	R(x + 98, 101, 9, 9, C("#e8e4dc")); R(x + 98, 101, 9, 1, C("#c8102e"))
	text(x + 102.5, 104.5, "APK", 2, C("#c8102e"), true, 8.0)
	text(x + 102.5, 108, "€49,-", 1, C("#2a2a32"), true, 8.0)
	R(x + 99, 110, 1, 2, C("#3a3a42")); R(x + 105, 110, 1, 2, C("#3a3a42"))


func _scrap_stall(x: float, night: bool) -> void:
	R(x - 16, 102, 32, 3, C("#4a4a52")); R(x - 15, 105, 1, 6, C("#2a2a32")); R(x + 14, 105, 1, 6, C("#2a2a32"))
	R(x - 14, 96, 10, 6, C("#2a2a32")); _pcirc(x - 9, 99, 2, C("#1a1a1a"))
	R(x - 2, 95, 7, 7, C("#3a3a42")); _pcirc(x + 1, 98, 2, C("#6a6a72"))
	R(x + 7, 97, 8, 5, C("#6a4424"))
	for k in 3:
		R(x + 8 + k * 2, 95, 1, 3, C("#1a1a22"))
	R(x - 18, 86, 36, 7, C("#1a1a20")); text(x, 91, "SCRAP & VINYL", 3, C("#ffb24f"), true, 34)
	if night:
		signs.append([x, 89, C("#ffb24f")])


## Loods 7: two corrugated warehouses with sawtooth roofs. At night the rave door glows.
func _warehouse_front(night: bool) -> void:
	for wi in 2:
		var x = 1730.0 + wi * 122
		var w = 118.0
		R(x, 40, w, 60, C("#5a6a72") if wi == 0 else C("#6a5a52"))
		for k in 4:
			draw_colored_polygon(PackedVector2Array([Vector2(x + k * 29.5, 40), Vector2(x + k * 29.5 + 29.5, 40), Vector2(x + k * 29.5 + 29.5, 30)]), C("#4a5a62") if wi == 0 else C("#5a4a42"))
		for cx in range(int(x), int(x + w), 3):
			R(cx, 40, 1, 60, Color(0, 0, 0, 0.12))
		R(x + 8, 50, w - 16, 6, C("#2a3a42")); R(x + 8, 50, w - 16, 6, Color(1, 0.75, 0.4, 0.5) if night else Color(0.6, 0.8, 0.9, 0.3))
		R(x + 20, 66, 40, 34, C("#3a3a42"))
		for sy in range(67, 100, 2):
			R(x + 20, sy, 40, 1, C("#2a2a32"))
		text(x + w - 26, 64, "LOODS " + str(7 + wi), 4, C("#e8e4dc"), true, 40)
	var rx = 1850.0
	var rave = night and _rave_night()
	R(rx - 9, 74, 18, 26, C("#0a0a12"))
	if rave:
		var pc = C(["#ff4fd8", "#4ff3ff", "#c6ff4f"][int(tp * 3) % 3])
		Rf(rx - 8, 75, 16, 24, Color(pc, 0.55))
		R(rx - 20, 66, 40, 7, C("#05060c")); text(rx, 71.5, "RAVE TONIGHT", 3, pc, true, 38, pc)
		signs.append([rx, 70, pc])
		signs.append([rx, 86, pc])
		for q in 5:
			person({"kind": ["human", "robot", "cyborg", "human", "alien"][q], "shirt": ["#ff4fd8", "#4ff3ff", "#c6ff4f", "#ffb24f", "#e8e4dc"][q], "face": 2, "pp": q}, rx + 14 + q * 7, 106)
	else:
		R(rx - 20, 66, 40, 7, C("#1a1a20")); text(rx, 71.5, "PRIVATE", 3, C("#8a8a92"), true, 38)


## Raves at Loods 7 run on Friday and Saturday nights.
func _rave_night() -> bool:
	return Game.day_i() % 7 >= 4


## The Neuro Tune tower: a glass slab that runs out of the top of the screen, a glowing brain logo.
func _tower_front(night: bool) -> void:
	var x = 2010.0
	var w = 150.0
	R(x, 0, w, 100, C("#1a2a3a"))
	for gy in range(2, 98, 6):
		for gx in range(int(x) + 3, int(x + w) - 3, 8):
			var hsh = gx + gy * 7
			R(gx, gy, 6, 4, C("#4ff3ff") if night and posmod(hsh * 31, 7) < 4 else C("#3a5a7a") if not night else C("#14243a"))
	Rf(x + 20, 0, 6, 100, Color(1, 1, 1, 0.12)); Rf(x + 30, 0, 2, 100, Color(1, 1, 1, 0.08))
	R(x + 30, 14, 90, 20, C("#05060c"))
	_pcirc(x + 44, 24, 6, C("#ff4fd8")); R(x + 43, 18, 2, 12, C("#05060c"))
	text(x + 84, 27, "NEURO TUNE", 5, C("#ff9af0"), true, 64, C("#ff4fd8"))
	R(x + 50, 76, 50, 24, C("#0a1420")); R(x + 51, 77, 48, 22, Color(0.3, 0.95, 1.0, 0.3)); R(x + 75, 77, 1, 22, C("#0a1420"))
	R(x + 46, 99, 58, 1, C("#c8d0dc"))
	# a security fence and a drone
	for fx in range(int(x) - 4, int(x + w) + 4, 4):
		if fx < x + 46 or fx > x + 104:
			R(fx, 90, 1, 10, C("#5a5a62"))
	R(x - 4, 90, 50, 1, C("#5a5a62")); R(x + 104, 90, 60, 1, C("#5a5a62"))
	var dx = x + 75 + sin(tp * 0.7) * 40.0
	R(dx - 3, 40 + sin(tp * 2.0) * 2.0, 7, 2, C("#2a2a32")); R(dx, 42 + sin(tp * 2.0) * 2.0, 1, 1, C("#ff2846"))
	signs.append([x + 84, 24, C("#ff4fd8")])
	signs.append([x + 44, 24, C("#ff4fd8")])


## A tram stop: a glass shelter with the GVB-style sign. Click it for the tram map.
func _tram_stop(x: float, night: bool) -> void:
	R(x - 12, 84, 24, 2, C("#2a2a32")); R(x - 12, 86, 1, 14, C("#2a2a32")); R(x + 11, 86, 1, 14, C("#2a2a32"))
	Rf(x - 11, 86, 22, 13, Color(0.6, 0.85, 1.0, 0.18))
	R(x - 9, 95, 18, 2, C("#3a3a42"))
	R(x + 15, 76, 1, 24, C("#2a2a32")); R(x + 12, 72, 8, 6, C("#e8e4dc")); R(x + 13, 73, 6, 4, C("#c83a3a"))
	text(x + 16, 76, "T", 3, C("#ffffff"))
	if night:
		signs.append([x, 88, C("#e8f4ff")])
