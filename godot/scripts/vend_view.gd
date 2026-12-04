extends Control
## Standing in front of a vending machine: four rows behind the glass (cigarettes, Neon Fizz,
## VOLT and kelp crisps), a keypad and the pickup tray. Click a row (or a button under it) and
## the coil turns, the front item tips off and drops into the tray. Drawn on a 256x144 canvas.

signal pick(row: int)    # the player clicked a row
signal dropped(row: int)  # the item has landed in the tray

const PIXFONT := preload("res://art/fonts/press_start_2p.woff2")
const BODY := [Color("#c83a4a"), Color("#3a7ac8"), Color("#2a9a6a"), Color("#c8a03a"), Color("#3a7ac8"), Color("#c83a4a")]

var machine := 0
var prices: Array = ["", "", "", ""]
var t := 0.0
var sc := 1.0
var busy := false
var drop_row := -1
var drop_t := 0.0
var taken := [0, 0, 0, 0]  # items gone from each row's front (the rest shuffle forward)
var display := "PICK"
var hover := -1


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_ALL


## With a controller plugged in, the machine takes the focus so up/down picks a row.
func _ready() -> void:
	if Input.get_connected_joypads().is_empty():
		return
	for i in 4:
		await get_tree().process_frame
	if is_inside_tree():
		if hover < 0:
			hover = 0
		grab_focus()
	custom_minimum_size = Vector2(256, 144)
	clip_contents = true


func _process(dt: float) -> void:
	t += dt
	if drop_row >= 0:
		drop_t += dt
		var f = _fall()
		if f.x >= 0.0 and f.y >= 112.0 and not _thunk:
			_thunk = true
			Sfx.play("thump", -4)
		if drop_t >= 1.5:
			var r = drop_row
			drop_row = -1
			busy = false
			taken[r] += 1
			dropped.emit(r)
	queue_redraw()


func _row_at(p: Vector2) -> int:
	var q = p / sc
	if q.x < 72 or q.x > 160 or q.y < 12 or q.y > 104:
		return -1
	return clampi(int((q.y - 12) / 23.0), 0, 3)


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion:
		hover = _row_at(e.position)
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		var r = _row_at(e.position)
		if r >= 0 and not busy:
			pick.emit(r)
		accept_event()
	# keyboard / controller: up/down pick a row, Enter / A buys it
	if e.is_action_pressed("ui_up") and hover > 0:
		hover -= 1
		accept_event()
	elif e.is_action_pressed("ui_down") and hover < 3:
		hover = 0 if hover < 0 else hover + 1
		accept_event()
	elif e.is_action_pressed("ui_accept") and hover >= 0 and not busy:
		pick.emit(hover)
		accept_event()


## Start the coil turning on a row; dropped(row) fires once the item lands.
func vend(row: int) -> void:
	if busy:
		return
	busy = true
	drop_row = row
	drop_t = 0.0
	_thunk = false
	display = "VEND"
	Sfx.play("click")


## The dropping item: x = seconds since it landed (-1 while not falling), y = its top, z = tilt.
var _thunk := false
func _fall() -> Vector3:
	if drop_row < 0 or drop_t < 0.6:
		return Vector3(-1, 0, 0)
	var q = drop_t - 0.6
	var y0 = 12.0 + drop_row * 23.0 + 3.0
	var y = y0 + 130.0 * q * q
	if y < 112.0:
		return Vector3(0, y, q * 7.0)
	var t_land = sqrt((112.0 - y0) / 130.0)
	return Vector3(q - t_land, 112.0, PI * 0.5)


func R(x: float, y: float, w: float, h: float, c) -> void:
	draw_rect(Rect2(floorf(x), floorf(y), w, h), c if c is Color else Color(c))


