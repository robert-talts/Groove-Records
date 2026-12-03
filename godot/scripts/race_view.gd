extends Control
## Tulip Turf race: six robo-horses on a long track, with the camera following the pack.
## View is 200x96 pixels shown at 5x. Artist art drops in from res://art/races/
## (see the README there); without it everything is drawn in code.

const K := 5.0
const VW := 200.0
const VH := 96.0
const TL := 560.0     # track length
const FIN := 540.0    # finish line
const LANE0 := 25.0
const LANE_H := 11.0
## Built-in robo-horse: 4 gallop frames, 28x21. Letters map to HORSE_PAL; s/S are the silks.
const HORSE_FRAMES := [
	[
		".............kSSk..kbbk.....",
		"............kpSSSk.kbkk.....",
		"............kSSkjk.kbbbkkk..",
		"............ksSSk.mbbbbebbk.",
		"...........kssSSskkmbbbbbbk.",
		"...........ksssskjbmbbbbbbbk",
		".....kkkk.kssssskkjbbbkkbkk.",
		"....kwwwwkssssskwbbbmbk.k...",
		"..mmbbbbbwwppwswbbbbmbk.....",
		".mmbbbbbbbbppbbbbbbbbbk.....",
		"mmkbbbbbbbgggbbbbbbbbbk.....",
		"mmkbbbbbbbbbbbbbbbbbbk......",
		"m..kdddbbbbbbbbdddbbk.......",
		"..kddddddkdddddddddk........",
		".kddddDDk.kkkkkkddddkk......",
		"kddddDDk........kdddddnn....",
		"dkkkDDk..........kDDDk......",
		"k..kDDk..........kDDDDk.....",
		"..kDkk............kkknn.....",
		"..nn........................",
		"............................",
	],
	[
		"..............kk....kk......",
		".............kSSk..kbbk.....",
		"............kpSSSk.kbkk.....",
		"............kSSkjk.kbbbkkk..",
		"............ksSSk.mbbbbebbk.",
		"...........kssSSskkmbbbbbbk.",
		"...........ksssskjbmbbbbbbbk",
		".....kkkk.kssssskkjbbbkkbkk.",
		"....kwwwwkssssskwbbbmbk.k...",
		"...mbbbbbwwppwswbbbbmbk.....",
		".mmbbbbbbbbppbbbbbbbbbk.....",
		"..kbbbbbbbgggbbbbbbbbbk.....",
		"mmkbbbbbbbbbbbbbbbbbbk......",
		"...kbddbbbbbbbbddbbbk.......",
		"m...kddddkdddddddddk........",
		"....kddDk.kkkkkdddk.........",
		"...kdddDk.....kdddk.........",
		"...kddDDk......kdddk........",
		"...kddDDDk.....kdddk........",
		"...kdkkkDk.....kDDkdk.......",
		"..nndk.kDk.....kDknn........",
	],
	[
		".............kSSk..kbbk.....",
		"............kpSSSk.kbkk.....",
		"............kSSkjk.kbbbkkk..",
		"............ksSSk.mbbbbebbk.",
		"...........kssSSskkmbbbbbbk.",
		"...........ksssskjbmbbbbbbbk",
		".....kkkk.kssssskkjbbbkkbkk.",
		"....kwwwwkssssskwbbbmbk.k...",
		"..mmbbbbbwwppwswbbbbmbk.....",
		".mmbbbbbbbbppbbbbbbbbbk.....",
		"mmkbbbbbbbgggbbbbbbbbbk.....",
		"mmkbbbbbbbbbbbbbbbbbbk......",
		"m..kbddbbbbbbbbddbbbk.......",
		"....kddddkdddddddddk........",
		"....kdddDkkkkkkddDk.........",
		".....kdddk...kdddk..........",
		"......kdddk..kddDk..........",
		"......kddddkkDddk...........",
		".......kkDnnnDdk............",
		"........kDk.nnk.............",
		"........nn..................",
	],
	[
		"............kpSSSk.kbkk.....",
		"............kSSkjk.kbbbkkk..",
		"............ksSSk.mbbbbebbk.",
		"...........kssSSskkmbbbbbbk.",
		"...........ksssskjbmbbbbbbbk",
		".....kkkk.kssssskkjbbbkkbkk.",
		"....kwwwwkssssskwbbbmbk.k...",
		"...mbbbbbwwppwswbbbbmbk.....",
		".mmbbbbbbbbppbbbbbbbbbk.....",
		"..kbbbbbbbgggbbbbbbbbbk.....",
		"mmkbbbbbbbbbbbbbbbbbbk......",
		"...kbddbbbbbbbbddbbbk.......",
		"m..kdddddkdddddddddk........",
		"...kdddDk.kkkkkdddk.........",
		"..kdddDDk......kdddk........",
		"..kddDDk........kddkk.......",
		".kdddDDDk.......kddDDk......",
		"nnkkkkkDk........kdknn......",
		"......kDk.........nn........",
		"......nn....................",
		"............................",
	],
]
const HORSE_PAL := {"b": "#c8d0dc", "w": "#f0f4fa", "d": "#848ea0", "D": "#60687a", "k": "#1e2230", "e": "#ff3a3a", "m": "#4ff3ff", "j": "#f1c27d", "p": "#e8e4dc", "g": "#4ff3ff", "n": "#1c1c24"}
const HP := 3.0  # screen pixels per horse pixel

