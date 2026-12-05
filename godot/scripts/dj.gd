extends RefCounted
## The DJ booth at the club. At night you can play a short set: two decks, a crossfader,
## tempo, nudge and bass-kill controls. Every transition between songs is scored on tempo
## match, beat phase, starting on the bar, timing and bass clashes. Each night's set earns
## DJ XP towards the next DJ rank, a fee and some rep. One set a night.

const MusicScript := preload("res://scripts/music.gd")
const RANKS := [[0, "Bedroom DJ"], [180, "Warm-up DJ"], [540, "Club Resident"], [1200, "Headliner"],
	[2250, "Festival Act"], [3900, "Superstar DJ"], [6300, "Legend of De Wallen"]]
const SONG_BARS := 16
const GRADES := [[90, "PERFECT", "#c6ff4f"], [75, "SMOOTH", "#4ff3ff"], [55, "DECENT", "#ffd27a"], [35, "ROUGH", "#ffb24f"], [0, "TRAINWRECK", "#ff4a5a"]]
## Beat grid of the synthwave pack (made offline by tools/beatgrid.py): BPM and first downbeat per file.
const PACK_BEATS := "res://data/pack_beats.json"
## The 3-band EQ: which bands of the 6-band EQ each knob moves (32/100 Hz, 320 Hz/1 kHz, 3.2/10 kHz).
const EQ_BANDS := [[0, 1], [2, 3], [4, 5]]
static var _beats = null


static func pack_beats() -> Dictionary:
	if _beats == null:
		_beats = {}
		var f = FileAccess.open(PACK_BEATS, FileAccess.READ)
		if f:
			var d = JSON.parse_string(f.get_as_text())
			if d is Dictionary:
				_beats = d
	return _beats


## Each deck plays through its own bus with a 6-band EQ, sent to the music bus.
static func eq_bus(i: int) -> String:
	var n = "DJ A" if i == 0 else "DJ B"
	if AudioServer.get_bus_index(n) == -1:
		AudioServer.add_bus()
		var bi = AudioServer.bus_count - 1
		AudioServer.set_bus_name(bi, n)
		AudioServer.set_bus_send(bi, "Music" if AudioServer.get_bus_index("Music") != -1 else "Master")
		AudioServer.add_bus_effect(bi, AudioEffectEQ6.new())
	return n


## Knob value (-1 kill .. 0 flat .. +1 boost) to decibels.
static func eq_db(k: float) -> float:
	return k * 6.0 if k >= 0.0 else -42.0 * pow(-k, 1.4)


static func dj() -> Dictionary:
	if not Game.s.has("dj") or typeof(Game.s.dj) != TYPE_DICTIONARY:
		Game.s.dj = {"xp": 0, "nights": 0, "best": 0, "last": -1}
	return Game.s.dj


static func rank_i(xp := -1) -> int:
	var x = int(dj().xp) if xp < 0 else xp
	var r = 0
	for i in RANKS.size():
		if x >= RANKS[i][0]:
			r = i
	return r


static func rank_name(i := -1) -> String:
	return RANKS[rank_i() if i < 0 else i][1]


static func grade(score: float) -> Array:
	for g in GRADES:
		if score >= g[0]:
			return g
	return GRADES[-1]


static func is_night() -> bool:
	var f = Game.dayf()
	return f > 0.66 or f < 0.12


static func tonight() -> int:
	return int(Game.s.m) * Game.DAYS + Game.day_i()


## How hard tonight's set is, from your DJ rank.
static func level() -> Dictionary:
	var r = rank_i()
	return {"r": r, "trans": 2 + mini(r, 4), "spread": 3.0 + r * 2.0,
		"tol_t": maxf(1.4, 3.0 - r * 0.25), "tol_p": maxf(0.14, 0.25 - r * 0.018), "mix": r >= 2, "wild": r >= 4}


## Tonight's songs: [station, seed, bpm] for each generated one, ["pack", path, bpm, t0] for a
## song from the synthwave pack. With the pack crate, about half the set comes from the pack,
## picked so each tempo can be reached from the last one.
static func playlist(L: Dictionary, use_pack := false) -> Array:
	if use_pack:
		return _pack_playlist(L)
	var pools = [[0], [1], [3]]
	if L.mix:
		pools = [[0, 1], [1, 3], [0, 3]]
	if L.wild:
		pools = [[0, 1, 3]]
	var pool: Array = pools.pick_random()
	var out = []
	var bpm = 0.0
	for i in int(L.trans) + 1:
		var si: int = pool.pick_random()
		var S = Music.STATIONS[si]
		var lo = float(S.bpm[0]) - 4.0
		var hi = float(S.bpm[1]) + 4.0
		var nb = randf_range(lo, hi)
		if i > 0:
			nb = clampf(bpm + randf_range(-L.spread, L.spread), lo, hi)
			if absf(nb - bpm) < 1.5:
				nb = bpm + (1.5 + randf() * 2.0) * (1.0 if randf() < 0.5 else -1.0)
		bpm = snappedf(nb, 0.1)
		out.append([si, randi(), bpm])
	return out


