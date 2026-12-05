extends Node2D
## Main scene: scales the 256x144 world up 5x, switches between the shop, the
## street, the casino and the houseboat, handles input and walking, pop-ups and
## events, and builds the UI panel underneath.

const SCALE := 5.0
const ShopView := preload("res://scripts/shop_view.gd")
const StreetView := preload("res://scripts/street_view.gd")
const CasinoView := preload("res://scripts/casino_view.gd")
const ParkView := preload("res://scripts/park_view.gd")
const Districts := preload("res://scripts/districts.gd")
const Dj := preload("res://scripts/dj.gd")
const LabelBiz := preload("res://scripts/label.gd")
const Newsstand := preload("res://scripts/newsstand.gd")
const NetCafe := preload("res://scripts/netcafe.gd")
const MusicScript := preload("res://scripts/music.gd")
const ClubView := preload("res://scripts/club_view.gd")
const HboatView := preload("res://scripts/hboat_view.gd")
const Rooms := preload("res://scripts/rooms.gd")
const GigCut := preload("res://scripts/gig_cut.gd")
const Launch := preload("res://scripts/launch.gd")
const Activities := preload("res://scripts/activities.gd")
const Lighting := preload("res://scripts/lighting.gd")
const Cutscene := preload("res://scripts/cutscene.gd")
const UiArt := preload("res://scripts/ui_art.gd")
const PALETTE := ["#05060c", "#0e1222", "#141824", "#1c2232", "#2a3446", "#3a4458", "#5a6478", "#7a8aa0", "#9aa6b8", "#c8d0dc", "#e8f4ff", "#14103c", "#2a1038", "#5a1e70", "#3a1a6a", "#b48cff", "#ff4fd8", "#ff6ab0", "#c83aa8", "#7a1a3a", "#4ff3ff", "#2a8ad8", "#1a5aa0", "#0e1630", "#78c8ff", "#5a8cff", "#c6ff4f", "#5dff9a", "#2f8a3a", "#1e4a2a", "#ffe24f", "#ffd27a", "#ffb24f", "#ff8a3d", "#e0883a", "#ff4f6a", "#c8102e", "#6a0814", "#8a5a36", "#5a3a22", "#3a2214", "#b07a3a", "#e8dcc0", "#f1c27d", "#c68642", "#8d5524", "#7fa8c0", "#2a4a5a"]

const UI_FONT := preload("res://art/fonts/vt323.woff2")
const PIX_FONT := preload("res://art/fonts/press_start_2p.woff2")

## Post-processing for the game area: neon bloom, a slight colour fringe, and the high effect.
const POST_SHADER := """
shader_type canvas_item;
uniform sampler2D screen_texture : hint_screen_texture, filter_linear;
uniform float bloom = 0.65;
uniform float chroma = 1.0;
uniform float high = 0.0;
uniform bool pal_on = true;
uniform float pal_mix = 0.6;
uniform float cell = 5.0;
uniform vec3 pal[48];
const float bayer[16] = {0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0};
vec3 bright(vec2 uv) {
	vec3 c = texture(screen_texture, uv).rgb;
	float m = max(c.r, max(c.g, c.b));
	return c * smoothstep(0.5, 0.95, m);
}
void fragment() {
	vec2 uv = SCREEN_UV;
	uv.x += sin(uv.y * 28.0 + TIME * 2.2) * 0.006 * high;
	vec2 px = SCREEN_PIXEL_SIZE;
	float ca = chroma * px.x * 1.3 * (0.3 + length(uv - 0.5) * 1.6);
	vec3 col = vec3(texture(screen_texture, uv + vec2(ca, 0.0)).r, texture(screen_texture, uv).g, texture(screen_texture, uv - vec2(ca, 0.0)).b);
	vec2 cp = floor(FRAGCOORD.xy / cell);
	vec3 b = vec3(0.0);
	for (int i = 0; i < 12; i++) {
		float a = float(i) * 0.5236;
		vec2 o = vec2(cos(a), sin(a));
		b += bright(uv + o * px * 5.0) + bright(uv + o * px * 12.0) * 0.7 + bright(uv + o * px * 24.0) * 0.4;
	}
	col += b / 25.0 * bloom;
	if (pal_on) {
		int bi = int(mod(cp.x, 4.0)) + int(mod(cp.y, 4.0)) * 4;
		vec3 c = col + (bayer[bi] / 16.0 - 0.47) * 0.022;
		float best = 1e9;
		vec3 bc = c;
		for (int i = 0; i < 48; i++) {
			vec3 d = c - pal[i];
			float dd = dot(d * d, vec3(2.0, 4.0, 3.0));
			if (dd < best) { best = dd; bc = pal[i]; }
		}
		col = mix(col, bc, pal_mix);
	}
	vec3 tint = 0.5 + 0.5 * cos(6.2831 * (TIME * 0.15 + vec3(0.0, 0.33, 0.67)));
	col = mix(col, col * (0.6 + tint * 0.9), 0.35 * high);
	COLOR = vec4(col, 1.0);
}
"""

## Canal water: reflects what is just above the water line, with moving ripples.
const WATER_SHADER := """
shader_type canvas_item;
uniform sampler2D screen_texture : hint_screen_texture, filter_nearest;
void fragment() {
	float per = dFdy(SCREEN_UV.y) / max(dFdy(UV.y), 1e-6);
	float line = SCREEN_UV.y - UV.y * per;
	float d = SCREEN_UV.y - line;
	float wob = sin(SCREEN_UV.y * 420.0 + TIME * 3.0) * 0.0025 + sin(SCREEN_UV.y * 130.0 - TIME * 1.7) * 0.0015;
	vec3 base = texture(screen_texture, SCREEN_UV + vec2(wob * 0.5, 0.0)).rgb;
	vec3 refl = texture(screen_texture, vec2(SCREEN_UV.x + wob, line - d * 1.1)).rgb;
	float fade = clamp(1.0 - UV.y * 0.85, 0.0, 1.0);
	float glint = step(0.996, fract(sin(dot(floor(SCREEN_UV * vec2(320.0, 90.0)) + floor(TIME * 2.0), vec2(12.9898, 78.233))) * 43758.5453));
	COLOR = vec4(mix(base, refl * vec3(0.7, 0.85, 1.05), 0.42 * fade) + glint * 0.25, 1.0);
}
"""


var world: Node2D
var shop
var street
var casino
var park
var club
var club_tab: Button
var club_prev_station := -1
var thump_t := 0.0
var hboat
var room          # the walk-in rooms: lecture hall, Van Gogh gallery, Neuro Tune lobby
var room_sub: Label
var gig  # the comic-book intro before a live band night
var club_gain_on := false
var room_from := 0.0
var room_slide := -1
var room_beat := -1
var act
var speed := 1.0
var paused := true
var smoke_t := 0.0
var puffs := []
var pl := {"walk_on": false, "scene": "in", "pos": Vector2(26, 96), "path": [], "act": {}, "face": 0, "moving": false, "walk": 0.0, "seat": -1, "ride": "", "drive": false, "dance": false, "spd": 0.0, "coast": Vector2.ZERO}

var ui: CanvasLayer
var lbl := {}
var tab := "stock"
var content: VBoxContainer
var toasts: VBoxContainer
var overlay: PanelContainer
var walk_btn: Button
var dance_btn: Button
var hp_btn: Button
var smoke_btn: Button
var music_btn: Button
var radio_row: HBoxContainer
var radio_lbl: Label
var speed_btns := []
var ui_t := 0.0
var events := []
var post_rect: ColorRect
var water_rect: ColorRect
var hl: CanvasLayer
var toys
const Toys := preload("res://scripts/toys.gd")
const Quests := preload("res://scripts/quests.gd")
const Story := preload("res://scripts/story.gd")
var hud_panel: PanelContainer  # the menu screen: stats, radio, tabs and their pages
var top_bar: PanelContainer     # the slim strip along the top while you play
var play_radio: PanelContainer  # the radio strip under it: station buttons and what's playing
var play_radio_lbl: Label
var fox_deck = null             # DJ Fox's own deck, playing in the shop while the radio is off
var fox_stopped := false        # you asked him to give it a rest
var fox_scr_t := 9.0            # seconds to his next scratch
var fox_scr_left := 0.0
var menu_on := false
var tlbl := {}
var tab_btns := {}
var fox_mix_t := 25.0  # seconds until DJ Fox's next live move on the shop music
var side: Node2D
var world_base := Vector2.ZERO
## Zoom on the world view (1x, 1.5x, 2x), centred on the shopkeeper; the +/- buttons set it.
var zoom := 1.0
var zoom_box: HBoxContainer
var kmh_box: PanelContainer
var kmh_lbl: Label
var engine
const EngineAudio := preload("res://scripts/engine_audio.gd")
var fx_on := true
var fx_btn: Button
var theme: Theme
var fx_layer: Node2D
var lighting
var fade_rect: ColorRect
var last_scene := ""
var shake := 0.0
var shown_cash := 0.0
var title_mode := false
var title_t := 0.0
var title_box: Control
var title_bg: Control
var had_party := false
var convo = null  # a conversation in the dialogue box: {lines, i, ch, done}
var tut = null    # the short tutorial: {step}
var tut_box: PanelContainer
var tut_lbl: Label
const TUT_STEPS := [
	["Customers flip through your crates, so keep them full. Click Menu at the top left, open the Stock tab and buy +1 crate.", "crate"],
	["A shopper with a gold ? block wants a recommendation. Click the block and pick the genre that fits. Get it right and they buy.", "ans"],
	["Click anywhere on the shop floor (or use WASD / the arrow keys) to step out from behind the counter and walk around. Click the counter to go back to serving.", "walk"],
	["Walk out of the door on the right, onto the canal street.", "out"],
	["Canal regulars with a gold ! over their heads have favours to ask. Walk up to one and click them.", "quest"],
]
var cutscene
var story = null  # intro story state {i, l, ch}
var cine = null   # canal cutscene state
var dlg: PanelContainer
var dlg_port: TextureRect
var dlg_port_box: PanelContainer
var dlg_name: Label
var dlg_tag: PanelContainer
var dlg_text: Label
var cine_ui: Control
var cine_cap: Label
var cine_art: TextureRect
## Canal cutscene shots: [camera from, camera to, caption]. Replaced by artist
## paintings automatically when res://art/cutscenes/canal_1.png (2, 3...) exist.
const CINE_SHOTS := [[-290, -200, "The robot chess park", "canal"], [540, 640, "De Wallen", "wallen"], [930, 1010, "The Huis van Geluk", "wallen"], [1240, 1320, "The old printing house", "wallen"],
	[1560, 1640, "Tulip Turf", "edge"], [2000, 2080, "The Neuro Tune tower", "edge"], [860, 940, "Van Gogh Museum", "museum"],
	[380, 470, "Houseboats on the canal", "canal"], [120, 220, "Stroopwafels and neon", "canal"]]


## Movement keys: the arrow keys, WASD, and whatever the controller uses for the ui_ directions.
func _setup_move_keys() -> void:
	for pair in [["move_left", "ui_left", KEY_A], ["move_right", "ui_right", KEY_D], ["move_up", "ui_up", KEY_W], ["move_down", "ui_down", KEY_S]]:
		if InputMap.has_action(pair[0]):
			continue
		InputMap.add_action(pair[0], 0.3)
		for ev in InputMap.action_get_events(pair[1]):
			InputMap.action_add_event(pair[0], ev)
		var kk = InputEventKey.new()
		kk.physical_keycode = pair[2]
		InputMap.action_add_event(pair[0], kk)


func _ready() -> void:
	_setup_move_keys()
	world = Node2D.new()
	world.scale = Vector2(SCALE, SCALE)
	world.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(world)
	# on screens wider than the game, the rooms sit in the middle with this backdrop around them
	side = Node2D.new()
	side.draw.connect(_draw_side)
	world.add_child(side)
	shop = ShopView.new(); shop.pl = pl; world.add_child(shop)
	street = StreetView.new(); street.pl = pl; world.add_child(street)
	casino = CasinoView.new(); casino.pl = pl; world.add_child(casino)
	park = ParkView.new(); park.pl = pl; world.add_child(park)
	club = ClubView.new(); club.pl = pl; world.add_child(club)
	hboat = HboatView.new(); hboat.pl = pl; world.add_child(hboat)
	room = Rooms.new(); room.pl = pl; room.visible = false; world.add_child(room)
	cutscene = Cutscene.new(); cutscene.visible = false; world.add_child(cutscene)
	gig = GigCut.new(); gig.visible = false; world.add_child(gig)
	launch = Launch.new(); launch.visible = false; world.add_child(launch)
	launch.done.connect(_launch_done)
	lighting = Lighting.new()
	world.add_child(lighting)
	fx_layer = Node2D.new()
	fx_layer.draw.connect(_draw_fx)
	world.add_child(fx_layer)
	act = Activities.new(); act.m = self; add_child(act)
	toys = Toys.new(); toys.m = self; add_child(toys)
	hl = CanvasLayer.new()
	hl.layer = 1
	add_child(hl)
	water_rect = _shader_rect(WATER_SHADER, Rect2(0, 675, 1280, 45))
	hl.add_child(water_rect)
	var bb = BackBufferCopy.new()
	bb.copy_mode = BackBufferCopy.COPY_MODE_VIEWPORT
	hl.add_child(bb)
	post_rect = _shader_rect(POST_SHADER, Rect2(0, 0, 1280, 720))
	hl.add_child(post_rect)
	var pal = PackedVector3Array()
	for h in PALETTE:
		var c = Color(h)
		pal.append(Vector3(c.r, c.g, c.b))
	post_rect.material.set_shader_parameter("pal", pal)
	fade_rect = ColorRect.new()
	fade_rect.size = Vector2(1280, 720)
	fade_rect.color = Color(0.01, 0.01, 0.03, 0)
	fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hl.add_child(fade_rect)
	Input.set_custom_mouse_cursor(UiArt.cursor(), Input.CURSOR_ARROW, Vector2(0, 0))
	theme = _make_theme()
	_build_ui()
	get_viewport().size_changed.connect(_relayout)
	_relayout()
	Game.toast.connect(_on_toast)
	Game.changed.connect(_rebuild)
	Game.ask.connect(func(e): events.append(e); _next_event())
	Game.robbery.connect(_start_robbery)
	Game.heatwave_hits.connect(_heatwave_card)
	Game.story_month.connect(_story_month)
	# tips also open in the dialogue box once, so they aren't lost in the message log
	Game.hint_shown.connect(func(msg):
		if convo == null and overlay == null and not title_mode and story == null and cine == null:
			talk([["Tip", msg]]))
	_title()


## Fit the layout to the window: the street shows more of the canal on wide screens, the
## control panel spans the full width, and menus and popups stay centred.
func _relayout() -> void:
	var vs = get_viewport().get_visible_rect().size
	var vwl = maxf(256.0, floorf(vs.x / SCALE))
	Pix.VW = vwl
	Pix.ROOM_OX = floorf((vwl - 256.0) / 2.0)
	var ox = floorf((vs.x - 1280.0) / 2.0)
	var oy = floorf(maxf(0.0, vs.y - 720.0) / 2.0)
	world_base = Vector2(0, oy)
	ui.offset = Vector2(ox, oy)
	hl.offset = Vector2(0, oy)
	if zoom_box:
		# top right, under the message log, so it never covers the lounge or the street
		zoom_box.position = Vector2(vs.x - ox - 118, 10)
	if kmh_box:
		kmh_box.position = Vector2(vs.x - ox - 196, 600)
	if hud_panel:
		hud_panel.position = Vector2(-ox + 24, 60)
		hud_panel.size = Vector2(vs.x - 48, 640)
	for r in [water_rect, post_rect, fade_rect]:
		r.size.x = vs.x
	if street:
		street.cam_f = clampf(street.cam_f, street.PX0, street.SW - Pix.VW)
	side.queue_redraw()


## Where the zoomed world sits: the shopkeeper (or the middle of the room) stays in view,
## and the picture never slides past its own edges.
func _zoom_offset() -> Vector2:
	if zoom <= 1.0:
		return Vector2.ZERO
	var vw = Pix.VW * SCALE
	var vh = 144.0 * SCALE
	var f: Vector2
	if pl.walk_on and not title_mode:
		f = Vector2(pl.pos.x - street.cam_x, pl.pos.y - 8) if pl.scene == "out" else Vector2(pl.pos.x + Pix.ROOM_OX, pl.pos.y - 8)
	elif pl.scene == "in":
		f = Vector2(Pix.ROOM_OX + 60, 100)
	else:
		f = Vector2(Pix.VW / 2.0, 90)
	var o = Vector2(vw, vh) / 2.0 - f * SCALE * zoom
	o.x = clampf(o.x, vw - vw * zoom, 0.0)
	o.y = clampf(o.y, vh - vh * zoom, 0.0)
	return o.round()


func _set_zoom(dz: float) -> void:
	zoom = clampf(zoom + dz, 1.0, 2.0)
	Sfx.play("click", -8)


## Dark wall with a neon trim either side of an indoor room on wide screens.
func _draw_side() -> void:
	var w = Pix.VW
	var ox = Pix.ROOM_OX
	if ox <= 0:
		return
	side.draw_rect(Rect2(0, 0, w, 144), Color("#07080f"))
	for x in range(0, int(w), 8):
		side.draw_rect(Rect2(x, 0, 1.0 / 3.0, 144), Color(0.12, 0.14, 0.22, 0.5))
	for yy in range(6, 144, 12):
		side.draw_rect(Rect2(0, yy, w, 1.0 / 3.0), Color(0.12, 0.14, 0.22, 0.35))
	var neon = Color("#4ff3ff")
	side.draw_rect(Rect2(ox - 2, 0, 1, 144), Color(neon.r, neon.g, neon.b, 0.55))
	side.draw_rect(Rect2(ox + 257, 0, 1, 144), Color(neon.r, neon.g, neon.b, 0.55))
	side.draw_rect(Rect2(ox - 4, 0, 2, 144), Color(neon.r, neon.g, neon.b, 0.12))
	side.draw_rect(Rect2(ox + 258, 0, 2, 144), Color(neon.r, neon.g, neon.b, 0.12))


# ---------- loop ----------
const AUTOSAVE_EVERY := 180.0
var autosave_t := 0.0


## A small "Saved" note that fades in the corner, so autosaves don't interrupt.
func _autosave_flash() -> void:
	var l = label("Autosaved", 14, Color("#5dff9a"))
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	l.position = get_viewport().get_visible_rect().size - Vector2(130, 34)
	var lay = CanvasLayer.new()
	lay.layer = 6
	add_child(lay)
	lay.add_child(l)
	var tw = create_tween()
	tw.tween_interval(1.6)
	tw.tween_property(l, "modulate:a", 0.0, 0.8)
	tw.tween_callback(lay.queue_free)


func _process(dt: float) -> void:
	# time played: real time with a game open (not on the title screen), saved with the game
	if not title_mode and not Game.s.is_empty():
		Game.s.played = float(Game.s.get("played", 0.0)) + minf(dt, 1.0)
		# autosave every 3 minutes of actual play (not while paused or in a story scene)
		if not paused and story == null and cine == null:
			autosave_t += minf(dt, 1.0)
			if autosave_t >= AUTOSAVE_EVERY:
				autosave_t = 0.0
				Game.save_game()
				_autosave_flash()
	dt = minf(dt, 0.05)
	if title_mode:
		title_t += dt
		pl.scene = "out"
		pl.pos.x = 330 + sin(title_t * 0.06) * 520
		pl.pos.y = 112
		Game.s.mt = Game.DAY * 0.87
		street.sim(dt)
	if story != null:
		_story_tick(dt)
	if convo != null:
		convo.ch += dt * 40.0
		dlg_text.visible_characters = int(convo.ch)
	if tut != null and convo == null:
		_tut_check()
	if cine != null:
		_cine_tick(dt)
	var running = not paused and overlay == null and not Game.s.over and not title_mode and story == null and cine == null and convo == null
	if aiming():
		var stick = Vector2(Input.get_axis("move_left", "move_right"), Input.get_axis("move_up", "move_down"))
		shop.reticle = (shop.reticle + stick * 110.0 * dt).clamp(Vector2(0, 0), Vector2(256, 144))
	if Game.s.flags.has("mayor_due") and convo == null and overlay == null and story == null and cine == null and not title_mode \
			and int(Game.s.m) * Game.DAYS + Game.day_i() >= int(Game.s.flags.mayor_due):
		_mayor_visit()
	_fox_live(dt)
	# DJ Fox now and then works the decks live: a filter sweep, a scratch, or a mix into a new track
	if running and pl.scene == "in" and Game.staff("dj") > 0 and Music.on:
		fox_mix_t -= dt
		if fox_mix_t <= 0.0:
			fox_mix_t = randf_range(35.0, 70.0)
			var kind = ["sweep", "sweep", "scratch", "scratch", "switch"].pick_random()
			var mix_len = Music.dj_fx(kind)
			if mix_len > 0.0:
				shop.fox_mix(kind, mix_len)
	if running:
		var d = dt * speed
		Game.tick(d)
		shop.sim(d)
		street.sim(d)
	elif not title_mode and story == null and cine == null and not paused and (overlay != null or convo != null):
		# the clock stops behind popups and conversations, but the street keeps living:
		# cyclists, walkers and boats carry on while you bet on the races or chat
		street.sim(dt)
	if not pl.walk_on and overlay == null and not menu_on and convo == null and not title_mode and story == null and cine == null and pl.scene == "in" \
			and Vector2(Input.get_axis("move_left", "move_right"), Input.get_axis("move_up", "move_down")) != Vector2.ZERO:
		_toggle_walk()  # a movement key steps you out from behind the counter, like a click does
	wrap_t = maxf(0.0, wrap_t - dt)
	honk_t = maxf(0.0, honk_t - dt)
	if pl.walk_on and overlay == null and not menu_on and not aiming():
		if pl.get("stun", 0.0) > 0:
			pl.stun -= dt
		else:
			_update_player(dt)
	_vehicle_hud()
	shop.visible = pl.scene == "in"
	street.visible = pl.scene == "out"
	casino.visible = pl.scene == "casino"
	park.visible = pl.scene == "park"
	club.visible = pl.scene == "club"
	hboat.visible = pl.scene == "hboat"
	room.visible = pl.scene == "room"
	_room_tick(dt)
	_club_volume()
	_club_dance(dt)
	cutscene.visible = story != null and cutscene.art != "open"
	if gig.visible:
		club.visible = false
	if cutscene.visible or launch.visible:
		shop.visible = false; street.visible = false; casino.visible = false; hboat.visible = false; club.visible = false; park.visible = false; room.visible = false
	if pl.scene == "out" and not title_mode and cine == null:
		var dd = absf(pl.pos.x - street.CLUBDOOR)
		if dd < 150:
			thump_t -= dt
			if thump_t <= 0:
				thump_t = 60.0 / 124.0
				Sfx.play("thump", -4.0 - dd / 10.0)
	if pl.get("dog", false) and pl.scene == "out" and pl.walk_on:
		street.dog_follow(dt, pl)
	if dj_t > 0:
		dj_t -= dt
		if dj_t <= 0:
			_radio_ui()
	if Game.rave > 0:
		Game.rave -= dt
		Music.set_pitch(0.8 if Game.rave > 0 else 1.0)
	if float(pl.get("hold_t", 0.0)) > 0:
		pl.hold_t -= dt
		if pl.hold_t <= 0:
			pl.hold = ""
	pl.smoking = smoke_t > 0 and pl.ride == "car" and pl.scene == "out"
	if smoke_t > 0:
		smoke_t -= dt
		if pl.smoking:
			# out of the car window, in world space so it trails behind as you drive
			if randf() < dt * 12:
				var d = -1.0 if pl.face == 2 else 1.0
				puffs.append({"x": pl.pos.x + 4.5 * d, "y": pl.pos.y - 8.5, "vx": -d * randf_range(6, 14), "life": 2.0, "r": 0.7, "w": true})
		elif randf() < dt * 9:
			var o = _owner_pos()
			puffs.append({"x": o.x + 5, "y": o.y - 10, "vx": randf_range(-1.5, 3), "life": 2.4, "r": 0.8})
	for q in puffs:
		q.life -= dt; q.y -= 6 * dt; q.x += q.vx * dt; q.r += dt * 1.6
	puffs = puffs.filter(func(q): return q.life > 0)
	fx_layer.queue_redraw()
	var I = clampf(minf(Game.high / 8.0, 1.0), 0, 1)
	var S = Settings.d
	post_rect.visible = S.bloom or I > 0
	post_rect.material.set_shader_parameter("high", I)
	post_rect.material.set_shader_parameter("bloom", 0.65 if S.bloom else 0.0)
	post_rect.material.set_shader_parameter("chroma", 1.0 if S.bloom else 0.0)
	post_rect.material.set_shader_parameter("pal_on", false)  # dithering made a checkered "boxes" pattern
	var win = get_window().size
	post_rect.material.set_shader_parameter("cell", SCALE * minf(win.x / 1280.0, win.y / 720.0))
	water_rect.visible = S.reflections and pl.scene == "out"
	var view = launch if launch.visible else gig if gig.visible else cutscene if cutscene.visible else {"in": shop, "out": street, "casino": casino, "hboat": hboat, "club": club, "park": park, "room": room}[pl.scene]
	var room_off = Vector2(0 if pl.scene == "out" and not cutscene.visible and not launch.visible else Pix.ROOM_OX, 0)
	for v in [shop, casino, club, hboat, park, room, cutscene, gig, launch]:
		v.position.x = Pix.ROOM_OX
	fx_layer.position = room_off
	side.visible = room_off.x > 0
	lighting.sync(view.lights(), Vector2(-street.cam_x, 0) if pl.scene == "out" and not cutscene.visible and not launch.visible else room_off, view.ambient(), S.lights)
	if pl.scene != last_scene:
		if last_scene != "":
			fade_rect.color.a = 1.0
			create_tween().tween_property(fade_rect, "color:a", 0.0, 0.35)
		last_scene = pl.scene
	var wp = Vector2.ZERO
	if shake > 0:
		shake -= dt
		wp = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * shake * 14
	if title_mode or story != null or cine != null:
		zoom = 1.0
	if zoom_box:
		zoom_box.visible = not title_mode and story == null and cine == null and not menu_on
	var play_ui = not title_mode and story == null and cine == null
	if top_bar:
		top_bar.visible = play_ui
		if play_radio != null:
			play_radio.visible = play_ui
	if hud_panel:
		hud_panel.visible = play_ui and menu_on
	world.scale = Vector2.ONE * SCALE * zoom
	world.position = world_base + wp + _zoom_offset()
	var party_now = Game.party != null
	if party_now and not had_party:
		shake_screen(0.25)
		punch(0.06)
	had_party = party_now
	_hud()
	ui_t += dt
	if ui_t > 1.5:
		ui_t = 0.0
		if not _menu_open():
			_rebuild()


