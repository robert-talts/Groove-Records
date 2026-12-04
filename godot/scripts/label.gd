extends RefCounted
## Groove Records, the label: sign local artists for a fee, then keep a share of their record
## sales every month. The scout only gives a range for an artist's talent, so every signing is a
## gamble. Fans grow with talent and fade when a genre goes out of style; albums cost studio time
## and bring a few months of buzz if they don't flop; contracts run three years.
## State lives in Game.s.label. Game calls month() at the end of every month.

const FIRST := ["Neon", "Static", "Velvet", "Chrome", "Holo", "Canal", "Lunar", "Tulip", "Midnight", "Binary", "Dike", "Rain", "Vondel", "Neuro", "Pixel", "Gracht"]
const LAST := ["Kids", "Bram", "Hanna", "Sisters", "Collective", "Ghosts", "Club", "Machine", "Riot", "Choir", "Daan", "Lotte", "Unit", "Lovers", "Sound System", "Fenna"]
const CONTRACT := 36
const REP_NEEDED := 35.0
const ALBUM_GAP := 12


static func L() -> Dictionary:
	if not Game.s.has("label") or typeof(Game.s.label) != TYPE_DICTIONARY:
		Game.s.label = {"on": false, "artists": [], "scout": [], "scout_m": -1, "total": 0.0, "last": 0.0}
	return Game.s.label


static func found_cost() -> float:
	return roundf(3000.0 * Game.K() / 50.0) * 50.0


static func found() -> void:
	var c = found_cost()
	if L().on or Game.s.cash < c or Game.s.rep < REP_NEEDED:
		return
	Game.s.cash -= c
	L().on = true
	Sfx.play("buy")
	Game.say(Settings.T("Groove Records is a label now. A rubber stamp, a logo and a filing cabinet in the back. Time to find some talent."), false)
	Game.changed.emit()


static func _fee(stars: float) -> float:
	return roundf((600.0 + 450.0 * pow(stars, 1.7)) * Game.K() / 50.0) * 50.0


## Three local acts the scout found this month (a new batch every month).
static func scout() -> Array:
	var S = L()
	if int(S.scout_m) == int(Game.s.m) and not S.scout.is_empty():
		return S.scout
	var y = Game.year()
	var gs = Game.hot(y).slice(0, 6)
	var out = []
	var r = RandomNumberGenerator.new()
	r.seed = int(Game.s.m) * 7919 + 31
	for i in 3:
		var roll = r.randf()
		var t = 1 if roll < 0.3 else 2 if roll < 0.6 else 3 if roll < 0.82 else 4 if roll < 0.95 else 5
		var lo = clampi(t - r.randi_range(0, 1), 1, 5)
		var hi = clampi(t + r.randi_range(0, 1), 1, 5)
		var mid = (lo + hi) / 2.0
		var g = gs[r.randi() % gs.size()]
		out.append({"name": "%s %s" % [FIRST[r.randi() % FIRST.size()], LAST[r.randi() % LAST.size()]], "g": g.id, "t": t,
			"lo": lo, "hi": hi, "fee": _fee(mid), "share": clampf(0.48 - mid * 0.06 + r.randf_range(-0.04, 0.04), 0.15, 0.45),
			"fans": float(t * 80 + r.randi() % 120)})
	# Bas the busker, once you've helped him out, asks to be on your label (a friend's price)
	var q = Game.s.get("quests", {})
	if int(q.get("record", 0)) >= 3 and not Game.s.flags.has("bas_label"):
		out[0] = {"name": "Bas the busker", "g": "rock", "t": 4, "lo": 3, "hi": 5, "fee": roundf(_fee(4.0) * 0.5 / 50.0) * 50.0,
			"share": 0.3, "fans": 260.0, "bas": true}
	S.scout = out
	S.scout_m = int(Game.s.m)
	return out


