extends Node
## Houseboat toys: a playable synth with drum kits, and the Neon Snake console game.
## Main adds one of these as a child; the popups are built with main's popup().

const SR := 22050
var m  # main
var players: Array = []
var nxt := 0
var cache := {}
var wave := 0
var kit := 0
var beat_on := false
var beat_t := 0.0
var beat_i := 0
const WAVES := ["Square lead", "Saw pad", "Glass bells", "808 bass"]
const KITS := ["808", "Gridpunk", "Lo-fi"]
const KEYS_W := ["C", "D", "E", "F", "G", "A", "B"]
const KEYMAP := {KEY_A: 0, KEY_W: 1, KEY_S: 2, KEY_E: 3, KEY_D: 4, KEY_F: 5, KEY_T: 6, KEY_G: 7, KEY_Y: 8, KEY_H: 9, KEY_U: 10, KEY_J: 11, KEY_K: 12, KEY_O: 13, KEY_L: 14}
const PADMAP := {KEY_1: "kick", KEY_2: "snare", KEY_3: "hat", KEY_4: "clap"}
var octave := 0  # 0 or 12: Z and X shift the letter keys down or up an octave


func _ready() -> void:
	for i in 8:
		var p = AudioStreamPlayer.new()
		add_child(p)
		players.append(p)


func _process(dt: float) -> void:
	if not beat_on:
		return
	beat_t -= dt
	if beat_t <= 0:
		beat_t += 60.0 / 100.0 / 4.0
		var s = beat_i % 16
		if s in [0, 6, 8]:
			drum("kick")
		if s in [4, 12]:
			drum("snare")
		if s % 2 == 0:
			drum("hat", -6)
		beat_i += 1


func _play(w: AudioStreamWAV, vol := 0.0) -> void:
	var p: AudioStreamPlayer = players[nxt]
	nxt = (nxt + 1) % players.size()
	p.stream = w
	p.volume_db = vol + linear_to_db(maxf(0.001, float(Settings.d.get("sfx_vol", 0.8)))) - 4.0
	p.play()


func _wav(b: PackedFloat32Array) -> AudioStreamWAV:
	var data = PackedByteArray()
	data.resize(b.size() * 2)
	for i in b.size():
		data.encode_s16(i * 2, int(clampf(b[i], -1.0, 1.0) * 30000.0))
	var w = AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = SR
	w.data = data
	return w


## A note: semitones above C4.
func note(n: int) -> void:
	var key = "n%d_%d" % [wave, n]
	if not cache.has(key):
		var f = 261.63 * pow(2.0, n / 12.0)
		if wave == 3:
			f = 65.41 * pow(2.0, n / 12.0)  # the 808 sits two octaves down
		var dur = [0.45, 0.9, 1.4, 1.6][wave]
		var b = PackedFloat32Array()
		b.resize(int(SR * dur))
		var ph = 0.0
		for i in b.size():
			var t = float(i) / SR
			var fi = f * (1.0 + 1.6 * exp(-t * 30.0)) if wave == 3 else f
			ph = fmod(ph + fi / SR, 1.0)
			var v: float
			match wave:
				0: v = (1.0 if ph < 0.5 else -1.0) * 0.22 * exp(-t * 4.0)
				1: v = (ph * 2.0 - 1.0) * 0.2 * minf(1.0, t / 0.06) * exp(-t * 1.6)
				2: v = (sin(TAU * ph) * 0.6 + sin(TAU * ph * 2.76) * 0.25 * exp(-t * 6.0)) * 0.35 * exp(-t * 2.2)
				_:
					# 808: a sine that starts high and drops onto the note, a long tail and a bit of drive
					var boom = sin(TAU * ph)
					v = clampf(boom * 1.6, -1.0, 1.0) * 0.55 * exp(-t * 1.9) + sin(TAU * ph * 2.0) * 0.08 * exp(-t * 8.0)
			b[i] = v * minf(1.0, t / 0.004)
		cache[key] = _wav(b)
	_play(cache[key])


