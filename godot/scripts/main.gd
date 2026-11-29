extends Node2D
## Main scene: scales the 256x144 world up 5x, switches between the shop and
## the street, handles input and walking, and builds the UI panel underneath.

const SCALE := 5.0
const ShopView := preload("res://scripts/shop_view.gd")
const StreetView := preload("res://scripts/street_view.gd")

var world: Node2D
var shop
var street
var speed = 1.0
var paused = true
var pl = {"walk_on": false, "scene": "in", "pos": Vector2(26, 96), "path": [], "act": {}, "face": 0, "moving": false, "walk": 0.0, "seat": -1}

var ui: CanvasLayer
var lbl = {}
var tab = "stock"
var content: VBoxContainer
var toasts: VBoxContainer
var overlay: PanelContainer
var walk_btn: Button
var speed_btns = []
var ui_t = 0.0


func _ready() -> void:
	world = Node2D.new()
	world.scale = Vector2(SCALE, SCALE)
	world.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(world)
	shop = ShopView.new()
	shop.pl = pl
	world.add_child(shop)
	street = StreetView.new()
	street.pl = pl
	street.visible = false
	world.add_child(street)
	_build_ui()
	Game.toast.connect(_on_toast)
	Game.changed.connect(_rebuild)
	_intro()


# ---------- loop ----------
func _process(dt: float) -> void:
	dt = minf(dt, 0.05)
	var running = not paused and overlay == null and not Game.s.over
	if running:
		var d = dt * speed
		Game.tick(d)
		shop.sim(d)
		street.sim(d)
	if pl.walk_on and overlay == null:
		_update_player(dt)
	shop.visible = pl.scene == "in"
	street.visible = pl.scene == "out"
	_hud()
	ui_t += dt
	if ui_t > 1.5:
		ui_t = 0.0
		if not _menu_open():
			_rebuild()


func _update_player(dt: float) -> void:
	var sp = 34.0 * dt
	var k = Vector2(Input.get_axis("ui_left", "ui_right"), Input.get_axis("ui_up", "ui_down"))
	if k != Vector2.ZERO:
		pl.path = []; pl.act = {}; pl.seat = -1
		pl.face = (2 if k.x < 0 else 3) if absf(k.x) > absf(k.y) else (1 if k.y < 0 else 0)
		var np: Vector2 = pl.pos + k.normalized() * sp
		if _ok(np):
			pl.pos = np
		pl.moving = true; pl.walk += dt
		if pl.scene == "in" and k.y < 0 and pl.pos.x >= 228 and pl.pos.y <= 99.5:
			_go_out()
		elif pl.scene == "out" and k.y < 0 and absf(pl.pos.x - street.DOORX) < 8 and pl.pos.y <= 102.5:
			_go_in()
		return
	if pl.path.size() > 0:
		var t: Vector2 = pl.path[0]
		var d: Vector2 = t - pl.pos
		if d.length() > 0.3:
			pl.face = (2 if d.x < 0 else 3) if absf(d.x) > absf(d.y) else (1 if d.y < 0 else 0)
		if d.length() <= sp:
			pl.pos = t
			pl.path.pop_front()
			if pl.path.is_empty():
				_arrive()
		else:
			pl.pos += d.normalized() * sp
		pl.moving = pl.path.size() > 0
		pl.walk += dt
	else:
		pl.moving = false


func _ok(p: Vector2) -> bool:
	if pl.scene == "out":
		return p.x >= 6 and p.x <= street.SW - 6 and p.y >= 102 and p.y <= 122
	return (p.y >= 99 and p.y <= 142 and p.x >= 6 and p.x <= 244) or (p.y >= 95 and p.y < 99 and p.x >= 8 and p.x <= 66)


func _walk_to(r: Dictionary) -> void:
	pl.act = r
	pl.seat = -1
	var t: Vector2 = r.to
	if pl.scene == "in":
		var from_lane: bool = pl.pos.y < 99
		var to_lane = t.y < 99 and t.x < 64
		if from_lane and not to_lane:
			pl.path = [Vector2(64, 96), Vector2(66, 100), t]
		elif not from_lane and to_lane:
			pl.path = [Vector2(66, 100), Vector2(64, 96), Vector2(clampf(t.x, 8, 60), 96)]
		else:
			pl.path = [t]
	else:
		pl.path = [t]