static func sign(i: int) -> void:
	var S = L()
	var c = scout()
	if i < 0 or i >= c.size() or c[i].is_empty():
		return
	var a: Dictionary = c[i]
	if Game.s.cash < float(a.fee) or S.artists.size() >= max_artists():
		return
	Game.s.cash -= float(a.fee)
	if a.get("bas", false):
		Game.s.flags.bas_label = 1
	S.artists.append({"name": a.name, "g": a.g, "t": a.t, "share": a.share, "fans": a.fans, "months": CONTRACT,
		"buzz": 0, "album": -99, "units": 0, "inc": 0.0, "total": 0.0})
	c[i] = {}
	Sfx.play("coin")
	Game.say(Settings.T("You sign %s. They grin all the way through the paperwork.") % a.name, false)
	Game.changed.emit()


## The roster grows with your reputation.
static func max_artists() -> int:
	return 2 + int(Game.s.rep / 25.0)


static func album_cost(a: Dictionary) -> float:
	return roundf((800.0 + 300.0 * int(a.t)) * Game.K() / 50.0) * 50.0


static func record_album(i: int) -> void:
	var S = L()
	if i < 0 or i >= S.artists.size():
		return
	var a: Dictionary = S.artists[i]
	var c = album_cost(a)
	if Game.s.cash < c or int(Game.s.m) - int(a.album) < ALBUM_GAP:
		return
	Game.s.cash -= c
	a.album = int(Game.s.m)
	var q = randf_range(0.4, 1.4) * (0.6 + int(a.t) * 0.15)
	a.fans = float(a.fans) + int(a.t) * 120.0 * q
	if q >= 0.75:
		a.buzz = 4
		Game.say(Settings.T("%s's new album lands. The canal can't stop humming it: four months of buzz.") % a.name, false)
	else:
		a.buzz = 1
		Game.say(Settings.T("%s's album comes out to polite silence. A few new fans, no buzz to speak of.") % a.name, false)
	Game.changed.emit()


static func resign_cost(a: Dictionary) -> float:
	return roundf((600.0 + float(a.fans) * 3.0) * Game.K() / 50.0) * 50.0


static func resign(i: int) -> void:
	var S = L()
	if i < 0 or i >= S.artists.size():
		return
	var a: Dictionary = S.artists[i]
	var c = resign_cost(a)
	if Game.s.cash < c or int(a.months) > 3:
		return
	Game.s.cash -= c
	a.months = int(a.months) + CONTRACT
	Game.say(Settings.T("%s signs for another three years.") % a.name, false)
	Game.changed.emit()


static func drop(i: int) -> void:
	var S = L()
	if i < 0 or i >= S.artists.size():
		return
	var a = S.artists[i]
	S.artists.remove_at(i)
	Game.say(Settings.T("You let %s go. No hard feelings, mostly.") % a.name, false)
	Game.changed.emit()


## End of the month: every artist sells records and you get your share.
static func month() -> float:
	var S = L()
	if not S.on:
		if Game.s.rep >= REP_NEEDED:
			Game.hint("label", Settings.T("You're known on the canal now. Start your own record label in the Label tab and sign local artists for a share of their sales."))
		return 0.0
	var y = Game.year()
	var total = 0.0
	var gone = []
	for a in S.artists:
		var g = Game.genre(a.g)
		var p = Game.pop(g, y)
		var t = int(a.t)
		a.fans = maxf(20.0, float(a.fans) * (1.0 + (t - 3) * 0.03 + randf_range(-0.05, 0.05) - (0.04 if p < 0.3 else 0.0)))
		var roll = randf()
		if roll < 0.04:
			a.fans = float(a.fans) * 1.5
			Game.say(Settings.T("%s's single is all over the canal radio. Fans are pouring in.") % a.name, false)
		elif roll < 0.07:
			a.fans = float(a.fans) * 0.6
			Game.say(Settings.T("%s got into a fight with a robot bouncer and it's all over the feeds. Fans are drifting off.") % a.name, false)
		var units = int(float(a.fans) * 0.3 * p * (0.6 + Game.s.rep / 100.0) * (2.5 if int(a.buzz) > 0 else 1.0))
		var inc = units * Game.lp(y) * float(a.share)
		a.units = units
		a.inc = inc
		a.total = float(a.total) + inc
		a.buzz = maxi(0, int(a.buzz) - 1)
		a.months = int(a.months) - 1
		total += inc
		if int(a.months) <= 0:
			gone.append(a)
	for a in gone:
		S.artists.erase(a)
		Game.say(Settings.T("%s's contract ran out. They've signed with a bigger label.") % a.name, false)
	S.total = float(S.total) + total
	S.last = total
	return total