func drum(name: String, vol := 0.0) -> void:
	var key = "d%d_%s" % [kit, name]
	if not cache.has(key):
		var b = PackedFloat32Array()
		var lp = 0.0
		match name:
			"kick":
				b.resize(int(SR * 0.4))
				var f0 = [150.0, 180.0, 110.0][kit]
				var ph = 0.0
				for i in b.size():
					var t = float(i) / SR
					ph += lerpf(f0, 42.0, minf(1.0, t / [0.25, 0.08, 0.15][kit])) / SR
					b[i] = sin(TAU * ph) * exp(-t * [6.0, 14.0, 9.0][kit]) * 0.9
			"snare":
				b.resize(int(SR * 0.3))
				for i in b.size():
					var t = float(i) / SR
					lp += (randf() * 2.0 - 1.0 - lp) * [0.6, 0.9, 0.3][kit]
					b[i] = (lp * 0.6 + sin(TAU * 190.0 * t) * 0.3) * exp(-t * [16.0, 22.0, 12.0][kit])
			"hat":
				b.resize(int(SR * 0.12))
				for i in b.size():
					var t = float(i) / SR
					var n = randf() * 2.0 - 1.0
					lp += (n - lp) * 0.5
					b[i] = (n - lp) * 0.35 * exp(-t * [40.0, 60.0, 30.0][kit])
			_:
				b.resize(int(SR * 0.25))
				for i in b.size():
					var t = float(i) / SR
					var e = exp(-fmod(t, 0.012) * 300.0) if t < 0.036 else exp(-(t - 0.036) * 18.0)
					lp += (randf() * 2.0 - 1.0 - lp) * 0.7
					b[i] = lp * e * 0.6
		if kit == 2:
			# lo-fi: crunch it down
			for i in b.size():
				b[i] = roundf(b[i] * 10.0) / 10.0
		cache[key] = _wav(b)
	_play(cache[key], vol)


# ---------- the synth popup ----------
func open_synth() -> void:
	m.popup("Synth · play along with the canal", func(v):
		v.add_child(m.label("Play with your keyboard: the A row is the white keys, W E T Y U O the black keys (letters are on the piano). Z / X shift the octave. Drums: 1 2 3 4. Space toggles the beat.", 14, Color("#93a8cc")))
		var opts = HBoxContainer.new()
		opts.add_theme_constant_override("separation", 8)
		opts.add_child(m.label("Sound ", 15))
		for i in WAVES.size():
			var b = m.btn(WAVES[i], func(): wave = i; open_synth())
			b.toggle_mode = true
			b.button_pressed = wave == i
			opts.add_child(b)
		opts.add_child(m.label("   Kit ", 15))
		for i in KITS.size():
			var b = m.btn(KITS[i], func(): kit = i; open_synth())
			b.toggle_mode = true
			b.button_pressed = kit == i
			opts.add_child(b)
		v.add_child(opts)
		var kb = SynthKeys.new()
		kb.toys = self
		v.add_child(kb)
		kb.grab_focus.call_deferred()
		var pads = HBoxContainer.new()
		pads.add_theme_constant_override("separation", 8)
		for d in [["Kick (1)", "kick"], ["Snare (2)", "snare"], ["Hat (3)", "hat"], ["Clap (4)", "clap"]]:
			pads.add_child(m.btn(d[0], drum.bind(d[1], 0.0)))
		var bt = m.btn("Beat: on" if beat_on else "Beat: off", func(): beat_on = not beat_on; beat_i = 0; beat_t = 0.0; open_synth())
		pads.add_child(bt)
		pads.add_child(m.btn("Done", func(): beat_on = false; m.close_popup()))
		v.add_child(pads))


