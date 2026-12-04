extends RefCounted
## What you can do in the other districts: the tram map, the Van Gogh Museum, the Museumplein
## market, the Loods 7 raves, the Neuro Tune tower and the scrap trader.
## Main calls spot() when you walk up to one of these on the street.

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
		v.add_child(m.label(Settings.T("Rent Loods 7 for your own Groove Records rave: %s. A huge crowd, +8 rep and a big boost in shoppers for a month. Needs 40 rep; once every 3 months.") % Game.money(rent), 15, Color("#93a8cc")))
		var why = ""
		if Game.s.rep < 40:
			why = "The promoter laughs. \"Come back when people know your name.\" (40 rep)"
		elif int(Game.s.m) - last < 3:
			why = "The promoter's booked out. Ask again in a few months."
		if why != "":
			v.add_child(m.label(why, 15, Color("#ffd27a")))
		v.add_child(m.btn(Settings.T("Rent the warehouse (%s)") % Game.money(rent), func():
			if Game.s.cash < rent:
				Game.say("Not enough cash for that.", false)
				return
			Game.s.cash -= rent
			Game.s.flags[own_key] = int(Game.s.m)
			Game.s.rep = minf(100, Game.s.rep + 8)
			Game.s.fx.append({"k": "visits", "v": 1.2, "until": Game.s.m + 1})
			m.close_popup()
			Sfx.play("cash")
			m.punch(0.05)
			Game.say("Your name in lasers across the ceiling. People queue to the canal. The whole city will be in the shop this month.", false), why != "" or Game.s.cash < rent))
		v.add_child(m.btn("Leave", m.close_popup)))


## The Neuro Tune tower lobby: a receptionist bot, and a look at what you're up against.
static func open_tower(m) -> void:
	var sold = Game.s.get("story", {}).get("ending", "") == "sold"
	var lines = [["Reception bot", "WELCOME TO NEURO TUNE. MUSIC, DIRECT TO YOUR CORTEX. DO YOU HAVE AN APPOINTMENT?"],
		["You", "Just looking."],
		["Reception bot", ["THE 80TH FLOOR STREAMS TO FOUR BILLION HEADS. YOUR SHOP HAS... CRATES. HOW QUAINT.", "MS VANE IS IN A MEETING. SHE IS ALWAYS IN A MEETING.", "PLEASE DO NOT TOUCH THE HOLOGRAPHIC FICUS."].pick_random()]]
	if sold:
		lines = [["Reception bot", "WELCOME BACK, FORMER OWNER. YOUR OLD SHOP IS NOW EXPERIENCE HUB 112. ENJOY."]]
	m.talk(lines)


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
			Game.s.car_dmg = 0.0
			Sfx.play("honk", -2, 0.8)
			m.close_popup()
			Game.say("A tow truck rattles up, hooks the car and drags it off. By evening it's back, fixed, and parked where you left it.", false), Game.s.cash < t + c))
		v.add_child(m.btn("Leave it for now", m.close_popup)))
