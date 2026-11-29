extends Node
## Groove Tycoon game state: data tables, economy, months and saving.
## Autoloaded as "Game".

signal changed
signal toast(msg: String)

const MONTH := 60.0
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
]

const UPGRADES := [
	{"id": "bins", "n": "Extra crates", "d": "+2 crate slots for more genres. Rent goes up a bit.", "c": 600, "v": 0, "max": 3},
	{"id": "posters", "n": "Holo posters", "d": "Glowing gig posters that loop little animations.", "c": 300, "v": 4},
	{"id": "stereo", "n": "Bass resonators", "d": "Wall-mounted speakers that make the floor hum.", "c": 500, "v": 5},
	{"id": "lava", "n": "Gravity lounge", "d": "Five floating chairs. Shoppers sit down and chill.", "c": 600, "v": 6},
	{"id": "fish", "n": "Neon aquarium", "d": "A wall tank of glowing fish. Very calming.", "c": 800, "v": 4},
	{"id": "neon", "n": "Holo sign", "d": "A spinning holographic record in the window.", "c": 900, "v": 7},
	{"id": "booth", "n": "Neural listening pod", "d": "Preview albums straight into your brain: +7% buy chance.", "c": 1200, "v": 8},
]

const STAFF := [
	{"id": "clerk", "n": "Clerk bot", "d": "Covers the register and speeds up checkout.", "w": 220, "max": 3},
	{"id": "buyer", "n": "Buyer AI", "d": "Auto-orders a crate whenever a bin drops below 20.", "w": 260, "max": 1},
	{"id": "dj", "n": "DJ Fox", "d": "Fox-head DJ behind his own decks. +8 vibe.", "w": 180, "max": 1},
]

const PRICES := [
	{"n": "Bargain", "mult": 0.85, "buy": 1.1, "vis": 1.12},
	{"n": "Fair", "mult": 1.0, "buy": 1.0, "vis": 1.0},
	{"n": "Premium", "mult": 1.2, "buy": 0.82, "vis": 0.9},
]

const MON := ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]

var s: Dictionary = {}
var _color_cache = {}


func _ready() -> void:
	s = fresh()


# ---------- helpers ----------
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
	return ("-$" if n < 0 else "$") + t + out


func date_str(m: int) -> String:
	return "%s %d" % [MON[m % 12], 2070 + int(m / 12)]


func year() -> float:
	return 2070.0 + (s.m + s.mt / MONTH) / 12.0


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
	return lerpk(g.k, y)


func hot(y: float) -> Array:
	var a = GENRES.filter(func(g): return pop(g, y) > 0.0)
	a.sort_custom(func(x, z): return pop(x, y) > pop(z, y))
	return a


func cpi(y: float) -> float:
	return 1.0 + (y - 2070.0) * 0.11


func lp(y: float) -> float:
	return 4.0 + (y - 2070.0) * 0.25


func up(id: String) -> int:
	return int(s.up.get(id, 0))


func staff(id: String) -> int:
	return int(s.staff.get(id, 0))


func vibe() -> int:
	var v = 0
	for u in UPGRADES:
		if up(u.id) > 0:
			v += int(u.v)
	if staff("dj") > 0:
		v += 8
	return v


func visits() -> float:
	return (24.0 + s.rep * 0.5 + vibe() * 1.2) * PRICES[s.price].vis


func crate_cost() -> float:
	return 50.0 * lp(year()) * 0.45


func serve_dur() -> float:
	return 2.6 / (1.0 + staff("clerk") * 0.9)


func up_cost(u: Dictionary) -> float:
	return u.c * cpi(year()) * (1.0 + up(u.id) * 0.5 if u.id == "bins" else 1.0)


func rank() -> String:
	var r = [[0, "Garage Hopeful"], [3, "Underground Upstart"], [7, "Scene Staple"], [12, "Cult Favourite"],
		[18, "Regional Sensation"], [25, "National Headliner"], [33, "Galactic Superstar"], [42, "Hall of Famer"]]
	var out = r[0][1]
	for x in r:
		if s.goals_done >= x[0]:
			out = x[1]
	return out