static func _stars(n: int) -> String:
	return Settings.T("%d/5 stars") % n


## The Label tab.
static func page(m) -> void:
	var S = L()
	var k = Game.K()
	if not S.on:
		m._note("Start Groove Records the label: sign local artists for a fee up front, then keep a share of every record they sell. Talent is only a guess until they're signed, fans come and go with the trends, and contracts run three years.", Color("#93a8cc"))
		var can = Game.s.rep >= REP_NEEDED
		m._row(Color("#ff4fd8"), "Groove Records (the label)", Settings.T("Costs %s · needs %d rep (you have %d)") % [Game.money(found_cost()), int(REP_NEEDED), int(Game.s.rep)],
			[m.btn(Settings.T("Start the label (%s)") % Game.money(found_cost()), func(): found(), not can or Game.s.cash < found_cost())])
		return
	m.content.add_child(m.label(Settings.T("Groove Records label · %d of %d artists · last month %s · all time %s") % [S.artists.size(), max_artists(), Game.money(float(S.last)), Game.money(float(S.total))], 16, Color("#ff4fd8")))
	if S.artists.is_empty():
		m._note("No artists yet. Sign someone the scout found below.", Color("#93a8cc"))
	for i in S.artists.size():
		var a: Dictionary = S.artists[i]
		var g = Game.genre(a.g)
		var since = int(Game.s.m) - int(a.album)
		var sub = Settings.T("%s · %d fans · sold %d last month · your %d%% = %s · %d months left") % [_stars(int(a.t)), int(a.fans), int(a.units), roundi(float(a.share) * 100), Game.money(float(a.inc)), int(a.months)]
		if int(a.buzz) > 0:
			sub += Settings.T(" · album buzz")
		var btns = [m.btn(Settings.T("Record an album (%s)") % Game.money(album_cost(a)), record_album.bind(i), Game.s.cash < album_cost(a) or since < ALBUM_GAP)]
		if int(a.months) <= 3:
			btns.append(m.btn(Settings.T("Re-sign (%s)") % Game.money(resign_cost(a)), resign.bind(i), Game.s.cash < resign_cost(a)))
		btns.append(m.btn("Drop", drop.bind(i)))
		m._row(Color(g.c), "%s · %s" % [a.name, g.n], sub, btns)
	m.content.add_child(m.label("Scouted this month", 16, Color("#c6ff4f")))
	var full = S.artists.size() >= max_artists()
	var c = scout()
	for i in c.size():
		var a: Dictionary = c[i]
		if a.is_empty():
			continue
		var g = Game.genre(a.g)
		var guess = _stars(int(a.lo)) if int(a.lo) == int(a.hi) else Settings.T("%d-%d stars") % [int(a.lo), int(a.hi)]
		m._row(Color(g.c), "%s · %s" % [a.name, g.n], Settings.T("Scout's guess: %s · %d fans · asks %s up front · you keep %d%% of sales") % [guess, int(a.fans), Game.money(float(a.fee)), roundi(float(a.share) * 100)],
			[m.btn(Settings.T("Sign (%s)") % Game.money(float(a.fee)), sign.bind(i), full or Game.s.cash < float(a.fee))])
	if full:
		m._note(Settings.T("Your roster is full. More reputation means room for more artists (every 25 rep)."), Color("#ffd27a"))
	m._note("Each month your artists' record sales pay you your share. Talent is only the scout's guess until you sign them. Fans grow with talent and album buzz, and drift off when their genre goes out of style. Albums need a year between them.", Color("#93a8cc"))
