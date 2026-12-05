extends RefCounted
## What you can do in the other districts: the tram map, the Van Gogh Museum, the Museumplein
## market, the Loods 7 raves, the Neuro Tune tower and the scrap trader.
## Main calls spot() when you walk up to one of these on the street.

const Dj := preload("res://scripts/dj.gd")
const STOP_N := {"canal": "Groove Records (canal)", "wallen": "De Wallen", "edge": "Edge of town", "museum": "Museumplein"}


static func spot(m, id: String) -> void:
	match id:
		"tram": open_tram(m)
		"museum": open_museum(m)
		"market": open_market(m)
		"warehouse": open_warehouse(m)
		"tower": open_tower(m)
		"scrap": open_scrap(m)
		"garage": open_garage(m)


static func fare() -> float:
	return roundf(4.0 * Game.K())


## The tram map: the ring of districts with you on it. A ride costs a fare and a little time.
static func open_tram(m, at_stop := true) -> void:
	var here = String(m.street.district)
	m.popup("City map · tram ring line" if not at_stop else "GVB Tram · ring line", func(v):
		var mp = MapDraw.new()
		mp.here = here
		mp.custom_minimum_size = Vector2(720, 230)
		v.add_child(mp)
		if not at_stop:
			v.add_child(m.label("Walk off either end of a street to reach the next district, or take the tram from a stop (the red T sign).", 15, Color("#93a8cc")))
			v.add_child(m.btn("Close", m.close_popup))
			return
		if m.pl.ride != "":
			v.add_child(m.label("No rides on the tram. Park it first.", 15, Color("#ffd27a")))
		v.add_child(m.label(Settings.T("A ride costs %s and a little time. Your bike or car stays where you parked it.") % Game.money(fare()), 15, Color("#93a8cc")))
		var row = HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		for d in m.street.RING:
			if d == here:
				continue
			row.add_child(m.btn(Settings.T(STOP_N[d]), func():
				if Game.s.cash < fare():
					Game.say("Not enough cash for that.", false)
					Sfx.play("error", -4)
					return
				Game.s.cash -= fare()
				Game.s.mt = minf((Game.day_i() + 1) * Game.DAY - 0.5, Game.s.mt + Game.DAY * 0.03)
				m.close_popup()
				Sfx.play("bike_bell", -6, 0.6)
				m.go_district(d, float(m.street.DIST[d].tram) + 8.0), m.pl.ride != ""))
		v.add_child(row)
		v.add_child(m.btn("Close", m.close_popup)))


## The Van Gogh Museum: a ticket once a month for a bit of inspiration (and reputation).
static func open_museum(m) -> void:
	var k = Game.K()
	var cost = roundf(25.0 * k)
	var key = "vgm_in" + str(Game.s.m)
	m.popup("Van Gogh Museum", func(v):
		v.add_child(m.label("A hologram Vincent waves from the lobby. The Sunflowers glow behind three layers of smart glass.", 16))
		if Game.s.done.has(key):
			v.add_child(m.label("You've already been this month. The guards are starting to recognise you.", 15, Color("#ffd27a")))
			v.add_child(m.btn("Walk the galleries again", func(): m.close_popup(); m.enter_room("vgm")))
		else:
			v.add_child(m.label(Settings.T("A ticket is %s. Walking the galleries gives you ideas for the shop: +2 rep and a few more shoppers this month.") % Game.money(cost), 15, Color("#93a8cc")))
			v.add_child(m.btn(Settings.T("Buy a ticket (%s)") % Game.money(cost), func():
				if Game.s.cash < cost:
					Game.say("Not enough cash for that.", false)
					return
				Game.s.cash -= cost
				Game.s.done[key] = 1
				Game.s.rep = minf(100, Game.s.rep + 2)
				Game.s.fx.append({"k": "visits", "v": 1.04, "until": Game.s.m + 1})
				m.close_popup()
				m.enter_room("vgm")
				m.talk([["Hologram Vincent", ["Colour is everything. Your shop sign could use more yellow.", "I sold one painting in my whole life. You sell records every day. Be proud.", "Night is more alive and richly coloured than the day. Stay open late."].pick_random()]]), Game.s.cash < cost))
		v.add_child(m.btn("Leave", m.close_popup)))


