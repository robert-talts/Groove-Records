extends Control
## Canal Downs race: six robo-horses gallop left to right across a pixel track.
## Drawn on a 250x72 grid at 4x. Calls `done(winner_index)` when the first one finishes.

const K := 4.0
const FIN := 228.0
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


func _init(field: Array) -> void:
	horses = field
	custom_minimum_size = Vector2(250 * K, 80 * K)
	for i in horses.size():
		x.append(12.0)
		v.append(0.0)


func go() -> void:
	running = true


func _process(dt: float) -> void:
	tp += dt
	if running and not finished:
		t += dt
		for i in horses.size():
			if order.has(i):
				x[i] += 30.0 * dt
				continue
			var h = horses[i]
			# every so often each horse picks a new pace; better form means a faster average
			if randf() < dt * 1.6 or v[i] == 0.0:
				v[i] = 20.0 + h.form * 12.0 + randf_range(-6.0, 6.0)
			var kick = 1.0 + (0.35 * h.form if x[i] > FIN * 0.7 else 0.0)
			x[i] += v[i] * kick * dt
			if x[i] >= FIN:
				order.append(i)
				if order.size() == 1:
					call_out.emit("%s wins it!" % h.n)
					done.emit(i)
		var lead = -1
		for i in horses.size():
			if lead < 0 or x[i] > x[lead]:
				lead = i
		if lead != leader and t > 1.0 and order.is_empty():
			leader = lead
			call_out.emit(["%s takes the lead!", "%s surges to the front!", "Here comes %s!", "%s is flying!"].pick_random() % horses[lead].n)
		if order.size() == horses.size():
			finished = true
	queue_redraw()


func Rr(px: float, py: float, w: float, h: float, c: Color) -> void:
	draw_rect(Rect2(floorf(px) * K, floorf(py) * K, w * K, h * K), c)


func _draw() -> void:
	# sky, floodlights and the crowd in the stands
	Rr(0, 0, 250, 80, Color("#14103c"))
	for i in 3:
		var lx = 30 + i * 90
		Rr(lx, 0, 1, 8, Color("#2a2a32")); Rr(lx - 3, 0, 7, 2, Color("#ffe9a8"))
	Rr(0, 8, 250, 10, Color("#2a1a3a"))
	for i in 62:
		var hop = 1 if running and int(tp * 6 + i * 1.7) % 4 == 0 else 0
		var cx = 2 + i * 4
		Rr(cx, 11 - hop, 2, 2, Color(["#f1c27d", "#c68642", "#8d5524", "#e0ac69", "#a8ff9a"][i % 5]))
		Rr(cx, 13 - hop, 2, 3, Color(["#ff4fd8", "#4ff3ff", "#c6ff4f", "#ffb24f", "#e8e4dc", "#b48cff"][(i * 7) % 6]))
	Rr(0, 18, 250, 1, Color("#e8e4dc"))
	# six dirt lanes with rails
	for i in horses.size():
		var ly = 20 + i * 9
		Rr(0, ly, 250, 9, Color("#6a4428") if i % 2 == 0 else Color("#5e3c22"))
		Rr(0, ly + 8, 250, 1, Color("#4a2e18"))
		Rr(1, ly + 2, 3, 5, Color(horses[i].c))
	Rr(0, 74, 250, 1, Color("#e8e4dc")); Rr(0, 75, 250, 5, Color("#2a5a2a"))
	for px in range(0, 250, 10):
		Rr(px, 18, 1, 2, Color("#e8e4dc")); Rr(px, 73, 1, 2, Color("#e8e4dc"))
	# checkered finish line
	for yy in range(19, 74, 2):
		Rr(FIN + 6, yy, 1, 1, Color.WHITE if (yy / 2) % 2 else Color.BLACK)
		Rr(FIN + 7, yy, 1, 1, Color.BLACK if (yy / 2) % 2 else Color.WHITE)
	for i in horses.size():
		_horse(x[i], 27 + i * 9, Color(horses[i].c), running and not order.has(i) or (order.has(i) and x[i] < 260), i)


func _num(px: float, py: float, n: int) -> void:
	# tiny 3x5 digits for the lane numbers
	var D = ["111101101101111", "010110010010111", "111001111100111", "111001111001111", "101101111001001", "111100111001111", "111100111101111"]
	var s: String = D[n]
	for k in 15:
		if s[k] == "1":
			draw_rect(Rect2((px + (k % 3) / 3.0 * 2.0) * K, (py + (k / 3) * 0.8) * K, K * 0.67, K * 0.8), Color("#05060c"))


func _horse(hx: float, hy: float, silk: Color, moving: bool, i: int) -> void:
	var fr = int(tp * 12 + i * 3) % 2 if moving else 0
	var body = Color("#c8d0dc")
	var dark = Color("#7a8494")
	var b = -1 if moving and fr == 0 else 0
	hx = roundf(hx)
	Rr(hx - 1, hy + 1, 13, 1, Color(0, 0, 0, 0.3))
	# legs (two poses)
	if fr == 0:
		Rr(hx, hy - 2, 1, 3, dark); Rr(hx + 2, hy - 2, 1, 2, dark); Rr(hx + 8, hy - 2, 1, 2, dark); Rr(hx + 10, hy - 2, 1, 3, dark)
	else:
		Rr(hx + 1, hy - 2, 1, 3, dark); Rr(hx - 1, hy - 2, 1, 2, dark); Rr(hx + 9, hy - 2, 1, 3, dark); Rr(hx + 11, hy - 2, 1, 2, dark)
	# body, neck and head with a glowing robot eye
	Rr(hx - 1, hy - 5 + b, 12, 3, body)
	Rr(hx - 3, hy - 6 + b, 2, 2, dark)
	Rr(hx + 9, hy - 8 + b, 3, 3, body)
	Rr(hx + 11, hy - 8 + b, 3, 2, body)
	Rr(hx + 12, hy - 8 + b, 1, 1, Color("#ff3a3a"))
	Rr(hx + 9, hy - 9 + b, 1, 1, dark)
	Rr(hx + 3, hy - 4 + b, 4, 1, silk)
	# jockey in racing silks
	Rr(hx + 3, hy - 8 + b, 3, 3, silk)
	Rr(hx + 4, hy - 10 + b, 2, 2, Color("#f1c27d"))
	Rr(hx + 4, hy - 11 + b, 2, 1, silk)