## A quick zoom-in on a big moment (jackpot, party, race win, rare catch).
func punch(amount := 0.05) -> void:
	pass  # disabled: scaling the pixel grid made it shimmer


func shake_screen(a: float) -> void:
	if Settings.d.shake:
		shake = a


func _shader_rect(code: String, r: Rect2) -> ColorRect:
	var c = ColorRect.new()
	c.position = r.position
	c.size = r.size
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat = ShaderMaterial.new()
	var sh = Shader.new()
	sh.code = code
	mat.shader = sh
	c.material = mat
	return c


func _sb(bg: String, border := "#000000", bw := 2) -> StyleBoxFlat:
	var b = StyleBoxFlat.new()
	b.bg_color = Color(bg)
	b.border_color = Color(border)
	b.set_border_width_all(bw)
	b.set_corner_radius_all(4)
	b.content_margin_left = 8; b.content_margin_right = 8; b.content_margin_top = 2; b.content_margin_bottom = 2
	return b


## The interface theme: VT323 text, dark navy buttons with chunky borders, pink when selected.
func _make_theme() -> Theme:
	var th = Theme.new()
	for fnt in [UI_FONT, PIX_FONT]:
		var ff: FontFile = fnt
		ff.antialiasing = TextServer.FONT_ANTIALIASING_NONE
	th.default_font = UI_FONT
	th.default_font_size = 22
	th.set_stylebox("normal", "Button", UiArt.frame(Color("#1e2742"), Color("#3a4a78"), Color("#7a8aa0")))
	th.set_stylebox("hover", "Button", UiArt.frame(Color("#2a3556"), Color("#4ff3ff"), Color("#9fefff")))
	th.set_stylebox("pressed", "Button", UiArt.frame(Color("#ff4fd8"), Color("#ffd1f4"), Color("#ffffff")))
	th.set_stylebox("hover_pressed", "Button", UiArt.frame(Color("#ff6ae0"), Color("#ffffff"), Color("#ffffff")))
	th.set_stylebox("disabled", "Button", UiArt.frame(Color("#141a2e"), Color("#1e2742"), Color("#1e2742")))
	th.set_stylebox("focus", "Button", _sb("#00000000", "#c6ff4f", 3))
	th.set_color("font_color", "Button", Color("#e8f4ff"))
	th.set_color("font_hover_color", "Button", Color("#ffffff"))
	th.set_color("font_pressed_color", "Button", Color("#070912"))
	th.set_color("font_hover_pressed_color", "Button", Color("#070912"))
	th.set_color("font_disabled_color", "Button", Color(0.58, 0.66, 0.8, 0.45))
	th.set_stylebox("normal", "OptionButton", _sb("#070912", "#2a3556"))
	th.set_stylebox("hover", "OptionButton", _sb("#141a2e", "#4ff3ff"))
	th.set_stylebox("normal", "LineEdit", _sb("#070912", "#2a3556"))
	th.set_stylebox("focus", "LineEdit", _sb("#070912", "#c6ff4f"))
	th.set_stylebox("panel", "PopupMenu", _sb("#141a2e", "#4ff3ff"))
	th.set_stylebox("background", "ProgressBar", _sb("#070912", "#070912", 0))
	return th


## A shopper with a gold ? block wants a recommendation.
func _ask_popup(c: Dictionary) -> void:
	var who = {"robot": "A robot shopper", "cyborg": "A cyborg shopper", "human": "A shopper", "alien": "An alien shopper"}.get(c.kind, "A shopper")
	popup(Settings.T("%s asks") % Settings.T(who), func(v):
		v.add_child(label(c.q.text, 18))
		for i in c.q.opts.size():
			var o = c.q.opts[i]
			v.add_child(btn(o.l, func():
				close_popup()
				var msg = shop.answer(c, i)
				if msg != "":
					Game.say(msg, false))))


func _toggle_fx() -> void:
	fx_on = not fx_on
	fx_btn.text = "FX: on" if fx_on else "FX: off"


func _owner_pos() -> Vector2:
	if not pl.walk_on:
		return Vector2(26, 93)
	if pl.scene == "out":
		return Vector2(pl.pos.x - street.cam_x, pl.pos.y - (5 if pl.ride != "" else 0))
	return pl.pos


func _draw_fx() -> void:
	if smoke_t > 0 and not pl.get("smoking", false):
		var o = _owner_pos()
		fx_layer.draw_rect(Rect2(o.x + 2, o.y - 9, 3, 0.67), Color("#f4f1e8"))
		fx_layer.draw_rect(Rect2(o.x + 5, o.y - 9, 0.67, 0.67), Color("#ff8a3d") if int(smoke_t * 6) % 2 else Color("#ffd27a"))
	for q in puffs:
		if q.get("w", false):
			if pl.scene == "out":
				fx_layer.draw_circle(Vector2(q.x - street.cam_x, q.y), q.r, Color(0.85, 0.88, 0.85, q.life / 2.0 * 0.45))
			continue
		fx_layer.draw_circle(Vector2(q.x, q.y), q.r, Color(0.85, 0.88, 0.85, q.life / 2.4 * 0.4))


func _update_player(dt: float) -> void:
	if pl.drive:
		Game.s.hbx = pl.pos.x - 21
	var base = 45.0 if pl.drive else 140.0 if pl.ride == "moto" else 75.0 if pl.ride == "bike" else 58.0 if pl.ride == "skate" else 34.0
	if pl.ride == "car":
		var mc = street.my_car()
		# a damaged car loses top speed
		base = 150.0 * (mc[6] if mc != null else 1.0) * (1.0 - float(Game.s.get("car_dmg", 0.0)) / 250.0)
	var sp = base * (1.6 if Game.volt > 0 and pl.ride == "" and not pl.drive else 1.0) * dt
	var k = Vector2(Input.get_axis("move_left", "move_right"), Input.get_axis("move_up", "move_down"))
	# the city is a ring of districts: walk off either end of a street and you come out in the next
	if pl.scene == "out" and not pl.drive and wrap_t <= 0.0:
		var heading = k.x if k.x != 0.0 else (signf(pl.coast.x) if pl.get("spd", 0.0) > 0.05 else 0.0)
		if heading == 0.0 and pl.path.size() > 0:
			heading = signf(pl.path[0].x - pl.pos.x)
		if heading > 0 and pl.pos.x >= street.SW - 18:
			_wrap_street(1)
		elif heading < 0 and pl.pos.x <= street.PX0 + 18:
			_wrap_street(-1)
	var veh = _vehicle_kind()
	if veh != "":
		# vehicles build up speed and coast to a stop instead of moving at a fixed pace
		var going = k != Vector2.ZERO or pl.path.size() > 0
		_vehicle_speed(veh, going, dt)
		sp *= maxf(pl.spd, 0.12)
		if not going and pl.spd > 0.03 and pl.get("coast", Vector2.ZERO) != Vector2.ZERO:
			var cp = pl.pos + pl.coast * base * dt * pl.spd
			if _ok(cp):
				pl.pos = cp
				pl.moving = true; pl.walk += dt
				return
			_car_crash(cp)
			pl.spd = 0.0
	if k != Vector2.ZERO:
		pl.coast = k.normalized() if veh != "" else Vector2.ZERO
		pl.path = []; pl.act = {}; pl.seat = -1; street.fishing = null; pl.dance = false; pl.couch = false
		pl.face = (2 if k.x < 0 else 3) if absf(k.x) > absf(k.y) else (1 if k.y < 0 else 0)
		var np = pl.pos + k.normalized() * sp
		if _ok(np):
			pl.pos = np
		elif _ok(Vector2(np.x, pl.pos.y)):
			pl.pos.x = np.x
		else:
			_car_crash(Vector2(np.x, pl.pos.y))
		pl.moving = true; pl.walk += dt
		if pl.scene == "in" and k.y < 0 and pl.pos.x >= 228 and pl.pos.y <= 99.5:
			_go_out()
		elif pl.scene == "out" and street.district == "canal" and pl.ride == "" and not pl.drive and k.y < 0 and absf(pl.pos.x - street.DOORX) < 8 and pl.pos.y <= 102.5:
			_go_in()
		elif pl.scene == "casino" and k.x < 0 and pl.pos.x <= 9:
			_leave_casino()
		elif pl.scene == "park" and (k.x < 0 or k.y > 0) and pl.pos.x <= 18 and pl.pos.y >= 128:
			_leave_park()
		elif pl.scene == "club" and k.x < 0 and pl.pos.x <= 9:
			_leave_club()
		elif pl.scene == "club" and pl.get("booth", false) and k.y > 0:
			_arrive_with({"act": "booth"})
		elif pl.scene == "club" and Game.s.club.get("balcony", false) and _balcony_key(k):
			_arrive_with({"act": "stairs"})
		elif pl.scene == "hboat" and k.x > 0 and pl.pos.x >= 245:
			_leave_hb()
		elif pl.scene == "room" and _room_key_exit(k):
			leave_room(true)
		return
	if pl.path.size() > 0:
		pl.coast = Vector2.ZERO  # clicked journeys stop where you clicked
		var t: Vector2 = pl.path[0]
		var d: Vector2 = t - pl.pos
		if d.length() > 0.3:
			pl.face = (2 if d.x < 0 else 3) if absf(d.x) > absf(d.y) else (1 if d.y < 0 else 0)
		if d.length() <= sp:
			pl.pos = t
			pl.path.pop_front()
			if pl.path.is_empty():
				pl.moving = false
				_arrive()
		else:
			pl.pos += d.normalized() * sp
		pl.moving = pl.path.size() > 0
		pl.walk += dt
	else:
		pl.moving = false


## What you're riding, for the engine sound and speedometer: "boat", "moto", "bike", "skate" or "".
func _vehicle_kind() -> String:
	if pl.scene != "out":
		return ""
	return "boat" if pl.drive else String(pl.ride)


## Throttle up while moving and ease off when you let go. The skateboard only speeds up when
## you push off with your foot (every 0.7 s while moving), then rolls and slows.
func _vehicle_speed(veh: String, going: bool, dt: float) -> void:
	var up = {"moto": 0.85, "boat": 0.3, "bike": 0.7, "car": 0.55}.get(veh, 0.0)
	var down = {"moto": 0.9, "boat": 0.28, "bike": 0.6, "skate": 0.45, "car": 0.7}.get(veh, 1.0)
	if going and veh == "skate":
		pl.push_t = pl.get("push_t", 0.0) - dt
		pl.spd = maxf(0.0, pl.spd - 0.12 * dt)
		if pl.push_t <= 0.0 and pl.spd < 0.95:
			pl.spd = minf(1.0, pl.spd + 0.32)
			pl.push_t = 0.7
			pl.kick = 0.3
			engine.push()
	elif going:
		pl.spd = move_toward(pl.spd, 1.0, up * dt)
	else:
		pl.spd = move_toward(pl.spd, 0.0, down * dt)
		pl.push_t = 0.0
	pl.kick = maxf(0.0, pl.get("kick", 0.0) - dt)


const TOP_KMH := {"moto": 92.0, "boat": 11.0, "bike": 24.0, "skate": 19.0, "car": 120.0}


## Engine sound and the km/h box, every frame.
func _vehicle_hud() -> void:
	var veh = _vehicle_kind() if pl.walk_on and not title_mode else ""
	if veh == "":
		pl.spd = 0.0
	engine.kind = veh if veh != "bike" else ""
	engine.spd = pl.get("spd", 0.0)
	if kmh_box:
		kmh_box.visible = veh != "" and overlay == null and story == null and cine == null
		if kmh_box.visible:
			var top = TOP_KMH.get(veh, 20.0)
			if veh == "car" and street.my_car() != null:
				top = street.my_car()[7]
			kmh_lbl.text = "%d km/h" % roundi(pl.spd * top)


var wrap_t := 0.0
var fade: ColorRect
const DISTRICT_BLURB := {"canal": "Home: your shop, the robot park and the houseboats.",
	"wallen": "Red neon, the coffeeshop, the Huis van Geluk and the club.",
	"edge": "Warehouses, the Tulip Turf racetrack and the Neuro Tune tower.",
	"museum": "The Van Gogh Museum, the university and the market."}


## Into the next district round the ring (dir 1 = off the right end, -1 = off the left end).
func _wrap_street(dir: int) -> void:
	var R = street.RING
	var to = R[posmod(R.find(street.district) + dir, R.size())]
	go_district(to, street.DIST[to].x0 + 24.0 if dir > 0 else street.DIST[to].x1 - 24.0)


## A quick fade and you're in district `to` at x. Your ride (and dog) come with you.
func go_district(to: String, to_x: float) -> void:
	wrap_t = 0.6
	if fade == null:
		fade = ColorRect.new()
		fade.color = Color(0, 0, 0, 0)
		fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
		fade.set_anchors_preset(Control.PRESET_FULL_RECT)
		var lay = CanvasLayer.new()
		lay.layer = 5
		add_child(lay)
		lay.add_child(fade)
	var tw = create_tween()
	tw.tween_property(fade, "color:a", 1.0, 0.2)
	tw.tween_callback(func():
		var keep_spd = pl.get("spd", 0.0)
		if street.district != to:
			street.set_district(to)
		pl.pos.x = to_x
		pl.path = []
		street.cam_x = clampf(to_x - Pix.VW / 2.0, street.PX0, street.SW - Pix.VW)
		street.cam_f = street.cam_x
		pl.spd = keep_spd
		if not street.dog.is_empty():
			street.dog.x = to_x; street.dog.y = pl.pos.y
		Game.say(Settings.T(street.DIST[to].n) + " · " + Settings.T(DISTRICT_BLURB[to]), false)
		if not Game.s.flags.has("seen_" + to):
			Game.s.flags["seen_" + to] = 1
			Game.s.rep = minf(100, Game.s.rep + 0.5))
	tw.tween_property(fade, "color:a", 0.0, 0.25)


func _ok(p: Vector2) -> bool:
	match pl.scene:
		"out":
			if pl.drive:
				return p.x >= street.PX0 + 61 and p.x <= street.SW - 19 and absf(p.y - 137) < 1.5
			if pl.ride in ["car", "moto"]:
				# motor vehicles stay on the road, out of the bike lane, and your lane must be clear
				if street.car_blocked(p):
					return false
				return p.x >= street.PX0 + 14 and p.x <= street.SW - 14 and p.y >= street.LANE_W - 0.5 and p.y <= street.LANE_E + 0.5
			if pl.ride != "":
				return p.x >= street.PX0 + 6 and p.x <= street.SW - 6 and p.y >= 127 and p.y <= 131
			return p.x >= street.PX0 + 6 and p.x <= street.SW - 6 and p.y >= 102 and p.y <= 133
		"casino":
			return p.x >= 8 and p.x <= 248 and p.y >= 104 and p.y <= 142
		"park":
			return park.walkable(p)
		"club":
			if pl.get("booth", false):
				return p.x >= 150 and p.x <= 156 and p.y >= 76 and p.y <= 78
			if pl.get("balcony", false):
				return p.x >= 28 and p.x <= 70 and p.y >= 56 and p.y <= 58
			return p.x >= 8 and p.x <= 192 and p.y >= 96 and p.y <= 142
		"hboat":
			return p.x >= 10 and p.x <= 246 and p.y >= 104 and p.y <= 140
		"room":
			return room.walkable(p)
	return (p.y >= 99 and p.y <= 142 and p.x >= 6 and p.x <= 244) or (p.y >= 95 and p.y < 99 and p.x >= 8 and p.x <= 66)


func _walk_to(r: Dictionary) -> void:
	if not r.has("to"):
		_arrive_with(r)
		return
	pl.act = r
	pl.seat = -1
	pl.couch = false
	pl.dance = false
	var t: Vector2 = r.to
	if pl.scene == "in":
		var from_lane: bool = pl.pos.y < 99
		var to_lane = t.y < 99 and t.x < 64
		var via: Array = r.get("via", [])
		if from_lane and not to_lane:
			pl.path = [Vector2(64, 96), Vector2(66, 100)] + via + [t]
		elif not from_lane and to_lane:
			pl.path = [Vector2(66, 100), Vector2(64, 96), Vector2(clampf(t.x, 8, 60), 96)]
		else:
			pl.path = via + [t]
	else:
		pl.path = [t]


func _arrive() -> void:
	var a: Dictionary = pl.act
	pl.act = {}
	_arrive_with(a)


func _arrive_with(a: Dictionary) -> void:
	match a.get("act", ""):
		"exit": _go_out()
		"rexit": leave_room(true)
		"netdesk": NetCafe.counter(self)
		"mo": _mo_talk()
		"bcat": _pet_sjaak()
		"branch": _space_branch()
		"spacedj": _space_dj()
		"skyview": Game.say("Earth hangs over the dome, small enough to cover with your thumb. Somewhere down there, the canal." if room.kind == "luna" else "A pink sky, a small cold sun, and Phobos racing overhead. It's a long way to the nearest record shop. Except yours.", false)
		"fridge": Game.say("The fridges hum. Fizz, VOLT, iced coffee. Mo sells it by the case for your machines: ask at the counter.", false)
		"joke": room.advance()
		"docent": _docent()
		"fox": _fox_talk()
		"tournext": room.tour_next()
		"painting": _painting(int(a.i))
		"npc": Quests.talk(self, a.id)
		"findcat":
			if Quests.st("cat") == 1:
				Quests.set_st("cat", 2)
				Sfx.play("pop", -8)
				Game.say("Found her! Mochi lets you scoop her up, purring. Take her back to Oma Griet.", false)
		"flyer": Quests.post_flyer(int(a.x))
		"till":
			# back behind the counter: serve customers again
			if pl.walk_on and pl.scene == "in":
				_toggle_walk()
				Game.say("Back behind the counter.", false)
		"crate":
			var id = Game.s.slots[a.i]
			if id == null:
				Game.say("Empty crate. Pick a genre for it in the Stock tab.", false)
			elif Game.buy_crate(id, 1):
				Game.say(Settings.T("You restock the %s crate (+50).") % Game.genre(id).n, false)
		"dance":
			pl.dance = true
			Game.say("You hit the dance floor!", false)
		"sit":
			if shop.cust.any(func(o): return o.seat == a.i):
				Game.say("Someone grabbed that chair first.", false)
			else:
				pl.seat = a.i
				Game.say("You sink into the gravity chair. Ahh.", false)
		"pet": _pet_popup(a.k)
		"catch": street.catch_fish()
		"wait": Game.say("Patience... wait for a bite.", false)
		"moor": _stop_drive()
		"dismount": _dismount()
		"mount": _mount(a.v)
		"norod": Game.say("You need a fishing rod to fish here (Shop tab).", false)
		"fish": street.start_fish()
		"hb": act.open_hb()
		"ride_to":
			_dismount()
			_walk_to({"to": Vector2(pl.pos.x, 103), "act": "spot", "spot": a.spot})
		"spot": _spot(a.spot)
		"cexit": _leave_casino()
		"pexit": _leave_park()
		"ducks":
			park.feed_ducks()
			Game.say(["You toss some crumbs. The ducks paddle over like they've been waiting all day.", "The ducks quack their approval. One of them is definitely a robot.", "Crumbs on the water. A heron watches from the fountain, unimpressed."].pick_random(), false)
		"pbench":
			Game.say(["You sit on the bench for a minute. Joggers, dogs, a robot walking a robot dog.", "The fountain hisses. Somebody nearby is humming one of your records.", "You watch the park go by. For once, nobody needs anything from you."].pick_random(), false)
		"poffertjes":
			var pc = roundf(3.0 * Game.K())
			if Game.s.cash >= pc:
				Game.s.cash -= pc
				give("waffle")
				Sfx.play("coin", -8)
				Game.say(Settings.T("A paper boat of poffertjes, buried in powdered sugar (%s). Perfect.") % Game.money(pc), false)
		"clexit": _leave_club()
		"dealer": _dealer_offer()
		"stairs":
			pl.balcony = not pl.get("balcony", false)
			pl.pos = Vector2(64, 57) if pl.balcony else Vector2(34, 100)
			pl.path = []
			if pl.balcony:
				Game.say("You climb up to the balcony. The whole floor is moving below you. (Arrow keys walk the rail; down at the stairs takes you back.)", false)
		"bar": _club_bar()
		"dj": Dj.open(self)
		"booth":
			if pl.get("booth", false):
				pl.booth = false
				pl.pos = Vector2(154, 100); pl.path = []
				Game.say("You hop down off the riser and back into the crowd.", false)
			elif String(Game.s.get("club_event", "")) == "band":
				Game.say("The band has the stage tonight. A roadie waves you back to the floor.", false)
			else:
				pl.booth = true
				pl.pos = Vector2(154, 77); pl.path = []
				Game.say("You slip up behind the decks next to the DJ. The whole floor is in front of you. Click the decks to play a set, hit Dance to hype the room, or click the floor to step down.", false)
		"forsale": _club_offer()
		"bj": act.open_blackjack()
		"poker": act.open_poker()
		"slots": act.open_slots()
		"boss": act.open_boss()
		"hbexit": _leave_hb()
		"nap":
			Game.s.mt = minf((Game.day_i() + 1) * Game.DAY - 0.5, Game.s.mt + Game.DAY * 0.35)
			Game.high = minf(Game.high, 2)
			Game.say("You nap in your bunk while the canal rocks you to sleep. Time flies.", false)
		"rp":
			hboat.music = not hboat.music
			Game.say("You drop the needle. The cabin fills with music." if hboat.music else "You lift the needle.", false)
		"kit":
			Game.say("You make a cup of synth-caf in your tiny galley.", false)
			give("mug")
		"tv":
			if Game.up("hb_couch") > 0:
				pl.couch = true
			hboat.channel = (hboat.channel + 1) % 3
			Game.say(["Music videos.", "The canal cam: live from outside your window.", "Robo-race replays."][hboat.channel], false)
		"console":
			if Game.up("hb_couch") > 0:
				pl.couch = true
			toys.open_console()
		"synth": toys.open_synth()
		"guitar": toys.open_guitar()
		"couch":
			pl.couch = true
			Game.say("You sink into the couch. Ahh.", false)