class SynthKeys extends Control:
	var toys
	var lit := {}

	func _init() -> void:
		custom_minimum_size = Vector2(700, 150)
		focus_mode = Control.FOCUS_ALL
		mouse_filter = Control.MOUSE_FILTER_STOP

	func _process(dt: float) -> void:
		for k in lit.keys():
			lit[k] -= dt
			if lit[k] <= 0:
				lit.erase(k)
		queue_redraw()

	## white key index -> semitone, and black keys between them
	func _white_semi(i: int) -> int:
		return [0, 2, 4, 5, 7, 9, 11][i % 7] + 12 * (i / 7)

	func _black_at(p: Vector2) -> int:
		var ww = size.x / 15.0
		if p.y > size.y * 0.6:
			return -1
		for i in 14:
			var semi = _white_semi(i)
			if [4, 11].has(semi % 12):
				continue
			var bx = (i + 1) * ww - ww * 0.3
			if p.x >= bx and p.x <= bx + ww * 0.6:
				return semi + 1
		return -1

	func _hit(semi: int) -> void:
		toys.note(semi)
		lit[semi] = 0.25

	func _gui_input(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			var b = _black_at(e.position)
			if b >= 0:
				_hit(b)
			else:
				var i = int(e.position.x / (size.x / 15.0))
				_hit(_white_semi(clampi(i, 0, 14)))
			accept_event()

	## The computer keyboard always reaches the synth while it's open, even after a button
	## in the window has been clicked (which would otherwise take the keyboard focus).
	func _input(e: InputEvent) -> void:
		if not is_visible_in_tree() or not (e is InputEventKey) or not e.pressed or e.echo:
			return
		var kc = e.physical_keycode if e.physical_keycode != 0 else e.keycode
		if toys.KEYMAP.has(kc):
			_hit(toys.KEYMAP[kc] + toys.octave)
		elif toys.PADMAP.has(kc):
			toys.drum(toys.PADMAP[kc])
			lit["pad_" + toys.PADMAP[kc]] = 0.2
		elif kc == KEY_Z:
			toys.octave = 0
		elif kc == KEY_X:
			toys.octave = 12
		elif kc == KEY_SPACE:
			toys.beat_on = not toys.beat_on
			toys.beat_i = 0
			toys.beat_t = 0.0
		else:
			return
		get_viewport().set_input_as_handled()

	func _draw() -> void:
		var ww = size.x / 15.0
		draw_rect(Rect2(-6, -6, size.x + 12, size.y + 12), Color("#1a1626"))
		var letter := {}
		for kc in toys.KEYMAP:
			letter[toys.KEYMAP[kc] + toys.octave] = OS.get_keycode_string(kc)
		var font = ThemeDB.fallback_font
		for i in 15:
			var semi = _white_semi(i)
			var on = lit.has(semi)
			draw_rect(Rect2(i * ww + 1, 0, ww - 2, size.y), Color("#4ff3ff") if on else Color("#ecebf2"))
			draw_rect(Rect2(i * ww + 1, size.y - 8, ww - 2, 8), Color(0, 0, 0, 0.12))
			if letter.has(semi):
				draw_string(font, Vector2(i * ww, size.y - 14), letter[semi], HORIZONTAL_ALIGNMENT_CENTER, ww, 16, Color("#5a6478"))
		for i in 14:
			var semi = _white_semi(i)
			if [4, 11].has(semi % 12):
				continue
			var on = lit.has(semi + 1)
			draw_rect(Rect2((i + 1) * ww - ww * 0.3, 0, ww * 0.6, size.y * 0.6), Color("#ff4fd8") if on else Color("#1a1620"))
			if letter.has(semi + 1):
				draw_string(font, Vector2((i + 1) * ww - ww * 0.3, size.y * 0.6 - 8), letter[semi + 1], HORIZONTAL_ALIGNMENT_CENTER, ww * 0.6, 13, Color("#c8d0dc"))


# ---------- the guitar ----------
## Chord shapes as MIDI notes, low E string to high E (-1 = string not played).
const CHORDS := {"C": [-1, 48, 52, 55, 60, 64], "G": [43, 47, 50, 55, 59, 67], "Am": [-1, 45, 52, 57, 60, 64], "F": [41, 48, 53, 57, 60, 65],
	"Dm": [-1, -1, 50, 57, 62, 65], "Em": [40, 47, 52, 55, 59, 64], "D": [-1, -1, 50, 57, 62, 66], "E": [40, 47, 52, 56, 59, 64]}
const CHORD_KEYS := {KEY_A: "C", KEY_S: "G", KEY_D: "Am", KEY_F: "F", KEY_G: "Dm", KEY_H: "Em", KEY_J: "D", KEY_K: "E"}
var chord := "C"
var strum_q: Array = []  # [seconds until it sounds, string index]
var string_hit := [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]


## A plucked string (Karplus-Strong): a burst of noise fed round a short delay line that
## softens a little on every pass, which is what makes it ring like a real string.
func pluck_midi(midi: int, vol := 0.0) -> void:
	var key = "g%d" % midi
	if not cache.has(key):
		var f = 440.0 * pow(2.0, (midi - 69) / 12.0)
		var n = maxi(2, int(SR / f))
		var line = PackedFloat32Array()
		line.resize(n)
		for i in n:
			line[i] = randf() * 2.0 - 1.0
		var b = PackedFloat32Array()
		b.resize(int(SR * 2.2))
		var idx = 0
		for i in b.size():
			var nxt = (idx + 1) % n
			var v = (line[idx] + line[nxt]) * 0.5 * 0.996
			b[i] = line[idx] * 0.45
			line[idx] = v
			idx = nxt
		cache[key] = _wav(b)
	_play(cache[key], vol)


func pluck_string(i: int) -> void:
	var notes: Array = CHORDS[chord]
	if notes[i] >= 0:
		pluck_midi(notes[i], -2.0)
		string_hit[i] = 1.0


## A strum: every string of the chord in quick succession, low to high (down) or back (up).
func strum(down := true) -> void:
	for k in 6:
		var i = k if down else 5 - k
		strum_q.append([k * 0.018, i])


func _guitar_tick(dt: float) -> void:
	for i in 6:
		string_hit[i] = maxf(0.0, string_hit[i] - dt * 1.6)
	var left = []
	for q in strum_q:
		q[0] -= dt
		if q[0] <= 0:
			pluck_string(q[1])
		else:
			left.append(q)
	strum_q = left


func open_guitar() -> void:
	m.popup("Guitar · strum along with the canal", func(v):
		v.add_child(m.label("Drag the mouse across the strings to strum, or click one. Chords: A S D F G H J K. Space or Down strums down, Up strums up, 1-6 pluck single strings.", 14, Color("#93a8cc")))
		var row = HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		var names = ["C", "G", "Am", "F", "Dm", "Em", "D", "E"]
		var letters = ["A", "S", "D", "F", "G", "H", "J", "K"]
		for i in names.size():
			var b = m.btn("%s (%s)" % [names[i], letters[i]], func(): chord = names[i]; open_guitar())
			b.toggle_mode = true
			b.button_pressed = chord == names[i]
			b.focus_mode = Control.FOCUS_NONE
			row.add_child(b)
		v.add_child(row)
		var g = GuitarStrings.new()
		g.toys = self
		v.add_child(g)
		var row2 = HBoxContainer.new()
		row2.add_theme_constant_override("separation", 8)
		for d in [["Strum down", true], ["Strum up", false]]:
			var sb = m.btn(d[0], strum.bind(d[1]))
			sb.focus_mode = Control.FOCUS_NONE
			row2.add_child(sb)
		row2.add_child(m.btn("Done", m.close_popup))
		v.add_child(row2))


class GuitarStrings extends Control:
	var toys
	var held := false
	var last_y := -1.0

	func _init() -> void:
		custom_minimum_size = Vector2(700, 210)
		mouse_filter = Control.MOUSE_FILTER_STOP

	func _string_y(i: int) -> float:
		# low E at the bottom, like looking down at a guitar on your lap
		return 30.0 + (5 - i) * 30.0

	func _process(dt: float) -> void:
		toys._guitar_tick(dt)
		queue_redraw()

	func _gui_input(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
			held = e.pressed
			last_y = e.position.y
			if e.pressed:
				for i in 6:
					if absf(e.position.y - _string_y(i)) < 9.0:
						toys.pluck_string(i)
			accept_event()
		elif e is InputEventMouseMotion and held:
			# every string the pointer crosses rings, so a quick drag is a strum
			var y0 = minf(last_y, e.position.y)
			var y1 = maxf(last_y, e.position.y)
			var order = []
			for i in 6:
				var sy = _string_y(i)
				if sy > y0 and sy <= y1:
					order.append(i)
			if e.position.y < last_y:
				order.reverse()
			for i in order:
				toys.pluck_string(i)
			last_y = e.position.y
			accept_event()

	func _input(e: InputEvent) -> void:
		if not is_visible_in_tree() or not (e is InputEventKey) or not e.pressed or e.echo:
			return
		var kc = e.physical_keycode if e.physical_keycode != 0 else e.keycode
		if toys.CHORD_KEYS.has(kc):
			toys.chord = toys.CHORD_KEYS[kc]
			for b in get_parent().find_children("*", "Button", true, false):
				if b.toggle_mode:
					b.button_pressed = b.text.begins_with(toys.chord + " ")
		elif kc == KEY_SPACE or kc == KEY_DOWN:
			toys.strum(true)
		elif kc == KEY_UP:
			toys.strum(false)
		elif kc >= KEY_1 and kc <= KEY_6:
			toys.pluck_string(kc - KEY_1)
		else:
			return
		get_viewport().set_input_as_handled()

	func _draw() -> void:
		# the guitar body behind the strings: a warm wooden neck with frets and a sound hole
		draw_rect(Rect2(0, 0, size.x, size.y), Color("#3a2414"))
		draw_rect(Rect2(0, 12, size.x * 0.62, size.y - 24), Color("#5a3a20"))
		for f in 9:
			var fx = 20.0 + f * size.x * 0.062
			draw_rect(Rect2(fx, 12, 3, size.y - 24), Color("#c8c8d0"))
			if f in [2, 4, 6, 8]:
				draw_circle(Vector2(fx + size.x * 0.03, size.y / 2.0), 4.0, Color("#e8e0c8"))
		draw_rect(Rect2(size.x * 0.62, 0, size.x * 0.38, size.y), Color("#c8883a"))
		draw_circle(Vector2(size.x * 0.8, size.y / 2.0), 52.0, Color("#1a1008"))
		draw_arc(Vector2(size.x * 0.8, size.y / 2.0), 58.0, 0, TAU, 40, Color("#5a3a20"), 4.0)
		var notes: Array = toys.CHORDS[toys.chord]
		var t = Time.get_ticks_msec() / 1000.0
		for i in 6:
			var y = _string_y(i)
			var amp = toys.string_hit[i] * 3.0
			var col = Color("#e8e4dc") if notes[i] >= 0 else Color("#7a7468")
			var w = 1.0 + (5 - i) * 0.5
			if amp > 0.05:
				var pts = PackedVector2Array()
				for k in 41:
					var x = size.x * k / 40.0
					pts.append(Vector2(x, y + sin(k / 40.0 * PI) * sin(t * 60.0 + i) * amp))
				draw_polyline(pts, Color("#ffe24f"), w + 0.5)
			else:
				draw_line(Vector2(0, y), Vector2(size.x, y), col, w)
		draw_string(ThemeDB.fallback_font, Vector2(12, size.y - 4), "Chord: " + toys.chord, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("#ffd27a"))


# ---------- the games console ----------
const Arcade := preload("res://scripts/arcade.gd")


func open_console() -> void:
	m.popup("Game console", func(v):
		v.add_child(m.label("Pick a game. Arrow keys or WASD to move, Space to fire.", 15, Color("#93a8cc")))
		for g in [["Neon Snake", "best_snake", "snake_best"], ["Space Debris", "debris", "best_debris"], ["Groove Maze", "maze", "best_maze"], ["Neon Raid", "raid", "best_raid"], ["Neon Stack", "stack", "best_stack"]]:
			var best = int(Game.s.flags.get(g[2], 0))
			v.add_child(m.btn(Settings.T("%s   (best %d)") % [g[0], best], open_game.bind(g[1]))))


func open_game(id: String) -> void:
	if id == "best_snake":
		open_snake()
		return
	var names = {"debris": "Space Debris", "maze": "Groove Maze", "raid": "Neon Raid", "stack": "Neon Stack"}
	m.popup(names[id], func(v):
		var g
		match id:
			"debris": g = Arcade.Debris.new()
			"maze": g = Arcade.Maze.new()
			"stack": g = Arcade.Stack.new()
			_: g = Arcade.Raid.new()
		g.toys = self
		v.add_child(g)
		var row = HBoxContainer.new()
		var back = m.btn("Back to the games", open_console)
		back.focus_mode = Control.FOCUS_NONE
		row.add_child(back)
		var done = m.btn("Done", m.close_popup)
		done.focus_mode = Control.FOCUS_NONE
		row.add_child(done)
		v.add_child(row))
	if m.overlay:
		m.overlay.custom_minimum_size = Vector2(700, 0)


# ---------- Neon Snake on the console ----------
func open_snake() -> void:
	m.popup("Neon Snake", func(v):
		var best = int(Game.s.flags.get("snake_best", 0))
		v.add_child(m.label(Settings.T("Arrow keys to steer. Eat the records, don't bite your own tail. Best: %d") % best, 14, Color("#93a8cc")))
		var g = SnakeGame.new()
		g.toys = self
		v.add_child(g)
		g.grab_focus.call_deferred()
		v.add_child(m.btn("Done", m.close_popup)))


func snake_over(score: int) -> void:
	if score > int(Game.s.flags.get("snake_best", 0)):
		Game.s.flags.snake_best = score
		Game.say(Settings.T("New Neon Snake high score: %d!") % score, false)


class SnakeGame extends Control:
	const GW := 24
	const GH := 14
	var toys
	var body: Array = []
	var dir := Vector2i(1, 0)
	var next_dir := Vector2i(1, 0)
	var food := Vector2i(12, 7)
	var t := 0.0
	var dead := false
	var score := 0
	var grow := 0

	func _init() -> void:
		custom_minimum_size = Vector2(GW * 26, GH * 26)
		focus_mode = Control.FOCUS_ALL
		mouse_filter = Control.MOUSE_FILTER_STOP
		_reset()

	func _reset() -> void:
		body = [Vector2i(6, 7), Vector2i(5, 7), Vector2i(4, 7)]
		dir = Vector2i(1, 0)
		next_dir = dir
		dead = false
		score = 0
		grow = 0
		_food()

	func _food() -> void:
		while true:
			food = Vector2i(randi() % GW, randi() % GH)
			if not body.has(food):
				return

	func _gui_input(e: InputEvent) -> void:
		if e is InputEventKey and e.pressed:
			var d = {KEY_UP: Vector2i(0, -1), KEY_DOWN: Vector2i(0, 1), KEY_LEFT: Vector2i(-1, 0), KEY_RIGHT: Vector2i(1, 0)}.get(e.keycode, Vector2i.ZERO)
			if d != Vector2i.ZERO and d != -dir:
				next_dir = d
			if dead and (e.keycode == KEY_SPACE or e.keycode == KEY_ENTER):
				_reset()
			accept_event()
		elif e is InputEventJoypadButton and e.pressed:
			# controller: d-pad steers, A restarts
			var d2 = {JOY_BUTTON_DPAD_UP: Vector2i(0, -1), JOY_BUTTON_DPAD_DOWN: Vector2i(0, 1), JOY_BUTTON_DPAD_LEFT: Vector2i(-1, 0), JOY_BUTTON_DPAD_RIGHT: Vector2i(1, 0)}.get(e.button_index, Vector2i.ZERO)
			if d2 != Vector2i.ZERO and d2 != -dir:
				next_dir = d2
			if dead and e.button_index == JOY_BUTTON_A:
				_reset()
			if e.button_index != JOY_BUTTON_B:
				accept_event()
		elif e is InputEventMouseButton and e.pressed and dead:
			_reset()

	func _process(dt: float) -> void:
		queue_redraw()
		if dead:
			return
		t += dt
		var step = maxf(0.06, 0.14 - score * 0.003)
		if t < step:
			return
		t = 0.0
		dir = next_dir
		var h: Vector2i = body[0] + dir
		if h.x < 0 or h.y < 0 or h.x >= GW or h.y >= GH or body.has(h):
			dead = true
			Sfx.play("error", -6)
			toys.snake_over(score)
			return
		body.push_front(h)
		if h == food:
			score += 1
			grow += 3  # each record adds three segments, so you can see the snake get longer
			Sfx.play("coin", -10, 1.0 + score * 0.02)
			_food()
		if grow > 0:
			grow -= 1
		else:
			body.pop_back()

	func _draw() -> void:
		var cs = size.x / GW
		draw_rect(Rect2(Vector2.ZERO, size), Color("#07070f"))
		for x in GW:
			draw_rect(Rect2(x * cs, 0, 1, size.y), Color(0.31, 0.95, 1, 0.06))
		for y in GH:
			draw_rect(Rect2(0, y * cs, size.x, 1), Color(0.31, 0.95, 1, 0.06))
		var fc = Vector2(food) * cs + Vector2(cs, cs) / 2.0
		draw_circle(fc, cs * 0.46, Color("#3a3a4a"))
		draw_circle(fc, cs * 0.40, Color("#0c0c10"))
		draw_arc(fc, cs * 0.28, 0, TAU, 16, Color(1, 1, 1, 0.25), 1.0)
		draw_circle(fc, cs * 0.16, Color("#ff4fd8"))
		for i in body.size():
			var c = Color("#c6ff4f") if i == 0 else Color("#4ff3ff").lerp(Color("#ff4fd8"), float(i) / maxf(1, body.size()))
			draw_rect(Rect2(Vector2(body[i]) * cs + Vector2(2, 2), Vector2(cs - 4, cs - 4)), c)
		draw_string(ThemeDB.fallback_font, Vector2(8, 22), Settings.T("SCORE %d") % score, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("#ffd27a"))
		if dead:
			draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.55))
			draw_string(ThemeDB.fallback_font, Vector2(0, size.y / 2.0), "GAME OVER · click or press Space to play again", HORIZONTAL_ALIGNMENT_CENTER, size.x, 20, Color("#ff4fd8"))
