extends Node
## Groove Tycoon game state: data tables, economy, months, events and saving.
## Autoloaded as "Game".

signal changed
signal toast(msg: String)
signal ask(e: Dictionary)  # {t, x, o: [[label, Callable(returns String)]]}
signal robbery
signal heatwave_hits
signal hint_shown(msg: String)
signal story_month

## Time: a day is 3 minutes at 1x (morning to night), and a month is 3 days.
const LabelBiz := preload("res://scripts/label.gd")
const NetCafe := preload("res://scripts/netcafe.gd")
const DAY := 180.0
const DAYS := 3
const MONTH := DAY * DAYS
## The economy was tuned when a month lasted 60 seconds. Shoppers still arrive at that pace,
## so a month now brings in BILL times as much, and the monthly bills scale to match.
const PACE := 60.0
const BILL := MONTH / PACE
## The club opens once a day, so each night carries a third of the month's share.
const NIGHT := BILL / DAYS
## Price of things you buy (upgrades, branches, the club, vending machines), so progress
## is spread across the twenty years now that months are longer.
const PRICE := 3.0
## A branch manager's monthly wage (before the BILL scaling), 20% lower than it was.
const MGR_WAGE := 240
const END_M := 240
const SAVE_PATH := "user://groove_save.json"

const GENRES := [
	{"id": "rock", "n": "Synthwave", "c": "#ff4fd8", "k": [[2070, 1.0], [2080, 0.85], [2089, 0.75]]},
	{"id": "soul", "n": "Chrome Funk", "c": "#ffb24f", "k": [[2070, 0.9], [2076, 0.8], [2082, 0.5], [2089, 0.45]]},
	{"id": "country", "n": "Colony Country", "c": "#d8834a", "k": [[2070, 0.5], [2078, 0.5], [2080, 0.75], [2083, 0.5], [2089, 0.55]]},
	{"id": "jazz", "n": "Quantum Jazz", "c": "#5a8cff", "k": [[2070, 0.55], [2080, 0.35], [2089, 0.3]]},
	{"id": "reggae", "n": "Lunar Dub", "c": "#5dff9a", "from": 2072.0, "k": [[2072, 0.1], [2076, 0.5], [2081, 0.4], [2089, 0.2]],
		"news": "Lunar Dub, with its slow low-gravity basslines, is drifting down from the Moon colonies."},
	{"id": "disco", "n": "Bot-Pop", "c": "#ff6ab0", "from": 2074.0, "k": [[2074, 0.15], [2076, 0.7], [2078, 1.3], [2079.4, 1.45], [2079.8, 0.4], [2081, 0.12], [2089, 0.1]],
		"news": "Bot-Pop, music written entirely by AIs, is pouring out of the dance clubs."},
	{"id": "punk", "n": "Gridpunk", "c": "#c6ff4f", "from": 2076.0, "k": [[2076, 0.2], [2077.5, 0.65], [2080, 0.45], [2089, 0.3]],
		"news": "Gridpunk: hackers making loud, anti-corporate noise from the undercity."},
	{"id": "newwave", "n": "Holowave", "c": "#4ff3ff", "from": 2078.0, "k": [[2078, 0.2], [2080, 0.6], [2082.5, 1.05], [2085, 0.7], [2089, 0.4]],
		"news": "Holowave bands are performing as giant holograms. Kids love it."},
	{"id": "metal", "n": "Mech Metal", "c": "#a8b4c8", "k": [[2070, 0.3], [2079, 0.45], [2083, 0.85], [2087, 1.15], [2089, 0.95]]},
	{"id": "synth", "n": "Orbital Ambient", "c": "#b48cff", "from": 2080.0, "k": [[2080, 0.25], [2082, 0.7], [2084.5, 0.95], [2089, 0.4]],
		"news": "Orbital Ambient, recorded in zero gravity, is the new sound of the stations."},
	{"id": "hiphop", "n": "Neuro-Rap", "c": "#ff8a3d", "from": 2079.6, "k": [[2079.6, 0.1], [2082, 0.25], [2084, 0.45], [2087, 0.85], [2089, 1.15]],
		"news": "Neuro-Rap, beamed straight into your implants, is climbing the charts."},
	{"id": "gabber", "n": "Canal Hardstyle", "c": "#ff3a3a", "from": 2075.0, "k": [[2075, 0.15], [2077, 0.55], [2079, 0.8], [2081, 0.35], [2086, 0.6], [2089, 0.5]],
		"news": "Canal Hardstyle, 200 BPM kicks born in Amsterdam's warehouses, is shaking the houseboats."},
	{"id": "lofi", "n": "Lo-Fi Canal", "c": "#c8a88a", "from": 2083.0, "k": [[2083, 0.2], [2085, 0.6], [2087, 0.8], [2089, 0.7]],
		"news": "Lo-Fi Canal: dusty, rainy beats to study and drift to. Everyone's playing it in cafes."},
]

const UPGRADES := [
	{"id": "bins", "n": "Extra crates", "d": "+2 crate slots for more genres. Rent goes up a bit.", "c": 600, "v": 0, "max": 3},
	{"id": "stereo", "n": "Bass resonators", "d": "Wall-mounted speakers that make the floor hum.", "c": 500, "v": 5},
	{"id": "lava", "n": "Gravity lounge", "d": "Five floating chairs and a wall TV. Shoppers sit down, light up and chill.", "c": 600, "v": 6},
	{"id": "fish", "n": "Neon aquarium", "d": "A wall tank of glowing fish. Very calming.", "c": 800, "v": 4},
	{"id": "neon", "n": "Holo sign", "d": "A spinning holographic record in the window.", "c": 900, "v": 7},
	{"id": "cass", "n": "Cassette wall", "d": "A wall of retro cassette tapes behind the crates. Tape fans come in to buy them; keep tapes stocked in the Stock tab. Without one, tape fans leave empty-handed.", "c": 700, "v": 2},
	{"id": "booth", "n": "Neural listening pod", "d": "Preview albums straight into your brain: +7% buy chance.", "c": 1200, "v": 8},
	{"id": "walkman", "n": "Radio Walkman", "d": "A pocket radio with 7 AI stations that generate new electronic tracks forever. Change stations anywhere.", "c": 150, "v": 1},
	{"id": "decor", "n": "Interior designer", "d": "Unlocks the Decor picker at the top of this tab.", "c": 600, "v": 2},
	{"id": "gun", "n": "Pistol", "d": "Kept under the counter, just in case. You will know when you need it.", "c": 800, "v": 0},
	{"id": "rod", "n": "Fishing rod", "d": "Fish the canal in Walk mode. Your catch is sold on the spot.", "c": 120, "v": 0},
	{"id": "bike", "n": "Bicycle", "d": "A classic Dutch bike. Ride the canal in Walk mode.", "c": 250, "v": 0},
	{"id": "skate", "n": "Skateboard", "d": "A neon-wheeled deck. Cruise the bike lane faster than walking. Kickflips not included.", "c": 90, "v": 0},
	{"id": "moto", "n": "Motorcycle", "d": "A neon street bike with a growl.", "c": 2500, "v": 2},
	{"id": "car_coupe", "n": "Car: Vapor Coupe", "d": "A pink-and-teal neon coupe with pop-up headlights. Drive it on the canal road.", "c": 3500, "v": 3},
	{"id": "car_gt", "n": "Car: Sunset GT", "d": "Sunset orange with a purple stripe and a rear wing. Faster than the Coupe.", "c": 7000, "v": 4},
	{"id": "car_grid", "n": "Car: Gridrunner X", "d": "Matte black with cyan neon edges. The fastest thing on the canal.", "c": 12000, "v": 5},
	{"id": "hboat", "n": "Houseboat", "d": "Moored outside. Go aboard and live in it, or steer it along the canal.", "c": 9000, "v": 3},
	{"id": "hb_tv", "n": "Houseboat: big screen", "d": "A wall screen in the cabin, looping music videos and the canal cam.", "c": 900, "v": 0, "need": "hboat"},
	{"id": "hb_couch", "n": "Houseboat: couch", "d": "A comfy couch to sink into in front of the screen.", "c": 500, "v": 0, "need": "hboat"},
	{"id": "hb_console", "n": "Houseboat: game console", "d": "Four games on the big screen: Neon Snake, Space Debris, Groove Maze and Neon Raid.", "c": 700, "v": 0, "need": "hb_tv"},
	{"id": "hb_synth", "n": "Houseboat: synth", "d": "A keyboard with drum kits. Play your own tunes in the cabin.", "c": 1200, "v": 0, "need": "hboat"},
	{"id": "hb_guitar", "n": "Houseboat: guitar", "d": "An acoustic guitar on a stand. Strum chords with the mouse or keyboard.", "c": 600, "v": 0, "need": "hboat"},
	{"id": "hb_lava", "n": "Houseboat: lava lamp", "d": "A tall neon lava lamp. The blobs rise, split and merge, and the cabin glows.", "c": 350, "v": 0, "need": "hboat"},
]