## The Museumplein market: dig through a dealer's crate (a gamble) or grab poffertjes.
static func open_market(m) -> void:
	var k = Game.K()
	var dig = roundf(30.0 * k)
	var key = "mkt" + str(Game.s.m) + "_" + str(Game.day_i())
	m.popup("Museumplein market", func(v):
		v.add_child(m.label("Stalls of flowers, cheese, old cameras and one grumpy record dealer with a single crate marked 'NO REFUNDS'.", 16))
		if Game.s.done.has(key):
			v.add_child(m.label("The dealer waves you off. \"One dig a day. Come back tomorrow.\"", 15, Color("#ffd27a")))
		else:
			v.add_child(m.label(Settings.T("Dig through the crate for %s. Mostly junk, sometimes stock for your shop, now and then a rare pressing.") % Game.money(dig), 15, Color("#93a8cc")))
			v.add_child(m.btn(Settings.T("Dig through the crate (%s)") % Game.money(dig), func():
				if Game.s.cash < dig:
					Game.say("Not enough cash for that.", false)
					return
				Game.s.cash -= dig
				Game.s.done[key] = 1
				var r = randf()
				m.close_popup()
				if r < 0.08:
					var v2 = roundf(140.0 * k)
					Game.s.cash += v2
					Sfx.play("cash")
					Game.say(Settings.T("A first pressing in a plain sleeve! A collector buys it off you on the spot for %s.") % Game.money(v2), false)
				elif r < 0.42:
					var held = Game.s.slots.filter(func(q): return q != null)
					if held.is_empty():
						Game.say("Decent records, but you've got no crate to put them in. You sell them back for half.", false)
						Game.s.cash += roundf(dig * 0.5)
					else:
						var g = held.pick_random()
						Game.s.stock[g] = int(Game.s.stock.get(g, 0)) + 14
						Game.say(Settings.T("Fourteen good %s records. Into the crate they go.") % Game.genre(g).n, false)
				else:
					Game.say(["Scratched polka, a warped yodelling LP and a coaster. Not your day.", "Mouldy sleeves and a Christmas album from 2031. Nothing worth selling.", "The dealer grins. \"No refunds.\" It's all junk."].pick_random(), false)
				Game.changed.emit(), Game.s.cash < dig))
		var pf = roundf(3.0 * k)
		v.add_child(m.btn(Settings.T("Poffertjes with powdered sugar (%s)") % Game.money(pf), func():
			if Game.s.cash >= pf:
				Game.s.cash -= pf
				m.give("waffle", 18.0)
				m.close_popup()
				Game.say("Tiny fluffy pancakes, a mountain of sugar. You get it all over your jacket.", false), Game.s.cash < pf))
		v.add_child(m.btn("Leave", m.close_popup)))


static func _rave_night() -> bool:
	return Game.day_i() == Game.DAYS - 1 and (Game.dayf() > 0.66 or Game.party != null)


