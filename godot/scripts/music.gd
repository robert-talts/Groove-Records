extends Node
## Generative electronic radio. Seven stations; each keeps generating new tracks
## (tempo, key, chords, bassline, drums, melody, invented artist and title).
## A tiny software synth fills an AudioStreamGenerator. Autoloaded as "Music".
##
## One more channel plays real songs: every .ogg/.mp3/.wav in res://audio/music/synthwave
## (the synthwave pack) shows up as "Neon Nights FM". Streamer mode (Settings) hides that
## channel, so streams and videos only ever carry the game's own generated music.
## The DJ booth makes extra instances of this script, one per deck.

signal track_changed

var SR := 22050.0  # live playback rate; offline renders use 44100
const STATIONS := [
	{"n": "Groove FM", "d": "synthwave", "bpm": [96, 108], "sc": [0, 2, 3, 5, 7, 8, 10], "kick": [0, 8], "snare": [4, 12], "hat": "8", "bass": "8", "bw": "saw", "lead": "arp", "lw": "square", "pad": true},
	{"n": "Chrome 88.1", "d": "chrome funk", "bpm": [104, 114], "sc": [0, 2, 3, 5, 7, 9, 10], "kick": [0, 7, 10], "snare": [4, 12], "hat": "16", "bass": "funk", "bw": "square", "lead": "stab", "lw": "saw"},
	{"n": "Lunar Dub Radio", "d": "lunar dub", "bpm": [70, 78], "sc": [0, 2, 3, 5, 7, 8, 10], "kick": [0, 10], "snare": [8], "hat": "off", "bass": "dub", "bw": "sine", "lead": "skank", "lw": "square", "echo": true},
	{"n": "Bot-Pop 24/7", "d": "bot-pop", "bpm": [120, 126], "sc": [0, 2, 4, 5, 7, 9, 11], "kick": [0, 4, 8, 12], "snare": [4, 12], "hat": "open", "bass": "oct", "bw": "saw", "lead": "arp", "lw": "square"},
	{"n": "Gridpunk Pirate", "d": "gridpunk", "bpm": [160, 174], "sc": [0, 1, 3, 5, 7, 8, 10], "kick": [0, 10], "snare": [4, 12], "hat": "16", "bass": "drive", "bw": "square", "lead": "riff", "lw": "saw"},
	{"n": "Neuro-Rap Uplink", "d": "neuro-rap", "bpm": [84, 94], "sc": [0, 3, 5, 7, 10], "kick": [0, 3, 10], "snare": [4, 12], "hat": "16", "bass": "808", "bw": "sine", "lead": "sparse", "lw": "triangle"},
	{"n": "Orbital Drift", "d": "orbital ambient", "bpm": [64, 72], "sc": [0, 2, 4, 7, 9], "kick": [], "snare": [], "hat": "none", "bass": "drone", "bw": "sine", "lead": "bells", "lw": "sine", "pad": true, "echo": true, "vol": 2.2},
]
const PACK_DIR := "res://audio/music/synthwave"
const PACK := {"n": "Neon Nights FM", "d": "synthwave pack", "pack": true}
const RADIO_BARS := 24  # how long a generated radio song runs before the next one
const ART := ["NEURAL//KID", "DJ CORTEX", "Synth Mother", "OMNI-7", "Lady Voltage", "The Glitch Choir", "KR0NOS", "Mira Mix", "Byte Club", "Echo Unit", "PROXY", "Velvet Machine"]
const W1 := ["Midnight", "Chrome", "Neon", "Orbital", "Quantum", "Electric", "Digital", "Lunar", "Binary", "Hyper", "Canal", "Static"]
const W2 := ["Circuit", "Drift", "Overdrive", "Heartbeat", "Rain", "Signal", "Skyline", "Protocol", "Dream", "Pulse", "Memory", "Groove"]