const STAFF := [
	{"id": "clerk", "n": "Clerk bot", "d": "Covers the register and speeds up checkout.", "w": 176, "max": 3},
	{"id": "buyer", "n": "Buyer AI", "d": "Auto-orders a crate whenever a bin drops below 20.", "w": 208, "max": 1},
	{"id": "guard", "n": "Security mech", "d": "Handles trouble at the counter.", "w": 160, "max": 1},
	{"id": "dj", "n": "DJ Fox", "d": "Fox-head DJ behind his own decks. +8 vibe, and shoppers dance.", "w": 144, "max": 1},
]

const RESEARCH := [
	{"id": "inv", "n": "Inventory AI", "d": "Crates cost 10% less.", "c": 800, "mo": 2},
	{"id": "feeder", "n": "Pet Auto-Feeder", "d": "A little robot keeps Biscuit and Pixel fed, for free.", "c": 900, "mo": 2},
	{"id": "mood", "n": "Mood Lighting", "d": "+5 vibe.", "c": 500, "mo": 1},
	{"id": "sonic", "n": "Sonic Branding", "d": "A signature shop sound. +8 vibe.", "c": 1500, "mo": 2, "req": "mood"},
	{"id": "express", "n": "Express Checkout", "d": "Checkout is 25% faster.", "c": 900, "mo": 2},
	{"id": "drones", "n": "Drone Fleet", "d": "Drones restock low crates on their own.", "c": 2500, "mo": 3, "req": "inv"},
	{"id": "smart", "n": "Smart Pricing", "d": "Premium pricing barely scares anyone off.", "c": 1600, "mo": 2},
	{"id": "fos", "n": "Franchise OS", "d": "Branches earn 15% more.", "c": 3000, "mo": 3, "req": "smart"},
]

const PERKS := [
	{"id": "dig", "n": "Crate Digger", "d": "+8% buy chance."}, {"id": "haggle", "n": "Haggler", "d": "Crates cost 15% less."},
	{"id": "hands", "n": "Overclocked", "d": "Checkout is 30% faster."}, {"id": "talk", "n": "Smooth Talker", "d": "+50% reputation from every sale."},
	{"id": "window", "n": "Window Dresser", "d": "+6 vibe."}, {"id": "union", "n": "Bot Whisperer", "d": "Wages cost 20% less."},
	{"id": "patient", "n": "Mixtape Line", "d": "Customers wait 50% longer in line."}, {"id": "lease", "n": "Rent Control", "d": "Rent is 20% lower."},
	{"id": "franchise", "n": "Franchise Protocol", "d": "Branches earn 20% more."}, {"id": "fame", "n": "Net Celebrity", "d": "15% more shoppers."},
]

const CITIES := [
	{"id": "det", "n": "Neo Detroit", "g": ["soul", "metal", "hiphop"], "c": 7000}, {"id": "mars", "n": "Mars Colony One", "g": ["country", "rock"], "c": 6000},
	{"id": "luna", "n": "Lunar City", "g": ["reggae", "jazz", "synth"], "c": 8000}, {"id": "mia", "n": "Neo Miami", "g": ["disco", "rock", "newwave"], "c": 8000},
	{"id": "tok", "n": "Neo Tokyo", "g": ["newwave", "disco", "synth"], "c": 11000}, {"id": "kep", "n": "Kepler Station", "g": ["synth", "jazz", "newwave", "country"], "c": 15000},
]

const DECOR := [
	{"id": "era", "n": "Follow the era"}, {"id": "wood", "n": "Retro Wood", "w": "#3a2414", "f": ["#4a2e18", "#3e2614"], "neon": "#ffb24f"},
	{"id": "jungle", "n": "Jungle", "w": "#0e2a1a", "f": ["#16301e", "#122818"], "neon": "#5dff9a"},
	{"id": "gold", "n": "Gold Lounge", "w": "#1a1408", "f": ["#2a2010", "#221a0c"], "neon": "#ffd27a"},
	{"id": "ice", "n": "Ice Palace", "w": "#1a2a3a", "f": ["#2a3a4a", "#22303e"], "neon": "#e8f4ff"},
	{"id": "synth", "n": "Pink Synth", "w": "#2a1038", "f": ["#2a1838", "#22122e"], "neon": "#ff4fd8"},
]

const PRICES := [
	{"n": "Bargain", "mult": 0.85, "buy": 1.1, "vis": 1.12},
	{"n": "Fair", "mult": 1.0, "buy": 1.0, "vis": 1.0},
	{"n": "Premium", "mult": 1.2, "buy": 0.82, "vis": 0.9},
]

const VENDS := [[62, "Corner by the hotel", 45], [214, "Outside the Mart", 55], [352, "Next to your shop", 65], [470, "By the bench", 50], [880, "By the souvenir shop", 80], [1090, "Next to the automat", 95]]
const MON := ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]
const RANKS := [[0, "Garage Hopeful"], [3, "Underground Upstart"], [7, "Scene Staple"], [12, "Cult Favourite"],
	[18, "Regional Sensation"], [25, "National Headliner"], [33, "Galactic Superstar"], [42, "Hall of Famer"]]

var s: Dictionary = {}
var dialogue: Dictionary = {}
var party = null  # {kind, t, dur, g, rev, sold, guests, alb}
var high := 0.0
var volt := 0.0
var rave := 0.0  # seconds left on a Space E (wild club lights, slowed music)
var _color_cache := {}


func _ready() -> void:
	s = fresh()
	var f = FileAccess.open("res://data/dialogue.json", FileAccess.READ)
	if f:
		dialogue = JSON.parse_string(f.get_as_text())


# ---------- helpers ----------
## Walkman headphone colours you can cycle through.
const HP_COLS := [["#ff4fd8", "Hot pink"], ["#4ff3ff", "Cyan"], ["#c6ff4f", "Acid lime"], ["#ffb24f", "Sunset orange"], ["#b48cff", "Lilac"],
	["#ff4a4a", "Cherry red"], ["#e8e4dc", "Pearl white"], ["#ffd24f", "Gold"], ["#2a2a32", "Stealth black"]]


func col(hex: String) -> Color:
	if not _color_cache.has(hex):
		_color_cache[hex] = Color(hex)
	return _color_cache[hex]


func genre(id) -> Dictionary:
	for g in GENRES:
		if g.id == id:
			return g
	return GENRES[0]


func upgrade(id: String) -> Dictionary:
	for u in UPGRADES:
		if u.id == id:
			return u
	return {}


func money(n: float) -> String:
	var v = int(round(absf(n)))
	var t = str(v)
	var out = ""
	while t.length() > 3:
		out = "," + t.substr(t.length() - 3) + out
		t = t.substr(0, t.length() - 3)
	return ("-€" if n < 0 else "€") + t + out


func date_str(m: int) -> String:
	return "%s %d" % [MON[m % 12], 2070 + int(m / 12)]


func year() -> float:
	return 2070.0 + (s.m + s.mt / MONTH) / 12.0


func K() -> float:
	return cpi(year())


func lerpk(k: Array, y: float) -> float:
	if y <= k[0][0]:
		return k[0][1]
	for i in range(1, k.size()):
		if y <= k[i][0]:
			var a = k[i - 1]
			var b = k[i]
			return a[1] + (b[1] - a[1]) * (y - a[0]) / (b[0] - a[0])
	return k[k.size() - 1][1]


func pop(g: Dictionary, y: float) -> float:
	if g.has("from") and y < g.from:
		return 0.0
	return lerpk(g.k, y) * fx("g_" + g.id)


func hot(y: float) -> Array:
	var a = GENRES.filter(func(g): return pop(g, y) > 0.0)
	a.sort_custom(func(x, z): return pop(x, y) > pop(z, y))
	return a


func cpi(y: float) -> float:
	return 1.0 + (y - 2070.0) * 0.11


## Shelf price of an LP. It rises with inflation (cpi), so record sales keep pace
## with rent and wages instead of getting squeezed in the later years.
func lp(y: float) -> float:
	return 4.0 * cpi(y)


func up(id: String) -> int:
	return int(s.up.get(id, 0))


## Where Biscuit and Pixel live: on your houseboat once you own one, otherwise in the shop.
func pets_home() -> String:
	return "hboat" if up("hboat") > 0 else "in"


func staff(id: String) -> int:
	return int(s.staff.get(id, 0))


func rd(id: String) -> bool:
	return s.res.done.has(id)


func perk(id: String) -> bool:
	return s.perks.has(id)


func fx(k: String) -> float:
	var v = 1.0
	for f in s.fx:
		if f.k == k and f.until > s.m:
			v *= f.v
	return v


func pet_vibe() -> int:
	var v = 0
	for k in s.pets:
		var h = float(s.pets[k].get("h", 80.0)) if s.pets[k] is Dictionary else 80.0
		v += 3 if h >= 60 else (-3 if h < 20 else 0)
	return v


func rom_vibe() -> int:
	var v = 0
	for k in s.rom:
		v += 4 if s.rom[k].get("partner", false) else (2 if s.rom[k].get("dating", false) else 0)
	return v


