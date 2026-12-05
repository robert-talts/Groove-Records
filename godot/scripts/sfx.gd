extends Node
## Sound effects, synthesised at startup (no audio files needed). Autoloaded as "Sfx".
## Sfx.play("chime") plays a sound; volume follows the "Sound effects" setting.

const SR := 22050
var bank := {}
var players: Array = []
var next := 0
var last := {}  # name -> time last played, for throttling


func _ready() -> void:
	for i in 10:
		var p = AudioStreamPlayer.new()
		add_child(p)
		players.append(p)
	_build()
	_load_overrides()


## Sound files in res://audio/sfx/ (named like a sound here) replace the synthesised ones.
func _load_overrides() -> void:
	for name in ["chime", "till", "click", "buy", "coin", "jackpot", "tick", "card", "bell", "cheer", "splash", "bloop",
			"bike_bell", "moto", "board", "vend", "clink", "door", "pop", "thump", "open", "error", "achievement", "honk"]:
		for ext in ["wav", "ogg"]:
			var p = "res://audio/sfx/%s.%s" % [name, ext]
			if ResourceLoader.exists(p):
				bank[name] = load(p)
				break


## Play a sound. vol_db is relative; gap throttles repeats of the same sound (seconds).
func play(name: String, vol_db := 0.0, pitch := 1.0, gap := 0.0) -> void:
	if not bank.has(name):
		return
	var now = Time.get_ticks_msec() / 1000.0
	if gap > 0.0 and now - float(last.get(name, -99.0)) < gap:
		return
	last[name] = now
	var v = float(Settings.d.get("sfx_vol", 0.8))
	if v <= 0.001:
		return
	var p: AudioStreamPlayer = players[next]
	next = (next + 1) % players.size()
	p.stream = bank[name]
	p.volume_db = vol_db + linear_to_db(v) - 6.0
	p.pitch_scale = pitch
	p.play()


# ---------- synthesis ----------
func _wav(buf: PackedFloat32Array) -> AudioStreamWAV:
	var data = PackedByteArray()
	data.resize(buf.size() * 2)
	for i in buf.size():
		data.encode_s16(i * 2, int(clampf(buf[i], -1.0, 1.0) * 32000.0))
	var w = AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = SR
	w.data = data
	return w


func _len(secs: float) -> PackedFloat32Array:
	var b = PackedFloat32Array()
	b.resize(int(SR * secs))
	return b


## A struck bell: a few inharmonic partials with a long decay.
func _bell(b: PackedFloat32Array, start: float, f: float, vol: float, decay: float) -> void:
	var i0 = int(start * SR)
	for i in range(i0, b.size()):
		var t = float(i - i0) / SR
		var env = exp(-t / decay) * minf(1.0, t / 0.002)
		b[i] += vol * env * (sin(TAU * f * t) + 0.45 * sin(TAU * f * 2.76 * t) * exp(-t / (decay * 0.4)) + 0.25 * sin(TAU * f * 5.4 * t) * exp(-t / (decay * 0.2)))


func _tone(b: PackedFloat32Array, start: float, dur: float, f0: float, f1: float, vol: float, wave := "sine") -> void:
	var i0 = int(start * SR)
	var n = int(dur * SR)
	var ph = 0.0
	for k in n:
		var i = i0 + k
		if i >= b.size():
			break
		var q = float(k) / n
		var f = lerpf(f0, f1, q)
		ph = fmod(ph + f / SR, 1.0)
		var w = sin(ph * TAU) if wave == "sine" else (1.0 if ph < 0.5 else -1.0) if wave == "square" else ph * 2.0 - 1.0
		var env = minf(1.0, k / (SR * 0.004)) * (1.0 - q) * (1.0 - q)
		b[i] += w * vol * env