signal done(winner: int)
signal call_out(text: String)

var horses: Array = []   # [{n, c, form}]
var x: Array = []
var v: Array = []
var running := false
var finished := false
var t := 0.0
var tp := 0.0
var leader := -1
var order: Array = []
var cam := 0.0
var fin_t := 0.0
const PIXF := preload("res://art/fonts/press_start_2p.woff2")
var horse_tex: Texture2D
var silk_tex: Texture2D
var bg_tex: Texture2D


func _init(field: Array) -> void:
	horses = field
	custom_minimum_size = Vector2(VW * K, VH * K)
	clip_contents = true
	for i in horses.size():
		x.append(14.0)
		v.append(0.0)
	horse_tex = _load("res://art/races/horse.png")
	silk_tex = _load("res://art/races/horse_silks.png")
	bg_tex = _load("res://art/races/track_bg.png")


func _load(p: String):
	return load(p) if ResourceLoader.exists(p) else null


func set_final(xs: Array) -> void:
	x = xs.duplicate()
	cam = TL - VW + 10


func go() -> void:
	running = true


func _process(dt: float) -> void:
	tp += dt
	if running and not finished:
		t += dt
		for i in horses.size():
			if order.has(i):
				x[i] += 40.0 * dt
				continue
			var h = horses[i]
			# every so often each horse picks a new pace; better form means a faster average
			if randf() < dt * 1.6 or v[i] == 0.0:
				v[i] = 44.0 + h.form * 26.0 + randf_range(-12.0, 12.0)
			var kick = 1.0 + (0.35 * h.form if x[i] > FIN * 0.7 else 0.0)
			x[i] += v[i] * kick * dt
			if x[i] >= FIN:
				order.append(i)
				if order.size() == 1:
					fin_t = t
					call_out.emit(Settings.T("%s wins it!") % h.n)
					done.emit(i)
		var lead = 0
		for i in horses.size():
			if x[i] > x[lead]:
				lead = i
		if lead != leader and t > 1.0 and order.is_empty():
			leader = lead
			call_out.emit(["%s takes the lead!", "%s surges to the front!", "Here comes %s!", "%s is flying!"].pick_random() % horses[lead].n)
		if order.size() == horses.size():
			finished = true
		var target = clampf(x[lead] - 120.0, 0.0, TL - VW + 10)
		cam = lerpf(cam, target, minf(1.0, dt * 4.0))
	queue_redraw()


