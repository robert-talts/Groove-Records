extends RefCounted
## Canal.net, the internet cafe on the canal: a side business you can buy. It runs on its own and
## pays out (or costs you) at the end of every month. Hire a manager or it only makes 60% of its
## takings. Upgrades: more PCs, a faster connection, gaming chairs and a snack bar.
## State lives in Game.s.netcafe. Game calls month() at the end of every month.

const REP_NEEDED := 50.0
const MAX_PCS := 30
const NETS := [
	{"n": "Copper DSL", "f": 0.65, "bill": 150.0, "cost": 0.0, "d": "Crackly and slow. Players rage-quit."},
	{"n": "Fibre", "f": 0.85, "bill": 300.0, "cost": 20000.0, "d": "Proper speed. Downloads finish before the snacks run out."},
	{"n": "Quantum fibre", "f": 1.0, "bill": 500.0, "cost": 45000.0, "d": "Zero lag. The pro teams start practising here."},
	{"n": "Neural mesh", "f": 1.15, "bill": 800.0, "cost": 90000.0, "d": "Faster than thought. People queue round the block."},
]
const PRICES := [["Cheap", 2.0, 1.15], ["Normal", 3.0, 1.0], ["Pricey", 5.0, 0.7]]
const HOURS := 420.0  # open hours a month


static func N() -> Dictionary:
	if not Game.s.has("netcafe") or typeof(Game.s.netcafe) != TYPE_DICTIONARY:
		Game.s.netcafe = {"owned": false, "pcs": 15, "net": 0, "chairs": false, "snacks": false, "mgr": false, "price": 1, "last": {}, "total": 0.0}
	return Game.s.netcafe


static func buy_cost() -> float:
	return roundf(350000.0 * Game.K() / 50.0) * 50.0


static func pcs_cost() -> float:
	return roundf(15000.0 * Game.K() / 50.0) * 50.0


static func net_cost(i: int) -> float:
	return roundf(float(NETS[i].cost) * Game.K() / 50.0) * 50.0


static func chairs_cost() -> float:
	return roundf(15000.0 * Game.K() / 50.0) * 50.0


static func snacks_cost() -> float:
	return roundf(20000.0 * Game.K() / 50.0) * 50.0


static func wage() -> float:
	return roundf(900.0 * Game.K())


## How busy the PCs are (0..1): the connection, the chairs, your rep and the price all count.
static func usage() -> float:
	var n = N()
	var u = 0.18 * float(NETS[int(n.net)].f) * (1.25 if n.chairs else 1.0) * (0.7 + Game.s.rep / 150.0) * float(PRICES[int(n.price)][2])
	return clampf(u, 0.02, 0.95)


## One month's numbers, before random events: takings, costs and net.
static func forecast() -> Dictionary:
	var n = N()
	var k = Game.K()
	var pcs = int(n.pcs)
	var rev = pcs * HOURS * usage() * float(PRICES[int(n.price)][1]) * k
	if n.snacks:
		rev *= 1.15
	if not n.mgr:
		rev *= 0.6  # nobody minding the place: crashed PCs, kids sneaking in, a till that doesn't add up
	var costs = 1200.0 * k + pcs * 35.0 * k + float(NETS[int(n.net)].bill) * k + (wage() if n.mgr else 0.0)
	return {"rev": rev, "costs": costs, "net": rev - costs}


static func buy() -> void:
	var c = buy_cost()
	var n = N()
	if n.owned or Game.s.cash < c or Game.s.rep < REP_NEEDED:
		return
	Game.s.cash -= c
	n.owned = true
	Sfx.play("buy")
	Game.say("Canal.net is yours. Kees hands over the keys, a box of spare mice and a warning about PC 7.", false)
	Game.changed.emit()


static func upgrade(what: String) -> void:
	var n = N()
	var c = 0.0
	match what:
		"pcs":
			if int(n.pcs) >= MAX_PCS:
				return
			c = pcs_cost()
		"net":
			if int(n.net) >= NETS.size() - 1:
				return
			c = net_cost(int(n.net) + 1)
		"chairs":
			if n.chairs:
				return
			c = chairs_cost()
		"snacks":
			if n.snacks:
				return
			c = snacks_cost()
	if Game.s.cash < c:
		return
	Game.s.cash -= c
	match what:
		"pcs": n.pcs = int(n.pcs) + 5
		"net": n.net = int(n.net) + 1
		"chairs": n.chairs = true
		"snacks": n.snacks = true
	Sfx.play("buy")
	Game.changed.emit()


## Month end: the cafe's takings minus its bills, with the odd surprise. Returns the net.
static func month() -> float:
	var n = N()
	if not n.owned:
		return 0.0
	var f = forecast()
	var rev = float(f.rev) * randf_range(0.85, 1.15)
	var note = ""
	var r = randf()
	if r < 0.08:
		rev *= 1.4
		note = Settings.T("A gaming tournament packed the place out.")
	elif r < 0.14:
		rev *= 0.7
		note = Settings.T("A virus went round the PCs; half the month was spent reinstalling.")
	elif r < 0.18 and not n.mgr:
		rev *= 0.5
		note = Settings.T("With no one in charge, the place was closed half the time.")
	var net = rev - float(f.costs)
	n.last = {"rev": rev, "costs": f.costs, "net": net, "note": note, "m": Game.s.m}
	n.total = float(n.total) + net
	return net