func vibe() -> int:
	var v = 0
	for u in UPGRADES:
		if up(u.id) > 0:
			v += int(u.v)
	if staff("dj") > 0:
		v += 8
	if perk("window"):
		v += 6
	if rd("mood"):
		v += 5
	if rd("sonic"):
		v += 8
	return v + pet_vibe() + rom_vibe()


func branches() -> int:
	var n = 0
	for k in s.br:
		n += int(s.br[k])
	return n


func visits() -> float:
	var st: Dictionary = s.get("story", {})
	var story_k = (0.85 if int(st.get("rival", 0)) > 0 else 1.0) * (1.25 if int(st.get("hype", 0)) > 0 else 1.0)
	return (24.0 + s.rep * 0.5 + vibe() * 1.2 + branches() * 4) * PRICES[s.price].vis * fx("visits") * (1.15 if perk("fame") else 1.0) * story_k


## The story's rent pressure: Neuro Tune's hike, pushed back by each union member.
func story_rent() -> float:
	var st: Dictionary = s.get("story", {})
	return maxf(1.0, float(st.get("rent_mult", 1.0)) - 0.04 * st.get("union", []).size())


## Cassettes: the share of shoppers who come in for tapes (it climbs as the retro tape-deck craze
## takes off), a box of 40 and what one sells for.
const TAPE_K := [[2070.0, 0.05], [2075.0, 0.15], [2080.0, 0.3], [2085.0, 0.42], [2089.0, 0.38]]
const TAPE_BOX := 40


func tape_share(y: float) -> float:
	if y <= TAPE_K[0][0]:
		return TAPE_K[0][1]
	for i in TAPE_K.size() - 1:
		var a = TAPE_K[i]
		var b = TAPE_K[i + 1]
		if y <= b[0]:
			return lerpf(a[1], b[1], (y - a[0]) / (b[0] - a[0]))
	return TAPE_K[-1][1]


func tape_price() -> float:
	return lp(year()) * 0.55


func tape_box_cost() -> float:
	return TAPE_BOX * lp(year()) * 0.22 * fx("cost") * (0.85 if perk("haggle") else 1.0)


func buy_tapes(n: int) -> bool:
	var c = tape_box_cost() * n
	if s.cash < c:
		say("Not enough cash for that.", false)
		Sfx.play("error", -4)
		return false
	s.cash -= c
	spend_goods(c)
	Sfx.play("buy", -4)
	s.tapes = int(s.get("tapes", 0)) + TAPE_BOX * n
	changed.emit()
	return true


func crate_cost() -> float:
	return 50.0 * lp(year()) * 0.4 * fx("cost") * (0.85 if perk("haggle") else 1.0) * (0.9 if rd("inv") else 1.0)


func serve_dur() -> float:
	return 2.6 / (1.0 + staff("clerk") * 0.9) * (0.7 if perk("hands") else 1.0) * (0.75 if rd("express") else 1.0)


func buy_mult() -> float:
	var pb = PRICES[s.price].buy
	if s.price == 2 and rd("smart"):
		pb = 0.95
	return pb * (1.07 if up("booth") > 0 else 1.0) * (1.08 if perk("dig") else 1.0)


func up_cost(u: Dictionary) -> float:
	# extra crate slots are core shop capacity, so they keep their old price
	if u.id == "bins":
		return u.c * K() * (1.0 + up(u.id) * 0.5)
	return u.c * K() * PRICE


func rank() -> String:
	var out = RANKS[0][1]
	for x in RANKS:
		if s.goals_done >= x[0]:
			out = x[1]
	return out


func fit(c: Dictionary, y: float) -> float:
	var t = 0.0
	for gid in c.g:
		t += pop(genre(gid), y)
	return 0.55 + t / c.g.size()


func br_est(c: Dictionary, lv: int, y: float) -> float:
	# a branch only clears its costs with a good reputation and a city that likes what's hot
	return (lv * (240 * cpi(y) * (0.4 + s.rep / 125.0) * fit(c, y) * (1.2 if perk("franchise") else 1.0) * (1.25 if s.mgr.has(c.id) else 1.0) * (1.15 if rd("fos") else 1.0)) - lv * (240 + 30 * lv) * cpi(y)) * BILL


func vend_price(i: int) -> float:
	return roundf(VENDS[i][2] * 40 * K() * PRICE / 10.0) * 10.0


func vend_income() -> float:
	var t = 0.0
	for i in VENDS.size():
		if s.vends.has(str(i)):
			t += VENDS[i][2]
	return t * K() * BILL


## Vending stock: each machine you own holds up to VEND_CAP items and sells some every day.
## Cases of VEND_CASE come from the avondwinkel (the corner night shop) at VEND_COST an item;
## the machines sell them for VEND_PRICE. An empty machine earns nothing.
const VEND_CAP := 300
const VEND_CASE := 50
const VEND_COST := 1.0
const VEND_PRICE := 3.0


func vend_stock(i: int) -> int:
	if not s.has("vstock"):
		s.vstock = {}
	return int(s.vstock.get(str(i), VEND_CAP))


func vend_case_cost() -> float:
	return VEND_CASE * VEND_COST * K()


## Items a machine sells in a full day (before it runs dry).
func vend_daily(i: int) -> float:
	return VENDS[i][2] * BILL / DAYS / VEND_PRICE


func buy_vend_cases(n: int) -> bool:
	var c = vend_case_cost() * n
	if s.cash < c:
		say("Not enough cash for that.", false)
		Sfx.play("error", -4)
		return false
	s.cash -= c
	spend_goods(c)
	s.vsupply = int(s.get("vsupply", 0)) + VEND_CASE * n
	Sfx.play("buy", -4)
	changed.emit()
	return true


## Fill machine i from your supply; returns how many items went in.
func refill_vend(i: int) -> int:
	var room = VEND_CAP - vend_stock(i)
	var n = mini(room, int(s.get("vsupply", 0)))
	if n <= 0:
		return 0
	s.vsupply = int(s.vsupply) - n
	s.vstock[str(i)] = vend_stock(i) + n
	s.flags.erase("vempty" + str(i))
	changed.emit()
	return n


## A day of vending: each machine sells from its stock; empty machines sit idle.
func vend_day(part: float) -> float:
	var inc = 0.0
	for i in VENDS.size():
		if not s.vends.has(str(i)):
			continue
		var have = vend_stock(i)
		var sold = mini(have, int(roundf(vend_daily(i) * DAYS * part * randf_range(0.8, 1.2))))
		s.vstock[str(i)] = have - sold
		inc += sold * VEND_PRICE * K()
		if have - sold <= 0 and not s.flags.has("vempty" + str(i)):
			s.flags["vempty" + str(i)] = 1
			say(Settings.T("Your vending machine %s is empty. Buy stock at the avondwinkel and refill it.") % VENDS[i][1].to_lower())
	return inc


# ---------- state ----------
func new_mon() -> Dictionary:
	return {"rev": 0.0, "sold": 0, "miss": 0, "angry": 0, "snack": 0.0, "goods": 0.0}


## One-time tips that point at money being left on the table. Each fires once per save.
func hint(id: String, msg: String) -> void:
	if not s.has("hints"):
		s.hints = {}
	if s.hints.has(id) or _hinted:
		return
	_hinted = true  # one new tip a month, so they don't pile up
	s.hints[id] = s.m
	say(Settings.T("TIP: %s") % Settings.T(msg))
	hint_shown.emit(msg)


## Look at the month that just ended and suggest the most useful next step.
var _hinted := false


func month_hints() -> void:
	_hinted = false
	var L: Dictionary = s.last
	var M: Dictionary = s.mon
	var y = year()
	if up("cass") == 0 and int(M.get("tape_miss", 0)) >= 8:
		hint("cass", Settings.T("%d shoppers came in for cassettes this month and left with nothing. Build a Cassette wall (Shop tab) to serve them, then stock tapes in the Stock tab.") % int(M.tape_miss))
	if int(M.get("miss_empty", 0)) >= 25:
		hint("empty", Settings.T("%d shoppers found an empty crate this month. Restock earlier in the Stock tab, or hire the Buyer AI to reorder for you.") % int(M.miss_empty))
	if int(M.get("miss_genre", 0)) >= 40:
		hint("genres", Settings.T("%d shoppers wanted a genre you don't carry. Check the Charts tab, swap a slow genre out, or buy Extra crates for more slots.") % int(M.miss_genre))
	if int(L.get("angry", 0)) >= 8:
		hint("queue", Settings.T("%d customers gave up waiting in line. Hire a clerk (Staff tab) so the till moves faster.") % int(L.angry))
	if float(L.get("net", 0)) < 0:
		s.loss_streak = int(s.get("loss_streak", 0)) + 1
	else:
		s.loss_streak = 0
	if int(s.get("loss_streak", 0)) >= 2:
		hint("loss", "Two losing months in a row. The Goals tab shows where the money goes: stock bought, rent and wages against what you sold. Cut staff you can't afford, or stock what's hot.")
	if float(s.rep) < 15 and s.m >= 2:
		hint("rep", "Your rep is low, so fewer people come in. Answer shoppers' questions (the gold ? blocks), keep crates full, and add upgrades that lift the vibe.")
	if s.vends.is_empty() and s.cash > vend_price(0) * 2:
		hint("vend", "Vending machines on the canal earn money while you work. Walk up to one and click it to buy it. Restock it at the avondwinkel.")
	if not s.club.owned and s.cash > club_price() and s.rep >= CLUB_REP:
		hint("club", "You can afford the old printing house now. It's a club for sale past the Huis van Geluk: door money and drinks every night.")
	var cheapest = 1e18
	for c in CITIES:
		if int(s.br.get(c.id, 0)) == 0:
			cheapest = minf(cheapest, branch_cost(c, 0))
	if s.br.is_empty() and s.cash > cheapest * 1.2:
		hint("branch", "You could open your first branch. The Chain tab has the world map: Groove Records on another continent.")
	if float(s.loan) > 0:
		s.loan_months = int(s.get("loan_months", 0)) + 1
	else:
		s.loan_months = 0
	if int(s.get("loan_months", 0)) >= 3:
		hint("loan", "You've owed Don Vinnie for three months. The vig comes out every month; repay him at his booth in the Huis van Geluk when you can.")