## Screen-space rectangle in view pixels.
func Rr(px: float, py: float, w: float, h: float, c: Color) -> void:
	draw_rect(Rect2(floorf(px) * K, floorf(py) * K, w * K, h * K), c)


## Rectangle in track coordinates (scrolls with the camera).
func W(px: float, py: float, w: float, h: float, c: Color) -> void:
	Rr(px - roundf(cam), py, w, h, c)


func _draw() -> void:
	if bg_tex:
		# the artist's track painting, scrolled with the camera
		var s = VH / bg_tex.get_height()
		draw_texture_rect(bg_tex, Rect2(-cam * K, 0, bg_tex.get_width() * s * K, VH * K), false)
	else:
		_draw_track()
	for yy in range(int(LANE0) - 1, int(LANE0 + LANE_H * 6), 2):
		W(FIN + 6, yy, 1, 1, Color.WHITE if (yy / 2) % 2 else Color.BLACK)
		W(FIN + 7, yy, 1, 1, Color.BLACK if (yy / 2) % 2 else Color.WHITE)
	for i in horses.size():
		Rr(1, LANE0 + i * LANE_H + 3, 3, 5, Color(horses[i].c))
		var mv = running and (not order.has(i) or x[i] < TL + 20)
		_horse(x[i], LANE0 + i * LANE_H + 9, Color(horses[i].c), mv, i)
	if not order.is_empty():
		# confetti and a winner banner once the first horse crosses the line
		var w = order[0]
		var since = t - fin_t
		for k in 46:
			var cx = fmod(k * 37.0 + sin(since * 2 + k) * 6, VW)
			var cy = fmod(k * 13.0 + since * (18 + k % 5 * 6), VH + 10) - 6
			Rr(cx, cy, 1, 1, Color(["#ff4fd8", "#4ff3ff", "#c6ff4f", "#ffd24f", "#ffffff"][k % 5]))
		var font = PIXF
		var txt = Settings.T("%s WINS!") % horses[w].n.to_upper()
		var fs = 20
		var tw = font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var bx = (VW * K - tw) / 2.0
		draw_rect(Rect2(bx - 16, 34 * K - 30, tw + 32, 44), Color(0.03, 0.03, 0.08, 0.8))
		draw_rect(Rect2(bx - 16, 34 * K - 30, tw + 32, 3), Color(horses[w].c))
		draw_string(font, Vector2(bx, 34 * K + 2), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(horses[w].c).lightened(0.4))
	# progress bar: where each horse is on the whole track
	Rr(60, 2, 80, 1, Color(1, 1, 1, 0.3))
	for i in horses.size():
		Rr(60 + clampf(x[i] / FIN, 0, 1) * 79, 1, 1, 3, Color(horses[i].c))