## Loods 7: go raving on the last night of the month, or rent the whole warehouse for your own.
static func open_warehouse(m) -> void:
	var k = Game.K()
	var entry = roundf(20.0 * k)
	var rent = roundf(1500.0 * k)
	var key = "rave" + str(Game.s.m)
	var own_key = "rave_own"
	m.popup("Loods 7", func(v):
		if _rave_night():
			v.add_child(m.label("Bass you can feel in your teeth. Lasers, smoke, a thousand people and robots dancing as one.", 16))
			if Game.s.done.has(key):
				v.add_child(m.label("You've already raved this month. Your legs say no.", 15, Color("#ffd27a")))
			else:
				v.add_child(m.label(Settings.T("Entry is %s. Hand out a few shop stickers on the dance floor: +1 rep and more shoppers this month.") % Game.money(entry), 15, Color("#93a8cc")))
				v.add_child(m.btn(Settings.T("Pay and go in (%s)") % Game.money(entry), func():
					if Game.s.cash < entry:
						Game.say("Not enough cash for that.", false)
						return
					Game.s.cash -= entry
					Game.s.done[key] = 1
					Game.s.rep = minf(100, Game.s.rep + 1)
					Game.s.fx.append({"k": "visits", "v": 1.05, "until": Game.s.m + 1})
					Game.high = minf(Game.high, 2)
					m.close_popup()
					Game.say("You dance till the lights come up. Half the floor now knows where your shop is.", false), Game.s.cash < entry))
		else:
			v.add_child(m.label("A roller door, a padlock and a hand-drawn flyer: RAVE · LAST NIGHT OF THE MONTH.", 16))
		var last = int(Game.s.flags.get(own_key, -99))
		v.add_child(m.label(Settings.T("Rent Loods 7 for your own Groove Records rave (%s) and book the line-up: guest DJs bring their crowds, and their fans pay at the door. Needs 40 rep; once every 3 months.") % Game.money(rent), 15, Color("#93a8cc")))
		var why = ""
		if Game.s.rep < 40:
			why = "The promoter laughs. \"Come back when people know your name.\" (40 rep)"
		elif int(Game.s.m) - last < 3:
			why = "The promoter's booked out. Ask again in a few months."
		if why != "":
			v.add_child(m.label(why, 15, Color("#ffd27a")))
		v.add_child(m.btn("Plan a rave", func():
			plan = {"picks": [], "you": false}
			_plan_rave(m), why != ""))
		v.add_child(m.btn("Leave", m.close_popup)))


# ---------- your own rave: booking guest DJs ----------
## Guest DJs for your Loods 7 rave. draw = how many extra ravers they pull (before genre and
## your rep), flake = chance they don't turn up (half the fee comes back). Fees are paid up front.
const GUESTS := [
	{"id": "fox", "n": "DJ Fox", "g": "rock", "fee": 0, "draw": 70, "rep": 0, "flake": 0.0, "d": "Your own resident. Free, if he's on your staff."},
	{"id": "pete", "n": "Static Pete", "g": "punk", "fee": 350, "draw": 70, "rep": 40, "flake": 0.06, "d": "Pirate-radio legend. Loud, cheap, reliable."},
	{"id": "kosmo", "n": "DJ Kosmo", "g": "reggae", "fee": 800, "draw": 120, "rep": 50, "flake": 0.08, "d": "Plays the Lunar Dome every weekend."},
	{"id": "henk", "n": "Hardcore Henk", "g": "gabber", "fee": 1000, "draw": 150, "rep": 55, "flake": 0.2, "d": "200 BPM and a habit of missing his tram."},
	{"id": "moon", "n": "Selector Moonbeam", "g": "synth", "fee": 1300, "draw": 160, "rep": 60, "flake": 0.1, "d": "Floats in from the orbital stations."},
	{"id": "funk", "n": "Funkatron 5000", "g": "soul", "fee": 2100, "draw": 220, "rep": 70, "flake": 0.12, "d": "A chrome funk machine with real horns."},
	{"id": "aura", "n": "AURA-9", "g": "disco", "fee": 3400, "draw": 330, "rep": 85, "flake": 0.15, "d": "The biggest AI headliner on the circuit. A diva."},
]
const RAVE_SLOTS := 3
static var plan := {"picks": [], "you": false}


static func _guest(id: String) -> Dictionary:
	for g in GUESTS:
		if g.id == id:
			return g
	return {}


## How many extra ravers a guest pulls tonight: their draw, scaled by how hot their genre is.
static func _guest_draw(g: Dictionary) -> float:
	var fit = clampf(0.5 + Game.pop(Game.genre(g.g), Game.year()), 0.5, 1.6)
	return float(g.draw) * fit


## Your own closing set: the better your DJ rank, the more people come to see you.
static func _you_draw() -> float:
	return 25.0 + Dj.rank_i() * 40.0


static func _crowd(picks: Array, you: bool) -> float:
	var c = 110.0
	for id in picks:
		c += _guest_draw(_guest(id))
	if you:
		c += _you_draw()
	return minf(1400.0, c * (0.6 + Game.s.rep * 0.006))


static func _plan_cost() -> float:
	var k = Game.K()
	var c = roundf(1500.0 * k)
	for id in plan.picks:
		c += roundf(float(_guest(id).fee) * k)
	return c