## Money spent on stock (crates, tapes, vending cases, club drinks) counts against the month.
func spend_goods(c: float) -> void:
	s.mon.goods = float(s.mon.get("goods", 0.0)) + c


func fresh(name := "Groove Records") -> Dictionary:
	return {
		"v": 2, "name": name, "m": 0, "mt": 0.0, "cash": 2500.0, "rep": 25.0, "price": 1,
		"slots": ["rock", "soul", null, null], "stock": {"rock": 150, "soul": 150}, "tapes": 0,
		"up": {}, "staff": {"clerk": 0, "buyer": 0, "guard": 0, "dj": 0}, "mon": new_mon(), "last": {},
		"log": [], "debt": 0, "total_sold": 0, "goals_done": 0, "over": false,
		"pets": {"dog": {"h": 80.0, "n": "Biscuit"}, "cat": {"h": 80.0, "n": "Pixel"}},
		"res": {"done": [], "cur": "", "left": 0}, "perks": [], "goals": [], "yr": {"sold": 0, "rev": 0.0, "streak": 0, "best": 0},
		"br": {}, "mgr": {}, "br_last": {}, "fx": [], "done": {}, "flags": {}, "decor": "era",
		"joints": 0, "cigs": 0, "loan": 0.0, "vends": {}, "vstock": {}, "vsupply": 0, "rom": {}, "hbx": 300.0, "fish_n": 0, "dj_name": "DJ Fox", "radio": 0,
		"club": new_club(), "loan_strikes": 0, "loan_paid": 0.0, "loan_base": 0.0, "endless": false, "club_event": "",
		"label": {"on": false, "artists": [], "scout": [], "scout_m": -1, "total": 0.0, "last": 0.0},
	}


# ---------- the nightclub (Trouw, later yours) ----------
const CLUB_PRICE := 500000.0 / PRICE  # €500k at 2070 prices, then inflation
const CLUB_REP := 60.0
## The club's nightly takings and running costs both count at a quarter of a shop "night":
## a well-run club pays back its price in about 3-4 years instead of a couple of months.
const CLUB_NIGHT := NIGHT * 0.25
const CLUB_RENT := 600.0
const CLUB_CAP := 600
const CLUB_STAFF := [
	{"id": "bar", "n": "Bartender", "w": 144.0, "d": "Pours up to 150 beers a night. No bartenders, no beer sales."},
	{"id": "bouncer", "n": "Bouncer", "w": 160.0, "d": "Each one keeps order for 150 guests. Without them, fights break out."},
	{"id": "dj", "n": "Resident DJ", "w": 280.0, "d": "Draws a bigger crowd every night and lifts the club's rep."},
	{"id": "mgr", "n": "Bar manager", "w": 200.0, "max": 1, "d": "Reorders beer, wine and cocktail stock after every night so the bar never runs dry. Stock is charged at cost."},
]
## What the bar sells: stock key, name, unit, units per order, order cost, price per drink,
## share of the drinks people order when it's on the menu, and bartender effort per drink.
const DRINKS := [
	{"id": "beer", "n": "Beer", "unit": "crate", "size": 48, "cost": 60.0, "price": 5.0, "share": 0.65, "effort": 1.0},
	{"id": "wine", "n": "Wine", "unit": "case", "size": 60, "cost": 130.0, "price": 8.0, "share": 0.15, "effort": 1.0},
	{"id": "cock", "n": "Cocktails", "unit": "batch", "size": 40, "cost": 170.0, "price": 13.0, "share": 0.2, "effort": 2.0},
]
const CLUB_ENTRY := [["Cheap", 8.0, 1.3], ["Fair", 15.0, 1.0], ["Pricey", 25.0, 0.7]]
const BEER_CRATE := 48
const BEER_CRATE_COST := 60.0
const BEER_PRICE := 5.0
## Theme nights you can book for the next night: [id, name, cost, crowd mult, beers per guest, rep bonus, blurb]
const CLUB_EVENTS := [
	["guest", "Guest DJ night", 800.0, 1.45, 2.0, 6.0, "a big-name guest DJ: a much bigger crowd and a rep boost"],
	["hard", "Canal Hardstyle rave", 400.0, 1.25, 2.6, 3.0, "200 BPM till sunrise: thirsty crowd, lots of beer"],
	["disco", "Bot-Pop disco", 250.0, 1.15, 1.8, 2.0, "glitter and robots: a fun, easy crowd"],
	["day", "Sunday day party", 300.0, 1.1, 1.6, 4.0, "daylight dancing: a friendly crowd that loves the place"],
	["band", "Live band night", 350.0, 1.2, 2.0, 5.0, "a band plays live instead of the DJ (one of your label's artists if you have any): a loyal crowd, extra rep, and new fans for the band"],
]


func new_club() -> Dictionary:
	return {"seen": 0, "owned": false, "name": "Trouw", "entry": 1, "beer": 0, "wine": 0, "cock": 0, "menu": {"wine": false, "cock": false},
		"staff": {"bar": 0, "bouncer": 0, "dj": 0, "mgr": 0}, "rep": 50.0, "last": {}, "balcony": false}


const BALCONY_COST := 40000.0


func balcony_cost() -> float:
	return BALCONY_COST * K() * PRICE


func branch_cost(c: Dictionary, lv: int) -> float:
	# each step up (shop, megastore, flagship) costs a lot more than the last
	return c.c * K() * PRICE * 1.5 * pow(1.0 + lv, 1.6)


func buy_balcony() -> bool:
	var c = balcony_cost()
	if not s.club.owned or s.club.balcony or s.cash < c:
		return false
	s.cash -= c
	s.club.balcony = true
	Sfx.play("buy")
	say(Settings.T("The balcony is built at %s: room for 150 more, and the smokers have somewhere to go.") % s.club.name)
	changed.emit()
	return true


func club_price() -> float:
	return roundf(CLUB_PRICE * K() * PRICE)


func buy_club() -> bool:
	var c = club_price()
	if s.club.owned or s.cash < c or s.rep < CLUB_REP:
		return false
	s.cash -= c
	s.club.owned = true
	s.club.name = "De Pers"
	s.club.beer = BEER_CRATE * 4
	s.club.staff = {"bar": 1, "bouncer": 1, "dj": 0, "mgr": 0}
	say(Settings.T("You bought the club for %s. It comes with one bartender, one bouncer and 4 crates of beer.") % money(c))
	changed.emit()
	return true


func club_hire(id: String, n: int) -> void:
	var mx = 6
	for w in CLUB_STAFF:
		if w.id == id:
			mx = int(w.get("max", 6))
	s.club.staff[id] = clampi(int(s.club.staff.get(id, 0)) + n, 0, mx)
	changed.emit()


func book_club_event(id: String) -> bool:
	for x in CLUB_EVENTS:
		if x[0] == id:
			var c = x[2] * K()
			if s.cash < c or String(s.get("club_event", "")) != "":
				return false
			s.cash -= c
			s.club_event = id
			if id == "band":
				s.club_band = gig_band()
				s.club_band_seen = false
			Sfx.play("buy")
			say(Settings.T("Booked: %s at %s tonight.") % [x[1], s.club.name], false)
			changed.emit()
			return true
	return false


## Who plays a band night: one of your label's artists if you have any, otherwise a local band.
func gig_band() -> String:
	var arts: Array = s.get("label", {}).get("artists", [])
	if not arts.is_empty():
		return String(arts.pick_random().name)
	return "%s %s" % [["The", "Neon", "Lunar", "Chrome", "Velvet", "Static", "Canal", "Holo"].pick_random(), ["Drifters", "Pilots", "Machines", "Sisters", "Ghosts", "Cassettes", "Riot", "Echoes"].pick_random()]