func _arrive() -> void:
	var a: Dictionary = pl.act
	pl.act = {}
	match a.get("act", ""):
		"exit":
			_go_out()
		"door":
			_go_in()
		"crate":
			var id = Game.s.slots[a.i]
			if id == null:
				Game.say("Empty crate. Pick a genre for it in the Stock tab.", false)
			elif Game.buy_crate(id, 1):
				Game.say("You restock the %s crate (+50)." % Game.genre(id).n, false)
		"sit":
			if shop.cust.any(func(o): return o.seat == a.i):
				Game.say("Someone grabbed that chair first.", false)
			else:
				pl.seat = a.i
				Game.say("You sink into the gravity chair. Ahh.", false)


func _go_out() -> void:
	pl.scene = "out"; pl.pos = Vector2(street.DOORX, 104); pl.path = []
	Game.say("You step out onto the canal.", false)


func _go_in() -> void:
	pl.scene = "in"; pl.pos = Vector2(238, 100); pl.path = []


func _unhandled_input(e: InputEvent) -> void:
	if overlay != null:
		return
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		var p: Vector2 = e.position / SCALE
		if p.y > 144:
			return
		if not pl.walk_on:
			Game.say("Tap Walk to move your shopkeeper around.", false)
			return
		_walk_to(shop.click(p) if pl.scene == "in" else street.click(p))
	elif e is InputEventKey and e.pressed and not e.echo:
		if e.keycode == KEY_SPACE:
			_set_speed(0.0 if not paused else speed)
		elif e.keycode == KEY_W:
			_toggle_walk()


func _toggle_walk() -> void:
	pl.walk_on = not pl.walk_on
	pl.scene = "in"; pl.pos = Vector2(26, 96); pl.path = []; pl.seat = -1
	walk_btn.text = "Stop walking" if pl.walk_on else "Walk"
	if pl.walk_on:
		Game.say("Walk mode: nobody gets served while you're away from the register!" if Game.staff("clerk") == 0 else "Walk mode: your clerk bots cover the register.", false)


func _set_speed(v: float) -> void:
	if v == 0.0:
		paused = true
	else:
		paused = false
		speed = v
	for b in speed_btns:
		b.button_pressed = (b.get_meta("v") == 0.0 and paused) or (not paused and b.get_meta("v") == speed)


# ---------- UI ----------
func _btn(t: String, cb: Callable, disabled := false) -> Button:
	var b = Button.new()
	b.text = t
	b.disabled = disabled
	b.custom_minimum_size = Vector2(0, 40)
	b.pressed.connect(cb)
	return b


func _label(t: String, size := 18, color := Color("#e8f4ff")) -> Label:
	var l = Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	return l


func _build_ui() -> void:
	ui = CanvasLayer.new()
	add_child(ui)
	toasts = VBoxContainer.new()
	toasts.position = Vector2(20, 16)
	toasts.custom_minimum_size = Vector2(1240, 0)
	toasts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(toasts)
	var panel = PanelContainer.new()
	panel.position = Vector2(0, 720)
	panel.size = Vector2(1280, 280)
	var sb = StyleBoxFlat.new()
	sb.bg_color = Color("#0e1222")
	sb.border_color = Color("#4ff3ff")
	sb.border_width_top = 3
	sb.content_margin_left = 16; sb.content_margin_right = 16; sb.content_margin_top = 8; sb.content_margin_bottom = 8
	panel.add_theme_stylebox_override("panel", sb)
	ui.add_child(panel)
	var v = VBoxContainer.new()
	panel.add_child(v)
	var hud = HBoxContainer.new()
	hud.add_theme_constant_override("separation", 22)
	v.add_child(hud)
	for k in ["Date", "Cash", "Rep", "Vibe", "Rank"]:
		var box = VBoxContainer.new()
		box.add_child(_label(k, 13, Color("#93a8cc")))
		var l = _label("-", 20, Color("#4ff3ff"))
		box.add_child(l)
		lbl[k] = l
		hud.add_child(box)
	var spacer = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hud.add_child(spacer)
	for pair in [["Pause", 0.0], ["1x", 1.0], ["2x", 2.0], ["4x", 4.0]]:
		var b = _btn(pair[0], _set_speed.bind(pair[1]))
		b.toggle_mode = true
		b.set_meta("v", pair[1])
		speed_btns.append(b)
		hud.add_child(b)
	walk_btn = _btn("Walk", _toggle_walk)
	hud.add_child(walk_btn)
	hud.add_child(_btn("Save", func(): Game.save_game(); Game.say("Game saved.", false)))
	hud.add_child(_btn("New game", _intro.bind(true)))
	var tabs = HBoxContainer.new()
	v.add_child(tabs)
	for t in ["stock", "shop", "staff", "charts"]:
		tabs.add_child(_btn(t.capitalize(), func(): tab = t; _rebuild()))
	var scroll = ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(1240, 150)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(scroll)
	content = VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(content)