func _spot(id: String) -> void:
	var k = Game.K()
	if id == "door":
		_go_in()
	elif id == "coffee":
		act.open_coffee()
	elif id == "casino":
		_go_casino()
	elif id == "parkgate":
		_go_park()
	elif id == "uva":
		_uva()
	elif id == "netcafe":
		enter_room("netcafe")
	elif id == "comedy":
		_comedy()
	elif id == "club":
		_go_club()
	elif id == "bouncer":
		var lines = [["Doug Hefferman", "Name's Doug. Doug Hefferman. Best job I ever had: I get to wear sunglasses at night."],
			["Doug Hefferman", "No sneakers, no robots without ID, no... eh, who am I kidding. Go on in."],
			["Doug Hefferman", "My wife thinks I'm at bowling. Don't tell her."],
			["Doug Hefferman", "Hey, you seen my pal Richie around? Big guy, fireman. Said he'd swing by and get me in for free at my own door."],
			["Doug Hefferman", "I was a bouncer back in the day, too. Then life happened. Now I'm back. Came full circle. Like a pretzel."],
			["Doug Hefferman", "You know what this door needs? A little snack table. For me. For security reasons."]]
		if Game.s.club.owned:
			lines.append(["Doug Hefferman", "Evening, boss. Line's round the block. You want me to let your friends skip it?"])
		talk([lines.pick_random()])
	elif id == "races":
		act.open_races()
	elif id in ["tram", "museum", "market", "warehouse", "tower", "scrap", "garage"]:
		Districts.spot(self, id)
	elif id.begins_with("vend"):
		act.open_vend(int(id.substr(4)))
	elif id.begins_with("chess"):
		act.open_chess(int(id.substr(5)))
	elif id.begins_with("rom:"):
		act.open_rom(id.substr(4))
	elif id == "cart":
		if Game.s.cash >= 3 * k:
			Game.s.cash -= 3 * k
			give("waffle", 18.0)
			talk([["Stroopwafel Saskia", ["Fresh off the iron, schatje. Mind the caramel.", "One stroopwafel, extra warm. Put it over your coffee, it melts just right.", "My grandmother sold these on this exact spot. The cart's just hovering a bit more now."].pick_random()],
				["You", "Best. Stroopwafel. Ever." if Game.high > 0 else "Caramel everywhere. Worth it."]])
		else:
			talk([["Stroopwafel Saskia", "No euros, no waffles, schatje. Come back when the shop's had a good day."]])
	elif id == "automat":
		var price = roundf(2 * k)
		if Game.s.cash >= price:
			Game.s.cash -= price
			Sfx.play("vend", -4)
			give("kroket", 20.0)
			Game.say(["You drop in a coin and pull open a little window. A hot croquette. Careful, it's lava inside.", "Click, flap, croquette. The most Amsterdam meal there is.", "You pick the fries this time. Mayo, obviously."].pick_random(), false)
		else:
			Game.say(Settings.T("Not even %s for a croquette? Rough day.") % Game.money(price), false)
	elif id == "avond":
		enter_room("bodega")
	elif id == "vgm":
		Game.say(["Van Gogh Museum, 2.4 km. These days a hologram Vincent gives the tours. He still won't talk about the ear.",
			"The sign points to the Van Gogh Museum. The Sunflowers are still there, behind three layers of smart glass.",
			"Van Gogh Museum this way. Some nights, when the canal goes all swirly and gold, you'd swear Vincent painted it.",
			"Van Gogh lived in Paris, Arles and Saint-Remy, but Amsterdam got the paintings. Lucky canal."].pick_random(), false)
	elif id == "bench":
		Game.say("You sit and watch the boats drift by.", false)
	elif id == "kiosk":
		Newsstand.open(self)
	elif id == "board":
		if Game.s.done.has("fly" + str(Game.s.m)):
			Game.say("Your flyers are already up this month.", false)
		elif Game.s.cash >= 40 * k:
			Game.s.cash -= 40 * k
			Game.s.done["fly" + str(Game.s.m)] = 1
			Game.s.fx.append({"k": "visits", "v": 1.1, "until": Game.s.m + 1})
			Game.s.rep = minf(100, Game.s.rep + 1)
			Game.say("Flyers up. More shoppers this month, +1 rep.", false)


func _go_out() -> void:
	Sfx.play("chime", -4, 0.94)
	_district_now("canal")
	pl.scene = "out"; pl.pos = Vector2(street.DOORX, 104); pl.path = []; pl.seat = -1
	Game.say("You step out onto the canal.", false)
	if Settings.d.get("vangogh", true) and Game.dayf() > 0.74 and Game.party == null:
		street.paint_intro = street.WASH_T
	var key = "cine" + str(Game.s.m)
	if Settings.d.get("canal_cine", true) and not Game.s.done.has(key):
		Game.s.done[key] = 1
		_cine_start.call_deferred()


func _go_in() -> void:
	Sfx.play("chime", -2)
	_dismount()
	pl.scene = "in"; pl.pos = Vector2(238, 100); pl.path = []


func _go_casino() -> void:
	Sfx.play("door")
	pl.scene = "casino"; pl.pos = Vector2(20, 118); pl.path = []
	if not Game.s.flags.has("cas"):
		Game.s.flags.cas = 1
		talk([["Casino bouncer", "*looks you up and down* Boss says you're alright. Go on in. And keep your hands where the cameras can see 'em."]])


# ---------- the club ----------
func _go_club() -> void:
	Sfx.play("door")
	_dismount()
	pl.scene = "club"; pl.pos = Vector2(16, 120); pl.path = []
	var C: Dictionary = Game.s.club
	C.seen = int(C.seen) + 1
	# the club plays four-on-the-floor: switch the radio to Bot-Pop while inside
	if Music.on and Music.station != 3:
		club_prev_station = Music.station
		Music.tune(3 - Music.station, Music.n_stations())
	if String(Game.s.get("club_event", "")) == "band":
		if not Game.s.get("club_band_seen", false):
			Game.s.club_band_seen = true
			gig.play(String(Game.s.get("club_band", "The Drifters")), String(C.name))
		Game.say(Settings.T("%s are live on stage tonight. No DJ, all volume.") % String(Game.s.get("club_band", "")), false)
	elif C.owned:
		Game.say(Settings.T("Welcome back to %s. The floor's packed.") % C.name, false)
	elif int(C.seen) == 1:
		Game.say(Settings.T("The bass hits you before the door even closes. %s is packed wall to wall.") % C.name, false)
	elif int(C.seen) == 2:
		_club_offer.call_deferred()


func _leave_club() -> void:
	pl.balcony = false
	pl.booth = false
	_district_now("wallen")
	pl.scene = "out"; pl.pos = Vector2(street.CLUBDOOR, 104); pl.path = []
	if club_prev_station >= 0 and Music.on:
		Music.tune(club_prev_station - Music.station, Music.n_stations())
	club_prev_station = -1


func _club_offer() -> void:
	var price = Game.club_price()
	popup(Settings.T("%s is for sale") % Game.s.club.name, func(v):
		v.add_child(label(Settings.T("The owner leans over the bar: \"I'm getting too old for six a.m. closing times. Trouw could be yours for %s. You'd run the door, the bar and the bookings.\"") % Game.money(price), 18))
		v.add_child(label("Owning it: pick the entry price, hire bartenders, bouncers and a resident DJ, and keep the beer stocked. It pays out every night.", 15, Color("#93a8cc")))
		var h = HBoxContainer.new()
		var low_rep = Game.s.rep < Game.CLUB_REP
		h.add_child(btn(Settings.T("Buy it (%s)") % Game.money(price), func():
			if Game.buy_club():
				close_popup()
				_club_rename(true)
			, Game.s.cash < price or low_rep))
		h.add_child(btn("Not now", close_popup))
		v.add_child(h)
		if low_rep:
			v.add_child(label(Settings.T("\"I only sell to someone the scene respects.\" (needs %d rep, you have %d)") % [int(Game.CLUB_REP), int(Game.s.rep)], 14, Color("#ff8a8a")))
		elif Game.s.cash < price:
			v.add_child(label(Settings.T("You need %s more. The FOR SALE sign stays up; tap it any time.") % Game.money(price - Game.s.cash), 14, Color("#ff8a8a"))))


## Text fields and controllers: when a field gets focus while you're playing with a pad (or on a
## Steam Deck), a keyboard comes up: Steam's floating one if it's there, else the game's own.
const Osk := preload("res://scripts/osk.gd")
var osk = null
var pad_last := false


func _input(e: InputEvent) -> void:
	if e is InputEventJoypadButton or (e is InputEventJoypadMotion and absf(e.axis_value) > 0.5):
		pad_last = true
	elif e is InputEventMouseButton or e is InputEventKey:
		pad_last = false


func pad_text(le: LineEdit) -> void:
	le.focus_entered.connect(func():
		if osk != null or not (pad_last or Achievements.on_deck()):
			return
		var xf = le.get_viewport().get_screen_transform() * le.get_global_transform_with_canvas()
		if Achievements.steam_keyboard(Rect2(xf.origin, xf.basis_xform(le.size))):
			return
		osk = Osk.open(ui, le, theme)
		osk.closed.connect(func():
			osk = null
			# hand focus to the next control, so the keyboard doesn't pop straight back up
			if is_instance_valid(le):
				var nx = le.find_next_valid_focus()
				if nx and nx != le:
					nx.grab_focus()))


func _club_rename(first := false) -> void:
	popup("Name your club" if first else "Rename your club", func(v):
		if first:
			v.add_child(label("The keys are yours. Trouw was a legend; time for a new chapter in the old printing house.", 16))
		var le = LineEdit.new()
		le.text = "De Pers" if first else String(Game.s.club.name)
		le.max_length = 16
		le.custom_minimum_size = Vector2(320, 40)
		pad_text(le)
		v.add_child(le)
		v.add_child(btn("Save name", func():
			var nm = le.text.strip_edges()
			Game.s.club.name = nm if nm != "" else "De Pers"
			close_popup()
			Game.say(Settings.T("The neon goes up: %s.") % Game.s.club.name, false)
			tab = "club"
			_rebuild())))


## Put something in the shopkeeper's hand for a while (a beer, a coffee, a snack...).
func give(item: String, secs := 30.0) -> void:
	pl.hold = item
	pl.hold_t = secs


func _dealer_offer() -> void:
	var c = roundf(20 * Game.K())
	talk([["Guy in a hoodie", ["Psst. Hey. You going to the rave tonight?", "Psst. Over here. Don't look at the drone.", "Yo, record man. You look like you need the colours turned up."].pick_random()],
		["Guy in a hoodie", Settings.T("Space E. Fresh off the orbital shuttle. Makes the lasers sing, man. %s.") % Game.money(c)]], _dealer_choice.bind(c))


func _dealer_choice(c: float) -> void:
	popup("A guy in a hoodie", func(v):
		v.add_child(label("He holds out a tiny glowing capsule.", 18))
		var h = HBoxContainer.new()
		h.add_child(btn(Settings.T("Buy one and take it (%s)") % Game.money(c), func():
			Game.s.cash -= c
			Game.rave = 10.0
			close_popup()
			Game.say("Whoa. The colours are getting louder..." if pl.scene == "club" else "You take it. Better get to the club, quick.", false), Game.s.cash < c))
		h.add_child(btn("No thanks", close_popup))
		v.add_child(h))


## At the bar: a beer, a glass of wine or a cocktail. On the house once the club is yours.
const BAR_MENU := [["beer", "A cold beer", 1.0, "You grab a cold beer and lean on the bar."],
	["wine", "A glass of red", 1.6, "A glass of house red. Surprisingly decent for a rave."],
	["cocktail", "A Neon Negroni", 2.6, "The bartender lights the orange peel on fire. It glows pink."],
	["cocktail", "A Canal Mule", 2.4, "Ginger, lime and something the bartender won't name. Copper mug and all."]]


func _club_bar() -> void:
	var C: Dictionary = Game.s.club
	popup("The bar" if not C.owned else "Your bar at " + C.name, func(v):
		v.add_child(label("The bartender slides a menu over. The bass rattles the glasses." if not C.owned else "Your bartender grins. \"The usual, boss? It's on the house.\"", 17))
		var col = VBoxContainer.new()
		for it in BAR_MENU:
			var c = 0.0 if C.owned else roundf(Game.BEER_PRICE * Game.K() * it[2])
			col.add_child(btn("%s (%s)" % [it[1], "free" if C.owned else Game.money(c)], func():
				close_popup()
				Game.s.cash -= c
				Game.say(it[3], false)
				Sfx.play("clink")
				give(it[0]), Game.s.cash < c))
		col.add_child(btn("Never mind", close_popup))
		v.add_child(col))


## The University of Amsterdam: guest lectures on the music business, once a month.
const LECTURES := [
	["The Economics of Scarcity", "Why a limited pressing of 300 sells better than an unlimited stream. You take notes on the back of a flyer."],
	["Vinyl in the Age of Implants", "A professor plays a record to a hall of students with neural ports. Half of them cry."],
	["Retail Psychology", "End caps, staff picks and the smell of old paper. You recognise every trick. You invented some of them."],
	["The History of the Canal Ring", "Four hundred years of merchants, houseboats and stubborn shopkeepers. It feels personal."],
	["Building a Brand", "Logos, loyalty and the long game. A student asks if Groove Records is hiring."],
]


func _uva() -> void:
	var c = roundf(40.0 * Game.K())
	var taken = int(Game.s.get("lecture_m", -1)) == int(Game.s.m)
	popup("Universiteit van Amsterdam", func(v):
		v.add_child(label("Students spill down the steps between classes. Today's guest lecture in the big hall: \"Amsterdam, City of Sound: four hundred years of art and music\". It lasts about a minute, and the hall is filling up.", 16))
		var row = HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		row.add_child(btn(Settings.T("Attend the lecture (%s)") % Game.money(c) if not taken else "Already went this month", func():
			close_popup()
			Game.s.cash -= c
			Game.s.lecture_m = Game.s.m
			enter_room("lecture"), taken or Game.s.cash < c))
		row.add_child(btn("Not today", close_popup))
		v.add_child(row))


func _go_park() -> void:
	_dismount()
	pl.scene = "park"; pl.pos = Vector2(14, 136); pl.path = []
	if not Game.s.flags.has("park_in"):
		Game.s.flags.park_in = 1
		Game.say("You step through the gate into the Robot Park. Paths, ducks, poffertjes. The city goes quiet for a moment.", false)


## Switch the street to a district at once (no fade), e.g. stepping out of a building.
func _district_now(d: String) -> void:
	if street.district != d:
		street.set_district(d)


func _leave_park() -> void:
	_district_now("canal")
	pl.scene = "out"; pl.pos = Vector2(-21, 104); pl.path = []


func _leave_casino() -> void:
	_district_now("wallen")
	pl.scene = "out"; pl.pos = Vector2(street.CASDOOR, 104); pl.path = []


func enter_hboat() -> void:
	Sfx.play("door", -4, 1.2)
	pl.scene = "hboat"; pl.pos = Vector2(228, 122); pl.path = []; street.fishing = null
	Game.say("You step aboard. Home sweet home.", false)


## The space trip to your Moon or Mars branch: a ticket, a launch scene, the dome, and home again.
var launch
var trip := {}
const TRIP_REP := 70.0


static func trip_cost(dest: String) -> float:
	return roundf((40000.0 if dest == "luna" else 90000.0) * Game.K())


func fly_to(dest: String) -> void:
	var c = trip_cost(dest)
	if Game.s.cash < c or Game.s.rep < TRIP_REP or int(Game.s.br.get(dest, 0)) <= 0:
		return
	Game.s.cash -= c
	close_popup()
	_dismount()
	trip = {"scene": pl.scene, "pos": pl.pos, "district": street.district, "dest": dest}
	launch.play(dest, "out")


func _launch_done(dest: String, way: String) -> void:
	if way == "out":
		enter_room(dest)
		var key = "trip_%s_%d" % [dest, int(Game.year())]
		if not Game.s.flags.has(key):
			# your first visit this year: the branch staff are thrilled, and the news reaches home
			Game.s.flags[key] = 1
			Game.s.rep = minf(100.0, Game.s.rep + 3.0)
			Game.say(Settings.T("The airlock hisses open. Your %s branch staff line up to shake your hand (+3 rep).") % (Settings.T("Lunar City") if dest == "luna" else Settings.T("Mars Colony One")), false)
		else:
			Game.say("The airlock hisses open. The dome smells of plants and warm electronics.", false)
		return
	# home again: back where you left from
	var t0 = trip
	trip = {}
	if room_sub != null:
		room_sub.visible = false
	var sc = String(t0.get("scene", "out"))
	if sc == "room" or sc == "":
		sc = "out"
	if sc == "out":
		_district_now(String(t0.get("district", "canal")))
	pl.scene = sc
	pl.pos = t0.get("pos", Vector2(120, 113)) if sc == String(t0.get("scene", "")) else Vector2(120, 113)
	pl.path = []
	Game.say("Back on solid ground. Amsterdam smells of rain and frying stroopwafels.", false)


func _space_branch() -> void:
	var k = room.kind
	var lv = int(Game.s.br.get(k, 0))
	var mgr = Game.s.mgr.has(k)
	talk([[Settings.T("Branch manager") if mgr else Settings.T("Shop bot"),
		Settings.T("Welcome to Groove Records %s! Last month we made %s. %s") % [Settings.T("Lunar City") if k == "luna" else Settings.T("Mars Colony One"),
			Game.money(Game.s.br_last.get(k, 0)),
			Settings.T(["", "The colonists can't get enough of anything with real grooves in it.", "The megastore's busiest on shuttle days, when the miners come in.", "Flagship of the colonies. People fly in from the other domes just to dig in our crates."][clampi(lv, 0, 3)])]]])


const SPACE_DJ := ["Low gravity, low end. The bass carries further up here.", "I play everything a little slower on the Moon. Nobody can dance fast in these boots.",
	"Request from dome three: anything with rain in it. They miss rain.", "Earthrise set tonight. I time the drop to the moment it clears the horizon.",
	"They asked me to play the Neuro Tune feed. I said the dust gets in the cables. It doesn't. I just like vinyl."]


func _space_dj() -> void:
	talk([[Settings.T("Robot DJ"), SPACE_DJ.pick_random()]])


## Step into one of the walk-in rooms: "lecture", "vgm" or "neuro".
func enter_room(k: String) -> void:
	_dismount()
	Sfx.play("door", -4)
	room_from = pl.pos.x
	room.enter(k)
	pl.scene = "room"; pl.pos = room.entry(); pl.path = []; pl.walk_on = true; pl.moving = false
	pl.erase("seat_pos")
	room_slide = -1
	match k:
		"lecture":
			pl.seat_pos = room.free_seat()
			Game.say("You squeeze into a seat near the back. The hall is packed. Leave any time: click the exit or press a movement key.", false)
		"vgm":
			Game.say("The galleries are hushed. Walk up to a painting and press E, or click it, for a closer look.", false)
		"neuro":
			Game.say("Cold air, white floors, a hum you can feel in your teeth.", false)
		"netcafe":
			Game.say("Fans whirr, keys clatter, somebody yells GG. The air smells of energy drinks and hot plastic." if not NetCafe.N().owned else "Your cafe. Every rig glows. Somebody waves a can of VOLT at you.", false)
		"bodega":
			Game.say("A bell jingles over the door. Warm light, crammed shelves, the smell of coffee and a cat asleep on a box of crisps.", false)
		"comedy":
			pl.seat_pos = Vector2(208, 138)
			room_beat = -1
			Game.say("You take the last table at the back. The room smells of popcorn and warm circuits. Click (or press E, Space or A) for the next line; leave any time through the exit or with a movement key.", false)


func leave_room(early := false) -> void:
	if pl.scene != "room":
		return
	var k = room.kind
	if k == "luna" or k == "mars":
		if not launch.visible:
			launch.play(k, "home")
		return
	if room_sub != null:
		room_sub.visible = false
	if k == "lecture":
		var done = room.t >= Rooms.LECTURE_LEN
		var gain = 2.0 if done else snappedf(2.0 * clampf(room.t / Rooms.LECTURE_LEN, 0.0, 1.0) * 0.5, 0.1)
		Game.s.rep = minf(100.0, Game.s.rep + gain)
		if done:
			Sfx.play("chime", -6)
			Game.say("Applause rattles the hall. You leave with new ideas and a few students who promise to come by the shop (+2 rep).", false)
		elif gain > 0:
			Game.say(Settings.T("You slip out early. You caught some of it (+%s rep).") % str(gain), false)
		else:
			Game.say("You slip out before it really starts.", false)
	if k == "comedy":
		if room.heard >= 8:
			Game.s.rep = minf(100.0, Game.s.rep + (2.0 if room.beat_i() < 0 else 1.0))
			Game.say(Settings.T("You walk out still laughing after %d jokes (+%d rep). Somewhere a toaster is taking a bow.") % [room.heard, 2 if room.beat_i() < 0 else 1], false)
		else:
			Game.say("You slip out mid-set. A robot in the front row turns its head 180 degrees to watch you go.", false)
	pl.erase("seat_pos")
	_district_now({"lecture": "museum", "vgm": "museum", "neuro": "edge", "comedy": "wallen", "netcafe": "canal", "bodega": "canal"}[k])
	pl.scene = "out"; pl.pos = Vector2(room_from, 104); pl.path = []
	Sfx.play("door", -6)


## The club balcony with the keys: up at the foot of the stairs climbs, down at the top comes back down.
func _balcony_key(k: Vector2) -> bool:
	if pl.get("balcony", false):
		return k.y > 0 and pl.pos.x >= 58
	return k.y < 0 and pl.pos.x >= 24 and pl.pos.x <= 50 and pl.pos.y <= 101


## Dancing at the club: keep it up for a while and the crowd notices (once a night). From the
## booth you hype the whole room, which counts double.
var club_dance_t := 0.0