func _draw_track() -> void:
	Rr(0, 0, VW, VH, Color("#14103c"))
	# skyline far away, scrolling slowly
	for i in 30:
		var bx = fmod(i * 23 - cam * 0.2, 260.0) - 30
		var bh = 6 + (i * 7) % 8
		Rr(bx, 12 - bh, 14, bh, Color("#1e1a4a"))
		if i % 3 == 0:
			Rr(bx + 3, 12 - bh + 2, 2, 1, Color("#ffd27a"))
	# floodlights and the crowd in the grandstand
	for lx in range(40, int(TL), 140):
		W(lx, 0, 1, 12, Color("#2a2a32")); W(lx - 3, 0, 7, 2, Color("#ffe9a8"))
	Rr(0, 12, VW, 10, Color("#2a1a3a"))
	var c0 = int(cam / 4.0)
	for i in range(c0 - 1, c0 + 52):
		# the crowd is always alive: shuffling and chatting before the start, jumping during the race
		var hop = 1 if (running and not finished and int(tp * 6 + i * 1.7) % 4 == 0) or (int(tp * 1.3 + i * 2.7) % 9 == 0) else 0
		var sway = 1 if int(tp * 0.7 + i * 0.37) % 11 == 0 else 0
		var cx = i * 4 + sway
		var shirt = Color(["#ff4fd8", "#4ff3ff", "#c6ff4f", "#ffb24f", "#e8e4dc", "#b48cff"][posmod(i * 7, 6)])
		W(cx, 15 - hop, 2, 2, Color(["#f1c27d", "#c68642", "#8d5524", "#e0ac69", "#a8ff9a"][posmod(i, 5)]))
		W(cx, 17 - hop, 2, 3, shirt)
		# now and then someone waves (or throws both arms up when the winner crosses the line)
		if (finished and posmod(i, 3) == 0) or int(tp * 0.9 + i * 1.9) % 13 == 0:
			W(cx - 1, 14 - hop, 1, 2, shirt); W(cx + 2, 14 - hop, 1, 2, shirt)
	Rr(0, 22, VW, 1, Color("#e8e4dc"))
	for i in 6:
		var ly = LANE0 + i * LANE_H - 1
		Rr(0, ly, VW, LANE_H, Color("#6a4428") if i % 2 == 0 else Color("#5e3c22"))
		Rr(0, ly + LANE_H - 1, VW, 1, Color("#4a2e18"))
	var bot = LANE0 + LANE_H * 6 - 1
	Rr(0, bot, VW, 1, Color("#e8e4dc")); Rr(0, bot + 1, VW, VH - bot, Color("#2a5a2a"))
	for px in range(0, int(TL), 10):
		W(px, 22, 1, 2, Color("#e8e4dc")); W(px, bot - 1, 1, 2, Color("#e8e4dc"))
	# distance posts every 100 m
	for px in range(100, int(FIN), 100):
		W(px, 20, 1, 5, Color("#ff4fd8")); W(px - 1, 19, 3, 1, Color("#ff4fd8"))


func _horse(hx: float, base: float, silk: Color, moving: bool, i: int) -> void:
	var sx = roundf(hx - cam)
	if sx < -20 or sx > VW + 4:
		return
	if horse_tex:
		# artist sprite strip: frames 32 px wide, frame 0 = standing, the rest = gallop
		var fh = float(horse_tex.get_height())
		var n = maxi(1, horse_tex.get_width() / 32)
		var fr = (1 + int(tp * 12 + i * 3) % maxi(1, n - 1)) if moving and n > 1 else 0
		var s = 16.0 / fh
		var dst = Rect2((sx - 2) * K, (base - 16) * K, 32 * s * K, 16 * K)
		draw_texture_rect_region(horse_tex, dst, Rect2(fr * 32, 0, 32, fh))
		if silk_tex:
			draw_texture_rect_region(silk_tex, dst, Rect2(fr * 32, 0, 32, fh), silk)
		return
	# built-in pixel horse: 4-frame gallop, silks in this horse's colour
	var fr2 = (int(tp * 11 + i * 1.7) % 4) if moving else 1
	var rows: Array = HORSE_FRAMES[fr2]
	var ox = sx * K - 15 * HP
	var oy = base * K - 20 * HP
	draw_set_transform(Vector2.ZERO)
	draw_rect(Rect2(ox + 6 * HP, base * K - HP * 0.5, 18 * HP, HP), Color(0, 0, 0, 0.28))
	var dark_silk = silk.darkened(0.3)
	for y in rows.size():
		var r: String = rows[y]
		for x in r.length():
			var ch = r[x]
			if ch == ".":
				continue
			var col: Color
			if ch == "s":
				col = silk
			elif ch == "S":
				col = dark_silk
			else:
				col = Color(HORSE_PAL[ch])
			draw_rect(Rect2(ox + x * HP, oy + y * HP, HP, HP), col)
	if moving:
		# dust kicked up behind the hooves
		for k in 3:
			var q = fmod(tp * 2.2 + k * 0.33 + i * 0.21, 1.0)
			draw_circle(Vector2(ox + (4 - q * 10) * HP, base * K - HP - q * 6), (1.0 + q * 2.5) * HP * 0.6, Color(0.72, 0.55, 0.38, 0.4 * (1.0 - q)))