func _label(x: float, y: float, s: String, size: int, col: Color, center := true) -> void:
	var fs = int(size * sc)
	var w = PIXFONT.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x / sc
	draw_set_transform(Vector2(x - (w / 2.0 if center else 0.0), y) * sc)
	draw_string(PIXFONT, Vector2.ZERO, s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
	draw_set_transform(Vector2.ZERO, 0, Vector2(sc, sc))


## One product, top-left at (x, y): 0 a cigarette pack, 1 Neon Fizz, 2 VOLT, 3 kelp crisps.
func _item(kind: int, x: float, y: float, tilt := 0.0) -> void:
	if tilt != 0.0:
		draw_set_transform(Vector2(x + 5, y + 7) * sc, tilt, Vector2(sc, sc))
		x = -5; y = -7
	match kind:
		0:
			R(x, y + 1, 10, 13, Color("#f4f1e8")); R(x, y + 7, 10, 7, Color("#c82a2a"))
			R(x, y + 6, 10, 1, Color("#e0b040")); R(x + 1, y + 1, 8, 1, Color("#ffffff"))
			R(x + 3, y + 3, 4, 2, Color("#c82a2a")); R(x + 2, y + 10, 6, 2, Color("#f4f1e8"))
		1:
			R(x + 1, y + 1, 8, 13, Color("#2a5ad8")); R(x + 1, y + 1, 8, 1, Color("#c8d0dc")); R(x + 1, y + 13, 8, 1, Color("#c8d0dc"))
			R(x + 1, y + 6, 8, 2, Color("#ff4fd8")); R(x + 2, y + 2, 1, 11, Color(1, 1, 1, 0.35))
			R(x + 4, y + 9, 3, 3, Color("#4ff3ff"))
		2:
			R(x + 1, y + 1, 8, 13, Color("#141418")); R(x + 1, y + 1, 8, 1, Color("#c8d0dc")); R(x + 1, y + 13, 8, 1, Color("#c8d0dc"))
			R(x + 5, y + 3, 2, 4, Color("#c6ff4f")); R(x + 3, y + 6, 4, 2, Color("#c6ff4f")); R(x + 3, y + 8, 2, 4, Color("#c6ff4f"))
			R(x + 2, y + 2, 1, 11, Color(1, 1, 1, 0.2))
		_:
			R(x, y + 2, 11, 12, Color("#3aa04a")); R(x + 1, y, 9, 2, Color("#3aa04a"))
			for k in 5:
				R(x + k * 2 + 0.5, y, 1, 1, Color("#2a7a3a"))
			R(x + 2, y + 5, 7, 5, Color("#e8d070")); R(x + 4, y + 6, 3, 3, Color("#2a7a3a"))
			R(x + 1, y + 2, 1, 11, Color(1, 1, 1, 0.25))
	if tilt != 0.0:
		draw_set_transform(Vector2.ZERO, 0, Vector2(sc, sc))


func _draw() -> void:
	sc = minf(size.x / 256.0, size.y / 144.0)
	draw_set_transform(Vector2.ZERO, 0, Vector2(sc, sc))
	# the street wall behind it, bricks lit by the machine's glow
	R(0, 0, 256, 144, Color("#1a1626"))
	for yy in range(0, 132, 6):
		for xx in range(-8 + (yy / 6 % 2) * 6, 256, 12):
			R(xx, yy, 11, 5, Color("#2a2236"))
	R(0, 132, 256, 12, Color("#3a3a48"))
	for r in range(70, 0, -10):
		draw_circle(Vector2(118, 60), r, Color(0.5, 0.9, 1.0, 0.025))
	var body: Color = BODY[machine % BODY.size()]
	# cabinet
	R(62, 2, 132, 134, body.darkened(0.45))
	R(64, 4, 128, 130, body)
	R(64, 4, 128, 2, body.lightened(0.3))
	R(190, 4, 2, 130, body.darkened(0.25))
	# glass front with the four rows
	R(70, 10, 92, 96, Color("#0a0e18"))
	R(72, 12, 88, 92, Color("#16202e"))
	for row in 4:
		var y0 = 12.0 + row * 23.0
		if row == hover and not busy:
			R(72, y0, 88, 22, Color(1, 1, 1, 0.06))
		R(72, y0 + 19, 88, 2, Color("#5a6070"))
		# price strip
		_label(116, y0 + 21.5, prices[row], 3, Color("#ffd27a"))
		var turning = row == drop_row and drop_t < 0.6
		for col in 4:
			var x = 76.0 + col * 21.0
			# the spiral coil (it turns while vending)
			for k in 4:
				var ph = fposmod(k * 3.0 + (drop_t * 9.0 if turning else 0.0), 12.0)
				R(x - 1 + ph, y0 + 17, 1, 2, Color("#9aa0ac"))
			# items move forward one slot as the front one goes; col 0 is the front
			if row == drop_row and col == 0:
				if drop_t < 0.6:
					# being pushed off the coil edge
					_item(row, x - drop_t * 6.0, y0 + 3 + drop_t * 2.0, -drop_t * 0.8)
				continue
			_item(row, x, y0 + 3)
	# glass sheen
	draw_colored_polygon(PackedVector2Array([Vector2(84, 12), Vector2(98, 12), Vector2(80, 104), Vector2(72, 104), Vector2(72, 70)]), Color(1, 1, 1, 0.05))
	# the falling item, behind the glass, tumbling down to the tray
	var fall = _fall()
	if fall.x >= 0.0 and fall.y < 112.0:
		_item(drop_row, 76, fall.y, fall.z)
	# keypad and coin slot
	R(166, 14, 22, 10, Color("#0a1a0e"))
	_label(177, 21, display.substr(0, 6), 3, Color("#5dff9a"))
	for k in 9:
		var kx = 167.0 + (k % 3) * 7.0
		var ky = 30.0 + (k / 3) * 7.0
		R(kx, ky, 5, 5, Color("#c8d0dc")); R(kx, ky + 4, 5, 1, Color("#8a909c"))
		if drop_row >= 0 and k == drop_row * 2 % 9 and drop_t < 0.3:
			R(kx, ky, 5, 5, Color("#ffd27a"))
	R(170, 56, 14, 18, Color("#2a2a32")); R(176, 58, 2, 8, Color("#0a0a0e")); R(171, 68, 12, 4, Color("#141418"))
	_label(177, 82, "EUR", 3, Color("#f4f1e8"))
	# brand panel
	R(166, 88, 22, 16, body.darkened(0.3))
	_label(177, 98, "SNACK", 3, Color("#f4f1e8"))
	# the pickup tray with its push flap
	R(72, 110, 88, 18, Color("#0a0a10"))
	R(74, 112, 84, 14, Color("#141420"))
	R(74, 112, 84, 2, Color("#3a3a48"))
	_label(116, 124, "PUSH", 3, Color(1, 1, 1, 0.25))
	if fall.x >= 0.0 and fall.y >= 112.0:
		# landed: it bounces once in the tray
		var since = fall.x
		var b = absf(sin(since * 14.0)) * 3.0 * exp(-since * 6.0)
		_item(drop_row, 92, 113 - b, PI * 0.5)
	R(64, 128, 128, 6, body.darkened(0.2))
	# the machine's own little neon strip on top
	R(68, 6, 120, 2, Color.from_hsv(fmod(t * 0.2, 1.0), 0.6, 1.0, 0.8))
	# the row under the cursor (mouse hover, or the d-pad's choice)
	if hover >= 0 and not busy:
		draw_rect(Rect2(72, 12 + hover * 23, 88, 22), Color(0.78, 1.0, 0.31, 0.9 if has_focus() else 0.5), false, 1.0)
	draw_set_transform(Vector2.ZERO)
	draw_rect(Rect2(Vector2.ZERO, Vector2(256, 144) * sc), Color("#4ff3ff"), false, 2.0)
