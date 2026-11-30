extends Control
## Canal Downs race: six robo-horses on a long track, with the camera following the pack.
## View is 200x96 pixels shown at 5x. Artist art drops in from res://art/races/
## (see the README there); without it everything is drawn in code.

const K := 5.0
const VW := 200.0
const VH := 96.0
const TL := 560.0     # track length
const FIN := 540.0    # finish line
const LANE0 := 25.0
const LANE_H := 11.0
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
					call_out.emit("%s wins it!" % h.n)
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
		var hop = 1 if running and int(tp * 6 + i * 1.7) % 4 == 0 else 0
		var cx = i * 4
		W(cx, 15 - hop, 2, 2, Color(["#f1c27d", "#c68642", "#8d5524", "#e0ac69", "#a8ff9a"][posmod(i, 5)]))
		W(cx, 17 - hop, 2, 3, Color(["#ff4fd8", "#4ff3ff", "#c6ff4f", "#ffb24f", "#e8e4dc", "#b48cff"][posmod(i * 7, 6)]))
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
	var fr2 = int(tp * 12 + i * 3) % 2 if moving else 0
	var body = Color("#c8d0dc")
	var dark = Color("#7a8494")
	var b = -1 if moving and fr2 == 0 else 0
	var hy = base
	Rr(sx - 1, hy + 1, 13, 1, Color(0, 0, 0, 0.3))
	if fr2 == 0:
		Rr(sx, hy - 2, 1, 3, dark); Rr(sx + 2, hy - 2, 1, 2, dark); Rr(sx + 8, hy - 2, 1, 2, dark); Rr(sx + 10, hy - 2, 1, 3, dark)
	else:
		Rr(sx + 1, hy - 2, 1, 3, dark); Rr(sx - 1, hy - 2, 1, 2, dark); Rr(sx + 9, hy - 2, 1, 3, dark); Rr(sx + 11, hy - 2, 1, 2, dark)
	Rr(sx - 1, hy - 5 + b, 12, 3, body)
	Rr(sx - 3, hy - 6 + b, 2, 2, dark)
	Rr(sx + 9, hy - 8 + b, 3, 3, body)
	Rr(sx + 11, hy - 8 + b, 3, 2, body)
	Rr(sx + 12, hy - 8 + b, 1, 1, Color("#ff3a3a"))
	Rr(sx + 9, hy - 9 + b, 1, 1, dark)
	Rr(sx + 3, hy - 4 + b, 4, 1, silk)
	Rr(sx + 3, hy - 8 + b, 3, 3, silk)
	Rr(sx + 4, hy - 10 + b, 2, 2, Color("#f1c27d"))
	Rr(sx + 4, hy - 11 + b, 2, 1, silk)
