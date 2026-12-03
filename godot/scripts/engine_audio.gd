extends AudioStreamPlayer
## The running sound of whatever you're riding, synthesised live: the motorcycle's engine
## revving up and down with your speed, the houseboat's diesel putt-putt and churning water,
## and the skateboard's wheels rolling over the paving with a scuff each time you push off.
## Main sets kind ("moto", "boat", "skate" or "") and spd (0..1) every frame.

const SR := 22050.0

var kind := ""
var spd := 0.0
var rpm := 0.0        # smoothed engine speed 0..1
var load_ := 0.0      # extra growl while accelerating
var _last_spd := 0.0
var _ph := 0.0
var _ph2 := 0.0
var _lp := 0.0
var _lp2 := 0.0
var _hp := 0.0
var _clack := 0.0     # seconds until the next paving-seam click
var _click_env := 0.0
var _scuff := 0.0     # foot-push scuff envelope
var _gain := 0.0      # fades the whole thing in and out
var gen: AudioStreamGeneratorPlayback
var _sound := ""  # the last kind, kept while fading out


func _ready() -> void:
	var st = AudioStreamGenerator.new()
	st.mix_rate = SR
	st.buffer_length = 0.12
	stream = st
	volume_db = -8.0
	play()
	gen = get_stream_playback()


## The skater pushes off with a foot: a short sandpaper scuff.
func push() -> void:
	_scuff = 1.0


func _process(dt: float) -> void:
	if gen == null:
		return
	var v = float(Settings.d.get("sfx_vol", 0.8))
	volume_db = linear_to_db(maxf(v, 0.0001)) - 8.0
	var accel = (spd - _last_spd) / maxf(dt, 0.001)
	_last_spd = spd
	load_ = move_toward(load_, clampf(accel * 0.6, 0.0, 1.0), dt * 4.0)
	var target = 0.12 + spd * 0.8 + load_ * 0.25 if kind != "" else 0.0
	rpm = move_toward(rpm, target, dt * (2.2 if target > rpm else 1.1))
	var want = 1.0 if kind != "" else 0.0
	if kind != "":
		_sound = kind
	var n = gen.get_frames_available()
	if want == 0.0 and _gain == 0.0:
		var z = PackedVector2Array()
		z.resize(n)
		gen.push_buffer(z)
		return
	for i in n:
		_gain = move_toward(_gain, want, 1.0 / (SR * 0.25))
		var s = 0.0
		if _gain > 0.0:
			match _sound:
				"moto": s = _moto()
				"car": s = _car()
				"boat": s = _boat()
				"skate": s = _skate()
				_: s = 0.0
		s *= _gain
		gen.push_frame(Vector2(s, s))


func _noise() -> float:
	return randf() * 2.0 - 1.0


## Twin-cylinder bark: a sawtooth at firing frequency, an uneven half-rate thump, and exhaust hiss.
func _moto() -> float:
	var f = 34.0 + rpm * 125.0
	_ph = fposmod(_ph + f / SR, 1.0)
	_ph2 = fposmod(_ph2 + f * 0.5 / SR, 1.0)
	var saw = 1.0 - 2.0 * _ph
	var thump = 1.0 if _ph2 < 0.18 else 0.0
	_lp += (saw * 0.6 + thump * 0.5 - _lp) * (0.08 + rpm * 0.25)
	_lp2 += (_noise() - _lp2) * 0.3
	return clampf(_lp * (0.5 + load_ * 0.3) + _lp2 * (0.04 + rpm * 0.06), -1.0, 1.0) * 0.55


## A smooth V8-ish burble: lower firing rate than the bike, two cylinders' worth of thump per
## cycle and a softer exhaust.
func _car() -> float:
	var f = 24.0 + rpm * 85.0
	_ph = fposmod(_ph + f / SR, 1.0)
	_ph2 = fposmod(_ph2 + f * 0.25 / SR, 1.0)
	var saw = 1.0 - 2.0 * _ph
	var lope = 0.75 + 0.25 * sin(_ph2 * TAU)
	_lp += (saw * lope - _lp) * (0.05 + rpm * 0.12)
	_lp2 += (_noise() - _lp2) * 0.2
	return clampf(_lp * (0.7 + load_ * 0.3) + _lp2 * 0.03 * rpm, -1.0, 1.0) * 0.6


## Slow diesel putts (sharp pulses at low frequency) over churning water.
func _boat() -> float:
	var f = 9.0 + rpm * 22.0
	_ph = fposmod(_ph + f / SR, 1.0)
	var pulse = pow(maxf(0.0, sin(_ph * TAU)), 10.0)
	_lp += (pulse - _lp) * 0.05
	_lp2 += (_noise() - _lp2) * 0.04
	var water = _lp2 * (0.15 + spd * 0.5)
	return clampf(_lp * 1.6 + water, -1.0, 1.0) * 0.6


## Polyurethane wheels on paving: rumble that grows with speed, a click at each seam, and the
## scuff of a foot pushing off.
func _skate() -> float:
	_lp += (_noise() - _lp) * (0.05 + spd * 0.1)
	var s = _lp * spd * 0.9
	_clack -= 1.0 / SR
	if _clack <= 0.0 and spd > 0.08:
		_clack = 0.45 / maxf(spd, 0.2)
		_click_env = 1.0
	if _click_env > 0.0:
		_click_env = maxf(0.0, _click_env - 1.0 / (SR * 0.02))
		s += _noise() * _click_env * 0.35 * spd
	if _scuff > 0.0:
		_scuff = maxf(0.0, _scuff - 1.0 / (SR * 0.22))
		var nn = _noise()
		_hp += (nn - _hp) * 0.4
		s += (nn - _hp) * _scuff * 0.6
	return clampf(s, -1.0, 1.0)