# ---------- state ----------
func new_mon() -> Dictionary:
	return {"rev": 0.0, "sold": 0, "miss": 0, "angry": 0}


func fresh(name := "Groove Records") -> Dictionary:
	return {
		"v": 1, "name": name, "m": 0, "mt": 0.0, "cash": 2500.0, "rep": 25.0, "price": 1,
		"slots": ["rock", "soul", null, null], "stock": {"rock": 150, "soul": 150},
		"up": {}, "staff": {"clerk": 0, "buyer": 0, "dj": 0}, "mon": new_mon(), "last": {},
		"log": [], "debt": 0, "total_sold": 0, "goals_done": 0, "over": false,
	}


func say(msg: String, log_it := true) -> void:
	toast.emit(msg)
	if log_it:
		s.log.push_front(date_str(s.m) + ": " + msg)
		if s.log.size() > 12:
			s.log.resize(12)


# ---------- actions ----------
func buy_crate(id: String, n: int) -> bool:
	var c = crate_cost() * n
	if s.cash < c:
		say("Not enough cash for that.", false)
		return false
	s.cash -= c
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
	s.up[id] = up(id) + 1
	if id == "bins":
		s.slots.append(null)
		s.slots.append(null)
	say(u.n + " installed.")
	changed.emit()


func hire(id: String) -> void:
	for st in STAFF:
		if st.id == id and staff(id) < st.max:
			s.staff[id] = staff(id) + 1
			say("Hired: " + st.n + ".")
	changed.emit()


func fire(id: String) -> void:
	s.staff[id] = maxi(0, staff(id) - 1)
	changed.emit()


func set_price(i: int) -> void:
	s.price = i
	changed.emit()


# ---------- months ----------
func tick(dt: float) -> void:
	if s.over:
		return
	s.mt += dt
	if s.mt >= MONTH:
		s.mt -= MONTH
		month_end()


func month_end() -> void:
	var y = year()
	var k = cpi(y)
	var M: Dictionary = s.mon
	var rent = (120.0 + up("bins") * 40.0) * k
	var wages = 0.0
	for st in STAFF:
		wages += staff(st.id) * st.w
	wages *= k
	s.cash -= rent + wages
	s.rep += (minf(100.0, 15.0 + vibe() * 1.4) - s.rep) * 0.03
	s.rep = clampf(s.rep, 0.0, 100.0)
	var net: float = M.rev - rent - wages
	s.last = {"label": date_str(s.m), "rev": M.rev, "sold": M.sold, "rent": rent, "wages": wages, "net": net, "miss": M.miss, "angry": M.angry}
	if net > 0:
		s.goals_done += 1 if int(s.m) % 3 == 2 else 0
	say("%s: records %s, rent & wages %s, net %s" % [date_str(s.m), money(M.rev), money(rent + wages), money(net)])
	if s.cash < 0:
		s.debt += 1
		if s.debt >= 3:
			s.over = true
			say("Three months in the red. The bank changed the locks. Game over.")
			changed.emit()
			return
		say("You're in the red. %d month(s) before the bank takes the keys." % (3 - s.debt))
	else:
		s.debt = 0
	s.m += 1
	s.mon = new_mon()
	var y2 = 2070.0 + s.m / 12.0
	for g in GENRES:
		if g.has("from") and g.from > y2 - 1.0 / 12.0 and g.from <= y2:
			say("New genre: " + g.news)
	if s.m >= END_M:
		s.over = true
		say("It's January 2090. You made it through two decades of future music!")
	save_game()
	changed.emit()


# ---------- saving ----------
func save_game() -> void:
	var f = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(s))


func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)


func load_game() -> bool:
	if not has_save():
		return false
	var f = FileAccess.open(SAVE_PATH, FileAccess.READ)
	var d = JSON.parse_string(f.get_as_text())
	if typeof(d) != TYPE_DICTIONARY or not d.has("slots"):
		return false
	var base = fresh()
	for key in base.keys():
		if not d.has(key):
			d[key] = base[key]
	d.m = int(d.m)
	d.price = int(d.price)
	s = d
	changed.emit()
	return true


func new_game(name: String) -> void:
	s = fresh(name if name.strip_edges() != "" else "Groove Records")
	changed.emit()