static func _pack_playlist(L: Dictionary) -> Array:
	var files = Music.pack_files.duplicate()
	files.shuffle()
	var grid = pack_beats()
	var out = []
	var bpm = 0.0
	for i in int(L.trans) + 1:
		var pick = ""
		if i % 2 == 0 or randf() < 0.3:
			for f in files:
				var g = grid.get(String(f).get_file(), {})
				var fb = float(g.get("bpm", Music.file_info(f).bpm))
				if i == 0 or absf(fb - bpm) <= minf(bpm * 0.12, 4.0 + L.spread * 1.5):
					pick = f
					break
		if pick != "":
			files.erase(pick)
			var g2 = grid.get(String(pick).get_file(), {})
			bpm = float(g2.get("bpm", Music.file_info(pick).bpm))
			out.append(["pack", pick, bpm, float(g2.get("t0", 0.0))])
			continue
		# a generated record from a station that can reach the tempo
		var ok = []
		for si in Music.STATIONS.size():
			var S = Music.STATIONS[si]
			if i == 0 or (float(S.bpm[0]) - 4.0 <= bpm * 1.1 and float(S.bpm[1]) + 4.0 >= bpm * 0.9):
				ok.append(si)
		if ok.is_empty():
			ok = [0]
		var si2: int = ok.pick_random()
		var S2 = Music.STATIONS[si2]
		var lo = float(S2.bpm[0]) - 4.0
		var hi = float(S2.bpm[1]) + 4.0
		var nb = randf_range(lo, hi) if i == 0 else clampf(bpm + randf_range(-L.spread, L.spread), lo, hi)
		if i > 0 and absf(nb - bpm) < 1.5:
			nb = bpm + (1.5 + randf() * 2.0) * (1.0 if randf() < 0.5 else -1.0)
		bpm = snappedf(nb, 0.1)
		out.append([si2, randi(), bpm])
	return out


## Click the booth: explains the set and starts it (only at night, once a night).
static func open(m) -> void:
	var D = dj()
	var r = rank_i()
	var nxt = RANKS[r + 1] if r + 1 < RANKS.size() else null
	var club = String(Game.s.club.name)
	m.popup(Settings.T("DJ booth · %s") % club, func(v):
		v.add_child(m.label(Settings.T("DJ rank: %s · %d XP%s · %d sets played") % [Settings.T(rank_name()), int(D.xp),
			(Settings.T(" (next: %s at %d)") % [Settings.T(nxt[1]), nxt[0]]) if nxt != null else "", int(D.nights)], 16, Color("#ff4fd8")))
		if not is_night():
			v.add_child(m.label("The decks are under a dust cover. The booth opens when the club does: come back after dark.", 16))
			v.add_child(m.btn("Leave", m.close_popup))
			return
		if int(D.last) == tonight():
			v.add_child(m.label("You've already played tonight. The resident takes the decks back. Come back tomorrow night.", 16))
			v.add_child(m.btn("Leave", m.close_popup))
			return
		var L = level()
		v.add_child(m.label(Settings.T("Tonight: %d songs, so %d transitions. The crowd judges every one.") % [int(L.trans) + 1, int(L.trans)], 16))
		var how = m.label("How to mix: the next song waits on the other deck. Match its tempo to the song that's playing (W/S or the tempo buttons), start it on the first beat of a bar (Space, watch the big light), nudge it into line with the beat (arrow keys), then slide the crossfader across (A/D). Kill one bassline (B) while both play so the basses don't clash. Don't let the music stop. Scratch the live record (drag its platter, or Z/X) on the beat to lift the crowd.", 14, Color("#93a8cc"))
		how.custom_minimum_size = Vector2(900, 0)
		v.add_child(how)
		if Input.get_connected_joypads().size() > 0:
			var pad = m.label("Controller: A play · d-pad left/right nudge, up/down tempo · right stick tempo · left stick or triggers crossfader · X kill the cued bass · Y kill the live bass · LB/RB scratch · B leave", 14, Color("#93a8cc"))
			pad.custom_minimum_size = Vector2(900, 0)
			v.add_child(pad)
		_crate_toggle(m, v)
		var row = HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		row.add_child(m.btn("Start the set", func(): _start(m, L)))
		row.add_child(m.btn("Not now", m.close_popup))
		v.add_child(row))


## With the synthwave pack installed (and streamer mode off), you can bring its records along.
static func _crate_toggle(m, v: VBoxContainer) -> void:
	if not Music.pack_ok():
		return
	var D = dj()
	if not D.has("pack"):
		D.pack = true
	var cb = CheckBox.new()
	cb.text = Settings.T("Bring the Neon Nights crate (songs from the synthwave pack in your set)")
	cb.button_pressed = bool(D.pack)
	cb.toggled.connect(func(on): dj().pack = on)
	v.add_child(cb)


static func _start(m, L: Dictionary, venue := "") -> void:
	dj().last = tonight()
	var songs = playlist(L, Music.pack_ok() and bool(dj().get("pack", true)))
	var where = venue if venue != "" else String(Game.s.club.name)
	m.popup(Settings.T("DJ booth · %s · %s") % [where, Settings.T(rank_name())], func(v):
		var b = Booth.new()
		b.host = load("res://scripts/dj.gd")
		b.m = m
		b.lv = L
		b.songs = songs
		b.custom_minimum_size = Vector2(1160, 360)
		v.add_child(b)
		b.build_controls(v))