func _hud() -> void:
	lbl.Date.text = Game.date_str(Game.s.m)
	lbl.Cash.text = Game.money(Game.s.cash)
	lbl.Cash.add_theme_color_override("font_color", Color("#ff5a6a") if Game.s.cash < 0 else Color("#4ff3ff"))
	lbl.Rep.text = str(int(Game.s.rep))
	lbl.Vibe.text = str(Game.vibe())
	lbl.Rank.text = Game.rank()


func _menu_open() -> bool:
	for n in content.find_children("*", "OptionButton", true, false):
		if n.get_popup().visible:
			return true
	return false


func _row(swatch: Color, title: String, sub: String, buttons: Array) -> void:
	var h = HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	var sw = ColorRect.new()
	sw.color = swatch
	sw.custom_minimum_size = Vector2(22, 22)
	h.add_child(sw)
	var info = VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_child(_label(title, 18))
	if sub != "":
		info.add_child(_label(sub, 14, Color("#93a8cc")))
	h.add_child(info)
	for b in buttons:
		h.add_child(b)
	content.add_child(h)


func _rebuild() -> void:
	if content == null:
		return
	for c in content.get_children():
		c.queue_free()
	var y = Game.year()
	var hs = Game.hot(y)
	var tot = 0.0
	for g in hs:
		tot += Game.pop(g, y)
	match tab:
		"stock":
			var pr = HBoxContainer.new()
			pr.add_child(_label("Pricing:  ", 16))
			for i in 3:
				var b = _btn(Game.PRICES[i].n, Game.set_price.bind(i))
				b.toggle_mode = true
				b.button_pressed = Game.s.price == i
				pr.add_child(b)
			pr.add_child(_label("   LP $%.2f  ·  a crate of 50 costs %s" % [Game.lp(y) * Game.PRICES[Game.s.price].mult, Game.money(Game.crate_cost())], 15, Color("#93a8cc")))
			content.add_child(pr)
			for i in Game.s.slots.size():
				var id = Game.s.slots[i]
				if id == null:
					var ob = OptionButton.new()
					for g in hs:
						if not Game.s.slots.has(g.id):
							ob.add_item("%s (%d%%)" % [g.n, int(Game.pop(g, y) / tot * 100)])
							ob.set_item_metadata(ob.item_count - 1, g.id)
					var fill = _btn("Stock it", func(): if ob.item_count > 0: Game.fill_slot(i, ob.get_item_metadata(ob.selected)))
					_row(Color("#1e2742"), "Empty crate", "Pick a genre to stock", [ob, fill])
				else:
					var g = Game.genre(id)
					var u = int(Game.s.stock.get(id, 0))
					var d = Game.pop(g, y) - Game.pop(g, y - 0.5)
					var trend = "rising" if d > 0.03 else "falling" if d < -0.03 else "steady"
					_row(Color(g.c), g.n, "%d in crate%s · %d%% of demand, %s" % [u, " (low!)" if u < 20 else "", int(Game.pop(g, y) / tot * 100), trend],
						[_btn("+1 crate", func(): Game.buy_crate(id, 1)), _btn("+3", func(): Game.buy_crate(id, 3)), _btn("Clear", Game.clear_slot.bind(i))])
		"shop":
			content.add_child(_label("Vibe %d. More vibe brings more shoppers." % Game.vibe(), 15, Color("#93a8cc")))
			for u in Game.UPGRADES:
				var n = Game.up(u.id)
				var mx = int(u.get("max", 1))
				var c = Game.up_cost(u)
				var owned = n >= mx
				_row(Color("#2f8a5a") if owned else Color("#1e2742"), u.n + (" (%d/%d)" % [n, mx] if mx > 1 else ""), u.d + (" +%d vibe." % u.v if u.v > 0 else ""),
					[_label("Owned", 16, Color("#5dff9a"))] if owned else [_btn("Buy " + Game.money(c), Game.buy_upgrade.bind(u.id), Game.s.cash < c)])
		"staff":
			var k = Game.cpi(y)
			for st in Game.STAFF:
				var n = Game.staff(st.id)
				var bs = []
				if n > 0:
					bs.append(_btn("Let go", Game.fire.bind(st.id)))
				if n < st.max:
					bs.append(_btn("Hire", Game.hire.bind(st.id)))
				_row(Color("#2f8a5a") if n > 0 else Color("#1e2742"), st.n + (" × %d" % n if st.max > 1 else " (hired)" if n > 0 else ""), "%s Wage %s/month." % [st.d, Game.money(st.w * k)], bs)
			content.add_child(_label("You always work the register yourself. Checkout takes %.1fs per customer." % Game.serve_dur(), 14, Color("#93a8cc")))
		"charts":
			content.add_child(_label("What people want, " + Game.date_str(Game.s.m), 16, Color("#c6ff4f")))
			for g in hs:
				var h = HBoxContainer.new()
				var name = _label(g.n, 15)
				name.custom_minimum_size = Vector2(170, 0)
				h.add_child(name)
				var bar = ProgressBar.new()
				bar.max_value = 1.0
				bar.value = Game.pop(g, y) / Game.pop(hs[0], y)
				bar.show_percentage = false
				bar.custom_minimum_size = Vector2(700, 16)
				var fillsb = StyleBoxFlat.new()
				fillsb.bg_color = Color(g.c)
				bar.add_theme_stylebox_override("fill", fillsb)
				h.add_child(bar)
				h.add_child(_label("  %d%%%s" % [int(Game.pop(g, y) / tot * 100), " · in stock" if Game.s.slots.has(g.id) else ""], 14, Color("#93a8cc")))
				content.add_child(h)
			var L: Dictionary = Game.s.last
			if not L.is_empty():
				content.add_child(_label("Last month (%s): sold %d records for %s · rent %s · wages %s · net %s · walked out %d" % [L.label, int(L.sold), Game.money(L.rev), Game.money(L.rent), Game.money(L.wages), Game.money(L.net), int(L.angry)], 14, Color("#93a8cc")))
			for line in Game.s.log:
				content.add_child(_label(line, 13, Color("#93a8cc")))