func _club_dance(dt: float) -> void:
	if pl.scene != "club" or not pl.get("dance", false) or not pl.walk_on:
		club_dance_t = 0.0
		return
	if pl.moving or overlay != null:
		return  # a pause, not a reset
	club_dance_t += dt
	if club_dance_t < 12.0 or int(Game.s.flags.get("club_dance", -1)) == Dj.tonight():
		return
	Game.s.flags.club_dance = Dj.tonight()
	var booth = pl.get("booth", false)
	Game.s.rep = minf(100.0, Game.s.rep + (2.0 if booth else 1.0))
	Game.say("From the booth you whip the whole room up. Hands in the air, all the way to the bar (+2 rep)." if booth else "The crowd makes a little circle around you and cheers you on (+1 rep).", false)


## The club gets louder the closer you are to the speaker stacks either side of the stage.
func _club_volume() -> void:
	var base = linear_to_db(maxf(0.001, float(Settings.d.music_vol))) - 4.0
	if pl.scene != "club" or gig.visible:
		if club_gain_on:
			club_gain_on = false
			Music.set_gain(base)
		return
	club_gain_on = true
	var p: Vector2 = pl.pos
	var d = minf(p.distance_to(Vector2(85, 70)), p.distance_to(Vector2(171, 70)))
	var near = 1.0 - clampf((d - 14.0) / 150.0, 0.0, 1.0)
	Music.set_gain(base - 12.0 + near * 15.0)


## Leaving with the keys: walk out of the exit, or any key out of your lecture seat.
func _room_key_exit(k: Vector2) -> bool:
	match room.kind:
		"lecture", "comedy": return k != Vector2.ZERO
		"vgm": return k.x < 0 and pl.pos.x <= 12
		"neuro": return k.x < 0 and pl.pos.x <= 44
		"netcafe": return k.x < 0 and pl.pos.x <= 10
		"bodega": return k.x > 0 and pl.pos.x >= 246
	return false


func _room_tick(dt: float) -> void:
	if pl.scene != "room" or overlay != null:
		if room_sub != null and pl.scene != "room":
			room_sub.visible = false
		return
	match room.kind:
		"vgm":
			if room.tour == null:
				return
			if room.tour.phase == "done":
				room.tour = null
				if room_sub != null:
					room_sub.visible = false
				for pt in Rooms.PAINTINGS:
					Game.s.flags["vgm_p" + pt.id] = 1
				if int(Game.s.flags.get("vgm_tour_m", -1)) != int(Game.s.m):
					Game.s.flags.vgm_tour_m = Game.s.m
					Game.s.rep = minf(100.0, Game.s.rep + 1.0)
					Game.say("The group drifts off towards the museum shop. You leave with your head full of colour (+1 rep).", false)
				return
			var line = room.tour_line()
			_room_sub_show()
			room_sub.visible = line != ""
			if line != "":
				var txt = Settings.T("Anouk (guide)") + ": " + Settings.T(line)
				if room_sub.text != txt:
					room_sub.text = txt
					room_sub.size = Vector2(1000, 0)
			# you walk along with the group
			var want = Vector2(room.docent.x - 20.0, clampf(room.docent.y + 18.0, 104.0, 138.0))
			if pl.pos.distance_to(want) > 10.0 and (pl.path.is_empty() or pl.path[-1].distance_to(want) > 6.0):
				pl.path = [want]
				pl.act = {}
		"comedy":
			var bi = room.beat_i()
			if bi < 0:
				if room.t > 0.0 and room.bt > 2.5:
					leave_room()
				elif room_sub != null:
					room_sub.visible = false
				return
			_room_sub_show()
			if bi != room_beat:
				# the punchline before this beat lands: rimshot, then the room reacts
				if room_beat >= 0 and room.show[room_beat][3] != "":
					var rk = String(room.show[room_beat][3])
					room.laugh(rk)
					Sfx.play({"big": "robolaugh", "mid": "robolaugh", "groan": "cricket"}[rk], -4.0 if rk == "big" else -9.0)
					if rk != "groan":
						Sfx.play("rimshot", -6)
				room_beat = bi
				room_sub.text = Settings.T(room.show[bi][0]) + ": " + Settings.T(room.show[bi][1])
				room_sub.size = Vector2(1000, 0)
		"lecture":
			if room_sub == null:
				var lay = CanvasLayer.new()
				lay.layer = 2
				add_child(lay)
				room_sub = Label.new()
				room_sub.add_theme_font_size_override("font_size", 20)
				room_sub.add_theme_color_override("font_color", Color("#f4f1e8"))
				room_sub.add_theme_color_override("font_outline_color", Color(0, 0, 0))
				room_sub.add_theme_constant_override("outline_size", 6)
				room_sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				room_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				room_sub.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
				room_sub.custom_minimum_size = Vector2(1000, 0)
				room_sub.position = Vector2(-500, -150)
				room_sub.mouse_filter = Control.MOUSE_FILTER_IGNORE
				lay.add_child(room_sub)
			var i = room.slide_i()
			room_sub.visible = true
			if i != room_slide:
				room_slide = i
				room_sub.text = Settings.T("Professor de Vries") + ": " + Settings.T(Rooms.SLIDES[i][1])
				room_sub.size = Vector2(1000, 0)
			if room.t >= Rooms.LECTURE_LEN + 2.5:
				leave_room()
		"neuro":
			# security closes in a few seconds after you walk in, then marches you out
			if room.t > 2.5 and not room.get_meta("escort", false):
				room.set_meta("escort", true)
				talk([["Reception bot", "WELCOME TO NEURO TUNE. DO YOU HAVE AN APPOINTMENT?"], ["You", "Just looking around."],
					["Security bot", "SCANNING... GROOVE RECORDS. COMPETITOR. THIS WAY, PLEASE."],
					["Security bot", ["THE EXIT IS VERY NICE. YOU WILL LIKE THE EXIT.", "MS VANE SENDS HER REGARDS. FROM VERY FAR AWAY.", "PLEASE DO NOT TOUCH THE HOLOGRAPHIC FICUS ON YOUR WAY OUT."].pick_random()]])
			if room.get_meta("escort", false) and convo == null:
				for g in room.guards:
					g.x = move_toward(g.x, pl.pos.x + (10.0 if g == room.guards[0] else 14.0), 70.0 * dt)
					g.y = move_toward(g.y, pl.pos.y + (-6.0 if g == room.guards[0] else 6.0), 70.0 * dt)
				if room.guards[0].x - pl.pos.x < 16:
					pl.path = []
					pl.face = 2; pl.moving = true
					pl.pos.x -= 34.0 * dt
					if pl.pos.x <= 24:
						room.set_meta("escort", false)
						leave_room()
						Game.say("The doors hiss shut behind you. Two red eyes watch until you're off the steps.", false)


## The subtitle line at the bottom of the screen in the lecture hall and the comedy club.
func _room_sub_show() -> void:
	if room_sub == null:
		var lay = CanvasLayer.new()
		lay.layer = 2
		add_child(lay)
		room_sub = Label.new()
		room_sub.add_theme_font_size_override("font_size", 20)
		room_sub.add_theme_color_override("font_color", Color("#f4f1e8"))
		room_sub.add_theme_color_override("font_outline_color", Color(0, 0, 0))
		room_sub.add_theme_constant_override("outline_size", 6)
		room_sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		room_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		room_sub.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
		room_sub.custom_minimum_size = Vector2(1000, 0)
		room_sub.position = Vector2(-500, -150)
		room_sub.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lay.add_child(room_sub)
	room_sub.visible = true


## The Laughing Circuit's door: a ticket for tonight's robot standup.
func _comedy() -> void:
	var c = roundf(20.0 * Game.K())
	var comic = Rooms.COMICS[int(Game.s.m) % Rooms.COMICS.size()]
	popup("The Laughing Circuit", func(v):
		v.add_child(label(Settings.T("A robot doorman with a monocle checks tickets under a marquee of blinking bulbs. Tonight: robot standup, headlined by %s. Two-drink minimum (the drinks are mostly oil).") % comic.n, 16))
		var row = HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		row.add_child(btn(Settings.T("Buy a ticket (%s)") % Game.money(c), func():
			close_popup()
			Game.s.cash -= c
			enter_room("comedy"), Game.s.cash < c))
		row.add_child(btn("Not tonight", close_popup))
		v.add_child(row))


## With the radio off in the shop, DJ Fox plays his own records: a generated track on his deck,
## with a scratch dropped in every few bars. Leaving the shop, switching the radio back on or
## asking him to stop ends it.
func _fox_live(dt: float) -> void:
	var want = pl.scene == "in" and Game.staff("dj") > 0 and not Music.on and not fox_stopped and not title_mode and story == null and cine == null
	if not want:
		if fox_deck != null:
			fox_deck.on = false
			fox_deck.player.stop()
			fox_deck.queue_free()
			fox_deck = null
			_radio_ui()
		return
	if fox_deck == null or fox_deck.bar >= fox_deck.song_bars:
		_fox_next_record()
	fox_deck.player.volume_db = linear_to_db(maxf(0.001, float(Settings.d.music_vol))) - 6.0
	# the scratches: the record pushed back and forth for a moment, on the beat
	if fox_scr_left > 0.0:
		fox_scr_left -= dt
		fox_deck.player.pitch_scale = 0.45 if fmod(fox_scr_left, 0.24) < 0.12 else 1.7
		if fox_scr_left <= 0.0:
			fox_deck.player.pitch_scale = 1.0
	else:
		fox_scr_t -= dt
		if fox_scr_t <= 0.0:
			fox_scr_t = randf_range(10.0, 20.0)
			fox_scr_left = 1.2
			shop.fox_mix("scratch", 1.2)
			Sfx.play("card", -12, 0.8)


func _fox_next_record() -> void:
	if fox_deck == null:
		fox_deck = MusicScript.new()
		add_child(fox_deck)
		fox_deck.dj_mode = true
		fox_deck.song_bars = 32
	var d = fox_deck
	d.on = false
	d.player.stop()
	var st = [0, 1, 3, 4, 2].pick_random()
	d.station = st
	d.trk = d.make_track(st, randi() % 100000)
	d.mute = {}
	d.voices.clear(); d.step = 0; d.bar = 0; d.to_next = 0
	d.on = true
	d.player.play()
	d.pb = d.player.get_stream_playback()
	shop.fox_mix("switch", 2.0)
	_radio_ui()


## Walk up to DJ Fox: say hello, chat, or ask him to stop (or start) playing.
const FOX_HELLO := ["Yo, boss. Crates look good today.", "Hey hey! Hear that bassline? That's the canal's heartbeat.",
	"Boss! Pull up a chair. Actually, don't. That's my chair.", "*blows a smoke ring* Sup. Busy day out there?",
	"Look who it is. The reason I get paid in records and fish."]
const FOX_CHAT := ["I was born in a bin behind Paradiso, you know. Music's in my fur.",
	"My gran ran a pirate radio station out of a fox hole in the Vondelpark. True story. Mostly true.",
	"People ask how I scratch with paws. Practice. And claws. Mostly claws.",
	"Best crowd I ever played? Three robots and a heron. The heron danced.",
	"Neuro Tune offered me a contract. DJ straight into people's brains. I said no. I like watching them dance.",
	"You know what records smell like? Dust, time and somebody else's living room. Best smell in the world.",
	"The cat keeps trying to sit on the decks. I respect the ambition."]
const FOX_INTO := ["Lunar Dub, lately. Slow. Deep. Like walking on the bottom of the canal.",
	"Old Chrome Funk. The kind with real horns, before the robots learned to play them.",
	"Honestly? Whatever the customers are humming. I steal from everyone.",
	"Synthwave, always. Neon, rain, a long drive with nowhere to go."]


func _fox_talk() -> void:
	var playing = fox_deck != null
	var opener = FOX_HELLO.pick_random()
	if playing:
		opener = ["You switched the radio off, so I'm spinning. You're welcome.", "Like this one? Dug it out of a crate this morning."].pick_random()
	popup("DJ Fox", func(v):
		v.add_child(label(Settings.T(opener), 17))
		var h = HBoxContainer.new()
		h.add_theme_constant_override("separation", 10)
		h.add_child(btn("Just saying hi", func(): close_popup(); talk([["DJ Fox", FOX_CHAT.pick_random()]])))
		h.add_child(btn("What are you into?", func(): close_popup(); talk([["DJ Fox", FOX_INTO.pick_random()]])))
		if playing:
			h.add_child(btn("Give it a rest?", func():
				close_popup(); fox_stopped = true
				talk([["DJ Fox", ["Say less. Needle up.", "Fine, fine. Silence is a genre too.", "Taking five. Call me when you miss me."].pick_random()]])))
		else:
			h.add_child(btn("Play us something!", func():
				close_popup(); fox_stopped = false
				if Music.on:
					Music.set_on(false)
				talk([["DJ Fox", ["Say no more. Let me dig something out.", "Radio off, decks on. Watch this.", "Finally. I've been dying to play this one."].pick_random()]])))
		h.add_child(btn("Leave", close_popup))
		v.add_child(h))


## Anouk, the museum guide: join her group tour of the gallery.
func _docent() -> void:
	popup("Guided tour", func(v):
		v.add_child(label("Anouk, a guide in a navy blazer with a red lanyard, smiles. \"The next tour leaves now! Seven paintings, two of them on loan, about two minutes. Just follow me and the group.\"", 16))
		v.add_child(label("Click (or press E) to move her on to the next painting. You can leave whenever you like.", 14, Color("#93a8cc")))
		var h = HBoxContainer.new()
		h.add_theme_constant_override("separation", 12)
		h.add_child(btn("Join the tour", func(): close_popup(); room.start_tour(); Game.say("You join the little group behind Anouk.", false)))
		h.add_child(btn("Not now", close_popup))
		v.add_child(h))


## Mo behind the avondwinkel counter: a different line every visit (the story of the shop, the
## street and the cat), then a few that depend on the hour, the weather and your machines.
const MO_LINES := [
	"Goedenavond! New face. I'm Mo. Nachtwacht has been open since my uncle's time: twenty-four hours, every day of the year. The cat is Sjaak. He's the real boss.",
	"Back again! You're the record shop, yes? My uncle bought his first cassette there. Your mother gave him a discount because he was crying about a girl.",
	"Sjaak likes you. Sjaak likes nobody. Last week he hissed at a man from Neuro Tune and I gave him a whole tin of tuna.",
	"You know what sells best in your machines? VOLT. People in 2070 don't sleep any more. They just top up.",
	"My nephew wants to be a DJ. I told him: get a real job. Like selling crisps at four in the morning.",
	"Neuro Tune offered to buy this place. An 'experience hub', they said. I said: this IS an experience. Smell the coffee.",
	"You look tired, boss. Coffee's on the house. Don't tell Sjaak, he thinks he owns the coffee.",
	"The canal came up through the cellar again last night. Sjaak spent the whole night on top of the crisps, like a captain on his ship.",
	"A tourist asked me if this is a 'real New York bodega'. I said: my friend, New York copied us. We had the cat first.",
	"My uncle used to say: a shop is a light that stays on. Keep yours on too, eh?",
]


func _mo_talk() -> void:
	var n = int(Game.s.flags.get("mo_visits", 0))
	Game.s.flags.mo_visits = n + 1
	var line = ""
	if n < MO_LINES.size():
		line = MO_LINES[n]
	else:
		var opts = ["The usual? I keep a case behind the counter for you now.", "Sjaak caught a robot mouse last night. He brought me the battery as a present."]
		var f = Game.dayf()
		if f > 0.8 or f < 0.15:
			opts.append("The four a.m. crowd: taxi drivers, nurses, robots, and you. My favourite people.")
		if Game.rainy():
			opts.append("Rain is good for business. They run in for an umbrella and leave with crisps, a lottery ticket and a coffee.")
		var empty = 0
		for i in Game.VENDS.size():
			if Game.s.vends.has(str(i)) and Game.vend_stock(i) <= 0:
				empty += 1
		if empty > 0:
			opts.append(Settings.T("One of your machines is empty, my friend. %d of them, actually. People knock on it like a door.") % empty)
		if Game.s.vends.size() >= 4:
			opts.append("Four machines! You're my best customer. I'm naming a crisp flavour after you.")
		line = opts.pick_random()
	talk([["Mo", line]], func(): act.open_avond())


func _pet_sjaak() -> void:
	room.hearts_t = 1.2
	Sfx.play("pop", -10, 1.6)
	var n = int(Game.s.flags.get("sjaak_pets", 0))
	Game.s.flags.sjaak_pets = n + 1
	Game.say(["Sjaak allows it. Three seconds. Then he bites, gently, to remind you who's in charge.", "Sjaak purrs like a little engine and pushes his head into your hand.",
		"Sjaak opens one eye, decides you're acceptable, and goes back to sleep.", "Mo: \"He likes you! Don't let it go to your head.\""][n % 4], false)


## Walk up to a painting: the close-up, with its plaque.
func _painting(i: int) -> void:
	var pt = Rooms.PAINTINGS[i]
	popup(Settings.T(pt.n) + " · Vincent van Gogh, " + pt.y, func(v):
		var c = Rooms.Close.new()
		c.id = pt.id
		c.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		c.custom_minimum_size = Vector2(900, 470)
		v.add_child(c)
		v.add_child(label(pt.d, 16, Color("#ffd27a")))
		var row = HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		row.add_child(btn("< Previous", func(): close_popup(); _painting((i + Rooms.PAINTINGS.size() - 1) % Rooms.PAINTINGS.size())))
		row.add_child(btn("Next >", func(): close_popup(); _painting((i + 1) % Rooms.PAINTINGS.size())))
		row.add_child(btn("Step back", close_popup))
		v.add_child(row))
	if not Game.s.flags.has("vgm_p" + pt.id):
		Game.s.flags["vgm_p" + pt.id] = 1
		if Rooms.PAINTINGS.all(func(q): return Game.s.flags.has("vgm_p" + q.id)):
			Game.s.rep = minf(100.0, Game.s.rep + 1.0)
			Game.say("You've studied every painting in the gallery. Hologram Vincent tips his hat (+1 rep).", false)


func _leave_hb() -> void:
	_district_now("canal")
	pl.scene = "out"; pl.pos = Vector2(Game.s.hbx, 122); pl.path = []
	if pl.get("dog", false):
		street.dog = {"x": pl.pos.x, "y": pl.pos.y, "walk": 0.0, "dir": 1, "sniff": 0.0}


func start_drive() -> void:
	_dismount()
	pl.drive = true; pl.pos = Vector2(Game.s.hbx + 21, 137); pl.path = []; street.fishing = null; pl.spd = 0.0; pl.coast = Vector2.ZERO
	Game.say("You take the wheel. The little engine putters to life.", false)


func _stop_drive() -> void:
	pl.drive = false; Game.s.hbx = pl.pos.x - 21; pl.pos.y = 122; pl.path = []
	Game.say("You moor the boat and hop onto the sidewalk.", false)


func _mount(k: String) -> void:
	if k == "car" and street.tow != null:
		return
	if k == "car" and float(Game.s.get("car_dmg", 0.0)) >= 100.0:
		Districts.tow_offer(self)
		return
	pl.ride = k; pl.pos = Vector2(street.park[k], 129); pl.path = []; pl.face = 3; pl.dance = false; pl.spd = 0.0; pl.coast = Vector2.ZERO
	if k == "moto":
		pl.pos.y = street.LANE_E  # motorbikes ride on the road, not in the bike lane
	if k == "car":
		pl.pos = Vector2(street.park.car, street.LANE_E)
		var mc = street.my_car()
		Sfx.play("moto", -4, 0.7)
		Game.say(Settings.T("You slide into the %s. The dash lights up pink and the engine purrs.") % (mc[1] if mc != null else "car"), false)
		return
	Sfx.play({"moto": "moto", "skate": "board", "bike": "bike_bell"}.get(k, "board"), -2)
	Game.say("VRRRM. The motorcycle roars to life." if k == "moto" else "You kick off on your skateboard." if k == "skate" else "You hop on your bike. Ring ring!", false)


func _dismount() -> void:
	if pl.ride != "":
		street.park[pl.ride] = pl.pos.x
		street.park_d[pl.ride] = street.district
		if pl.ride == "car" and street.district == "wallen" and absf(pl.pos.x - street.CLUB_BAY) < 40:
			street.park.car = street.CLUB_BAY
			Game.say("You pull into the bay outside the club. The bouncer gives the car an approving nod.", false)
		# near a bike rack: lock the bike into the free slot at the end of it
		if pl.ride == "bike" and pl.scene == "out":
			for rx in street.BIKE_RACKS:
				if absf(pl.pos.x - rx) < 26:
					street.park.bike = rx + 18.0
					Sfx.play("click", -6, 0.7)
					Game.say("You lock your bike to the rack. Click it any time to ride again.", false)
					break
		pl.ride = ""
		pl.pos.y = 113