static func _plan_rave(m) -> void:
	var k = Game.K()
	var per_head = 10.0 * k  # door plus the bar, per raver
	m.popup("Your rave at Loods 7", func(v):
		v.add_child(m.label(Settings.T("Book up to %d acts. Fees are paid up front, and some acts don't show: then you get half back.") % RAVE_SLOTS, 15, Color("#93a8cc")))
		var list = VBoxContainer.new()
		for g in GUESTS:
			var row = HBoxContainer.new()
			row.add_theme_constant_override("separation", 10)
			var on = plan.picks.has(g.id)
			var avail = Game.s.rep >= float(g.rep) and (g.id != "fox" or Game.staff("dj") > 0)
			var txt = "%s · %s · %s · %s" % [g.n, Settings.T(Game.genre(g.g).n), Game.money(roundf(float(g.fee) * k)) if g.fee > 0 else Settings.T("free"),
				Settings.T("about %d ravers") % roundi(_guest_draw(g))]
			var lb = m.label(txt, 14, Color("#c6ff4f") if on else (Color("#e8f4ff") if avail else Color("#5a6a8a")))
			lb.custom_minimum_size = Vector2(560, 0)
			lb.tooltip_text = Settings.T(g.d)
			row.add_child(lb)
			if on:
				row.add_child(m.btn("Drop", func():
					plan.picks.erase(g.id)
					_plan_rave(m)))
			else:
				var full = plan.picks.size() >= RAVE_SLOTS
				var why = "" if avail else (Settings.T("needs %d rep") % int(g.rep) if Game.s.rep < float(g.rep) else Settings.T("not on your staff"))
				row.add_child(m.btn("Book" if why == "" else why, func():
					plan.picks.append(g.id)
					_plan_rave(m), not avail or full))
			list.add_child(row)
		v.add_child(list)
		var can_you = int(Dj.dj().get("last", -1)) != Dj.tonight()
		var cb = CheckBox.new()
		cb.text = Settings.T("Close the night yourself (your DJ set, about %d ravers)") % roundi(_you_draw())
		cb.button_pressed = bool(plan.you) and can_you
		cb.disabled = not can_you
		cb.toggled.connect(func(x): plan.you = x; _plan_rave(m))
		v.add_child(cb)
		var crowd = _crowd(plan.picks, plan.you and can_you)
		var cost = _plan_cost()
		v.add_child(m.label(Settings.T("Expected crowd: about %d (%d–%d) · takings about %s · cost now %s") % [roundi(crowd), roundi(crowd * 0.85), roundi(crowd * 1.15), Game.money(roundf(crowd * per_head)), Game.money(cost)], 16, Color("#ffd27a")))
		var row2 = HBoxContainer.new()
		row2.add_theme_constant_override("separation", 12)
		row2.add_child(m.btn(Settings.T("Throw the rave (%s)") % Game.money(cost), func(): _throw_rave(m, plan.you and can_you), Game.s.cash < cost))
		row2.add_child(m.btn("Not yet", m.close_popup))
		v.add_child(row2))