var on := false
var station := 0
var trk: Dictionary = {}
var player: AudioStreamPlayer
var pb: AudioStreamGeneratorPlayback
var voices: Array = []
var step := 0
var bar := 0
var to_next := 0.0  # samples until the next 16th-note step
var nseed := 1
# offline rendering (soundtrack export)
var song_bars := 0       # >0: hold one track for this many bars, with an intro and outro
var mute := {}           # parts to leave out: "drums", "bass", "lead", "pad"
var part := ""           # which part on_step is currently adding
var clock := 0.0         # seconds rendered so far
var note_log = null      # Array of note events when exporting MIDI
# the synthwave pack channel
var file_player: AudioStreamPlayer
var pack_files: Array = []
var pack_order: Array = []
var pitch := 1.0
var gain_db := -4.0
var dj_mode := false     # DJ booth decks: drums-only intro and outro to mix on
# live DJ moves on the radio (DJ Fox in the shop): a filter sweep, a scratch, or a mix into a new track
var fx_kind := ""
var fx_t := 0.0
var fx_len := 0.0
var lowpass: AudioEffectLowPassFilter


func _ready() -> void:
	player = AudioStreamPlayer.new()
	var gen = AudioStreamGenerator.new()
	gen.mix_rate = SR
	gen.buffer_length = 0.3
	player.stream = gen
	player.volume_db = gain_db
	add_child(player)
	file_player = AudioStreamPlayer.new()
	file_player.volume_db = gain_db
	if not dj_mode and name == "Music":
		_make_bus()
	file_player.finished.connect(func():
		if on and is_pack():
			_pack_next())
	add_child(file_player)
	pack_files = scan_pack()
	if name == "Music" and not pack_files.is_empty():
		print("Neon Nights FM: %d songs" % pack_files.size())


## The radio plays through its own "Music" bus with a low-pass filter, so DJ moves (filter
## sweeps) never touch the sound effects. Only the autoload makes it; DJ booth decks don't.
func _make_bus() -> void:
	if AudioServer.get_bus_index("Music") == -1:
		AudioServer.add_bus()
		var i = AudioServer.bus_count - 1
		AudioServer.set_bus_name(i, "Music")
		AudioServer.set_bus_send(i, "Master")
		lowpass = AudioEffectLowPassFilter.new()
		lowpass.cutoff_hz = 20000.0
		AudioServer.add_bus_effect(i, lowpass)
	else:
		var bi = AudioServer.get_bus_index("Music")
		if AudioServer.get_bus_effect_count(bi) > 0:
			lowpass = AudioServer.get_bus_effect(bi, 0) as AudioEffectLowPassFilter
	player.bus = "Music"
	file_player.bus = "Music"


## A live DJ move on the radio: "sweep" (filter down and back up), "scratch" (the record is
## pushed back and forth) or "switch" (filter dip, then a new track drops in). Returns its length.
func dj_fx(kind: String) -> float:
	if not on or fx_kind != "":
		return 0.0
	fx_kind = kind
	fx_t = 0.0
	fx_len = {"sweep": 6.0, "scratch": 1.6, "switch": 4.0}.get(kind, 3.0)
	return fx_len


func _fx_tick(dt: float) -> void:
	if fx_kind == "":
		return
	fx_t += dt
	var k = fx_t / fx_len
	var cut = 20000.0
	var p = pitch
	match fx_kind:
		"sweep":
			# down over 2.5 s, hold, back open: the classic build
			var d = clampf(k / 0.42, 0.0, 1.0) if k < 0.6 else clampf(1.0 - (k - 0.6) / 0.4, 0.0, 1.0)
			cut = lerpf(20000.0, 350.0, pow(d, 0.35))
		"scratch":
			# baby scratches: the record pushed back and forth
			p = pitch * (1.0 + 0.55 * sin(fx_t * TAU * 5.0)) if k < 0.85 else pitch
		"switch":
			var d2 = clampf(k / 0.4, 0.0, 1.0) if k < 0.5 else clampf(1.0 - (k - 0.5) / 0.5, 0.0, 1.0)
			cut = lerpf(20000.0, 300.0, pow(d2, 0.4))
			if k >= 0.5 and fx_t - dt < fx_len * 0.5:
				new_track()  # the next record drops in at the bottom of the dip
	if lowpass:
		lowpass.cutoff_hz = cut
	player.pitch_scale = maxf(0.2, p)
	file_player.pitch_scale = maxf(0.2, p)
	if fx_t >= fx_len:
		fx_kind = ""
		if lowpass:
			lowpass.cutoff_hz = 20000.0
		player.pitch_scale = pitch
		file_player.pitch_scale = pitch