func _on_toast(msg: String) -> void:
	var p = PanelContainer.new()
	var sb = StyleBoxFlat.new()
	sb.bg_color = Color(0.03, 0.04, 0.08, 0.88)
	sb.border_color = Color("#4ff3ff")
	sb.set_border_width_all(2)
	sb.content_margin_left = 12; sb.content_margin_right = 12; sb.content_margin_top = 4; sb.content_margin_bottom = 4
	p.add_theme_stylebox_override("panel", sb)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var l = _label(msg, 18)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	p.add_child(l)
	toasts.add_child(p)
	while toasts.get_child_count() > 3:
		var old = toasts.get_child(0)
		toasts.remove_child(old)
		old.queue_free()
	get_tree().create_timer(4.5).timeout.connect(p.queue_free)


# ---------- title screen ----------
func _intro(force_new := false) -> void:
	paused = true
	if overlay:
		overlay.queue_free()
	overlay = PanelContainer.new()
	var sb = StyleBoxFlat.new()
	sb.bg_color = Color("#141a2e")
	sb.border_color = Color("#4ff3ff")
	sb.set_border_width_all(3)
	sb.set_content_margin_all(24)
	overlay.add_theme_stylebox_override("panel", sb)
	overlay.position = Vector2(290, 200)
	overlay.custom_minimum_size = Vector2(700, 0)
	ui.add_child(overlay)
	var v = VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	overlay.add_child(v)
	v.add_child(_label("Groove Tycoon", 34, Color("#4ff3ff")))
	var blurb = _label("It's January 2070. Most music gets beamed straight into people's implants, but you've opened a record shop anyway: a narrow old canal house in Amsterdam and two crates of records.", 18)
	blurb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	blurb.custom_minimum_size = Vector2(650, 0)
	v.add_child(blurb)
	var name_row = HBoxContainer.new()
	name_row.add_child(_label("Shop name  ", 18))
	var le = LineEdit.new()
	le.text = "Groove Records"
	le.max_length = 14
	le.custom_minimum_size = Vector2(300, 40)
	name_row.add_child(le)
	v.add_child(name_row)
	var btns = HBoxContainer.new()
	btns.add_theme_constant_override("separation", 12)
	v.add_child(btns)
	btns.add_child(_btn("Open the shop", func(): Game.new_game(le.text); _start()))
	if Game.has_save() and not force_new:
		btns.add_child(_btn("Continue saved game", func(): Game.load_game(); _start()))


func _start() -> void:
	overlay.queue_free()
	overlay = null
	shop.cust.clear(); shop.queue.clear()
	pl.walk_on = false; pl.scene = "in"; pl.pos = Vector2(26, 96)
	walk_btn.text = "Walk"
	_set_speed(1.0)
	Game.say("Doors open! Welcome to %s." % Game.s.name, false)
	_rebuild()