func club_restock(crates: int) -> bool:
	return club_order("beer", crates)


func drink(id: String) -> Dictionary:
	for d in DRINKS:
		if d.id == id:
			return d
	return DRINKS[0]


## Order n crates/cases/batches of a drink for the club. Wine and cocktails go on the menu
## the first time you order them.
func club_order(id: String, n: int, quiet := false) -> bool:
	var d = drink(id)
	var c = d.cost * n * K()
	if s.cash < c or n <= 0:
		return false
	s.cash -= c
	spend_goods(c)
	if not quiet:
		Sfx.play("clink")
	s.club[id] = int(s.club.get(id, 0)) + d.size * n
	if id != "beer":
		if not s.club.has("menu"):
			s.club.menu = {}
		if not s.club.menu.get(id, false) and not quiet:
			say(Settings.T("%s is on the menu at %s now.") % [d.n, s.club.name], false)
		s.club.menu[id] = true
	if not quiet:
		changed.emit()
	return true


## One night at the club, run at the end of each in-game day.
func club_night() -> float:
	var C: Dictionary = s.club
	if not C.owned:
		return 0.0
	var k = K()
	var st: Dictionary = C.staff
	var e = CLUB_ENTRY[int(C.entry)]
	var ev = null
	for x in CLUB_EVENTS:
		if x[0] == String(s.get("club_event", "")):
			ev = x
	s.club_event = ""
	if ev and ev[0] == "band":
		# a good night on your stage wins the band new fans
		for a in s.get("label", {}).get("artists", []):
			if String(a.name) == String(s.get("club_band", "")):
				a.fans = int(a.fans) + 30 + int(C.rep)
	var demand = (80.0 + float(C.rep) * 4.0 + int(st.dj) * 120.0) * e[2] * randf_range(0.85, 1.15) * (ev[3] if ev else 1.0)
	var door_cap = 60 + int(st.bouncer) * 150
	var cap = CLUB_CAP + (150 if C.balcony else 0)
	if C.balcony:
		demand *= 1.1
	var guests = int(minf(demand, minf(cap, door_cap)))
	var want = int(guests * (ev[4] if ev else 2.0))
	# the drinks order splits across what's on the menu; anything missing goes half to beer
	var menu: Dictionary = C.get("menu", {})
	var wants := {}
	var spill = 0.0
	for d in DRINKS:
		if d.id == "beer" or menu.get(d.id, false):
			wants[d.id] = want * d.share
		else:
			spill += want * d.share * 0.5
	wants.beer += spill
	# bartenders pour 150 drinks a night each; a cocktail takes twice as long
	var effort = 0.0
	for d in DRINKS:
		effort += wants.get(d.id, 0.0) * d.effort
	var f = minf(1.0, int(st.bar) * 150.0 / maxf(effort, 1.0))
	var served := {}
	var drink_rev = 0.0
	var want_total = 0.0
	var served_total = 0
	for d in DRINKS:
		if not wants.has(d.id):
			continue
		var n = mini(int(wants[d.id] * f), int(C.get(d.id, 0)))
		C[d.id] = int(C.get(d.id, 0)) - n
		served[d.id] = n
		drink_rev += n * d.price * k
		want_total += wants[d.id]
		served_total += n
	var beers = int(served.get("beer", 0))
	var rev = (guests * e[1] * k + drink_rev) * CLUB_NIGHT
	var wages = 0.0
	for w in CLUB_STAFF:
		wages += int(st.get(w.id, 0)) * w.w
	var costs = (wages + CLUB_RENT) * k * CLUB_NIGHT
	var net = rev - costs
	s.cash += net
	var target = 40.0 + (4.0 if C.balcony else 0.0) + int(st.dj) * 12.0 + (5.0 if int(C.entry) == 0 else -5.0 if int(C.entry) == 2 else 0.0) + (ev[5] * 3.0 if ev else 0.0)
	var notes = []
	if want > 0 and served_total < want_total * 0.7:
		target -= 15.0
		notes.append("the bar ran dry" if int(C.beer) == 0 else "the bar couldn't keep up")
	if menu.get("wine", false) and menu.get("cock", false) and served.get("wine", 0) > 0 and served.get("cock", 0) > 0:
		target += 4.0  # a proper bar: wine and cocktails as well as beer
	if guests > door_cap - 5 and demand > door_cap:
		notes.append("a queue round the block")
	if int(st.bouncer) == 0 and guests > 40 and randf() < 0.45:
		target -= 20.0
		notes.append("a fight broke out")
	C.rep = clampf(float(C.rep) + (target - float(C.rep)) * 0.25, 0.0, 100.0)
	if guests >= 500:
		s.flags.packed = 1
	if ev:
		notes.push_front(ev[1])
	# the bar manager tops every drink back up to what tonight's crowd got through, plus a margin
	var restock = 0.0
	if int(st.get("mgr", 0)) > 0:
		for d in DRINKS:
			if not wants.has(d.id):
				continue
			# enough for what actually got poured tonight, plus a 30% cushion
			var need = maxf(served.get(d.id, 0) * 1.3, d.size * 0.5) - int(C.get(d.id, 0))
			if need > 0:
				var n = int(ceil(need / d.size))
				var cash0 = s.cash
				while n > 0 and not club_order(d.id, n, true):
					n -= 1
				restock += cash0 - s.cash
		if restock > 0:
			notes.append(Settings.T("the manager reordered stock for %s") % money(restock))
	C.last = {"guests": guests, "beers": beers, "served": served, "rev": rev, "costs": costs, "net": net, "notes": notes, "restock": restock}
	if int(st.get("mgr", 0)) == 0:
		if int(C.beer) < BEER_CRATE * 2:
			say(Settings.T("%s is almost out of beer (%d left). Restock it in the Club tab.") % [C.name, int(C.beer)], false)
		for d in DRINKS:
			if d.id != "beer" and menu.get(d.id, false) and int(C.get(d.id, 0)) < d.size / 2:
				say(Settings.T("%s is running low on %s (%d left).") % [C.name, d.n.to_lower(), int(C.get(d.id, 0))], false)
	return net


func say(msg: String, log_it := true) -> void:
	toast.emit(msg)
	if log_it:
		s.log.push_front(date_str(s.m) + ": " + msg)
		if s.log.size() > 12:
			s.log.resize(12)


func event(t: String, x: String, o: Array) -> void:
	ask.emit({"t": t, "x": x, "o": o})


# ---------- actions ----------
func buy_crate(id: String, n: int) -> bool:
	var c = crate_cost() * n
	if s.cash < c:
		say("Not enough cash for that.", false)
		Sfx.play("error", -4)
		return false
	s.cash -= c
	spend_goods(c)
	s.flags.bought_crate = 1
	Sfx.play("buy", -4)
	s.stock[id] = int(s.stock.get(id, 0)) + 50 * n
	changed.emit()
	return true


func fill_slot(i: int, id: String) -> void:
	s.slots[i] = id
	if int(s.stock.get(id, 0)) < 1:
		buy_crate(id, 1)
	changed.emit()


func clear_slot(i: int) -> void:
	s.slots[i] = null
	changed.emit()


func buy_upgrade(id: String) -> void:
	var u = upgrade(id)
	var c = up_cost(u)
	if s.cash < c or up(id) >= int(u.get("max", 1)):
		return
	s.cash -= c
	Sfx.play("buy")
	s.up[id] = up(id) + 1
	if id == "bins":
		s.slots.append(null)
		s.slots.append(null)
	say(Settings.T("%s installed.") % Settings.T(u.n))
	if id == "hboat":
		say(Settings.T("%s and %s move aboard the houseboat with you. Their bowls are by the galley.") % [s.pets.dog.n, s.pets.cat.n])
	check_goals()
	changed.emit()


## Decor you can take back out of the shop (half the price back).
const REMOVABLE := ["stereo", "lava", "fish", "neon", "booth", "decor"]


func remove_upgrade(id: String) -> void:
	if not REMOVABLE.has(id) or up(id) <= 0:
		return
	var u = upgrade(id)
	s.up.erase(id)
	var back = roundf(u.c * K() * PRICE * 0.5)
	s.cash += back
	Sfx.play("click")
	say(Settings.T("%s removed. You got %s back.") % [u.n, money(back)])
	changed.emit()


func hire(id: String) -> void:
	for st in STAFF:
		if st.id == id and staff(id) < st.max:
			s.staff[id] = staff(id) + 1
			say(Settings.T("Hired: %s.") % Settings.T(st.n))
	changed.emit()


func fire(id: String) -> void:
	s.staff[id] = maxi(0, staff(id) - 1)
	changed.emit()


func set_price(i: int) -> void:
	s.price = i
	changed.emit()


func start_research(id: String) -> void:
	for r in RESEARCH:
		if r.id == id and s.res.cur == "" and not rd(id) and s.cash >= r.c * K() and (not r.has("req") or rd(r.req)):
			s.cash -= r.c * K()
			s.res.cur = id
			s.res.left = r.mo
			say(Settings.T("Research started: %s. Ready in %d month(s).") % [r.n, r.mo])
	changed.emit()