## The set is over: XP, fee, rep and maybe a new rank.
static func finish(m, results: Array, energy: float) -> void:
	var D = dj()
	var n = results.size()
	var tot = 0.0
	var xp = 0
	for r in results:
		tot += float(r.score)
		xp += maxi(0, int(r.score) - 35)
	var avg = tot / maxf(1.0, float(n))
	var before = rank_i()
	D.xp = int(D.xp) + xp
	D.nights = int(D.nights) + 1
	D.best = maxi(int(D.best), roundi(avg))
	var after = rank_i()
	var fee = roundf((30.0 + 45.0 * before) * Game.K() * avg / 100.0)
	Game.s.cash += fee
	var rep = (avg - 50.0) / 25.0 * (1.0 + before * 0.15)
	Game.s.rep = clampf(Game.s.rep + rep, 0.0, 100.0)
	if Game.s.club.owned:
		Game.s.club.rep = clampf(float(Game.s.club.rep) + (avg - 50.0) / 10.0, 0.0, 100.0)
	if after > before:
		Game.s.rep = minf(100.0, Game.s.rep + 2.0)
		Sfx.play("achievement", -4)
	# your own set at a Loods 7 rave: the warehouse crowd remembers it, good or bad
	var rave_rep = 0.0
	if bool(D.get("rave", false)):
		D.rave = false
		rave_rep = (avg - 50.0) / 12.0
		Game.s.rep = clampf(Game.s.rep + rave_rep, 0.0, 100.0)
	m.popup("Set over", func(v):
		var g = grade(avg)
		v.add_child(m.label(Settings.T("Average transition: %d · %s") % [roundi(avg), Settings.T(g[1])], 20, Color(g[2])))
		for i in n:
			var r = results[i]
			var gg = grade(r.score)
			v.add_child(m.label(Settings.T("Transition %d: %d %s · %s") % [i + 1, roundi(r.score), Settings.T(gg[1]), Settings.T(r.note)], 14, Color(gg[2])))
		if n == 0:
			v.add_child(m.label("You walked off before the first mix. The crowd boos the empty booth.", 15, Color("#ff8a8a")))
		v.add_child(m.label(Settings.T("Crowd energy at the end: %d%%") % roundi(energy * 100), 15, Color("#93a8cc")))
		v.add_child(m.label(Settings.T("+%d DJ XP · fee %s · rep %+.1f") % [xp, Game.money(fee), rep], 16, Color("#c6ff4f") if rep >= 0 else Color("#ff8a8a")))
		if after > before:
			v.add_child(m.label(Settings.T("NEW DJ RANK: %s! Bigger sets and trickier tempos from now on.") % Settings.T(rank_name(after)), 18, Color("#ff4fd8")))
		if rave_rep != 0.0:
			v.add_child(m.label(Settings.T("The warehouse crowd on your closing set: rep %+.1f") % rave_rep, 16, Color("#c6ff4f") if rave_rep >= 0 else Color("#ff8a8a")))
		v.add_child(m.btn("Done", m.close_popup)))


## Start a set somewhere other than the club (your own Loods 7 rave), skipping the booth intro.
static func play_at(m, venue: String) -> void:
	dj().rave = true
	_start(m, level(), venue)