static func _throw_rave(m, you: bool) -> void:
	var k = Game.K()
	var cost = _plan_cost()
	if Game.s.cash < cost:
		Game.say("Not enough cash for that.", false)
		return
	Game.s.cash -= cost
	Game.s.flags["rave_own"] = int(Game.s.m)
	var showed = []
	var lines = []
	var refund = 0.0
	for id in plan.picks:
		var g = _guest(id)
		if randf() < float(g.flake):
			refund += roundf(float(g.fee) * k * 0.5)
			lines.append(Settings.T("%s didn't show. Half the fee comes back.") % g.n)
		else:
			showed.append(id)
	var crowd = roundf(_crowd(showed, you) * randf_range(0.85, 1.15))
	var takings = roundf(crowd * 10.0 * k)
	Game.s.cash += takings + refund
	var rep = minf(10.0, 2.0 + crowd / 90.0)
	Game.s.rep = minf(100.0, Game.s.rep + rep)
	Game.s.fx.append({"k": "visits", "v": 1.0 + minf(0.3, crowd / 2500.0), "until": Game.s.m + 1})
	for id in showed:
		var g = _guest(id)
		if int(g.draw) >= 100:
			Game.s.fx.append({"k": "g_" + String(g.g), "v": 1.2, "until": Game.s.m + 2})
	var net = takings + refund - cost
	Sfx.play("cash")
	m.punch(0.05)
	m.popup("Loods 7 · tonight", func(v):
		v.add_child(m.label("Your name in lasers across the ceiling. People queue to the canal. The whole city will be in the shop this month.", 16))
		var acts = []
		for id in showed:
			acts.append(_guest(id).n)
		if you:
			acts.append(Settings.T("you"))
		v.add_child(m.label(Settings.T("Line-up: %s") % (", ".join(acts) if not acts.is_empty() else Settings.T("just the house sound system")), 15, Color("#ff4fd8")))
		for ln in lines:
			v.add_child(m.label(ln, 15, Color("#ff8a8a")))
		v.add_child(m.label(Settings.T("%d ravers · takings %s · costs %s · net %s · rep +%.1f") % [int(crowd), Game.money(takings + refund), Game.money(cost), Game.money(net), rep], 16, Color("#c6ff4f") if net >= 0 else Color("#ffd27a")))
		if you:
			v.add_child(m.btn("Take the decks for the closing set", func():
				m.close_popup()
				Dj.play_at(m, "Loods 7")))
		else:
			v.add_child(m.btn("Done", m.close_popup)))


## The Neuro Tune tower lobby: a receptionist bot, and a look at what you're up against.
static func open_tower(m) -> void:
	var sold = Game.s.get("story", {}).get("ending", "") == "sold"
	if sold:
		m.talk([["Reception bot", "WELCOME BACK, FORMER OWNER. YOUR OLD SHOP IS NOW EXPERIENCE HUB 112. ENJOY."]])
		return
	m.enter_room("neuro")


## The scrap trader: a bulk lot of used records, cheap, but you don't get to choose the genre.
static func open_scrap(m) -> void:
	var cost = roundf(Game.crate_cost() * 0.55)
	var key = "scrap" + str(Game.s.m)
	m.popup("Scrap & Vinyl", func(v):
		v.add_child(m.label("\"Bulk lot, mate. Fifty records, half price. What's in it? Surprise.\"", 16))
		if Game.s.done.has(key):
			v.add_child(m.label("\"That's all I've got till next month.\"", 15, Color("#ffd27a")))
		else:
			v.add_child(m.label(Settings.T("%s for 50 records of a random genre. One lot a month.") % Game.money(cost), 15, Color("#93a8cc")))
			v.add_child(m.btn(Settings.T("Buy the lot (%s)") % Game.money(cost), func():
				if Game.s.cash < cost:
					Game.say("Not enough cash for that.", false)
					return
				var pool = Game.GENRES.filter(func(g): return float(g.get("from", 0.0)) <= Game.year())
				var g = pool.pick_random()
				Game.s.cash -= cost
				Game.spend_goods(cost)
				Game.s.done[key] = 1
				Game.s.stock[g.id] = int(Game.s.stock.get(g.id, 0)) + 50
				Game.changed.emit()
				m.close_popup()
				Game.say(Settings.T("Fifty %s records. Put them in a crate in the Stock tab.") % g.n, false), Game.s.cash < cost))
		v.add_child(m.btn("Leave", m.close_popup)))