func open_branch(id: String) -> void:
	for c in CITIES:
		if c.id != id:
			continue
		var lv = int(s.br.get(id, 0))
		var cost = branch_cost(c, lv)
		var need = mini(80, 40 + s.br.size() * 5)
		if s.cash >= cost and lv < 3 and (lv > 0 or s.rep >= need):
			s.cash -= cost
			s.br[id] = lv + 1
			say(("%s branch expanded." if lv else "Your %s branch is open!") % c.n)
			check_goals()
	changed.emit()


func hire_mgr(id: String) -> void:
	s.mgr[id] = 1
	changed.emit()


func feed(k: String) -> bool:
	var p = s.pets[k]
	var c = 6 * K()
	if p.h > 90:
		say(Settings.T("%s isn't hungry right now.") % p.n, false)
		return false
	if s.cash < c:
		say("Not enough cash for pet food.", false)
		return false
	s.cash -= c
	p.h = 100.0
	say(Settings.T("You fill %s's bowl.") % p.n, false)
	changed.emit()
	return true


func pat(k: String) -> void:
	var p = s.pets[k]
	var key = "pat" + k + str(s.m)
	if not s.done.has(key):
		s.done[key] = 1
		s.rep = minf(100, s.rep + 1)
		say(Settings.T("%s loves that. Customers think it's adorable. +1 rep.") % p.n, false)
	else:
		say("%s %s." % [p.n, "wags happily" if k == "dog" else "purrs"], false)


func party_key() -> String:
	return "p%d_%d" % [s.m, day_i()]


func throw_party(kind: String, gid := "") -> void:
	var cost = (400 if kind == "store" else 700) * K()
	if party != null:
		return say("A party is already going!", false)
	if s.done.has(party_key()):
		return say("One party a day. Your neighbours need sleep.", false)
	if s.cash < cost:
		return say("Not enough cash for that party.", false)
	s.cash -= cost
	Sfx.play("pop")
	s.flags.party = 1
	s.done[party_key()] = 1
	party = {"kind": kind, "t": 28.0 if kind == "store" else 32.0, "g": gid, "rev": 0.0, "sold": 0, "guests": 0}
	party.dur = party.t
	if gid != "":
		s.fx.append({"k": "g_" + gid, "v": 1.6, "until": s.m + 1})
	say("Party night! The lights go down and the doors fly open." if kind == "store" else Settings.T("Release party for the new %s album! The lights go down...") % genre(gid).n)
	changed.emit()


# ---------- months ----------
func tick(dt: float) -> void:
	if s.over:
		return
	for k in s.pets:
		var p = s.pets[k]
		p.h = maxf(0.0, p.h - dt * 100.0 / (PACE * 1.5))
		if rd("feeder") and p.h < 35:
			p.h = 100.0
	if party != null:
		party.t -= dt
		if party.t <= 0:
			var rep = 5 if party.kind == "store" else 8
			s.rep = minf(100, s.rep + rep)
			say(Settings.T("The party wraps up: %d guests, %d records, %s. +%d rep.") % [party.guests, party.sold, money(party.rev), rep])
			party = null
	if high > 0:
		high = maxf(0, high - dt)
	if volt > 0:
		volt = maxf(0, volt - dt)
	var d0 = day_i()
	s.mt += dt
	# a chance of a random event around midday, every day
	var rk = "r%d_%d" % [s.m, day_i()]
	if fmod(s.mt, DAY) >= DAY / 2 and not s.done.has(rk):
		s.done[rk] = 1
		if not s.done.has("s" + str(s.m)) and randf() < 0.32:
			random_event()
	if s.mt >= MONTH:
		day_end()
		s.mt -= MONTH
		month_end()
	elif day_i() != d0:
		day_end()


## Which day of the month it is (0, 1, 2) and how far through the day (0 morning .. 1 night).
func daily_bills() -> void:
	var y = year()
	var k = cpi(y)
	var M: Dictionary = s.mon
	var part = 1.0 / DAYS
	var rent = (135.0 + up("bins") * 45.0) * k * (0.8 if perk("lease") else 1.0) * BILL * part * story_rent()
	var wages = 0.0
	for st in STAFF:
		wages += staff(st.id) * st.w
	wages = (wages + s.mgr.size() * MGR_WAGE) * k * (0.8 if perk("union") else 1.0) * BILL * part
	var vinc = vend_day(part)
	var br_net = 0.0
	for c in CITIES:
		var lv = int(s.br.get(c.id, 0))
		if lv == 0:
			continue
		var p = br_est(c, lv, y) * randf_range(0.85, 1.15) * part
		if randf() < (0.02 if s.mgr.has(c.id) else 0.07) * part:
			var loss = absf(br_est(c, lv, y)) * 0.8 + 200 * k * BILL
			p -= loss
			say(Settings.T("Break-in at the %s branch cost %s.") % [c.n, money(loss)])
		s.br_last[c.id] = float(s.br_last.get(c.id, 0.0)) + p if day_i() > 0 else p
		br_net += p
	s.cash += vinc + br_net - rent - wages
	M.rent = float(M.get("rent", 0.0)) + rent
	M.wages = float(M.get("wages", 0.0)) + wages
	M.vend = float(M.get("vend", 0.0)) + vinc
	M.br = float(M.get("br", 0.0)) + br_net
	# reputation drifts toward what the shop deserves (the same pace per minute as before)
	s.rep += (minf(100.0, 15.0 + vibe() * 1.4) - s.rep) * (1.0 - pow(0.97, BILL * part))
	s.rep = clampf(s.rep, 0.0, 100.0)


func day_i() -> int:
	return mini(DAYS - 1, int(s.mt / DAY))


func dayf() -> float:
	return fmod(s.mt, DAY) / DAY


## End of each day: a third of the month's bills and incomes, the club's night, research.
func day_end() -> void:
	daily_bills()
	s.mon.club = float(s.mon.get("club", 0.0)) + club_night()
	if s.res.cur != "":
		s.res.left -= 1
		if s.res.left <= 0:
			for r in RESEARCH:
				if r.id == s.res.cur:
					say(Settings.T("Research complete: %s! %s") % [r.n, r.d])
			s.res.done.append(s.res.cur)
			s.res.cur = ""
	if day_i() != 0 or s.mt >= MONTH:
		save_game()
	changed.emit()


func month_end() -> void:
	var M: Dictionary = s.mon
	var rent = float(M.get("rent", 0.0))
	var wages = float(M.get("wages", 0.0))
	var vinc = float(M.get("vend", 0.0))
	var br_net = float(M.get("br", 0.0))
	var club_net = float(M.get("club", 0.0))
	loan_collect()
	var goods = float(M.get("goods", 0.0))
	# your record label: artists' sales pay out your share at the end of the month
	var lab = LabelBiz.month()
	if lab > 0.0:
		s.cash += lab
		M.label = lab
		say(Settings.T("Label: your artists' record sales paid you %s this month.") % money(lab), false)
	var ncafe = NetCafe.month()
	if NetCafe.N().owned:
		s.cash += ncafe
		say(Settings.T("Canal.net: %s this month.") % (("-" if ncafe < 0 else "+") + money(absf(ncafe))), false)
	var net = M.rev + M.snack + vinc + br_net - rent - wages + club_net - goods + lab + ncafe
	# the Don takes his cut of a good month, if you took his deal
	if s.get("story", {}).get("don", false) and net > 0:
		var cut = net * 0.08
		s.cash -= cut
		net -= cut
		say(Settings.T("Sal stops by for the Don's 8%%: %s.") % money(cut), false)
	s.yr.streak = s.yr.streak + 1 if net > 0 else 0
	s.yr.best = maxi(s.yr.best, s.yr.streak)
	s.last = {"label": date_str(s.m), "rev": M.rev, "sold": M.sold, "rent": rent, "wages": wages, "net": net, "miss": M.miss, "angry": M.angry, "vend": vinc, "br": br_net, "club": club_net, "goods": goods, "lab": lab}
	say(Settings.T("%s: records %s, branches %s, vending %s, stock bought %s, rent & wages %s · net %s") % [date_str(s.m), money(M.rev), money(br_net), money(vinc), money(goods), money(rent + wages), ("-" if net < 0 else "") + money(net)]
		+ (", %s %s" % [s.club.name, money(club_net)] if s.club.owned else ""))
	check_goals()
	month_hints()
	if s.cash < 0:
		s.debt += 1
		if s.debt >= 3:
			don_rescue()
		else:
			say(Settings.T("You're in the red. %d month(s) before the bank takes the keys. Don Vinnie at the Huis van Geluk is always \"happy to help\".") % (3 - s.debt))
	else:
		s.debt = 0
	s.m += 1
	s.mon = new_mon()
	save_game()  # autosave every month
	if s.m >= END_M and not s.endless:
		s.over = true
		s.flags.finished = 1
		say(Settings.T("It's January 2090. %s made it through two decades of future music!") % s.name)
		event("Twenty years of groove", Settings.T("It's January 2090. %s survived two decades of future music. The canal throws you a party.\n\nKeep playing in free play? The years roll on with no end date.") % s.name, [
			["Keep playing (free play)", func():
				s.over = false
				s.endless = true
				return "Free play: the music never stops."],
			["Retire here", func(): return "What a run. Thanks for playing."]])
		save_game()
		changed.emit()
		return
	month_start()
	story_month.emit()
	save_game()
	changed.emit()