func _noise(b: PackedFloat32Array, start: float, dur: float, vol: float, smooth: float, curve := 2.0) -> void:
	var i0 = int(start * SR)
	var n = int(dur * SR)
	var lp = 0.0
	for k in n:
		var i = i0 + k
		if i >= b.size():
			break
		lp += (randf() * 2.0 - 1.0 - lp) * smooth
		b[i] += lp * vol * pow(1.0 - float(k) / n, curve)


func _build() -> void:
	var b: PackedFloat32Array
	# door chime: ding-dong
	b = _len(1.6); _bell(b, 0.0, 1318.5, 0.32, 0.5); _bell(b, 0.32, 1046.5, 0.32, 0.7); bank["chime"] = _wav(b)
	# cash register: drawer clunk + bell
	b = _len(0.9); _noise(b, 0.0, 0.06, 0.6, 0.5); _tone(b, 0.0, 0.07, 160, 90, 0.5); _bell(b, 0.05, 2093.0, 0.25, 0.25); _bell(b, 0.12, 2637.0, 0.18, 0.3); bank["till"] = _wav(b)
	# UI click
	b = _len(0.05); _tone(b, 0.0, 0.03, 1800, 1200, 0.25, "square"); bank["click"] = _wav(b)
	# purchase: two rising blips
	b = _len(0.25); _tone(b, 0.0, 0.08, 880, 880, 0.3, "square"); _tone(b, 0.09, 0.12, 1318, 1318, 0.3, "square"); bank["buy"] = _wav(b)
	# coin win
	b = _len(0.5); _bell(b, 0.0, 1975.0, 0.25, 0.12); _bell(b, 0.08, 2637.0, 0.25, 0.25); bank["coin"] = _wav(b)
	# jackpot fanfare
	b = _len(1.4)
	for k in 6:
		_tone(b, k * 0.11, 0.18, [523.0, 659.0, 784.0, 1046.0, 784.0, 1046.0][k], [523.0, 659.0, 784.0, 1046.0, 784.0, 1046.0][k], 0.22, "square")
	_bell(b, 0.66, 2093.0, 0.3, 0.6); bank["jackpot"] = _wav(b)
	# slot reel tick
	b = _len(0.04); _noise(b, 0.0, 0.03, 0.4, 0.9); bank["tick"] = _wav(b)
	# card dealt: a quick swish
	b = _len(0.12); _noise(b, 0.0, 0.1, 0.35, 0.25, 1.0); bank["card"] = _wav(b)
	# race start bell and crowd cheer
	b = _len(1.2); _bell(b, 0.0, 1568.0, 0.3, 0.4); _bell(b, 0.25, 1568.0, 0.3, 0.6); bank["bell"] = _wav(b)
	b = _len(2.0); _noise(b, 0.0, 2.0, 0.35, 0.08, 1.2)
	for i in b.size():
		b[i] *= minf(1.0, float(i) / (SR * 0.3))
	bank["cheer"] = _wav(b)
	# comedy club: ba-dum-tss rimshot, and a room of robots laughing in chopped square-wave "ha"s
	b = _len(1.0); _tone(b, 0.0, 0.09, 220, 140, 0.45); _noise(b, 0.0, 0.06, 0.25, 0.6); _tone(b, 0.16, 0.12, 180, 110, 0.5); _noise(b, 0.16, 0.08, 0.3, 0.6)
	_noise(b, 0.34, 0.6, 0.3, 0.95, 3.0); bank["rimshot"] = _wav(b)
	b = _len(1.6)
	for k in 12:
		var f = randf_range(330.0, 620.0)
		_tone(b, k * 0.11 + randf() * 0.05, 0.07, f, f * 0.85, 0.12, "square")
		_tone(b, k * 0.13 + 0.03, 0.06, f * 1.5, f * 1.2, 0.07, "square")
	bank["robolaugh"] = _wav(b)
	b = _len(1.2)
	for k in 3:
		_tone(b, k * 0.3, 0.12, 4200, 4100, 0.05, "square")
	bank["cricket"] = _wav(b)
	# water splash and bloop
	b = _len(0.6); _noise(b, 0.0, 0.5, 0.5, 0.35, 2.5); _tone(b, 0.0, 0.15, 300, 120, 0.3); bank["splash"] = _wav(b)
	b = _len(0.2); _tone(b, 0.0, 0.15, 400, 900, 0.35); bank["bloop"] = _wav(b)
	# bike bell: ring ring
	b = _len(0.8); _bell(b, 0.0, 2349.0, 0.22, 0.12); _bell(b, 0.16, 2349.0, 0.22, 0.25); bank["bike_bell"] = _wav(b)
	# motorcycle rev
	b = _len(1.0); _tone(b, 0.0, 1.0, 55, 140, 0.4, "saw"); _tone(b, 0.0, 1.0, 110, 280, 0.15, "square"); bank["moto"] = _wav(b)
	# skateboard: click-clack and a roll
	b = _len(0.5); _noise(b, 0.0, 0.03, 0.6, 0.9); _noise(b, 0.12, 0.03, 0.5, 0.9); _noise(b, 0.15, 0.35, 0.15, 0.05, 1.0); bank["board"] = _wav(b)
	# vending machine clunk
	b = _len(0.5); _tone(b, 0.0, 0.12, 120, 60, 0.6); _noise(b, 0.05, 0.25, 0.3, 0.4); _tone(b, 0.3, 0.08, 90, 60, 0.4); bank["vend"] = _wav(b)
	# bottle clink
	b = _len(0.5); _bell(b, 0.0, 3135.0, 0.2, 0.15); _bell(b, 0.09, 3520.0, 0.15, 0.12); bank["clink"] = _wav(b)
	# heavy door
	b = _len(0.5); _tone(b, 0.0, 0.2, 90, 50, 0.6); _noise(b, 0.0, 0.15, 0.3, 0.2); bank["door"] = _wav(b)
	# party popper
	b = _len(0.6); _noise(b, 0.0, 0.08, 0.7, 0.7); _bell(b, 0.05, 1760.0, 0.12, 0.2); _bell(b, 0.1, 2217.0, 0.12, 0.2); bank["pop"] = _wav(b)
	# muffled club kick heard from the street
	b = _len(0.35); _tone(b, 0.0, 0.3, 110, 42, 0.8); bank["thump"] = _wav(b)
	# the needle settling into the groove: a soft thump, then vinyl crackle
	b = _len(1.2); _tone(b, 0.0, 0.1, 70, 40, 0.5); _noise(b, 0.0, 0.04, 0.35, 0.6)
	for i in 14:
		_noise(b, 0.08 + i * 0.075 + fmod(i * 0.37, 0.05), 0.008, 0.25 * (1.0 - i / 16.0), 0.9)
	_noise(b, 0.05, 1.1, 0.05, 0.1, 1.0)
	bank["needle"] = _wav(b)
	# a car horn: two detuned square tones, the classic two-note beep
	b = _len(0.5); _tone(b, 0.0, 0.18, 440, 440, 0.22, "square"); _tone(b, 0.0, 0.18, 554, 554, 0.18, "square")
	_tone(b, 0.24, 0.22, 440, 440, 0.22, "square"); _tone(b, 0.24, 0.22, 554, 554, 0.18, "square"); bank["honk"] = _wav(b)
	# a spray can: the rattle of the ball, then a soft hiss
	b = _len(0.5); _noise(b, 0.0, 0.02, 0.3, 0.9); _noise(b, 0.05, 0.02, 0.25, 0.9); _noise(b, 0.1, 0.4, 0.18, 0.7, 0.6); bank["spray"] = _wav(b)
	# the needle lifting off: a little scratch
	b = _len(0.2); _noise(b, 0.0, 0.06, 0.3, 0.85); _tone(b, 0.0, 0.05, 900, 300, 0.1); bank["lift"] = _wav(b)