func _unhandled_input(e: InputEvent) -> void:
	var press = (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT) or (e is InputEventKey and e.pressed and not e.echo) or (e is InputEventJoypadButton and e.pressed)
	if gig.visible:
		if press and gig.t > 0.4:
			gig.visible = false
		get_viewport().set_input_as_handled()
		return
	if launch.visible:
		if press and launch.t > 0.6:
			launch.finish()
		get_viewport().set_input_as_handled()
		return
	if story != null and overlay == null:
		if press:
			if (e is InputEventKey and e.keycode == KEY_ESCAPE) or (e is InputEventJoypadButton and e.button_index == JOY_BUTTON_B):
				_story_end()
			else:
				_story_adv()
			get_viewport().set_input_as_handled()
		return
	if convo != null and overlay == null:
		if press:
			if (e is InputEventKey and e.keycode == KEY_ESCAPE) or (e is InputEventJoypadButton and e.button_index == JOY_BUTTON_B):
				_convo_end()
			else:
				_convo_adv()
			get_viewport().set_input_as_handled()
		return
	if cine != null:
		if press:
			_cine_end()
			get_viewport().set_input_as_handled()
		return
	if aiming() and overlay == null:
		if e is InputEventMouseMotion:
			shop.reticle = _room_pos(e.position)
		if (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT):
			_shoot(_room_pos(e.position))
			get_viewport().set_input_as_handled()
			return
		if e is InputEventJoypadButton and e.pressed and e.button_index == JOY_BUTTON_A:
			_shoot(shop.reticle)
			get_viewport().set_input_as_handled()
			return
	if overlay != null:
		# Esc, controller B or right-click backs out of any pop-up that has a way out
		var back = (e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_ESCAPE) or (e is InputEventJoypadButton and e.pressed and e.button_index == JOY_BUTTON_B) \
			or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_RIGHT)
		if back:
			_back_out()
			get_viewport().set_input_as_handled()
		return
	# the menu screen: Tab (or controller Y... Start) opens and closes it; Esc or right-click closes it
	if not title_mode and e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_TAB:
		toggle_menu(); get_viewport().set_input_as_handled(); return
	if not title_mode and e is InputEventJoypadButton and e.pressed and e.button_index == JOY_BUTTON_START:
		toggle_menu(); get_viewport().set_input_as_handled(); return
	if menu_on:
		var shut = (e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_ESCAPE) or (e is InputEventJoypadButton and e.pressed and e.button_index == JOY_BUTTON_B) \
			or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_RIGHT)
		if shut:
			set_menu(false); get_viewport().set_input_as_handled(); return
		if e is InputEventJoypadButton and e.pressed:
			if e.button_index == JOY_BUTTON_RIGHT_SHOULDER:
				_cycle_tab(1)
			elif e.button_index == JOY_BUTTON_LEFT_SHOULDER:
				_cycle_tab(-1)
			elif e.button_index == JOY_BUTTON_BACK:
				_settings()
			get_viewport().set_input_as_handled()
			return
	# switch tabs: number keys 1-0, or the controller's right shoulder / triggers (opens the menu)
	if e is InputEventKey and e.pressed and not e.echo and e.keycode >= KEY_0 and e.keycode <= KEY_9:
		var ti = (int(e.keycode) - int(KEY_1)) if e.keycode != KEY_0 else 9
		var tabs_now = _tab_names()
		if ti >= 0 and ti < tabs_now.size():
			set_menu(true, tabs_now[ti])
		return
	if e is InputEventJoypadButton and e.pressed and e.button_index == JOY_BUTTON_RIGHT_SHOULDER:
		_cycle_tab(1); return
	if e is InputEventJoypadButton and e.pressed and e.button_index == JOY_BUTTON_BACK:
		_settings(); return
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_RIGHT and pl.walk_on:
		# right-click stops walking to wherever you were heading
		pl.path = []; pl.act = {}
		return
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		if e.position.y > world_base.y + 720 or menu_on:
			return
		var p: Vector2 = (e.position - world_base - _zoom_offset()) / (SCALE * zoom)
		if pl.scene != "out":
			p.x -= Pix.ROOM_OX
		if p.y > 144:
			return
		if pl.scene == "in":
			var qa = shop.ask_at(p)
			if qa != null:
				_ask_popup(qa)
				return
			var pk = shop.pet_at(p) if Game.pets_home() == "in" else null
			if pk != null:
				_pet_popup(pk)
				return
		if pl.scene == "hboat" and Game.pets_home() == "hboat":
			var hk = hboat.pet_at(p)
			if hk != null:
				_pet_popup(hk)
				return
		if not pl.walk_on:
			# no need to press Walk first: clicking the floor steps out from behind the counter
			if pl.scene == "in" and shop.click(p).get("act", "") == "till":
				return
			_toggle_walk()
		match pl.scene:
			"in": _walk_to(shop.click(p))
			"out": _walk_to(street.click(p))
			"casino": _walk_to(casino.click(p))
			"park": _walk_to(park.click(p))
			"club": _walk_to(club.click(p))
			"hboat": _walk_to(hboat.click(p))
			"room": _walk_to(room.click(p))
	elif e is InputEventJoypadButton and e.pressed:
		match e.button_index:
			JOY_BUTTON_A: _interact()
			JOY_BUTTON_Y: _toggle_walk()
			JOY_BUTTON_RIGHT_STICK: _set_speed(0.0 if not paused else speed)
			JOY_BUTTON_B: _ride_key()
			JOY_BUTTON_X: act.smoke()
			JOY_BUTTON_LEFT_SHOULDER:
				if pl.scene == "out" and pl.ride in ["car", "moto"]:
					honk()
				else:
					_toggle_dance()
	elif e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_SPACE:
				if pl.scene == "room" and room.kind == "comedy":
					room.advance()
				elif pl.scene == "out" and pl.ride in ["car", "moto"] and not paused:
					honk()
				else:
					_set_speed(0.0 if not paused else speed)
			KEY_Q: _toggle_walk()
			KEY_F: _toggle_dance()
			KEY_F11: Settings.set_v("fullscreen", not bool(Settings.d.fullscreen))
			KEY_EQUAL, KEY_KP_ADD: _set_zoom(0.5)
			KEY_MINUS, KEY_KP_SUBTRACT: _set_zoom(-0.5)
			KEY_E, KEY_ENTER: _interact()
			KEY_ESCAPE: _settings()
			KEY_M:
				if pl.walk_on and pl.scene == "out" and overlay == null:
					Districts.open_tram(self, false)
			KEY_B:
				if pl.scene == "out":
					if pl.drive:
						_stop_drive()
					elif pl.ride != "":
						_dismount()
					else:
						for k in ["car", "moto", "bike", "skate"]:
							if (street.my_car() != null if k == "car" else Game.up(k) > 0) and street.park_d[k] == street.district and absf(street.park[k] - pl.pos.x) < 16:
								_mount(k)
								break


## Walked or rode into someone in the bike lane.
func _bump() -> void:
	if pl.ride != "":
		_dismount()
	pl.path = []; pl.act = {}; pl.dance = false; pl.moving = false
	pl.pos.y = 120
	pl.stun = 1.2
	pl.grace = 3.5
	shake_screen(0.25)
	Game.say(["Ouch! You collided with a cyclist.", "WHAM. Watch the bike lane!", "You and a rider go down in a heap. Sorry!", "\"Hey! Bike lane!\" Somebody's having a bad day."].pick_random(), false)


const BACK_WORDS := ["Back", "Done", "Leave", "Not now", "Walk away", "Back away", "No thanks", "Close", "Maybe later"]


## Press the pop-up's "back"/"leave" style button if it has one (choices in events have none).
func _back_out() -> void:
	for b in overlay.find_children("*", "Button", true, false):
		for w in BACK_WORDS:
			if b.text.begins_with(w) and not b.disabled:
				b.pressed.emit()
				return


func _tab_names() -> Array:
	var a = ["stock", "shop", "staff", "pets", "party", "chain", "label", "goals", "research", "charts"]
	if Game.s.club.owned:
		a.append("club")
	if NetCafe.N().owned:
		a.append("netcafe")
	return a


func _cycle_tab(d: int) -> void:
	var a = _tab_names()
	var i = a.find(tab)
	set_menu(true, a[posmod(i + d, a.size())])


func _ride_key() -> void:
	if pl.scene != "out":
		return
	if pl.drive:
		_stop_drive()
	elif pl.ride != "":
		_dismount()
	else:
		for k in ["car", "moto", "bike", "skate"]:
			if (street.my_car() != null if k == "car" else Game.up(k) > 0) and street.park_d[k] == street.district and absf(street.park[k] - pl.pos.x) < 16:
				_mount(k)
				return


## Ran into the car in front at speed: a dent, a crunch, and maybe a breakdown.
func _car_crash(at: Vector2) -> void:
	if pl.ride != "car" or pl.scene != "out" or float(pl.get("spd", 0.0)) < 0.35 or not street.car_blocked(at):
		return
	var hit = 6.0 + float(pl.spd) * 22.0
	Game.s.car_dmg = minf(100.0, float(Game.s.get("car_dmg", 0.0)) + hit)
	pl.spd = 0.0
	Sfx.play("thump", 4.0, 0.7)
	shake_screen(0.35)
	if float(Game.s.car_dmg) >= 100.0:
		_dismount()
		Game.say("CRUNCH. Steam pours out of the bonnet and the dashboard goes dark. The car won't start. Call a tow to the Pistons garage at the edge of town.", false)
		Districts.tow_offer.call_deferred(self)
	else:
		Game.say(Settings.T("CRUNCH! You rear-end the car in front. Damage: %d%%. The Pistons garage at the edge of town can fix it.") % int(Game.s.car_dmg), false)


## Beep beep. Pedestrians in the road jump aside, and the car in front honks back now and then.
var honk_t := 0.0


func honk() -> void:
	if honk_t > 0.0:
		return
	honk_t = 0.35
	Sfx.play("honk", -3.0 if pl.ride == "car" else -1.0, 1.0 if pl.ride == "car" else 1.3)
	street.honked(pl.pos)


## Use whatever is in front of you (E / Enter / controller A).
func _interact() -> void:
	if overlay != null or title_mode:
		return
	if pl.scene == "room" and room.kind == "comedy":
		room.advance()
		return
	if pl.scene == "room" and room.kind == "vgm" and room.tour != null and room.tour.phase != "done":
		room.tour_next()
		return
	if not pl.walk_on:
		_toggle_walk()
		return
	if pl.scene == "out":
		if pl.drive:
			return _stop_drive()
		if pl.ride != "":
			return _dismount()
		if street.fishing != null and (street.fishing.st == "bite" or street.fishing.st == "reel"):
			return street.catch_fish()
	var view = {"in": shop, "out": street, "casino": casino, "hboat": hboat, "club": club, "park": park, "room": room}[pl.scene]
	var off = Vector2(street.cam_x, 0) if pl.scene == "out" else Vector2.ZERO
	for probe in [Vector2(0, -8), Vector2(0, -16), Vector2(-10, -8), Vector2(10, -8), Vector2(0, -24), Vector2(0, 6)]:
		var r = view.click(pl.pos + probe - off)
		if r.get("act", "") in ["", "wait", "norod", "fish", "catch"]:
			continue
		if not r.has("to") or r.to.distance_to(pl.pos) < 24:
			_walk_to(r)
			return
	if pl.scene == "out" and pl.pos.y >= 124 and Game.up("rod") > 0:
		street.start_fish()
		return
	Game.say("Nothing to use here. Walk up to something and press E (or A on a controller).", false)


func _toggle_walk() -> void:
	pl.walk_on = not pl.walk_on
	pl.scene = "in"; pl.pos = Vector2(26, 96); pl.path = []; pl.seat = -1; pl.ride = ""; pl.drive = false; pl.dance = false
	street.fishing = null
	walk_btn.text = "Back to till" if pl.walk_on else "Walk"
	if pl.walk_on:
		Game.say("Out from behind the counter: nobody gets served until you click the counter to go back!" if Game.staff("clerk") == 0 else "Out from behind the counter: your clerk bots cover the register.", false)


## Dance on the spot (F key / left shoulder). Works anywhere you can walk.
func _toggle_dance() -> void:
	if not pl.walk_on or overlay != null or title_mode:
		return
	if pl.ride != "" or pl.drive or pl.seat >= 0:
		Game.say("Hop off first, then dance.", false)
		return
	pl.dance = not pl.dance
	pl.path = []; pl.act = {}
	if pl.dance:
		Game.say("Busting a move! Hit the light-up floor in the shop to dance with the crowd." if not (pl.scene == "in" and shop.on_floor(pl.pos)) else "You hit the dance floor!", false)


func _notification(what: int) -> void:
	# save when the window is closed, so nothing since the last autosave is lost
	if what == NOTIFICATION_WM_CLOSE_REQUEST and not title_mode and not Game.s.is_empty():
		Game.save_game()


func _set_speed(v: float) -> void:
	if v == 0.0:
		paused = true
	else:
		paused = false
		speed = v
	for b in speed_btns:
		b.button_pressed = (b.get_meta("v") == 0.0 and paused) or (not paused and b.get_meta("v") == speed)


# ---------- pop-ups and events ----------
func btn(t: String, cb: Callable, disabled := false) -> Button:
	var b = Button.new()
	b.text = t
	b.disabled = disabled
	b.custom_minimum_size = Vector2(0, 40)
	b.pressed.connect(func(): Sfx.play("click", -8))
	b.pressed.connect(cb)
	return b


func label(t: String, size := 18, color := Color("#e8f4ff")) -> Label:
	var l = Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", int(size * 1.3))
	l.add_theme_color_override("font_color", color)
	if t.length() > 50:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size = Vector2(720, 0)
	return l