# ---------- the synthwave pack channel ----------
## Every song file in the pack folder (works in exported builds too).
static func scan_pack() -> Array:
	var out = []
	if not DirAccess.dir_exists_absolute(PACK_DIR):
		return out
	for n in ResourceLoader.list_directory(PACK_DIR):
		if String(n).get_extension().to_lower() in ["ogg", "mp3", "wav"]:
			out.append(PACK_DIR + "/" + String(n))
	out.sort()
	return out


## Is channel i (default: the current one) the synthwave pack?
func is_pack(i := -1) -> bool:
	return (station if i < 0 else i) == STATIONS.size()


## The pack channel exists when there are songs in the folder and streamer mode is off.
func pack_ok() -> bool:
	return not pack_files.is_empty() and not bool(Settings.d.get("streamer", false))


func n_stations() -> int:
	return STATIONS.size() + (1 if pack_ok() else 0)


## The current channel's info: name ("n") and style ("d").
func info(i := -1) -> Dictionary:
	var k = station if i < 0 else i
	return PACK if is_pack(k) else STATIONS[clampi(k, 0, STATIONS.size() - 1)]


## "Artist - Title [118 BPM].ogg" -> name "Artist - Title", bpm 118 (100 when not given).
static func file_info(path: String) -> Dictionary:
	var base = path.get_file().get_basename().replace("_", " ")
	var bpm = 100.0
	var re = RegEx.new()
	re.compile("(?i)\\[?\\(?\\s*(\\d{2,3})\\s*bpm\\s*\\)?\\]?")
	var mt = re.search(base)
	if mt:
		bpm = float(mt.get_string(1))
		base = base.replace(mt.get_string(0), "").strip_edges()
	return {"name": base.strip_edges(), "bpm": bpm}


func _pack_next() -> void:
	if pack_files.is_empty():
		return
	if pack_order.is_empty():
		pack_order = pack_files.duplicate()
		pack_order.shuffle()
	var path = pack_order.pop_back()
	var st = load(path)
	if st == null:
		return
	if "loop" in st:
		st.loop = false
	file_player.stream = st
	file_player.pitch_scale = pitch
	file_player.play()
	var fi = file_info(path)
	trk = {"S": PACK, "bpm": fi.bpm, "name": fi.name, "file": path}
	bar = 0
	track_changed.emit()


## Start whatever the current channel is: the synth, or the pack's player.
func _start_current() -> void:
	voices.clear()
	step = 0
	to_next = 0
	if is_pack():
		player.stop()
		pb = null
		_pack_next()
	else:
		file_player.stop()
		trk = {}
		new_track()
		player.play()
		pb = player.get_stream_playback()


## Streamer mode was switched: leave the pack channel if it's no longer allowed.
func refresh_streamer() -> void:
	if is_pack() and not pack_ok():
		station = 0
		if on:
			_start_current()
		else:
			trk = {}
	track_changed.emit()


## Slow down / speed up everything (the rave effect).
func set_pitch(v: float) -> void:
	pitch = v
	if fx_kind == "":
		player.pitch_scale = v
		file_player.pitch_scale = v


func set_gain(db: float) -> void:
	gain_db = db
	player.volume_db = db
	file_player.volume_db = db