## The ring map drawn in the tram popup: four stops on a loop, you blinking on yours.
class MapDraw extends Control:
	var here := "canal"
	var t := 0.0
	const POS := {"canal": Vector2(0.5, 0.2), "wallen": Vector2(0.82, 0.5), "edge": Vector2(0.5, 0.82), "museum": Vector2(0.18, 0.5)}
	const COL := {"canal": "#4ff3ff", "wallen": "#ff2846", "edge": "#ffb24f", "museum": "#ffd24f"}
	func _process(dt: float) -> void:
		t += dt
		queue_redraw()
	func _draw() -> void:
		var c = size / 2.0
		var r = Vector2(size.x * 0.26, size.y * 0.3)
		draw_rect(Rect2(Vector2.ZERO, size), Color("#0a0e1c"))
		var pts = PackedVector2Array()
		for i in 49:
			var a = TAU * i / 48.0
			pts.append(c + Vector2(cos(a) * r.x, sin(a) * r.y))
		draw_polyline(pts, Color("#1a5a8a"), 10.0)
		draw_polyline(pts, Color("#2a8ad0"), 3.0)
		var f = ThemeDB.fallback_font
		for d in POS:
			var p = Vector2(POS[d].x * size.x, POS[d].y * size.y)
			var a = (p - c)
			p = c + Vector2(r.x * signf(a.x) if absf(a.x) > absf(a.y) * 2 else 0.0, r.y * signf(a.y) if absf(a.y) * 2 > absf(a.x) else 0.0)
			draw_circle(p, 13, Color("#05060c"))
			draw_circle(p, 10, Color(COL[d]))
			if d == here and int(t * 3) % 2 == 0:
				draw_arc(p, 17, 0, TAU, 24, Color.WHITE, 3)
			var nm = Settings.T(STOP_N[d])
			var tw = f.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x
			var off = Vector2(-tw / 2.0, -22) if p.y < c.y else Vector2(-tw / 2.0, 36) if p.y > c.y + 5 else (Vector2(22, 7) if p.x > c.x else Vector2(-tw - 22, 7))
			draw_string(f, p + off, nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color.WHITE if d == here else Color("#93a8cc"))


# ---------- the mechanic: Garage Pistons at the edge of town ----------
static func repair_cost() -> float:
	return roundf(float(Game.s.get("car_dmg", 0.0)) * 9.0 * Game.K())


static func tow_cost() -> float:
	return roundf(180.0 * Game.K())


static func open_garage(m) -> void:
	var dmg = float(Game.s.get("car_dmg", 0.0))
	var has_car = m.street.my_car() != null
	m.popup("Garage Pistons", func(v):
		v.add_child(m.label("A robot mechanic slides out from under a car on a creeper. \"Rattles? Smoke? Mystery noises? I fix all three. Mostly.\"", 16))
		if not has_car:
			v.add_child(m.label("You don't have a car. The robot looks disappointed.", 15, Color("#93a8cc")))
		elif dmg < 1.0:
			v.add_child(m.label("Your car is in perfect shape. \"Come back when you've hit something.\"", 15, Color("#5dff9a")))
		else:
			var c = repair_cost()
			v.add_child(m.label(Settings.T("Damage: %d%%. The robot sucks air through its teeth. Repair: %s.") % [int(dmg), Game.money(c)], 15, Color("#ffd27a")))
			v.add_child(m.btn(Settings.T("Fix it (%s)") % Game.money(c), func():
				if Game.s.cash < c:
					return
				Game.s.cash -= c
				Game.s.car_dmg = 0.0
				Sfx.play("buy")
				m.close_popup()
				Game.say("Panels hammered out, bonnet closed, a new bumper. Good as new. The robot polishes the bonnet with its elbow.", false), Game.s.cash < c))
		v.add_child(m.btn("Leave", m.close_popup)))


## The car is wrecked: tow it to the garage and get it fixed in one go (or leave it for now).
static func tow_offer(m) -> void:
	var t = tow_cost()
	var c = repair_cost()
	m.popup("The car won't start", func(v):
		v.add_child(m.label(Settings.T("Dead. Not even the radio comes on. A tow truck to Garage Pistons and a full repair: %s.") % Game.money(t + c), 16))
		v.add_child(m.btn(Settings.T("Call the tow truck (%s)") % Game.money(t + c), func():
			if Game.s.cash < t + c:
				return
			Game.s.cash -= t + c
			m.close_popup()
			Game.say("You call Garage Pistons. A flatbed is on its way, orange light spinning.", false)
			m.street.start_tow(func():
				Game.s.car_dmg = 0.0
				Game.say("Garage Pistons towed your car away and fixed it. It's waiting outside the garage at the edge of town.", false)), Game.s.cash < t + c))
		v.add_child(m.btn("Leave it for now", m.close_popup)))