## The decks, the mixer and the scoring.
class Booth extends Control:
	var m
	var host  # this script, for grade() and finish()
	var lv: Dictionary
	var songs: Array = []
	var next_song := 0
	var decks: Array = []
	var native := [0.0, 0.0]      # each deck's original tempo
	var playing := [false, false]
	var names := ["", ""]
	var live := 0                 # the deck on air; the other one is cued
	var xf := 0.0                 # crossfader: 0 = deck A, 1 = deck B
	var slider: HSlider
	var cur = null                # the transition in progress
	var results: Array = []
	var energy := 0.6
	var t := 0.0
	var silent := 0.0
	var flash := ""
	var flash_c := Color.WHITE
	var flash_t := 0.0
	var over := false
	var music_was := false
	var btns := {}
	# scratching the live record: drag its platter, or Z/X (LB/RB) to pull back and push on
	var scr_on := false
	var scr_deck := -1
	var scr_ang := [0.0, 0.0]     # extra platter turn from your hand
	var scr_last := 0.0           # last hand angle while dragging
	var scr_dir := 0              # -1 back, +1 forward
	var scr_t := 0.0              # key scratches hold their pitch this long
	var scr_hits := 0
	var scr_good := 0
	# songs from the synthwave pack play on a file player instead of the synth
	var pk := [false, false]
	var ogg: Array = []
	var t0 := [0.0, 0.0]          # where the first downbeat sits in the file (seconds)
	# 3-band EQ per deck: low, mid, high knobs from -1 (kill) to +1 (boost)
	var eq := [[0.0, 0.0, 0.0], [0.0, 0.0, 0.0]]
	var eq_fx: Array = []
	var eq_sl := {}

	func _ready() -> void:
		music_was = Music.on
		if Music.on:
			Music.set_on(false)
		for i in 2:
			var d = MusicScript.new()
			add_child(d)
			d.dj_mode = true
			d.song_bars = SONG_BARS
			decks.append(d)
			var bus = host.eq_bus(i)
			d.player.bus = bus
			var o = AudioStreamPlayer.new()
			o.bus = bus
			add_child(o)
			ogg.append(o)
			eq_fx.append(AudioServer.get_bus_effect(AudioServer.get_bus_index(bus), 0))
			for band in 3:
				_set_eq(i, band, 0.0)
		_load(0)
		_load(1)
		_play(0)
		live = 0

	func _exit_tree() -> void:
		for d in decks:
			d.on = false
			d.player.stop()
		for o in ogg:
			o.stop()
		if music_was:
			Music.set_on(true)

	func build_controls(v: VBoxContainer) -> void:
		for i in 2:
			var row = HBoxContainer.new()
			row.add_theme_constant_override("separation", 8)
			var tag = m.label("A" if i == 0 else "B", 18, Color("#4ff3ff") if i == 0 else Color("#ff4fd8"))
			row.add_child(tag)
			btns["play%d" % i] = m.btn("Play", _play.bind(i))
			row.add_child(btns["play%d" % i])
			row.add_child(m.btn("Tempo -", func(): _tempo(i, -0.5)))
			row.add_child(m.btn("Tempo +", func(): _tempo(i, 0.5)))
			row.add_child(m.btn("< Nudge", func(): _nudge(i, -1)))
			row.add_child(m.btn("Nudge >", func(): _nudge(i, 1)))
			btns["bass%d" % i] = m.btn("Bass: on", func(): _bass(i))
			row.add_child(btns["bass%d" % i])
			for band in 3:
				row.add_child(m.label(["LOW", "MID", "HI"][band], 13, Color("#93a8cc")))
				var k = HSlider.new()
				k.min_value = -1.0; k.max_value = 1.0; k.step = 0.01; k.value = 0.0
				k.custom_minimum_size = Vector2(62, 30)
				k.focus_mode = Control.FOCUS_NONE
				k.tooltip_text = Settings.T("EQ: left cuts, right boosts. Right-click resets.")
				k.value_changed.connect(func(x): _set_eq(i, band, x))
				k.gui_input.connect(func(e):
					if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_RIGHT:
						k.value = 0.0)
				eq_sl["%d_%d" % [i, band]] = k
				row.add_child(k)
			v.add_child(row)
		var xrow = HBoxContainer.new()
		xrow.add_theme_constant_override("separation", 10)
		xrow.add_child(m.label("A", 18, Color("#4ff3ff")))
		slider = HSlider.new()
		slider.min_value = 0.0; slider.max_value = 1.0; slider.step = 0.001
		slider.custom_minimum_size = Vector2(560, 34)
		slider.focus_mode = Control.FOCUS_NONE
		slider.value_changed.connect(func(x): xf = x)
		xrow.add_child(slider)
		xrow.add_child(m.label("B", 18, Color("#ff4fd8")))
		var gap = Control.new()
		gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		xrow.add_child(gap)
		xrow.add_child(m.btn("Leave the booth", func(): _end(true)))
		v.add_child(xrow)
		for b in v.find_children("*", "Button", true, false):
			b.focus_mode = Control.FOCUS_NONE

	# ---------- decks ----------
	func _load(i: int) -> void:
		var d = decks[i]
		playing[i] = false
		d.on = false
		d.player.stop()
		d.pb = null
		d.mute = {}
		ogg[i].stop()
		pk[i] = false
		for band in 3:
			_set_eq(i, band, 0.0)
		if next_song >= songs.size():
			names[i] = ""
			return
		var sg = songs[next_song]
		next_song += 1
		if typeof(sg[0]) == TYPE_STRING and sg[0] == "pack":
			var st = load(String(sg[1]))
			if st != null:
				if "loop" in st:
					st.loop = false
				pk[i] = true
				ogg[i].stream = st
				t0[i] = float(sg[3])
				native[i] = float(sg[2])
				d.trk = {"bpm": float(sg[2]), "name": Music.file_info(String(sg[1])).name, "pack": true}
				names[i] = String(d.trk.name)
				return
			sg = [0, randi(), float(sg[2])]  # the file is missing: fall back to a generated record
		d.station = int(sg[0])
		d.trk = d.make_track(int(sg[0]), int(sg[1]))
		d.trk.bpm = float(sg[2])
		native[i] = float(sg[2])
		names[i] = String(d.trk.name)
		d.voices.clear(); d.step = 0; d.bar = 0; d.to_next = 0

	func _play(i: int) -> void:
		if over or playing[i] or names[i] == "":
			return
		var d = decks[i]
		if pk[i]:
			ogg[i].pitch_scale = base_pitch(i)
			ogg[i].play(t0[i])
		else:
			d.on = true
			d.player.play()
			d.pb = d.player.get_stream_playback()
		playing[i] = true
		if i != live and playing[live]:
			# a transition starts: how close to the top of a bar did it come in?
			var a = pos_beats(live)
			var off = wrapf(a, -2.0, 2.0)
			cur = {"off": absf(off), "phrase": posmod(roundi(a / 4.0), 4) == 0, "left": SONG_BARS - a / 4.0,
				"ov": 0.0, "terr": 0.0, "perr": 0.0, "clash": 0.0, "dead": 0.0, "ran_out": false}

	func _tempo(i: int, d: float) -> void:
		if names[i] == "":
			return
		var k = decks[i]
		k.trk.bpm = clampf(float(k.trk.bpm) + d, native[i] * 0.84, native[i] * 1.16)

	func _nudge(i: int, d: int) -> void:
		var k = decks[i]
		if not playing[i]:
			return
		# -1 holds the record back a touch, +1 pushes it on
		if pk[i]:
			ogg[i].seek(maxf(0.0, ogg[i].get_playback_position() + d * 60.0 / native[i] / 4.0 * 0.3))
			return
		k.to_next -= d * step_len(i) * 0.3

	func _bass(i: int) -> void:
		var k = decks[i]
		if bass_off(i):
			k.mute.erase("bass")
			_set_eq(i, 0, 0.0)
		else:
			k.mute["bass"] = true
			_set_eq(i, 0, -1.0)
		_bass_label(i)

	func _bass_label(i: int) -> void:
		if btns.has("bass%d" % i):
			btns["bass%d" % i].text = "Bass: killed" if bass_off(i) else "Bass: on"

	## A deck's bass counts as gone when it's killed or the low knob is turned well down.
	func bass_off(i: int) -> bool:
		return decks[i].mute.has("bass") or float(eq[i][0]) <= -0.6

	func _set_eq(i: int, band: int, k: float) -> void:
		eq[i][band] = k
		if i < eq_fx.size() and eq_fx[i] != null:
			for b in host.EQ_BANDS[band]:
				eq_fx[i].set_band_gain_db(b, host.eq_db(k))
		var key = "%d_%d" % [i, band]
		if eq_sl.has(key) and absf(eq_sl[key].value - k) > 0.001:
			eq_sl[key].set_value_no_signal(k)
		if band == 0:
			if k > -0.6 and decks.size() > i:
				decks[i].mute.erase("bass")
			_bass_label(i)

	## The audio player a deck is heard through, and its playback speed for the tempo.
	func _pl(i: int) -> AudioStreamPlayer:
		return ogg[i] if pk[i] else decks[i].player

	func base_pitch(i: int) -> float:
		return float(decks[i].trk.bpm) / native[i] if pk[i] and native[i] > 0.0 else 1.0

	func bar_of(i: int) -> int:
		return int(pos_beats(i) / 4.0) if pk[i] else int(decks[i].bar)

	func step_len(i: int) -> float:
		var k = decks[i]
		return k.SR * 60.0 / maxf(40.0, float(k.trk.bpm)) / 4.0 if not k.trk.is_empty() else 1.0

	## How far behind the synth the speakers are, in 16th steps: what's still in the
	## audio buffer plus the output latency. Everything is judged on what you hear.
	func lag_steps(i: int) -> float:
		var k = decks[i]
		if k.pb == null:
			return 0.0
		var queued = float(k.player.stream.buffer_length) * k.SR - float(k.pb.get_frames_available())
		return (maxf(0.0, queued) + AudioServer.get_output_latency() * k.SR) / step_len(i)

	## How far into its song a deck is (as heard), in beats.
	func pos_beats(i: int) -> float:
		var k = decks[i]
		if not playing[i]:
			return 0.0
		if pk[i]:
			var pos = ogg[i].get_playback_position() + AudioServer.get_time_since_last_mix() - AudioServer.get_output_latency()
			return maxf(0.0, pos - t0[i]) * native[i] / 60.0
		return maxf(0.0, float(k.step) - float(k.to_next) / step_len(i) - lag_steps(i)) / 4.0

	func ended(i: int) -> bool:
		return playing[i] and pos_beats(i) / 4.0 >= SONG_BARS

	func gain(i: int) -> float:
		return cos(xf * PI / 2.0) if i == 0 else sin(xf * PI / 2.0)

	## Beat offset between the decks, in beats (-0.5 .. 0.5).
	func phase_diff() -> float:
		return wrapf(pos_beats(1 - live) - pos_beats(live), -0.5, 0.5)

	# ---------- scratching ----------
	func _platter(i: int) -> Vector2:
		return Vector2(100 + i * 600, 158)

	## Each change of direction is one scratch; on the beat (8ths) it lifts the crowd.
	func _scratch_dir(d: int) -> void:
		if d == scr_dir or d == 0:
			return
		scr_dir = d
		scr_hits += 1
		var pb = pos_beats(live) * 2.0
		var off = absf(pb - roundf(pb))
		Sfx.play("card", -14.0, 0.7 if d < 0 else 1.4)
		if off < 0.2:
			scr_good += 1
			energy = clampf(energy + 0.025, 0.0, 1.0)
			if scr_good % 4 == 0:
				flash = Settings.T("SCRATCH COMBO x%d") % scr_good
				flash_c = Color("#ffd24f")
				flash_t = 1.2
		else:
			energy = clampf(energy - 0.015, 0.0, 1.0)

	func _key_scratch(d: int) -> void:
		if over or not playing[live]:
			return
		_scratch_dir(d)
		scr_t = 0.14
		scr_ang[live] += d * 0.6

	func _gui_input(e: InputEvent) -> void:
		if over:
			return
		if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
			if e.pressed:
				for i in 2:
					if playing[i] and e.position.distance_to(_platter(i)) < 64:
						scr_on = true
						scr_deck = i
						scr_last = (e.position - _platter(i)).angle()
						accept_event()
			elif scr_on:
				scr_on = false
				_pl(scr_deck).pitch_scale = base_pitch(scr_deck)
				scr_dir = 0
				accept_event()
		elif e is InputEventMouseMotion and scr_on:
			var a = (e.position - _platter(scr_deck)).angle()
			var da = wrapf(a - scr_last, -PI, PI)
			scr_last = a
			scr_ang[scr_deck] += da
			if absf(da) > 0.02:
				if scr_deck == live:
					_scratch_dir(1 if da > 0 else -1)
				_pl(scr_deck).pitch_scale = clampf(base_pitch(scr_deck) * (1.0 + da * 6.0), 0.25, 2.4)
			accept_event()

	# ---------- the set ----------
	func _input(e: InputEvent) -> void:
		if over:
			return
		var inc = 1 - live
		var used = true
		if e is InputEventKey and e.pressed and not e.echo:
			match e.keycode:
				KEY_Z: _key_scratch(-1)
				KEY_X: _key_scratch(1)
				KEY_SPACE: _play(inc)
				KEY_LEFT: _nudge(inc, -1)
				KEY_RIGHT: _nudge(inc, 1)
				KEY_B: _bass(inc)
				KEY_V: _bass(live)
				_: used = false
		elif e is InputEventJoypadButton and e.pressed:
			# controller / Steam Deck: A play, X/Y bass kills, d-pad nudge (left/right) and tempo (up/down)
			match e.button_index:
				JOY_BUTTON_A: _play(inc)
				JOY_BUTTON_X: _bass(inc)
				JOY_BUTTON_Y: _bass(live)
				JOY_BUTTON_DPAD_LEFT: _nudge(inc, -1)
				JOY_BUTTON_DPAD_RIGHT: _nudge(inc, 1)
				JOY_BUTTON_DPAD_UP: _tempo(inc, 0.1)
				JOY_BUTTON_DPAD_DOWN: _tempo(inc, -0.1)
				JOY_BUTTON_LEFT_SHOULDER: _key_scratch(-1)
				JOY_BUTTON_RIGHT_SHOULDER: _key_scratch(1)
				_: used = false
		else:
			used = false
		if used:
			get_viewport().set_input_as_handled()

	## Controller analog input: left stick or triggers for the crossfader, right stick for tempo.
	func _pad_axes() -> Vector2:
		var x = 0.0
		var tp = 0.0
		for j in Input.get_connected_joypads():
			var lx = Input.get_joy_axis(j, JOY_AXIS_LEFT_X)
			if absf(lx) > 0.25:
				x += lx
			x += Input.get_joy_axis(j, JOY_AXIS_TRIGGER_RIGHT) - Input.get_joy_axis(j, JOY_AXIS_TRIGGER_LEFT)
			var ry = Input.get_joy_axis(j, JOY_AXIS_RIGHT_Y)
			if absf(ry) > 0.3:
				tp -= ry
		return Vector2(clampf(x, -1.0, 1.0), clampf(tp, -1.0, 1.0))

	func _process(dt: float) -> void:
		t += dt
		flash_t = maxf(0.0, flash_t - dt)
		queue_redraw()
		if over:
			return
		var inc = 1 - live
		if scr_t > 0.0:
			scr_t -= dt
			_pl(live).pitch_scale = base_pitch(live) * (0.35 if scr_dir < 0 else 1.9)
			if scr_t <= 0.0:
				_pl(live).pitch_scale = base_pitch(live)
				scr_dir = 0
		elif scr_on:
			# a held record with no movement just slows right down
			_pl(scr_deck).pitch_scale = move_toward(_pl(scr_deck).pitch_scale, 0.3 * base_pitch(scr_deck), dt * 4.0)
		for i in 2:
			# a pack record's speed follows its tempo, like a turntable's pitch fader
			if pk[i] and playing[i] and not (scr_on and scr_deck == i) and not (scr_t > 0.0 and i == live):
				ogg[i].pitch_scale = base_pitch(i)
		var pad = _pad_axes()
		var dx = clampf((1.0 if Input.is_key_pressed(KEY_D) else 0.0) - (1.0 if Input.is_key_pressed(KEY_A) else 0.0) + pad.x, -1.0, 1.0)
		if dx != 0.0 and slider:
			slider.value = clampf(xf + dx * dt * 0.8, 0.0, 1.0)
		var dtp = clampf((1.0 if Input.is_key_pressed(KEY_W) else 0.0) - (1.0 if Input.is_key_pressed(KEY_S) else 0.0) + pad.y, -1.0, 1.0)
		if dtp != 0.0:
			_tempo(inc, dtp * dt * (6.0 if Input.is_key_pressed(KEY_SHIFT) else 1.5))
		for i in 2:
			var fade = clampf(SONG_BARS - pos_beats(i) / 4.0, 0.0, 1.0) if pk[i] and playing[i] else 1.0
			_pl(i).volume_db = linear_to_db(maxf(gain(i) * fade, 0.0005)) - (5.0 if pk[i] else 2.0)
		var l_end = ended(live)
		var aud = (gain(live) if playing[live] and not l_end else 0.0) + (gain(inc) if playing[inc] and not ended(inc) else 0.0)
		if aud < 0.2:
			silent += dt
			energy = maxf(0.0, energy - dt * 0.12)
			if cur != null:
				cur.dead += dt
		else:
			silent = 0.0
		if cur != null:
			var gl = gain(live)
			var gi = gain(inc)
			if gl > 0.12 and gi > 0.12 and not l_end:
				cur.ov += dt
				cur.terr += absf(float(decks[live].trk.bpm) - float(decks[inc].trk.bpm)) * dt
				cur.perr += absf(phase_diff()) * dt
				var bl = not bass_off(live) and bar_of(live) < SONG_BARS - 2
				var bi = not bass_off(inc) and bar_of(inc) >= 4
				if bl and bi and gl > 0.45 and gi > 0.45:
					cur.clash += dt
			var at_inc = absf(xf - float(inc)) < 0.03
			if l_end or (at_inc and bar_of(inc) >= 1):
				if l_end and absf(xf - float(inc)) > 0.5:
					cur.ran_out = true
					slider.value = float(inc)
				_score()
		elif l_end:
			if names[inc] == "":
				_end(false)  # that was the last song: the set is over
			elif silent > 1.2:
				# the music stopped and nothing was cued: a trainwreck, then the next song slams in
				_play(inc)
				slider.value = float(inc)
				cur = {"off": 2.0, "phrase": false, "left": 0.0, "ov": 0.0, "terr": 0.0, "perr": 0.0, "clash": 0.0, "dead": 9.0, "ran_out": true}
				_score()

	func _score() -> void:
		var c = cur
		var inc = 1 - live
		var ov = maxf(c.ov, 0.001)
		var beat = 60.0 / maxf(60.0, float(decks[inc].trk.bpm))
		var s_t = clampf(1.0 - (c.terr / ov) / float(lv.tol_t), 0.0, 1.0) if c.ov > 0.0 else 0.0
		var s_p = clampf(1.0 - (c.perr / ov) / float(lv.tol_p), 0.0, 1.0) if c.ov > 0.0 else 0.0
		var s_ph = clampf(1.0 - c.off / 1.0, 0.0, 1.0) * (1.0 if c.phrase else 0.8)
		var left = float(c.left)
		var s_tm = 1.0 if left >= 3.0 and left <= 9.0 else clampf(left / 3.0, 0.0, 1.0) if left < 3.0 else clampf(1.0 - (left - 9.0) / 6.0, 0.0, 1.0)
		var s_sm = clampf(1.0 - c.clash / ov * 0.9, 0.0, 1.0) * (1.0 if c.ov >= beat * 8.0 else 0.6)
		var sc = 100.0 * (0.28 * s_t + 0.28 * s_p + 0.16 * s_ph + 0.12 * s_tm + 0.16 * s_sm)
		sc -= minf(40.0, c.dead * 12.0)
		if c.ran_out:
			sc -= 15.0
		sc = clampf(sc, 0.0, 100.0)
		# the one thing that hurt most, for the result line
		var worst = [[s_t, "tempos didn't match"], [s_p, "beats drifted apart"], [s_ph, "came in off the bar"], [s_tm, "mixed in too early" if left > 9.0 else "mixed in too late"], [s_sm, "basslines clashed" if c.clash > 0.5 else "mix was too short"]]
		worst.sort_custom(func(a, b): return a[0] < b[0])
		var note = "clean mix" if worst[0][0] > 0.85 or sc >= 88.0 else worst[0][1]
		if c.dead > 1.0:
			note = "the music stopped"
		elif c.ran_out:
			note = "the song ran out before you faded"
		results.append({"score": sc, "note": note})
		energy = clampf(energy + (sc - 55.0) / 120.0, 0.0, 1.0)
		var g = host.grade(sc)
		flash = "%s  %d" % [Settings.T(g[1]), roundi(sc)]
		flash_c = Color(g[2])
		flash_t = 2.5
		Sfx.play("coin" if sc >= 55 else "error", -6)
		# hand over: the old deck stops and loads the next song
		var old = live
		live = inc
		cur = null
		_load(old)

	func _end(early: bool) -> void:
		if over:
			return
		over = true
		for d in decks:
			d.on = false
			d.player.stop()
		for o in ogg:
			o.stop()
		var res = results.duplicate()
		var en = energy
		var mm = m
		if early and names[1 - live] != "":
			res.append({"score": 0.0, "note": "walked off mid-set"})
		mm.close_popup()
		host.finish(mm, res, en)

	# ---------- drawing ----------
	func _draw() -> void:
		var f = ThemeDB.fallback_font
		draw_rect(Rect2(Vector2.ZERO, size), Color("#07080f"))
		for i in 2:
			_deck(i, Rect2(10 + i * 600, 8, 540, 250), f)
		# phase meter between the decks: where the cued deck's beat sits against the live one
		var cx = size.x / 2.0
		var inc = 1 - live
		var pd = phase_diff() if playing[inc] and playing[live] else 0.0
		draw_rect(Rect2(cx - 20, 30, 40, 200), Color("#10142a"))
		draw_line(Vector2(cx - 20, 130), Vector2(cx + 20, 130), Color("#c6ff4f", 0.6), 2)
		var py = 130.0 + pd * 190.0
		var pc = Color("#c6ff4f") if absf(pd) < 0.05 else Color("#ffd27a") if absf(pd) < 0.15 else Color("#ff4a5a")
		if playing[inc] and playing[live]:
			draw_rect(Rect2(cx - 16, py - 4, 32, 8), pc)
		draw_string(f, Vector2(cx - 30, 24), Settings.T("PHASE"), HORIZONTAL_ALIGNMENT_CENTER, 60, 13, Color("#93a8cc"))
		var tdiff = float(decks[inc].trk.bpm) - float(decks[live].trk.bpm) if names[inc] != "" and names[live] != "" else 0.0
		draw_string(f, Vector2(cx - 40, 250), "%+.1f" % tdiff, HORIZONTAL_ALIGNMENT_CENTER, 80, 16, Color("#c6ff4f") if absf(tdiff) < 0.3 else Color("#ffd27a"))
		draw_string(f, Vector2(cx - 40, 266), Settings.T("BPM GAP"), HORIZONTAL_ALIGNMENT_CENTER, 80, 11, Color("#93a8cc"))
		# crowd energy and the results so far
		draw_string(f, Vector2(14, 290), Settings.T("CROWD"), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#93a8cc"))
		draw_rect(Rect2(80, 279, 300, 12), Color("#1a1d30"))
		var ec = Color("#ff4a5a").lerp(Color("#c6ff4f"), energy)
		draw_rect(Rect2(80, 279, 300 * energy, 12), ec)
		var n_total = songs.size() - 1
		draw_string(f, Vector2(400, 290), Settings.T("Mix %d of %d") % [mini(results.size() + 1, n_total), n_total], HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#93a8cc"))
		for k in results.size():
			var g = host.grade(results[k].score)
			draw_rect(Rect2(520 + k * 26, 279, 20, 12), Color(g[2]))
		if scr_hits > 0:
			draw_string(f, Vector2(820, 290), Settings.T("SCRATCHES %d · ON THE BEAT %d") % [scr_hits, scr_good], HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#ffd24f"))
		draw_string(f, Vector2(14, 318), _hint(), HORIZONTAL_ALIGNMENT_LEFT, size.x - 28, 15, Color("#ffd1f4"))
		var keys = Settings.T("Controller: A play · d-pad left/right nudge, up/down tempo · right stick tempo · left stick or triggers crossfader · X kill the cued bass · Y kill the live bass · LB/RB scratch · B leave") if Input.get_connected_joypads().size() > 0 \
			else Settings.T("Keys: Space play · W/S tempo (Shift faster) · arrows nudge · A/D crossfader · B kill the cued bass · V kill the live bass · Z/X or drag the platter to scratch")
		draw_string(f, Vector2(14, 344), keys, HORIZONTAL_ALIGNMENT_LEFT, size.x - 28, 12, Color("#5a6a8a"))
		if flash_t > 0:
			var a = clampf(flash_t, 0.0, 1.0)
			draw_string(f, Vector2(0, 150), flash, HORIZONTAL_ALIGNMENT_CENTER, size.x, 40, Color(flash_c, a))

	func _hint() -> String:
		var inc = 1 - live
		if names[inc] == "":
			return Settings.T("Last song! Let it play out, or ride the crowd to the end.")
		if not playing[inc]:
			if absf(float(decks[inc].trk.bpm) - float(decks[live].trk.bpm)) > 0.3:
				return Settings.T("Match the cued song's tempo to the live one (W/S), then start it on the first beat of a bar.")
			return Settings.T("Tempo matched. Start the cued song on the 1: press Space as the big light flashes.")
		if absf(phase_diff()) > 0.06:
			return Settings.T("Nudge the cued deck until the PHASE bar sits on the green line.")
		if absf(xf - float(inc)) > 0.03:
			return Settings.T("Locked in. Kill a bassline (B), then slide the crossfader across (A/D).")
		return ""

	func _deck(i: int, r: Rect2, f: Font) -> void:
		var col = Color("#4ff3ff") if i == 0 else Color("#ff4fd8")
		var on_air = i == live
		draw_rect(r, Color("#0e1222"))
		draw_rect(r, col if on_air else Color(col, 0.35), false, 2.0)
		var k = decks[i]
		var tag = Settings.T("LIVE") if on_air else (Settings.T("CUED") if names[i] != "" and not playing[i] else (Settings.T("PLAYING") if playing[i] else Settings.T("EMPTY")))
		draw_string(f, r.position + Vector2(12, 24), ("DECK A  " if i == 0 else "DECK B  ") + tag, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, col)
		draw_string(f, r.position + Vector2(12, 48), names[i] if names[i] != "" else "-", HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 24, 15, Color.WHITE)
		if names[i] == "":
			return
		if pk[i]:
			draw_string(f, r.position + Vector2(12, 66), Settings.T("NEON NIGHTS CRATE"), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("#ff9ae8"))
		# EQ: three little meters under the platter (centre line = flat)
		for band in 3:
			var ex = r.position.x + 30 + band * 40
			var ey = r.position.y + 226
			var ev = float(eq[i][band])
			draw_rect(Rect2(ex, ey, 30, 6), Color("#1a1d30"))
			draw_rect(Rect2(ex + 15, ey, 15.0 * ev, 6) if ev >= 0 else Rect2(ex + 15 + 15.0 * ev, ey, -15.0 * ev, 6), Color("#c6ff4f") if ev > 0 else Color("#ff4a5a"))
			draw_string(f, Vector2(ex, ey + 18), ["LOW", "MID", "HI"][band], HORIZONTAL_ALIGNMENT_CENTER, 30, 10, Color("#5a6a8a"))
		var bpm = float(k.trk.bpm)
		draw_string(f, r.position + Vector2(r.size.x - 150, 24), "%.1f BPM" % bpm, HORIZONTAL_ALIGNMENT_RIGHT, 138, 18, Color("#c6ff4f") if absf(bpm - native[i]) < 0.05 else Color("#ffd27a"))
		# the platter: spins with the music
		var pc = r.position + Vector2(90, 150)
		draw_circle(pc, 62, Color("#05060a"))
		for ring in [56, 46, 36]:
			draw_arc(pc, ring, 0, TAU, 40, Color("#1a1d2a"), 1.0)
		var ang = pos_beats(i) * PI * 0.5 + scr_ang[i]
		draw_circle(pc, 16, col.darkened(0.3))
		draw_line(pc, pc + Vector2(cos(ang), sin(ang)) * 58, Color.WHITE, 2.0)
		if (scr_on and scr_deck == i) or (scr_t > 0.0 and i == live):
			# a hand on the record, and the squiggle of the scratch
			draw_circle(pc + Vector2(cos(ang), sin(ang)) * 44, 9, Color("#e8b88a"))
			for q in 3:
				draw_arc(pc, 66 + q * 5, ang - 0.5, ang + 0.5, 8, Color(col, 0.6 - q * 0.18), 2.0)
		if bass_off(i):
			draw_string(f, pc + Vector2(-50, 84), Settings.T("BASS KILLED"), HORIZONTAL_ALIGNMENT_CENTER, 100, 12, Color("#ff4a5a"))
		# beat lights: the big one is the first beat of the bar
		var pb = pos_beats(i)
		var beat_in_bar = posmod(int(floorf(pb)), 4) if playing[i] else -1
		for bi in 4:
			var lit = bi == beat_in_bar and fmod(pb, 1.0) < 0.5
			var bw = 40.0 if bi == 0 else 26.0
			var bx = r.position.x + 180 + bi * 52
			var bc = (Color("#ffffff") if bi == 0 else col) if lit else Color("#1a1d30")
			draw_rect(Rect2(bx, r.position.y + 76, bw, 26), bc)
		# song map: 16 bars, intro and outro marked, with the playhead
		var mx = r.position.x + 180
		var mw = r.size.x - 215
		var my = r.position.y + 130
		for b in SONG_BARS:
			var c = Color("#1f3550") if b < 4 else Color("#4a1f45") if b >= SONG_BARS - 4 else Color("#22263a")
			draw_rect(Rect2(mx + b * mw / SONG_BARS + 1, my, mw / SONG_BARS - 2, 34), c)
			if b % 4 == 0:
				draw_line(Vector2(mx + b * mw / SONG_BARS, my - 6), Vector2(mx + b * mw / SONG_BARS, my + 40), Color("#5a6a8a"), 1.0)
		draw_string(f, Vector2(mx, my + 56), Settings.T("INTRO"), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("#4f8fd0"))
		draw_string(f, Vector2(mx + mw - 60, my + 56), Settings.T("OUTRO"), HORIZONTAL_ALIGNMENT_RIGHT, 60, 11, Color("#d04fa0"))
		if playing[i]:
			var px = mx + clampf(pb / 4.0 / SONG_BARS, 0.0, 1.0) * mw
			draw_line(Vector2(px, my - 8), Vector2(px, my + 42), Color.WHITE, 2.0)
			var bars_left = maxf(0.0, SONG_BARS - pb / 4.0)
			draw_string(f, Vector2(mx, my + 82), Settings.T("%d bars left") % ceili(bars_left), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#ff4a5a") if bars_left < 3 else Color("#93a8cc"))
		# channel level
		var g = gain(i)
		draw_rect(Rect2(r.end.x - 22, r.position.y + 60, 10, 170), Color("#1a1d30"))
		draw_rect(Rect2(r.end.x - 22, r.position.y + 60 + 170 * (1.0 - g), 10, 170 * g), col)