# ---------- tracks ----------
func make_track(si: int, seed: int) -> Dictionary:
	var S: Dictionary = STATIONS[si]
	var r = RandomNumberGenerator.new()
	r.seed = seed * 7919 + si * 104729
	var pk = func(a): return a[r.randi() % a.size()]
	var T = {"S": S, "bpm": S.bpm[0] + r.randf() * (S.bpm[1] - S.bpm[0]), "root": 33 + r.randi() % 12,
		"name": "%s - %s %s" % [pk.call(ART), pk.call(W1), pk.call(W2)], "prog": [0, pk.call([3, 5, 4]), pk.call([5, 2, 6]), pk.call([4, 3, 1])],
		"bass": [], "lead": [], "ghost": [], "hatv": []}
	for i in 16:
		var n = -1
		match S.bass:
			"8": n = 0 if i % 2 == 0 else -1
			"funk": n = [0, -1, -1, 7, -1, -1, 0, 12, -1, 10, -1, 0, -1, -1, 7, -1][i]
			"dub": n = [0, -1, -1, -1, -1, -1, 7, -1, 5, -1, -1, -1, 3, -1, -1, -1][i]
			"oct": n = (0 if i % 4 == 0 else 12) if i % 2 == 0 else -1
			"drive": n = 0 if i % 2 == 0 else (7 if r.randf() < 0.3 else -1)
			"808": n = 0 if i in [0, 3, 10] else -1
			"drone": n = 0 if i == 0 else -1
		if n >= 0 and r.randf() < 0.18 and S.bass != "drone":
			n = pk.call([0, 7, 12, 10, 5])
		T.bass.append(n)
	for i in 16:
		var n = null
		match S.lead:
			"arp": n = [0, 2, 4, 7][i % 4] + (7 if i >= 8 and r.randf() < 0.5 else 0)
			"stab": n = "c" if i in [2, 6, 10, 13] or r.randf() < 0.08 else null
			"skank": n = "c" if i % 4 == 2 else null
			"riff": n = pk.call([0, 1, 2, 4, 7]) if r.randf() < 0.55 else null
			"sparse": n = pk.call([4, 5, 7, 9, 11]) if r.randf() < 0.22 else null
			"bells": n = pk.call([7, 9, 11, 14, 16]) if r.randf() < 0.25 else null
		T.lead.append(n)
	for i in 16:
		T.ghost.append(r.randf() < 0.12)
		T.hatv.append(0.5 + r.randf() * 0.5)
	return T


func deg(i: int) -> int:
	var sc: Array = trk.S.sc
	var o = floori(float(i) / sc.size())
	return sc[posmod(i, sc.size())] + 12 * o


func new_track() -> void:
	if is_pack():
		_pack_next()
		return
	nseed = randi()
	bar = 0
	trk = make_track(station, nseed)
	track_changed.emit()


func set_on(v: bool) -> void:
	on = v
	if on:
		if is_pack() and not pack_ok():
			station = 0
		if is_pack():
			_start_current()
		else:
			if trk.is_empty() or trk.S.get("pack", false):
				trk = {}
				new_track()
			player.play()
			pb = player.get_stream_playback()
	else:
		player.stop()
		file_player.stop()
		voices.clear()
	track_changed.emit()


func tune(d: int, n: int) -> void:
	station = posmod(station + d, maxi(1, n))
	if is_pack() and not pack_ok():
		station = 0
	if on:
		_start_current()
	else:
		voices.clear()
		step = 0
		to_next = 0
		trk = {}
		if not is_pack():
			new_track()


# ---------- synth ----------
func midi(n: float) -> float:
	return 440.0 * pow(2.0, (n - 69.0) / 12.0)