## Heatwave season: every July, and August in odd years. The canal goes full Miami:
## teal skies, hot pink sunsets, palm trees and a striped synthwave sun.
func heatwave() -> bool:
	var mo = posmod(int(s.m), 12)
	return mo == 6 or (mo == 7 and int(s.m / 12) % 2 == 1)


func month_start() -> void:
	var y2 = 2070.0 + s.m / 12.0
	if heatwave() and not (posmod(int(s.m), 12) == 7 and int(s.m / 12) % 2 == 1):
		say("HEATWAVE! Amsterdam hits 41 degrees. Somebody wheeled palm trees onto the canal, and the sunsets have gone full neon.")
		heatwave_hits.emit()
	elif heatwave():
		say("The heatwave rolls on into August. Pastel suits and iced synth-caf everywhere.")
	for g in GENRES:
		if g.has("from") and g.from > y2 - 1.0 / 12.0 and g.from <= y2:
			say("New genre: " + g.news)
	if s.m % 12 == 0:
		new_year()
	if s.m % 12 == 3:
		s.done["s" + str(s.m)] = 1
		var c = 150 * K()
		event("King's Day", "The whole city turns orange, and every street along the canals becomes a flea market. Want to set up a record stall out front?", [
			[Settings.T("Run a street stall (%s)") % money(c), func():
				s.cash -= c
				var g = roundf(randf_range(500, 1200) * K())
				s.cash += g
				s.rep += 4
				return Settings.T("You sold old stock from the canal bank all day. +%s, and half the city saw your shop.") % money(g)],
			["Stay inside", func():
				s.fx.append({"k": "visits", "v": 1.1, "until": s.m + 1})
				return "The orange crowds wander in anyway. A busy month."]])
	if s.m % 12 == 9:
		s.fx.append({"k": "visits", "v": 1.15, "until": s.m + 1})
		say("Amsterdam Dance Event week! More shoppers this month.")
	# a robbery once a year: any month, but always by December (none in the first ten months)
	var yi = int(s.m / 12)
	if s.m >= 10 and int(s.flags.get("rob_year", -1)) != yi and randf() < 1.0 / float(12 - posmod(int(s.m), 12)):
		s.flags.rob_year = yi
		s.flags.robbed = 1
		robbery.emit()


func new_year() -> void:
	var done = s.goals.filter(func(g): return g.done).size()
	if s.m > 0:
		say(Settings.T("%d! Last year you finished %d of 3 goals.") % [2070 + s.m / 12, done])
	s.yr = {"sold": 0, "rev": 0.0, "streak": 0, "best": 0}
	var v = visits() * 12
	var g = hot(year())[0]
	s.goals = [
		{"t": Settings.T("Sell %d records this year") % int(roundf(v * 2 / 50) * 50), "k": "sold", "n": roundf(v * 2 / 50) * 50, "done": false},
		{"t": Settings.T("Reach %d reputation") % mini(95, int(s.rep / 5) * 5 + 15), "k": "rep", "n": mini(95, int(s.rep / 5) * 5 + 15), "done": false},
		{"t": "Finish 3 months in a row in profit", "k": "streak", "n": 3, "done": false},
	]
	var av = PERKS.filter(func(p): return not s.perks.has(p.id))
	av.shuffle()
	if av.size() > 0:
		var o = []
		for p in av.slice(0, 3):
			o.append(["%s: %s" % [p.n, p.d], func():
				s.perks.append(p.id)
				return Settings.T("Perk unlocked: %s.") % p.n])
		event(Settings.T("%d: pick a perk") % (2070 + s.m / 12), "A new year, a new trick up your sleeve. Perks last the rest of the game.", o)


func goal_prog(g: Dictionary) -> float:
	match g.k:
		"sold": return s.yr.sold
		"rep": return s.rep
		"streak": return s.yr.best
	return 0


func check_goals() -> void:
	for g in s.goals:
		if not g.done and goal_prog(g) >= g.n:
			g.done = true
			s.goals_done += 1
			var r = roundf(400 * K() * (1 + s.m / 80.0))
			s.cash += r
			s.rep = minf(100, s.rep + 3)
			say(Settings.T("Goal complete: %s! +%s") % [g.t, money(r)])


func random_event() -> void:
	var k = K()
	var ids = s.slots.filter(func(x): return x != null)
	var pick_id = ids.pick_random() if ids.size() > 0 else "rock"
	var evs = [
		func(): event("Canal leak!", Settings.T("Canal water is seeping into the basement, right over your %s stock.") % genre(pick_id).n, [
			[Settings.T("Call a repair bot (%s)") % money(400 * k), func(): s.cash -= 400 * k; return "Patched in seconds. Not a sleeve got wet."],
			["Grab a mop", func():
				var l = int(int(s.stock.get(pick_id, 0)) * 0.4)
				s.stock[pick_id] = int(s.stock.get(pick_id, 0)) - l
				return Settings.T("You saved most of it, but %d records are soaked.") % l]]),
		func(): event("Estate sale haul", Settings.T("A family is selling great-grandpa's huge record collection for %s.") % money(350 * k), [
			["Buy it all", func():
				s.cash -= 350 * k
				for id in ids: s.stock[id] = int(s.stock.get(id, 0)) + 40
				return "Added 40 records to each of your crates."],
			["Pass", func(): return "Somebody else got a great deal."]]),
		func(): event("AI stream host", "The most popular AI host on the music feeds offers to plug your shop.", [
			[Settings.T("Pay for the plug (%s)") % money(250 * k), func(): s.cash -= 250 * k; s.rep += 8; return "Your shop trended for a week. Rep up."],
			["No thanks", func(): return "The AI moves on to a sneaker store."]]),
		func(): event("MegaCorp auto-store", "A fully automated MegaCorp music store just opened down the block. No staff, no soul, very cheap.", [
			[Settings.T("Throw a block party (%s)") % money(600 * k), func(): s.cash -= 600 * k; s.rep += 6; return "Humans, cyborgs and robots all showed up for you."],
			["Ignore them", func(): s.fx.append({"k": "visits", "v": 0.85, "until": s.m + 3}); return "Foot traffic will be down for a few months."]]),
		func(): event("Solar flare warning", "A solar flare is coming. It could fry your electronics.", [
			[Settings.T("Install shielding (%s)") % money(300 * k), func(): s.cash -= 300 * k; return "Shielded. The flare passed without a flicker."],
			["Risk it", func():
				if randf() < 0.5:
					s.cash -= 900 * k
					return Settings.T("The flare fried your register. Repairs: %s.") % money(900 * k)
				return "The flare missed you. Lucky."]]),
		func(): event("Robot rights rally", "A robot rights march is passing your shop. The marchers would love a rest stop.", [
			[Settings.T("Hand out free coolant (%s)") % money(200 * k), func(): s.cash -= 200 * k; s.rep += 5; return "The robots chanted your shop name for three blocks."],
			["Keep the doors shut", func(): s.rep -= 2; return "A few marchers posted angry reviews."]]),
		func(): event("In-store gig", "A local band wants to play a set in your shop on Saturday.", [
			["Host the gig", func():
				s.rep += 5
				if randf() < 0.25:
					s.cash -= 300 * k
					return Settings.T("Packed house! Also one shattered holo-panel (%s).") % money(300 * k)
				return "Packed house and a great night."],
			["Decline", func(): return "Maybe next time."]]),
		func(): event("Record Store Day", "It's Record Store Day! Collectors are queueing down the canal before you even open.", [
			[Settings.T("Order limited pressings (%s)") % money(500 * k), func():
				s.cash -= 500 * k
				s.fx.append({"k": "visits", "v": 1.5, "until": s.m + 1})
				return "The queue goes round the block. Big month ahead."],
			["Just open as usual", func(): s.fx.append({"k": "visits", "v": 1.15, "until": s.m + 1}); return "Still a busy day."]]),
		func(): event("Tourist boat tour", "A canal tour company wants to make your shop a stop on their route, for a fee.", [
			[Settings.T("Sign up (%s)") % money(350 * k), func(): s.cash -= 350 * k; s.fx.append({"k": "visits", "v": 1.25, "until": s.m + 2}); return "Boatloads of tourists for two months."],
			["No thanks", func(): return "The boats glide past."]]),
		func(): event("Bootleggers", "Someone is selling bootleg copies of your bestsellers from a crate on the bridge.", [
			["Report them to the police drones", func(): s.rep += 2; return "The drones swoop in. Order restored."],
			["Ask the Don to handle it", func():
				s.loan += 300 * k
				s.loan_base = float(s.get("loan_base", 0.0)) + 300 * k
				s.rep += 4
				return Settings.T("The bootleggers vanish. The Don adds %s to your tab.") % money(300 * k)]]),
		func(): event("Viral vinyl", "A clip of a customer dancing in your shop is going viral.", [
			[Settings.T("Ride the wave: free stickers (%s)") % money(150 * k), func(): s.cash -= 150 * k; s.rep += 7; return "Your stickers are on every laptop in Amsterdam."],
			["Let it ride", func(): s.rep += 3; return "A nice little bump."]]),
		func(): event("Power cut", "The whole canal block loses power. The street goes dark.", [
			["Run a candlelit acoustic hour", func(): s.rep += 4; return "Magic. People will talk about this one."],
			["Close early", func(): s.fx.append({"k": "visits", "v": 0.8, "until": s.m + 1}); return "A quiet, dark month."]]),
		func(): if pets_home() == "in": event("Cat burglar", "Pixel the cat knocked a stack of rare records off the shelf. One is scratched.", [
			["Sell it as 'pre-loved'", func(): s.cash += 40 * k; return "Someone actually paid extra for the cat story."],
			["Bin it", func(): return "Pixel shows no remorse."]]),
	]
	evs.pick_random().call()


