extends Control
## The heatwave title card: a neon sunset over the canal, a striped synthwave sun rising out of a
## glowing grid, palm silhouettes, a speedboat cutting across and "HEAT WAVE / HITS THE CITY"
## sliding in. Drawn on a 256x144 pixel canvas scaled up to fit.

const PIXFONT := preload("res://art/fonts/press_start_2p.woff2")

var t := 0.0
var sc := 1.0


func _init() -> void:
	custom_minimum_size = Vector2(256, 144)
	clip_contents = true


func _process(dt: float) -> void:
	t += dt
	queue_redraw()


func R(x: float, y: float, w: float, h: float, c) -> void:
	draw_rect(Rect2(floorf(x), floorf(y), w, h), c if c is Color else Color(c))


func _label(cx: float, y: float, s: String, size: int, col: Color, shadow = null) -> void:
	var fs = int(size * sc)
	var w = PIXFONT.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x / sc
	if shadow != null:
		draw_set_transform(Vector2(cx - w / 2.0 + 1.0, y + 1.0) * sc)
		draw_string(PIXFONT, Vector2.ZERO, s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, shadow)
	draw_set_transform(Vector2(cx - w / 2.0, y) * sc)
	draw_string(PIXFONT, Vector2.ZERO, s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
	draw_set_transform(Vector2.ZERO, 0, Vector2(sc, sc))


func _palm(x: float, base: float, h: float, flip: float) -> void:
	var col = Color("#1a0a2a")
	var top = Vector2(x + flip * 6.0, base - h)
	for k in 10:
		var q = k / 9.0
		var p = Vector2(x + flip * 6.0 * q * q, base - h * q)
		R(p.x - 1.5 + q, p.y, 3.0 - q, h / 9.0 + 1.0, col)
	var sway = sin(t * 1.3 + x) * 1.5
	for fr in [[-16, 6], [16, 5], [-11, -3], [12, -4], [-4, -7], [5, 9]]:
		var tip = top + Vector2(fr[0] + sway, fr[1])
		var mid = (top + tip) / 2.0 + Vector2(0, -3)
		draw_polyline(PackedVector2Array([top, mid, tip]), col, 2.0)


func _draw() -> void:
	sc = minf(size.x / 256.0, size.y / 144.0)
	draw_set_transform(Vector2.ZERO, 0, Vector2(sc, sc))
	# sunset sky: deep violet down to hot pink and orange at the horizon
	var stops = [Color("#1a0636"), Color("#5a1a6a"), Color("#c02a8a"), Color("#ff6a6a"), Color("#ffb04a")]
	for b in 40:
		var q = b / 39.0 * (stops.size() - 1)
		var i = mini(int(q), stops.size() - 2)
		R(0, b * 2.2, 256, 3, stops[i].lerp(stops[i + 1], q - i))
	for i in 30:
		var a = clampf(0.8 - i * 0.02, 0.0, 1.0) * (0.5 + 0.5 * sin(t * 2.0 + i))
		R(fposmod(i * 83.0, 256.0), fposmod(i * 37.0, 40.0), 1, 1, Color(1, 1, 1, a * 0.7))
	# the striped synthwave sun rises out of the horizon
	var rise = clampf(t / 1.8, 0.0, 1.0)
	var sy = 88.0 - 34.0 * (1.0 - pow(1.0 - rise, 3.0))
	draw_circle(Vector2(128, sy), 34, Color(1.0, 0.45, 0.6, 0.18))
	draw_circle(Vector2(128, sy), 28, Color("#ffd23a"))
	draw_circle(Vector2(128, sy + 6), 26, Color("#ff8a3a").lerp(Color("#ffd23a"), 0.2))
	for k in 6:
		var by = sy + 2 + k * 5 + fposmod(t * 6.0, 5.0)
		R(96, by, 64, 1.0 + k * 0.5, stops[2].lerp(stops[3], 0.5))
	# canal-house skyline in silhouette, gables and all
	var col = Color("#2a0a3a")
	var x = -4.0
	var i = 0
	while x < 260:
		var w = 14.0 + (i * 7) % 9
		var h = 20.0 + (i * 13) % 16
		R(x, 88 - h, w, h, col)
		match i % 3:
			0:  # step gable
				R(x + 2, 88 - h - 3, w - 4, 3, col); R(x + 4, 88 - h - 6, w - 8, 3, col)
			1:  # bell gable
				draw_circle(Vector2(x + w / 2.0, 88 - h), w / 2.6, col)
			_:  # neck gable
				R(x + w / 2.0 - 3, 88 - h - 7, 6, 7, col)
		for wy in range(int(88 - h + 4), 84, 6):
			for wx in [x + 3, x + w - 6]:
				if (int(wx) + wy + i) % 3 != 0:
					R(wx, wy, 2, 3, Color("#ff9ad2") if (i + wy) % 4 else Color("#4ff3ff"))
		x += w
		i += 1
	# the canal, gone synthwave: a glowing grid receding to the horizon and the sun's reflection
	R(0, 88, 256, 56, Color("#14062a"))
	for k in 8:
		var q = fposmod(k / 8.0 + t * 0.25, 1.0)
		var gy = 88.0 + q * q * 56.0
		R(0, gy, 256, 1, Color(1.0, 0.3, 0.8, 0.25 + q * 0.5))
	for k in range(-12, 13):
		draw_line(Vector2(128 + k * 6, 88), Vector2(128 + k * 40, 144), Color(1.0, 0.3, 0.8, 0.35), 1.0)
	for k in 7:
		var rw = 40.0 - k * 5.0 + sin(t * 3.0 + k) * 3.0
		R(128 - rw / 2.0, 92 + k * 4, rw, 1, Color(1.0, 0.85, 0.3, 0.55 - k * 0.06))
	# a speedboat tears across, leaving a white wake
	var bx = fposmod(t * 70.0, 420.0) - 80.0
	for k in 14:
		R(bx - 6 - k * 5, 117 + sin(k * 0.9 + t * 8.0) * 0.8, 4, 1, Color(1, 1, 1, 0.7 - k * 0.05))
	R(bx - 4, 112, 24, 4, Color("#f4f1e8")); R(bx + 14, 113, 8, 3, Color("#f4f1e8"))
	R(bx - 4, 116, 26, 1, Color("#4ff3ff")); R(bx + 4, 109, 8, 3, Color("#1a1a2a")); R(bx + 6, 108, 3, 1, Color("#ff4fd8"))
	# palms framing the shot
	_palm(18, 144, 74, 1.0)
	_palm(36, 144, 54, 1.0)
	_palm(236, 144, 76, -1.0)
	_palm(218, 144, 50, -1.0)
	# the title slides in from the left, then the subtitle and the thermometer
	var slide = clampf((t - 0.6) / 0.6, 0.0, 1.0)
	var tx = lerpf(-120.0, 128.0, 1.0 - pow(1.0 - slide, 3.0))
	var flick = 0.85 + 0.15 * sin(t * 13.0) if t > 1.2 else 1.0
	_label(tx, 30, "HEAT WAVE", 22, Color(1.0, 0.31, 0.85, flick), Color("#4ff3ff"))
	if t > 1.3:
		var a = clampf((t - 1.3) / 0.5, 0.0, 1.0)
		_label(128, 44, "HITS THE CITY", 10, Color(0.31, 0.95, 1.0, a), Color(0.1, 0.0, 0.2, a))
	if t > 1.9 and int(t * 2.0) % 2 == 0:
		_label(128, 58, "AMSTERDAM  41 DEGREES", 7, Color("#ffd23a"), Color("#5a1a3a"))
	# scanlines
	for yy in range(0, 144, 2):
		R(0, yy, 256, 1, Color(0, 0, 0, 0.12))
	draw_set_transform(Vector2.ZERO)
	draw_rect(Rect2(Vector2.ZERO, Vector2(256, 144) * sc), Color("#ff4fd8"), false, 2.0)