func popup(title: String, build: Callable) -> void:
	if osk != null:
		osk.queue_free()
		osk = null
	if overlay:
		overlay.queue_free()
		overlay.visible = false
	overlay = PanelContainer.new()
	var sb = UiArt.frame(Color("#141a2e"), Color("#4ff3ff"), Color("#9fefff"), 4)
	sb.set_content_margin_all(22)
	overlay.add_theme_stylebox_override("panel", sb)
	overlay.custom_minimum_size = Vector2(760, 0)
	overlay.theme = theme
	ui.add_child(overlay)
	var v = VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	overlay.add_child(v)
	Sfx.play("open", -12, 1.0, 0.25)
	var tl = label(title, 13, Color("#4ff3ff"))
	tl.add_theme_font_override("font", PIX_FONT)
	v.add_child(tl)
	build.call(v)
	var me = overlay
	me.modulate.a = 0.0
	await get_tree().process_frame
	if is_instance_valid(me):
		me.size = Vector2.ZERO
		await get_tree().process_frame
	if is_instance_valid(me):
		me.size = Vector2.ZERO
		me.position = Vector2((1280 - me.size.x) / 2.0, maxf(10, (720 - me.size.y) / 2.0))
		me.pivot_offset = me.size / 2.0
		me.scale = Vector2(0.94, 0.94)
		var tw = create_tween().set_parallel()
		tw.tween_property(me, "modulate:a", 1.0, 0.14)
		tw.tween_property(me, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		for b in me.find_children("*", "BaseButton", true, false):
			if not b.disabled and b.focus_mode != Control.FOCUS_NONE and b.is_visible_in_tree():
				b.grab_focus()
				break


func close_popup() -> void:
	if osk != null:
		osk.queue_free()
		osk = null
	if overlay:
		overlay.queue_free()
		overlay = null
	_rebuild()
	_next_event()


func _next_event() -> void:
	if overlay != null or events.is_empty() or story != null or cine != null or convo != null:
		return
	var e = events.pop_front()
	popup(e.t, func(v):
		v.add_child(label(e.x, 18))
		for o in e.o:
			v.add_child(btn(o[0], func():
				close_popup()
				var msg = o[1].call()
				if msg is String and msg != "":
					Game.say(msg)
				Game.check_goals())))


func _start_robbery() -> void:
	if pl.walk_on:
		_dismount()
		pl.drive = false
		pl.scene = "in"; pl.pos = Vector2(26, 96); pl.path = []
		Game.say("Your implant buzzes: something is wrong at the shop. You rush back behind the counter.")
	shop.start_robbery()


func rob_event() -> void:
	var k = Game.K()
	var take = roundf(minf(maxf(0, Game.s.cash) * 0.3, 2500 * k))
	var o = []
	if Game.up("gun") > 0:
		o.append(["Grab the pistol from under the counter", func():
			_start_aim(take)
			return "You duck behind the counter and grab the pistol. He's moving. Click on him to shoot! (3 shots)"])
	if Game.staff("guard") > 0:
		o.append(["Signal your security mech", func():
			shop.robber.st = "down"; shop.robber.t = 0.0
			Game.s.rep = minf(100, Game.s.rep + 3)
			return "Your security mech tackles him. Police are on the way. +3 rep."])
	o.append([Settings.T("Hand over the cash (%s)") % Game.money(take), func():
		Game.s.cash -= take
		shop.robber.st = "flee"
		return Settings.T("He grabs %s and runs out into the rain.") % Game.money(take)])
	if Game.up("gun") == 0 and Game.staff("guard") == 0:
		o.append(["Refuse and stare him down", func():
			shop.robber.st = "flee"
			if randf() < 0.5:
				return "He loses his nerve and bolts. (Maybe buy a pistol in the Shop tab.)"
			return "He shoves you, grabs an armful of records and runs."])
	Game.event("Robbery!", "A man in a ski mask walks up to the counter and pulls a gun. \"The cash. Now. Nobody gets hurt.\"", o)


# ---------- the shootout: click (or aim with the stick and press A) to shoot the robber ----------
var rob_take := 0.0


func _start_aim(take: float) -> void:
	rob_take = take
	shop.start_aim()


func aiming() -> bool:
	return pl.scene == "in" and shop.robber != null and shop.robber.st == "aim"


## Screen position -> room position (the same maths a click uses).
func _room_pos(screen: Vector2) -> Vector2:
	var p: Vector2 = (screen - world_base - _zoom_offset()) / (SCALE * zoom)
	if pl.scene != "out":
		p.x -= Pix.ROOM_OX
	return p


func _shoot(p: Vector2) -> void:
	var r = shop.robber
	if r == null or r.st != "aim" or int(r.shots) <= 0:
		return
	r.shots = int(r.shots) - 1
	shop.shot_at(p)
	Sfx.play("thump", 2.0, 1.6)
	shake_screen(0.15)
	if absf(p.x - r.x) <= 5.0 and p.y >= r.y - 16.0 and p.y <= r.y + 1.0:
		r.st = "down"; r.t = 0.0
		var k = Game.K()
		var bounty = roundf(500 * k)
		Game.s.cash += bounty
		Game.s.rep = minf(100, Game.s.rep + 6)
		Game.say(Settings.T("BANG! The robber drops. A police drone hauls him off, and there's a %s reward. +6 rep.") % Game.money(bounty))
		Game.s.flags.mayor_due = int(Game.s.m) * Game.DAYS + Game.day_i() + 1
		Game.s.flags.mayor_kind = "hero"
		return
	if randf() < 0.35 or int(r.shots) <= 0:
		_rob_fires()


## Missed, or ran out of time: he fires back (often), or bolts with the cash.
func aim_timeout() -> void:
	_rob_fires(0.6)


func _rob_fires(chance := 1.0) -> void:
	var r = shop.robber
	if r == null:
		return
	Game.s.cash -= rob_take
	if randf() > chance:
		r.st = "flee"
		Game.say(Settings.T("He ducks your shots, grabs %s from the till and runs out into the rain.") % Game.money(rob_take))
		return
	r.st = "fire"; r.t = 0.0
	shop.rob_fire()
	Sfx.play("thump", 4.0, 0.9)
	shake_screen(0.5)
	fade_rect.color = Color(0.7, 0.0, 0.05, 0.85)
	create_tween().tween_property(fade_rect, "color", Color(0.0, 0.0, 0.0, 1.0), 1.2)
	await get_tree().create_timer(1.3).timeout
	if shop.robber != null:
		shop.robber.st = "flee"
	var bill = roundf(1200 * Game.K())
	var boat = Game.up("hboat") > 0
	talk([["", "He fires back. Something hot slams into your shoulder, and the shop spins away into the dark."],
		["Nurse bot", "Patient stable. Bullet removed. A graze, really. You were very lucky."],
		["Nurse bot", Settings.T("Your bill comes to %s. Please rate your stay five stars.") % Game.money(bill)],
		["", "You wake up in your bunk on the houseboat, arm in a sling. The canal rocks you gently." if boat else "You wake up on the old couch in the back of the shop, arm in a sling."]], func():
			Game.s.cash -= bill
			Game.s.flags.hospital_bill = bill
			Game.s.mt = minf(Game.s.mt + Game.DAY * 0.5, Game.DAY * Game.DAYS - 1.0)
			pl.dog = false
			if boat:
				_dismount()
				pl.scene = "hboat"; pl.pos = Vector2(54, 118); pl.walk_on = true
			else:
				pl.scene = "in"; pl.pos = Vector2(26, 96)
			pl.path = []
			Game.s.flags.mayor_due = int(Game.s.m) * Game.DAYS + Game.day_i() + 1
			Game.s.flags.mayor_kind = "wounded"
			Game.say(Settings.T("Hospital bill: %s. The robber got away with %s.") % [Game.money(bill), Game.money(rob_take)]))
	create_tween().tween_property(fade_rect, "color:a", 0.0, 1.0)


## The day after a shootout: the mayor comes by with a news crew.
func _mayor_visit() -> void:
	var kind = str(Game.s.flags.get("mayor_kind", "hero"))
	Game.s.flags.erase("mayor_due")
	var lines = [["", "Next morning, a knock at the door. Mayor van Dijk is outside, with a news crew from Canal News 24 right behind."]]
	if kind == "wounded":
		var bill = float(Game.s.flags.get("hospital_bill", 0.0))
		lines += [["Mayor van Dijk", "I heard what happened. How's the shoulder? You took a bullet for your shop, and the whole city is talking about it."],
			["Reporter", "Canal News 24, we're live! You faced down an armed robber. Would you do it again?"],
			["You", "...Maybe I'd aim better."],
			["Reporter", "Brave words from a brave shopkeeper. Back to the studio!"],
			["Mayor van Dijk", "The city will pay your hospital bill. And every police drone in Amsterdam is looking for that man."],
			["", Settings.T("The city pays back your %s hospital bill. +4 rep, and the interview brings in extra shoppers this month.") % Game.money(bill)]]
		Game.s.cash += bill
		Game.s.rep = minf(100, Game.s.rep + 4)
	else:
		lines += [["Mayor van Dijk", "So this is the shopkeeper who stood up to an armed robber. Amsterdam owes you one."],
			["Reporter", "Canal News 24, we're live! What went through your head when he pulled that gun?"],
			["You", "Honestly? That nobody robs Mom's shop."],
			["Reporter", "There you have it, folks. The hero of the canal!"],
			["Mayor van Dijk", "On behalf of the city: the key to the canal. Mostly ceremonial. Mostly."],
			["", "+5 rep for the whole canal, and the interview brings in extra shoppers this month."]]
		Game.s.rep = minf(100, Game.s.rep + 5)
	Game.s.fx.append({"k": "visits", "v": 1.15, "until": Game.s.m + 1})
	Game.s.flags.erase("hospital_bill")
	talk(lines)


## The franchise globe: spin it, click a city, open or grow a branch from the side panel.
const Globe := preload("res://scripts/globe.gd")
var globe_info: VBoxContainer
var globe_sel := ""


func _world_map() -> void:
	popup("World map · Groove Records worldwide", func(v):
		var h = HBoxContainer.new()
		h.add_theme_constant_override("separation", 18)
		var g = Globe.new()
		g.sel = globe_sel
		g.picked.connect(func(id): globe_sel = id; _globe_info())
		h.add_child(g)
		globe_info = VBoxContainer.new()
		globe_info.custom_minimum_size = Vector2(330, 0)
		globe_info.add_theme_constant_override("separation", 8)
		h.add_child(globe_info)
		v.add_child(h)
		_globe_info()
		v.add_child(btn("Close", close_popup)))
	if overlay:
		overlay.custom_minimum_size = Vector2(1180, 0)


func _globe_info() -> void:
	if globe_info == null or not is_instance_valid(globe_info):
		return
	for c in globe_info.get_children():
		c.queue_free()
	var y = Game.year()
	var k = Game.K()
	var total = 0.0
	for id in Game.s.br:
		total += float(Game.s.br_last.get(id, 0.0))
	globe_info.add_child(label(Settings.T("Branches: %d · last month %s") % [Game.s.br.values().filter(func(x): return int(x) > 0).size(), Game.money(total)], 15, Color("#93a8cc")))
	var city = null
	for c in Game.CITIES:
		if c.id == globe_sel:
			city = c
	if city == null:
		globe_info.add_child(label("Click a glowing city on the globe, or one of the colonies in orbit.", 17))
		return
	var lv = int(Game.s.br.get(city.id, 0))
	var need = mini(80, 40 + Game.s.br.size() * 5)
	var t = label(city.n, 13, Color("#4ff3ff"))
	t.add_theme_font_override("font", PIX_FONT)
	globe_info.add_child(t)
	globe_info.add_child(label(["No branch yet", "Shop", "Megastore", "Flagship"][lv], 17, Color("#5dff9a") if lv else Color("#93a8cc")))
	# a little postcard of the branch: click it to see it big
	var pc = CityView.new()
	pc.city = city.id
	pc.level = lv
	pc.custom_minimum_size = Vector2(320, 180)
	pc.tooltip_text = "Click to visit"
	pc.clicked.connect(_city_postcard.bind(city.id))
	globe_info.add_child(pc)
	var genres = ", ".join(city.g.map(func(x): return Game.genre(x).n))
	globe_info.add_child(label(Settings.T("Loves %s") % genres, 16))
	globe_info.add_child(label(Settings.T("City fit %d%%") % int(Game.fit(city, y) * 100), 16))
	if lv:
		globe_info.add_child(label(Settings.T("Last month %s%s") % [Game.money(Game.s.br_last.get(city.id, 0)), " · manager hired" if Game.s.mgr.has(city.id) else ""], 16))
	else:
		globe_info.add_child(label(Settings.T("Estimated %s a month") % Game.money(Game.br_est(city, 1, y)), 16))
	if lv < 3:
		var cost = Game.branch_cost(city, lv)
		var b = btn(("Expand for " if lv else "Open a branch for ") + Game.money(cost), func(): Game.open_branch(city.id); _globe_info())
		b.disabled = Game.s.cash < cost or (lv == 0 and Game.s.rep < need)
		globe_info.add_child(b)
		if lv == 0 and Game.s.rep < need:
			globe_info.add_child(label(Settings.T("Needs rep %d.") % need, 14, Color("#ff8a6a")))
	if lv > 0 and not Game.s.mgr.has(city.id):
		globe_info.add_child(btn(Settings.T("Hire a manager (%s a month)") % Game.money(Game.MGR_WAGE * k * Game.BILL), func(): Game.hire_mgr(city.id); _globe_info()))
	if city.id == "luna" or city.id == "mars":
		var fc = trip_cost(city.id)
		var fb = btn(Settings.T("Fly there (%s)") % Game.money(fc), fly_to.bind(city.id))
		fb.disabled = lv == 0 or Game.s.cash < fc or Game.s.rep < TRIP_REP
		globe_info.add_child(fb)
		if lv == 0:
			globe_info.add_child(label("Open a branch first: then there's somewhere to land.", 14, Color("#93a8cc")))
		elif Game.s.rep < TRIP_REP:
			globe_info.add_child(label(Settings.T("The space line only sells tickets to well-known people (needs %d rep).") % int(TRIP_REP), 14, Color("#ff8a6a")))


## A special visitor at the counter: their lines in the dialogue box, then what the visit does.
func vip_talk(c: Dictionary) -> void:
	var v = shop.vip_def(c.vip)
	var lines = []
	for l in v[4]:
		lines.append([v[3], l])
	talk(lines, _vip_after.bind(c))


func _vip_after(c: Dictionary) -> void:
	var k = Game.K()
	var done = func(): shop.leave(c, "h")
	match c.vip:
		"mayor":
			Game.s.rep = minf(100.0, Game.s.rep + 2.0)
			talk([["You", "Thank you, Mayor. I'll do her proud."], ["Mayor van Dijk", "See that you do. And pay your taxes on time!"]], done)
		"henk":
			var gid = Game.s.slots.filter(func(x): return x != null)
			var g = gid[0] if gid.size() > 0 else "rock"
			Game.s.stock[g] = int(Game.s.stock.get(g, 0)) + 40
			Game.say(Settings.T("Henk's box: 40 of Mom's old %s records added to the crate.") % Game.genre(g).n)
			done.call()
		"mira":
			popup("Mira", func(pv):
				pv.add_child(label("Mira smiles and flips through the Lunar Dub crate. \"I should get back before the coffee line riots.\"", 17))
				pv.add_child(btn("Come by the Green Canal later? I'd love a coffee.", func():
					close_popup()
					Game.s.flags["met_mira"] = 1
					var r = act.rom("mira")
					r.a = float(r.a) + 15.0
					talk([["Mira", "It's a date. Well. A coffee. We'll see!"]], done)))
				pv.add_child(btn("Nice to meet you. Enjoy the records!", func():
					close_popup()
					Game.s.flags["met_mira"] = 1
					talk([["Mira", "You too! See you around the canal."]], done))))
		"critic":
			var v = Game.vibe()
			if v >= 30:
				Game.s.rep = minf(100.0, Game.s.rep + 6.0)
				talk([["CRITIC-9000", "REVIEW COMPLETE. FOUR AND A HALF STARS. THE AMBIENCE IS... DELIGHTFUL. I HAVE NEVER SAID THAT BEFORE."]], done)
			else:
				Game.s.rep = maxf(0.0, Game.s.rep - 5.0)
				talk([["CRITIC-9000", "REVIEW COMPLETE. TWO STARS. CRATES ADEQUATE. VIBE: INSUFFICIENT. INVEST IN AMBIENCE."]], done)
		"inspector":
			var decor = 0
			for u in ["lava", "fish", "neon", "booth", "stereo"]:
				decor += Game.up(u)
			if decor >= 4 and Game.vibe() < 40:
				var fine = roundf(250 * k)
				Game.s.cash -= fine
				talk([["City inspector", Settings.T("Too much clutter for the crowd you draw, and that gravity lounge is a fire hazard. That's a %s fine.") % Game.money(fine)]], done)
			else:
				talk([["City inspector", "Clean exits, sensible wiring. You pass. Your mother ran a tidy shop too."]], done)
		"kosmo":
			Game.s.rep = minf(100.0, Game.s.rep + 4.0)
			talk([["DJ Kosmo", "I'm shouting you out on my set tonight. Expect some new faces."]], done)
		_:
			done.call()


const CityView := preload("res://scripts/city_view.gd")
const HeatwaveView := preload("res://scripts/heatwave_view.gd")


## The main story's monthly beat; waits for any open popup or conversation to finish first.
func _story_month() -> void:
	if title_mode or story != null or cine != null:
		return
	if overlay != null or convo != null:
		get_tree().create_timer(1.5).timeout.connect(_story_month)
		return
	Story.month(self)


## The heatwave's title card: shown when July arrives (after whatever popup is open closes).
func _heatwave_card() -> void:
	if overlay != null or convo != null:
		get_tree().create_timer(1.0).timeout.connect(_heatwave_card)
		return
	Sfx.play("jackpot", -6)
	popup("Heatwave", func(v):
		var hv = HeatwaveView.new()
		hv.custom_minimum_size = Vector2(1024, 576)
		v.add_child(hv)
		v.add_child(label("It's July, and the North Sea air has gone tropical. For the whole month (and August too, every other year) Amsterdam bakes at 41 degrees: palm trees on the canal, pastel suits, neon sunsets and a striped sun over the water.", 16, Color("#ffd2ec")))
		v.add_child(label("The sunsets go neon and the canal goes full Miami. Enjoy it while it lasts, and keep the crates full.", 16, Color("#93e8ff")))
		v.add_child(btn("Stay cool", close_popup)))
	if overlay:
		overlay.custom_minimum_size = Vector2(1080, 0)


## A big postcard of a branch city: your storefront in its own skyline.
func _city_postcard(id: String) -> void:
	var city = null
	for c in Game.CITIES:
		if c.id == id:
			city = c
	if city == null:
		return
	var lv = int(Game.s.br.get(id, 0))
	popup(city.n + ("" if lv == 0 else " · " + ["", "Shop", "Megastore", "Flagship"][lv]), func(v):
		var pc = CityView.new()
		pc.city = id
		pc.level = lv
		pc.custom_minimum_size = Vector2(1024, 576)
		v.add_child(pc)
		var genres = ", ".join(city.g.map(func(x): return Game.genre(x).n))
		v.add_child(label((Settings.T("Last month %s. ") % Game.money(Game.s.br_last.get(id, 0)) if lv else "No branch here yet. ") + Settings.T("Locals love %s.") % genres, 16, Color("#93a8cc")))
		v.add_child(btn("Back to the world map", func(): globe_sel = id; _world_map())))
	if overlay:
		overlay.custom_minimum_size = Vector2(1080, 0)


## The room the pets live in (the houseboat once you own it, otherwise the shop).
func pet_room():
	return hboat if Game.pets_home() == "hboat" else shop


## Walk the dog: he follows you on a leash out on the canal street.
func _toggle_dog_walk() -> void:
	pl.dog = not pl.get("dog", false)
	if pl.dog:
		if not pl.walk_on:
			_toggle_walk()
		street.dog = {"x": pl.pos.x, "y": pl.pos.y, "walk": 0.0, "dir": 1, "sniff": 0.0}
		Game.say(Settings.T("%s grabs his leash and spins in circles. Head out the door for a walk!") % Game.s.pets.dog.n, false)
	else:
		Game.say(Settings.T("Walk's over. %s trots back to his spot.") % Game.s.pets.dog.n, false)


func _pet_popup(k: String) -> void:
	var P0 = Game.s.pets[k]
	var h = int(P0.h)
	popup(Settings.T("%s the %s") % [P0.n, k], func(v):
		v.add_child(label(("Tail going a mile a minute." if k == "dog" else "Purring like a tiny engine.") if h >= 60 else ("Staring at the empty bowl. Pointedly." if h < 25 else "Doing fine, but would not say no to a snack.") + Settings.T(" Fullness: %d%%.") % h, 18))
		var row = HBoxContainer.new()
		row.add_child(btn(Settings.T("Feed (%s)") % Game.money(6 * Game.K()), func():
			if Game.feed(k):
				pet_room().go_bowl(k)
			close_popup(), h > 90))
		row.add_child(btn("Pet " + ("him" if k == "dog" else "her"), func(): Game.pat(k); close_popup()))
		if k == "dog":
			row.add_child(btn("Stop the walk" if pl.get("dog", false) else "Take him for a walk", func():
				close_popup()
				_toggle_dog_walk()))
		row.add_child(btn("Close", close_popup))
		v.add_child(row))


# ---------- UI ----------
var tab_row: HBoxContainer


## Longer words in other languages: shrink the tab row's text so everything still fits.
func _lang_layout() -> void:
	if tab_row == null:
		return
	var small = str(Settings.d.get("lang", "en")) != "en"
	tab_row.add_theme_constant_override("separation", 3 if small else 6)
	for b in tab_row.get_children():
		if b is Button:
			if small:
				b.add_theme_font_size_override("font_size", 15)
			else:
				b.remove_theme_font_size_override("font_size")


func _build_ui() -> void:
	ui = CanvasLayer.new()
	ui.layer = 2
	add_child(ui)
	toasts = VBoxContainer.new()
	toasts.position = Vector2(20, 64)
	toasts.custom_minimum_size = Vector2(1240, 0)
	toasts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	toasts.theme = theme
	ui.add_child(toasts)
	# the speedometer, shown while you ride or steer the boat
	engine = EngineAudio.new()
	add_child(engine)
	kmh_box = PanelContainer.new()
	var ksb = StyleBoxFlat.new()
	ksb.bg_color = Color(0.03, 0.04, 0.08, 0.85)
	ksb.border_color = Color("#4ff3ff")
	ksb.set_border_width_all(2)
	ksb.set_content_margin_all(8)
	kmh_box.add_theme_stylebox_override("panel", ksb)
	kmh_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kmh_lbl = Label.new()
	kmh_lbl.add_theme_font_override("font", PIX_FONT)
	kmh_lbl.add_theme_font_size_override("font_size", 20)
	kmh_lbl.add_theme_color_override("font_color", Color("#c6ff4f"))
	kmh_lbl.custom_minimum_size = Vector2(150, 0)
	kmh_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	kmh_box.add_child(kmh_lbl)
	kmh_box.visible = false
	ui.add_child(kmh_box)
	zoom_box = HBoxContainer.new()
	zoom_box.add_theme_constant_override("separation", 6)
	zoom_box.theme = theme
	var zm = btn("-", _set_zoom.bind(-0.5))
	var zp = btn("+", _set_zoom.bind(0.5))
	for zb in [zm, zp]:
		zb.custom_minimum_size = Vector2(48, 40)
		zb.tooltip_text = "Zoom"
		zoom_box.add_child(zb)
	ui.add_child(zoom_box)
	var panel = PanelContainer.new()
	hud_panel = panel
	panel.position = Vector2(24, 60)
	panel.size = Vector2(1232, 640)
	panel.visible = false
	var sb = UiArt.frame(Color("#0e1222"), Color("#4ff3ff"), Color("#2a3556"), 3)
	sb.content_margin_left = 16; sb.content_margin_right = 16; sb.content_margin_top = 10; sb.content_margin_bottom = 8
	panel.add_theme_stylebox_override("panel", sb)
	panel.theme = theme
	ui.add_child(panel)
	var v = VBoxContainer.new()
	panel.add_child(v)
	var hud = HBoxContainer.new()
	hud.add_theme_constant_override("separation", 8)
	v.add_child(hud)
	for k in ["Date", "Cash", "Rep", "Vibe", "Rank"]:
		var box = VBoxContainer.new()
		box.add_child(label(k, 13, Color("#93a8cc")))
		var l = label("-", 10, Color("#4ff3ff"))
		l.add_theme_font_override("font", PIX_FONT)
		box.add_child(l)
		lbl[k] = l
		hud.add_child(box)
	var spacer = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hud.add_child(spacer)
	walk_btn = btn("Walk", _toggle_walk)
	dance_btn = btn("Dance", _toggle_dance)
	smoke_btn = btn("Smoke", func(): act.smoke())
	music_btn = btn("Music: off", func(): Music.set_on(not Music.on))
	# Settings, Save, the title screen and Close sit at the right of the menu's header
	fx_btn = btn("Settings", _settings)
	hud.add_child(fx_btn)
	hud.add_child(btn("Save", func(): Game.save_game(); Game.say("Game saved.", false)))
	hud.add_child(btn("Title screen", _title))
	var close_b = btn("Close", func(): set_menu(false))
	close_b.add_theme_color_override("font_color", Color("#ff4fd8"))
	hud.add_child(close_b)
	radio_row = HBoxContainer.new()
	radio_row.add_theme_constant_override("separation", 10)
	radio_row.add_child(btn("< Station", func(): _tune(-1)))
	radio_lbl = label("", 16, Color("#ff4fd8"))
	radio_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# long song names get trimmed instead of pushing the panel off the right edge
	radio_lbl.clip_text = true
	radio_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	radio_lbl.custom_minimum_size = Vector2(100, 0)
	radio_row.add_child(radio_lbl)
	radio_row.add_child(btn("Station >", func(): _tune(1)))
	hp_btn = btn("Headphones", _cycle_hp)
	radio_row.add_child(hp_btn)
	v.add_child(radio_row)
	Music.track_changed.connect(_radio_ui)
	Music.track_changed.connect(_dj_chatter)
	var tabs = HBoxContainer.new()
	v.add_child(tabs)
	for t in ["stock", "shop", "staff", "pets", "party", "chain", "label", "goals", "research", "charts", "club", "netcafe", "houseboat"]:
		var tb = btn(t.capitalize(), func(): tab = t; _rebuild())
		tb.icon = UiArt.icon(t, Color("#4ff3ff"), 2)
		tabs.add_child(tb)
		tab_btns[t] = tb
		if t == "club":
			club_tab = tb
	tab_row = tabs
	_lang_layout()
	_link_tabs()
	var scroll = ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(1150, 420)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(scroll)
	content = VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(content)
	_build_top_bar()


## The slim bar along the top while you play: the menu button, the date, cash and rep,
## and the game speed. Everything else (stock, shop, staff...) lives in the menu screen.
func _build_top_bar() -> void:
	top_bar = PanelContainer.new()
	var sb = UiArt.frame(Color(0.03, 0.04, 0.09, 0.88), Color("#4ff3ff"), Color("#2a3556"), 2)
	sb.content_margin_left = 8; sb.content_margin_right = 10; sb.content_margin_top = 4; sb.content_margin_bottom = 4
	top_bar.add_theme_stylebox_override("panel", sb)
	top_bar.position = Vector2(12, 8)
	top_bar.theme = theme
	ui.add_child(top_bar)
	var h = HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	top_bar.add_child(h)
	var mb = btn("Menu", toggle_menu)
	mb.icon = UiArt.icon("shop", Color("#ff4fd8"), 2)
	mb.tooltip_text = "Stock, shop, staff, pets, party, chain, goals and settings (Tab)"
	h.add_child(mb)
	for k in ["Date", "Cash", "Rep"]:
		var l = label("-", 10, Color("#4ff3ff"))
		l.add_theme_font_override("font", PIX_FONT)
		l.autowrap_mode = TextServer.AUTOWRAP_OFF
		l.custom_minimum_size = Vector2(0, 0)
		l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		tlbl[k] = l
		h.add_child(l)
	for pair in [["Pause", 0.0], ["1x", 1.0], ["2x", 2.0], ["4x", 4.0]]:
		var b = btn(pair[0], _set_speed.bind(pair[1]))
		b.toggle_mode = true
		b.set_meta("v", pair[1])
		b.custom_minimum_size = Vector2(0, 34)
		speed_btns.append(b)
		h.add_child(b)
	_set_speed(speed)
	for b in [walk_btn, dance_btn, smoke_btn, music_btn]:
		b.custom_minimum_size = Vector2(0, 34)
		h.add_child(b)
	# the radio strip: change station and see what's on without opening the menu
	play_radio = PanelContainer.new()
	var rsb = UiArt.frame(Color(0.03, 0.04, 0.09, 0.82), Color("#ff4fd8"), Color("#2a3556"), 2)
	rsb.content_margin_left = 6; rsb.content_margin_right = 8; rsb.content_margin_top = 2; rsb.content_margin_bottom = 2
	play_radio.add_theme_stylebox_override("panel", rsb)
	play_radio.position = Vector2(12, 58)
	play_radio.theme = theme
	ui.add_child(play_radio)
	var rh = HBoxContainer.new()
	rh.add_theme_constant_override("separation", 6)
	play_radio.add_child(rh)
	for d in [-1, 1]:
		var tb = btn("<" if d < 0 else ">", func(): _tune(d))
		tb.custom_minimum_size = Vector2(30, 28)
		tb.tooltip_text = "Change station"
		rh.add_child(tb)
	play_radio_lbl = label("", 13, Color("#ffd1f4"))
	play_radio_lbl.clip_text = true
	play_radio_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	play_radio_lbl.custom_minimum_size = Vector2(620, 0)
	play_radio_lbl.autowrap_mode = TextServer.AUTOWRAP_OFF
	play_radio_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	rh.add_child(play_radio_lbl)
	_radio_ui()


## Left/right on a controller steps along the tab row (skipping hidden tabs) instead of
## jumping down into the page.
func _link_tabs() -> void:
	var vis = []
	for t in tab_btns:
		if tab_btns[t].visible:
			vis.append(tab_btns[t])
	for i in vis.size():
		vis[i].focus_neighbor_left = vis[posmod(i - 1, vis.size())].get_path()
		vis[i].focus_neighbor_right = vis[posmod(i + 1, vis.size())].get_path()


## Open or close the menu screen (the Stock, Shop, Staff... pages).
func set_menu(v: bool, to_tab := "") -> void:
	if to_tab != "":
		tab = to_tab
	menu_on = v
	if hud_panel:
		hud_panel.visible = v
	if v:
		Sfx.play("click", -6)
		_rebuild()
		_link_tabs()
		if tab_btns.has(tab):
			tab_btns[tab].grab_focus.call_deferred()
	else:
		var fo = get_viewport().gui_get_focus_owner()
		if fo != null and (hud_panel.is_ancestor_of(fo) or top_bar.is_ancestor_of(fo)):
			fo.release_focus()


func toggle_menu() -> void:
	set_menu(not menu_on)


func _hud() -> void:
	lbl.Date.text = Settings.T("%s · Day %d") % [Game.date_str(Game.s.m), Game.day_i() + 1]
	shown_cash = lerpf(shown_cash, Game.s.cash, 0.18) if absf(shown_cash - Game.s.cash) > 1 else Game.s.cash
	lbl.Cash.text = Game.money(shown_cash)
	lbl.Cash.add_theme_color_override("font_color", Color("#ff5a6a") if Game.s.cash < 0 else Color("#4ff3ff"))
	lbl.Rep.text = str(int(Game.s.rep))
	lbl.Vibe.text = str(Game.vibe())
	lbl.Rank.text = Game.rank()
	if tlbl.has("Date"):
		tlbl.Date.text = lbl.Date.text
		tlbl.Cash.text = lbl.Cash.text
		tlbl.Cash.add_theme_color_override("font_color", Color("#ff5a6a") if Game.s.cash < 0 else Color("#c6ff4f"))
		tlbl.Rep.text = Settings.T("Rep %d") % int(Game.s.rep)
	music_btn.text = "Music: on" if Music.on else "Music: off"
	radio_row.visible = Game.up("walkman") > 0
	club_tab.visible = bool(Game.s.club.owned)
	if tab_btns.has("netcafe"):
		tab_btns.netcafe.visible = bool(NetCafe.N().owned)
	hp_btn.add_theme_color_override("font_color", Color(str(Game.s.get("hp", "#ff4fd8"))))
	var n = int(Game.s.joints) + int(Game.s.cigs)
	dance_btn.visible = pl.walk_on
	dance_btn.text = "Stop dancing" if pl.dance else "Dance"
	smoke_btn.visible = n > 0
	smoke_btn.text = Settings.T("Smoke (%d)") % n


## Cycle the Walkman headphone colour.
func _cycle_hp() -> void:
	var cols = Game.HP_COLS
	var cur = str(Game.s.get("hp", cols[0][0]))
	var i = 0
	for k in cols.size():
		if cols[k][0] == cur:
			i = k
	var nx = cols[(i + 1) % cols.size()]
	Game.s.hp = nx[0]
	hp_btn.add_theme_color_override("font_color", Color(nx[0]))
	Game.say(Settings.T("%s headphones on.") % nx[1], false)


func _tune(d: int) -> void:
	if Game.up("walkman") > 0:
		Music.tune(d, Music.n_stations())
	elif Music.pack_ok():
		# the shop's own speakers: the house station or the synthwave channel
		var target = 0 if Music.is_pack() else Music.STATIONS.size()
		Music.tune(target - Music.station, Music.n_stations())
		if not Game.s.flags.has("walkman_tip"):
			Game.s.flags.walkman_tip = 1
			Game.say("The shop speakers flip between Groove FM and Neon Nights FM. The Radio Walkman (Shop tab) unlocks every station, anywhere.", false)
	else:
		Game.say("The shop speakers only get Groove FM. Buy the Radio Walkman (Shop tab) to change stations.", false)
		return
	Game.s.radio = Music.station
	if not Music.on:
		Music.set_on(true)


## Robot DJs: now and then the station's host talks over the change of track.
const RADIO_DJS := ["DJ Retrograde", "Funkatron 5000", "Selector Moonbeam", "AURA-9", "Static Pete", "MC Uplink", "HAL-Calm"]
var dj_last := ""
var dj_line := ""
var dj_t := 0.0


func _dj_chatter() -> void:
	if not Music.on or Music.trk.is_empty() or title_mode:
		return
	var now = String(Music.trk.name)
	var prev = dj_last
	dj_last = now
	if prev == "" or randf() > 0.4:
		return
	var S = Music.info()
	var dj = RADIO_DJS[Music.station % RADIO_DJS.size()]
	var f = Game.dayf()
	var tod = "this morning" if f < 0.3 else "this afternoon" if f < 0.6 else "tonight"
	var lines = [
		Settings.T("That was %s. And this next one is %s, only on %s!") % [prev, now, S.n],
		Settings.T("Beep boop, Amsterdam. %s here %s. Coming up: %s.") % [dj, tod, now],
		Settings.T("This next song goes out to everyone down at %s on the canal. Here's %s.") % [Game.s.name, now],
		Settings.T("%s %s, and it's %s. Here's %s.") % [S.n, "keeping you dry" if street.rainy() else "keeping it warm", Game.date_str(Game.s.m), now],
		Settings.T("My circuits are tingling. Turn it up for %s!") % now,
		Settings.T("Request line is open. A listener with 400 implants asked for %s. Who am I to say no?") % now,
	]
	if Game.s.club.owned:
		lines.append(Settings.T("Big night at %s tonight, they tell me. Warm up with %s.") % [Game.s.club.name, now])
	dj_line = "%s: \"%s\"" % [dj, lines.pick_random()]
	dj_t = 7.0
	Game.say("On the radio · " + dj_line, false)
	_radio_ui()


func _radio_ui() -> void:
	var txt = ""
	if fox_deck != null and not fox_deck.trk.is_empty():
		txt = Settings.T("LIVE IN THE SHOP · DJ Fox spins %s") % String(fox_deck.trk.name)
	elif dj_t > 0 and dj_line != "":
		txt = Settings.T("ON AIR  ") + dj_line
	else:
		var S = Music.info()
		txt = Settings.T("RADIO  %s  ·  %s") % [S.n, (Settings.T("Now playing: %s · %s") % [Music.trk.name, S.d]) if Music.on and not Music.trk.is_empty() else Settings.T("off · ") + S.d]
	if radio_lbl != null:
		radio_lbl.text = txt
	if play_radio_lbl != null:
		play_radio_lbl.text = txt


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
	var tl = label(title, 18)
	tl.autowrap_mode = TextServer.AUTOWRAP_OFF
	tl.clip_text = true
	tl.custom_minimum_size = Vector2.ZERO
	info.add_child(tl)
	if sub != "":
		var sl = label(sub, 14, Color("#93a8cc"))
		sl.autowrap_mode = TextServer.AUTOWRAP_OFF
		sl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		sl.custom_minimum_size = Vector2(300, 0)
		info.add_child(sl)
	h.add_child(info)
	for b in buttons:
		h.add_child(b)
	content.add_child(h)


func _note(t: String, color := Color("#93a8cc")) -> void:
	var l = label(t, 14, color)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(1140, 0)
	content.add_child(l)


## Rebuild the open menu page, keeping the controller/keyboard focus on the same button.
func _rebuild() -> void:
	if content == null:
		return
	var fo = get_viewport().gui_get_focus_owner()
	var fidx = -1
	if fo != null and content.is_ancestor_of(fo):
		fidx = content.find_children("*", "BaseButton", true, false).find(fo)
	_rebuild_page()
	if fidx >= 0 and menu_on:
		var bs = content.find_children("*", "BaseButton", true, false)
		if bs.size() > 0:
			var b = bs[mini(fidx, bs.size() - 1)]
			if b.focus_mode != Control.FOCUS_NONE:
				b.grab_focus()


func _rebuild_page() -> void:
	for c in content.get_children():
		content.remove_child(c)
		c.queue_free()
	var y = Game.year()
	var k = Game.cpi(y)
	var hs = Game.hot(y)
	var tot = 0.0
	for g in hs:
		tot += Game.pop(g, y)
	match tab:
		"stock":
			var pr = HBoxContainer.new()
			pr.add_child(label("Pricing:  ", 16))
			for i in 3:
				var b = btn(Game.PRICES[i].n, Game.set_price.bind(i))
				b.toggle_mode = true
				b.button_pressed = Game.s.price == i
				pr.add_child(b)
			pr.add_child(label(Settings.T("   LP €%.2f  ·  a crate of 50 costs %s") % [Game.lp(y) * Game.PRICES[Game.s.price].mult, Game.money(Game.crate_cost())], 15, Color("#93a8cc")))
			content.add_child(pr)
			for i in Game.s.slots.size():
				var id = Game.s.slots[i]
				if id == null:
					var ob = OptionButton.new()
					for g in hs:
						if not Game.s.slots.has(g.id):
							ob.add_item("%s (%d%%)" % [g.n, int(Game.pop(g, y) / tot * 100)])
							ob.set_item_metadata(ob.item_count - 1, g.id)
					var fill = btn("Stock it", func(): if ob.item_count > 0: Game.fill_slot(i, ob.get_item_metadata(ob.selected)))
					_row(Color("#1e2742"), "Empty crate", "Pick a genre to stock", [ob, fill])
				else:
					var g = Game.genre(id)
					var u = int(Game.s.stock.get(id, 0))
					var d = Game.pop(g, y) - Game.pop(g, y - 0.5)
					var trend = "rising" if d > 0.03 else "falling" if d < -0.03 else "steady"
					_row(Color(g.c), g.n, Settings.T("%d in crate%s · %d%% of demand, %s") % [u, " (low!)" if u < 20 else "", int(Game.pop(g, y) / tot * 100), trend],
						[btn("+1 crate", func(): Game.buy_crate(id, 1)), btn("+3", func(): Game.buy_crate(id, 3)), btn("Clear", Game.clear_slot.bind(i))])
			# cassettes, sold from the tape wall
			var share = int(Game.tape_share(y) * 100)
			if Game.up("cass") > 0:
				var tu = int(Game.s.get("tapes", 0))
				_row(Color("#e8f4ff"), "Cassettes", Settings.T("%d on the wall%s · %s each · a box of %d costs %s · about %d%% of shoppers want tapes") % [tu, " (low!)" if tu < 10 else "", Game.money(Game.tape_price() * Game.PRICES[Game.s.price].mult), Game.TAPE_BOX, Game.money(Game.tape_box_cost()), share],
					[btn("+1 box", func(): Game.buy_tapes(1)), btn("+3", func(): Game.buy_tapes(3))])
			else:
				_note(Settings.T("About %d%% of shoppers come in looking for cassettes. Build a Cassette wall in the Shop tab to sell them tapes.") % share, Color("#93a8cc"))
		"shop":
			if Game.up("decor") > 0:
				var dr = HBoxContainer.new()
				dr.add_child(label("Decor: ", 16))
				for d in Game.DECOR:
					var b = btn(d.n, func(): Game.s.decor = d.id; _rebuild())
					b.toggle_mode = true
					b.button_pressed = Game.s.decor == d.id
					dr.add_child(b)
				content.add_child(dr)
			_note(Settings.T("Vibe %d. More vibe brings more shoppers.") % Game.vibe())
			for u in Game.UPGRADES:
				if (u.has("need") and Game.up(u.need) == 0) or String(u.id).begins_with("hb_"):
					continue
				var n = Game.up(u.id)
				var mx = int(u.get("max", 1))
				var c = Game.up_cost(u)
				var owned = n >= mx
				_row(Color("#2f8a5a") if owned else Color("#1e2742"), Settings.T(u.n) + (" (%d/%d)" % [n, mx] if mx > 1 else ""), Settings.T(u.d) + (Settings.T(" +%d vibe.") % u.v if u.v > 0 else ""),
					([label("Owned", 16, Color("#5dff9a"))] + ([btn("Remove", Game.remove_upgrade.bind(u.id))] if Game.REMOVABLE.has(u.id) else [])) if owned else [btn(Settings.T("Buy ") + Game.money(c), Game.buy_upgrade.bind(u.id), Game.s.cash < c)])
		"staff":
			for st in Game.STAFF:
				var n = Game.staff(st.id)
				var bs = []
				if n > 0:
					bs.append(btn("Let go", Game.fire.bind(st.id)))
				if n < st.max:
					bs.append(btn("Hire", Game.hire.bind(st.id)))
				_row(Color("#2f8a5a") if n > 0 else Color("#1e2742"), Settings.T(st.n) + (" × %d" % n if st.max > 1 else Settings.T(" (hired)") if n > 0 else ""), Settings.T("%s Wage %s/month.") % [Settings.T(st.d), Game.money(st.w * k * (0.8 if Game.perk("union") else 1.0) * Game.BILL)], bs)
			_note(Settings.T("You always work the register yourself. Checkout takes %.1fs per customer.") % Game.serve_dur())
		"pets":
			for pid in ["dog", "cat"]:
				var P0 = Game.s.pets[pid]
				var h = int(P0.h)
				_row(Color("#b07a3a") if pid == "dog" else Color("#e0883a"), Settings.T("%s the %s") % [P0.n, pid], Settings.T("Fullness %d%% · %s") % [h, "happy, +3 vibe" if h >= 60 else "starving, -3 vibe" if h < 20 else "getting hungry" if h < 40 else "content"],
					[btn("Feed " + Game.money(6 * k), func(): if Game.feed(pid): pet_room().go_bowl(pid), h > 90), btn("Pet", func(): Game.pat(pid))])
			_note("Happy pets add vibe. They get hungry about every month and a half. Tap them at home too: in the shop, or aboard your houseboat once you own one." + (" Your auto-feeder keeps them fed." if Game.rd("feeder") else " Research the Pet Auto-Feeder to feed them automatically."))
		"party":
			_note("Throw one party a day. The shop goes dark, the lights come up and about three times the shoppers pour in.")
			if Game.party != null:
				_note(Settings.T("Party in full swing! %ds left · %d guests · %d records · %s") % [int(Game.party.t), Game.party.guests, Game.party.sold, Game.money(Game.party.rev)], Color("#ff4fd8"))
			var used = Game.s.done.has(Game.party_key())
			var busy = Game.party != null or used
			_row(Color("#ff4fd8"), "Record store party", "DJ, lasers, cheap synth-caf. +5 rep.", [btn("Throw it " + Game.money(400 * k), Game.throw_party.bind("store"), busy or Game.s.cash < 400 * k)])
			var held = Game.s.slots.filter(func(x): return x != null)
			for gid in held:
				_row(Color(Game.genre(gid).c), Settings.T("Album release party: new %s album") % Game.genre(gid).n, "Its fans turn up in force and the genre stays hot all month. +8 rep.", [btn("Throw it " + Game.money(700 * k), Game.throw_party.bind("release", gid), busy or Game.s.cash < 700 * k)])
		"chain":
			if Game.s.loan > 0:
				_note(Settings.T("Owed to Don Vinnie: %s · vig %s a month, collected by Sal at month end · %d missed payment(s). Repay him at his booth in the Huis van Geluk.") % [Game.money(Game.s.loan), Game.money(Game.vig_due()), int(Game.s.loan_strikes)], Color("#ff5a6a"))
			var nv = Game.s.vends.size()
			_note(Settings.T("Street vending machines: you own %d of 6, earning about %s a month. Walk up to them on the canal street to buy one.") % [nv, Game.money(Game.vend_income())])
			var need = mini(80, 40 + Game.s.br.size() * 5)
			var wm = btn("Open the world map", _world_map)
			wm.icon = UiArt.icon("chain", Color("#4ff3ff"), 2)
			content.add_child(wm)
			_note(Settings.T("Branches send profit every month based on your rep and each city's favourite genres. Managers add 25%%. %s") % (Settings.T("You need rep %d to open your next branch.") % need if Game.s.rep < need else ""))
			for c in Game.CITIES:
				var lv = int(Game.s.br.get(c.id, 0))
				var cost = Game.branch_cost(c, lv)
				var bs = []
				if lv > 0 and not Game.s.mgr.has(c.id):
					bs.append(btn(Settings.T("Manager %s/mo") % Game.money(Game.MGR_WAGE * k * Game.BILL), Game.hire_mgr.bind(c.id)))
				if lv < 3:
					bs.append(btn(Settings.T("Expand %s" if lv else "Open %s") % Game.money(cost), Game.open_branch.bind(c.id), Game.s.cash < cost or (lv == 0 and Game.s.rep < need)))
				var genres = ", ".join(c.g.map(func(x): return Game.genre(x).n))
				_row(Color("#2f8a5a") if lv else Color("#1e2742"), c.n + (" · " + ["", "Shop", "Megastore", "Flagship"][lv] if lv else ""), Settings.T("Loves %s · city fit %d%% · %s") % [genres, int(Game.fit(c, y) * 100), ("last month " + Game.money(Game.s.br_last.get(c.id, 0))) if lv else (Settings.T("est. %s/mo") % Game.money(Game.br_est(c, 1, y)))], bs)
		"houseboat":
			if Game.up("hboat") == 0:
				_note("Buy the houseboat in the Shop tab first. Then kit out the cabin from here.")
			else:
				_note("Things for your houseboat cabin. Go aboard from the canal street and click them to use them.")
				for u in Game.UPGRADES:
					if not String(u.id).begins_with("hb_") or (u.has("need") and Game.up(u.need) == 0):
						continue
					var owned = Game.up(u.id) > 0
					var c = Game.up_cost(u)
					_row(Color("#2f8a5a") if owned else Color("#1e2742"), String(u.n).replace("Houseboat: ", "").capitalize(), u.d,
						[label("Owned", 16, Color("#5dff9a"))] if owned else [btn(Settings.T("Buy ") + Game.money(c), Game.buy_upgrade.bind(u.id), Game.s.cash < c)])
		"goals":
			# the main story: chapter goal, the union, Mom's tapes
			var S = Story.st()
			content.add_child(label("Keep the Music Playing", 16, Color("#ff4fd8")))
			_note(Story.goal(), Color("#ffd2ec"))
			var names = []
			for mem in Story.MEMBERS:
				if S.union.has(mem[0]):
					names.append(mem[1])
			if Story.done("landlord"):
				_note(Settings.T("Canal Traders Union %d/%d: %s · rent pressure x%.2f") % [Story.union_size(), Story.UNION_TARGET, ", ".join(names) if names.size() > 0 else "nobody yet", Story.rent_mult()], Color("#93a8cc"))
			if int(S.tape) > 0:
				var pr = HBoxContainer.new()
				pr.add_child(label(Settings.T("Mom's lost album: %d of 4 tapes%s   ") % [int(S.tape), " · pressed!" if S.pressed else ""], 15, Color("#ffd27a")))
				if int(S.tape) >= 4 and not S.pressed:
					pr.add_child(btn(Settings.T("Press the album (%s)") % Game.money(Story.press_cost()), func(): Story.press(self); _rebuild(), Game.s.cash < Story.press_cost()))
				content.add_child(pr)
			content.add_child(label(Settings.T("%d goals") % (2070 + Game.s.m / 12), 16, Color("#c6ff4f")))
			for g in Game.s.goals:
				_row(Color("#2f8a5a") if g.done else Color("#1e2742"), g.t, "Complete" if g.done else "%d / %d" % [int(minf(g.n, Game.goal_prog(g))), int(g.n)], [])
			_note(Settings.T("Career rank: %s · %d goals done. Goals reset every January and pay cash and reputation.") % [Game.rank(), Game.s.goals_done])
			var got = []
			var todo = []
			for a in Achievements.LIST:
				if Achievements.got.has(a.id):
					got.append(a.n)
				else:
					todo.append("%s (%s)" % [a.n, a.d])
			_note(Settings.T("Achievements %d/%d: %s") % [got.size(), Achievements.LIST.size(), ", ".join(got) if got.size() > 0 else "none yet"], Color("#ffd24f"))
			if todo.size() > 0:
				_note("Still to get: " + ", ".join(todo.slice(0, 6)) + (" ..." if todo.size() > 6 else ""))
			var ps = []
			for p in Game.PERKS:
				if Game.s.perks.has(p.id):
					ps.append(p.n + " (" + p.d + ")")
			_note("Perks: " + (", ".join(ps) if ps.size() > 0 else "you pick a new perk every January."))
			var rs = []
			for c in Game.dialogue.get("characters", []):
				var r = Game.s.rom.get(c.id, {})
				rs.append("%s: %s" % [c.name, "partner" if r.get("partner", false) else "dating" if r.get("dating", false) else "%d/100" % int(r.get("a", 0))])
			_note("Romance · " + " · ".join(rs))
		"research":
			if Game.s.res.cur != "":
				_note(Settings.T("Researching: %s · %d day(s) left") % [Game.s.res.cur, Game.s.res.left], Color("#4ff3ff"))
			for r in Game.RESEARCH:
				var done = Game.rd(r.id)
				var locked = r.has("req") and not Game.rd(r.req)
				var c = r.c * k
				_row(Color("#2f8a5a") if done else Color("#1e2742"), r.n, r.d + (Settings.T(" · needs %s") % r.req if locked else ""),
					[label("Done", 16, Color("#5dff9a"))] if done else [btn(Settings.T("Research %s · %d days") % [Game.money(c), r.mo], Game.start_research.bind(r.id), locked or Game.s.res.cur != "" or Game.s.cash < c)])
		"club":
			var C: Dictionary = Game.s.club
			if not C.owned:
				_note("You don't own a club yet. Visit the old printing house past the Huis van Geluk.")
				return
			var hdr = HBoxContainer.new()
			hdr.add_child(label(Settings.T("%s  ·  rep %d  ·  %d beers, %d wines, %d cocktails in stock") % [C.name, int(C.rep), int(C.beer), int(C.get("wine", 0)), int(C.get("cock", 0))], 16, Color("#ff4fd8")))
			hdr.add_child(btn("Rename", func(): _club_rename()))
			content.add_child(hdr)
			var er = HBoxContainer.new()
			er.add_child(label("Entry:  ", 16))
			for i in Game.CLUB_ENTRY.size():
				var e = Game.CLUB_ENTRY[i]
				var eb = btn("%s %s" % [e[0], Game.money(e[1] * Game.K())], func(): C.entry = i; _rebuild())
				eb.toggle_mode = true
				eb.button_pressed = int(C.entry) == i
				er.add_child(eb)
			er.add_child(label("   cheaper doors pull a bigger crowd", 14, Color("#93a8cc")))
			content.add_child(er)
			if not C.get("balcony", false):
				var bc = Game.balcony_cost()
				_row(Color("#ff4fd8"), "Balcony", Settings.T("A mezzanine above the floor: +150 capacity, a bigger crowd, a little rep, and somewhere for the smokers. %s") % Game.money(bc),
					[btn("Build it", func(): Game.buy_balcony(), Game.s.cash < bc)])
			# the bar: beer, and wine and cocktails once you order some (they go on the menu)
			var auto = int(C.staff.get("mgr", 0)) > 0
			for d in Game.DRINKS:
				var cc = d.cost * Game.K()
				var on = d.id == "beer" or C.get("menu", {}).get(d.id, false)
				var info = Settings.T("%d in stock · a %s of %d costs %s · %s a drink") % [int(C.get(d.id, 0)), d.unit, d.size, Game.money(cc), Game.money(d.price * Game.K())]
				if not on:
					info = Settings.T("Not on the menu yet. Order a %s of %d (%s) to start selling it at %s a drink. Guests who want it settle for beer, or nothing.") % [d.unit, d.size, Game.money(cc), Game.money(d.price * Game.K())]
				elif d.id == "cock":
					info += " · takes the bartender twice as long"
				if auto and on:
					info += " · the bar manager keeps it stocked"
				var unit_pl = d.unit + ("es" if d.unit.ends_with("ch") else "s")
				_row({"beer": Color("#c8a040"), "wine": Color("#8a1a3a"), "cock": Color("#ff4fd8")}[d.id], d.n, info,
					[btn("+2 %s" % unit_pl, Game.club_order.bind(d.id, 2), Game.s.cash < cc * 2), btn("+5 %s" % unit_pl, Game.club_order.bind(d.id, 5), Game.s.cash < cc * 5)])
			var booked = String(Game.s.get("club_event", ""))
			var evrow = HBoxContainer.new()
			evrow.add_child(label("Tonight:  ", 16))
			for x in Game.CLUB_EVENTS:
				var eb2 = btn("%s %s" % [x[1], Game.money(x[2] * Game.K())], Game.book_club_event.bind(x[0]), booked != "" or Game.s.cash < x[2] * Game.K())
				eb2.tooltip_text = x[6]
				eb2.toggle_mode = true
				eb2.button_pressed = booked == x[0]
				evrow.add_child(eb2)
			content.add_child(evrow)
			if booked == "":
				_note("Book a theme night for tonight (one at a time). It runs when the day ends.", Color("#93a8cc"))
			for w in Game.CLUB_STAFF:
				var nn = int(C.staff.get(w.id, 0))
				var mx = int(w.get("max", 6))
				_row(Color("#3a5a7a"), ("%s × %d" % [Settings.T(w.n), nn]) if mx > 1 else (Settings.T(w.n) + (Settings.T(" (hired)") if nn > 0 else "")), Settings.T("%s · %s a night%s") % [Settings.T(w.d), Game.money(w.w * Game.K() * Game.CLUB_NIGHT), " each" if mx > 1 else ""],
					[btn("Hire", Game.club_hire.bind(w.id, 1), nn >= mx), btn("Let go", Game.club_hire.bind(w.id, -1), nn <= 0)])
			var L: Dictionary = C.last
			if L.is_empty():
				_note("Your first night as owner happens at the end of today.", Color("#4ff3ff"))
			else:
				var sv: Dictionary = L.get("served", {"beer": L.beers})
				var drinks = ", ".join(Game.DRINKS.filter(func(d): return sv.has(d.id)).map(func(d): return "%d %s" % [int(sv[d.id]), {"beer": "beers", "wine": "wines", "cock": "cocktails"}[d.id]]))
				_note(Settings.T("Last night: %d guests, %s · takings %s · wages & rent %s · net %s%s") % [int(L.guests), drinks, Game.money(L.rev), Game.money(L.costs), ("-" if float(L.net) < 0 else "") + Game.money(L.net),
					(" · " + ", ".join(L.notes)) if L.notes.size() > 0 else ""], Color("#5dff9a") if L.net >= 0 else Color("#ff8a8a"))
		"label":
			LabelBiz.page(self)
		"netcafe":
			NetCafe.page(self)
		"charts":
			content.add_child(label("What people want, " + Game.date_str(Game.s.m), 16, Color("#c6ff4f")))
			for g in hs:
				var h = HBoxContainer.new()
				var name = label(g.n, 15)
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
				h.add_child(label("  %d%%%s" % [int(Game.pop(g, y) / tot * 100), " · in stock" if Game.s.slots.has(g.id) else ""], 14, Color("#93a8cc")))
				content.add_child(h)
			var L: Dictionary = Game.s.last
			if not L.is_empty():
				_note(Settings.T("Last month (%s): sold %d records for %s · branches %s · vending %s · stock bought %s · rent %s · wages %s · net %s · walked out %d") % [L.label, int(L.sold), Game.money(L.rev), Game.money(L.get("br", 0)), Game.money(L.get("vend", 0)), Game.money(L.get("goods", 0)), Game.money(L.rent), Game.money(L.wages), ("-" if float(L.net) < 0 else "") + Game.money(L.net), int(L.angry)],
					Color("#5dff9a") if float(L.net) >= 0 else Color("#ff8a8a"))
			for line in Game.s.log:
				_note(line)


func _on_toast(msg: String) -> void:
	var p = PanelContainer.new()
	var sb = UiArt.frame(Color(0.03, 0.04, 0.08, 0.9), Color("#4ff3ff"), Color("#9fefff"), 2)
	p.add_theme_stylebox_override("panel", sb)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.modulate.a = 0.0
	create_tween().tween_property(p, "modulate:a", 1.0, 0.2)
	var l = label(msg, 18)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(1200, 0)
	p.add_child(l)
	toasts.add_child(p)
	while toasts.get_child_count() > 3:
		var old = toasts.get_child(0)
		toasts.remove_child(old)
		old.queue_free()
	var wr = weakref(p)
	get_tree().create_timer(4.2).timeout.connect(func():
		var q = wr.get_ref()
		if q != null:
			var tw = create_tween()
			tw.tween_property(q, "modulate:a", 0.0, 0.3)
			tw.tween_callback(q.queue_free))


# ---------- title screen and intro story ----------
func _title() -> void:
	if overlay:
		overlay.queue_free()
		overlay = null
	if title_box:
		title_box.queue_free()
	title_mode = true
	paused = true
	pl.walk_on = false; pl.ride = ""; pl.drive = false; pl.scene = "out"
	if not Music.on:
		Music.set_on(true)
	_title_backdrop()
	title_box = VBoxContainer.new()
	title_box.theme = theme
	title_box.add_theme_constant_override("separation", 12)
	title_box.position = Vector2(0, 120)
	title_box.size = Vector2(1280, 0)
	ui.add_child(title_box)
	var logo = Label.new()
	logo.text = "GROOVE TYCOON"
	logo.add_theme_font_override("font", PIX_FONT)
	logo.add_theme_font_size_override("font_size", 64)
	logo.add_theme_color_override("font_color", Color("#4ff3ff"))
	logo.add_theme_color_override("font_shadow_color", Color("#ff4fd8"))
	logo.add_theme_constant_override("shadow_offset_x", 6)
	logo.add_theme_constant_override("shadow_offset_y", 6)
	logo.add_theme_color_override("font_outline_color", Color("#070912"))
	logo.add_theme_constant_override("outline_size", 12)
	logo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_box.add_child(logo)
	var sub = label("A record shop on an Amsterdam canal · 2070 to 2089", 20, Color("#ffd1f4"))
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_box.add_child(sub)
	var gap = Control.new()
	gap.custom_minimum_size = Vector2(0, 40)
	title_box.add_child(gap)
	var col = VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 10)
	var latest = Game.latest_slot()
	var items = []
	if latest > 0:
		var inf = Game.slot_info(latest)
		items.append([Settings.T("Continue: %s, %s") % [inf.name, inf.date], func(): _load_slot(latest)])
	items.append(["New game", _new_game])
	if latest > 0:
		items.append(["Load game", _load_menu])
	items.append(["Settings", _settings])
	items.append(["Quit", func(): get_tree().quit()])
	for it in items:
		var b = btn(it[0], it[1])
		b.custom_minimum_size = Vector2(420, 52)
		b.add_theme_font_size_override("font_size", 28)
		var c = CenterContainer.new()
		c.add_child(b)
		col.add_child(c)
	title_box.add_child(col)
	var hint = label("Mouse, keyboard (WASD or arrows, E, Q, B, Space) or a controller", 14, Color("#93a8cc"))
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_box.add_child(hint)
	logo.pivot_offset = Vector2(640, 40)
	var tw = logo.create_tween().set_loops()
	tw.tween_property(logo, "modulate", Color(1.15, 1.15, 1.15), 1.2)
	tw.tween_property(logo, "modulate", Color(0.9, 0.9, 0.95), 1.2)
	await get_tree().process_frame
	for b in title_box.find_children("*", "Button", true, false):
		b.grab_focus()
		break