# ---------- Don Vinnie's loans: the vig ----------
const VIG := 0.01  # 1% a month on the balance (12% a year: half a credit card)


## 1% a month on the whole balance you owe (12% a year).
func vig_due() -> float:
	return ceilf(s.loan * VIG)


## Sal comes round for the vig at the end of every month you owe money.
func loan_collect() -> void:
	if s.loan <= 0:
		s.loan = 0.0
		s.loan_base = 0.0
		s.loan_strikes = 0
		return
	if float(s.get("loan_base", 0.0)) <= 0.0:
		s.loan_base = s.loan  # older saves didn't track what was borrowed
	s.loan_base = minf(float(s.loan_base), s.loan)
	var due = vig_due()
	if s.cash >= due:
		s.cash -= due
		s.loan_paid = float(s.get("loan_paid", 0.0)) + due
		say(Settings.T("Sal from the Huis van Geluk collects the vig: %s. You still owe the Don %s.") % [money(due), money(s.loan)], false)
		return
	# can't pay: the vig gets added to the debt, plus a strike
	s.loan += due
	s.loan_strikes = int(s.get("loan_strikes", 0)) + 1
	var k = K()
	match int(s.loan_strikes):
		1:
			event("Sal stops by", Settings.T("Sal leans on your counter. \"The Don's vig was %s. You didn't have it. He added it to your tab. Don't make me come back.\"") % money(due), [["Nod nervously", func(): return Settings.T("You now owe %s.") % money(s.loan)]])
		2:
			var ids = s.slots.filter(func(x): return x != null)
			var hit = ids.pick_random() if ids.size() > 0 else "rock"
			var lost = int(int(s.stock.get(hit, 0)) * 0.5)
			s.stock[hit] = int(s.stock.get(hit, 0)) - lost
			s.rep = maxf(0, s.rep - 5)
			event("A message from the Don", Settings.T("Two of the Don's guys walk in, tip over your %s crate and stomp on %d records. \"Pay the vig.\"") % [genre(hit).n, lost], [["Clean up the mess", func(): return Settings.T("-%d records, -5 rep. You owe %s.") % [lost, money(s.loan)]]])
		_:
			var take = minf(maxf(0, s.cash), s.loan)
			s.cash -= take
			s.loan -= take
			s.rep = maxf(0, s.rep - 10)
			s.loan_strikes = 1
			event("The Don collects", Settings.T("The long black hover-car is back. Don Vinnie empties your till himself: %s. \"We're family, kid. Families pay.\"") % money(take), [["Say nothing", func(): return Settings.T("-10 rep. You still owe %s.") % money(s.loan)]])


func don_rescue() -> void:
	var need = ceilf((-s.cash + 1500 * K()) / 100.0) * 100.0
	event("A visit from Don Vinnie", Settings.T("The bank is about to change your locks. A long black hover-car pulls up outside, and Don Vinnie steps out. \"I like your shop, kid. Let me help. %s. One percent a month. Better than those damn credit card companies, right buddy? Sal comes by to collect.\"") % money(need), [
		[Settings.T("Take the Don's money (%s)") % money(need), func():
			s.cash += need
			s.loan += need
			s.loan_base = float(s.get("loan_base", 0.0)) + need
			s.debt = 0
			return Settings.T("You're back in the black. You owe Don Vinnie %s (%s vig a month). Repay him at the Huis van Geluk.") % [money(s.loan), money(vig_due())]],
		["Refuse, and let the bank take the shop", func():
			s.over = true
			return "\"Your funeral,\" says the Don. The bank changes the locks. Game over."]])


# ---------- saving ----------
var slot := 1


func slot_path(i: int) -> String:
	return "user://groove_save_%d.json" % i


func save_game() -> void:
	s.saved_at = Time.get_unix_time_from_system()
	var path = slot_path(slot)
	# write to a temp file first, keep the previous save as a backup, then swap in
	var f = FileAccess.open(path + ".tmp", FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify(s))
	f.close()
	var dir = DirAccess.open("user://")
	var name = path.get_file()
	if FileAccess.file_exists(path):
		dir.rename(name, name + ".bak")
	dir.rename(name + ".tmp", name)


func slot_info(i: int) -> Dictionary:
	if i == 1 and not FileAccess.file_exists(slot_path(1)) and FileAccess.file_exists(SAVE_PATH):
		DirAccess.rename_absolute(SAVE_PATH, slot_path(1))
	var d = _read_save(slot_path(i))
	if d == null:
		d = _read_save(slot_path(i) + ".bak")
	if d == null:
		return {}
	return {"name": d.get("name", "?"), "date": date_str(int(d.get("m", 0))), "cash": float(d.get("cash", 0)), "at": float(d.get("saved_at", 0)), "played": float(d.get("played", 0))}


## Time played as "12h 05m" (or "8m" under an hour).
func played_str(secs: float) -> String:
	var mins = int(secs / 60.0)
	if mins < 60:
		return "%dm" % mins
	return "%dh %02dm" % [mins / 60, mins % 60]


func latest_slot() -> int:
	var best = 0
	var at = -1.0
	for i in range(1, 4):
		var inf = slot_info(i)
		if not inf.is_empty() and inf.at > at:
			at = inf.at
			best = i
	return best


func has_save() -> bool:
	return latest_slot() > 0


func delete_slot(i: int) -> void:
	if FileAccess.file_exists(slot_path(i)):
		DirAccess.remove_absolute(slot_path(i))


func load_game(i := 0) -> bool:
	if i == 0:
		i = latest_slot()
	if i == 0 or slot_info(i).is_empty():
		return false
	slot = i
	var d = _read_save(slot_path(i))
	if d == null:
		# the save is damaged: fall back to the backup from the previous save
		d = _read_save(slot_path(i) + ".bak")
		if d == null:
			return false
		say("Your save was damaged, so the previous autosave was loaded instead.", false)
	var base = fresh()
	for key in base.keys():
		if not d.has(key):
			d[key] = base[key]
	d.m = int(d.m)
	d.price = int(d.price)
	var nc = new_club()
	for key in nc.keys():
		if not d.club.has(key):
			d.club[key] = nc[key]
	# fill in anything missing one level down too (pets, research, yearly stats, staff...)
	for key in ["pets", "res", "yr", "staff", "mon"]:
		if typeof(d[key]) != TYPE_DICTIONARY:
			d[key] = base[key]
			continue
		for k2 in base[key]:
			if not d[key].has(k2):
				d[key][k2] = base[key][k2]
			elif typeof(base[key][k2]) == TYPE_DICTIONARY and typeof(d[key][k2]) == TYPE_DICTIONARY:
				for k3 in base[key][k2]:
					if not d[key][k2].has(k3):
						d[key][k2][k3] = base[key][k2][k3]
	# holo posters were taken out of the shop: give back what they cost
	if typeof(d.get("up")) == TYPE_DICTIONARY and d.up.has("posters"):
		d.up.erase("posters")
		d.cash = float(d.cash) + roundf(300.0 * PRICE * cpi(2070.0 + int(d.m) / 12.0))
	s = d
	party = null
	changed.emit()
	return true


func _read_save(path: String):
	if not FileAccess.file_exists(path):
		return null
	var f = FileAccess.open(path, FileAccess.READ)
	if f == null:
		return null
	var d = JSON.parse_string(f.get_as_text())
	if typeof(d) != TYPE_DICTIONARY or not d.has("slots"):
		return null
	return d


func new_game(name: String) -> void:
	s = fresh(name if name.strip_edges() != "" else "Groove Records")
	party = null
	high = 0
	new_year()
	changed.emit()