func add_voice(kind: String, f: float, dur: float, vol: float, wave := "sine", cut := 4000.0, delay := 0.0) -> void:
	if mute.has(part):
		return
	if note_log != null and delay == 0.0:
		var n = 36 if kind == "kick" else 38 if kind == "snare" else 42 if kind == "hat" else int(roundf(69.0 + 12.0 * log(f / 440.0) / log(2.0)))
		note_log.append([clock, n, dur, part, vol])
	if kind == "tone":
		vol *= float(trk.S.get("vol", 1.0))
	voices.append({"k": kind, "f": f, "dur": dur, "v": vol, "w": wave, "a": clampf(cut / SR * 6.28, 0.01, 1.0), "age": -delay, "ph": 0.0, "lp": 0.0, "lp2": 0.0})
	if kind == "tone" and trk.S.get("echo", false) and dur < 1.0 and delay == 0.0:
		add_voice("tone", f, dur, vol * 0.35 / float(trk.S.get("vol", 1.0)), wave, cut, 60.0 / trk.bpm * 0.75)


func on_step() -> void:
	var T = trk
	var S = T.S
	var s = step % 16
	if s == 0 and step > 0:
		bar += 1
		if bar >= RADIO_BARS and song_bars == 0:
			new_track()
			T = trk
			S = T.S
	# soundtrack export: a held track with a simple intro and outro
	var intro = song_bars > 0 and bar < 4
	var outro = song_bars > 0 and bar >= song_bars - 4
	var sb = bar % 32 if song_bars > 0 else bar
	var sp = 60.0 / T.bpm / 4.0
	var ch = T.prog[(sb >> 1) % 4]
	var root = T.root + deg(ch)
	var drop = ((sb >> 3) % 4 == 2 and S.kick.size() > 0) or intro or (song_bars > 0 and bar >= song_bars - 2)
	if dj_mode:
		# a DJ edit: 4 bars of drums to mix in on, the full song, 4 bars to mix out over
		intro = bar < 4
		outro = bar >= song_bars - 4
		drop = bar >= song_bars
	part = "drums"
	if S.kick.has(s) and not drop:
		add_voice("kick", 0, 0.3, 0.5 if S.bass == "808" else 0.42)
	if S.snare.has(s) and not drop:
		add_voice("snare", 0, 0.12, 0.3, "", 2500.0 if S.d == "lunar dub" else 1800.0)
	if T.ghost[s] and S.snare.size() > 0:
		add_voice("snare", 0, 0.05, 0.1, "", 2000.0)
	var hv = T.hatv[s] * 0.06
	match S.hat:
		"8":
			if s % 2 == 0: add_voice("hat", 0, 0.04, hv)
		"16": add_voice("hat", 0, 0.03, hv * 0.8)
		"off":
			if s % 4 == 2: add_voice("hat", 0, 0.06, hv)
		"open":
			if s % 4 == 2: add_voice("hat", 0, 0.16, hv * 1.2)
	var b = T.bass[s]
	part = "bass"
	if song_bars > 0 and bar >= song_bars:
		b = -1
	if dj_mode and (bar < 4 or bar >= song_bars - 2):
		b = -1
	if b >= 0:
		var d = sp * 6 if S.bass == "808" else sp * 16 if S.bass == "drone" else sp * 3 if S.bass == "dub" else sp * 1.6
		add_voice("tone", midi(root + b), d, 0.22 if S.bass == "808" else 0.08 if S.bass == "drone" else 0.11, S.bw, 900.0 if S.bw == "saw" else 2000.0)
	var L = T.lead[s]
	part = "lead"
	if L != null and sb % 8 < 7 and not intro and not outro:
		if L is String:
			for iv in [0, 2, 4]:
				add_voice("tone", midi(T.root + 24 + deg(ch + iv)), sp * (0.7 if S.lead == "skank" else 1.2), 0.022, S.lw, 2600)
		else:
			add_voice("tone", midi(T.root + 24 + deg(ch + L)), sp * 8 if S.lead == "bells" else sp * 1.5, 0.04 if S.lead == "bells" else 0.025, S.lw, 3000)
	part = "pad"
	if S.get("pad", false) and s == 0 and sb % 2 == 0 and not (song_bars > 0 and bar >= song_bars) and not (dj_mode and (intro or outro)):
		for iv in [0, 2, 4]:
			add_voice("tone", midi(T.root + 12 + deg(ch + iv)), sp * 30, 0.018, "triangle", 1500)
	step += 1


