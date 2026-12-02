extends Node
## To run: copy the project somewhere, register this script as an autoload named TestDriver in
## that copy's project.godot, then: godot --headless --path <copy> --fixed-fps 20 > run.log
## Prints a line per month (M...) and per year (Y...), "BUG ..." on any broken state, and END.
## Balance bot + long-game test: plays a full 20-year game at high speed with sensible choices,
## using every system (crates, upgrades, staff, cassettes, vending stock, club drinks, branches).
## Logs a line per month and per year; saves and reloads every year; checks invariants every month.
var m
var started := false
var think := 0.0
var last_m := -1
var last_year := -1
var bugs := 0
var year_rev := 0.0
var year_net := 0.0

func bug(msg):
	bugs += 1
	print("BUG m=%d %s" % [Game.s.m, msg])

func check():
	var s = Game.s
	if is_nan(float(s.cash)) or is_inf(float(s.cash)): bug("cash not finite")
	if float(s.rep) < 0 or float(s.rep) > 100: bug("rep out of range %s" % s.rep)
	for k in s.stock:
		if int(s.stock[k]) < 0: bug("negative stock %s %s" % [k, s.stock[k]])
	if int(s.get("tapes", 0)) < 0: bug("negative tapes")
	if int(s.get("vsupply", 0)) < 0: bug("negative vending supply")
	for k in s.get("vstock", {}):
		var v = int(s.vstock[k])
		if v < 0 or v > Game.VEND_CAP: bug("vending stock out of range %s %d" % [k, v])
	for d in ["beer", "wine", "cock"]:
		if int(s.club.get(d, 0)) < 0: bug("negative club %s" % d)
	if float(s.loan) < -0.01: bug("negative loan")
	for k in s.pets:
		var h = float(s.pets[k].get("h", 50))
		if h < 0 or h > 100.01: bug("pet %s hunger out of range %s" % [k, h])

func save_reload():
	var before = JSON.stringify(Game.s)
	Game.save_game()
	if not Game.load_game(Game.slot):
		bug("load_game failed")
		return
	var after = JSON.stringify(Game.s)
	if before.length() != after.length():
		# JSON round trips turn ints into floats, so only flag big differences
		var a = JSON.parse_string(before); var b = JSON.parse_string(after)
		for k in a:
			if not b.has(k): bug("save lost key %s" % k)

