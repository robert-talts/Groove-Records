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
const WAVES := ["Square lead", "Saw pad", "Glass bells"]
const KITS := ["808", "Gridpunk", "Lo-fi"]
const KEYS_W := ["C", "D", "E", "F", "G", "A", "B"]
const KEYMAP := {KEY_A: 0, KEY_W: 1, KEY_S: 2, KEY_E: 3, KEY_D: 4, KEY_F: 5, KEY_T: 6, KEY_G: 7, KEY_Y: 8, KEY_H: 9, KEY_U: 10, KEY_J: 11, KEY_K: 12, KEY_O: 13, KEY_L: 14}
const PADMAP := {KEY_Z: "kick", KEY_X: "snare", KEY_C: "hat", KEY_V: "clap"}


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
		var dur = [0.45, 0.9, 1.4][wave]
		var b = PackedFloat32Array()
		b.resize(int(SR * dur))
		var ph = 0.0
		for i in b.size():
			var t = float(i) / SR
			ph = fmod(ph + f / SR, 1.0)
			var v: float
			match wave:
				0: v = (1.0 if ph < 0.5 else -1.0) * 0.22 * exp(-t * 4.0)
				1: v = (ph * 2.0 - 1.0) * 0.2 * minf(1.0, t / 0.06) * exp(-t * 1.6)
				_: v = (sin(TAU * ph) * 0.6 + sin(TAU * ph * 2.76) * 0.25 * exp(-t * 6.0)) * 0.35 * exp(-t * 2.2)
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
		v.add_child(m.label("Click the keys or use your keyboard (A W S E D F T G Y H U J K O L). Drum pads: Z X C V.", 14, Color("#93a8cc")))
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
		for d in [["Kick (Z)", "kick"], ["Snare (X)", "snare"], ["Hat (C)", "hat"], ["Clap (V)", "clap"]]:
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
		elif e is InputEventKey and e.pressed and not e.echo:
			if toys.KEYMAP.has(e.keycode):
				_hit(toys.KEYMAP[e.keycode])
				accept_event()
			elif toys.PADMAP.has(e.keycode):
				toys.drum(toys.PADMAP[e.keycode])
				accept_event()

	func _draw() -> void:
		var ww = size.x / 15.0
		draw_rect(Rect2(-6, -6, size.x + 12, size.y + 12), Color("#1a1626"))
		for i in 15:
			var semi = _white_semi(i)
			var on = lit.has(semi)
			draw_rect(Rect2(i * ww + 1, 0, ww - 2, size.y), Color("#4ff3ff") if on else Color("#ecebf2"))
			draw_rect(Rect2(i * ww + 1, size.y - 8, ww - 2, 8), Color(0, 0, 0, 0.12))
		for i in 14:
			var semi = _white_semi(i)
			if [4, 11].has(semi % 12):
				continue
			var on = lit.has(semi + 1)
			draw_rect(Rect2((i + 1) * ww - ww * 0.3, 0, ww * 0.6, size.y * 0.6), Color("#ff4fd8") if on else Color("#1a1620"))


# ---------- Neon Snake on the console ----------
func open_snake() -> void:
	m.popup("Neon Snake", func(v):
		var best = int(Game.s.flags.get("snake_best", 0))
		v.add_child(m.label("Arrow keys to steer. Eat the records, don't bite your own tail. Best: %d" % best, 14, Color("#93a8cc")))
		var g = SnakeGame.new()
		g.toys = self
		v.add_child(g)
		g.grab_focus.call_deferred()
		v.add_child(m.btn("Done", m.close_popup)))


func snake_over(score: int) -> void:
	if score > int(Game.s.flags.get("snake_best", 0)):
		Game.s.flags.snake_best = score
		Game.say("New Neon Snake high score: %d!" % score, false)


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
			Sfx.play("coin", -10, 1.0 + score * 0.02)
			_food()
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
		draw_string(ThemeDB.fallback_font, Vector2(8, 22), "SCORE %d" % score, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("#ffd27a"))
		if dead:
			draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.55))
			draw_string(ThemeDB.fallback_font, Vector2(0, size.y / 2.0), "GAME OVER · click or press Space to play again", HORIZONTAL_ALIGNMENT_CENTER, size.x, 20, Color("#ff4fd8"))