func render(frames: int) -> PackedVector2Array:
	var out = PackedVector2Array()
	out.resize(frames)
	var dt = 1.0 / SR
	var rk = 22050.0 / SR  # keeps the drum filters sounding the same at any sample rate
	for i in frames:
		if to_next <= 0:
			on_step()
			to_next += SR * 60.0 / trk.bpm / 4.0
		to_next -= 1
		clock += dt
		var sum = 0.0
		for v in voices:
			v.age += dt
			if v.age < 0:
				continue
			var x = 0.0
			match v.k:
				"kick":
					var f = 42.0 + 108.0 * exp(-v.age / 0.04)
					v.ph += f * dt
					x = sin(v.ph * TAU) * exp(-v.age / 0.08)
				"snare":
					var n = randf() * 2.0 - 1.0
					v.lp += (n - v.lp) * v.a
					v.lp2 += (v.lp - v.lp2) * 0.25 * rk
					x = (v.lp - v.lp2) * 2.5 * exp(-v.age / (v.dur * 0.4))
				"hat":
					var n2 = randf() * 2.0 - 1.0
					v.lp += (n2 - v.lp) * 0.6 * rk
					x = (n2 - v.lp) * exp(-v.age / (v.dur * 0.4))
				_:
					v.ph = fmod(v.ph + v.f * dt, 1.0)
					var p = v.ph
					var w = 0.0
					match v.w:
						"square": w = 1.0 if p < 0.5 else -1.0
						"saw": w = p * 2.0 - 1.0
						"triangle": w = 1.0 - 4.0 * absf(p - 0.5)
						_: w = sin(p * TAU)
					v.lp += (w - v.lp) * v.a
					var env = minf(1.0, v.age / 0.008) * exp(-v.age / (v.dur * 0.35))
					x = v.lp * env
			sum += x * v.v
		var o = clampf(sum * 0.9, -1.0, 1.0)
		out[i] = Vector2(o, o)
		if i % 512 == 0:
			voices = voices.filter(func(v): return v.age < v.dur * 1.6 + 0.05)
	return out


func _process(dt: float) -> void:
	_fx_tick(dt)
	if not on or pb == null:
		return
	var n = pb.get_frames_available()
	if n > 0:
		pb.push_buffer(render(n))


## Renders a full song: one held track of `bars` bars (with intro and outro) at 44.1 kHz.
## mute_parts leaves parts out (for stems); log_notes records the notes for MIDI export.
func render_song(si: int, seed: int, bars: int, path: String, mute_parts := [], log_notes := false) -> Dictionary:
	var live_sr = SR
	SR = 44100.0
	song_bars = bars
	mute = {}
	for m in mute_parts:
		mute[m] = true
	note_log = [] if log_notes else null
	clock = 0.0
	var tr = make_track(si, seed)
	var secs = bars * 240.0 / tr.bpm + 2.5
	var r = render_wav(si, seed, secs, path)
	r.notes = note_log
	r.bpm = tr.bpm
	SR = live_sr
	song_bars = 0
	mute = {}
	note_log = null
	return r


## Renders seconds of a station to a WAV file (used for testing).
func render_wav(si: int, seed: int, secs: float, path: String) -> Dictionary:
	station = si
	trk = make_track(si, seed)
	voices.clear(); step = 0; bar = 0; to_next = 0
	var t0 = Time.get_ticks_msec()
	var buf = render(int(SR * secs))
	var ms = Time.get_ticks_msec() - t0
	var data = PackedByteArray()
	data.resize(buf.size() * 2)
	var pk = 0.0
	for i in buf.size():
		pk = maxf(pk, absf(buf[i].x))
		data.encode_s16(i * 2, int(buf[i].x * 32767))
	var w = AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = int(SR)
	w.data = data
	w.save_to_wav(path)
	return {"name": trk.name, "ms": ms, "peak": pk}