func _close_title() -> void:
	title_mode = false
	if title_box:
		title_box.queue_free()
		title_box = null
	if title_bg:
		title_bg.queue_free()
		title_bg = null


## Artist backdrop for the title screen: a looping video at res://art/title/title_loop.ogv
## (Ogg Theora) or a still image at res://art/title/title_bg.png. Without either, the
## title shows the live canal street at night.
func _title_backdrop() -> void:
	if title_bg:
		title_bg.queue_free()
		title_bg = null
	var vid = "res://art/title/title_loop.ogv"
	var img = "res://art/title/title_bg.png"
	if ResourceLoader.exists(vid):
		var vp = VideoStreamPlayer.new()
		vp.stream = load(vid)
		vp.expand = true
		vp.loop = true
		vp.volume_db = -80.0
		vp.size = Vector2(1280, 720)
		vp.mouse_filter = Control.MOUSE_FILTER_IGNORE
		title_bg = vp
		ui.add_child(vp)
		vp.play()
	elif ResourceLoader.exists(img):
		var tr = TextureRect.new()
		tr.texture = load(img)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		tr.size = Vector2(1280, 720)
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		title_bg = tr
		ui.add_child(tr)
	if title_bg:
		# darken it a touch so the logo and buttons stay readable
		var shade = ColorRect.new()
		shade.color = Color(0.02, 0.02, 0.06, 0.35)
		shade.size = Vector2(1280, 720)
		shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
		title_bg.add_child(shade)