## The management rows, used by the menu page and the counter.
static func page(m, into = null) -> void:
	var n = N()
	var box = into if into != null else m.content
	if not n.owned:
		box.add_child(m.label("Canal.net isn't yours. Kees, the owner, would sell it: visit the counter.", 16))
		return
	var f = forecast()
	box.add_child(m.label(Settings.T("Canal.net · %d PCs · %s · %d%% busy") % [int(n.pcs), Settings.T(NETS[int(n.net)].n), roundi(usage() * 100.0)], 18, Color("#4ff3ff")))
	box.add_child(m.label(Settings.T("Forecast per month: takings %s, bills %s, net %s") % [Game.money(f.rev), Game.money(f.costs), ("-" if float(f.net) < 0 else "") + Game.money(f.net)], 15, Color("#5dff9a") if float(f.net) >= 0 else Color("#ff8a8a")))
	if not n.last.is_empty():
		var L = n.last
		box.add_child(m.label(Settings.T("Last month: takings %s, bills %s, net %s") % [Game.money(L.rev), Game.money(L.costs), ("-" if float(L.net) < 0 else "") + Game.money(L.net)] + ((" · " + L.note) if L.note != "" else ""), 15, Color("#93a8cc")))
	var row = func(title: String, sub: String, b: Button):
		var h = HBoxContainer.new()
		h.add_theme_constant_override("separation", 12)
		var v = VBoxContainer.new()
		v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		v.add_child(m.label(title, 16, Color("#ffd27a")))
		var s = m.label(sub, 13, Color("#93a8cc"))
		s.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(s)
		h.add_child(v)
		h.add_child(b)
		box.add_child(h)
	# manager
	row.call(Settings.T("Manager: %s") % (Settings.T("hired") if n.mgr else Settings.T("none")),
		Settings.T("Wage %s a month. Without one the cafe only makes 60%% of its takings.") % Game.money(wage()),
		m.btn("Fire the manager" if n.mgr else "Hire a manager", func(): n.mgr = not n.mgr; Game.changed.emit()))
	# price
	var pb = m.btn(Settings.T("Rate: %s (%s/h)") % [Settings.T(PRICES[int(n.price)][0]), Game.money(float(PRICES[int(n.price)][1]) * Game.K())], func():
		n.price = (int(n.price) + 1) % PRICES.size(); Game.changed.emit())
	row.call("Hourly rate", "Cheaper hours fill more seats; pricey ones empty the room.", pb)
	# PCs
	var full = int(n.pcs) >= MAX_PCS
	row.call(Settings.T("PCs: %d of %d") % [int(n.pcs), MAX_PCS], "Five more gaming rigs. Each one adds power to the bill.",
		m.btn("Full" if full else Settings.T("+5 PCs (%s)") % Game.money(pcs_cost()), func(): upgrade("pcs"), full or Game.s.cash < pcs_cost()))
	# connection
	var top = int(n.net) >= NETS.size() - 1
	var nx = NETS[mini(int(n.net) + 1, NETS.size() - 1)]
	row.call(Settings.T("Connection: %s") % Settings.T(NETS[int(n.net)].n), Settings.T(NETS[int(n.net)].d) if top else Settings.T("Next: %s. %s") % [Settings.T(nx.n), Settings.T(nx.d)],
		m.btn("Fastest there is" if top else Settings.T("Upgrade (%s)") % Game.money(net_cost(int(n.net) + 1)), func(): upgrade("net"), top or Game.s.cash < net_cost(int(n.net) + 1)))
	row.call("Gaming chairs", "Racing-style seats. People stay longer: +25% busy.",
		m.btn("Installed" if n.chairs else Settings.T("Buy (%s)") % Game.money(chairs_cost()), func(): upgrade("chairs"), n.chairs or Game.s.cash < chairs_cost()))
	row.call("Snack & energy-drink bar", "Crisps, noodles and neon drinks: +15% takings.",
		m.btn("Open" if n.snacks else Settings.T("Buy (%s)") % Game.money(snacks_cost()), func(): upgrade("snacks"), n.snacks or Game.s.cash < snacks_cost()))


## The counter inside the cafe: buy the place, or manage it.
static func counter(m) -> void:
	var n = N()
	m.popup("Canal.net", func(v):
		if not n.owned:
			var c = buy_cost()
			v.add_child(m.label(Settings.T("Kees, the owner, looks up from a game of Starfall 7. \"Twenty years I've run this place. I want to see daylight. It's yours for %s. Thirty rigs max, a dodgy connection, and the best regulars in Amsterdam.\"") % Game.money(c), 16))
			if Game.s.rep < REP_NEEDED:
				v.add_child(m.label(Settings.T("\"Come back when people know your name.\" (needs %d rep)") % int(REP_NEEDED), 15, Color("#ffd27a")))
			v.add_child(m.label("Owning it: it runs itself and pays out every month. Hire a manager, set the hourly rate, and upgrade the PCs, the connection, the chairs and the snack bar.", 14, Color("#93a8cc")))
			var h = HBoxContainer.new()
			h.add_theme_constant_override("separation", 12)
			h.add_child(m.btn(Settings.T("Buy it (%s)") % Game.money(c), func(): buy(); m.close_popup(), Game.s.cash < c or Game.s.rep < REP_NEEDED))
			h.add_child(m.btn("Not now", m.close_popup))
			v.add_child(h)
			return
		page(m, v)
		v.add_child(m.btn("Close", m.close_popup)))