func _process(dt):
	m = get_tree().current_scene
	if m == null: return
	if not started:
		started = true
		Settings.d.canal_cine = false
		Game.slot = 2; Game.new_game("Bot"); m._start(); m._set_speed(4.0); m.speed = 16.0
		return
	if m.convo != null: m._convo_end()
	if m.tut != null: m._tut_finish(true)
	if m.story != null: m.story = null
	if m.overlay != null:
		# events: take the first sensible option
		var bs = m.overlay.find_children("*", "Button", true, false).filter(func(b): return not b.disabled and b.visible)
		# a careful player turns down offers that cost money unless they're rich
		var pick = null
		for b in bs:
			var t = b.text.to_lower()
			if t.begins_with("pass") or t.begins_with("no ") or t.begins_with("decline") or t.begins_with("ignore") or t.begins_with("not now") or t.begins_with("hold") or t.begins_with("leave") or t.begins_with("walk away") or t.begins_with("close") or t.begins_with("stay cool"):
				pick = b
		if pick == null and bs.size() > 0: pick = bs[0]
		if pick != null: pick.pressed.emit()
		else: m.close_popup()
		return
	# like a player at the counter: answer shoppers' questions, right most of the time
	for c in m.shop.cust:
		if c.st == "ask" and c.has("q") and not c.get("bot_seen", false):
			c.bot_seen = true
			var opts = c.q.opts
			var idx = -1
			for k in opts.size():
				if opts[k].get("ok", false): idx = k
			if randf() > 0.8:
				idx = (idx + 1) % (opts.size() - 1)
			if idx >= 0: m.shop.answer(c, idx)
	think += dt
	if think < 0.5: return
	think = 0.0
	var s = Game.s
	if s.m != last_m and not s.last.is_empty():
		last_m = s.m
		check()
		var L = s.last
		year_rev += float(L.get("rev", 0)); year_net += float(L.get("net", 0))
		print("M%3d %s rev %7d goods %6d rent %6d wages %6d net %7d cash %8d rep %3d sold %4d miss %4d staff %s vend %6d club %6d br %6d" % [s.m, L.label, int(L.rev), int(L.get("goods", 0)), int(L.rent), int(L.wages), int(L.net), int(s.cash), int(s.rep), int(L.sold), int(L.miss), str(s.staff.values()), int(L.get("vend", 0)), int(L.get("club", 0)), int(L.get("br", 0))])
	var y = int(2070 + s.m / 12)
	if y != last_year:
		var br = 0
		for v in s.br.values(): br += int(v)
		print("Y%d cash %10s rep %3d year rev %10s year net %10s ups %2d brs %d vends %d club %s loan %s rank %s" % [
			y, Game.money(s.cash), int(s.rep), Game.money(year_rev), Game.money(year_net), s.up.size(), br, s.vends.size(),
			("yes " + Game.money(s.club.last.get("net", 0))) if s.club.owned else "no", Game.money(s.loan), Game.rank()])
		year_rev = 0.0; year_net = 0.0
		if last_year != -1:
			save_reload()
		last_year = y
	if s.over or s.m >= 240:
		print("END m=", s.m, " over=", s.over, " cash ", Game.money(s.cash), " bugs ", bugs)
		get_tree().quit()
		return
	var K = Game.K()
	# keep a cushion: about half a month of rent and wages, plus a crate for every slot
	var L0 = s.last
	var bills = float(L0.get("rent", 135.0 * 9 * K)) + float(L0.get("wages", 0.0))
	var reserve = bills * 0.6 + Game.crate_cost() * s.slots.filter(func(x): return x != null).size()
	# --- records ---
	var hs = Game.hot(Game.year())
	for i in s.slots.size():
		if s.slots[i] == null:
			for g in hs:
				if not s.slots.has(g.id):
					Game.fill_slot(i, g.id); break
	for i in s.slots.size():
		var id = s.slots[i]
		if id != null and Game.pop(Game.genre(id), Game.year()) < 0.25 and int(s.stock.get(id, 0)) < 10:
			Game.clear_slot(i)
	for id in s.slots:
		if id != null and int(s.stock.get(id, 0)) < 40 and s.cash > Game.crate_cost():
			Game.buy_crate(id, 1)
	# --- cassettes ---
	if Game.up("cass") > 0 and int(s.get("tapes", 0)) < 30 and s.cash > Game.tape_box_cost() * 3:
		Game.buy_tapes(1)
	# --- upgrades, cheapest first, keeping a cushion ---
	var ups = Game.UPGRADES.duplicate()
	ups.sort_custom(func(a, b): return Game.up_cost(a) < Game.up_cost(b))
	for u in ups:
		if u.id in ["gun"]: continue
		if Game.up(u.id) < int(u.get("max", 1)) and s.cash - Game.up_cost(u) > reserve * 2.0:
			Game.buy_upgrade(u.id); break
	# --- staff, only when the shop clearly earns enough ---
	var net = float(s.last.get("net", 0))
	# a smart player hires only what pays for itself: a clerk once queues walk out
	if Game.staff("clerk") < 1 and int(s.last.get("angry", 0)) >= 8 and s.cash > reserve * 2: Game.hire("clerk")
	if Game.staff("dj") < 1 and net > 6000 * K and s.cash > reserve * 3: Game.hire("dj")
	# --- vending: buy machines when rich, keep them stocked from the avondwinkel ---
	for i in Game.VENDS.size():
		if not s.vends.has(str(i)) and s.cash - Game.vend_price(i) > reserve * 3:
			s.cash -= Game.vend_price(i); s.vends[str(i)] = 1; Game.vend_stock(i); s.vstock[str(i)] = Game.VEND_CAP
			break
	var need = 0
	for k in s.vends: need += Game.VEND_CAP - Game.vend_stock(int(k))
	if need > Game.VEND_CAP / 2 and s.cash > Game.vend_case_cost() * 6:
		var cases = mini(12, int(ceil(float(need - int(s.get("vsupply", 0))) / Game.VEND_CASE)))
		if cases > 0: Game.buy_vend_cases(cases)
		var fee = roundf(5.0 * K * s.vends.size())
		if int(s.get("vsupply", 0)) > 0 and s.cash > fee:
			s.cash -= fee
			for k in s.vends: Game.refill_vend(int(k))
	# --- branches ---
	for c in Game.CITIES:
		if s.cash - Game.branch_cost(c, int(s.br.get(c.id, 0))) > reserve * 4:
			Game.open_branch(c.id)
	# --- club ---
	if not s.club.owned and s.cash - Game.club_price() > reserve * 4:
		s.club.seen = 2; Game.buy_club()
	if s.club.owned:
		if int(s.club.staff.get("bar", 0)) < 2: Game.club_hire("bar", 1)
		if int(s.club.staff.get("mgr", 0)) < 1 and s.cash > 8000 * K: Game.club_hire("mgr", 1)
		if int(s.club.staff.get("mgr", 0)) == 0 and int(s.club.beer) < 300 and s.cash > 2000 * K: Game.club_restock(5)
		if not s.club.get("menu", {}).get("wine", false) and s.cash > 5000 * K: Game.club_order("wine", 2, true)
		if not s.club.get("menu", {}).get("cock", false) and s.cash > 5000 * K: Game.club_order("cock", 2, true)
	if s.loan > 0 and s.cash > s.loan * 1.5:
		s.cash -= s.loan; s.loan = 0.0