func _slot_label(i: int) -> String:
	var inf = Game.slot_info(i)
	return Settings.T("Slot %d: empty") % i if inf.is_empty() else Settings.T("Slot %d: %s · %s · %s · %s played") % [i, inf.name, inf.date, Game.money(inf.cash), Game.played_str(inf.played)]


func _load_slot(i: int) -> void:
	if Game.load_game(i):
		_close_title()
		_start()


func _load_menu() -> void:
	popup("Load game", func(v):
		for i in range(1, 4):
			var h = HBoxContainer.new()
			var b = btn(_slot_label(i), _load_slot.bind(i), Game.slot_info(i).is_empty())
			b.custom_minimum_size = Vector2(560, 44)
			h.add_child(b)
			h.add_child(btn("Delete", func(): Game.delete_slot(i); _load_menu(), Game.slot_info(i).is_empty()))
			v.add_child(h)
		v.add_child(btn("Back", close_popup)))


func _new_game() -> void:
	popup("New game", func(v):
		v.add_child(label("It's January 2070. Most music gets beamed straight into people's implants, but you've opened a record shop anyway: a narrow old canal house in Amsterdam and two crates of records. In twenty years, will you still be a corner kiosk, or a chain from Neo Tokyo to Mars?", 18))
		var name_row = HBoxContainer.new()
		name_row.add_child(label("Shop name  ", 18))
		var le = LineEdit.new()
		le.text = "Groove Records"
		le.max_length = 14
		le.custom_minimum_size = Vector2(300, 40)
		pad_text(le)
		name_row.add_child(le)
		v.add_child(name_row)
		var story = CheckBox.new()
		story.text = "Play the intro story"
		story.button_pressed = true
		v.add_child(story)
		v.add_child(label("Save slot:", 16, Color("#93a8cc")))
		for i in range(1, 4):
			var used = not Game.slot_info(i).is_empty()
			v.add_child(btn(_slot_label(i) + (Settings.T("  (overwrite)") if used else ""), func():
				Game.slot = i
				if story.button_pressed:
					self.story = {"i": 0, "l": 0, "ch": 0.0}
				Game.new_game(le.text)
				_close_title()
				if story.button_pressed:
					_story(0)
				else:
					_start()))
		v.add_child(btn("Back", close_popup)))


func _intro(_force_new := false) -> void:
	_title()


func _settings() -> void:
	var was_paused = paused
	paused = true
	popup("Settings", func(v):
		var S = Settings.d
		var toggles = [["fullscreen", "Fullscreen"], ["bloom", "Neon bloom"], ["lights", "Dynamic lights"],
			["reflections", "Canal reflections"], ["scanlines", "Scanlines"], ["shake", "Screen shake"], ["canal_cine", "Canal cutscenes"], ["vangogh", "Painted nights"]]
		var grid = GridContainer.new()
		grid.columns = 3
		grid.add_theme_constant_override("h_separation", 24)
		for t in toggles:
			var cb = CheckButton.new()
			cb.text = t[1]
			cb.button_pressed = bool(S[t[0]])
			cb.toggled.connect(func(on): Settings.set_v(t[0], on))
			grid.add_child(cb)
		v.add_child(grid)
		var wrow = HBoxContainer.new()
		wrow.add_child(label("Window size  ", 16))
		var scr = DisplayServer.screen_get_usable_rect(DisplayServer.window_get_current_screen()).size
		for i in Settings.WINDOWS.size():
			var w = Settings.WINDOWS[i]
			var b = btn("%dx%d" % [w[0], w[1]], func(): Settings.set_v("window", i); _settings())
			b.toggle_mode = true
			b.button_pressed = int(S.window) == i and not S.fullscreen
			# sizes bigger than the screen would just be shrunk to the same size, so grey them out
			b.disabled = scr.x > 0 and i > 0 and (w[0] > scr.x or w[1] > scr.y)
			wrow.add_child(b)
		v.add_child(wrow)
		if S.fullscreen:
			v.add_child(label("Window sizes apply when fullscreen is off.", 13, Color("#93a8cc")))
		var mrow = HBoxContainer.new()
		mrow.add_child(label("Music volume  ", 16))
		var sl = HSlider.new()
		sl.min_value = 0; sl.max_value = 1; sl.step = 0.05
		sl.value = float(S.music_vol)
		sl.custom_minimum_size = Vector2(320, 32)
		sl.value_changed.connect(func(x): Settings.set_v("music_vol", x))
		mrow.add_child(sl)
		v.add_child(mrow)
		# streamer mode: only the game's own generated music, never the licensed synthwave pack
		var srow = HBoxContainer.new()
		srow.add_theme_constant_override("separation", 16)
		var scb = CheckButton.new()
		scb.text = "Streamer mode"
		scb.button_pressed = bool(S.get("streamer", false))
		scb.toggled.connect(func(on):
			Settings.set_v("streamer", on)
			Music.refresh_streamer())
		srow.add_child(scb)
		var snote = label("Only the game's own generated music plays: Neon Nights FM (the synthwave pack) is switched off, so streams and videos stay free of claims.", 13, Color("#93a8cc"))
		snote.custom_minimum_size = Vector2(640, 0)
		srow.add_child(snote)
		v.add_child(srow)
		var lrow = HBoxContainer.new()
		lrow.add_child(label("Language  ", 16))
		var lob = OptionButton.new()
		for li in Settings.LANGS.size():
			lob.add_item(Settings.LANGS[li][1])
			if Settings.LANGS[li][0] == str(S.get("lang", "en")):
				lob.select(li)
		lob.item_selected.connect(func(ix):
			Settings.set_v("lang", Settings.LANGS[ix][0])
			_lang_layout()
			_rebuild()
			_radio_ui()
			_settings())
		lrow.add_child(lob)
		v.add_child(lrow)
		var brow2 = HBoxContainer.new()
		brow2.add_child(label("Brightness  ", 16))
		var bsl = HSlider.new()
		bsl.min_value = 0.5; bsl.max_value = 1.6; bsl.step = 0.05
		bsl.value = float(S.get("brightness", 1.0))
		bsl.custom_minimum_size = Vector2(320, 32)
		var bpct = label("%d%%" % roundi(bsl.value * 100), 15, Color("#93a8cc"))
		bsl.value_changed.connect(func(x): Settings.set_v("brightness", x); bpct.text = "%d%%" % roundi(x * 100))
		brow2.add_child(bsl)
		brow2.add_child(bpct)
		brow2.add_child(btn("Reset", func(): bsl.value = 1.0))
		v.add_child(brow2)
		var frow = HBoxContainer.new()
		frow.add_child(label("Sound effects  ", 16))
		var sl2 = HSlider.new()
		sl2.min_value = 0; sl2.max_value = 1; sl2.step = 0.05
		sl2.value = float(S.get("sfx_vol", 0.8))
		sl2.custom_minimum_size = Vector2(320, 32)
		sl2.value_changed.connect(func(x): Settings.set_v("sfx_vol", x); Sfx.play("click"))
		frow.add_child(sl2)
		v.add_child(frow)
		v.add_child(label("Keyboard: arrows move · E or Enter uses · W walk mode · B bike/boat · D dance · Space pauses · Tab opens the menu · 1-0 menu pages · Esc settings or back · F11 fullscreen", 12, Color("#93a8cc")))
		v.add_child(label(Settings.T("Mouse: click to walk or use things · right-click backs out of a pop-up or stops walking") + "   " + Settings.T("Controller: stick or d-pad moves · A uses · B back / bike · Y walk mode · X smoke · LB dance · Start menu (LB/RB pages) · R3 pauses · Select settings"), 12, Color("#93a8cc")))
		var brow = HBoxContainer.new()
		brow.add_theme_constant_override("separation", 12)
		brow.add_child(btn("Done", func():
			close_popup()
			paused = was_paused if not title_mode else true))
		if not title_mode:
			# saves first, so nothing is lost
			brow.add_child(btn("Save & back to main menu", func():
				Game.save_game()
				close_popup()
				_title()))
		v.add_child(brow))


## The illustrated intro story, with the dialogue box.
func _story(_i := 0) -> void:
	story = {"i": 0, "l": 0, "ch": 0.0}
	paused = true
	pl.walk_on = false; pl.scene = "in"; pl.ride = ""; pl.drive = false
	_dlg_build()
	dlg.visible = true
	_story_scene()


func _story_scene() -> void:
	var sc = Cutscene.STORY[story.i]
	cutscene.show_art(sc.art)
	fade_rect.color.a = 1.0
	create_tween().tween_property(fade_rect, "color:a", 0.0, 2.2 if sc.art == "open" else 0.6)
	_story_line()


func _story_line() -> void:
	var ln = Cutscene.STORY[story.i].lines[story.l]
	cutscene.set_meta("line", story.l)
	story.ch = 0.0
	dlg_set(ln[0], ln[1])


func _story_tick(dt: float) -> void:
	story.ch += dt * 40.0
	dlg_text.visible_characters = int(story.ch)


func _story_adv() -> void:
	if dlg_text.visible_characters >= 0 and dlg_text.visible_characters < dlg_text.text.length():
		story.ch = dlg_text.text.length()
		dlg_text.visible_characters = -1
		return
	story.l += 1
	if story.l >= Cutscene.STORY[story.i].lines.size():
		story.l = 0
		story.i += 1
		if story.i >= Cutscene.STORY.size():
			_story_end()
			return
		_story_scene()
		return
	_story_line()


func _story_end() -> void:
	story = null
	if dlg:
		dlg.visible = false
	cutscene.visible = false
	_start()


# ---------- conversations in the dialogue box ----------
## Show lines like [["Mom", "Hi kiddo"], ["You", "Hey"]] one by one; the game pauses meanwhile.
func talk(lines: Array, done := Callable()) -> void:
	if convo != null or story != null or lines.is_empty():
		return
	convo = {"lines": lines, "i": 0, "ch": 0.0, "done": done}
	_dlg_build()
	dlg.visible = true
	if tut_box:
		tut_box.visible = false
	_convo_line()


func _convo_line() -> void:
	var ln = convo.lines[convo.i]
	convo.ch = 0.0
	dlg_set(ln[0], ln[1])


func _convo_adv() -> void:
	if dlg_text.visible_characters >= 0 and dlg_text.visible_characters < dlg_text.text.length():
		convo.ch = dlg_text.text.length()
		dlg_text.visible_characters = -1
		return
	convo.i += 1
	if convo.i >= convo.lines.size():
		_convo_end()
	else:
		_convo_line()


func _convo_end() -> void:
	if convo == null:
		return
	var d: Callable = convo.done
	convo = null
	dlg.visible = false
	if tut_box and tut != null:
		tut_box.visible = true
	if d.is_valid():
		d.call()
	_next_event()


# ---------- the one-minute tutorial ----------
func _tut_start() -> void:
	Game.s.flags.tut = 1
	talk([["Mom", "Kiddo! A quick tour before it gets busy. Five little things, I promise."]], func():
		tut = {"step": 0}
		_tut_show())


func _tut_show() -> void:
	if tut_box == null:
		tut_box = PanelContainer.new()
		tut_box.add_theme_stylebox_override("panel", UiArt.frame(Color(0.03, 0.04, 0.1, 0.92), Color("#ff4fd8"), Color("#ffd1f4"), 2))
		tut_box.position = Vector2(140, 640)
		tut_box.custom_minimum_size = Vector2(1000, 0)
		tut_box.theme = theme
		ui.add_child(tut_box)
		var h = HBoxContainer.new()
		h.add_theme_constant_override("separation", 14)
		tut_box.add_child(h)
		tut_lbl = label("", 17, Color("#ffe8f8"))
		tut_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tut_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		tut_lbl.custom_minimum_size = Vector2(780, 0)
		h.add_child(tut_lbl)
		h.add_child(btn("Skip tutorial", _tut_finish.bind(true)))
	tut_lbl.text = Settings.T("TUTORIAL %d/%d   %s") % [tut.step + 1, TUT_STEPS.size(), Settings.T(TUT_STEPS[tut.step][0])]
	if TUT_STEPS[tut.step][1] == "ans":
		_tut_force_question()
	tut_box.visible = true


func _tut_check() -> void:
	var goal = TUT_STEPS[tut.step][1]
	if goal == "ans" and not shop.force_ask and not shop.cust.any(func(c): return c.st == "ask" or c.get("ask", false) and not c.get("asked", false)):
		_tut_force_question()  # the last one gave up waiting: send another
	var ok = (goal == "crate" and Game.s.flags.has("bought_crate")) or (goal == "walk" and pl.walk_on) or (goal == "out" and pl.scene == "out") \
		or (goal == "ans" and Game.s.flags.has("ans")) or (goal == "quest" and not Game.s.get("quests", {}).is_empty())
	if not ok:
		return
	Sfx.play("coin", -4)
	tut.step += 1
	if tut.step >= TUT_STEPS.size():
		_tut_finish(false)
	else:
		_tut_show()


## Makes sure a shopper with a question walks in for the tutorial step.
func _tut_force_question() -> void:
	shop.force_ask = true
	if shop.cust.size() < 2:
		shop.spawn()


func _tut_finish(skipped: bool) -> void:
	tut = null
	Game.s.flags.tut_done = 1
	if tut_box:
		tut_box.visible = false
	if skipped:
		return
	talk([["Mom", "That's the canal. Walk off the end of the street, or take the tram (M shows the map), to reach De Wallen, Museumplein and the racetrack out at the edge of town. Your goals for the year are in the Goals tab."],
		["Mom", "Biscuit loves a walk: click him at home and take him out. And if you buy a rod, the canal's full of fish. Click fast to reel, but mind the line."],
		["Mom", "One day, when you're ready, the Chain tab has a world map. Groove Records on every continent... and the Moon. Dream big, kiddo."],
		["You", "Got it, Mom. Let's do this."]])


# ---------- dialogue box with a character portrait ----------
## Portraits load from res://art/portraits/<name>.png (e.g. mom.png, mira.png).
## Without a file the box simply shows no portrait.
func _dlg_build() -> void:
	if dlg:
		return
	dlg = PanelContainer.new()
	dlg.position = Vector2(30, 548)
	dlg.size = Vector2(1220, 160)
	dlg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dlg.add_theme_stylebox_override("panel", UiArt.frame(Color("#080a1a"), Color("#4ff3ff"), Color("#2a3556"), 3))
	dlg.theme = theme
	ui.add_child(dlg)
	var h = HBoxContainer.new()
	h.add_theme_constant_override("separation", 18)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dlg.add_child(h)
	dlg_port_box = PanelContainer.new()
	dlg_port_box.add_theme_stylebox_override("panel", UiArt.frame(Color("#141030"), Color("#ff4fd8"), Color("#4ff3ff"), 3))
	dlg_port_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(dlg_port_box)
	dlg_port = TextureRect.new()
	dlg_port.custom_minimum_size = Vector2(128, 128)
	dlg_port.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	dlg_port.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	dlg_port.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	dlg_port.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dlg_port_box.add_child(dlg_port)
	var v = VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(v)
	dlg_tag = PanelContainer.new()
	var tsb = StyleBoxFlat.new()
	tsb.bg_color = Color("#ff4fd8")
	tsb.set_content_margin_all(6)
	dlg_tag.add_theme_stylebox_override("panel", tsb)
	dlg_tag.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	dlg_tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(dlg_tag)
	dlg_name = label("", 12, Color.WHITE)
	dlg_name.add_theme_font_override("font", PIX_FONT)
	dlg_tag.add_child(dlg_name)
	dlg_text = label("", 24, Color("#e8ecff"))
	dlg_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dlg_text.custom_minimum_size = Vector2(900, 84)
	dlg_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(dlg_text)
	var hint = label("Click, E or Enter to continue · Esc skips", 13, Color("#5a6a90"))
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	v.add_child(hint)


func dlg_set(who: String, txt: String) -> void:
	_dlg_build()
	dlg_tag.visible = who != ""
	dlg_name.text = Settings.T(who).to_upper()
	dlg_text.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	dlg_text.text = Settings.T(txt)
	dlg_text.visible_characters = 0
	var path = "res://art/portraits/%s.png" % who.to_lower().replace(" ", "_").replace("-", "_")
	var tex = load(path) if who != "" and ResourceLoader.exists(path) else null
	dlg_port.texture = tex
	dlg_port_box.visible = tex != null
	# small pixel-art portraits stay crisp; big illustrated ones get smooth scaling
	if tex:
		dlg_port.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST if tex.get_width() <= 128 else CanvasItem.TEXTURE_FILTER_LINEAR


# ---------- canal cutscene: the first time you step outside each day ----------
func _cine_start() -> void:
	if cine != null or story != null or overlay != null:
		return
	var shots = []
	for i in range(1, 9):
		var path = "res://art/cutscenes/canal_%d.png" % i
		if ResourceLoader.exists(path):
			shots.append({"img": load(path), "cap": ""})
	if shots.is_empty():
		var pool = CINE_SHOTS.duplicate()
		pool.shuffle()
		for sh in pool.slice(0, 3):
			shots.append({"a": float(sh[0]), "b": float(sh[1]), "cap": sh[2], "d": sh[3]})
	shots[0].cap = "%s · %s" % [Game.date_str(Game.s.m), shots[0].cap] if shots[0].cap != "" else Game.date_str(Game.s.m)
	cine = {"shots": shots, "i": 0, "t": 0.0, "dur": 3.4, "pos": pl.pos, "walk": pl.walk_on, "dist": street.district}
	pl.walk_on = false
	if cine_ui == null:
		cine_ui = Control.new()
		cine_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ui.add_child(cine_ui)
		cine_art = TextureRect.new()
		cine_art.size = Vector2(1280, 720)
		cine_art.pivot_offset = Vector2(640, 360)
		cine_art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		cine_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		cine_art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		cine_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cine_ui.add_child(cine_art)
		for y in [0, 650]:
			var bar = ColorRect.new()
			bar.color = Color("#030308")
			# extra wide so the letterbox bars also cover the sides on wide screens
			bar.position = Vector2(-1400, y)
			bar.size = Vector2(4080, 70)
			bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
			cine_ui.add_child(bar)
		cine_cap = label("", 13, Color("#ffd27a"))
		cine_cap.add_theme_font_override("font", PIX_FONT)
		cine_cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cine_cap.position = Vector2(0, 668)
		cine_cap.size = Vector2(1280, 40)
		cine_ui.add_child(cine_cap)
		var skip = label("click to skip", 12, Color("#4a5470"))
		skip.position = Vector2(1120, 24)
		cine_ui.add_child(skip)
	cine_ui.visible = true
	toasts.visible = false
	_cine_shot()


func _cine_shot() -> void:
	var sh = cine.shots[cine.i]
	fade_rect.color.a = 1.0
	create_tween().tween_property(fade_rect, "color:a", 0.0, 0.6)
	cine_cap.text = sh.cap
	cine_art.visible = sh.has("img")
	if sh.has("img"):
		cine_art.texture = sh.img
	else:
		if street.district != sh.d:
			street.set_district(sh.d)
		pl.pos = Vector2(sh.a, 112)
		street.cam_f = clampf(sh.a - Pix.VW / 2.0, street.PX0, street.SW - Pix.VW)


func _cine_tick(dt: float) -> void:
	cine.t += dt
	street.sim(dt)
	var sh = cine.shots[cine.i]
	var k = cine.t / cine.dur
	if sh.has("img"):
		cine_art.scale = Vector2.ONE * (1.0 + 0.08 * k)
		cine_art.position = Vector2(-24 * k, 0)
	else:
		pl.pos.x = lerpf(sh.a, sh.b, k)
	cine_cap.modulate.a = clampf(minf(cine.t * 2.0, (cine.dur - cine.t) * 2.0), 0, 1)
	if cine.t >= cine.dur:
		cine.i += 1
		cine.t = 0.0
		if cine.i >= cine.shots.size():
			_cine_end()
		else:
			_cine_shot()


func _cine_end() -> void:
	if cine == null:
		return
	if street.district != cine.dist:
		street.set_district(cine.dist)
	pl.pos = cine.pos
	pl.walk_on = cine.walk
	street.cam_f = clampf(pl.pos.x - Pix.VW / 2.0, street.PX0, street.SW - Pix.VW)
	cine = null
	cine_ui.visible = false
	toasts.visible = true
	fade_rect.color.a = 1.0
	create_tween().tween_property(fade_rect, "color:a", 0.0, 0.5)
	_next_event()


func _start() -> void:
	_close_title()
	if overlay:
		overlay.queue_free()
		overlay = null
	shop.cust.clear(); shop.queue.clear(); shop.robber = null
	pl.walk_on = false; pl.scene = "in"; pl.pos = Vector2(26, 96); pl.ride = ""; pl.drive = false
	walk_btn.text = "Walk"
	_set_speed(1.0)
	Game.say(Settings.T("Doors open! Welcome to %s.") % Game.s.name, false)
	if (Game.up("walkman") > 0 or int(Game.s.radio) == Music.STATIONS.size()) and int(Game.s.radio) != Music.station:
		Music.tune(int(Game.s.radio) - Music.station, Music.n_stations())
	_radio_ui()
	_rebuild()
	if not Game.s.flags.has("tut") and Game.s.m == 0 and Game.s.mt < 5.0:
		_tut_start.call_deferred()
	_next_event()
